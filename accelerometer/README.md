# Accelerometer

Show the phone's live accelerometer reading as an ordinary Android application.

The first screen continuously displays reconstructed x, y, and z acceleration components in m/s². Android's binary32 sensor sample is encoded into the compact geometric state, decoded, and only then rounded to the nearest seventh for the screen. Android's accelerometer includes gravity, so a stationary phone should normally show a vector whose magnitude is close to 9.8 m/s² rather than three zeros.

## First Android slice

This first implementation is deliberately small and native:

- ordinary launcher APK;
- `android.app.NativeActivity`;
- no `classes.dex`, Java, Kotlin, Gradle, or Compose;
- Android NDK `ASENSOR_TYPE_ACCELEROMETER` input;
- direct native-window rendering of the changing numeric values as mixed/vulgar-style sevenths;
- a four-byte retained geometric state after Android's float-valued sensor event crosses the platform boundary;
- no retained binary32 or `_Float16` x/y/z shadow state: the screen reconstructs from the compact bytes;
- ARMv7 (`armeabi-v7a`), AArch64, and x86_64 builds from the same source;
- the ARMv7 library is compiled explicitly as Thumb code.

The C implementation is a platform oracle, not the intended permanent owner of the application semantics. The Android boundary now lives in `android/android_accelerometer.[ch]` and names its output an **Android accelerometer reading**: the timestamp plus three binary32 acceleration components reported through Android's sensor stack in m/s². Those values are not ADC counts or sensor-chip register contents.

The native screen and the command-line `hardware-android-native` utility compile that same acquisition source. The latter exposes one-shot `sample` and streaming `events` output on stdout, so Grease and other programs can consume the Android accelerometer reading without launching the graphical application. It also exposes `inspect` and `inspect-events`, which run the reading through the same shared `model/` code used by the instrument and report the balanced-gravity difference, compact residual direction as a unit pure quaternion, compact bytes, reconstruction, and seventh-based screen values. Above the Android boundary, the screen and command line therefore share the mathematics rather than reimplementing it.

[`COMPACT-STATE.md`](COMPACT-STATE.md) defines the balanced reference, residual codec, explicit overflow and malformed-state behavior, rejected three-byte design, and deterministic reconstruction-error study. The Android accelerometer reading remains available transiently for comparison logging; it is not retained application state and does not feed the renderer.

## ARM/Thumb handoff

The matching ARM/Thumb compiler target is: generate the sample-producing native core directly from Idriç and link it behind the same Android sensor/platform boundary. The Android application must not be counted as ARM/Thumb compiler evidence merely because its current C oracle is compiled to Thumb-2.

The replacement gate should separately establish:

1. an Idriç source program owns the sample semantics;
2. the ARM/Thumb backend emits the claimed ARMv7 Thumb-2 object for that source;
3. the Android adapter supplies sensor events without duplicating the Idriç-owned logic;
4. the APK links the generated object;
5. emulator/build evidence and physical-phone sensor evidence remain distinct.

## Packaging

The same source produces two distribution shapes.

For direct downloads, build ABI-specific APKs so a device does not have to download native libraries for other processor families:

| APK | Intended device |
| --- | --- |
| `accelerometer-armeabi-v7a.apk` | 32-bit ARM / ARMv7, including the MIRO A1 |
| `accelerometer-arm64-v8a.apk` | 64-bit ARM |
| `accelerometer-x86_64.apk` | x86-64 emulator or device |
| `accelerometer-universal.apk` | fallback containing all three ABIs |

On Android, `getprop ro.product.cpu.abi` reports the primary ABI and therefore identifies the direct-download APK. The ABI-specific distribution libraries are stripped of build-time debug sections; the existing universal debug APK remains unstripped for diagnosis and exact-head acceptance.

For an app store, the build also produces `accelerometer.aab`. The bundle contains all supported native ABIs so a store that supports Android App Bundles can generate and deliver the device-appropriate APK rather than requiring the person installing the application to choose an ABI.

CI signs these artifacts with the repository's public test signer. That proves packaging and replacement behavior; an actual store publication must use the store/upload signing configuration rather than treating the test signer as a production credential.

## Build

With Android SDK platform 36, build-tools 36.0.0, and NDK 27.2.12479018 installed:

```sh
./accelerometer/build-apk.sh
```

The APK outputs are:

```text
accelerometer/app/build/outputs/apk/debug/app-debug.apk
accelerometer/app/build/outputs/apk/distribution/accelerometer-armeabi-v7a.apk
accelerometer/app/build/outputs/apk/distribution/accelerometer-arm64-v8a.apk
accelerometer/app/build/outputs/apk/distribution/accelerometer-x86_64.apk
accelerometer/app/build/outputs/apk/distribution/accelerometer-universal.apk
```

The app-bundle build is separate because command-line bundle creation needs the protobuf-capable AAPT2 artifact from Google's Maven repository and `bundletool`:

```sh
BUNDLE_AAPT2=/path/to/maven-aapt2/aapt2 \
BUNDLETOOL_JAR=/path/to/bundletool-all.jar \
sh accelerometer/build-bundle.sh
```

That produces:

```text
accelerometer/app/build/outputs/bundle/distribution/accelerometer.aab
```

No special Android permission is required for the ordinary accelerometer.


## Cross-project Android boundary

The reusable NDK ASensorManager adapter now has its canonical generic copy in [isomorphisms/android-NDK](https://github.com/isomorphisms/android-NDK/tree/android-NDK/native/sensors/accelerometer). This repository remains canonical for its compact model, CLI, NativeActivity screen, and device evidence.

## Release identity and unsigned builds

The [manifest](app/src/main/AndroidManifest.xml) owns the Android version for both APK and AAB. Increment the code for each new release. Use an app-specific tag matching the manifest, such as `accelerometer-native-v0.3.0`. The package workflow checks the tag and reads the versions back from all five APKs and the bundle.

For a source build, run GNU Make in this directory with `-f fdroid.mk unsigned`. Set `AICI` and `ICK` to absolute checkout paths at the pinned commits, with the GCC submodule initialized. Set `ANDROID_HOME` and `ANDROID_NDK_ROOT` as for a regular build. The `preflight` target checks all three pairs of GNU assemblers and linkers before GCC materialization. Install the Debian packages binutils-arm-linux-gnueabi, binutils-aarch64-linux-gnu and binutils-x86-64-linux-gnu or place their binaries on PATH. The patch affects only a temporary copy of the pinned compiler recipe. ICK compiles maintained C and the NDK assembles and links the app.

With qualified stages already available, `build-apk.sh --unsigned` produces `app/build/outputs/apk/unsigned/accelerometer.apk`. The optional `build-bundle.sh --unsigned` consumes that APK. Both keep their outputs separate from signed packages. Publishing and signing are separate operations.
