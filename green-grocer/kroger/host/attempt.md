# Kroger read client on a private host

This is the Grease and ICU entry point for Green Grocer. An explicit search,
one page or a detail request returns a single framed list of locations or
offers for the shopping session. A single-product plan returns a readable
pack and cost report. The host owns application authorization.
The Android package never receives a client secret.

## Type sketch and effects

* The pure request parser takes a list of text fields and returns either a
  refusal or a location or product lookup. Each product lookup retains the
  location ID. The request target percent-encodes UTF-8 search terms once.
  A detail result must match the requested identity.
* The environment selects one of two fixed Kroger HTTPS origins, each with its
  own private Basic value. A synthetic branch uses a numeric loopback port
  and a fixed test value. No free-form host or path is accepted.
* The client obtains one application token with ICU over HTTP(S), checks its
  lifetime before each authorized GET and passes the response to KrogerJson.
  It emits a KrogerWire projection or a plan report. Failed requests, invalid IDs and
  missing credentials produce generic diagnostics. Nothing retries a quota
  failure or starts a new page automatically.
* Idriç uses the Chez host backend and the ICU Response library with Idric-Net.
  The ICU CLI alone lacks credential headers. Its native transport accepts GET
  and POST only. Neither shopper authorization nor a cart write is attempted.

### Refresh a selection at one store

The input is a store ID and a nonempty list of unique 13-digit product IDs.
The local limit of 50 products bounds the cost of one action. Validate the
entire command before requesting credentials. A single `CatalogAccess` value
holds the registration, scoped bearer and time interval for this invocation.
`refresh_details` returns `IO (Either Text (List KrogerOffer))`. Each step
reads one store-specific detail resource and verifies the product identity.
Keep every returned item variant in request order. Stop on the first failure
and write nothing to stdout. Only the complete list may cross the wire.
The shopper's item choice, quantities, pantry and recipes stay local.

### Phone session

Choose one source for the process. `reader_fields : Text → Either Text (List Text)`
checks one phone request before network access. Use the
same catalog validation and projections as one-shot mode. A session keeps
at most one `CatalogAccess` in memory. Reuse it for consecutive requests
with the same scope until expiry. Discard it on a scope change, clock
rollback before the token's start or a failed read. Never retry an operation
without a new command.

The demo reads embedded fixture bodies only. It cannot acquire credentials
or open a connection. For either path, `reader_reply : Text → Text → Text →
Either Text Text` binds the source, original request and completed projection.
Write one successful reply with a newline and flush it before the next
read. Diagnostics go to stderr. End of input ends the session.

## Verification

The loopback observer must check the real HTTP methods, targets, header
values and form bytes separately from the decoded outputs. The private host also completed a Certification store search, product
search and detail recheck. Production and physical Android exchange
remain unverified.

The Grease check expects 79 HTTP requests over a loopback socket, comprising
35 client-credential exchanges and 44 reads. The observer compares request
lines, headers, body bytes and ordering. It records only fixture methods,
targets and statuses. The one-shot checks require 20 local refusals and no output
from failed reads, including a mismatched or empty second product, a quota
response halfway through a selection and a token expiring during the first GET.
Search cases include a brand filter, start offsets, UTF-8, a literal plus sign,
an ampersand, repeated spaces and an alphanumeric store ID.

The phone session contributes 5 grants and 12 reads. Its first reply must
arrive while stdin remains open. The observer expects a different bearer
after changing scope and again after a rejected GET. The next command
after rejection asks for a different product, so a silent retry fails the
test. A quota error in the middle of a selection must leave no partial
reply. Two final store requests straddle an expiry. The check compares
every reply and diagnostic for both loopback and offline sessions against
the expected text, including the source and exact request.

## Build and replay

Use the qualified Linux x86-64 Grease launcher from the app's recipe workflow.
The verified engine SHA-256 was
`7e31cd05b7a9d8fb2a4a9e003a7f3fcb0159138506d17f0fb28da8cbe22aa85c`.
This host required `ASAN_OPTIONS=detect_leaks=0`, as in that workflow.

