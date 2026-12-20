#!/bin/sh
# Seed /data/server-init.cfg once (yours afterwards), then run the server with /data as its home.
set -eu
if [ ! -f /data/server-init.cfg ]; then
  cat > /data/server-init.cfg <<'CFG'
// Sauerbraten server settings (read at start). Ports: serverport (game) and serverport+1 (info).
serverdesc "PyroLAN Sauerbraten"
serverport 28785
maxclients 16
updatemaster 1
publicserver 0
serverbotlimit 8
CFG
fi
# shellcheck disable=SC2086
exec stdbuf -oL -eL /opt/sauer/sauer_server -q/data $EXTRA_ARGS
