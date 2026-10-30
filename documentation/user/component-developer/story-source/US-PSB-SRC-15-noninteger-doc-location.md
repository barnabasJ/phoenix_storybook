# US-PSB-SRC-15 — Unsupported documentation locations raise explicitly

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given the telemetry module exposes non-Elixir documentation locations

When the source stripper receives its execute callback

Then the public operation raises FunctionClauseError

## Verification

`test/phoenix_storybook/stories/story_source_test.exs` owns this story with the case
“it raises when docs have non-integer locations”. The case remains asynchronous.
