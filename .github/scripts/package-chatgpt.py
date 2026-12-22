"""Create a portable ChatGPT upload from the checked full Codex distribution."""
import json
import re
import sys
import zipfile
from pathlib import Path

import yaml

root, output = map(Path, sys.argv[1:])
manifest = json.loads(Path("platforms/agent-plugins/plugin.json").read_text())
codex = json.loads((root / ".codex-plugin/plugin.json").read_text())
manifest["extensions"] = {"com.openai": {"interface": {
    key: codex["interface"][key] for key in ("displayName", "shortDescription", "logo")
}}}
categories = [Path(path).name for path in codex["skills"]]
expected = {path.parent.name for path in Path("skills").glob("*/*/SKILL.md")}
manifest["description"] = f"{len(expected)} skills for planning, implementation, review, debugging and repository maintenance."


def portable_file(path):
    """Drop one category level and adjust links and script paths accordingly."""
    rel = path.relative_to(root)
    if rel.parts[0] == "skills":
        rel = Path("skills", *rel.parts[2:])
    try:
        text = path.read_bytes().decode("utf-8")
    except UnicodeDecodeError:
        return rel, path.read_bytes()
    for category in categories:
        text = text.replace(f"skills/{category}/", "skills/")
        if rel.parts[0] == "skills":
            text = text.replace(f"../../{category}/", "../")
    if rel.parts[0] == "skills":
        depth = len(rel.parts)
        text = re.sub(r"(?<!\./)" + r"\.\./" * depth, "../" * (depth - 1), text)
    if path.name == "SKILL.md":
        _, front, body = text.split("---\n", 2)
        meta = yaml.safe_load(front)
        fields = {k: meta[k] for k in ("name", "description")}
        text = "---\n" + yaml.safe_dump(fields, allow_unicode=True, sort_keys=False) + "---\n" + body
    return rel, text.encode()


with zipfile.ZipFile(output, "x", zipfile.ZIP_DEFLATED) as archive:
    archive.writestr("plugin.json", json.dumps(manifest, ensure_ascii=False, indent=2))
    for path in sorted(root.rglob("*")):
        if not path.is_file() or path.relative_to(root).parts[0] not in {
            "skills", "assets", "core", "scripts", "templates", "rules", "docs",
            "config", "LICENSE", "PRIVACY.md", "SECURITY.md", "plugin-version.json"
        }:
            continue
        rel, data = portable_file(path)
        info = zipfile.ZipInfo.from_file(path, str(rel))
        archive.writestr(info, data, compress_type=zipfile.ZIP_DEFLATED)

with zipfile.ZipFile(output) as archive:
    if archive.testzip() or len(set(archive.namelist())) != len(archive.namelist()):
        raise ValueError("Corrupt or duplicate entries")
    interface = json.loads(archive.read("plugin.json"))["extensions"]["com.openai"]["interface"]
    archive.getinfo(str(Path(interface["logo"])))
    names = set()
    for name in archive.namelist():
        if not name.endswith("/SKILL.md"):
            continue
        data = archive.read(name)
        meta = yaml.safe_load(data.decode().split("---\n", 2)[1])
        skill = meta["name"]
        if (name != f"skills/{skill}/SKILL.md" or skill in names or
                not meta["description"].strip() or len(data) > 1024 ** 2):
            raise ValueError(name)
        names.add(skill)
    if not names or names != expected:
        raise ValueError(names ^ expected)
    print(f"Verified {len(names)} portable skills in {output}")
