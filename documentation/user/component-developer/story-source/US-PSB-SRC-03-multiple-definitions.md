# US-PSB-SRC-03 — Ambiguous component definitions return no source

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given a uniquely named story defines its function callback twice

When the developer requests module source

Then the source accessor returns nil instead of selecting an ambiguous callback

## Verification

`test/phoenix_storybook/stories/story_source_test.exs` owns this story with the case
“it returns nil when component definition has multiple clauses”. The case remains asynchronous.
