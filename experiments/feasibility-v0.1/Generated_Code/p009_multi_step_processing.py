"""Generated from Natura sample P-009 (Multi-step Data Processing).

EXPERIMENTAL TRANSLATION - not an approved Natura implementation.
PARTIAL: the source is not fully determined; see the assumptions below.

Original Natura source (verbatim, do not edit):

    Read orders from "orders.csv"

    Find orders where status is equal to "completed"

    Group the results by customerId

    Calculate the total amount for each group

    Sort the results by total amount in descending order

    Show the first 5 results

EXPERIMENTAL_ASSUMPTION EA-009-1: `Group the results by <field>` yields a list of
    {key, items} groups. The output shape is undefined in the materials.
EXPERIMENTAL_ASSUMPTION EA-009-2: `Calculate the total amount for each group` means
    sum(amount) per group, emitted as a record {customerId, total_amount}.
    The aggregation function, source field, and output field name are all inferred.
EXPERIMENTAL_ASSUMPTION EA-009-3: `total amount` in the Sort step refers to the
    aggregate produced above. As written it is not a valid identifier.
EXPERIMENTAL_ASSUMPTION EA-009-4: `Show the first 5 results` == take(5) then display.
EXPERIMENTAL_ASSUMPTION EA-009-5: CSV `amount` is coerced to Number.

The test fixture orders.csv is synthesised by the test; it is NOT part of the sample.
"""

import csv
from collections import OrderedDict

NATURA_SOURCE = """Read orders from "orders.csv"

Find orders where status is equal to "completed"

Group the results by customerId

Calculate the total amount for each group

Sort the results by total amount in descending order

Show the first 5 results
"""


def run(input_path: str = "orders.csv") -> list[dict]:
    with open(input_path, newline="", encoding="utf-8") as fh:
        orders = list(csv.DictReader(fh))

    for o in orders:
        o["amount"] = float(o["amount"])

    completed = [o for o in orders if o["status"] == "completed"]

    groups: "OrderedDict[str, list[dict]]" = OrderedDict()
    for o in completed:
        groups.setdefault(o["customerId"], []).append(o)

    totals = [
        {"customerId": cid, "total_amount": sum(o["amount"] for o in items)}
        for cid, items in groups.items()
    ]

    totals.sort(key=lambda r: r["total_amount"], reverse=True)

    return totals[:5]


if __name__ == "__main__":
    for row in run():
        print(row)
