# US-PSB-SRC-04 — Stories expose their authored source file

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given the tree fixture loads its component story

When the developer requests story source

Then the returned text contains the complete authored component.story.exs file

## Verification

`test/phoenix_storybook/stories/story_source_test.exs` owns this story with the case
“it returns story.exs source code”. The case remains asynchronous.
