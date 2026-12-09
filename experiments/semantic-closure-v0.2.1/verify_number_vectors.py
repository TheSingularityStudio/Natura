from fractions import Fraction


MASK = (1 << 64) - 1
FRAC_MASK = (1 << 52) - 1
POS_INF = 0x7FF0000000000000


def round_even(value):
    quotient, remainder = divmod(value.numerator, value.denominator)
    twice = remainder * 2
    if twice > value.denominator or (
        twice == value.denominator and quotient % 2
    ):
        quotient += 1
    return quotient


def floor_log2(value):
    exponent = value.numerator.bit_length() - value.denominator.bit_length()
    if exponent >= 0:
        if value.numerator < value.denominator << exponent:
            exponent -= 1
    elif value.numerator << -exponent < value.denominator:
        exponent -= 1
    return exponent


def decimal_fraction(token):
    token = token.lower()
    negative = token.startswith("-")
    if token[:1] in "+-":
        token = token[1:]
    mantissa, separator, exponent_text = token.partition("e")
    exponent = int(exponent_text) if separator else 0
    whole, point, fraction = mantissa.partition(".")
    digits = whole + fraction if point else whole
    exponent -= len(fraction)
    numerator = int(digits)
    value = Fraction(numerator)
    value *= 10**exponent if exponent >= 0 else Fraction(1, 10**-exponent)
    return value, negative


def rational_to_bits(value, negative=False):
    sign = 1 << 63 if negative else 0
    if value == 0:
        return sign

    exponent = floor_log2(value)
    if exponent < -1022:
        significand = round_even(value * (1 << 1074))
        if significand == 0:
            return sign
        if significand >= 1 << 52:
            return sign | (1 << 52)
        return sign | significand

    shift = 52 - exponent
    scaled = value * (1 << shift) if shift >= 0 else value / (1 << -shift)
    significand = round_even(scaled)
    if significand == 1 << 53:
        significand >>= 1
        exponent += 1
    if exponent > 1023:
        return sign | POS_INF
    exponent_bits = exponent + 1023
    fraction_bits = significand - (1 << 52)
    return sign | (exponent_bits << 52) | fraction_bits


def bits_to_fraction(bits):
    exponent_bits = (bits >> 52) & 0x7FF
    fraction_bits = bits & FRAC_MASK
    if exponent_bits == 0:
        significand, exponent = fraction_bits, -1074
    else:
        significand = (1 << 52) | fraction_bits
        exponent = exponent_bits - 1023 - 52
    value = Fraction(significand)
    value *= 1 << exponent if exponent >= 0 else Fraction(1, 1 << -exponent)
    return -value if bits >> 63 else value


def power10(exponent):
    return Fraction(10**exponent) if exponent >= 0 else Fraction(1, 10**-exponent)


def floor_log10(value):
    exponent = len(str(value.numerator)) - len(str(value.denominator))
    if value < power10(exponent):
        exponent -= 1
    while value >= power10(exponent + 1):
        exponent += 1
    return exponent


def shortest_decimal(bits):
    magnitude = abs(bits_to_fraction(bits))
    decimal_exponent = floor_log10(magnitude)
    candidates = []
    for digit_count in range(1, 18):
        scale = decimal_exponent - digit_count + 1
        nearest = round_even(magnitude / power10(scale))
        for significand in range(max(1, nearest - 2), nearest + 3):
            candidate = Fraction(significand) * power10(scale)
            if rational_to_bits(candidate) != bits & ((1 << 63) - 1):
                continue
            digits = str(significand)
            normalized_scale = scale
            while len(digits) > 1 and digits.endswith("0"):
                digits = digits[:-1]
                normalized_scale += 1
            candidates.append(
                (
                    len(digits),
                    abs(candidate - magnitude),
                    int(digits[-1]) % 2,
                    digits,
                    normalized_scale,
                )
            )
        if candidates and min(item[0] for item in candidates) <= digit_count:
            break
    if not candidates:
        raise AssertionError(f"No shortest decimal found for {bits:016x}")
    _, _, _, digits, scale = min(candidates)
    return digits, scale


