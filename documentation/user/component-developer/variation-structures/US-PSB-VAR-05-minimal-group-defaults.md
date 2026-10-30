# US-PSB-VAR-05 — Minimal groups retain ordered variations and defaults

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given a variation group supplied with an id and two variations

When the developer inspects its fields

Then the id and variation list remain and description and note are nil while template is unset

## Verification

`test/phoenix_storybook/stories/variation_test.exs` owns this story with the case
“can be created with required fields only”. The case remains asynchronous.
