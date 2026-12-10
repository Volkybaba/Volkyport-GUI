#!/bin/bash
# Archimedean Dynasty (DOS) - Massive Development / Blue Byte, 1996
# v2-rocknix-test — volky-common v3 gomulu (dArkOS + AmberELEC + ROCKNIX).
# DOSBox pakete dahil (kurulum gerekmez) + gptokeyb.
# Oyun AD2.EXE ile baslar. CD imaji D: olarak baglanir.
# ROCKNIX: /usr/lib/gl4es libGL kullanilir (sistem libGL.so.1.7.0 bozuk,
# karakter aygiti). ES durdurulmadan denenir (Wayland coklu istemciye izin
# verir); olmazsa ES durdurulup tekrar denenir.

# --- volky-common.sh (gomulu, v3) ---
# volky-common.sh — Ortak OS algilama + yardimcilar (dArkOS + AmberELEC + ROCKNIX)
if grep -qi rocknix /etc/os-release 2>/dev/null; then
  VOLKY_OS="rocknix"
  VOLKY_ROMS="/storage/roms"
  VOLKY_PORTS="/storage/roms/ports"
  VOLKY_TOOLS="/storage/roms/tools"
  VOLKY_SUDO=""
  VOLKY_USER="root"
  VOLKY_ES_SERVICE="essway.service"
elif grep -qi amberelec /etc/os-release 2>/dev/null; then
  VOLKY_OS="amberelec"
  VOLKY_ROMS="/storage/roms"
  VOLKY_PORTS="/storage/roms/ports"
  VOLKY_TOOLS="/storage/roms/tools"
  VOLKY_SUDO=""
  VOLKY_USER="root"
  VOLKY_ES_SERVICE="emustation.service"
elif mountpoint -q /storage 2>/dev/null && [ -d /storage/.config/distribution ]; then
  VOLKY_OS="amberelec"
  VOLKY_ROMS="/storage/roms"
  VOLKY_PORTS="/storage/roms/ports"
  VOLKY_TOOLS="/storage/roms/tools"
  VOLKY_SUDO=""
  VOLKY_USER="root"
  VOLKY_ES_SERVICE="emustation.service"
elif [ -d /opt/system ]; then
  VOLKY_OS="darkos"
  VOLKY_ROMS="/roms2"
  VOLKY_PORTS="/roms2/ports"
  VOLKY_TOOLS="/roms2/tools"
  VOLKY_SUDO="sudo -n"
  VOLKY_USER="$(id -un)"
  VOLKY_ES_SERVICE="emulationstation.service"
else
  VOLKY_OS="darkos"
  VOLKY_ROMS="/roms2"
  VOLKY_PORTS="/roms2/ports"
  VOLKY_TOOLS="/roms2/tools"
  VOLKY_SUDO="sudo -n"
  VOLKY_USER="$(id -un)"
  VOLKY_ES_SERVICE="emulationstation.service"
fi
volky_find_control() {
  local c=""
  if [ "$VOLKY_OS" = "amberelec" ] || [ "$VOLKY_OS" = "rocknix" ]; then
    for c in "$VOLKY_TOOLS/Volkyport/control.txt" "$VOLKY_PORTS/Volkyport/control.txt" "$VOLKY_TOOLS/PortMaster/control.txt" "$VOLKY_PORTS/PortMaster/control.txt" "/storage/.config/PortMaster/control.txt"; do
      [ -f "$c" ] && { echo "$c"; return 0; }
    done
  else
    for c in "/opt/system/Tools/Volkyport/control.txt" "/opt/system/Tools/PortMaster/control.txt" "/opt/tools/PortMaster/control.txt" "$VOLKY_PORTS/PortMaster/control.txt" "$VOLKY_TOOLS/PortMaster/control.txt"; do
      [ -f "$c" ] && { echo "$c"; return 0; }
    done
  fi
  return 1
}
volky_es_stop() {
  $VOLKY_SUDO systemctl stop "$VOLKY_ES_SERVICE" 2>/dev/null
  sleep 1
  if pgrep -f "/usr/bin/emulationstation" >/dev/null 2>&1; then
    pkill -TERM -f "/usr/bin/emulationstation" 2>/dev/null
    sleep 2
    if pgrep -f "/usr/bin/emulationstation" >/dev/null 2>&1; then
      pkill -KILL -f "/usr/bin/emulationstation" 2>/dev/null
      sleep 1
    fi
  fi
}
volky_es_start() {
  if pgrep -f "/usr/bin/emulationstation" >/dev/null 2>&1; then
    $VOLKY_SUDO chvt 1 2>/dev/null
    return 0
  fi
  $VOLKY_SUDO systemctl start "$VOLKY_ES_SERVICE" 2>/dev/null
  $VOLKY_SUDO chvt 1 2>/dev/null
}
# --- volky-common son ---

