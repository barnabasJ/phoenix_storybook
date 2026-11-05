# US-PSB-MD-08 — Recognize authored HTML code blocks

This is an owned PhoenixStorybook contract for component developers.

Given an authored HTML code block without a class containing HEEx.

When the renderer formats the note.

Then the tag and label receive HEEx highlighting.

## Verification

`test/phoenix_storybook/rendering/markdown_renderer_test.exs` owns this story with the case
“supports raw HTML code blocks without a class by guessing the language”. The case uses `async: true`.
