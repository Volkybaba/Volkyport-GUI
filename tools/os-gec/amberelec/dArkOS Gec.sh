#!/bin/bash
# AmberELEC -> dArkOS (watcher icine gomulu surum)
mkdir -p /tmp/darkos-boot
mount /dev/mmcblk1p3 /tmp/darkos-boot
sed -i "s/^DEFAULT .*/DEFAULT ArkOS/" /tmp/darkos-boot/extlinux/extlinux.conf
if grep -q "^DEFAULT ArkOS" /tmp/darkos-boot/extlinux/extlinux.conf; then
  umount /tmp/darkos-boot
  sync; python3 /storage/roms/tools/volky-reset.py
else
  umount /tmp/darkos-boot
  echo "HATA: DEFAULT degistirilemedi"
  sleep 5
fi
