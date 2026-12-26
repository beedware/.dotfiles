#!/bin/sh
set -eu

font=/boot/grub/fonts/terminus24.pf2
if [ ! -f "$font" ] || ! command -v grub-terminus >/dev/null 2>&1; then
    sudo xbps-install -S grub-terminus
fi

if ! grep -Fxq "GRUB_FONT=$font" /etc/default/grub; then
    sudo grub-terminus 24
fi

sudo update-grub
