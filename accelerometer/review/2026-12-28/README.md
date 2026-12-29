# Accelerometer review probes • 28 December 2026

This archive contains Linux host tests and their observations. It contains no installable APK, private conversations, Android SDK or compiler. The host used ICK at c61e448251744a2f40ad743ebef1a027bdcd2f9d, built as x86_64-linux-gnu. The [compiler stage](https://github.com/Ashtray-Archer/utilities-android-phone-user/actions/runs/42005211442/artifacts/13403384965) came from the charcoal build. Its ZIP SHA-256 was a8725b993a92632cd614ee06aea506b9efadddc1f3f256e1bde562f497c9e456. The qualification receipt is in build/ick-stage.tsv. Host linkage used the distribution's version 14 runtime directory. ICK's own cc1 parsed the application source. The native glyph qualification from [ai-ci](https://github.com/isomorphisms/ai-ci/tree/4ea071a96239f3a29ca6d98454feb59947d87cfe/ick-host) passed on this host.

## Reading the evidence

- sensors/ contains original review harnesses for the live callbacks and command stream. Reproduction succeeds when the historical defect recurs. The accompanying README describes the platform shims, Make targets and inputs. Each run uses a clean output directory and historical sources retrieved from Git.
- render/ contains the orientation and cache probes, per-glyph work counters, records and six lossless previews. Its README describes building from the same pinned sources. Use VARIANT=font for the next step.
- experiments/ replays the [31 previously stored readings](https://github.com/Ashtray-Archer/utilities-android-phone-user/blob/4d607ce9b6e78b7dcf4ff32e1c2cd6558b1083e3/accelerometer/media/replay-v0.2.0.csv), followed by six explicitly named constructed cases. The earlier decimal screen reading is entered as a test input. It is not a raw sensor record. Results are under experiments/results.
- build/ includes original host test summaries for three revisions, one inspection fixture, and package data. Run check_packages.py with Python 3 and one or more directories of extracted Accelerometer distribution APKs as arguments. It prints ZIP offsets, native program-header data, and digests. The script assumes the recorded native APK layout and checks the uncompressed payloads. It does not verify signatures or simulate Android installation.

## Font experiment

After the font rendering probe, run the experiments Makefile's all target on Linux with the same ICK and RUNTIME variables. Supply FONT_RUN as the absolute path of the font subdirectory produced by the rendering probe, and OUT as a fresh absolute output path. The Makefile also uses Python 3 with zlib for a size estimate. All paths should be free of whitespace. No downloaded source is edited.

The cost target observes the Subpixel API and path report without changing results. The masks target enumerates the title, axes, signs, digits, fractions, units and NO SENSOR at the five current width buckets from 360 pixels upwards. It calls the pinned 5×7 API at zero phase. It omits blank spaces, which the app skips, and deduplicates identical character and scale pairs. The file size estimate excludes the index and any reader. The compare target intercepts the coverage call on the host and returns those same precomputed bytes. It checks the eight output files against the reference hashes and records timing. The initial lookup includes reading the uncompressed host files. No APK loading, asset decompression, device timing or Android implementation is implied. Byte equivalence deliberately preserves existing layout faults.

## Build identification

The names fix, font, oldChar and char in build/packages.tsv correspond to the following workflow artifacts.

| Directory | Source | Distribution run |
|---|---|---|
| fix | 72cb2f8, same Git tree as afd4e61 | [52049153971](https://github.com/Ashtray-Archer/utilities-android-phone-user/actions/runs/52049153971) |
| font | b4587cf | [40026397324](https://github.com/Ashtray-Archer/utilities-android-phone-user/actions/runs/40026397324) |
| oldChar | 7dfacda | [41951695167](https://github.com/Ashtray-Archer/utilities-android-phone-user/actions/runs/41951695167) |
| char | 44a5bc5 | [42005211442](https://github.com/Ashtray-Archer/utilities-android-phone-user/actions/runs/42005211442) |

Review findings are on [acquisition](https://github.com/isomorphisms/ai-ci/issues/455), [font cost](https://github.com/isomorphisms/ai-ci/issues/456), [rotation](https://github.com/isomorphisms/ai-ci/issues/457), [CLI output](https://github.com/isomorphisms/ai-ci/issues/458), [native package alignment](https://github.com/isomorphisms/ai-ci/issues/459), [updates](https://github.com/isomorphisms/ai-ci/issues/137#issuecomment-8163158244) and [dependency records](https://github.com/isomorphisms/ai-ci/issues/190#issuecomment-8163166002).
