# US-PSB-MD-19 — Read mixed documentation fences

This is an owned PhoenixStorybook contract for component developers.

Given a compiled component story with CSS and untyped documentation fences.

When the documentation reader loads the story.

Then both header and body remain available.

## Verification

`test/phoenix_storybook/stories/doc_test.exs` owns this story with the case
“it does not crash with css and untyped code blocks”. The case uses `async: true`.
