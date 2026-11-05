# US-PSB-MD-04 — Recognize unlabelled Elixir

This is an owned PhoenixStorybook contract for component developers.

Given an unlabelled fence containing an Elixir assignment.

When the renderer formats the note.

Then the assignment receives Elixir highlighting.

## Verification

`test/phoenix_storybook/rendering/markdown_renderer_test.exs` owns this story with the case
“guesses Elixir for unlabeled non-tag code fences”. The case uses `async: true`.
