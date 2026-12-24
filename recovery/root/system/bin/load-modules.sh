#!/system/bin/sh
for m in sm5703_fuelgauge sm5703-charger stmfts; do
	insmod /lib/modules/$m.ko || echo "load-modules: $m failed" > /dev/kmsg
done
