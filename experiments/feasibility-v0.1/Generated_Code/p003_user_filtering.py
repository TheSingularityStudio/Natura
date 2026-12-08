"""Generated from Natura sample P-003 (User Filtering).

EXPERIMENTAL TRANSLATION - not an approved Natura implementation.

Original Natura source (verbatim, do not edit):

    Let users be [
        { name: "Alice", age: 22 },
        { name: "Bob", age: 16 },
        { name: "Charlie", age: 30 },
        { name: "David", age: 19 }
    ]

    Let adults be users
        where age is greater than or equal to 18

    Sort adults by age in ascending order

    Show adults

EXPERIMENTAL_ASSUMPTION EA-003-1: record/list literals; `where` field access is relative to the current element.
EXPERIMENTAL_ASSUMPTION EA-003-2: `Let adults be users where ...` produces a new list.
EXPERIMENTAL_ASSUMPTION EA-003-3: `Sort ... by ... in ascending order` sorts the binding in place.
EXPERIMENTAL_ASSUMPTION EA-003-4: `Show` on a list of records renders a human-readable multi-line form; the exact bytes are NOT specified by the materials, so tests assert on parsed content, not on text.
EXPERIMENTAL_ASSUMPTION EA-003-5: sort is stable.
"""

NATURA_SOURCE = """Let users be [
    { name: "Alice", age: 22 },
    { name: "Bob", age: 16 },
    { name: "Charlie", age: 30 },
    { name: "David", age: 19 }
]

Let adults be users
    where age is greater than or equal to 18

Sort adults by age in ascending order

Show adults
"""


def run():
    users = [
        {"name": "Alice", "age": 22},
        {"name": "Bob", "age": 16},
        {"name": "Charlie", "age": 30},
        {"name": "David", "age": 19},
    ]

    adults = [u for u in users if u["age"] >= 18]

    adults.sort(key=lambda u: u["age"])  # stable, ascending, in place

    return adults


def render(records) -> str:
    lines = ["["]
    for i, r in enumerate(records):
        comma = "," if i < len(records) - 1 else ""
        lines.append(f'    {{ name: "{r["name"]}", age: {r["age"]} }}{comma}')
    lines.append("]")
    return "\n".join(lines)


if __name__ == "__main__":
    print(render(run()))
