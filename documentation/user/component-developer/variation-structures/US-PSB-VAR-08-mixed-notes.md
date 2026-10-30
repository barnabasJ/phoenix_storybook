# US-PSB-VAR-08 — Groups retain each member note independently

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given a group containing plain-note, absent-note and markdown-note variations

When the developer reads the ordered variation list

Then all three members remain in order with their independent exact note values

## Verification

`test/phoenix_storybook/stories/variation_test.exs` owns this story with the case
“can mix variations with and without notes”. The case remains asynchronous.
