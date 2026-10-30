# US-PSB-SRC-10 — Live-component callbacks resolve relative extra files

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given a uniquely named live-component story declares the test source as an extra file

When the developer requests its extra sources

Then the declared relative path maps to the actual current test file contents

## Verification

`test/phoenix_storybook/stories/story_source_test.exs` owns this story with the case
“it loads extra_sources for live_component stories”. The case remains asynchronous.
