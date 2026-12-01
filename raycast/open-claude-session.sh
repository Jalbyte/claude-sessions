#!/usr/bin/env bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Abrir sesión de Claude
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 👻
# @raycast.packageName Claude Sessions
# @raycast.argument1 { "type": "text", "placeholder": "Proyecto, título o vacío = última", "optional": true }

set -euo pipefail

API_BASE="http://127.0.0.1:3847"
QUERY="${1:-}"

SESSIONS_JSON=$(curl -fsS --max-time 3 "${API_BASE}/api/sessions")

SESSION_ID=$(echo "$SESSIONS_JSON" | jq -r --arg q "$QUERY" '
  (.sessions // [])
  | (if ($q | length) > 0 then
       map(select(
         ((.session_name // "") | ascii_downcase | contains($q | ascii_downcase)) or
         ((.project_name // "") | ascii_downcase | contains($q | ascii_downcase)) or
         ((.cwd // "") | ascii_downcase | contains($q | ascii_downcase)) or
         ((.session_id // "") | ascii_downcase | contains($q | ascii_downcase))
       ))
     else
       .
     end)
  | .[0].session_id // empty
')

if [ -z "$SESSION_ID" ]; then
  echo "No se encontró ninguna sesión para: ${QUERY:-<última>}"
  exit 1
fi

RESULT=$(curl -fsS --max-time 5 -X POST "${API_BASE}/api/sessions/${SESSION_ID}/open")
PROJECT=$(echo "$SESSIONS_JSON" | jq -r --arg sid "$SESSION_ID" '.sessions[] | select(.session_id == $sid) | (.session_name // .project_name // .session_id)')

echo "Abriendo ${PROJECT} en Ghostty"
