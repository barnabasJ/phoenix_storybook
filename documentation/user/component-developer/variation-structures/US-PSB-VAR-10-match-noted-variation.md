# US-PSB-VAR-10 — Pattern matching exposes a noted variation

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given a variation with the authored test id and nonempty note

When the developer matches its variation structure

Then the matched id and note equal their authored values

## Verification

`test/phoenix_storybook/stories/variation_test.exs` owns this story with the case
“can pattern match on variation with note”. The case remains asynchronous.
