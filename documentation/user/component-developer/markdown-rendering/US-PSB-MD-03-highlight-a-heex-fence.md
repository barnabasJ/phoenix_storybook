# US-PSB-MD-03 — Highlight a HEEx fence

This is an owned PhoenixStorybook contract for component developers.

Given a HEEx fence with an interpolated label.

When the renderer formats the note.

Then the div tag and label receive HEEx highlighting.

## Verification

`test/phoenix_storybook/rendering/markdown_renderer_test.exs` owns this story with the case
“renders explicit heex fences with HEEx highlighting”. The case uses `async: true`.
