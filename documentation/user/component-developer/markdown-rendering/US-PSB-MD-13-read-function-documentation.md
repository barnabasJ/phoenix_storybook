# US-PSB-MD-13 — Read function documentation

This is an owned PhoenixStorybook contract for component developers.

Given a compiled function-component story with two documentation paragraphs and examples.

When the documentation reader loads the story.

Then the header, body and highlighted component examples remain readable.

## Verification

`test/phoenix_storybook/stories/doc_test.exs` owns this story with the case
“it returns a function component documentation”. The case uses `async: true`.
