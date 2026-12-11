#!/bin/bash
# AmberELEC -> ROCKNIX
mkdir -p /tmp/boot
mount /dev/mmcblk1p3 /tmp/boot
sed -i 's/^DEFAULT .*/DEFAULT ROCKNIX/' /tmp/boot/extlinux/extlinux.conf
grep -q "^DEFAULT ROCKNIX" /tmp/boot/extlinux/extlinux.conf
umount /tmp/boot
sync; python3 /storage/roms/tools/volky-reset.py
