# US-PSB-MD-17 — Handle unavailable function documentation

This is an owned PhoenixStorybook contract for component developers.

Given a function-component story whose documentation is unavailable.

When the documentation reader loads the story.

Then the reader returns no documentation and records the missing function documentation.

## Verification

`test/phoenix_storybook/stories/doc_test.exs` owns this story with the case
“it returns [] when function doc has not yet been compiled”. The case uses `async: true`.
