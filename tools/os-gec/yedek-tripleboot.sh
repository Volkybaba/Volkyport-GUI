#!/bin/bash
# Yedek: boot bolumu + 4 OS ozellestirmeleri -> secilen kartta yedek-tripleboot/
# Kullanim: yedek-tripleboot.sh YEDEK1|YEDEK2|YEDEK3
# Basarisiz bolum icin bos/kucuk tar BIRAKILMAZ (gecici dosyaya yazilir, dogrulanirsa tasinir).
export TZ=America/Nassau
TARIH=$(date +%Y%m%d-%H%M)
SUDO=""; command -v sudo >/dev/null 2>&1 && [ -d /opt/system ] && SUDO=sudo

mount_uuid() { # $1=mountpoint -> UUID
  dev=$(awk -v m="$1" '$2==m{print $1; exit}' /proc/mounts)
  [ -n "$dev" ] && blkid -o value -s UUID "$dev" 2>/dev/null
}

case "$1" in
  YEDEK1)
    # SD1: dArkOS /roms (EASYROMS), Amber /storage/roms yalniz EASYROMS ise,
    # Batocera /userdata/roms (SHARE), ROCKNIX /storage (STORAGE)
    if [ -d /userdata/roms ] || [ -f /storage/.config/system/configs/system.cfg ]; then
      mkdir -p /tmp/volky-easy
      grep -q " /tmp/volky-easy " /proc/mounts || mount /dev/disk/by-uuid/6B5F-7C97 /tmp/volky-easy 2>/dev/null
      grep -q " /tmp/volky-easy " /proc/mounts && SD2=/tmp/volky-easy
    elif [ -d /storage/.config/distribution ]; then
      mkdir -p /tmp/volky-easy
      grep -q " /tmp/volky-easy " /proc/mounts || mount /dev/disk/by-uuid/6B5F-7C97 /tmp/volky-easy 2>/dev/null
      grep -q " /tmp/volky-easy " /proc/mounts && SD2=/tmp/volky-easy
    elif [ -d /roms ]; then SD2=/roms
    fi ;;
  YEDEK3)
    for d in /roms3 /media/usb /var/media/usb; do grep -q " $d " /proc/mounts 2>/dev/null && SD2="$d" && break; done ;;
  *)
    for d in /roms2 /storage/games-external /media/volky; do [ -d "$d" ] && SD2="$d" && break; done
    [ -z "$SD2" ] && [ "$(mount_uuid /storage/roms)" = "46B6-9500" ] && SD2=/storage/roms ;;
esac
[ -z "$SD2" ] && { echo "HATA: hedef kart bulunamadi ($1)"; sleep 5; exit 1; }
YEDEK="$SD2/yedek-tripleboot"
mkdir -p "$YEDEK" || { echo "HATA: $YEDEK olusturulamadi"; sleep 5; exit 1; }
echo "Hedef: $YEDEK"
FAIL=0
PROG=/tmp/yedek-progress.txt
echo "0 basliyor" > "$PROG"
prog() { echo "$1 $2" > "$PROG"; }
# $1=tmp $2=tahmini-bayt $3=baslangic% $4=bitis% $5=ad ; tar arka planda calisirken cagirilir
tar_izle() {
  pid=$1; est=$2; a=$3; b=$4; ad=$5
  while kill -0 "$pid" 2>/dev/null; do
    sz=$(wc -c < "$6" 2>/dev/null || echo 0)
    if [ "$est" -gt 0 ] 2>/dev/null; then pct=$((a + (b-a) * sz / est)); [ "$pct" -gt "$b" ] && pct=$b; else pct=$a; fi
    prog "$pct" "$ad"
    sleep 1
  done
  wait "$pid"
}

# $1=UUID $2=alt-yol(.) $3=onek $4=asgari-bayt $5=baslangic% $6=bitis%
backup_part() {
  uuid=$1; sub=$2; pre=$3; min=$4; pa=${5:-0}; pb=${6:-100}
  dev=$(readlink -f "/dev/disk/by-uuid/$uuid" 2>/dev/null)
  [ -b "$dev" ] || { echo "HATA $pre: bolum yok ($uuid)"; FAIL=1; return; }
  mp=$(awk -v d="$dev" '$1==d{print $2; exit}' /proc/mounts)
  mounted_by_me=0
  if [ -z "$mp" ]; then
    mp="/tmp/yedek-$pre"; mkdir -p "$mp"
    mount -o ro "$dev" "$mp" 2>/dev/null || $SUDO mount -o ro "$dev" "$mp" 2>/dev/null
    mounted_by_me=1
  fi
  if [ ! -e "$mp/$sub" ]; then
    echo "HATA $pre: $mp/$sub yok (mount basarisiz olabilir)"; FAIL=1
    [ $mounted_by_me = 1 ] && { umount "$mp" 2>/dev/null || $SUDO umount "$mp" 2>/dev/null; }
    return
  fi
  tmp="$YEDEK/.tmp-$pre-$TARIH.tar"
  rm -f "$tmp"
  prog "$pa" "$pre"
  est=$(du -sb "$mp/$sub" 2>/dev/null | cut -f1); est=${est:-0}
  tema_disla "$mp" "$sub/emulationstation/themes" "$mp/$sub/emulationstation/themes"
  est=$((est - EXCL_SIZE)); [ "$est" -lt 1 ] && est=1
  tar -cf "$tmp" $EXCL -C "$mp" "$sub" 2>/dev/null & tar_izle $! "$est" "$pa" "$pb" "$pre" "$tmp"
  prog "$pb" "$pre"
  size=$(wc -c < "$tmp" 2>/dev/null || echo 0)
  if [ "$size" -ge "$min" ] && tar -tf "$tmp" >/dev/null 2>&1; then
    mv "$tmp" "$YEDEK/$pre-$TARIH.tar"
    echo "OK $pre: $((size/1048576)) MB"
  else
    rm -f "$tmp"; echo "HATA $pre: tar dogrulanamadi (boyut $size)"; FAIL=1
  fi
  [ $mounted_by_me = 1 ] && { umount "$mp" 2>/dev/null || $SUDO umount "$mp" 2>/dev/null; }
}

