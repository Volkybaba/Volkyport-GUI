#!/bin/bash
# volky-common.sh — Ortak OS algilama + yardimcilar (dArkOS + AmberELEC + ROCKNIX)
# Kullanim: betik kendi klasorunden source eder:
#   DIR="$(dirname "$0")"; source "$DIR/volky-common.sh"
# Sonra: volky_os_detect, volky_es_stop, volky_es_start, volky_detach kullanilir.
# v3.4 (2026-12-10): volky_detach VOLKY_LOG duzeltmesi + ayri kurtarma betigi.
#   Hata: systemctl stop essway, ES'nin alt sureci olan oyun betigini de
#   olduruyor (cgroup) — volky_es_recover dogrudan cagrilinca stop adiminda
#   betik oluyor, start hic calismiyordu. Cozum: kurtarma volky-es-recover.sh
#   olarak ayri betik, volky_detach (systemd-run transient service) ile
#   essway'den bagimsiz calistirilir. Ayrica VOLKY_LOG hic tanimli degildi,
#   detach redirect hatasi veriyordu — varsayilan /tmp/volky.log eklendi.
# v3.3 (2026-12-10): volky_es_recover artik VOLKY_OS bossa kendi algilar
#   (baslatici volky_os_detect cagirmayi unutsa bile ROCKNIX dali calisir).
#   Hata: archimed-test.sh detect cagirmadigi icin VOLKY_OS bos kaliyor,
#   ROCKNIX dali hic calismiyor, volky_es_start (yalniz chvt 1) Sway'i
#   duzeltmiyordu — DOSBox cikisi siyah ekran.
# v3.2 (2026-12-10): volky_es_recover duzeltmesi — ROCKNIX'te ES calisiyor
#   olsa bile Sway takili kalabildigi icin erken cikis kaldirildi; ROCKNIX'te
#   her zaman tam restart (essway durdur + sway/ES oldur + essway baslat).
#   Hata: pgrep ES bulunca yalniz chvt 1 yapip donuyordu, Sway takili kaliyordu.
# v3.1 (2026-12-10): volky_es_recover eklendi — ROCKNIX'te oyun cikisi ES
#   donmezse Sway'i tamamen oldurup essway'i sifirdan baslatir
#   (servis restart yetmiyor; DOSBox-Staging cikisi Sway'i takili birakti).
# v3 (2026-12-09): ROCKNIX destegi eklendi.
#   - ROCKNIX os-release'de OS_NAME="ROCKNIX"; ES servisi essway.service;
#     /storage/.config/distribution YOK (AmberELEC'ten ayirir); root kullanici.
#   - volky_es_start artik ES zaten calisiyorsa bile chvt 1 yapar
#     (AquaNox v19: Xorg sonrasi siyah ekran duzeltmesi).
#   - volky_detach gorece yolu mutlak yola cevirir
#     (systemd-run gorece yol bulamaz).
# v2 (2026-12-08): OS algilama duzeltildi — /storage/.config dizin varligi
# dArkOS'ta da dogru oldugu icin yanlislikla AmberELEC algiliyordu (v1 hatasi).
# Simdi: os-release + mountpoint kontrolu kullaniliyor.

# --- OS algila ---
# ROCKNIX: os-release'de ROCKNIX yazar; ES servisi essway.service.
# AmberELEC: os-release'de AmberELEC yazar, VEYA /storage gercek mount + distribution klasoru var.
# dArkOS: /opt/system var, os-release Debian.
# ES servis adi OS'e gore degisir: ROCKNIX essway.service, AmberELEC emustation.service, dArkOS emulationstation.service.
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
  # Bilinmeyen: dArkOS varsay
  VOLKY_OS="darkos"
  VOLKY_ROMS="/roms2"
  VOLKY_PORTS="/roms2/ports"
  VOLKY_TOOLS="/roms2/tools"
  VOLKY_SUDO="sudo -n"
  VOLKY_USER="$(id -un)"
  VOLKY_ES_SERVICE="emulationstation.service"
fi

