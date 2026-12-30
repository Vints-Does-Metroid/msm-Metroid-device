# Nothing Phone (3) (Metroid)

Device tree for the Nothing Phone (3), A024, Snapdragon 8s Gen 4 (SM8735, "tuna").

64-bit only. `vendor` and `odm` are the unchanged Nothing OS 5.0 images
(Metroid 2611271550), so every HAL and tuning file is Nothing's own. The
kernel, its modules and the device tree blobs are built from
[msm-Metroid-kernel](https://github.com/Vints-Does-Metroid/msm-Metroid-kernel).

| Path | Contents |
| --- | --- |
| `device/nothing/Metroid` | this tree |
| `device/nothing/Metroid-kernel` | `Image`, `dtb/`, `dtbo.img`, `modules/` |
| `vendor/nothing/Metroid` | generated from your own stock dump, not published |

## Preparing the proprietary files

```
./extract-files.py <extracted stock dump>
./prepare-images.py <dir with vendor.img, odm.img, vbmeta_vendor.img> ../../../vendor/nothing/Metroid/images
```

`extract-files.py` moves files out of the dump when partitions are nested, so
give it a copy. `prepare-images.py` needs `avbtool` in `PATH` and refuses
images that do not match Nothing's signed hashes.

## Status

Not built as a ROM and not booted yet.
