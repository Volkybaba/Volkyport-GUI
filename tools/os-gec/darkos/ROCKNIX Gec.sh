#!/bin/bash
# ROCKNIX Gec - dArkOS tan ROCKNIX e gec
sudo -n sed -i "s/^DEFAULT .*/DEFAULT ROCKNIX/" /boot/extlinux/extlinux.conf
sync
sudo -n reboot
