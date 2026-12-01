# Claude Sessions Dashboard

Dashboard web local para gestionar sesiones de Claude Code en macOS, accesible en `http://sessions.claude`.

## Estructura

- `server.js`: Servidor HTTP en Node.js puro (`127.0.0.1:3847`).
  - Lee `~/.claude/sessions_db.json` y enriquece cada sesión con su `session_name` (`customTitle` / `aiTitle` / `agentName`) y `cwd` original desde `~/.claude/projects/*/*.jsonl`.
  - Detecta sesiones activas en tiempo real (`ps` + `lsof`).
  - Expone `POST /api/sessions/:id/open` para enfocar la pestaña existente en Ghostty o abrir una nueva vía AppleScript.
- `index.html`: Interfaz web oscura en formato tabla (ordenable, filtrable por estado, agrupable por proyecto, búsqueda y atajos `/` y `R`).
- `open-session.sh`: Wrapper `#!/bin/zsh -il` para preservar el `PATH` (`nvm`, `npx`, `ccstatusline`) al abrir sesiones en Ghostty.
- `setup-domain.sh`: Configura `/etc/hosts` (`127.0.0.1 sessions.claude`) y redirección `pfctl` (`80 -> 3847`) persistente en macOS.
- `raycast/open-claude-session.sh`: Script Command para Raycast.
- `hooks/save-claude-session.sh`: Copia de referencia del hook `SessionEnd` instalado en `~/.local/bin/save-claude-session.sh`.
- `launchd/com.odiador.sesionesclaude.plist`: Copia de referencia del `LaunchAgent` instalado en `~/Library/LaunchAgents/`.

## Instalación rápida

1. Copiar `hooks/save-claude-session.sh` a `~/.local/bin/save-claude-session.sh` (`chmod +x`) y configurarlo en el hook `SessionEnd` de `~/.claude/settings.json`.
2. Copiar `launchd/com.odiador.sesionesclaude.plist` a `~/Library/LaunchAgents/` y cargarlo:
   ```zsh
   launchctl bootstrap "gui/$(id -u)" ~/Library/LaunchAgents/com.odiador.sesionesclaude.plist
   ```
3. Configurar el dominio local `http://sessions.claude`:
   ```zsh
   sudo ~/.claude/session-dashboard/setup-domain.sh
   ```
4. (Opcional) En Raycast: **Extensions → Add Script Directory** → `~/.claude/session-dashboard/raycast`.

## Windows

En Windows el servidor detecta las sesiones activas leyendo `~/.claude/sessions/<pid>.json` (lo escribe Claude Code) en lugar de `ps` + `lsof`, y el botón **Abrir** lanza una pestaña nueva de Windows Terminal (`wt.exe`). Requisitos: Node.js, Windows Terminal y `claude` en el `PATH`.

1. Registrar el hook `SessionEnd` en `%USERPROFILE%\.claude\settings.json` con la versión en Node (no necesita bash ni `jq`):
   ```json
   {
     "hooks": {
       "SessionEnd": [
         { "hooks": [{ "type": "command", "command": "node C:/ruta/a/claude-sessions/hooks/save-claude-session.js" }] }
       ]
     }
   }
   ```
2. Iniciar el servidor y abrir `http://127.0.0.1:3847`:
   ```powershell
   node server.js
   ```

Limitaciones: una sesión que ya está activa no se puede enfocar (Windows Terminal no permite buscar pestañas por título), así que **Abrir** solo avisa de que ya está abierta. `setup-domain.sh`, `launchd/` y `raycast/` son solo para macOS.
