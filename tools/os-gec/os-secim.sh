#!/bin/bash
echo "$(date) basladi args=$* tty=$(tty)" >> /tmp/os-secim.log 2>/dev/null; trap 'echo "$(date) cikis rc=$?" >> /tmp/os-secim.log' EXIT
export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8
for db in /opt/system/volky-tools/gamecontrollerdb.txt /storage/.config/volky-tools/gamecontrollerdb.txt /storage/.config/modules/gamecontrollerdb.txt /userdata/roms/tools/gamecontrollerdb.txt /media/volky/ports/Volkyport/gamecontrollerdb.txt /storage/roms/ports/Volkyport/gamecontrollerdb.txt /roms2/ports/Volkyport/gamecontrollerdb.txt /storage/games-external/ports/Volkyport/gamecontrollerdb.txt; do [ -f "$db" ] && export SDL_GAMECONTROLLERCONFIG_FILE="$db" && break; done
# OS Secimi - 4 OS + Yedek
# Calistigi OS'i algilar, DEFAULT'u degistirir, OS'e uygun reset atar.

# --- OS algila ---
if [ -d /userdata/roms ]; then OS=batocera
elif [ -f /storage/.config/system/configs/system.cfg ]; then OS=rocknix
elif [ -d /storage/.config/distribution ]; then OS=amber
else OS=darkos; fi
if [ "$OS" = darkos ] && [ -z "$VOLKY_DETACH" ] && grep -q "<path>/roms[23]/" /etc/emulationstation/es_systems.cfg; then sudo rm -f /tmp/os-secim.log /tmp/os-err.log /tmp/os-choice.txt; sudo systemd-run --no-block --unit=volky-os-secim --collect -E VOLKY_DETACH=1 /bin/bash "$0" >/dev/null 2>&1; exit 0; fi
if [ "$OS" = darkos ] && grep -q "<path>/roms[23]/" /etc/emulationstation/es_systems.cfg; then bash "/opt/system/Advanced/Switch to Main SD for Roms.sh"; sleep 3; sudo systemctl stop emulationstation; VOLKY_AUTO=1 bash "$0"; sudo systemctl start emulationstation; exit 0; fi

# --- gamepad ---
SUDO=""; [ "$OS" = darkos ] && SUDO=sudo
for g in /opt/system/volky-tools/gptokeyb /storage/.config/volky-tools/gptokeyb /storage/.config/modules/gptokeyb /userdata/roms/tools/gptokeyb /storage/games-external/ports/Volkyport/gptokeyb /roms2/ports/Volkyport/gptokeyb /storage/roms/ports/Volkyport/gptokeyb /media/volky/ports/Volkyport/gptokeyb; do
  [ -x "$g" ] && { $SUDO "$g" dialog -c "$(dirname "$g")/os-secim.gptk" > /tmp/gptk.log 2>&1 & break; }
done
sleep 0.3

# --- menu ---
clear
sleep 2
for sf in /opt/system/volky-tools/setfont /storage/.config/volky-tools/setfont /usr/bin/setfont /roms2/tools/setfont /storage/roms/tools/setfont /media/volky/tools/setfont /storage/games-external/tools/setfont; do [ -x "$sf" ] && SETFONT=$sf && break; done
for ff in /opt/system/volky-tools/Lat7-TerminusBold28x14.psf.gz /storage/.config/volky-tools/Lat7-TerminusBold28x14.psf.gz /usr/share/consolefonts/Lat7-TerminusBold28x14.psf.gz /roms2/tools/Lat7-TerminusBold28x14.psf.gz /storage/roms/tools/Lat7-TerminusBold28x14.psf.gz /media/volky/tools/Lat7-TerminusBold28x14.psf.gz /storage/games-external/tools/Lat7-TerminusBold28x14.psf.gz; do [ -f "$ff" ] && FONT=$ff && break; done
$SUDO "$SETFONT" "$FONT" 2>/dev/null
for m in /opt/system/volky-tools/os-menu.py /storage/.config/volky-tools/os-menu.py /storage/.config/modules/os-menu.py /userdata/roms/tools/os-menu.py /roms2/tools/os-menu.py /storage/roms/tools/os-menu.py /media/volky/tools/os-menu.py /storage/games-external/tools/os-menu.py; do
  [ -f "$m" ] && MENU=$m && break
