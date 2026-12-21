# Find a Kroger store or product from the native keyboard

## Type sketch

A search field is a temporary FieldText. Contents are Unicode text, with
selection and any composing region expressed in Android UTF-16 units.
It shares the recipe editor's keyboard transitions and platform callbacks.

* encode_query : FieldText → Text
* read_query : Text → Either Text FieldText
* edit_query : text_command → Text → Either Text Text
* editor_done : EditorSession → EditorSession

Only a valid current target can edit or submit. Entering a field or clearing
it changes its generation. A stale callback cannot write to a new query or
to a recipe field. Back restores the visit without submitting. Done invokes
the same visible search control as a tap. These actions never save a query
to a recipe or shopping list.

The single-line limit is 80 Unicode code points for this interface. Tabs,
line breaks and control characters are rejected before forwarding terms
to a tab-delimited request. The search operation validates ZIP and product
constraints when submitted so incomplete text stays editable.

## Verification boundary

Use the pinned Idriç frontend for host assertions and the direct DEX
backend for the native app. Host checks exercise editing, composing, stale
targets, cancellation and submission. An installed Android keyboard
requires separate observation.
