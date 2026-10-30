# US-PSB-VAR-12 — Pattern matching exposes a noted group

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given a group with an authored id, nonempty note and member variation

When the developer matches its group structure

Then the matched id and note retain their authored values

## Verification

`test/phoenix_storybook/stories/variation_test.exs` owns this story with the case
“can pattern match on variation group with note”. The case remains asynchronous.
