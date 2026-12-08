"""Generated from Natura sample P-001 (Basic Calculator).

EXPERIMENTAL TRANSLATION - not an approved Natura implementation.

Original Natura source (verbatim, do not edit):

    Let price be 120
    Let quantity be 3
    Let discount be 0.9

    Let total be price * quantity * discount

    Show total

EXPERIMENTAL_ASSUMPTION EA-001-1: `Let` introduces an immutable binding.
EXPERIMENTAL_ASSUMPTION EA-001-2: `0.9` is a floating-point Number; mixed arithmetic promotes to float.
EXPERIMENTAL_ASSUMPTION EA-001-3: `Show` writes the default text rendering + newline to stdout.
EXPERIMENTAL_ASSUMPTION EA-001-4: `*` is left-associative with conventional precedence.

Known divergence from the materials: the expected output is documented as `324`,
but Python renders `120 * 3 * 0.9` as `324.0`. The materials do not define numeric
rendering, so this is reported, not silently "fixed".
"""

NATURA_SOURCE = """Let price be 120
Let quantity be 3
Let discount be 0.9

Let total be price * quantity * discount

Show total
"""


def run() -> str:
    price = 120
    quantity = 3
    discount = 0.9

    total = price * quantity * discount

    return str(total)


if __name__ == "__main__":
    print(run())
