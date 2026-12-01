# Guía para hacer Pull Requests

Gracias por contribuir a `claude-sessions`. Este proyecto no tiene dependencias externas en runtime (Node.js estándar + HTML/CSS/JS puro + scripts shell), por lo que mantenerlo simple, rápido y legible es prioridad.

## 1. Flujo de trabajo

1. Actualiza tu rama `main`:
   ```zsh
   git checkout main
   git pull origin main
   ```
2. Crea una rama descriptiva desde `main`:
   - `feat/<nombre>`: nueva funcionalidad (ej. `feat/session-tags`)
   - `fix/<nombre>`: corrección de bugs (ej. `fix/ghostty-focus`)
   - `docs/<nombre>`: documentación o `Makefile`
   ```zsh
   git checkout -b feat/mi-cambio
   ```

## 2. Desarrollo local sin interrumpir el servicio principal

Mientras trabajas, evita tumbar el servidor principal que corre en `3847` usando una instancia aislada:

```zsh
make dev
```

Esto levanta el servidor en **`http://127.0.0.1:3848`** leyendo los mismos archivos locales. Si modificas `server.js`, reinicia `make dev`; los cambios en `index.html` se reflejan al recargar el navegador.

Antes de hacer commit, valida toda la sintaxis:

```zsh
make check
```

## 3. Regla estricta de privacidad

**Nunca** incluyas ni commitees archivos de datos locales ni logs personales:
- `~/.claude/sessions_db.json`
- `~/.claude/session_notes.json`
- `~/.claude/closed_sessions.log`
- `server.log` / `server.err.log`

Revisa siempre `git status` y `git diff --staged` antes de subir.

## 4. Commits y creación del PR

Usa mensajes claros y enfocados:

```zsh
git add <archivos>
git commit -m "feat: agregar tags por sesión en modal y tabla"
git push -u origin feat/mi-cambio
```

Luego crea el Pull Request desde terminal con `gh`:

```zsh
gh pr create --fill
```

O con título y cuerpo explícito:

```zsh
gh pr create \
  --title "feat: soporte de tags por sesión" \
  --body "## Resumen
- Agrega campo \`tags\` en \`session_notes.json\` y \`PATCH /api/sessions/:id/note\`
- Renderiza chips clicables en la tabla y edición en el modal

## Verificación
- [x] \`make check\`
- [x] Probado en \`http://127.0.0.1:3848\`"
```

## 5. Checklist antes de pedir revisión

- [ ] `make check` pasa sin errores (`node --check`, `bash -n`, `zsh -n`, `plutil -lint`).
- [ ] No se agregaron dependencias npm innecesarias ni archivos temporales/logs.
- [ ] Si modificaste `hooks/save-claude-session.sh` o `launchd/com.odiador.sesionesclaude.plist`, recuerda ejecutar `make install` localmente para aplicar los cambios en `~/.local/bin` y `~/Library/LaunchAgents`.
- [ ] Si modificaste endpoints o formato de datos, actualizaste `README.md`.
