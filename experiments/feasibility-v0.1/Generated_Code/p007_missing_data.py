"""Generated from Natura sample P-007 (Missing Data).

EXPERIMENTAL TRANSLATION - not an approved Natura implementation.

Original Natura source (verbatim, do not edit):

    Let users be [
        { name: "Alice", email: "[REDACTED]" },
        { name: "Bob", email: nothing }
    ]

    For each user in users:
        If user.email is nothing:
            Show "Missing email"
        Otherwise:
            Show user.email

EXPERIMENTAL_ASSUMPTION EA-007-1: `nothing` is the null literal.
EXPERIMENTAL_ASSUMPTION EA-007-2: `<expr> is nothing` is the null test.
EXPERIMENTAL_ASSUMPTION EA-007-3: a field explicitly set to `nothing` is present-but-null, distinct from an absent field.
EXPERIMENTAL_ASSUMPTION EA-007-4: `Show` on Text prints the text with no decoration.
"""

NATURA_SOURCE = """Let users be [
    { name: "Alice", email: "[REDACTED]" },
    { name: "Bob", email: nothing }
]

For each user in users:
    If user.email is nothing:
        Show "Missing email"
    Otherwise:
        Show user.email
"""


def run() -> list[str]:
    users = [
        {"name": "Alice", "email": "[REDACTED]"},
        {"name": "Bob", "email": None},
    ]

    out = []
    for user in users:
        if user["email"] is None:
            out.append("Missing email")
        else:
            out.append(user["email"])
    return out


if __name__ == "__main__":
    for line in run():
        print(line)
