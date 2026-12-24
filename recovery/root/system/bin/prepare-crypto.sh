#!/system/bin/sh
# SPDX-FileCopyrightText: 2026 ElDavoo
# SPDX-License-Identifier: Apache-2.0
#
# Copies from the installed ROM the properties that KeyMint and vold bind keys
# to, then lets KeyMint start. After the apollo tree's script of the same name.

T=/tmp/prepare-crypto
S=/dev/block/mapper/system
V=/dev/block/mapper/vendor
RP=/system/bin/resetprop
[ -e $RP ] || RP=/sbin/resetprop
say() { log -t prepare-crypto "$1"; echo "prepare-crypto: $1" > /dev/kmsg; }

i=0
until [ -e $S ] && [ -e $V ]; do
	i=$((i + 1))
	[ $i -gt 60 ] && { say "no logical partitions"; setprop crypto.ready 1; exit 1; }
	sleep 0.5
done
mkdir -p $T/s $T/v
mount -t ext4 -o ro $S $T/s; mount -t erofs -o ro $V $T/v
get() { grep -hE "^$1=" $T/v/build.prop $T/s/system/build.prop 2>/dev/null | head -n1 | cut -d= -f2-; }
for p in ro.build.version.security_patch ro.vendor.build.security_patch ro.build.version.release \
	 ro.product.first_api_level ro.crypto.volume.filenames_mode ro.crypto.volume.options; do
	v=$(get "${p//./\\.}")
	[ -n "$v" ] && $RP $p "$v" && say "$p=$v"
done
umount $T/s $T/v
setprop crypto.ready 1
