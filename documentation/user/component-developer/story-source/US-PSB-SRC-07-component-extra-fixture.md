# US-PSB-SRC-07 — Component fixtures retain their declared helper path

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given the tree component story declares a helper file

When the developer requests its extra sources

Then the exact declared relative path maps to the helper file contents

## Verification

`test/phoenix_storybook/stories/story_source_test.exs` owns this story with the case
“it returns extra_sources for component fixture story”. The case remains asynchronous.
