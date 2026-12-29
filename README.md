# Device tree for Redmi Pad Pro 5G / POCO Pad 5G (ruan), Linux 6.6

| Device       | Redmi Pad Pro 5G / POCO Pad 5G                  |
|-------------:|:------------------------------------------------|
| Codename     | ruan                                            |
| SoC          | Qualcomm Snapdragon 7s Gen 2 (SM7435, parrot)   |
| CPU          | 4x Cortex-A78 @ 2.4 GHz + 4x Cortex-A55 @ 1.95 GHz |
| GPU          | Adreno 710                                      |
| Display      | 12.1" 2560x1600 LCD, 120 Hz                     |
| Battery      | 10000 mAh, 33 W                                 |
| Kernel       | Linux 6.6.144 ([kernel_xiaomi_ruan-6.6](https://github.com/noble6/kernel_xiaomi_ruan-6.6)) |
| Shipped with | Android 14, HyperOS                             |

This is the Linux 6.6 version of
[device_xiaomi_ruan](https://github.com/noble6/device_xiaomi_ruan). Everything
except the kernel is the same as there.

## Branches

- `axion`: AxionOS (LineageOS 23.2 based)
- `lineage-24.0`: LineageOS 24.0 (Android 17)
- `crdroid`: crDroid 17.0 (LineageOS 24.0 based)

Each branch's `manifest/ruan.xml` picks its own device tree and vendor
branch; the kernel repos are the same for every ROM.

## Repositories

`manifest/ruan.xml` pulls these:

| Path | Repository |
|---|---|
| `device/xiaomi/ruan` | device_xiaomi_ruan-6.6 (this tree) |
| `device/xiaomi/ruan-kernel` | device_xiaomi_ruan-kernel-6.6 (stock vendor_dlkm modules, prebuilt 6.6 Image and dtb) |
| `vendor/xiaomi/ruan` | vendor_xiaomi_ruan-6.6 |
| `kernel/xiaomi/ruan-6.6` | kernel_xiaomi_ruan-6.6 |
| `hardware/xiaomi` | LineageOS android_hardware_xiaomi |
| `vendor/strand` | strand (performance engine and app) |
| `vendor/resona` | resona-android (sound effect and app, replaces Dolby) |

## Building

Put `manifest/ruan.xml` in `.repo/local_manifests/` and sync. Then apply
the patches in `patches/` to their projects:

```
for d in build/make frameworks/base frameworks/native vendor/lineage; do
  (cd $d && git am -3 $ANDROID_BUILD_TOP/device/xiaomi/ruan/patches/$d/*.patch)
done
```

Strand needs its APEX signing keys in `vendor/strand/apex/keys/` (run
`vendor/strand/tools/make-keys.sh` once, or restore your backup); the build
stops without them. Leave `vendor/strand` out of the manifest to build
without Strand.

There is no Dolby: Resona is the sound effect, with the speaker calibration,
the speaker limits and the volume boost read from the stock tuning
(`configs/resona/speaker.json`).

AxionOS (`axion` branch):

```
. build/envsetup.sh
axion ruan userdebug gms
ax -br -j$(nproc)
```

LineageOS (`lineage-24.0` branch):

```
. build/envsetup.sh
breakfast ruan user
m bacon
```

crDroid (`crdroid` branch):

```
. build/envsetup.sh
brunch ruan user
```

Add `WITH_GMS=true` to build Google apps in on LineageOS and crDroid.
For crDroid, add MindTheGapps (`cinnamonbun`) as `vendor/gapps`, run
`git lfs pull` there, apply `patches/vendor/gapps`, and
`export WITH_GMS=true` before building.

## The 6.6 kernel

- Built from source (`kernel/xiaomi/ruan-6.6`, `ruan_defconfig`) with
  the default kernel clang, r563880c. The dtb is built from the same tree
  (`ruan/ruan.dtb`); the stock board overlays come from `prebuilts/dtbo.img`.
- The kernel doesn't use the stock 5.10 modules, so the vendor ramdisk has
  none. They stay in vendor_dlkm because vendor init still loads them;
  `module.ignore_loads=1` on the kernel command line makes those loads
  succeed without loading anything. Wi-Fi starts when the load of
  `qca_cld3_qca6750.ko` is skipped.
- Set `RUAN_PREBUILT_KERNEL=true` to use the prebuilt Image and dtb from
  `device/xiaomi/ruan-kernel` instead of building the kernel. That prebuilt
  is older (6.6.57), so building from source is recommended.
- The kernel is kept up to date with the Android common kernel
  (android15-6.6).

Tested on AxionOS 2.9 and crDroid 17:

- Works: display at 120, 90, 60, 50, 48 and 30 Hz with clean switching,
  sleep and wake, night light and color modes, GPU, video, touch (ready
  right after wake) and pen, speakers, Wi-Fi, Bluetooth, sensors and the
  hall sensor, cameras, mobile data on 5G, calls, SMS, IMS, battery and
  charging, thermals, USB (adb, MTP), microSD, full 8 GB of RAM, SELinux
  enforcing
- Not working yet: DisplayPort over USB-C (Xiaomi's board overlay turns off
  the USB-C SBU switch, so it may not be wired for it)
- Not tested yet: USB keyboards and mice (OTG)

Standby: if the tablet drains on Wi-Fi with the screen off, check the
router. Some routers send IPv6 multicast (MLD) queries every few seconds
instead of every 125 seconds, and each one wakes the device.

## dizi (Wi-Fi only Pad Pro)

This build also boots on dizi, the Wi-Fi only model. It has no modem, so
on dizi the build turns telephony off: an overlay gated on
`ro.boot.hwname=dizi` and a feature list in the ODM folder for dizi's
hardware SKU (`DIZI_HARDWARE_SKUS` in `device.mk`, currently `n83glce`).
If your dizi has a different SKU (`getprop ro.boot.product.hardware.sku`),
it needs adding there.

## Google apps

With `WITH_GMS=true`, Carrier Services is added if the GMS vendor tree has
it (needed for SMS on some carriers). The build prints a warning if it
isn't found.

## Notes

- Vendor blobs come from HyperOS OS3.0.303.0.WFSMIXM (Global).
- Redmi Smart Pen and POCO Smart Pen work with pressure. See `pen/`.
- Kernel logs after a crash: the 6.6 kernel saves its log in the minidump
  in `rawdump`. Read the partition as root
  (`dd if=/dev/block/by-name/rawdump`) and decode it with
  `ruan/minidump_kmsg.py` from the kernel tree.

## Credits

Special Thanks to @Madaboutpaws for everything 
- [g8row](https://github.com/g8row) for the dizi device tree research
  this tree started from
- The garnet (SM7435) community for the shared platform sources
