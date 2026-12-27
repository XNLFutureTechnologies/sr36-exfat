===============================================================================================
exfat - the exFAT driver for SystemR36
===============================================================================================
The kernel module that reads and writes the SD-card with games (/storager36) and the config partition on the
first/primary SD card (/configr36).

Changes made:
  The original refused to delete, rename or move anything with the read-only flag ("Operation not permitted"), and
  that even goes for sudo! Normal Linux does NOT do that: read-only protects what is IN a file, and not the file itself.
  With our change deleting, renaming and moving just works and thus behaves exactly like it SHOULD on Linux ;).
  Writing to a read-only file is of course still refused!

Location on the device:
  /usr/lib/modules/4.4.189/kernel/fs/exfat/exfat.ko

What is what in here
  Install         everything which is needed to install it (manually), including the ready to use module
  source          the source, with our changes already in it
    build.sh      builds the module ON the R36
    changes.patch our changes. The build script applies it by itself if it isn't in the source yet
  LICENSE.txt     the licence (GPL-2.0-or-later)

====================
 Manually Building it yourself
====================
  NOTE: For most standard users it is NOT! recommended to build it yourself but to just install the package from
        within Loft on your R36! A wrong module means that your R36 can't use the 2nd SD-card anymore AND it will
        then also no longer be able to read the systemR36 config partition!.

  You will need to do this ON the R36 itself. The compiler (gcc-9) and the headers of the kernel are as always
  already included in SystemR36. Copy this entire directory to the R36, go into the directory source and run:
    1. chmod +x build.sh
    2. ./build.sh

  It takes less than a minute, and puts the module in the Install directory. If something goes wrong then the module
  in there is not touched, and you can find out why in build.log.

====================
 Installing
====================
  See HowToInstall.txt in the directory Install. That one also tells you how to go back to the original.

====================
 Original Source
====================
  https://github.com/arter97/exfat-linux, branch old, version 2.2.0-3arter97, commit 29fdcd2
  Made by Samsung, maintained by Park Ju Hyung (arter97). Licence: GPL-2.0-or-later, see LICENSE.txt
  Changed: core.c (read-only) and version.h (our name behind the version), see source/changes.patch

====================
 !!Warning!!
====================
  It's specifically for our 4.4.189 kernel! Newer kernels have their own exFAT driver.
  Again: DO NOT just start messing with this driver, it CAN seriously mess up the ability
  to even properly boot back into SystemR36 if done wrong!

