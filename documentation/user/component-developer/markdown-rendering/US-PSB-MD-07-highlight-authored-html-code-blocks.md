# US-PSB-MD-07 — Highlight authored HTML code blocks

This is an owned PhoenixStorybook contract for component developers.

Given an authored HTML code block with an Elixir class and quoted string.

When the renderer formats the note.

Then the code uses Storybook highlighting and preserves the quoted string.

## Verification

`test/phoenix_storybook/rendering/markdown_renderer_test.exs` owns this story with the case
“supports raw HTML code blocks with non-prefixed classes”. The case uses `async: true`.
