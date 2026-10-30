# US-PSB-VAR-04 — Variation notes can remain absent

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given a variation with no note supplied

When the developer inspects its note

Then the note is nil

## Verification

`test/phoenix_storybook/stories/variation_test.exs` owns this story with the case
“note field can be nil”. The case remains asynchronous.