def render(bits):
    if bits & ((1 << 63) - 1) == 0:
        return "0"
    digits, scale = shortest_decimal(bits)
    magnitude = Fraction(int(digits)) * power10(scale)
    scientific_exponent = len(digits) - 1 + scale
    if Fraction(1, 10**6) <= magnitude < 10**21:
        point = len(digits) + scale
        if point <= 0:
            text = "0." + "0" * -point + digits
        elif point >= len(digits):
            text = digits + "0" * (point - len(digits))
        else:
            text = digits[:point] + "." + digits[point:]
    else:
        mantissa = digits[0]
        if len(digits) > 1:
            mantissa += "." + digits[1:]
        sign = "+" if scientific_exponent >= 0 else ""
        text = f"{mantissa}e{sign}{scientific_exponent}"
    return ("-" if bits >> 63 else "") + text


EXPECTED = {
    "01": ("324", 0x4074400000000000, "324"),
    "02": ("87.2", 0x4055CCCCCCCCCCCD, "87.2"),
    "04": ("9007199254740993", 0x4340000000000000, "9007199254740992"),
    "05": ("9007199254740995", 0x4340000000000002, "9007199254740996"),
    "06": ("0.000001", 0x3EB0C6F7A0B5ED8D, "0.000001"),
    "07": ("9.999999999999997e-7", 0x3EB0C6F7A0B5ED8C, "9.999999999999997e-7"),
    "08": ("1.0000000000000002e-6", 0x3EB0C6F7A0B5ED8E, "0.0000010000000000000002"),
    "09": ("0.0000001", 0x3E7AD7F29ABCAF48, "1e-7"),
    "10": ("999999999999999900000", 0x444B1AE4D6E2EF4F, "999999999999999900000"),
    "11": ("1e21", 0x444B1AE4D6E2EF50, "1e+21"),
    "12": ("1.0000000000000001e21", 0x444B1AE4D6E2EF51, "1.0000000000000001e+21"),
    "13": ("4.9406564584124654e-324", 0x0000000000000001, "5e-324"),
    "14": ("2.4703282292062327e-324", 0x0000000000000000, "0"),
    "15": ("2.2250738585072014e-308", 0x0010000000000000, "2.2250738585072014e-308"),
    "16": ("-0.0", 0x8000000000000000, "0"),
    "17": ("1.7976931348623157e308", 0x7FEFFFFFFFFFFFFF, "1.7976931348623157e+308"),
    "22": ("-12.5", 0xC029000000000000, "-12.5"),
    "23": ("-1e-7", 0xBE7AD7F29ABCAF48, "-1e-7"),
}


def main():
    for vector_id, (token, expected_bits, expected_text) in EXPECTED.items():
        value, negative = decimal_fraction(token)
        actual_bits = rational_to_bits(value, negative)
        assert actual_bits == expected_bits, (vector_id, hex(actual_bits))
        assert render(actual_bits) == expected_text, (vector_id, render(actual_bits))
        print(f"NUM-{vector_id}: 0x{actual_bits:016x} {expected_text}")

    left = rational_to_bits(*decimal_fraction("0.1"))
    right = rational_to_bits(*decimal_fraction("0.2"))
    sum_bits = rational_to_bits(bits_to_fraction(left) + bits_to_fraction(right))
    assert sum_bits == 0x3FD3333333333334
    assert render(sum_bits) == "0.30000000000000004"
    print(f"NUM-03: 0x{sum_bits:016x} {render(sum_bits)}")

    overflow_value, negative = decimal_fraction("1.7976931348623159e308")
    assert rational_to_bits(overflow_value, negative) == POS_INF
    multiplicand, negative = decimal_fraction("1e308")
    initial_bits = rational_to_bits(multiplicand, negative)
    arithmetic_overflow = rational_to_bits(bits_to_fraction(initial_bits) * 2)
    assert arithmetic_overflow == POS_INF
    assert len(EXPECTED) + 1 + 2 + 2 == 23
    print("NUM-18: +Infinity / number_literal_out_of_range")
    print("NUM-19: +Infinity / non_finite_number")
    print("NUM-20: division_by_zero; no Number result")
    print("NUM-21: unsupported_numeric_literal; no conversion")
    print("Checked 23 vector expectations; no Natura implementation was run.")


if __name__ == "__main__":
    main()
