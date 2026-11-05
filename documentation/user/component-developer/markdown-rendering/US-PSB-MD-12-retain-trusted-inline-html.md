# US-PSB-MD-12 — Retain trusted inline HTML

This is an owned PhoenixStorybook contract for component developers.

Given a trusted authored note with an inline span.

When the renderer formats the note.

Then the span and its authored class remain present.

## Verification

`test/phoenix_storybook/rendering/markdown_renderer_test.exs` owns this story with the case
“preserves inline HTML for compatibility”. The case uses `async: true`.
