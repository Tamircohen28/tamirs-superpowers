#!/usr/bin/env bash
# scaffold.sh — Bootstrap an MCP server project skeleton
#
# Usage:
#   bash scaffold.sh <project-name> [ts|py] [service-prefix]
#
# Examples:
#   bash scaffold.sh github-mcp ts github
#   bash scaffold.sh stripe-mcp ts stripe
#   bash scaffold.sh db-mcp py db
#
# Output: creates ./<project-name>/ with a working skeleton

set -euo pipefail

PROJECT="${1:-my-mcp-server}"
LANG="${2:-ts}"
PREFIX="${3:-${PROJECT//-/_}}"
PREFIX="${PREFIX//-/_}"  # replace any remaining dashes
# Uppercase via tr, not ${PREFIX^^}: parameter-case expansion is bash 4+ and
# macOS ships bash 3.2, where it is a syntax error.
PREFIX_UC="$(printf '%s' "$PREFIX" | tr '[:lower:]' '[:upper:]')"

echo "Scaffolding MCP server: $PROJECT (lang=$LANG, prefix=$PREFIX)"

mkdir -p "$PROJECT"

if [[ "$LANG" == "ts" ]]; then
  # --- TypeScript skeleton ---
  mkdir -p "$PROJECT/src"

  cat > "$PROJECT/package.json" <<PKGJSON
{
  "name": "$PROJECT",
  "version": "1.0.0",
  "type": "module",
  "engines": { "node": ">=20" },
  "scripts": {
    "build": "tsc",
    "start": "node dist/index.js",
    "dev": "ts-node src/index.ts"
  },
  "dependencies": {
    "@modelcontextprotocol/server": "^2.6.0",
    "zod": "^4.2.0"
  },
  "devDependencies": {
    "typescript": "^5.3.0",
    "@types/node": "^20.0.0",
    "ts-node": "^10.9.0"
  }
}
PKGJSON

  cat > "$PROJECT/tsconfig.json" <<TSCJSON
{
  "compilerOptions": {
    "target": "ES2022",
    "module": "NodeNext",
    "moduleResolution": "NodeNext",
    "outDir": "dist",
    "rootDir": "src",
    "strict": true,
    "esModuleInterop": true
  },
  "include": ["src"]
}
TSCJSON

  ACCESS_VAR="${PREFIX_UC}_ACCESS"

  cat > "$PROJECT/README.md" <<README
# $PROJECT MCP Server

An MCP server that exposes $PROJECT as tools for any MCP client.

## Required environment variables

