# US-PSB-VAR-01 — Minimal variations retain the declared defaults

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given a variation constructed with its required id only

When the developer reads every optional field

Then the id remains and description, note and let are nil, slots are empty, attributes are empty and template is unset

## Verification

`test/phoenix_storybook/stories/variation_test.exs` owns this story with the case
“can be created with required fields only”. The case remains asynchronous.
