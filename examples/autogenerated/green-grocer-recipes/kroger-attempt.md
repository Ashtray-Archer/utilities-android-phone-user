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