# tema klasorunde default haric hepsini disla: $1=mp $2=tar-ici-yol $3=disk-yolu
# cikti: EXCL ve EXCL_SIZE
tema_disla() {
  EXCL=""; EXCL_SIZE=0
  for td in "$3"/*; do
    [ -d "$td" ] || continue
    tn=$(basename "$td")
    case "$tn" in system-theme|es-theme-art-book-next-default|volky-carbon) continue;; esac
    EXCL="$EXCL --exclude=$2/$tn"
    e=$(du -sb "$td" 2>/dev/null | cut -f1); EXCL_SIZE=$((EXCL_SIZE + ${e:-0}))
  done
}

backup_part A791-6B9C . boot-p3 10485760 0 20
backup_part db12d7c1-f9eb-44d3-8921-5ad60f0eb15e .config amber-config 1048576 20 45
backup_part 7766cc45-4ad7-414e-b287-889fb5950326 .config rocknix-config 1048576 45 65

# Batocera SHARE: var olan klasorler
SHR=$(readlink -f /dev/disk/by-uuid/0b4b4f44-df3c-4660-8a26-8de2b02c07f3 2>/dev/null)
if [ -b "$SHR" ]; then
  mp=$(awk -v d="$SHR" '$1==d{print $2; exit}' /proc/mounts); mounted_by_me=0
  if [ -z "$mp" ]; then mp=/tmp/yedek-batocera-share; mkdir -p "$mp"; mount -o ro "$SHR" "$mp" 2>/dev/null || $SUDO mount -o ro "$SHR" "$mp" 2>/dev/null; mounted_by_me=1; fi
  dirs=""; for d in system themes roms/tools; do [ -e "$mp/$d" ] && dirs="$dirs $d"; done
  if [ -n "$dirs" ]; then
    tmp="$YEDEK/.tmp-batocera-share-$TARIH.tar"; rm -f "$tmp"
    prog 65 batocera-share
    est=0; for d in $dirs; do e=$(du -sb "$mp/$d" 2>/dev/null | cut -f1); est=$((est + ${e:-0})); done
    tema_disla "$mp" "themes" "$mp/themes"
    est=$((est - EXCL_SIZE)); [ "$est" -lt 1 ] && est=1
    tar -cf "$tmp" $EXCL -C "$mp" $dirs 2>/dev/null & tar_izle $! "$est" 65 85 batocera-share "$tmp"
    prog 85 batocera-share
    size=$(wc -c < "$tmp" 2>/dev/null || echo 0)
    if [ "$size" -ge 1048576 ] && tar -tf "$tmp" >/dev/null 2>&1; then mv "$tmp" "$YEDEK/batocera-share-$TARIH.tar"; echo "OK batocera-share: $((size/1048576)) MB";
    else rm -f "$tmp"; echo "HATA batocera-share: boyut $size"; FAIL=1; fi
  else echo "HATA batocera-share: klasor yok"; FAIL=1; fi
  [ $mounted_by_me = 1 ] && { umount "$mp" 2>/dev/null || $SUDO umount "$mp" 2>/dev/null; }
else echo "HATA batocera-share: bolum yok"; FAIL=1; fi

# dArkOS ozellestirmeleri (yalniz dArkOS calisirken)
if [ -d /opt/system ]; then
  tmp="$YEDEK/.tmp-darkos-opt-system-$TARIH.tar"; rm -f "$tmp"
  prog 85 darkos-opt-system
  est=$(du -sb /opt/system 2>/dev/null | cut -f1); est=${est:-0}
  tar -cf "$tmp" /opt/system /etc/systemd/system /home/ark/*.sh 2>/dev/null & tar_izle $! "$est" 85 98 darkos-opt-system "$tmp"
  prog 98 darkos-opt-system
  size=$(wc -c < "$tmp" 2>/dev/null || echo 0)
  if [ "$size" -ge 10240 ] && tar -tf "$tmp" >/dev/null 2>&1; then mv "$tmp" "$YEDEK/darkos-opt-system-$TARIH.tar"; echo "OK darkos-opt-system: $((size/1024)) KB";
  else rm -f "$tmp"; echo "HATA darkos-opt-system: boyut $size"; FAIL=1; fi
fi

cat /proc/partitions > "$YEDEK/proc-partitions-$TARIH.txt"
lsblk -o NAME,SIZE,FSTYPE,LABEL,UUID > "$YEDEK/lsblk-$TARIH.txt" 2>/dev/null || blkid > "$YEDEK/lsblk-$TARIH.txt" 2>/dev/null

# saklama: her onekte son 2 (basarisizlar artik dosya birakmadigi icin iyi kopya silinmez)
for pre in boot-p3 amber-config rocknix-config darkos-opt-system batocera-share proc-partitions lsblk; do
  ls -t "$YEDEK/$pre"-* 2>/dev/null | tail -n +3 | while read -r f; do rm -f "$f"; done
done
prog 100 tamam
sync
ls -lh "$YEDEK"
if [ $FAIL = 0 ]; then echo "YEDEK TAMAM: $YEDEK"; else echo "YEDEK EKSIK: $YEDEK"; fi
sleep 5
exit $FAIL
