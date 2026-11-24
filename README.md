# Device tree for Redmi Pad Pro 5G / POCO Pad 5G (ruan), Linux 6.6

| Device       | Redmi Pad Pro 5G / POCO Pad 5G                  |
|-------------:|:------------------------------------------------|
| Codename     | ruan                                            |
| SoC          | Qualcomm Snapdragon 7s Gen 2 (SM7435, parrot)   |
| CPU          | 4x Cortex-A78 @ 2.4 GHz + 4x Cortex-A55 @ 1.95 GHz |
| GPU          | Adreno 710                                      |
| Display      | 12.1" 2560x1600 LCD, 120 Hz                     |
| Battery      | 10000 mAh, 33 W                                 |
| Kernel       | Linux 6.6.57, monolithic ([kernel_xiaomi_ruan-6.6](https://github.com/noble6/kernel_xiaomi_ruan-6.6)) |
| Shipped with | Android 14, HyperOS                             |

This is the Linux 6.6 version of
[device_xiaomi_ruan](https://github.com/noble6/device_xiaomi_ruan). Everything
except the kernel is the same as there.

## Branches

- `axion`: AxionOS (LineageOS 23.2 based)

## Repositories

`manifest/ruan.xml` pulls these:

| Path | Repository |
|---|---|
| `device/xiaomi/ruan` | device_xiaomi_ruan-6.6 (this tree) |
| `device/xiaomi/ruan-kernel` | device_xiaomi_ruan-kernel-6.6 (stock vendor_dlkm modules, prebuilt 6.6 Image and dtb) |
| `vendor/xiaomi/ruan` | vendor_xiaomi_ruan-6.6 |
| `kernel/xiaomi/ruan-6.6` | kernel_xiaomi_ruan-6.6 |
| `kernel/xiaomi/sm7435-modules` | kernel_xiaomi_garnet-modules (techpack UAPI headers for the QTI HALs) |
| `hardware/xiaomi` | LineageOS android_hardware_xiaomi |
| `hardware/dolby` | nekoshirro android_hardware_dolby |

The four `-6.6` repositories are private for now, so `repo sync` needs a
GitHub login that can read them, for example `gh auth login` followed by
`gh auth setup-git`.

## Building

Put `manifest/ruan.xml` in `.repo/local_manifests/` and sync. Then apply
the patches in `patches/` to their projects:

```
for d in build/make frameworks/base frameworks/native vendor/lineage; do
  (cd $d && git am -3 $ANDROID_BUILD_TOP/device/xiaomi/ruan/patches/$d/*.patch)
done
```

AxionOS:

```
. build/envsetup.sh
axion ruan user gms core
ax -br -j$(nproc)
```

## The 6.6 kernel

- Built from source (`kernel/xiaomi/ruan-6.6`, `ruan-mono_defconfig`) with
  the default kernel clang, r563880c. The dtb is built from the same tree
  (`ruan/ruan.dtb`); the stock board overlays come from `prebuilts/dtbo.img`.
- Every driver is built in, so the vendor ramdisk has no modules. The stock
  5.10 modules stay in vendor_dlkm because vendor init still loads them;
  `module.ignore_loads=1` on the kernel command line makes those loads
  succeed without loading anything. Wi-Fi starts when the load of
  `qca_cld3_qca6750.ko` is skipped.
- Set `RUAN_PREBUILT_KERNEL=true` to use the prebuilt Image and dtb from
  `device/xiaomi/ruan-kernel` instead of building the kernel.

Tested with crDroid 17 so far (kernel flashed over a 5.10 build):

- Works: display with sleep and wake, GPU, touch and pen, speakers, Wi-Fi,
  modem (SIM slots and network seen), battery and charging, USB (adb, MTP)
- Not working yet: sensors and the compute DSP (the legacy FastRPC driver is
  not ported yet), camera
- Not tested yet: hotspot, Bluetooth, calls and mobile data with a SIM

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
