# US-PSB-MD-14 — Read LiveComponent documentation

This is an owned PhoenixStorybook contract for component developers.

Given a compiled LiveComponent story with two documentation paragraphs.

When the documentation reader loads the story.

Then the header and body preserve the authored text.

## Verification

`test/phoenix_storybook/stories/doc_test.exs` owns this story with the case
“it returns a live component documentation”. The case uses `async: true`.
