"""Generated from Natura sample P-005 (Discount Function).

EXPERIMENTAL TRANSLATION - not an approved Natura implementation.

Original Natura source (verbatim, do not edit):

    Define calculateDiscount from price:
        Return price * 0.9

    Let finalPrice be calculateDiscount from 200

    Show finalPrice

EXPERIMENTAL_ASSUMPTION EA-005-1: `Define <name> from <param>:` defines a single-parameter function.
EXPERIMENTAL_ASSUMPTION EA-005-2: `Return <expr>` returns from the enclosing function.
EXPERIMENTAL_ASSUMPTION EA-005-3: `<name> from <arg>` is the call syntax.
EXPERIMENTAL_ASSUMPTION EA-005-4: no closures, no recursion rule, no partial application.
"""

NATURA_SOURCE = """Define calculateDiscount from price:
    Return price * 0.9

Let finalPrice be calculateDiscount from 200

Show finalPrice
"""


def calculateDiscount(price):
    return price * 0.9


def run() -> float:
    finalPrice = calculateDiscount(200)

    return finalPrice


if __name__ == "__main__":
    print(run())
