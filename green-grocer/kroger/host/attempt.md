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
  lifetime, submits one authorized GET and passes the response to KrogerJson.
  It emits a KrogerWire projection or a plan report. Failed requests, invalid IDs and
  missing credentials produce generic diagnostics. Nothing retries a quota
  failure or starts a new page automatically.
* Idriç uses the Chez host backend and the ICU Response library with Idric-Net.
  The ICU CLI alone lacks credential headers. Its native transport accepts GET
  and POST only. Neither shopper authorization nor a cart write is attempted.

## Verification

The loopback observer must check the real HTTP methods, targets, header
values and form bytes separately from the decoded outputs. Production,
certification and Android connections remain untested.

The Debian x86-64 host built three programs with the frontend and dependencies
specified below. The Grease check passed with 42 HTTP requests over a real
loopback socket, comprising 22 client-credential exchanges and 20 reads.
The observer compared request lines, headers, body bytes and ordering. It
recorded only fixture methods, targets and statuses. Store and product identity
mismatches, invalid JSON, HTTP 401/403/404/429 and a zero-lifetime token all
failed without returning a projection. Ten invalid commands were rejected
locally. Search cases include a brand filter, a start offset, UTF-8, a literal
plus sign and an ampersand. No alternate HTTP implementation was used.

## Build and replay

Use the qualified Linux x86-64 Grease launcher from the app's recipe workflow.
The verified engine SHA-256 was
`7e31cd05b7a9d8fb2a4a9e003a7f3fcb0159138506d17f0fb28da8cbe22aa85c`.
This host required `ASAN_OPTIONS=detect_leaks=0`, as in that workflow.

| Host input | Verified revision or artifact |
| --- | --- |
| [Idriç](https://github.com/isomorphisms/Idric/tree/2bce7677f513d711875e978bd6f5ad28b9e54d58) | `2bce7677f513d711875e978bd6f5ad28b9e54d58`, with the recipe lane's built Chez frontend, base, prelude, network and linear libraries |
| [Idric-Net](https://github.com/isomorphisms/Idric-Net/tree/2f6ea92c25c9b5a7286d1ca226fa3d1e12fe303e) | `2f6ea92c25c9b5a7286d1ca226fa3d1e12fe303e` |
| [ICU](https://github.com/dilapidated-shed/icu/tree/468355b780d17f9b0838c8ac975962596811c484) | `468355b780d17f9b0838c8ac975962596811c484` with its existing native `libicu_transport.so` at the repository root |
| ICU library SHA-256 on this host | `fdc04ff9eea04eff54b2b5cd0ae7145a066ee55eccaa6462b0ed206a82fadabc` |

Run [build.grease](build.grease) with five absolute paths in order — the app
repository, Idriç, Idric-Net, ICU and a fresh output directory. It stages
only the required source, compiles the client, observer and trip check,
and writes input and program hashes. Run [check.grease](check.grease)
with the absolute app repository, build output and fresh evidence directory.
Rebuild when the checked sources change. Both scripts consume existing
toolchains. They need no shopper account.

## Private use

`kroger-read` takes exactly one environment name, `certification` or
`production`. The corresponding private process variable is
`KROGER_CERTIFICATION_BASIC` or `KROGER_PRODUCTION_BASIC`. Its value is
the [registered application](https://developer.kroger.com/manage/apps/register)
credential pair encoded as Base64 of `client_id:client_secret`, without the
Basic prefix. Use separate registrations. Keep the value out of source,
command lines, build jobs, phones and diagnostic output. The test-only
`fixture PORT` mode uses dummy authorization at 127.0.0.1.

Provide one UTF-8 line on standard input. Separate fields with tabs.
Search words may contain spaces. The client percent-encodes them.

| Operation | Following fields in order |
| --- | --- |
| `stores` | Five-digit ZIP |
| `store` | Eight-character location ID |
| `search` | Location ID, search term, optional positive start, optional brand. Leave start empty to specify only a brand filter. |
| `brand` | Location ID, brand, optional positive start |
| `product` | Location ID, returned 13-digit product ID |
| `plan` | Location ID, product ID, item ID, unit, quantity required, quantity at home |

The plan prints a human-readable report. Other successful operations return
a single `KrogerWire` message without a newline on stdout.
The process exits after that request. Errors are nonzero
with diagnostics on stderr. Location reads request no additional scope.
Product reads request `product.compact`. Each invocation gets its own
application token. An expired token or a rate limit ends the request.
The client never automatically pages or retries. The page limit is ten
products, which may contain several items each.

Keep these projections in an authorized session only. Never persist the
output as a catalog or feed it to a comparison service. ICU uses private
temporary files under `/tmp` while decoding responses and removes them
before returning normally. A crash can leave temporary files behind.
For live deployment provide an isolated memory-backed temporary directory
mounted at that path. ICU follows GET redirects and removes authorization
across origins. Its capture API does not expose Retry-After or final URLs.
A deployed connection from the Android app still requires an authenticated
private link to this host. The executable opens no public listening port.

## Shopping-session check

`KrogerTripCheck` takes the synthetic evidence directory and reads the
projections from the real host client. It drives `KrogerVisit` from the store
selection through package planning to a request preview, with no cart
transport. Its independent expectations cover exact 200 g and 400 g recipe
needs, 100 g on hand, two packs, surplus, total and checkout identity. A
changed quote, changed UPC, stale revision or wrong store cannot reuse the
selection. Only the loopback check may write the fixture outputs.

The host check passed from the recorded responses. It required the exact
pickup preview for UPC `000012345678` and quantity 2, $4.80 regular subtotal
and 100 g surplus. A separate run changed one cent in the detail output while
retaining the original search response. That run exited 1 at the expected
unresolved match. These are synthetic host results. No request was sent
to a real Kroger cart.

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
plan	01800605	0000000000123	000011	kg	3/5	0.1
```

The observed output was

```text
Kroger 01800605 · Sample jasmine rice · 300 g
Product 0000000000123 · Item 000011
Aisle 07 · Shelf 3 · Stock HIGH
Regular $2.40 · Pickup yes
Required 600 g · At home 100 g
Needed 500 g · 2 packs · Surplus 100 g · Regular subtotal $4.80
```

The eight planning checks used the identical HTTP target. They included
the fully covered pantry, a missing item, unknown store price, variable
weight, a dimension mismatch, a missing product and a sold-out pack.
