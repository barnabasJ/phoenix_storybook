# US-PSB-SRC-08 — Live component fixtures retain their declared helper path

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given the tree live-component story declares its helper file

When the developer requests its extra sources

Then the exact relative path maps to the complete helper contents

## Verification

`test/phoenix_storybook/stories/story_source_test.exs` owns this story with the case
“it returns extra_sources for live_component fixture story”. The case remains asynchronous.
