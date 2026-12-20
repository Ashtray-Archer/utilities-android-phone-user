# Kroger in the native storefront

The shopper can inspect a product at a specific store, choose a package to
cover a recipe requirement or add extra packs, and review the result. Only the
shopper's own recipes and the existing two-store sample trip go to files.
Kroger screens and selections live in the current session.

## Type sketch

* A KrogerLocation keeps the location ID as text. A KrogerOffer identifies a
  location, product, item and optional checkout UPC separately. Unknown
  prices, stock, fulfillment and shelf data remain unknown.
* decode_offers takes the requested location ID and the API response. Its
  result is either a diagnostic or a list of offers. encode_offers and
  read_offers exchange that list with the existing length-framed Text codec.
* A shopper selects a store and package, then explicitly matches a compatible
  requirement. RecipeShopping owns pantry subtraction, package rounding,
  surplus, price revalidation and ingredient approvals. A review can produce
  a pickup cart request for inspection. It has no authority to place orders.
* A new location or newer request invalidates prior results. Price, package,
  identity and availability changes block handoff. No floating point price,
  inferred stock count, persistent product table or history ranking is needed.

Use the repository's pinned Idriç frontend for host checks and direct DEX
for native projection. The host client owns external API I/O through ICU.
Native candidates use a synthetic response unless a real connection is
qualified separately. No credentials, private response or cart contents
belong in any file.

## Several searches and one pickup review

The current page and the last observation for a chosen pack have different
lifetimes. A Visit keeps one result page plus only selected rows that are
off that page. A search response can update a row it actually returned.
Only a complete set of location-scoped detail reads can verify a review.

* request_products and request_details advance the visit revision and
  identify the pending operation. Their reply handlers take a revision,
  a framed offer list and the current Visit, returning Either Text Visit.
  A store switch or selection edit invalidates pending replies.
* detail_command projects only store and distinct product IDs for the
  private client. The phone uses local fixtures. No shopper token, recipe,
  pantry, price, item choice or requested quantity goes into that command.
* preview_request requires a checked review and matches each selected
  (store, product, item) to its original quote. The selected item's
  13-digit UPC must survive unchanged, even for a multi-item product.
  Missing, stale, duplicate or changed lines cannot produce a partial cart.
* Back from preview and review preserves the session. Exit drops it.
  No file format for stored recipes or store lists changes.

## Reader handoff

The private reader can run in a terminal reached through an existing
private session. The app has no network permission. Use the existing
Android keyboard and explicit Paste control. Neither side reads the
clipboard in the background. Copy only catalog requests and replies.
Clipboard contents and source labels are untrusted.

* Visit gains a reader source and a temporary list of ZIP results. The
  sample shelf has an empty source. The reader starts without a selected
  store or a source. Its first accepted ZIP reply fixes the source for
  the rest of that visit. A store change drops all picks.
* A request is one bounded line with a new number, the operation and
  its arguments. The number starts from the Android clock for a new
  visit and advances even when a request is cancelled. The reply field
  starts with the request selected for copying and replacement.
* open_reply takes the expected request and pasted text and returns
  Either Text (Text, Text). Verify both the complete echo and the store,
  identities, source and field bounds before applying anything. Reject
  extra or stale rows. This detects mix-ups. It cannot authenticate a
  sender or prove the age of a quote.
* A selection edit or another lookup cancels approval. A complete detail
  reply enables a local pickup preview. Never use sample rows as a fallback
  for a reader visit. No private data is written to recipe or list files.
