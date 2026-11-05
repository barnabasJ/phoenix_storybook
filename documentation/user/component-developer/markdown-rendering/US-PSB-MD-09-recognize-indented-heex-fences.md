# US-PSB-MD-09 — Recognize indented HEEx fences

This is an owned PhoenixStorybook contract for component developers.

Given an unlabelled fence with leading blank space and an indented HEEx tag.

When the renderer formats the note.

Then the tag and label receive HEEx highlighting.

## Verification

`test/phoenix_storybook/rendering/markdown_renderer_test.exs` owns this story with the case
“trims fenced code blocks before guessing the language”. The case uses `async: true`.
