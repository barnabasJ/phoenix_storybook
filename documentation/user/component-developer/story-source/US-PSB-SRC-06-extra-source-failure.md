# US-PSB-SRC-06 — Failed extra-source callbacks return a logged empty map

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given a uniquely named example story raises from extra_sources

When the developer requests its extra sources

Then the result is an empty map and the capture contains the cannot-load-extra-sources diagnostic

## Verification

`test/phoenix_storybook/stories/story_source_test.exs` owns this story with the case
“it logs and returns an empty map when extra_sources fails”. The case remains asynchronous.
