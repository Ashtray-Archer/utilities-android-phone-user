# Accelerometer host rendering probes

These probes include the original `native_main.c` without editing it. They run the app's compact codec, measurement formatting, glyph cache, rendering and pixel blending. A host buffer stands in for the Android native window. The sensor-availability stub reports a working sensor. No physical sensor, Android event loop, system insets or ARM device is involved.

## Replay

Use GNU Make on Linux x86-64. Pass this directory's Makefile with `-f`, choose `layout`, `cold` or `all`, and provide each setting as a Make variable. All paths must be absolute and free of whitespace.

| Variable | Input |
| --- | --- |
| `APP` | Git clone of Ashtray-Archer/utilities-android-phone-user containing the selected commit |
| `VARIANT` | `default` (afd4e61), `font` (b4587cf), or `charcoal` (44a5bc5) |
| `SUBPIXEL` | Git clone of isomorphisms/rough.framebuffer containing 83ea1bf, for font and charcoal |
| `CHARCOAL` | Git clone of isomorphisms/android-NDK containing 38d6899, for charcoal only |
| `ICK` | The c61e448 ICK x86_64-linux-gnu-gcc driver. Make checks the driver and cc1 digests |
| `RUNTIME` | Host runtime directory if the ICK stage lacks startup objects. This run used `/usr/lib/gcc/x86_64-linux-gnu/14` with ICK's own cc1 |
| `OUTPUT` | Writable directory. Each run requires a fresh subdirectory named for the variant |

The Makefile extracts original blobs from exact commits and does not change the checkouts. All probe output goes under `OUTPUT/VARIANT`. The recorded observations are in `results`. The probes report defects without using the observed defect counts as pass criteria.

## Layout

`layout_test.c` accepts (1.25, −3.5, 9.81) m/s² and draws one full frame at each size. It checks that the window posted once and retained eleven untouched padding pixels per row. PGM files retain one grayscale channel of the unmodified app output. All three palettes use equal RGB channels. PNG previews are lossless conversions of the PGM data.

To count interference, the probe redraws just the four title lines using the same app font and the original layout coordinates. It counts nonbackground title pixels within the X, Y and Z track rectangles and how many differ in the completed frame. The count is limited to the tracks. Other collisions can appear outside those rectangles. The Z clipping count is the actual bar height outside the buffer, bounded by the total bar height. The 720×1280 control has no measured intersections or clipping. The same area rotated to 1280×720 has both.

## Timing

`cold_test.c` measures host process CPU time using `clock()`. The sequence begins with the app's initialized model and no reading, then (1.25, −3.5, 9.81), then (8.17, −2.6, 6.5) m/s². Each new state is measured once before timing its warmed repeats. The reported CPU time excludes input assignment and includes `draw_screen`. Layout timings start with the first reading already loaded. Wall time and Android device latencies remain unmeasured.

For charcoal, `count_samples.c` observes the original rasterizer through link-time wrappers. The raw tab-separated columns in `charged-*.tsv` are glyph, scale, charged sample tests, reference segments, candidate patches, attempts and host CPU milliseconds. A charge is the rasterizer's accounting unit. At 720×1280 the first 27 records correspond to initialization, then eight to the first sample, then three to newly encountered digits. At 1080×2400 there are 28, eight and three records. Cache hits make no rasterization call. The wrapper's reporting overhead is included in the charcoal frame timing. The default and font timing runs have no observer.
