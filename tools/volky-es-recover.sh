#!/bin/bash
# volky-es-recover.sh — ES kurtarma izleyicisi (watcher).
# Oyun BASLAMADAN ayri oturumda (setsid) baslatilir; DOSBox bitene kadar
# bekler, sonra ES'yi dondurur. Oyun betiginin kendisi DOSBox bitince
# ES tarafindan oldurulebildigi icin kurtarma betik icinde degil, burada
# ayri surecte calisir.
# Kullanim (oyun betiginden, DOSBox calismadan ONCE):
#   setsid nohup /storage/roms/ports/volky-es-recover.sh >/tmp/volky-recover.log 2>&1 < /dev/null &
DIR="$(dirname "$0")"
[ -f "$DIR/volky-common.sh" ] && source "$DIR/volky-common.sh"
volky_os_detect
# 1) DOSBox baslasin diye bekle (en fazla 30 sn).
for i in $(seq 1 15); do
  pgrep -f "dosbox" >/dev/null 2>&1 && break
  sleep 2
done
# 2) DOSBox bitene kadar bekle (en fazla ~10 dk).
for i in $(seq 1 300); do
  pgrep -f "dosbox" >/dev/null 2>&1 || break
  sleep 2
done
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
