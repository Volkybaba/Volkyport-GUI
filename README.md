**Discord:** https://discord.gg/5xEezr7ku | **Destek / Support:** [Ko-fi](https://ko-fi.com/volkytolky) · [Buy Me a Coffee](https://buymeacoffee.com/volkybaba) · [Patreon](https://patreon.com/volkytolky) · [YouTube](https://youtube.com/@Volkybaba)

# Volkyport - GUI

Volkyport is a convenient script designed to facilitate the downloading and installation of ports for handheld devices. As the number of available ports has increased, the original interface has become progressively cumbersome. For the past few months we have been developing a new GUI.

**İlgi alanları / Interests:** Antikythera, El Cezerî, C. Babbage, Enigma, ENIAC, 4004, Cray-1, C64, Web, Dreamcast, PS2, ASIMO, iPhone, D-Wave One, AI

# Revisions — 2026-12-09

## Türkçe

- **Kurulum:** Volkyport artık Options > Tools altında da görünüyor (yalnız Ports değil); kurulum betiği dArkOS/ArkOS'ta `/opt/system/Tools/` altına `Volkyport.sh` başlatıcısı koyuyor.
- **Müzik:** Options ekranı açılınca müzik artık kesilmiyor, çalmaya devam ediyor.
- **Kaldırma:** Yalnız portun kurduğu dosyalar siliniyor (files.txt); sonradan eklediğin dosyalar (gamedata/, game/, port klasörüne doğrudan koydukların) korunuyor.
- **Kaldırma güvenliği:** files.txt olmayan eski portlarda bütün klasör artık silinmiyor; klasör yalnız boşsa kaldırılıyor.
- **Kaldırma sonrası:** Port artık kurulu görünmüyor, port listesi donmuyor; port.json kaldırıldığı için yeniden kurulum engellenmiyor.
- **Kaldırma başlatıcı:** Kaldırma artık ports kökündeki başlatıcı .sh dosyasını da siliyor; port ES'den kayboluyor.
- **ports.json düzeltme:** 25 port zip'inin md5/boyut değerleri bayattı, yeniden kurulumda validation hatası veriyordu; düzeltildi.

## English

- **Installer:** Volkyport now also appears under Options > Tools (not just Ports); the installer puts a `Volkyport.sh` launcher in `/opt/system/Tools/` on dArkOS/ArkOS.
- **Music:** Music no longer stops when opening Options; it keeps playing.
- **Uninstall:** Only files the port installed are removed (files.txt); files you added later (gamedata/, game/, files unpacked straight into the port folder) are kept.
- **Uninstall safety:** For old ports without files.txt, the whole folder is no longer deleted; the folder is only removed when empty.
- **After uninstall:** The port no longer shows as installed and the port list no longer freezes; port.json is removed so reinstall is not blocked.
- **Uninstall launcher:** Uninstall now also removes the launcher .sh from the ports root, so the port disappears from ES.
- **ports.json fix:** 25 port zips had stale md5/size values, causing validation errors on reinstall; corrected.

## Español

- **Instalador:** Volkyport ahora también aparece en Options > Tools (no solo en Ports); el instalador coloca un lanzador `Volkyport.sh` en `/opt/system/Tools/` en dArkOS/ArkOS.
- **Música:** La música ya no se detiene al abrir Options; sigue sonando.
- **Desinstalación:** Solo se eliminan los archivos que instaló el port (files.txt); los archivos que añadiste después (gamedata/, game/, archivos en la carpeta del port) se conservan.
- **Seguridad al desinstalar:** En ports antiguos sin files.txt, ya no se borra toda la carpeta; la carpeta solo se elimina si está vacía.
- **Después de desinstalar:** El port ya no aparece como instalado y la lista de ports ya no se congela; port.json se elimina para no bloquear la reinstalación.
- **Lanzador al desinstalar:** La desinstalación ahora también elimina el .sh lanzador de la raíz de ports, para que el port desaparezca de ES.
- **Corrección de ports.json:** 25 zips tenían valores md5/tamaño desactualizados y daban error de validación al reinstalar; corregido.

## Português (BR)

