#!/usr/bin/env bash
set -euo pipefail
: "${WEDS_MCP_TOKEN:?Set WEDS_MCP_TOKEN first}"

curl -sS -X POST https://app.weds.se/mcp \
  -H "Authorization: Bearer ${WEDS_MCP_TOKEN}" \
  -H "Content-Type: application/json" \
  -H "Accept: application/json, text/event-stream" \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}'
