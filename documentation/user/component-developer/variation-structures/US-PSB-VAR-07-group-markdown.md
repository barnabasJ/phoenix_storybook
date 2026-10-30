# US-PSB-VAR-07 — Group notes retain markdown verbatim

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given a group note with headings, a numbered list and an Elixir fence

When the note is assigned to the group

Then the complete markdown string is retained without transformation

## Verification

`test/phoenix_storybook/stories/variation_test.exs` owns this story with the case
“note field accepts markdown content for groups”. The case remains asynchronous.
