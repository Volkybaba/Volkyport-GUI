#!/bin/bash
BOOT=$(blkid -U A791-6B9C 2>/dev/null)
[ -z "$BOOT" ] && BOOT=$(blkid -L dArkOS_Fat 2>/dev/null)
[ -z "$BOOT" ] && { echo "HATA: boot bolumu bulunamadi"; sleep 5; exit 1; }
mkdir -p /tmp/darkos-boot
mount "$BOOT" /tmp/darkos-boot || { echo "HATA: mount olmadi"; sleep 5; exit 1; }
sed -i "s/^DEFAULT .*/DEFAULT AMBRELC/" /tmp/darkos-boot/extlinux/extlinux.conf
if grep -q "^DEFAULT AMBRELC" /tmp/darkos-boot/extlinux/extlinux.conf; then
  umount /tmp/darkos-boot
  sync; python3 /storage/.config/volky-reset.py
else
  umount /tmp/darkos-boot
  echo "HATA: DEFAULT degistirilemedi"
  sleep 5
fi