- **Instalador:** O Volkyport agora também aparece em Options > Tools (não só em Ports); o instalador coloca um lançador `Volkyport.sh` em `/opt/system/Tools/` no dArkOS/ArkOS.
- **Música:** A música não para mais ao abrir Options; continua tocando.
- **Desinstalação:** Só os arquivos instalados pelo port são removidos (files.txt); os arquivos que você adicionou depois (gamedata/, game/, arquivos na pasta do port) são mantidos.
- **Segurança ao desinstalar:** Em ports antigos sem files.txt, a pasta inteira não é mais apagada; a pasta só é removida se estiver vazia.
- **Depois de desinstalar:** O port não aparece mais como instalado e a lista de ports não trava mais; o port.json é removido para não bloquear a reinstalação.
- **Lançador ao desinstalar:** A desinstalação agora também remove o .sh lançador da raiz de ports, para o port sumir do ES.
- **Correção do ports.json:** 25 zips tinham valores md5/tamanho desatualizados e davam erro de validação ao reinstalar; corrigido.

# Features (it has them)

- Completely custom GUI using Python SDL2 bindings
- Small size, only 11mb!
- Port previews, we can really showcase the ports.
- Cancellable downloads, accidentally started a 300mb download? Get out of here.
- Filter ports by genre/porter/runtime
- Localizations (We currently have English, Chinese, French, German, Italian, Japanese, Korean, Polish, Portuguese, and Spanish), translators welcome! [![Crowdin](https://badges.crowdin.net/volkyport/localized.svg)](https://crowdin.com/project/volkyport)
- **Themes:**
  - Since it was possible with the custom GUI, we went for it.
  - We have a few themes at launch, but contributions are more than welcome.
    - *Default Theme*: comes in both light mode and dark modes
    - *Zelda*: LTTP Inspired theme
    - *FF VII*: A beautifully done FF7 theme
    - *Basic Theme*: A super bare bones theme so you can get started designing your own!
  - Color Schemes, themes can support multiple color schemes for darkmode / lightmode / different color ways.
  - Builtin theme downloader!

# Nerdy features

- **Custom Sources**: want to control your own ports repository? no worries!
- **Platform Hooks**: Volkyport on raspberry pi? Lets gooooo.

# Installation

[Install](https://volkyport.games/installation.html)

# Translations

If you would like to help out with translations please see our [crowdin page](https://crowdin.com/project/volkyport).

# Feedback

Please direct all feedback to the [Volkyport Public Beta](https://discord.com/channels/1122861252088172575/1144846802701520997) channel in the [Volkyport discord server](https://discord.gg/SbVcUM4qFp).


# Thanks

I want to thank everyone on the Volkyport crew who have helped, but a special thanks to:

- [christianhaitian](https://github.com/christianhaitian)
- [cebion](https://github.com/cebion)
- [christopher-roelofs](https://github.com/christopher-roelofs)
- [tekkenfede](https://github.com/tekkenfede)
- and so many more! :heart:

## Python libraries used:

- [ansimarkup][ansimarkup]
- [certifi][certifi]
- [colorama][colorama]
- [fastjsonschema][fastjsonschema]
- [idna][idna]
- [loguru][loguru]
- [port_gui][port_gui] - used as pySDL2gui
- [pypng][pypng]
- [pyqrcode][pyqrcode]
- [PySDL2][pysdl2]
- [requests][requests]
- [typing-extensions][typing_extensions]
- [urllib3][urllib3]


[Volkyport]: https://github.com/Volkybaba/Volkyport-GUI
[GitHubRepoV1]: https://github.com/kloptops/harbourmaster/tree/main/tools

[example_json]: https://github.com/kloptops/harbourmaster/blob/main/data/example.port.json
[port_html]: https://kloptops.github.io/harbourmaster/port.html
[known_ports]: https://github.com/kloptops/harbourmaster/tree/main/known-ports

[ansimarkup]: https://pypi.org/project/ansimarkup/
[certifi]: https://pypi.org/project/certifi/
[colorama]: https://pypi.org/project/colorama/
[fastjsonschema]: https://pypi.org/project/fastjsonschema/
[idna]: https://pypi.org/project/idna/
[loguru]: https://pypi.org/project/loguru/
[port_gui]: https://github.com/mcpalmer1980/port_gui
[pypng]: https://pypi.org/project/pypng/
[pyqrcode]: https://pypi.org/project/qrcode/
[pysdl2]: https://pypi.org/project/PySDL2/
[requests]: https://pypi.org/project/requests/
[typing_extensions]: https://pypi.org/project/typing-extensions/
[urllib3]: https://pypi.org/project/urllib3/
