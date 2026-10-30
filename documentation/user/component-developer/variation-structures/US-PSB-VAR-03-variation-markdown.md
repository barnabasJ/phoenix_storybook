# US-PSB-VAR-03 — Variation notes retain markdown verbatim

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given a multiline variation note containing emphasis, inline code and an Elixir code fence

When the note is assigned to the variation

Then the complete markdown string is retained without transformation

## Verification

`test/phoenix_storybook/stories/variation_test.exs` owns this story with the case
“note field accepts markdown content”. The case remains asynchronous.
