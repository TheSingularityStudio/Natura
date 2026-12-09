# Permission and Effect Contract — Patch v0.2

**Status: Proposed; DR-4 approval required.**

## 1. Two effect classes

Every effect is statically recorded with both `kind` and `class`:

```text
Effect { kind: EffectName, class: Ambient | CapabilityGated }
```

| Effect | Class | `Require permission` | Runtime grant/check |
|---|---|---|---|
| `stdout_write` (Show) | Ambient | No | No capability exists or is checked |
| `file_read` (CSV Read) | CapabilityGated | Required | `file_read` grant required before filesystem read |
| `file_write` (CSV Save) | CapabilityGated | Required | `file_write` grant required before filesystem change |

Ambient means the language/host contract provides the facility without a user capability; it does not mean infallible. The Execution Environment must provide stdout. If writing stdout fails, the operation produces `EvaluationError(io_error)` with effect `stdout_write`; it is never `permission_denied`.

## 2. Static effect and permission propagation

For each function, record:

```text
direct_effects: set of Effect
transitive_effects: direct effects ∪ transitive effects of callees
required_permissions: capability-gated subset of transitive_effects
declared_permissions: `Require permission` set
call_edges: statically resolved callees
```

The program has the same sets for its entry body. All syntactic call edges and direct effects contribute, including those in unreachable branches, so constant/dead code cannot alter required declarations depending on optimizer behavior. Ambient effects propagate into `transitive_effects` and are visible in SM, but are excluded from `required_permissions`. Static checks compare only required permissions to declarations:

1. A function's declarations must include all capability-gated effects reachable from its body/callees.
2. The file-level declaration must include all capability-gated effects reachable from the entry body.
3. Missing declaration is a static `missing_permission_declaration` before code generation/execution. A redundant declaration is permitted but does not confer authority.
4. Recursion/call cycles are rejected, so effect closure is a finite DAG calculation.
5. Unknown/dynamic call targets are rejected; an Agent may not guess a callee effect set.

## 3. Declaration syntax/scope

- File-level `Require permission file_read` / `file_write` appears in the program declaration section before executable statements.
- Function-level declarations appear at the beginning of a function body, before executable statements.
- A function declaration is not a runtime effect and does not authorize an operation. It documents the capability closure that static validation verifies.
- `stdout_write` in `Require permission` is rejected as `ambient_effect_has_no_permission`.
- Duplicate permission declarations are harmless and canonicalized to a set; unknown capability names are static `unknown_permission`.

The grammar boundary and declaration placement are in `Revised_Syntax_Validation_Report.md`.

## 4. Runtime checks and ordering

At each capability-gated file operation:

1. Evaluate the path expression. For Save, first evaluate the data expression, then the path expression. Any EvaluationError propagates; no Save file operation occurs.
2. Verify that required root/sandbox configuration exists and perform pure lexical path normalization. Missing configuration or a lexically invalid path produces `path_policy_error`; no filesystem access occurs.
3. Check the matching runtime grant (`file_read` or `file_write`).
4. If denied, produce `permission_denied`; do not inspect filesystem metadata, resolve symlinks, open, read, create, truncate, modify or write the target.
5. If granted, resolve physical paths and verify sandbox/symlink policy before opening or changing the target. Policy violations produce `path_policy_error`; filesystem failures produce their specified non-permission error.

For Show, evaluate the expression, render to bytes, then write to the ambient stdout stream. There is no capability check. If stdout is unavailable or write fails, produce `io_error`.

Static declarations and runtime grants are independent: both are required for file I/O. Static validation never grants a capability; runtime grant never repairs a missing static declaration.

## 5. `try` interaction

`try` may capture `permission_denied` and continue down a non-effect or pure computation branch. It does not alter the grant set. Any later file effect re-resolves and checks its permission and may be denied again. It cannot catch a static missing-declaration error because such a program never reaches execution. Catching ambient stdout `io_error` is ordinary error handling, not authorization.

## 6. Example

```natura
Require permission file_read

Define loadUsers from path:
    Require permission file_read
    Read users from path as { name: Text }
    Return users

Let path be "users.csv"
Let result be try loadUsers(path)
If result is error:
    Show error value of result
```

`Show` records ambient `stdout_write` but requires no permission declaration. `Read` is statically covered by file and function declarations, then runtime authorization is checked only after `path` is evaluated and resolved. If unauthorized, `try` receives an ordinary Result.error ErrorSnapshot; Show may then succeed using ambient stdout.

## 7. Required behavior summary

| Case | Static phase | Runtime phase |
|---|---|---|
| Show only, no Require | Pass | Writes ambient stdout; write failure is `io_error` |
| File Read without declaration | Fail before execution | No file touched |
| File Read declared, grant absent | Pass | `permission_denied` before read |
| File Read declared and granted, path evaluation fails | Pass | Path error propagates before permission/effect |
| File Read declared/granted, file absent | Pass | `file_not_found` after authorization |
| Try catches permission_denied, later file effect still ungranted | Pass | Later effect is denied again |

No rule uses a blanket “check capability before every effect”; capability checks apply only to CapabilityGated effects.
