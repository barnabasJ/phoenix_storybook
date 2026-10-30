# US-PSB-SRC-01 — Component module source remains available

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given the tree fixture loads its component story

When the story returns its component module source

Then the result contains the component module, component function, unrelated function and Phoenix.Component use

## Verification

`test/phoenix_storybook/stories/story_source_test.exs` owns this story with the case
“it returns module source”. The case remains asynchronous.
