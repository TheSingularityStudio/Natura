"""Generated from Natura sample P-002 (Age Classification).

EXPERIMENTAL TRANSLATION - not an approved Natura implementation.

Original Natura source (verbatim, do not edit):

    Let age be 20

    If age is greater than or equal to 18:
        Show "Adult"
    Otherwise:
        Show "Minor"

EXPERIMENTAL_ASSUMPTION EA-002-1: `If ...:` / `Otherwise:` with significant indentation.
EXPERIMENTAL_ASSUMPTION EA-002-2: `is greater than or equal to` maps to `>=`.
EXPERIMENTAL_ASSUMPTION EA-002-3: `Otherwise:` is the else branch.
EXPERIMENTAL_ASSUMPTION EA-002-4: double-quoted strings; `Show` prints the raw text.
"""

NATURA_SOURCE = """Let age be 20

If age is greater than or equal to 18:
    Show "Adult"
Otherwise:
    Show "Minor"
"""


def run() -> str:
    age = 20

    if age >= 18:
        return "Adult"
    else:
        return "Minor"


if __name__ == "__main__":
    print(run())
