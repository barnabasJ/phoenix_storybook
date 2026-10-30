# US-PSB-SRC-14 — Source extraction supports the last function

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given the source belongs to PhoenixStorybook.Mount

When the public source stripper extracts its final on_mount callback

Then the extracted text contains the on_mount definition

## Verification

`test/phoenix_storybook/stories/story_source_test.exs` owns this story with the case
“it handles the last function in a module”. The case remains asynchronous.
