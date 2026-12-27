#!/bin/bash
# =======================================
# Builds the exFAT kernel module for SystemR36
# Run this ON the R36 itself: ./build.sh
#
# The folder can be anywhere, also on the SD-card. The building itself is done in /tmp, because the build
# makes files which can't be on the SD-card (exFAT) and it can't handle special characters in the path
# =======================================
SourceDir="$(dirname "$(readlink -f "$0")")"
Kernel="4.4.189"
Headers="/lib/modules/$Kernel/build"
OutputDir="$(dirname "$SourceDir")/Install/usr/lib/modules/$Kernel/kernel/fs/exfat"

if [ "$(uname -m)" != "aarch64" ]; then
    echo "Error: this has to be build ON the R36 itself (this is a $(uname -m) system)."
    exit 1
fi

if [ ! -f "$Headers/Module.symvers" ]; then
    echo "Error: the headers of kernel $Kernel are missing ($Headers)."
    exit 1
fi

# Do we have everything we need? It has to be gcc-9, newer versions are too new for a 4.4 kernel
Missing=""
for Tool in make gcc-9 patch strip; do
    if ! command -v "$Tool" >/dev/null 2>&1; then Missing="$Missing $Tool"; fi
done
if [ -n "$Missing" ]; then
    echo "Error: missing:$Missing"
    echo "These are included in SystemR36. Did you remove them? Then you can get them back with:"
    echo "sudo apt install make gcc-9 patch binutils"
    exit 1
fi

cd "$SourceDir" || exit 1

# Our changes, only when they are not in there yet (a fresh download of the original source for example)
if patch -p1 -R -s -f --dry-run < changes.patch >/dev/null 2>&1; then
    echo "changes.patch is already applied"
elif patch -p1 -N -s -f --dry-run < changes.patch >/dev/null 2>&1; then
    patch -p1 -N -s -f < changes.patch || exit 1
    echo "changes.patch has been applied"
else
    echo "Error: changes.patch does not fit on this version of the source."
    exit 1
fi

BuildDir="$(mktemp -d /tmp/exfat.XXXXXX)" || exit 1
trap 'rm -rf "$BuildDir"' EXIT
cp Makefile Kconfig ./*.c ./*.h "$BuildDir/" || exit 1

echo "Building exfat.ko for kernel $Kernel..."
if ! make -C "$Headers" M="$BuildDir" CC=gcc-9 CONFIG_EXFAT_FS=m -j4 modules > "$BuildDir/build.log" 2>&1 ||
   ! strip --strip-debug "$BuildDir/exfat.ko"; then
    cp "$BuildDir/build.log" "$SourceDir/build.log"
    tail -n 20 "$BuildDir/build.log"
    echo "Error: building failed, see build.log"
    exit 1
fi

# Last check: the kernel refuses a module that was made for another version
if ! modinfo -F vermagic "$BuildDir/exfat.ko" | grep -q "^$Kernel "; then
    echo "Error: this module is not for kernel $Kernel: $(modinfo -F vermagic "$BuildDir/exfat.ko")"
    exit 1
fi

install -D -m 644 "$BuildDir/exfat.ko" "$OutputDir/exfat.ko" || exit 1

echo
echo "Done! The new file is in the Install directory:"
ls -la "$OutputDir/exfat.ko"
echo "See HowToInstall.txt over there to install it"