done
if [ "$OS" = darkos ]; then grep -q " /roms2 " /proc/mounts || { [ -e /dev/disk/by-uuid/46B6-9500 ] && sudo mount -o uid=1000,gid=1000 /dev/disk/by-uuid/46B6-9500 /roms2 2>/dev/null; }; grep -q " /roms3 " /proc/mounts || { [ -e /dev/disk/by-uuid/0B12-2465 ] && sudo mount -o uid=1000,gid=1000 /dev/disk/by-uuid/0B12-2465 /roms3 2>/dev/null; }; fi
SD3=0; grep -q " /roms3 " /proc/mounts && SD3=1; [ -e /dev/disk/by-uuid/0B12-2465 ] && SD3=1; SD2=0; [ -d /roms2/tools ] && SD2=1; [ -d /media/volky/tools ] && SD2=1; [ -d /storage/games-external/tools ] && SD2=1; [ -e /dev/disk/by-uuid/46B6-9500 ] && grep -q ' /storage/roms ' /proc/mounts && [ -d /storage/roms/tools ] && SD2=1
{ [ "$OS" = batocera ] || [ "$OS" = rocknix ]; } && { mkdir -p /tmp/volky-easy; grep -q " /tmp/volky-easy " /proc/mounts || mount /dev/disk/by-uuid/6B5F-7C97 /tmp/volky-easy 2>/dev/null; }
LAST=$(ls -t /tmp/volky-easy/yedek-tripleboot/boot-p3-*.tar /userdata/roms/yedek-tripleboot/boot-p3-*.tar /roms/yedek-tripleboot/boot-p3-*.tar /roms2/yedek-tripleboot/boot-p3-*.tar /storage/roms/yedek-tripleboot/boot-p3-*.tar /media/volky/yedek-tripleboot/boot-p3-*.tar /storage/games-external/yedek-tripleboot/boot-p3-*.tar 2>/dev/null | head -1)
INFO=""; [ -n "$LAST" ] && INFO="Son yedek: $(basename "$LAST" | sed 's/boot-p3-//;s/.tar//') $(du -sh "$(dirname "$LAST")" 2>/dev/null | cut -f1)"
if [ "$OS" = batocera ]; then xterm -fullscreen -fa monospace -fs 17 -bg blue -fg white -e sh -c "python3 /userdata/roms/tools/os-menu-ansi.py '$OS' '$SD3' '$INFO' '$SD2' 2>/tmp/os-err.log; sleep 2"; OUT=$(cat /tmp/os-choice.txt); elif [ "$OS" = rocknix ]; then foot -F --override=colors.background=0000aa --override=colors.regular4=0000aa --override=colors.bright4=0000aa --override=colors.foreground=ffffff -f monospace:size=18 sh -c "python3 '$MENU' '$OS' '$SD3' '$INFO' '$SD2' 2>/tmp/os-err.log; sleep 2"; OUT=$(cat /tmp/os-choice.txt); elif [ "$OS" = darkos ]; then sudo rm -f /tmp/os-choice.txt /tmp/os-err.log; sudo python3 /opt/system/volky-tools/os-menu-sdl.py "$OS" "$SD3" "$INFO" "$SD2" 2>/tmp/os-err.log; OUT=$(cat /tmp/os-choice.txt); else python3 ${MENU%os-menu.py}os-menu-ansi.py "$OS" "$SD3" "$INFO" "$SD2" </dev/tty1 >/dev/tty1 2>/tmp/os-err.log; OUT=$(cat /tmp/os-choice.txt); fi; CHOICE=${OUT%% *}; MLANG=${OUT##* }
case "$CHOICE" in
  0) CHOICE=ArkOS ;; 1) CHOICE=AMBRELC ;; 2) CHOICE=ROCKNIX ;;
  3) CHOICE=BATOCERA ;; 4) CHOICE=YEDEK ;; 5) CHOICE=GERI ;; 10) CHOICE=YEDEK1 ;; 11) CHOICE=YEDEK2 ;; 12) CHOICE=YEDEK3 ;; *) CHOICE=CIKIS ;;
esac
echo "$(date) OS=$OS CHOICE=$CHOICE" >> /tmp/os-secim.log; $SUDO pkill gptokeyb 2>/dev/null; sleep 0.3
case "$CHOICE" in ArkOS|AMBRELC|ROCKNIX|BATOCERA|YEDEK*|GERI) ;; *) exit 0 ;; esac

