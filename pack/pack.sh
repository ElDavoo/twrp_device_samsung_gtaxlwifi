#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 ElDavoo
# SPDX-License-Identifier: Apache-2.0
#
# usage: pack.sh OUTPUT [ramdisk-recovery.cpio]
# Wraps the ramdisk of `mka recoveryimage` with the loader and kernel of the ROM.
# RECOVERY holds 38 MiB, 19,511,583 bytes of which are left for the ramdisk: it
# only fits with xz and its ARM64 filter. Needs python3, lz4 and xz 5.4 or newer.
set -e
D=$(dirname "$(realpath "$0")")
R=${2:-$D/../../../../out/target/product/gtaxlwifi/ramdisk-recovery.cpio}
T=$(mktemp); trap 'rm -f "$T"' EXIT
xz -k --check=crc32 --arm64 --lzma2=preset=9e,dict=32MiB -c "$R" > "$T"
python3 "$D/gtaxl_bootimg.py" loader --recovery --loader "$D/loader.bin" --kernel "$D/../prebuilt/Image" \
	--dtb "$D/board.dtb" --ramdisk "$T" --cmdline "$D/cmdline.txt" --dt "$D/dt.img" --lz4 "$(command -v lz4)" --output "$1"
ls -l "$1"
