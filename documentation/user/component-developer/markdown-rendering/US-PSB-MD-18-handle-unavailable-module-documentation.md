# US-PSB-MD-18 — Handle unavailable module documentation

This is an owned PhoenixStorybook contract for component developers.

Given a LiveComponent story whose module documentation is unavailable.

When the documentation reader loads the story.

Then the reader returns no documentation and records the missing module documentation.

## Verification

`test/phoenix_storybook/stories/doc_test.exs` owns this story with the case
“it returns [] when live_component doc has not yet been compiled”. The case uses `async: true`.
