# SPDX-License-Identifier: MIT
#
# JELOS and ROCKNIX.

import shutil
from pathlib import Path
from .base import PlatformBase


class PlatformJELOS(PlatformBase):
    ES_NAME = 'emustation'

    def gamelist_file(self):
        return self.hm.ports_dir / 'gamelist.xml'

    def first_run(self):
        self.volkyport_install([])

    def volkyport_install(self, bash_files):
        """
        Copy JELOS Volkyport files here.
        """

        ## Copy the JELOS volkyport stuff into the right place.
        JELOS_PM_DIR = Path("/storage/.config/Volkyport")
        PM_DIR = self.hm.tools_dir / "Volkyport"

        if not JELOS_PM_DIR.is_dir() and Path("/usr/config/Volkyport").is_dir():
            shutil.copytree("/usr/config/Volkyport", JELOS_PM_DIR)

        ## Copy the files as per usual (ROCKNIX has no /usr/config/Volkyport,
        ## and /storage/.config/Volkyport may not exist either).
        for name in ("control.txt", "gamecontrollerdb.txt", "mapper.txt"):
            src = JELOS_PM_DIR / name
            if src.is_file():
                shutil.copy(src, PM_DIR / name)

        for oga_control in JELOS_PM_DIR.glob("oga_controls*"):
            shutil.copy(oga_control, PM_DIR / oga_control.name)


class PlatformROCKNIX(PlatformJELOS):
    ES_NAME = 'weston'
    # ROCKNIX SDL maps the built-in pad's physical A to SDL B and physical B
    # to SDL A (verified live on RG353V 2026-12-09); pugwash's xbox fix
    # swaps them back. dArkOS/AmberELEC are unaffected.
    WANT_XBOX_FIX = True
