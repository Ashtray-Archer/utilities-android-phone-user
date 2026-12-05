# Find an old text from a few remembered words

Give the search a snippet of an SMS body and read the newest matching messages
first. If two messages contain the same words, keep both messages and their
provider row IDs.

This first slice is the checked Idriç search over an injected cursor. It
implements the first executable gate in the
[original August roadmap](https://github.com/Ashtray-Archer/utilities-android-phone-user/blob/5ef54d610415d91543ae42b000d336419f2ce72c/plans/search-text-messages/roadmap-and-tests.md).

- Matching is case-sensitive and exact. Text is decoded Unicode, so exact
  code-point substring matching is equivalent to exact byte substring matching
  over well-formed, canonically encoded UTF-8. Normalization is a future mode.
  An empty query returns `empty_query`.
- The source supplies one row at a time, newest date first and descending row
  ID for equal dates. A row that violates this order produces a store failure.
- The caller sets both the result limit and the maximum number of stored rows
  to examine. The latter can return a partial result explicitly. Cancellation
  is checked between reads. Cancelled, denied, or unavailable searches have
  distinct outcomes.
- The cursor owner opens and closes the source. The search neither acquires
  permissions nor writes any source rows.

## Next Android slice

Implement the narrow read-only `ContentResolver` bridge using the URI,
projection, and ordering in `SmsStore.idric`. Convert Android strings
explicitly to well-formed Unicode and test the policy for malformed surrogates.
Use only the caller-owned provider cursor, emit a failure for denied or
unavailable access, and close the cursor on success, failure, and cancellation.
Keep the provider boundary separate from the screen and leave the default
messaging role with the installed app.

The first screen should use the same entry point against generated rows.
Find a fragment, open a result by its stable row ID, show surrounding messages
from its conversation, and return to the same search position. Establish a
stable conversation identity for that view before using a raw address to
infer context. Plain SMS provides the first dataset. MMS, RCS and contact
resolution require separate provider work.

## Verification

`SmsSearchContract.idric` is an executable synthetic cursor contract. The
hosted `SMS search contract` workflow runs it with the pinned Idriç compiler.
The checks include two addresses sharing the same body, equal timestamps,
multiline text, supplementary Unicode, absence of matches, partial scans,
order violations, denied access, and cancellation before the next read.
