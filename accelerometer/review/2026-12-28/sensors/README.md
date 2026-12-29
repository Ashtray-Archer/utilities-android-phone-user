# Accelerometer event and output probes

These probes reproduce three defects in four historical trees. A successful `reproduce` target means the defect recurred. The checks would need to be inverted and extended for a repaired version. Every input here is synthetic.

The host compiles the production acquisition adapter, compact model, renderer, lifecycle callbacks, and command reader with ICK. The shims supply only the platform surface used by those functions, including a 720 × 1600 RGBA buffer. The test drives the callbacks directly and inspects the resulting pixels. It does not run the Android OS, the APK, the platform event loop or a physical sensor. Tests that print model values independently of rendering include the placeholder even on the absent-sensor control, where the app correctly renders NO SENSOR.

## Observations

| Injected conditions | Recorded output |
| --- | --- |
| No accelerometer | A distinct NO SENSOR frame |
| Opened, no event yet, enable failure, rate failure, measured (0,0,0) | Identical numeric frames within each tree |
| Measured (0,0,9.81), negative queue read, failed re-enable after pause | Identical numeric frames within each tree |
| Two queued poses (9.81,0,0) followed by (0,−9.81,0) | A single changed frame representing the final pose |
| (15.45,15.45,15.45) accepted, (20,20,20) saturated | Identical numeric frames within each tree. Inspection distinguishes the two statuses |
| Normal CLI events, normal inspection | Three records with increasing timestamps. An unrelated sensor event was filtered |
| CLI events or inspection redirected to Linux /dev/full | Exit status 0 although the output stream recorded a write failure |

The application requests 20,000 μs, or 50 samples per second. That request does not establish an observed sample or frame rate. The adapter distinguishes real failures. The caller logs an enable failure and draws regardless. The model records whether a sample has arrived, but the rendering path does not check that flag. The saturation flag is transient. The command loop counts emitted events without checking the output flush.

## Reproduce on a Linux x86-64 build host

Use GNU Make with the `reproduce` target and an explicit path to this Makefile. Supply the following variables on the command line, using absolute paths without spaces. The probe reads committed blobs through Git. It requires the listed commits to be present in the specified Git repositories. It writes only below the selected output directory. Choose a fresh output directory for a repeat run.

| Variable | Value |
| --- | --- |
| MODE | One of `default`, `subpixel`, `delivery`, `charcoal` |
| ICK | Path to the qualified ICK x86_64-linux-gnu compiler executable |
| HOST_LINK | The recorded host used `-B/usr/lib/gcc/x86_64-linux-gnu/14/` for system linker support |
| UTILITIES | Checkout of [utilities-android-phone-user](https://github.com/Ashtray-Archer/utilities-android-phone-user) |
| ROUGH | Checkout of [rough.framebuffer](https://github.com/isomorphisms/rough.framebuffer/tree/83ea1bf4989a8857b9d70c9ae238aa9e0932bf0e) for every mode except default |
| PALETTE | Checkout of [android-NDK](https://github.com/isomorphisms/android-NDK/tree/38d6899706d855201239d86e1629e2620c0e8821) for charcoal only |
| OUT | Path for the mode-specific output folders |

The Makefile pins all four application trees and both dependencies. The recorded ICK source was `c61e448251744a2f40ad743ebef1a027bdcd2f9d`, with driver SHA-256 `a5739c9bedb9e7999ae30ed9e29e82dabb17e11beb7ee7ab1a4b713681b015c9`.

Each mode produces the frame files, hashes, recorded states, logs, timestamped events and inspection records. The receipts folder contains the actual text outputs from this run. Compare full frames within a given mode. The custom font and charcoal palette change pixel values between modes.

## Startup cost

After `reproduce`, run the `latency` target with the same variables to time a fresh process. The included timings are individual Linux process CPU runs in milliseconds, using the same simulated callbacks and framebuffer as the failure probes. They do not measure phone or emulator latency. The first initialization call includes adapter open. In the scripted order here the app draws the first 27 masks before the focus callback enables the sensor. The first flat and mixed samples each add another four masks. The final row averages 200 alternating samples with warm glyphs. Measurements vary with the host. The delivery and Subpixel revisions share the same Accelerometer source tree. Their timing variation makes precise rankings from these single runs unreliable.
