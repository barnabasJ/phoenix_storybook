# US-PSB-SRC-11 — Extra-source path accessors return resolved file paths

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given the example story declares its helper and template

When the developer requests extra source file paths

Then both relative keys map to the exact resolved fixture paths

## Verification

`test/phoenix_storybook/stories/story_source_test.exs` owns this story with the case
“it returns full paths for story's extra sources”. The case remains asynchronous.
