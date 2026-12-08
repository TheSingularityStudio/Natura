"""Generated from Natura sample P-004 (Score Statistics).

EXPERIMENTAL TRANSLATION - not an approved Natura implementation.

Original Natura source (verbatim, do not edit):

    Let scores be [85, 92, 76, 88, 95]

    Let total be 0

    For each score in scores:
        Set total to total + score

    Let average be total / count of scores

    Show average

EXPERIMENTAL_ASSUMPTION EA-004-1: `Set` mutates an existing binding; `Let` creates one.
    The materials explicitly refuse to settle this ("不得擅自认定 Let 或 Set 的最终语义").
EXPERIMENTAL_ASSUMPTION EA-004-2: `For each <var> in <list>:` iterates in order; `<var>` is loop-scoped.
EXPERIMENTAL_ASSUMPTION EA-004-3: `count of <list>` is a built-in returning the length as Number.
EXPERIMENTAL_ASSUMPTION EA-004-4: `/` is floating-point division.

This sample is classified PARTIAL: the Let/Set distinction is unresolved in the design,
so this translation is one of at least two defensible readings.
"""

NATURA_SOURCE = """Let scores be [85, 92, 76, 88, 95]

Let total be 0

For each score in scores:
    Set total to total + score

Let average be total / count of scores

Show average
"""


def run() -> float:
    scores = [85, 92, 76, 88, 95]

    total = 0

    for score in scores:
        total = total + score

    average = total / len(scores)

    return average


if __name__ == "__main__":
    print(run())
