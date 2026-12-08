"""Generated from Natura sample P-006 (CSV Processing).

EXPERIMENTAL TRANSLATION - not an approved Natura implementation.

Original Natura source (verbatim, do not edit):

    Read users from "users.csv"

    Find users where age is greater than or equal to 18

    Sort the results by age in descending order

    Save the results to "adults.csv"

EXPERIMENTAL_ASSUMPTION EA-006-1: `Read <name> from "<path>"` reads CSV with a header row into a list of records.
EXPERIMENTAL_ASSUMPTION EA-006-2: `age` is coerced to Number for comparison and sorting.
EXPERIMENTAL_ASSUMPTION EA-006-3: `the results` refers anaphorically to the previous operation's output.
EXPERIMENTAL_ASSUMPTION EA-006-4: `Save the results to "<path>"` writes CSV with header, overwriting.
EXPERIMENTAL_ASSUMPTION EA-006-5: paths are relative to the process working directory.

The function takes explicit paths so the test can run in a temporary directory
without touching the repository.
"""

import csv

NATURA_SOURCE = """Read users from "users.csv"

Find users where age is greater than or equal to 18

Sort the results by age in descending order

Save the results to "adults.csv"
"""


def run(input_path: str = "users.csv", output_path: str = "adults.csv") -> list[dict]:
    with open(input_path, newline="", encoding="utf-8") as fh:
        users = list(csv.DictReader(fh))

    for u in users:
        u["age"] = int(u["age"])

    results = [u for u in users if u["age"] >= 18]

    results.sort(key=lambda u: u["age"], reverse=True)

    with open(output_path, "w", newline="", encoding="utf-8") as fh:
        writer = csv.DictWriter(fh, fieldnames=["name", "age"])
        writer.writeheader()
        for row in results:
            writer.writerow({"name": row["name"], "age": row["age"]})

    return results


if __name__ == "__main__":
    run()
