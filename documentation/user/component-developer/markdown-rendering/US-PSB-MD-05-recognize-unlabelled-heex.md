# US-PSB-MD-05 — Recognize unlabelled HEEx

This is an owned PhoenixStorybook contract for component developers.

Given an unlabelled fence containing a tag and interpolated label.

When the renderer formats the note.

Then the tag and interpolation braces receive HEEx highlighting.

## Verification

`test/phoenix_storybook/rendering/markdown_renderer_test.exs` owns this story with the case
“guesses HEEx for unlabeled tag-like code fences”. The case uses `async: true`.
