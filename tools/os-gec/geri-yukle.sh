#!/bin/bash
# Yedek geri yukle: en son GECERLI tar'lari ac (kucuk/bozuk tar atlanir).
# Boot DEFAULT'u korunur. Cikis kodu: 0=tamam, 1=eksik/hata.
SUDO=""; command -v sudo >/dev/null 2>&1 && [ -d /opt/system ] && SUDO=sudo
mkdir -p /tmp/volky-easy
grep -q " /tmp/volky-easy " /proc/mounts || mount /dev/disk/by-uuid/6B5F-7C97 /tmp/volky-easy 2>/dev/null || $SUDO mount /dev/disk/by-uuid/6B5F-7C97 /tmp/volky-easy 2>/dev/null
mkdir -p /media/usb /roms3 2>/dev/null
grep -q " /media/usb " /proc/mounts || grep -q " /roms3 " /proc/mounts || { [ -e /dev/disk/by-uuid/0B12-2465 ] && { mount /dev/disk/by-uuid/0B12-2465 /media/usb 2>/dev/null || $SUDO mount /dev/disk/by-uuid/0B12-2465 /media/usb 2>/dev/null; }; }
# En yeni seti iceren karti sec (dosya adindaki tarih damgasi)
case "$1" in
  GERI1) DIRS="/tmp/volky-easy /userdata/roms /roms" ;;
  GERI2) DIRS="/roms2 /storage/games-external /media/volky /storage/roms" ;;
  GERI3) DIRS="/roms3 /media/usb /var/media/*" ;;
  *) DIRS="/tmp/volky-easy /userdata/roms /roms /storage/roms /roms2 /roms3 /media/volky /media/usb /var/media/* /storage/games-external /storage" ;;
esac
YD=""; BEST=""
for d in $DIRS; do
  for f in "$d"/yedek-tripleboot/boot-p3-*.tar; do
    [ -f "$f" ] || continue
    ts=$(basename "$f" | sed 's/boot-p3-//;s/.tar//')
    if [ -z "$BEST" ] || [ "$ts" \> "$BEST" ]; then BEST="$ts"; YD="$d/yedek-tripleboot"; fi
  done
done
[ -n "$YD" ] || { echo "HATA: yedek klasoru bulunamadi"; exit 1; }
echo "Yedek klasoru: $YD"
FAIL=0

# $1=onek $2=asgari-bayt -> en son gecerli tar yolu
latest_valid() {
  for f in $(ls -t "$YD"/$1-*.tar 2>/dev/null); do
    size=$(wc -c < "$f" 2>/dev/null || echo 0)
    [ "$size" -ge "$2" ] && tar -tf "$f" >/dev/null 2>&1 && { echo "$f"; return; }
  done
}

# $1=UUID $2=onek $3=asgari-bayt
restore_part() {
  uuid=$1; pre=$2; min=$3
  tarfile=$(latest_valid "$pre" "$min")
  [ -n "$tarfile" ] || { echo "HATA $pre: gecerli yedek yok"; FAIL=1; return; }
  dev=$(readlink -f "/dev/disk/by-uuid/$uuid" 2>/dev/null)
  [ -b "$dev" ] || { echo "HATA $pre: bolum yok"; FAIL=1; return; }
  mp=$(awk -v d="$dev" '$1==d{print $2; exit}' /proc/mounts); mounted_by_me=0
  if [ -z "$mp" ]; then
    mp="/tmp/geri-$pre"; mkdir -p "$mp"
    mount "$dev" "$mp" 2>/dev/null || $SUDO mount "$dev" "$mp" 2>/dev/null; mounted_by_me=1
  fi
  grep -q " $mp " /proc/mounts || { echo "HATA $pre: mount basarisiz"; FAIL=1; return; }
  # boot: mevcut DEFAULT'u koru
  def=""
  [ "$pre" = boot-p3 ] && [ -f "$mp/extlinux/extlinux.conf" ] && def=$(sed -n 's/^DEFAULT //p' "$mp/extlinux/extlinux.conf" | head -1)
  if $SUDO tar -xf "$tarfile" -C "$mp" 2>>/tmp/geri-tar.log; then echo "OK $pre: $(basename "$tarfile")";
  else echo "HATA $pre: acma basarisiz"; FAIL=1; fi
  if [ -n "$def" ] && [ -f "$mp/extlinux/extlinux.conf" ]; then
    $SUDO sed -i "s/^DEFAULT .*/DEFAULT $def/" "$mp/extlinux/extlinux.conf" 2>/dev/null || sed -i "s/^DEFAULT .*/DEFAULT $def/" "$mp/extlinux/extlinux.conf"
    echo "DEFAULT korundu: $def"
  fi
  sync
  [ $mounted_by_me = 1 ] && { umount "$mp" 2>/dev/null || $SUDO umount "$mp" 2>/dev/null; }
}

restore_part A791-6B9C boot-p3 10485760
restore_part db12d7c1-f9eb-44d3-8921-5ad60f0eb15e amber-config 1048576
restore_part 7766cc45-4ad7-414e-b287-889fb5950326 rocknix-config 1048576
restore_part 0b4b4f44-df3c-4660-8a26-8de2b02c07f3 batocera-share 1048576

# dArkOS opt: yalniz dArkOS calisirken kok dizine ac
if [ -d /opt/system ]; then
  tarfile=$(latest_valid darkos-opt-system 10240)
  if [ -n "$tarfile" ]; then
    tar -xf "$tarfile" -C / 2>/dev/null || $SUDO tar -xf "$tarfile" -C / 2>/dev/null
    echo "OK darkos-opt-system: $(basename "$tarfile")"
  else echo "HATA darkos-opt-system: gecerli yedek yok"; FAIL=1; fi
fi
sync
[ $FAIL = 0 ] && echo "GERI YUKLEME TAMAM" || echo "GERI YUKLEME EKSIK"
exit $FAIL
