# US-PSB-VAR-11 — Pattern matching distinguishes an absent note

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given a variation with the authored test id and no note

When the developer matches its structure and nil note

Then the matched id remains the authored id

## Verification

`test/phoenix_storybook/stories/variation_test.exs` owns this story with the case
“can pattern match on variation without note”. The case remains asynchronous.
