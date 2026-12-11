#!/bin/bash
# AmberELEC Gec - dArkOS tan AmberELEC e gec
sudo -n sed -i "s/^DEFAULT .*/DEFAULT AMBRELC/" /boot/extlinux/extlinux.conf
sync
sudo -n reboot
