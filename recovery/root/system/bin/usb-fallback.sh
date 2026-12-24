#!/system/bin/sh
# SPDX-FileCopyrightText: 2026 ElDavoo
# SPDX-License-Identifier: Apache-2.0
#
# If USB does not come up with file transfer, go back to ADB alone.
sleep 10
[ "$(getprop sys.usb.config)" = mtp,adb ] || exit 0
[ -n "$(cat /config/usb_gadget/g1/UDC)" ] && exit 0
echo "usb-fallback: no file transfer, back to adb" > /dev/kmsg
setprop sys.usb.config none
sleep 1
setprop sys.usb.config adb
