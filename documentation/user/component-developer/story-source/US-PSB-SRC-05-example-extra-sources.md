# US-PSB-SRC-05 — Examples expose all declared extra sources

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given an example story declares an Elixir helper and a HEEx template

When the developer requests its extra source map

Then both declared relative paths map to their complete file contents

## Verification

`test/phoenix_storybook/stories/story_source_test.exs` owns this story with the case
“it returns a list of all story's extra sources”. The case remains asynchronous.
