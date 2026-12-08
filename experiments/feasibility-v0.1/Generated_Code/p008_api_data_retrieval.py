"""NOT GENERATED — sample P-008 (API Data Retrieval).

No Python is produced for this sample. Reasons, in order of severity:

1. `Read weatherData from an API endpoint` names no endpoint, method, headers,
   authentication, timeout, or response decoding rule. There is nothing to call.
2. The materials explicitly forbid binding the sample to a real service
   ("Agent 不得自行绑定到某个真实服务并将其当成规范要求").
3. The required behaviours — network failure -> network error; missing `temperature`
   -> data-structure error; no permission -> no request — all require an error model
   and a permission model that do not exist in the design.
4. The Semantic Model has no error channel and no permission-check node, so even a
   hypothetical endpoint could not be represented faithfully.

Producing code here would mean inventing the endpoint, the error model, and the
permission model, and presenting them as if they were Natura semantics. That is
exactly what the experiment forbids.

What *can* be stated without inventing anything:

    if permission_granted("network"):
        try:
            weatherData = fetch_json(ENDPOINT)   # ENDPOINT undefined
        except NetworkError:
            report("network error")              # error type undefined
        else:
            if "temperature" not in weatherData:
                report("data structure error")   # error type undefined
            elif weatherData["temperature"] > 30:
                show("Hot")
            else:
                show("Not hot")
    else:
        report("permission denied")              # permission model undefined

Every identifier in capitals above is undefined in the materials. This file is a
placeholder, not a translation.
"""

NATURA_SOURCE = """Read weatherData from an API endpoint

Let temperature be weatherData.temperature

If temperature is greater than 30:
    Show "Hot"
Otherwise:
    Show "Not hot"
"""

raise NotImplementedError(
    "P-008 cannot be translated without inventing an endpoint, an error model, "
    "and a permission model. See Design_Issues.md."
)
