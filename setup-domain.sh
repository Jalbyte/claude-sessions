#!/usr/bin/env bash
set -euo pipefail

if [ "${EUID}" -ne 0 ]; then
  echo "Ejecuta este script con sudo:"
  echo "  sudo $0"
  exit 1
fi

echo "==> 1. Verificando /etc/hosts..."
if ! grep -qE '(^|[[:space:]])sessions\.claude([[:space:]]|$)' /etc/hosts; then
  printf '\n127.0.0.1 sessions.claude\n' >> /etc/hosts
  echo "    Agregado: 127.0.0.1 sessions.claude"
else
  echo "    Ya existe sessions.claude en /etc/hosts"
fi

echo "==> 2. Creando anchor /etc/pf.anchors/com.odiador.sesionesclaude..."
printf 'rdr pass on lo0 inet proto tcp from any to 127.0.0.1 port 80 -> 127.0.0.1 port 3847\n' > /etc/pf.anchors/com.odiador.sesionesclaude

echo "==> 3. Actualizando /etc/pf.conf..."
cat <<'EOF' > /etc/pf.conf
#
# Default PF configuration file.
#
# This file contains the main ruleset, which gets automatically loaded
# at startup.  PF will not be automatically enabled, however.  Instead,
# each component which utilizes PF is responsible for enabling and disabling
# PF via -E and -X as documented in pfctl(8).  That will ensure that PF
# is disabled only when the last enable reference is released.
#
# Care must be taken to ensure that the main ruleset does not get flushed,
# as the nested anchors rely on the anchor point defined here. In addition,
# to the anchors loaded by this file, some system services would dynamically 
# insert anchors into the main ruleset. These anchors will be added only when
# the system service is used and would removed on termination of the service.
#
# See pf.conf(5) for syntax.
#

#
# com.apple anchor point
#
scrub-anchor "com.apple/*"
nat-anchor "com.apple/*"
rdr-anchor "com.apple/*"
rdr-anchor "com.odiador.sesionesclaude"
dummynet-anchor "com.apple/*"
anchor "com.apple/*"
load anchor "com.apple" from "/etc/pf.anchors/com.apple"
load anchor "com.odiador.sesionesclaude" from "/etc/pf.anchors/com.odiador.sesionesclaude"
EOF

echo "==> 4. Validando y cargando reglas pf..."
pfctl -nf /etc/pf.conf
pfctl -f /etc/pf.conf
pfctl -e >/dev/null 2>&1 || true

echo "==> 5. Configurando LaunchDaemon para persistencia tras reiniciar..."
cat <<'EOF' > /Library/LaunchDaemons/com.odiador.sesionesclaude.pf.plist
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>com.odiador.sesionesclaude.pf</string>
  <key>ProgramArguments</key>
  <array>
    <string>/bin/sh</string>
    <string>-c</string>
    <string>/sbin/pfctl -f /etc/pf.conf && (/sbin/pfctl -e || true)</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
</dict>
</plist>
EOF
chown root:wheel /Library/LaunchDaemons/com.odiador.sesionesclaude.pf.plist
chmod 644 /Library/LaunchDaemons/com.odiador.sesionesclaude.pf.plist

launchctl bootout system/com.odiador.sesionesclaude.pf 2>/dev/null || true
launchctl bootstrap system /Library/LaunchDaemons/com.odiador.sesionesclaude.pf.plist

echo "==> 6. Verificando http://sessions.claude..."
curl -sI http://sessions.claude | head -n 1
echo "¡Listo! Ya puedes abrir http://sessions.claude en tu navegador."
