#!/usr/bin/env node
'use strict';

// Cross-platform port of save-claude-session.sh (no bash/jq needed, e.g. on Windows).
// Reads the SessionEnd JSON from stdin and upserts ~/.claude/sessions_db.json.

const fs = require('node:fs');
const path = require('node:path');
const os = require('node:os');

const CLAUDE_DIR = path.join(os.homedir(), '.claude');
const LOG_FILE = path.join(CLAUDE_DIR, 'closed_sessions.log');
const DB_FILE = path.join(CLAUDE_DIR, 'sessions_db.json');

let input = {};
try {
  input = JSON.parse(fs.readFileSync(0, 'utf8') || '{}');
} catch {
  process.exit(0);
}

const sessionId = input.session_id || '';
if (!sessionId) process.exit(0);
const cwd = input.cwd || '';
const reason = input.reason || '';
const now = new Date();

fs.mkdirSync(CLAUDE_DIR, { recursive: true });
fs.appendFileSync(
  LOG_FILE,
  `[${now.toLocaleString('sv')}] Ruta: ${cwd} | Session ID: ${sessionId} | Motivo: ${reason} | Comando: claude --resume ${sessionId}\n`
);

let db = {};
try {
  const parsed = JSON.parse(fs.readFileSync(DB_FILE, 'utf8'));
  if (parsed && typeof parsed === 'object' && !Array.isArray(parsed)) db = parsed;
} catch {
  // Missing or corrupt DB: start fresh, same as the bash hook
}

db[sessionId] = {
  session_id: sessionId,
  cwd,
  project_name: cwd ? path.basename(cwd) : 'unknown',
  last_closed_at: now.toISOString().replace(/\.\d{3}Z$/, 'Z'),
  close_count: (Number(db[sessionId] && db[sessionId].close_count) || 0) + 1,
  reason,
};

const tmpFile = `${DB_FILE}.tmp.${process.pid}`;
fs.writeFileSync(tmpFile, JSON.stringify(db, null, 2) + '\n', 'utf8');
fs.renameSync(tmpFile, DB_FILE);
