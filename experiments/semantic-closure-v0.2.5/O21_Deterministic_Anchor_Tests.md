# O-21 Deterministic Anchor Regression Specifications — v0.2.5

**Specification only. All three new cases are `not_run`; no Parser/type checker/Runtime was executed.**

These are additive algorithm regressions. They do not change O21-01…O21-13 or REC-01.

## ANCHOR-01 — delayed earlier source constraint wins

### Natura source

```natura
Show choose(passThrough(1))
Show choose("later")
Show sink("seed")

Define choose from value:
    Return sink(value)

Define sink from item:
    Return item

Define passThrough from value:
    Return relay(value)

Define relay from item:
    Return item
```

### Expected analysis

| Target parameter | Eligible source constraints, source order | Selected anchor | Conflict |
|---|---|---|---|
| `choose.value` | 1. `choose(passThrough(1))` → Number, after propagation through `passThrough` and `relay`.<br>2. `choose("later")` → Text, immediately known. | Number from the first source call, even if its type fact arrives after the Text fact. | `parameter_type_mismatch` at the second `choose` argument. |
| `sink.item` | 1. `sink("seed")` → Text, an entry call.<br>2. `sink(value)` in `choose` → Number under `choose.value`'s Number recovery anchor. | Text from the first source call. | `parameter_type_mismatch` at `sink(value)`. |
| `passThrough.value`, `relay.item` | Number from the literal argument, propagated through the call chain. | Number for both. | None. |

Expected diagnostic order is `choose.value` conflict, then `sink.item` conflict (function declaration order, parameter order, call-site order). The deterministic diagnostic-recovery return types are `sink: Text` and `choose: Text`; they are not valid executable types because the program is statically rejected. No execution occurs.

## ANCHOR-02 — reversed scheduling produces identical results

Use the ANCHOR-01 source twice with two analysis schedules:

1. Source-order, FIFO worklist.
2. Reverse-source-order, LIFO worklist, delaying `passThrough`/`relay` propagation until after the immediately known `"later"` constraint has been visited.

Expected for both runs: identical ledger entries, selected anchors (`choose.value = Number`, `sink.item = Text`), recovery return types (`choose = Text`, `sink = Text`), diagnostic codes/locations/order, and rejection before execution. This is a specification comparison; neither schedule was actually run.

## ANCHOR-03 — delayed consistent constraints resolve to Known

### Natura source

```natura
Show echo(passThrough(1))
Show echo(2)

Define echo from value:
    Return value

Define passThrough from value:
    Return relay(value)

Define relay from item:
    Return item
```

### Expected result

The earlier `echo` argument is Number after multiple propagation steps; the later argument is immediately Number. The selected anchor is Number, both constraints agree, `echo.value` finalizes as `Known(Number)`, and `echo` has final return type Number. Static pass; expected stdout is `1\n2\n`. No implementation execution was performed.

## Status and preserved tests

ANCHOR-01…03 are new `not_run` specifications. Existing O21-01…O21-13 and REC-01 retain their IDs and expected outcomes and remain `not_run`.

