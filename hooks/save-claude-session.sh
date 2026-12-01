#!/usr/bin/env bash

# Lee el JSON que envía Claude Code al cerrarse
INPUT=$(cat)

SESSION_ID=$(echo "$INPUT" | jq -r '.session_id // empty')
CWD=$(echo "$INPUT" | jq -r '.cwd // empty')
REASON=$(echo "$INPUT" | jq -r '.reason // empty')
TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")
ISO_TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# Archivos de historial
LOG_FILE="$HOME/.claude/closed_sessions.log"
DB_FILE="$HOME/.claude/sessions_db.json"

if [ -n "$SESSION_ID" ]; then
  echo "[$TIMESTAMP] Ruta: $CWD | Session ID: $SESSION_ID | Motivo: $REASON | Comando: claude --resume $SESSION_ID" >> "$LOG_FILE"

  PROJECT_NAME="unknown"
  if [ -n "$CWD" ]; then
    PROJECT_NAME=$(basename "$CWD")
  fi

  mkdir -p "$(dirname "$DB_FILE")"
  if [ ! -f "$DB_FILE" ] || ! jq -e 'type == "object"' "$DB_FILE" >/dev/null 2>&1; then
    printf '{}' > "$DB_FILE"
  fi

  TMP_FILE=$(mktemp "${DB_FILE}.tmp.XXXXXX")
  if jq \
    --arg sid "$SESSION_ID" \
    --arg cwd "$CWD" \
    --arg proj "$PROJECT_NAME" \
    --arg ts "$ISO_TIMESTAMP" \
    --arg reason "$REASON" \
    '.[$sid] = {
      session_id: $sid,
      cwd: $cwd,
      project_name: $proj,
      last_closed_at: $ts,
      close_count: (((.[$sid].close_count) // 0) + 1),
      reason: $reason,
      note: (.[$sid].note // "")
    }' "$DB_FILE" > "$TMP_FILE"; then
    mv "$TMP_FILE" "$DB_FILE"
  else
    rm -f "$TMP_FILE"
    exit 1
  fi
fi
