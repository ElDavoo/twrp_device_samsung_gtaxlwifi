# YARP device tree for the Samsung Galaxy Tab A 10.1 (2016) (gtaxlwifi / gtaxllte)

Unofficial **YARP** (Yet Another Recovery Project) for the SM-T580 and SM-T585, for
[LineageOS 24 (Android 17) on a mainline kernel](https://github.com/alessandro-fontana/gtaxlwifi-lineageos).

YARP is the recovery developed in the [TWRP-Test](https://github.com/TWRP-Test) organization on the
`twrp-16.0` branch. It forked from TWRP, replaces its interface and still uses its build system, so some
names below say "twrp". This is **not** an official TWRP build: please don't report its bugs to TeamWin.

> Only for tablets that already run that ROM. It uses the ROM's partition table, loader and kernel, and does
> not work with stock or older ROMs.

## Status

Tested on one SM-T585 (board revision 6) with the 20261208 release, no PIN set:

| Feature | Status |
| --- | --- |
| Boot, display, touch, ADB | ✅ |
| `/data` decryption (FBE), automatic without a PIN | ✅ |
| Internal storage and microSD | ✅ |
| Dynamic partitions | ✅ mapped and read (system and vendor) |
| Installing zips | ✅ a small test zip and a Magisk module (see below) |
| ADB sideload | ✅ USB takes about 10 s to come back afterwards |
| Backup | ✅ BOOT only |
| File transfer (MTP) | ⚠️ starts, not tested with a PC |
| Decryption with a PIN, pattern or password | not tested |
| Installing the ROM | ✅ the 20261208 zip over itself, with `addon.d` scripts and the recovery write guard |
| Restoring a backup, fastbootd | not tested |
| SM-T580 | not tested: I don't have one |

Magisk modules with SELinux rules have to be installed from the Magisk app: from a recovery, Magisk cannot store them
("Unable to find preinit dir").

## Install

Download the image from the [releases](../../releases). From Android with root, or from YARP itself:

```bash
adb push yarp-*.img /data/local/tmp/recovery.img
adb shell su -c 'dd if=/data/local/tmp/recovery.img of=/dev/block/by-name/RECOVERY bs=1M conv=fsync'
adb reboot recovery
```

The image also has the format Odin and Heimdall expect for `RECOVERY`, but I haven't tried that.
To go back, write `gtaxlwifi-recovery.img` of the ROM the same way.

The ROM installs its own recovery with an update. **Settings → General → "Protect recovery partition during zip
install"** prevents that (off by default).

If YARP crashes, the tablet starts Android again.

## How it works

- **Kernel**: the ROM's, unmodified, with its loader. The bootloader can't start a mainline kernel by itself.
- **Decryption**: this kernel has no TEE, so the ROM uses a software KeyMint and Gatekeeper. They are in
  `recovery/root/vendor`, from the ROM. `prepare-crypto.sh` copies the security patch levels of the installed ROM,
  then starts them, and `keystore2` last.
- **Size**: 38 MiB for loader, kernel and ramdisk. `pack/pack.sh` explains how it fits.

## Building

```bash
repo init -u https://github.com/TWRP-Test/platform_manifest_twrp_aosp.git -b twrp-16.0 --depth=1
repo sync -c --no-tags
git clone https://github.com/ElDavoo/twrp_device_samsung_gtaxlwifi device/samsung/gtaxlwifi

for p in bootable/recovery system/security build/soong build/make; do
    git -C $p am "$PWD"/device/samsung/gtaxlwifi/patches/${p//\//_}/*.patch
done
device/samsung/gtaxlwifi/tools/slim-tree.sh   # optional, for PCs with 32 GB of RAM or less

source build/envsetup.sh
lunch twrp_gtaxlwifi-bp2a-eng
mka recoveryimage
device/samsung/gtaxlwifi/pack/pack.sh yarp.img
```

`recovery.img` in the output folder is not usable: the one made by `pack.sh` is.
YARP's copies of its libraries are not updated by later builds, so delete `out/target/product/gtaxlwifi/recovery` first.

### Patches

- `bootable_recovery/0001`: recovery partition write guard, from the
  [apollo tree](https://github.com/ElDavoo/twrp_device_xiaomi_apollo).
- `bootable_recovery/0002`: mount erofs read-only, likewise.
- `bootable_recovery/0003`: don't set `zpos` where it isn't needed. It stopped the interface from starting on Exynos.
- `system_security/0001`: accept the KeyMint of Android 17.
- `build_soong/0001`: needed with `slim-tree.sh`. `build_make/0001`: saves memory and time.

## Licences and sources

- Kernel (`prebuilt/Image`, `pack/board.dtb`, the modules): GPL-2.0,
  [linux-exynos7870](https://github.com/alessandro-fontana/linux-exynos7870). Loader (`pack/loader.bin`): GPL-2.0,
  [android_external_gtaxl-loader](https://github.com/alessandro-fontana/android_external_gtaxl-loader).
- KeyMint, Gatekeeper and their libraries: built by the ROM from AOSP, Apache-2.0.
- `pack/gtaxl_bootimg.py`: from the ROM's
  [device tree](https://github.com/alessandro-fontana/android_device_samsung_gtaxlwifi), Apache-2.0.

## Credits

- [alessandro-fontana](https://github.com/alessandro-fontana) for the ROM, the loader and the mainline port.
- [TWRP-Test / YARP](https://github.com/TWRP-Test) for the recovery, and TeamWin for TWRP.

Written with the help of an LLM (Claude).
