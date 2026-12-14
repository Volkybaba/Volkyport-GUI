#!/bin/bash
# VOLKYQ4OS: SD1 kartinin 32GB'a sigan imgesini SD3'e olusturur.
# Rufus ile bos 32GB karta yazilir, kart hemen acilir.
set -u
export PATH=/usr/sbin:/sbin:/usr/bin:/bin:$PATH
PROG=/tmp/yedek-progress.txt
echo "0 basliyor" > "$PROG"

# SD1 aygiti: EASYROMS bolumunun diski
EASY=$(readlink -f /dev/disk/by-uuid/6B5F-7C97 2>/dev/null)
[ -n "$EASY" ] || { echo "HATA: SD1 bulunamadi"; exit 1; }
DISK=$(echo "$EASY" | sed 's/p[0-9]*$//')
# SD3 hedefi
HEDEF=""
for d in /roms3 /var/media/usb /media/usb; do
  [ -d "$d" ] && mountpoint -q "$d" 2>/dev/null && HEDEF="$d" && break
done
[ -n "$HEDEF" ] || HEDEF=/roms3
IMG="$HEDEF/volkyq4os-sd1-32gb.img"
TMP="$HEDEF/.volky-imge-tmp"
mkdir -p "$TMP" || { echo "HATA: SD3 yazilamiyor"; exit 1; }
BOS=$(df -m "$HEDEF" | tail -1 | awk '{print $4}')
[ "$BOS" -gt 35000 ] || { echo "HATA: SD3'te 35GB bos alan yok ($BOS MB)"; exit 1; }

# Bolum boyutlari (MiB): p1 p2 p3 p4 p5 p6 p7 p8 p9 p10 p11
BOYUT="4 4 400 6144 5632 2048 6144 2048 2048 3072 2048"
# Dosya sistemi: ham ham fat btrfs exfat fat ext4 fat ext4 fat ext4
TIP="ham ham fat btrfs exfat fat ext4 fat ext4 fat ext4"

echo "2 imge olusturuluyor" > "$PROG"
rm -f "$IMG"
truncate -s 32G "$IMG" || { echo "HATA: imge olusturulamadi"; exit 1; }

# GPT tablosu: orijinal bolum isim/tipleri korunur, boyutlar kucuk
{
  echo "label: gpt"
  i=1; bas=2048
  for b in $BOYUT; do
    sek=$((b*2048))
    echo "start=$bas, size=$sek, name=\"p$i\""
    bas=$((bas+sek)); i=$((i+1))
  done
} > "$TMP/layout.txt"
sfdisk "$IMG" < "$TMP/layout.txt" >/dev/null 2>&1 || { echo "HATA: bolum tablosu"; exit 1; }

LOOP=$(losetup -f --show -P "$IMG") || { echo "HATA: loop"; exit 1; }
trap 'losetup -d "$LOOP" 2>/dev/null' EXIT
sleep 1

i=1; yuzde=5
set -- $BOYUT
for tip in $TIP; do
  eval boyut=\$$i
  echo "$yuzde bolum $i" > "$PROG"
  src="${DISK}p$i"; dst="${LOOP}p$i"
  mnt="$TMP/m$i"; mkdir -p "$mnt"
  case "$tip" in
    ham|fat)
      dd if="$src" of="$dst" bs=4M status=none 2>/dev/null || { echo "HATA: bolum $i kopya"; exit 1; }
      ;;
    ext4)
      UUID=$(blkid -s UUID -o value "$src"); mkfs.ext4 -q -F ${UUID:+-U "$UUID"} "$dst" || { echo "HATA: bolum $i mkfs"; exit 1; }
      mount -o ro "$src" "$mnt" 2>/dev/null
      mkdir -p "$TMP/d$i"; mount "$dst" "$TMP/d$i" || { echo "HATA: bolum $i mount"; exit 1; }
      rsync -aHAX --numeric-ids "$mnt/" "$TMP/d$i/" || { echo "HATA: bolum $i rsync"; exit 1; }
      umount "$TMP/d$i"; umount "$mnt" 2>/dev/null
      ;;
    btrfs)
      UUID=$(blkid -s UUID -o value "$src"); mkfs.btrfs -q -f ${UUID:+-U "$UUID"} "$dst" || { echo "HATA: bolum $i mkfs"; exit 1; }
      mount -o ro "$src" "$mnt" 2>/dev/null
      mkdir -p "$TMP/d$i"; mount "$dst" "$TMP/d$i" || { echo "HATA: bolum $i mount"; exit 1; }
      rsync -aHAX --numeric-ids "$mnt/" "$TMP/d$i/" || { echo "HATA: bolum $i rsync"; exit 1; }
      umount "$TMP/d$i"; umount "$mnt" 2>/dev/null
      ;;
    exfat)
      mkfs.exfat -n EASYROMS -i 6B5F7C97 "$dst" >/dev/null || { echo "HATA: bolum $i mkfs"; exit 1; }
      mount -o ro "$src" "$mnt" 2>/dev/null || mount -t exfat -o ro "$src" "$mnt"
      mkdir -p "$TMP/d$i"; mount "$dst" "$TMP/d$i" || mount -t exfat "$dst" "$TMP/d$i" || { echo "HATA: bolum $i mount"; exit 1; }
      rsync -a --numeric-ids "$mnt/" "$TMP/d$i/" || { echo "HATA: bolum $i rsync"; exit 1; }
      umount "$TMP/d$i"; umount "$mnt" 2>/dev/null
      ;;
  esac
  yuzde=$((yuzde+8)); i=$((i+1))
done

sync
losetup -d "$LOOP"; trap - EXIT
rm -rf "$TMP"
echo "100 tamam" > "$PROG"
echo "IMGE TAMAM: $IMG"
ls -lh "$IMG"
