# dArkOS Ses Düzeltme (RG353V)

dArkOS yeniden kurulumunda kaybolan ses dosyalarının yedeği.
Tek seferlik düzeltme değil, kalıcı izleyiciler — ses kopunca otomatik hoparlöre döner.

## Kök neden

- Kulaklık jakı takılı değilken `on` okuyor (yanlış algı) — UCM kulaklığı seçip hoparlörü kapatıyor.
- BT kopunca / HDMI çıkınca `.asoundrc` BT/HDMI'da takılı kalıyor, ses gelmiyor.
- Ayrıca bayat root ALSA dmix semaforu (key `0x400`) sesi kilitleyebiliyor
  (`unable to create IPC semaphore`, `Permission denied`).

## Dosyalar

| Dosya | Cihazdaki yer | Ne yapar |
|---|---|---|
| `Fix Audio.sh` | `/opt/system/Tools/Audio Fix.sh` | dArkOS orijinali (christianhaitian/dArkOS `scripts/rk3566/Fix Audio.sh`) + bayat semafor temizliği (`ipcrm -s` 0x400). A'ya basınca `.asoundrcbak.rg353v` geri yükler, Playback Path SPK, Master 127, ES'i yeniden başlatır. |
| `volky-hdmi-audio-watch.sh` | `/usr/local/bin/volky-hdmi-audio-watch.sh` | HDMI durumunu 5 sn'de bir kontrol eder; HDMI yoksa `.asoundrcbak` → hoparlör + SPK + Master 127. |
| `volky-hdmi-audio-watch.service` | `/etc/systemd/system/volky-hdmi-audio-watch.service` | HDMI izleyici servisi. |
| `watchforbtaudio.sh` | `/usr/local/bin/watchforbtaudio.sh` | BT kulaklık bağlanınca BT'ye, kopunca hoparlöre döndürür. |
| `watchforbtaudio.service` | `/etc/systemd/system/watchforbtaudio.service` | BT izleyici servisi. |

## Kurulum (cihazda)

```bash
sudo cp "Fix Audio.sh" "/opt/system/Tools/Audio Fix.sh"
sudo chmod 755 "/opt/system/Tools/Audio Fix.sh"
sudo cp volky-hdmi-audio-watch.sh /usr/local/bin/
sudo cp watchforbtaudio.sh /usr/local/bin/
sudo chmod 755 /usr/local/bin/volky-hdmi-audio-watch.sh /usr/local/bin/watchforbtaudio.sh
sudo cp volky-hdmi-audio-watch.service /etc/systemd/system/
sudo cp watchforbtaudio.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now volky-hdmi-audio-watch.service watchforbtaudio.service
```

Not: `.service` dosyaları `User=ark` ile çalışır; betikler `755` olmalı
(751 olursa ark okuyamaz, servis 126 ile düşer).

Gerekli yedek: `/usr/local/bin/.asoundbackup/.asoundrcbak.rg353v`
(yoksa `/home/ark/.asoundrcbak`'tan kopyalanır).
