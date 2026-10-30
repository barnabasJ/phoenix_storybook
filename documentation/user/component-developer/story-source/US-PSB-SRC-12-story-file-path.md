# US-PSB-SRC-12 — Stories expose their actual file path

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given the tree fixture loads a component story

When the developer requests its file path

Then the result contains the exact component.story.exs fixture path

## Verification

`test/phoenix_storybook/stories/story_source_test.exs` owns this story with the case
“it returns story.exs file path”. The case remains asynchronous.
