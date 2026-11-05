# US-PSB-MD-16 — Handle an undocumented story

This is an owned PhoenixStorybook contract for component developers.

Given a compiled story without documentation.

When the documentation reader loads the story.

Then the reader returns no documentation.

## Verification

`test/phoenix_storybook/stories/doc_test.exs` owns this story with the case
“it returns nil when there is no doc”. The case uses `async: true`.
