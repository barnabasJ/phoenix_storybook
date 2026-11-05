# US-PSB-MD-01 — Render emphasis

This is an owned PhoenixStorybook contract for component developers.

Given a note with bold and italic Markdown.

When the renderer formats the note.

Then the result contains strong and emphasis elements.

## Verification

`test/phoenix_storybook/rendering/markdown_renderer_test.exs` owns this story with the case
“renders basic markdown to HTML”. The case uses `async: true`.