if [ "$CHOICE" = GERI ]; then echo "Yedek geri yukleniyor..." >/dev/tty1; GERI_OK=0; for g in /opt/system/volky-tools/geri-yukle.sh /storage/.config/volky-tools/geri-yukle.sh /storage/.config/modules/geri-yukle.sh /userdata/roms/tools/geri-yukle.sh /roms2/tools/geri-yukle.sh /storage/roms/tools/geri-yukle.sh /media/volky/tools/geri-yukle.sh; do [ -f "$g" ] && { bash "$g" >/tmp/geri.log 2>&1 && GERI_OK=1; break; }; done; cat /tmp/geri.log >/dev/tty1 2>/dev/null; [ $GERI_OK = 1 ] && echo "Geri yuklendi" >/dev/tty1 || echo "GERI YUKLEME EKSIK - log: /tmp/geri.log" >/dev/tty1; sleep 5; exec bash "$0"; fi
if [ "${CHOICE#YEDEK}" != "$CHOICE" ]; then
  case "$CHOICE" in YEDEK2) [ -d /roms2 ] || [ -d /storage/roms ] || [ -d /media/volky ] || { echo "SD2 yok" >/dev/tty1; sleep 3; exit 1; } ;; YEDEK3) grep -q " /roms3 " /proc/mounts || mount | grep -q ' /media/usb' || { echo "SD3 yok" >/dev/tty1; sleep 3; exit 1; } ;; esac
  case "$CHOICE" in YEDEK1) TGT="/userdata/roms /roms /storage/roms /storage";; YEDEK3) TGT="/roms3 /media/usb";; *) TGT="/roms2 /storage/games-external /media/volky /storage/roms";; esac
  FREE=""; for d in $TGT; do [ -d "$d" ] && { FREE=$(df -m "$d" 2>/dev/null | awk 'NR>1{print $4; exit}'); break; }; done
  if [ -n "$FREE" ] && [ "$FREE" -lt 2048 ]; then echo "Yetersiz alan: ${FREE}MB" >/dev/tty1; sleep 3; exit 1; fi
  for y in /opt/system/volky-tools/yedek-tripleboot.sh /storage/.config/volky-tools/yedek-tripleboot.sh /storage/.config/modules/yedek-tripleboot.sh /userdata/roms/tools/yedek-tripleboot.sh /roms2/tools/yedek-tripleboot.sh /storage/roms/tools/yedek-tripleboot.sh /media/volky/tools/yedek-tripleboot.sh /storage/games-external/tools/yedek-tripleboot.sh; do
    case "$MLANG" in en) MSG="Backing up...";; es) MSG="Haciendo copia...";; pt) MSG="Fazendo backup...";; *) MSG="Yedek aliniyor...";; esac
    [ -f "$y" ] && { if [ "$OS" = batocera ]; then xterm -fullscreen -fa monospace -fs 17 -bg blue -fg white -e sh -c "echo $MSG; sleep 999" & XPID=$!; bash "$y" "$CHOICE" >/tmp/yedek-menu.log 2>&1; kill $XPID; elif [ "$OS" = rocknix ]; then foot -F --override=colors.background=0000aa -f monospace:size=18 sh -c "echo $MSG; sleep 999" & XPID=$!; bash "$y" "$CHOICE" >/tmp/yedek-menu.log 2>&1; kill $XPID; else clear >/dev/tty1; echo "$MSG" >/dev/tty1; bash "$y" "$CHOICE" >/tmp/yedek-menu.log 2>&1; echo "yedek rc=$?" >> /tmp/os-secim.log; fi; exec bash "$0"; }
  done
  dialog --msgbox "Yedek betigi bulunamadi" 6 40
  exit 1
fi

# --- boot bolumunu bul ve DEFAULT yaz ---
case $OS in
  darkos) BOOT=/boot ;;
  amber) mkdir -p /tmp/boot; mount /dev/mmcblk1p3 /tmp/boot; BOOT=/tmp/boot ;;
  rocknix) mkdir -p /tmp/boot; mount /dev/disk/by-uuid/A791-6B9C /tmp/boot; BOOT=/tmp/boot ;;
  batocera) mkdir -p /tmp/boot; mount /dev/mmcblk0p3 /tmp/boot; BOOT=/tmp/boot ;;
esac
$SUDO sed -i "s/^DEFAULT .*/DEFAULT $CHOICE/" "$BOOT/extlinux/extlinux.conf"
sync
[ "$BOOT" = "/tmp/boot" ] && umount /tmp/boot

touch /tmp/os-switching
# --- OS'e uygun reset ---
case $OS in
  darkos) $SUDO /sbin/reboot ;;
  amber|batocera)
    python3 - <<'PYEOF'
import fcntl, os, struct
fd = os.open("/dev/watchdog0", os.O_WRONLY)
fcntl.ioctl(fd, 0xC0045706, struct.pack("i", 1))
os.close(fd)
PYEOF
    ;;
  rocknix)
    amixer -q sset Master mute 2>/dev/null
    sync
    echo s > /proc/sysrq-trigger; sleep 1
    echo u > /proc/sysrq-trigger; sleep 1
    echo b > /proc/sysrq-trigger
    ;;
esac
sleep 5
