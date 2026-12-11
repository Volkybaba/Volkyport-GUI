#!/bin/bash
# Triple-boot yedek: boot bolumu + 3 OS ozellestirmeleri -> SD2 yedek-tripleboot/
# Herhangi bir OS'tan calisir. SD2 yolu OS'e gore bulunur.
for d in /roms2 /storage/roms /storage/games-external; do
  [ -d "$d/tools" ] && SD2="$d" && break
done
[ -z "$SD2" ] && { echo "HATA: SD2 bulunamadi"; sleep 5; exit 1; }
YEDEK="$SD2/yedek-tripleboot"
mkdir -p "$YEDEK"
TARIH=$(date +%Y%m%d-%H%M)

# boot bolumu (p3, UUID A791-6B9C)
BOOT=/dev/disk/by-uuid/A791-6B9C
if [ -e "$BOOT" ]; then
  mkdir -p /tmp/yedek-boot
  mount -o ro "$BOOT" /tmp/yedek-boot 2>/dev/null || mount "$BOOT" /tmp/yedek-boot
  tar -cf "$YEDEK/boot-p3-$TARIH.tar" -C /tmp/yedek-boot . 2>/dev/null
  umount /tmp/yedek-boot
  echo "boot yedegi tamam"
fi

# bolum tablosu
cat /proc/partitions > "$YEDEK/proc-partitions-$TARIH.txt"
lsblk -o NAME,SIZE,FSTYPE,LABEL,UUID > "$YEDEK/lsblk-$TARIH.txt" 2>/dev/null

# Amber storage (p7 ASTORAGE) ozellestirmeleri
AST=/dev/disk/by-uuid/db12d7c1-f9eb-44d3-8921-5ad60f0eb15e
if [ -e "$AST" ]; then
  mkdir -p /tmp/yedek-ast
  mount -o ro "$AST" /tmp/yedek-ast 2>/dev/null
  tar -cf "$YEDEK/amber-config-$TARIH.tar" -C /tmp/yedek-ast .config 2>/dev/null
  umount /tmp/yedek-ast
  echo "amber yedegi tamam"
fi

# ROCKNIX storage (p9 STORAGE) ozellestirmeleri
RST=/dev/disk/by-uuid/7766cc45-4ad7-414e-b287-889fb5950326
if [ -e "$RST" ]; then
  mkdir -p /tmp/yedek-rst
  mount -o ro "$RST" /tmp/yedek-rst 2>/dev/null
  tar -cf "$YEDEK/rocknix-config-$TARIH.tar" -C /tmp/yedek-rst .config 2>/dev/null
  umount /tmp/yedek-rst
  echo "rocknix yedegi tamam"
fi

# dArkOS ozellestirmeleri (calisan OS dArkOS ise)
if [ -d /opt/system ]; then
  tar -cf "$YEDEK/darkos-opt-system-$TARIH.tar" /opt/system /etc/systemd/system /home/ark/*.sh 2>/dev/null
  echo "darkos yedegi tamam"
fi

sync
ls -lh "$YEDEK"
echo "YEDEK TAMAM: $YEDEK"
sleep 5
