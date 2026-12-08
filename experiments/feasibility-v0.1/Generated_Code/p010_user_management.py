"""Generated from Natura sample P-010 (User Management Mini-program).

EXPERIMENTAL TRANSLATION - not an approved Natura implementation.
PARTIAL: the type declaration is inert; see below.

Original Natura source (verbatim, do not edit):

    Define a type User:
        name as Text
        age as Number
        active as Boolean

    Let users be [
        { name: "Alice", age: 22, active: true },
        { name: "Bob", age: 16, active: true },
        { name: "Charlie", age: 30, active: false }
    ]

    Let eligibleUsers be users
        where age is greater than or equal to 18
        and active is true

    For each user in eligibleUsers:
        Show "Welcome, " + user.name

EXPERIMENTAL_ASSUMPTION EA-010-1: `Define a type <Name>:` declares a record type.
    No such construct exists in the materials.
EXPERIMENTAL_ASSUMPTION EA-010-2: the declared `User` type is never applied to any
    value; it is inert. The sample never writes `as User`.
EXPERIMENTAL_ASSUMPTION EA-010-3: `and` is boolean conjunction, lower precedence than comparison.
EXPERIMENTAL_ASSUMPTION EA-010-4: `+` on two Text operands is concatenation.
EXPERIMENTAL_ASSUMPTION EA-010-5: `true` / `false` are Boolean literals.
EXPERIMENTAL_ASSUMPTION EA-010-6: a `where` clause may span lines with `and` on a continuation line.
"""

NATURA_SOURCE = """Define a type User:
    name as Text
    age as Number
    active as Boolean

Let users be [
    { name: "Alice", age: 22, active: true },
    { name: "Bob", age: 16, active: true },
    { name: "Charlie", age: 30, active: false }
]

Let eligibleUsers be users
    where age is greater than or equal to 18
    and active is true

For each user in eligibleUsers:
    Show "Welcome, " + user.name
"""


class User:
    """Declared but never enforced — see EA-010-2."""

    def __init__(self, name: str, age: float, active: bool):
        self.name = name
        self.age = age
        self.active = active


def run() -> list[str]:
    users = [
        {"name": "Alice", "age": 22, "active": True},
        {"name": "Bob", "age": 16, "active": True},
        {"name": "Charlie", "age": 30, "active": False},
    ]

    eligibleUsers = [u for u in users if u["age"] >= 18 and u["active"] is True]

    return ["Welcome, " + u["name"] for u in eligibleUsers]


if __name__ == "__main__":
    for line in run():
        print(line)
