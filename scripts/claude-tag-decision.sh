#!/usr/bin/env bash
# Should a release move the tag `claude`, the one Anthropic's plugin directory tracks?
#
# Prints `move` when the built directory edition differs from the commit the tag is on
# now, and `hold` when nothing but the manifest's `version` does. A new commit on that
# tag voids a pending appeal and starts another review, and a version number alone is
# worth neither. Any doubt is an error (exit 1, nothing printed on stdout), never a
# `move`: a held tag can be moved later, a voided appeal cannot be restored.
#
# It compares with the tag, not with the previous release, so a change made in a release
# that was held for any reason still counts at the next one.
#
# Usage: claude-tag-decision.sh <built-dist-dir> [<ref>]     (ref defaults to claude)
# Design: docs/engineering/build-and-release/directory-distribution.md
set -euo pipefail
die() { echo "claude-tag-decision: $1" >&2; exit 1; }

[ $# -ge 1 ] && [ $# -le 2 ] || die "usage: claude-tag-decision.sh <built-dist-dir> [<ref>]"
dist="$1"; ref="${2:-claude}"; manifest=".claude-plugin/plugin.json"
[ -f "$dist/$manifest" ] || die "$dist has no $manifest"
dist="$(cd "$dist" && pwd)"
old="$(git rev-parse --verify --quiet "${ref}^{tree}")" || die "no such ref: $ref"

# Write the built tree through a scratch index, never touching the checkout.
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
GIT_INDEX_FILE="$tmp/index" git --work-tree="$dist" add -A
new="$(GIT_INDEX_FILE="$tmp/index" git write-tree)"

changed="$(git diff-tree -r --no-renames --name-only "$old" "$new")"
if [ -z "$changed" ]; then echo hold; exit 0; fi
if [ "$changed" != "$manifest" ]; then echo move; exit 0; fi

git show "$old:$manifest" | jq -S 'del(.version)' > "$tmp/old.json" || die "cannot read the manifest at $ref"
git show "$new:$manifest" | jq -S 'del(.version)' > "$tmp/new.json" || die "cannot read the built manifest"
if cmp -s "$tmp/old.json" "$tmp/new.json"; then echo hold; else echo move; fi
