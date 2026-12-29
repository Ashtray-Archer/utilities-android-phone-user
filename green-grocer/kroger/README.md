# Kroger at Plymouth and Nixon

Open **Stores → Kroger · Sample shelf**. The first store is
[Plymouth Nixon](https://www.kroger.com/stores/grocery/mi/ann-arbor/plymouth-nixon/018/00605)
at 2641 Plymouth Road in Ann Arbor. Its location ID is `01800605`.
Products, UPCs, stock, aisles, prices and a second test location are invented.
The store link opens Kroger in a browser. The Android app makes no API calls.

## Two ways to fill a basket

* Search for rice, add a pack, then review the regular subtotal and preview
  the pickup list. Promotions appear separately. A ZIP search for 48105
  includes a test store with a different shelf and price for the same product.
  Changing stores drops the picks. Exit returns to Stores.
* Start with the recipes and servings selected in Green Grocer. Choose
  **Use this pack** beside a matching ingredient. The planner combines
  ingredients and subtracts the pantry before rounding up to whole packs.
  An extra pack stays separate from that decision. An unmatched ingredient
  stays visible. A change of price, pack, UPC or availability blocks preview.
  Pack sizes can use metric mass or volume, pounds, ounces, US gallons,
  US fluid ounces or whole counts. The planner keeps weight and volume
  separate and leaves ambiguous multipacks unresolved.

The US gallon is 231 cubic inches or 128 US fluid ounces. Conversions use
exact fractions from the [NIST tables of units](https://www.nist.gov/document/2025-nist-handbook-133-appendix-e).

The rice test combines 200 g and 400 g, subtracts 100 g at home and chooses
two 300 g packs at $2.40. The review shows $4.80 and 100 g left over. The
preview uses the selected item's string UPC and quantity 2. To try a second
search, leave the rice selected, search for milk, add one bottle and open
Review. The combined regular subtotal is $6.75. Searching for something
with no results also leaves both choices intact. Android Back returns from
preview to review, then to the shelf. Exit ends the visit.

There is no Send operation.
Kroger picks exist only during the visit. Hardware and Indian grocery retain
their saved list. No Kroger offer enters that list or a purchase history.

## Use the reader

Use a private terminal on a trusted host. Start the
[read client](host/attempt.md#copy-a-request-from-the-phone) with
`kroger-read phone demo` to try the exchange without an account.
The sample shelf works without a terminal.

1. In **Stores → Kroger · Reader**, enter ZIP **48105** and tap **Search**.
2. Tap **Copy request**. Paste the line in the running reader and press
   Enter. Copy the complete reply line. Back in the app tap **Paste reply**
   and **Use reply**. Select **Plymouth Nixon**.
3. Search for **rice** using the same exchange. Add two 300 g jasmine
   rice packs. Search for **milk** and add one 1 L bottle.
4. Tap **Review**. This time the request contains the store and both
   product IDs. Copy it, paste the response and check the **$6.75**
   demo subtotal. **Preview pickup** shows three packs and two UPCs.
   Nothing is sent to a cart. A quantity change requires **Recheck**.

With a registered application the private host can instead run
`kroger-read phone certification` or `kroger-read phone production`.
The first ZIP reply fixes the source label for the visit. Exit before
switching sources. Never paste credentials. The clipboard can reveal
your ZIP, searches and product choices. The app checks the request
number, query, store and product identities. It cannot prove who copied
the reply or when the prices were observed. Use a trusted session.

Each phone search reads the first page. A reply can contain at most
16,384 Unicode characters and 100 item rows. A failed exchange has no
fallback to the sample shelf. A rejected reply can be replaced with
**Paste reply** or the request recovered with **Reset**.

## Read client

The [private host](host/attempt.md) can request a ZIP search, a store,
a page by term or brand, or a specific product at a store. Its `refresh`
command reads a set of up to 50 distinct products at a single store. One
application token covers the batch. A failed read stops the batch before
any result is returned. Its plan command
uses the same exact package arithmetic as Android. Recipe and pantry quantities
stay local to the planner. The client uses separate application credentials
for certification and production. The phone has neither credential.

The host and Android share the response decoder, offer format and planner.
Each search replaces the visible page. Only selected rows survive off the
page. Review reads the selected products again, including those outside the
latest search. The store, product and item identify a pack. If a variant
vanishes, a quote changes or a refresh arrives late, the old approval
cannot authorize a preview. See the [public API notes](../kroger-api.md).

The host has been exercised against the [offline demo](fixtures), a
loopback HTTP service and Kroger Certification. The Certification check
found the intended store and matched a returned search item to its detail
response. Production prices, availability and UPC mapping
need live verification. An automatic phone connection would need an
authenticated channel to the host.

The [public collection](https://www.postman.com/kroger/the-kroger-co-s-public-workspace/documentation/ki6utqb/kroger-public-apis)
describes separate shopper authorization for adding to a cart. The
[public cart operation](https://www.postman.com/kroger/the-kroger-co-s-public-workspace/request/mwiie4o/add-to-cart)
requires PUT. The current ICU transport supports GET and POST. A future
cart handoff must revalidate the reviewed lines and preserve an unknown
outcome after a lost response. Repeating the request could add items twice.
Kroger handles checkout.

## Local stores

**Evergreen menu** opens [Evergreen's own ordering page](https://www.evergreen-restaurant.us/online/store/evergreen/category/Classic)
for 2771 Plymouth Road. The browser owns menu choices, availability and
checkout. No documented public menu API was identified. The app sends
no recipe, pantry or basket data in either store link. A restaurant dish
and a purchasable grocery pack remain separate choices.

## Checks

Run `green-grocer/_/check-kroger.grease` with absolute paths for the
application, pinned frontend, Grease executable and a fresh output directory.
It checks 16 response cases, 8 input cases and 27 shopping and data format cases.
The [host replay](host/attempt.md) checks 62 HTTP requests on loopback,
20 commands refused locally and the multi-product preview.
The Android workflow separately exercises search, keyboard input, pack
review, preview and exit with the installed observer. A compiled APK or a
successful host test alone does not establish installed behavior.