CONTROL_TXT="$(volky_find_control)"
if [ -n "$CONTROL_TXT" ]; then
  source "$CONTROL_TXT"
fi
get_controls 2>/dev/null

GAMEDIR="$VOLKY_PORTS/archimed"
cd "$GAMEDIR" || exit 1

LOGFILE="$GAMEDIR/log.txt"
echo "=== Archimedean Dynasty v2-rocknix-test $(date) OS=$VOLKY_OS ===" > "$LOGFILE"
echo "GAMEDIR=$GAMEDIR CONTROL=$CONTROL_TXT" >> "$LOGFILE"

$VOLKY_SUDO chmod 666 /dev/tty0 2>/dev/null
$VOLKY_SUDO chmod 666 /dev/uinput 2>/dev/null

# DOSBox pakete dahil: archimed/dosbox/dosbox + archimed/lib/*
DOSBOX_BIN=""
if [ -x "$GAMEDIR/dosbox/dosbox" ]; then
  DOSBOX_BIN="$GAMEDIR/dosbox/dosbox"
  export LD_LIBRARY_PATH="$GAMEDIR/lib:$LD_LIBRARY_PATH"
elif command -v dosbox >/dev/null 2>&1; then
  DOSBOX_BIN="$(command -v dosbox)"
elif [ -x /usr/bin/dosbox ]; then
  DOSBOX_BIN="/usr/bin/dosbox"
fi

if [ -z "$DOSBOX_BIN" ]; then
  echo "HATA: DOSBox bulunamadi" | tee -a "$LOGFILE"
  sleep 4
  exit 1
fi

# ROCKNIX: sistem libGL.so.1.7.0 bozuk (karakter aygiti); gl4es kullan.
if [ "$VOLKY_OS" = "rocknix" ] && [ -f /usr/lib/gl4es/libGL.so.1 ]; then
  export LD_LIBRARY_PATH="/usr/lib/gl4es:$LD_LIBRARY_PATH"
  echo "ROCKNIX gl4es libGL kullaniliyor" >> "$LOGFILE"
fi

# ROCKNIX: Wayland video surucusu (KMSDRM yok).
if [ "$VOLKY_OS" = "rocknix" ]; then
  export SDL_VIDEODRIVER=wayland
  export SDL_AUDIODRIVER=alsa
  [ -z "$WAYLAND_DISPLAY" ] && export WAYLAND_DISPLAY=wayland-1
  [ -z "$XDG_RUNTIME_DIR" ] && export XDG_RUNTIME_DIR=/var/run/0-runtime-dir
fi

echo "DOSBox=$DOSBOX_BIN" >> "$LOGFILE"
DOSBOX_NAME="$(basename "$DOSBOX_BIN")"

export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"

GPTOKEYB_BIN="${GPTOKEYB:-$VOLKY_PORTS/Volkyport/gptokeyb}"
# GPTOKEYB control.txt'de "sudo ... gptokeyb" seklinde olabilir; ROCKNIX'te sudo yok.
if [ "$VOLKY_OS" = "rocknix" ]; then
  GPTOKEYB_BIN="$VOLKY_PORTS/Volkyport/gptokeyb"
fi

if [ -x "$GPTOKEYB_BIN" ]; then
  "$GPTOKEYB_BIN" "$DOSBOX_NAME" -c "$GAMEDIR/archimed.gptk" &
  echo "gptokeyb pid $! name=$DOSBOX_NAME" >> "$LOGFILE"
  sleep 0.3
fi

"$DOSBOX_BIN" -conf "$GAMEDIR/archimed.conf" -exit 2>&1 | tee -a "$LOGFILE"

pkill -9 -f gptokeyb 2>/dev/null
if [ "$VOLKY_OS" = "darkos" ]; then
  $VOLKY_SUDO systemctl restart oga_events 2>/dev/null
fi
volky_es_start
printf "\033c" >> /dev/tty0 2>/dev/null
echo "=== end $(date) ===" >> "$LOGFILE"