# --- PortMaster control.txt bul ---
volky_find_control() {
  local c=""
  if [ "$VOLKY_OS" = "amberelec" ] || [ "$VOLKY_OS" = "rocknix" ]; then
    for c in "$VOLKY_TOOLS/PortMaster/control.txt" "$VOLKY_PORTS/PortMaster/control.txt" "/opt/system/Tools/PortMaster/control.txt"; do
      [ -f "$c" ] && { echo "$c"; return 0; }
    done
  else
    for c in "/opt/system/Tools/PortMaster/control.txt" "/opt/tools/PortMaster/control.txt" "$VOLKY_PORTS/PortMaster/control.txt" "$VOLKY_TOOLS/PortMaster/control.txt"; do
      [ -f "$c" ] && { echo "$c"; return 0; }
    done
  fi
  return 1
}

# --- ES durdur / baslat ---
# AmberELEC'te servis adi emustation.service (emulationstation.service yok).
# ROCKNIX'te essway.service. systemctl stop dogru servisi durdurur ve
# yeniden baslamayi engeller; sureci dogrudan oldurmek servisin (Restart)
# onu geri getirmesine yol acar.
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
  # ES zaten calisiyorsa bile chvt 1 yap (Xorg sonrasi siyah ekran duzeltmesi).
  if pgrep -f "/usr/bin/emulationstation" >/dev/null 2>&1; then
    $VOLKY_SUDO chvt 1 2>/dev/null
    return 0
  fi
  $VOLKY_SUDO systemctl start "$VOLKY_ES_SERVICE" 2>/dev/null
  $VOLKY_SUDO chvt 1 2>/dev/null
}

# --- ES kurtarma (oyun cikisi ES donmezse) ---
# ROCKNIX: Wayland oyunu (DOSBox-Staging vb.) cikisi Sway'i takili birakabiliyor;
# ES sureci yok, essway servisi "activating" dongusunde kaliyor, EGL baslamiyor.
# Servis restart yetmez — Sway'i tamamen oldurup essway'i sifirdan baslatmak gerekir.
# dArkOS/AmberELEC'te bu dal calismaz, yalniz volky_es_start yapilir.
# Kullanim: oyun bitince `volky_es_recover` cagir.
volky_es_recover() {
  sleep 3
  [ -z "$VOLKY_OS" ] && volky_os_detect
  if [ "$VOLKY_OS" = "rocknix" ]; then
    # ROCKNIX: Sway oyun cikisinda takili kalabilir; ES calisiyor olsa bile
    # tam restart gerekir (erken cikis Sway'i oldurmedigi icin siyah ekran).
    $VOLKY_SUDO systemctl stop "$VOLKY_ES_SERVICE" 2>/dev/null
    pkill -9 sway 2>/dev/null
    pkill -9 -f "/usr/bin/emulationstation" 2>/dev/null
    sleep 3
    $VOLKY_SUDO systemctl start "$VOLKY_ES_SERVICE" 2>/dev/null
    return 0
  fi
  if pgrep -f "/usr/bin/emulationstation" >/dev/null 2>&1; then
    $VOLKY_SUDO chvt 1 2>/dev/null
    return 0
  fi
  volky_es_start
}

# --- Ayri calistir (ES durunca olmemek icin transient service) ---
# Kullanim: volky_detach "$0" --detached [diger argumanlar]
# Cagiran betik --detached degilse bunu cagirip cikmali.
# Gorece yol mutlak yola cevrilir (systemd-run gorece yol bulamaz).
volky_detach() {
  local unit="volky-run-$(date +%s)"
  local script_abs
  local log="${VOLKY_LOG:-/tmp/volky.log}"
  script_abs="$(readlink -f "$1" 2>/dev/null || echo "$1")"
  shift
  if [ "$VOLKY_OS" = "amberelec" ] || [ "$VOLKY_OS" = "rocknix" ]; then
    systemd-run --unit="$unit" -- bash "$script_abs" "$@" >> "$log" 2>&1
  else
    sudo -n systemd-run --unit="$unit" --uid="$VOLKY_USER" -- bash "$script_abs" "$@" >> "$log" 2>&1
  fi
  return $?
}
