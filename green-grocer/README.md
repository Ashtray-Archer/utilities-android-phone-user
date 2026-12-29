# Green Grocer

The native Android app opens at Stores. **Kroger · Sample shelf** uses
simulated products and prices at Plymouth Nixon. **Kroger · Reader** lets
you [exchange requests with a private catalog reader](kroger/README.md#use-the-reader)
and check selected packs before pickup preview. Evergreen opens the
restaurant's own Plymouth Road menu in a browser.

Choose Carpenter Bros. Hardware or the
sample Indian grocery, browse a department, and add packs to one local shopping
list grouped by merchant. The front display uses the device month, stocked
items, optional sample purchase history and any remaining selected recipe
ingredients. [Catalog data and sources](storefront/README.md) describe the
26 hardware items, 28 groceries and sample purchase records.

Open Recipes to create or import a recipe, adjust servings and deduct pantry
stock. Recipes retain their sources and save as strict UTF-8 files with atomic
replacement. Shopping-list edits also save atomically and the current trip
reopens after the app process ends. A changed pack or price keeps its previous
values until the shopper accepts the new details. Missing products stay on the
list until the shopper removes them.

Idriç owns all recipe and shopping decisions. C renders model-supplied text,
handles touch geometry, and transports bytes. The recipe candidate does not
link the old C cart model. See [recipe-android.md](recipe-android.md) for the
native boundary, build helpers, test scopes and current review. The stable
package and existing public test signer are retained; recipe candidates use
version code 3. Host, ART, installed-emulator and physical-device evidence are
separate gates.

New recipe and Edit recipe open an isolated draft with ingredients, exact
fractional or decimal quantities, servings, preparation, source links and notes.
The Android keyboard edits checked Idriç text, including composition, selection
and clipboard operations. A failed or invalid save retains the draft; Cancel
asks before discarding changes. Saved recipes change only after durable save.
The store catalogs and prices are offline fixtures. Recipe review still requires resolved product matches.
[recipe-idric.md](recipe-idric.md) describes the wider exact planner;
[recipe-files.md](recipe-files.md) describes its storage adapter. The model has
52 host cases, the recipe codec has 24, and the screen/session and editor
suites have 37 each, with independent source mutations and Android checks.

## Historical C cart specimen

An offline, session-only sample catalog and cart, intended as a small native
application whose semantic state can be inspected independently of Android.
The selected interaction and architecture are in [star-review.md](star-review.md).

The one-screen NativeActivity builds for A1 and C67. Browse eight products,
adjust amounts, remove products, switch to selected products, scroll, and read
the exact total. The cart lasts for the process session. [execution.md](execution.md)
separates host tests, Android builds, candidate packaging, producer approval,
and the still-unrun physical acceptance.

## Independent cart core

[model/cart.h](model/cart.h) exposes catalog validation, add, set amount,
remove, amount lookup, total and derived browse/selected rows.
[model/cart.c](model/cart.c) has no Android or renderer dependency.
[fixtures/catalog.c](fixtures/catalog.c) supplies eight sample package products;
its NULL image keys deliberately request local placeholders in a later renderer.

The catalog must be immutable, contain unique nonzero identity tokens and have
at most 64 products. A zero-initialized cart is empty. Only its populated prefix
is state: unique catalog identities with positive 32-bit amounts. This fixed
storage bound keeps allocation outside the specimen; it is not a proposed
limit for real stores. Names and units may repeat. Catalog ordering can change
without changing cart identities.

Money is unsigned 64-bit sample USD cents. Both multiplication and accumulated
sum are checked. Each transition validates the incoming state, changes a local
candidate, checks the candidate total, then commits it. Unknown products,
invalid state, out-of-range amounts and monetary overflow leave state unchanged.
Zero set amounts remove entries; removing an absent known product is a no-op.
Errors do not repair corrupt state by silently omitting products.

Browse and selected rows follow catalog order. Row amounts, subtotals and the
grand total are projections, never cached cart state. The selected-product
count is `cart.count`; it differs from the sum of unit amounts. Filtering belongs
to presentation. The renderer must consume these outputs rather than maintain
a parallel quantity or money model.

[model/cart_test.c](model/cart_test.c) contains independent expected totals,
boundary transitions and deliberately invalid states. The source files for
the bounded semantic executable are exactly `model/cart.c`,
`fixtures/catalog.c` and `model/cart_test.c`. They require C17 and the target's
standard C library. The selected build path is **ICK + NDK**: ICK compiles
`model/cart.c` and `fixtures/catalog.c`; NDK compiles the target verification
runner and later Android adapter, and links the ICK-produced objects. Each
compile/link stage is recorded separately. The host lane executes the tests
and passes. Both Android lanes compile/link the same tests; their target
execution remains **NOT_RUN**.
An ICK failure or missing required capability must be reported to the user with
the exact pin and reproducer. Do not silently recompile the core with NDK.

The historical [Idriç attempt](../examples/autogenerated/green-grocer-cart/attempt.md)
typechecks and emits its actual one-step handoff. The DEX backend rejects the
cart function ABI. It does not participate in either application build. The
recipe candidate uses the subsequent recipe-first modules and checked DEX path
described above.

## Historical C specimen build boundaries

Run the maintained Grease helpers on a verified build host, using absolute paths.
Each prints its full argument interface when invoked without arguments.

- [_/check-core.grease](_/check-core.grease): pinned ICK objects, NDK runner/linker,
  required canonical ai-ci preflight, and source/tool/output digest receipts.
  Targets: `host`, `a1`, `c67`.
- [_/build-native.grease](_/build-native.grease): validates the matching core
  receipt, compiles the Android adapter with NDK, then links the ICK objects.
- [_/package-native.grease](_/package-native.grease): validates the native receipt
  and invokes the maintained `android-NDK` NativeActivity packager. Package,
  version, ABI, alignment, signer and absence of DEX are checked.

ICK is pinned to `64fab64ff47acc627ce1154c3118f0232390cad5`, ai-ci preflight to
`8bf8be153f792c4def251287ed85543d1fe24f07`, NDK to r29 `29.0.14206865`,
and the packager to `7c61ee43e75f7c2dab9288edb0e10055898b36e6`.
SDK platform/build-tools are 36. The helpers consume existing toolchains;
they do not bootstrap another build infrastructure.

The stable test package is `org.isomorphisms.greengrocer`, version code 1.
Its existing public test key comes from `isomorphismes/wegert`, commit
`89dcfb840cec1a66ee04c7f7404954cbd6c09839`, `_/build/app/wegert-debug.keystore`.
Certificate SHA-256:
`de9b1d47c5a65e6d46a204b79dd9ee566b9d3c9832ba81ebc4213d3392e92ff9`.
No key is generated per build. Packaging success does not grant producer approval
or establish device behavior. The normal producer currently rejects the
unregistered package lane; see [execution.md](execution.md).
