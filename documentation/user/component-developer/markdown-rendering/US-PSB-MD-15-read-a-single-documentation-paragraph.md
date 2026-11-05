# US-PSB-MD-15 — Read a single documentation paragraph

This is an owned PhoenixStorybook contract for component developers.

Given a compiled story with one documentation paragraph.

When the documentation reader loads the story.

Then the header contains that paragraph and the body is absent.

## Verification

`test/phoenix_storybook/stories/doc_test.exs` owns this story with the case
“returns no body for a single line documentation”. The case uses `async: true`.
