#!/bin/bash
# Archimedean Dynasty - ROCKNIX sade test baslaticisi (v3-sade).
# control.txt / volky-common / SDL_GAMECONTROLLERCONFIG YOK.
# DOSBox-Staging (SDL2/Wayland) + gl4es libGL + gptokeyb.
# ES durdurulmaz (Wayland coklu istemciye izin verir).

GAMEDIR="/storage/roms/ports/archimed"
cd "$GAMEDIR" || exit 1

LOGFILE="$GAMEDIR/log.txt"
echo "=== Archimedean v3-sade $(date) ===" > "$LOGFILE"

export LD_LIBRARY_PATH="$GAMEDIR/lib:/usr/lib/gl4es"
export SDL_VIDEODRIVER=wayland
export SDL_AUDIODRIVER=alsa
[ -z "$WAYLAND_DISPLAY" ] && export WAYLAND_DISPLAY=wayland-1
[ -z "$XDG_RUNTIME_DIR" ] && export XDG_RUNTIME_DIR=/var/run/0-runtime-dir

DOSBOX_BIN="$GAMEDIR/dosbox/dosbox"
[ -x "$DOSBOX_BIN" ] || { echo "HATA: DOSBox yok" >> "$LOGFILE"; exit 1; }

GPTOKEYB_BIN="/storage/roms/ports/Volkyport/gptokeyb"
if [ -x "$GPTOKEYB_BIN" ] && [ -f "$GAMEDIR/archimed.gptk" ]; then
  "$GPTOKEYB_BIN" dosbox -c "$GAMEDIR/archimed.gptk" &
  GPTK_PID=$!
  echo "gptokeyb pid $GPTK_PID" >> "$LOGFILE"
  sleep 1
fi

"$DOSBOX_BIN" -conf "$GAMEDIR/archimed-rocknix.conf" -exit >> "$LOGFILE" 2>&1

[ -n "$GPTK_PID" ] && kill "$GPTK_PID" 2>/dev/null

# ES donus kurtarma: volky-es-recover.sh ayri transient service olarak
# calistirilir (volky_detach). Dogrudan cagrilirsa systemctl stop essway
# oyun betigini de oldurur (cgroup), start hic calismaz.
# volky-common kaynagi: /storage/roms/ports/volky-common.sh (v3.4+)
if [ -f /storage/roms/ports/volky-common.sh ]; then
  source /storage/roms/ports/volky-common.sh
  volky_os_detect
  if [ -f /storage/roms/ports/volky-es-recover.sh ]; then
    volky_detach /storage/roms/ports/volky-es-recover.sh
  else
    volky_es_recover
  fi
fi

echo "=== end $(date) ===" >> "$LOGFILE"
