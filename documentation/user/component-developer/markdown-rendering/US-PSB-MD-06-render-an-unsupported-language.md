# US-PSB-MD-06 — Render an unsupported language

This is an owned PhoenixStorybook contract for component developers.

Given a fence labelled with an unsupported language.

When the renderer formats the note.

Then the code remains readable in a Storybook code block without MDEx highlighting markup.

## Verification

`test/phoenix_storybook/rendering/markdown_renderer_test.exs` owns this story with the case
“falls back to unknown syntax highlighting for unsupported fenced languages”. The case uses `async: true`.
