#!/bin/sh
# MCP do Anytype para o OpenCode deste projeto. Fala com a API da racknerd pelo
# tunel em 127.0.0.1:31012. A chave fica em ~/.config/opencode-secrets, fora do repo.
set -eu
f="$HOME/.config/opencode-secrets/anytype.token"
[ -r "$f" ] || { echo "token do Anytype ausente: $f" >&2; exit 1; }
token=$(cat "$f")
export ANYTYPE_API_BASE_URL="http://127.0.0.1:31012"
export OPENAPI_MCP_HEADERS="{\"Authorization\":\"Bearer $token\",\"Anytype-Version\":\"2025-11-08\"}"
exec npx -y @anyproto/anytype-mcp
