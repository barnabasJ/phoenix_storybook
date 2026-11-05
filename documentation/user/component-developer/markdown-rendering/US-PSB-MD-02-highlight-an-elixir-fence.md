# US-PSB-MD-02 — Highlight an Elixir fence

This is an owned PhoenixStorybook contract for component developers.

Given a note with an explicitly labelled Elixir fence.

When the renderer formats the note.

Then the result contains the Storybook code block and highlighted def token.

## Verification

`test/phoenix_storybook/rendering/markdown_renderer_test.exs` owns this story with the case
“renders code blocks with syntax highlighting”. The case uses `async: true`.
