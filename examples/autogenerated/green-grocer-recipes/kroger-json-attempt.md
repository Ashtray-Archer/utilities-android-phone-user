# Read Kroger replies

The store requested by the shopper scopes every price. Keep every item row
separate and keep identity text intact. A missing stock report says nothing
about the quantity on hand. A national price cannot fill a missing local price.

## Types and boundary

- `decode_offers : Text → Text → Either Text (List KrogerOffer)` takes an
  already selected location and a decoded search or detail response.
- `decode_locations : Text → Either Text (List KrogerLocation)` reads a
  location list or one location.
- `decode_access : Text → Either Text (Text, Number)` returns a bearer and
  lifetime in seconds to the credential owner alone.

All three functions are pure. Native transport owns strict UTF-8 input.
Malformed or ambiguous replies fail as a whole. Errors contain no payload.
Products, store IDs, UPCs and item IDs stay text. Treat missing prices as
unknown and zero promotion as absent. Prices must be exact US cents.

The pinned compiler's contrib JSON library uses a binary floating point
number and is outside the application build's base and prelude. Keep JSON
number spellings through validation. Exercise this module with invented data
using the pinned Chez host lane. Android and retailer calls require separate
evidence.

## Implementation and checks

A product without items contributes no offers. A missing UPC is retained as
empty text. The placement is the first aisle and its own shelf. The parser
rejects duplicate keys after unescaping, repeated location and product
identifiers, and repeated item identifiers within a product. A store ID
echoed by a product or item must agree with the scoped request. The host
must send the location filter because Kroger can omit this echo.

Prices accept nonnegative decimal numerals with exact cent values, including
trailing zeroes. Exponent notation in prices and quoted prices are refused.
The independent parsing limits are 1,048,576 characters per reply, depth 32,
512 entries per array, 256 fields per object, 4,096 characters per key,
65,536 per string and 128 per numeral. These limits bound client work and
make no claim about Kroger's published limits.

Host checks use the same staged source directory, base and prelude paths
and Chez driver convention as the screen checks with
`KrogerJsonChecks.idric` as the entry point. All 16 cases passed with
Idriç `2bce7677f513d711875e978bd6f5ad28b9e54d58`. Three independent
edits compiled and each caused its expected host failure with exit 1.

| Change | Failing assertion |
| --- | --- |
| Read nationalPrice instead of price | multiple item rows keep price, placement and stock separate |
| Multiply dollars by 10 | exact cent values beyond binary precision |
| Ignore repeated property names | duplicate decoded keys refuse |

The direct DEX driver at Android-NDK
`f4e68eb012a69a7648ff5991cd320ec61feb5eaf` compiled the same check module.
The checksum passed dexdump. This measures compilation only. No real shopper
or retailer reply was used for these checks.
