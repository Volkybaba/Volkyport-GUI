# SPDX-License-Identifier: MIT
#
# VOLKYQ4OS: the quad-boot SD1 image (dArkOS + AmberELEC + ROCKNIX + Batocera for
# RG353P/V/M) and the support links, each shown as a QR code and an address, so
# they can be opened on a phone. Opened from the main menu. Reuses the
# "port_links" theme section, so every theme already has this screen.

from harbourmaster.i18n import _
from .base import BaseScene
from .port_links import fallback_section


VOLKYQ4OS_LINKS = (
    ("VOLKYQ4OS (GitHub)", "https://github.com/Volkybaba/VOLKYQ4OS/releases"),
    ("Ko-fi", "https://ko-fi.com/volkytolky"),
    ("Buy Me a Coffee", "https://buymeacoffee.com/volkybaba"),
    ("Patreon", "https://patreon.com/volkytolky"),
    ("YouTube", "https://youtube.com/@Volkybaba"),
    )


class VolkyQ4OSScene(BaseScene):
    def __init__(self, gui):
        super().__init__(gui)
        self.scene_title = "VOLKYQ4OS"

        self.links = VOLKYQ4OS_LINKS

        if "port_links" not in self.gui.theme_data:
            self.gui.theme_data["port_links"] = fallback_section()

        self.gui.set_data("port_info.title", "VOLKYQ4OS")
        self.gui.set_data("port_links.count", str(len(self.links)))
        self.set_tooltip(_(
            "Four systems on one card for RG353P/V/M: dArkOS + AmberELEC + "
            "ROCKNIX + Batocera. Download the image from GitHub, or support "
            "Volkyport with the links below."))
        self.last_select = None
        self.show_link(0)

        self.load_regions("port_links", ['links_list'])

        self.tags['links_list'].reset_options()
        ## The description, as unselectable lines above the links (every theme shows it).
        self.tags['links_list'].add_option(None, _("4 systems, 1 card"))
        self.tags['links_list'].add_option(None, "RG353P/V/M")
        self.tags['links_list'].add_option(None, "dArkOS + AmberELEC")
        self.tags['links_list'].add_option(None, "ROCKNIX + Batocera")
        self.tags['links_list'].add_option(None, "")
        for index, (label, url) in enumerate(self.links):
            self.tags['links_list'].add_option(index, label)

        self.tags['links_list'].list_select(0)
        self.last_select = self.tags['links_list'].selected_option()

        self.set_buttons({'B': _('Back')})

    def show_link(self, index):
        if index is None or not (0 <= index < len(self.links)):
            label, url = "", ""
        else:
            label, url = self.links[index]

        self.gui.set_data("port_links.name", label)
        self.gui.set_data("port_links.kind", "")
        self.gui.set_data("port_links.url", url)

    def do_update(self, events):
        super().do_update(events)

        if self.tags['links_list'].selected_option() != self.last_select:
            self.last_select = self.tags['links_list'].selected_option()
            self.show_link(self.last_select)

        if events.was_pressed('B'):
            self.button_back()
            self.gui.pop_scene()
            return True

        return False
