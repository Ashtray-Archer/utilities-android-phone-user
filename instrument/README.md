# Sensor instruments using the continuous font

Gyroscope and Magnetometer previously contained only `.gitkeep` files. This
small shared native adapter establishes the actual acquisition-to-text path:
Android's gyroscope (rad/s), magnetic field (microtesla), or light (lux)
events → finite raw readings → unchanged units → canonical Subpixel glyphs →
the native window. It does not claim a pre-existing application was upgraded.
No calibration, smoothing, fusion or synthetic readings are introduced.

The shared source selects its Android boundary at compilation:

| Kind | Application | Reported quantity |
| --- | --- | --- |
| 1 | Gyroscope | Android x/y/z angular velocity, rad/s |
| 2 | Magnetometer | Android x/y/z magnetic field, microtesla |
| 3 | standalone Ambient Light | Android light level, lux |

All font geometry and sampling stay in `rough.framebuffer` at the pinned font
revision. The adapter only caches glyph coverage and blends text onto a window.
All masks are derived from this renderer. No second font is maintained.
Missing sensors and failed activation are displayed explicitly. Sources are
disabled on loss of focus. Activation drains the previous queue before enabling
the sensor. Ambient Light starts on resume and keeps readings through window
creation and focus gain. It accepts a repeated initial timestamp after a new
activation and rejects out-of-order events within one activation. A reported
zero is a measurement. Before the first valid event there is no number.

The light build uses host ICK to generate a read-only cache from the pinned
Subpixel renderer for all supported text sizes. The host test compares every
mask to fresh coverage and drives the Android event loop with a scripted queue
and a padded window. The other instruments still build their cache on demand.
The logged runtime cache size counts heap allocations only. The first successful
light reading post per activation logs the elapsed time from registration to
first event handling, then from that event to the post. Both are app timings.

The existing host packaging interface accepts `gyroscope` or `magnetometer` as
its application selector. Kind 3 uses an explicitly supplied standalone
`AMBIENT_LIGHT_ROOT`, preserving separate repository ownership and package ID.
ICK compiles maintained C. The NDK handles upstream glue, assembly and linking.
This adapter does not establish Idriç compiler generation or execution.

The workflow builds ARMv7, ARM64 and x86-64 APKs, inspects identity and ELF
contents, then checks same-candidate replacement, process launch and a posted
frame on an emulator. Those are configured checks until their actual run passes.
No physical A1/C67 result or sensor accuracy follows from emulator acceptance.

## Interpreting an Ambient Light startup

Tap the meter to show the current activation in milliseconds. Tap again to
hide it. The normal display and lux units stay unchanged. A dash means the
milestone has not been observed or its clock was unavailable.

The Instrument log contains startup records alongside the existing frame
log. Each registration attempt gets its own number within one activity.

* `light_start` records the kernel process start from field 22 of
  `/proc/self/stat`, the entry to `android_main` and sensor setup. Process
  age at entry is approximate to one clock tick. Android may reuse a process
  or pre-fork it, so this does not measure the time since the launcher tap.
* `light_activation` measures the call to register for unbatched reports.
  A failed call or missing sensor cannot establish a waiting interval.
* `light_event` marks the first finite, nonnegative lux value accepted after
  registration. This measures delivery to the native loop, including any
  time spent drawing or dispatching other messages. It does not measure the
  integration time of the physical detector.
* `first_lux` follows the first successful post with a measurement. It
  includes time from native entry, from resume and from the first valid
  event. A batch may have a newer value by the time the frame is posted.
  The post excludes compositor and display scanout. The glyph counter
  includes mask lookups and any runtime rasterization in the main readout
  through that post, including waiting frames. It overlaps rendering.
  `light_frame` records earlier posts separately. The app uses boot time for
  milestones and the existing monotonic clock for individual draw durations.

When no event arrives the loop sleeps. A failed first measurement lock or
post gets up to three retries at 16 ms intervals. A tap or window redraw
can still repaint it afterwards. There is no deadline that invents a zero.

A new timestamp with the same lux value advances event ordering without
repainting an already posted measurement. Window redraws and taps still
paint. A failed post cannot make the next identical value disappear.