| Variable | Description |
|----------|-------------|
| \`$ACCESS_VAR\` | API token for $PROJECT |

## Setup

\`\`\`bash
npm install --ignore-scripts
npm run build
\`\`\`

## Run (stdio)

\`\`\`bash
$ACCESS_VAR=your-token node dist/index.js
\`\`\`

## Test with MCP Inspector

\`\`\`bash
npx @modelcontextprotocol/inspector@2.21.0 dist/index.js
\`\`\`
README

  cat > "$PROJECT/src/index.ts" <<'TSEOF'
import { McpServer } from "@modelcontextprotocol/server";
import { serveStdio } from "@modelcontextprotocol/server/stdio";
import { z } from "zod";

// TODO: Replace with real API base URL
const API_BASE = ""; // TODO: set the API base URL (scheme and host)
if (!API_BASE) throw new Error("Set API_BASE in src/index.ts before running");
const ACCESS_ENV = "PREFIX_ACCESS";

function accessValue(): string {
  const token = process.env[ACCESS_ENV];
  if (!token) {
    throw new Error(`${ACCESS_ENV} environment variable is required. Add it to your MCP client config.`);
  }
  return token;
}

// One factory serves every client: serveStdio and createMcpHandler build a fresh server
// from it, so keep state that must outlive a request outside the server object.
function buildServer(): McpServer {
  const server = new McpServer({ name: "PROJECT_NAME", version: "1.0.0" });

  // --- List tool: replace with real implementation ---
  server.registerTool(
    "PREFIX_list_items",
    {
      description:
        "Returns a paginated list of items. Supply cursor from a previous response to fetch the next page.",
      inputSchema: z.object({
        limit: z
          .number()
          .int()
          .min(1)
          .max(100)
          .default(20)
          .describe("Max items to return (1–100). Default 20."),
        cursor: z
          .string()
          .optional()
          .describe("Pagination cursor from a previous response."),
      }),
      annotations: { readOnlyHint: true },
    },
    async ({ limit, cursor }) => {
      const params = new URLSearchParams({ limit: String(limit) });
      if (cursor) params.set("cursor", cursor);

      const res = await fetch(`${API_BASE}/items?${params}`, {
        headers: { Authorization: `Bearer ${accessValue()}` },
      });

      if (!res.ok) {
        const body = await res.text();
        throw new Error(
          `PROJECT_NAME API error ${res.status}: ${body.slice(0, 200)}. ` +
            `Check the ${ACCESS_ENV} env var and verify permissions.`
        );
      }

      const data = (await res.json()) as { items: unknown[]; next_cursor?: string };
      return {
        content: [{ type: "text", text: JSON.stringify(data.items, null, 2) }],
        structuredContent: {
          items: data.items,
          next_cursor: data.next_cursor ?? null,
        },
      };
    }
  );

  // --- Get-by-ID tool: replace with real implementation ---
  server.registerTool(
    "PREFIX_get_item",
    {
      description: "Returns a single item by ID.",
      inputSchema: z.object({
        id: z.string().describe("The item ID to retrieve."),
      }),
      annotations: { readOnlyHint: true },
    },
    async ({ id }) => {
      const res = await fetch(`${API_BASE}/items/${encodeURIComponent(id)}`, {
        headers: { Authorization: `Bearer ${accessValue()}` },
      });

      if (!res.ok) {
        const body = await res.text();
        throw new Error(
          `PROJECT_NAME API error ${res.status}: ${body.slice(0, 200)}. ` +
            `Verify item ID '${id}' exists and check ${ACCESS_ENV}.`
        );
      }

      const item = await res.json();
      return {
        content: [{ type: "text", text: JSON.stringify(item, null, 2) }],
        structuredContent: { item },
      };
    }
  );

  return server;
}

// Answers 2026-07-28 clients and older (initialize) clients on the same pipe.
// StdioServerTransport + server.connect() would serve only the older ones.
serveStdio(buildServer);
TSEOF

  # Replace placeholders
  ACCESS_VAR="${PREFIX_UC}_ACCESS"
  sed -i '' \
    -e "s/PROJECT_NAME/$PROJECT/g" \
    -e "s/PREFIX_ACCESS/$ACCESS_VAR/g" \
    -e "s/PREFIX_/${PREFIX}_/g" \
    "$PROJECT/src/index.ts" 2>/dev/null || \
  sed -i \
    -e "s/PROJECT_NAME/$PROJECT/g" \
    -e "s/PREFIX_ACCESS/$ACCESS_VAR/g" \
    -e "s/PREFIX_/${PREFIX}_/g" \
    "$PROJECT/src/index.ts"

  echo "TypeScript skeleton created in ./$PROJECT/"
  echo "Next steps:"
  echo "  1. Replace API_BASE and implement real tools in src/index.ts"
  echo "  2. Run: cd $PROJECT && npm install --ignore-scripts && npm run build"
  echo "  3. Test: npx @modelcontextprotocol/inspector@2.21.0 dist/index.js"

elif [[ "$LANG" == "py" ]]; then
  # --- Python skeleton ---
  ACCESS_VAR="${PREFIX_UC}_ACCESS"

  cat > "$PROJECT/server.py" <<PYEOF
"""$PROJECT MCP server (FastMCP)"""
from __future__ import annotations

import os
import httpx
from fastmcp import FastMCP
from pydantic import BaseModel, Field

mcp = FastMCP("$PROJECT")

# TODO: Replace with real API base URL
API_BASE = ""  # TODO: set the API base URL (scheme and host)
if not API_BASE:
    raise SystemExit("Set API_BASE in server.py before running")
ACCESS_ENV = "$ACCESS_VAR"


def get_token() -> str:
    token = os.environ.get(ACCESS_ENV)
    if not token:
        raise ValueError(f"{ACCESS_ENV} environment variable is required. Add it to your MCP client config.")
    return token


# --- List tool: replace with real implementation ---
class ListItemsInput(BaseModel):
    limit: int = Field(20, ge=1, le=100, description="Max items to return (1-100). Default 20.")
    cursor: str | None = Field(None, description="Pagination cursor from a previous response.")


@mcp.tool()
async def ${PREFIX}_list_items(params: ListItemsInput) -> dict:
    """Returns a paginated list of items. Supply cursor from a previous response for the next page."""
    query: dict[str, str] = {"limit": str(params.limit)}
    if params.cursor:
        query["cursor"] = params.cursor

    async with httpx.AsyncClient() as client:
        res = await client.get(
            f"{API_BASE}/items",
            params=query,
            headers={"Authorization": f"Bearer {get_token()}"},
        )
    if res.is_error:
        raise ValueError(
            f"$PROJECT API error {res.status_code}: {res.text[:200]}. "
            f"Check the {ACCESS_ENV} env var and verify permissions."
        )
    data = res.json()
    return {"items": data.get("items", []), "next_cursor": data.get("next_cursor")}


# --- Get-by-ID tool: replace with real implementation ---
class GetItemInput(BaseModel):
    id: str = Field(..., description="The item ID to retrieve.")


@mcp.tool()
async def ${PREFIX}_get_item(params: GetItemInput) -> dict:
    """Returns a single item by ID."""
    async with httpx.AsyncClient() as client:
        res = await client.get(
            f"{API_BASE}/items/{params.id}",
            headers={"Authorization": f"Bearer {get_token()}"},
        )
    if res.is_error:
        raise ValueError(
            f"$PROJECT API error {res.status_code}: {res.text[:200]}. "
            f"Verify item ID '{params.id}' exists and check {ACCESS_ENV}."
        )
    return res.json()


if __name__ == "__main__":
    mcp.run()
PYEOF

  cat > "$PROJECT/requirements.txt" <<REQS
fastmcp>=4.0.0,<5
pydantic>=2.0.0
httpx>=0.27.0
REQS

  cat > "$PROJECT/README.md" <<README
# $PROJECT MCP Server

An MCP server that exposes $PROJECT as tools for any MCP client.

## Required environment variables

| Variable | Description |
|----------|-------------|
| \`$ACCESS_VAR\` | API token for $PROJECT |

## Setup

\`\`\`bash
python -m venv .venv && source .venv/bin/activate
pip install --only-binary=:all: -r requirements.txt
\`\`\`

## Run (stdio)

\`\`\`bash
$ACCESS_VAR=your-token python server.py
\`\`\`

## Test with MCP Inspector

\`\`\`bash
fastmcp dev inspector server.py
\`\`\`
README

  echo "Python skeleton created in ./$PROJECT/"
  echo "Next steps:"
  echo "  1. Replace API_BASE and implement real tools in server.py"
  echo "  2. Run: cd $PROJECT && pip install --only-binary=:all: -r requirements.txt"
  echo "  3. Test: fastmcp dev inspector server.py"

else
  echo "Unknown language: $LANG (use 'ts' or 'py')" >&2
  exit 1
fi
