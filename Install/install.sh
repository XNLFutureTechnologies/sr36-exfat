#!/bin/bash
# =======================================
# Installs the exFAT kernel module on SystemR36
# Usage: sudo ./install.sh
# =======================================
Kernel="4.4.189"
Module="usr/lib/modules/$Kernel/kernel/fs/exfat/exfat.ko"

if [ "$(id -u)" -ne 0 ]; then
    echo "Please run this with sudo: sudo ./install.sh"
    exit 1
fi

if [ ! -d /systemr36/bin ] || [ "$(uname -r)" != "$Kernel" ]; then
    echo "Error: this only works ON SystemR36 itself, with kernel $Kernel."
    exit 1
fi

cd "$(dirname "$(readlink -f "$0")")" || exit 1

if [ ! -s "$Module" ]; then
    echo "Error: $Module is missing."
    echo "Copy the entire Install directory, or build it first (see README.txt)"
    exit 1
fi
if ! modinfo -F vermagic "./$Module" | grep -q "^$Kernel "; then
    echo "Error: this module is damaged or was made for another kernel."
    exit 1
fi

# Always keep the one that came with the system, without a working module there is no SD-card!
if [ -f "/$Module" ] && [ ! -f "/$Module.original" ]; then
    cp -p "/$Module" "/$Module.original" || exit 1
fi

# First next to it and then in one step in its place, so there is always a complete one (also if the power fails)
install -m 644 -o root -g root "$Module" "/$Module.new" || exit 1
sync
mv -f "/$Module.new" "/$Module" || exit 1
depmod -a "$Kernel" || exit 1
sync

echo "The exFAT module has been installed:"
ls -la "/$Module"
echo "NOTE: The SD-card is using the old one right now, so please reboot to start using the new one!"
