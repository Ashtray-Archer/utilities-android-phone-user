# Txtpad first note

Open Txtpad and write in the large dark text field with the phone's usual
keyboard. **Save** checkpoints the exact text as a plain UTF-8 file. Open
Txtpad again to continue from that checkpoint. **Export copy** opens Android's
document picker to save a standalone text file that another app can read.

This first version has one persistent note. The note lives in app-private
storage as `note.txt`. Save your latest edits before picking a destination
for a copy outside Txtpad. Saving and exporting finish on the worker thread.
Keep the editor open until **Saved** appears if you are about to force-stop the
process. The draft remains on screen if writing fails. An interrupted or
canceled export leaves the saved note intact. An external provider that fails
partway through export may leave a partial new copy at the selected destination.

## Build and scope

The Activity uses a standard Android multiline EditText. The small Android
boundary assembles directly to DEX with the same pinned Smali tool used for
the repository's Android acceptance helpers. The app needs Android API 26.
There are no native libraries, so the same APK bytes cover the A1 and C67
Android runtimes. Physical input and timing must still be checked on each.

Run `grease build.grease SDK SMALI_JAR TEST_KEY OUTPUT` with absolute paths
and a fresh output directory. The SDK needs platform 34 and build-tools 35.0.0.
The build validates the assembler digest and existing internal test signer
before creating the app and observer APKs. User delivery requires the package's
registered release signer.

## Acceptance

The hosted observer launches the real Activity, inputs a two-line note through
the EditText input connection with Greek, mathematical arrows, a supplementary
letter, and a combining accent, then activates **Save**. It independently reads
and compares the exact published UTF-8 bytes, including the final newline.
A second invocation after a forced stop compares the visible text with the same
fixture. The observer records elapsed time to an enabled editor and from
injected input through Save to a matching file, polling at 100 ms. These
instrumented times exclude Gboard gestures and visible display latency.
The observer is a separate package with the internal test signer.

For the device check, use the usual keyboard. From the launcher, wait until the
text field can accept input, then swipe-type one word and enter a second line
with ordinary punctuation or Unicode. Tap **Save**, wait for **Saved**, close
and reopen Txtpad, and compare the exact visible note. Choose **Export copy**,
cancel the picker once and make sure the original is still visible. Then export
to local storage, open the file in a different text app and check the newlines
and Unicode. Capture launch to usable editor, keyboard request to usable
keyboard, first key to visible response and Save to acknowledgment. Record the
actual keyboard and handset separately for each run.
