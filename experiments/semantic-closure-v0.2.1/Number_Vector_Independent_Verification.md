# Independent Verification — NUM-01…NUM-23

**Status: mathematical test-vector verification only. Not Natura Runtime conformance.**

## Method

Each decimal literal was parsed as an exact rational number, not first converted by a host binary64 parser. A separate exact conversion routine:

1. Located the binary exponent by integer comparisons.
2. Scaled the exact rational to a 53-bit normal significand or the subnormal `2^-1074` grid.
3. Rounded the integer quotient using remainder comparison and round-to-nearest, ties-to-even.
4. Constructed the IEEE-754 binary64 sign/exponent/fraction bits.

For finite values, the displayed decimal was checked independently by searching increasing significant-digit counts. At each decimal scale, nearby integer significands were tested by exact re-conversion to binary64; valid candidates were ordered by digit count, exact distance to the binary64 rational, and the specified even-final-digit tie break. The chosen value was then formatted under the v0.2 notation thresholds and compared byte-for-byte with the expected Show line.

NUM-03 rounds each decimal operand separately, adds the resulting exact binary rationals, then rounds the sum once. NUM-18 and NUM-19 are classified as overflow cases; the infinity bit pattern shown is the IEEE rounding result before Natura's specified rejection/error handling. NUM-20 and NUM-21 have no resulting Number. This verifier did not run Natura source.

## Per-vector results

The “Expected UTF-8 bytes” column includes the Show newline where the v0.2 test specifies Show output. A dash means the source is expected to fail before a Number is displayed.

| ID | Input / expression | Independently checked binary64 result | Canonical rendering or outcome | v0.2 comparison |
|---|---|---|---|---|
| NUM-01 | `324` | `0x4074400000000000` (324) | `324\n` | Agrees |
| NUM-02 | `87.2` | `0x4055cccccccccccd` | `87.2\n` | Agrees |
| NUM-03 | `0.1 + 0.2` | `0x3fd3333333333334` | `0.30000000000000004\n` | Agrees |
| NUM-04 | `9007199254740993` | `0x4340000000000000` (`2^53`; exact halfway rounds to even) | `9007199254740992\n` | Agrees |
| NUM-05 | `9007199254740995` | `0x4340000000000002` | `9007199254740996\n` | Agrees |
| NUM-06 | `0.000001` | `0x3eb0c6f7a0b5ed8d` | `0.000001\n` | Agrees |
| NUM-07 | `9.999999999999997e-7` | `0x3eb0c6f7a0b5ed8c` | `9.999999999999997e-7\n` | Agrees |
| NUM-08 | `1.0000000000000002e-6` | `0x3eb0c6f7a0b5ed8e` | `0.0000010000000000000002\n` | Agrees |
| NUM-09 | `0.0000001` | `0x3e7ad7f29abcaf48` | `1e-7\n` | Agrees |
| NUM-10 | `999999999999999900000` | `0x444b1ae4d6e2ef4f` | `999999999999999900000\n` | Agrees |
| NUM-11 | `1e21` | `0x444b1ae4d6e2ef50` | `1e+21\n` | Agrees |
| NUM-12 | `1.0000000000000001e21` | `0x444b1ae4d6e2ef51` | `1.0000000000000001e+21\n` | Agrees |
| NUM-13 | `4.9406564584124654e-324` | `0x0000000000000001` (minimum positive subnormal) | `5e-324\n` | Agrees |
| NUM-14 | `2.4703282292062327e-324` | `0x0000000000000000` (positive zero; exact input is below the half-min-subnormal tie) | `0\n` | Agrees |
| NUM-15 | `2.2250738585072014e-308` | `0x0010000000000000` (minimum positive normal) | `2.2250738585072014e-308\n` | Agrees |
| NUM-16 | `-0.0` | `0x8000000000000000` (negative zero) | `0\n` | Agrees |
| NUM-17 | `1.7976931348623157e308` | `0x7fefffffffffffff` (maximum finite) | `1.7976931348623157e+308\n` | Agrees |
| NUM-18 | `1.7976931348623159e308` | Rounds to `+Infinity`, IEEE result `0x7ff0000000000000` | Static `number_literal_out_of_range`; no output | Agrees |
| NUM-19 | `1e308 * 2` | The rounded arithmetic result is `+Infinity`, `0x7ff0000000000000` | Runtime `EvaluationError(non_finite_number)`; no successful Number output | Agrees |
| NUM-20 | `1 / 0` | No Natura Number result; division is rejected before producing an IEEE value | Runtime `EvaluationError(division_by_zero)` | Agrees |
| NUM-21 | `NaN`, `Infinity` | No conversion; unsupported numeric tokens | Parse `unsupported_numeric_literal`; no output | Agrees |
| NUM-22 | `-12.5` | `0xc029000000000000` | `-12.5\n` | Agrees |
| NUM-23 | `-1e-7` | `0xbe7ad7f29abcaf48` | `-1e-7\n` | Agrees |

## Verification classification

- **Independently verified:** exact decimal-to-binary64 results, the listed bit patterns, finite shortest renderings, threshold formatting, tie/negative-zero behavior, and the expected overflow/underflow classifications for all 23 rows.
- **Differences:** none found against the v0.2 test-vector table.
- **Unable to verify:** none at the level of mathematical vector expectations.
- **Requires Natura Runtime / target implementations:** whether a Natura lexer, parser, type checker, arithmetic implementation, renderer, or target byte stream conforms. All such implementation conformance remains untested.

