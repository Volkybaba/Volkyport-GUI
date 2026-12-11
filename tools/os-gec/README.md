# OS Geç scriptleri (RG353V triple-boot)

dArkOS + AmberELEC + ROCKNIX arasında geçiş scriptleri. Hepsi boot
bölümündeki `extlinux/extlinux.conf` içinde `DEFAULT` satırını değiştirip
cihazı yeniden başlatır.

## Neden farklı reset yöntemleri?

- **dArkOS**: normal `reboot` hızlı çalışır.
- **AmberELEC**: normal restart ~99 sn logo öncesi bekleme + cızırtı yapar.
  Watchdog reset (`/dev/watchdog0`, 1 sn timeout) anında resetler, logo
  hemen gelir.
- **ROCKNIX**: watchdog reset takılıyor (cızırtı/siyah ekran). SysRq
  (`s`/`u`/`b` > `/proc/sysrq-trigger`) anında resetler.
- Wakealarm + poweroff güvenilir değil (Amber uyandırmıyor).

## Dosyalar

- `darkos/` — `/opt/system/` altına konur (Options > Tools).
- `amberelec/` — `ROCKNIX Gec.sh` SD2 `tools/` altında, watcher modüllere
  sarmalar; `dArkOS Gec.sh` watcher içine gömülü; `volky-reset.py` SD2
  `tools/` altında (watchdog).
- `rocknix/` — kaynaklar `/storage/.config/` altında, restore servisi
  modüllere kopyalar; `volky-reset.py` `/storage/.config/` altında (sysrq).

Cihazda doğrulandı: 2026-12-11, iki yönde de kendiliğinden hızlı geçiş.
