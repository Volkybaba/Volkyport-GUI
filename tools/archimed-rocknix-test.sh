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

# ES donus kontrolu: DOSBox cikisi Sway'i takili birakabiliyor (2026-12-09).
# ES calismiyorsa Sway'i tamamen oldurup essway'i sifirdan baslat.
sleep 3
if ! pgrep -x emulationstation >/dev/null 2>&1; then
  echo "ES yok, Sway kurtarma yapiliyor" >> "$LOGFILE"
  systemctl stop essway.service 2>/dev/null
  pkill -9 sway 2>/dev/null
  pkill -9 emulationstation 2>/dev/null
  sleep 3
  systemctl start essway.service 2>/dev/null
fi

echo "=== end $(date) ===" >> "$LOGFILE"