| Host input | Verified revision or artifact |
| --- | --- |
| [Idriç](https://github.com/isomorphisms/Idric/tree/2bce7677f513d711875e978bd6f5ad28b9e54d58) | `2bce7677f513d711875e978bd6f5ad28b9e54d58`, with the recipe lane's built Chez frontend, base, prelude, network and linear libraries |
| [Idric-Net](https://github.com/isomorphisms/Idric-Net/tree/95428e0d7ee3927cb61c5cbaca239159dc1fbdc8) | `95428e0d7ee3927cb61c5cbaca239159dc1fbdc8` |
| [ICU](https://github.com/dilapidated-shed/icu/tree/ab264e10820478437b850413c388f91e6e4b47b2) | `ab264e10820478437b850413c388f91e6e4b47b2` with its existing native `libicu_transport.so` at the repository root |
| ICU library SHA-256 on this host | `990f6fa0d805661608fa6fb1a046ba6e939e29bec10828641971d859b7ebf501` |

Run [build.grease](build.grease) with five absolute paths in order — the app
repository, Idriç, Idric-Net, ICU and a fresh output directory. It stages
only the required source, compiles the client, observer and trip check,
and writes input and program hashes. Run [check.grease](check.grease)
with the absolute app repository, build output and fresh evidence directory.
Rebuild when the checked sources change. Both scripts consume existing
toolchains. They need no shopper account.

Run [check-phone.grease](check-phone.grease) with the absolute output
directory from `green-grocer/_/check-kroger.grease`, the reader build
directory and a fresh evidence directory. This connects the host-compiled
Android editor model and reader over standard input and output. It checks
the exact four requests for rice and milk, the $6.75 preview, two separate
one-cent price changes and a wrong ticket, source or store. It does not
exercise Android's clipboard.

## Private use

For live reads choose `certification` or `production`. The corresponding
private process variable is
`KROGER_CERTIFICATION_BASIC` or `KROGER_PRODUCTION_BASIC`. Its value is
the [registered application](https://developer.kroger.com/manage/apps/register)
credential pair encoded as Base64 of `client_id:client_secret`, without the
Basic prefix. Use separate registrations. Keep the value out of source,
command lines, build jobs, phones and diagnostic output. The test-only
`fixture PORT` mode uses dummy authorization at 127.0.0.1.

### Copy a request from the phone

Run `kroger-read phone demo` to try the complete exchange offline.
For the registered host use `kroger-read phone certification` or
`kroger-read phone production`. The loopback check uses
`kroger-read phone fixture PORT`. Each mode keeps the selected source
until the process exits. It opens no listening port.

Copy the phone's request to the running reader and press Enter. Copy the
complete single reply line back into the same phone request. Keep the
request number supplied by the phone. The numbers below are examples.

```text
GG1 101 stores 48105
GG1 102 search 01800605 rice
GG1 103 refresh 01800605 0000000000210 0000000000123
GG1 104 search 01800605 milk
GG1 105 search 00009999 rice
```

The demo has two locations in ZIP 48105. Store `01800605` has jasmine and
brown rice, whole milk, eggs and apples. The second store `00009999` has
jasmine rice at a different price. Demo search matches part of a description,
ignoring case. Refresh returns all variants of each requested product in
request order. The demo uses the embedded JSON examples only.

Each request must end with LF or CRLF. An invalid command, a failed read
or an unterminated line produces a diagnostic on stderr without a reply.
The session waits for another request until EOF. Registration errors at
startup exit with failure. No session writes an application token to the
phone. Consecutive valid requests with the same scope can reuse a grant.

The reply contains a source label, the exact request and its projection.
These checks catch a mix-up between requests. Anyone with access to the
clipboard could still substitute a reply. Use a trusted private session,
keep its clipboard and terminal history private and clear copied data when
finished. A direct phone connection would need an authenticated channel.

### One-shot mode

Run `kroger-read certification`, `kroger-read production` or the loopback
test command `kroger-read fixture PORT`.
Provide one UTF-8 line on standard input. Separate fields with tabs.
Search words may contain spaces. The client percent-encodes them.

| Operation | Following fields in order |
| --- | --- |
| `stores` | Five-digit ZIP |
| `store` | Eight-character alphanumeric location ID |
| `search` | Location ID, search term, optional start, optional brand. Leave start empty to filter by brand on the first page. |
| `brand` | Location ID, brand, optional start |
| `product` | Location ID, returned 13-digit product ID |
| `refresh` | Location ID, then 1–50 distinct 13-digit product IDs separated by tabs |
| `plan` | Location ID, product ID, item ID, unit, quantity required, quantity at home |

The [product search contract](https://developer.kroger.com/api-products/api/product-api-public)
allows at most eight words in a search term, counting each space as a
separator. Enter at least three characters. The client also limits terms and
brands to 80 characters each. Omit the start offset on the first page.
Supply a count of 1–250 products to skip on later pages.

For example, this synthetic selection rechecks milk and rice in one command.

```text
refresh	01800605	0000000000210	0000000000123
```

The plan prints a human-readable report. Other successful operations return
a single `KrogerWire` message without a newline on stdout.
The process exits after that command. Errors are nonzero
with diagnostics on stderr. Location reads request no additional scope.
Product reads request `product.compact`. Each invocation gets its own
application token. An expired token or a rate limit ends the request.
The client never automatically pages or retries. The page limit is ten
products, which may contain several items each.

Keep these projections in an authorized session only. Never persist the
output as a catalog or feed it to a comparison service. ICU uses private
temporary files under `TMPDIR` (default `/tmp`) and removes them
before returning normally. A crash can leave temporary files behind.
For live deployment provide an isolated memory-backed temporary directory
and set `TMPDIR` to its absolute path. ICU can follow GET redirects and
removes authorization across origins. The reader refuses any redirected
result. This capture API does not expose Retry-After.

The pinned ICU accepts identity encoding. A compressed reply can produce
an encoding error even for a non-success status. Do not infer whether a
credential is valid from that error.

## Shopping-session check

`KrogerTripCheck` takes the synthetic evidence directory and reads the
projections from the real host client. It drives `KrogerVisit` from the store
selection through package planning to a request preview, with no cart
transport. Its independent expectations cover exact 200 g and 400 g recipe
needs, 100 g on hand, two packs, surplus, total and checkout identity. A
changed quote, changed UPC, stale revision or wrong store cannot reuse the
selection. Only the loopback check may write the fixture outputs.

The host check passed from the recorded responses. It required the exact
pickup preview for UPC `0000012345678` and quantity 2, $4.80 regular subtotal
and 100 g surplus. After a separate milk search, refreshing both products
returned a $6.75 combined subtotal. Two further runs kept the original
search replies and changed one detail price by one cent. Raising rice to
$2.41 failed the single-product match. Raising milk to $1.96 in the combined
refresh failed the two-product check. Both mutations exited 1. These are
synthetic host results. No request was sent to a real Kroger cart.

## Single-product plan

A private `ShoppingGoal` holds an exact item ID, required amount and owned
amount. `read_goal` validates both amounts before the network call.
`plan_report` takes the decoded offers for the requested product and selects
the explicit item. The host sends only the same product detail target as
`product`. The quantities and chosen item ID stay local. The app's
`KrogerVisit` planner decides which packs satisfy the demand. The host
formats the exact result and displays unavailable facts as unknown.

Enter a positive required quantity and a nonnegative quantity on hand in the
same unit. Use g, kg, mL, L or each. Decimals and fractions are exact. Counts
must be whole. The report keeps the original pack label and shows weight in
grams, volume in millilitres and counts as individual units. It rejects
variable-weight packs and incompatible dimensions. Pickup eligibility, stock
and regular price must be confirmed before it quotes a purchase.

This synthetic standard-input record uses tabs.

```text
plan	01800605	0000000000123	0000012345678	kg	3/5	0.1
```

The observed output was

```text
Kroger 01800605 · Sample jasmine rice · 300 g
Product 0000000000123 · Item 0000012345678
Aisle 07 · Shelf 3 · Stock HIGH
Regular $2.40 · Pickup yes
Required 600 g · At home 100 g
Needed 500 g · 2 packs · Surplus 100 g · Regular subtotal $4.80
```

The eight planning checks used the identical HTTP target. They included
the fully covered pantry, a missing item, unknown store price, variable
weight, a dimension mismatch, a missing product and a sold-out pack.

### Certification transport check

The original HTTP/1.0 request line triggered 426 before authentication.
Use the versioned Idric-Net renderer and ICU capture with HTTP/1.1 for
both grants and reads. The result is an HTTP status plus bounded bytes.
Check status and redirect count before decoding the body. Never print
a token, a response body or a request header in a diagnostic.
