#!/bin/bash
# volky-es-recover.sh — ES kurtarma, ayri transient service olarak calisir.
# Dogrudan oyun betiginden CAGRILMAZ: systemctl stop essway, ES'nin alt
# sureci olan oyun betigini de oldurur (systemd cgroup). Bu betik
# volky_detach ile systemd-run transient servisi olarak baslatilir ve
# essway'den bagimsiz oldugu icin stop/start adimlarini tamamlayabilir.
# Kullanim (oyun betiginden):
#   source volky-common.sh; volky_os_detect
#   volky_detach /storage/roms/ports/volky-es-recover.sh
DIR="$(dirname "$0")"
[ -f "$DIR/volky-common.sh" ] && source "$DIR/volky-common.sh"
volky_os_detect
sleep 3
if [ "$VOLKY_OS" = "rocknix" ]; then
  # Sway oyun cikisinda takili kalabilir; tam restart gerekir.
  $VOLKY_SUDO systemctl stop "$VOLKY_ES_SERVICE" 2>/dev/null
  pkill -9 sway 2>/dev/null
  pkill -9 -f "/usr/bin/emulationstation" 2>/dev/null
  sleep 3
  $VOLKY_SUDO systemctl start "$VOLKY_ES_SERVICE" 2>/dev/null
else
  volky_es_start
fi
