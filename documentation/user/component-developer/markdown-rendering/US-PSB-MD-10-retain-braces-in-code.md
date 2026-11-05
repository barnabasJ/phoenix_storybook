# US-PSB-MD-10 — Retain braces in code

This is an owned PhoenixStorybook contract for component developers.

Given an unsupported-language fence with encoded braces and an ampersand.

When the renderer formats the note.

Then the displayed code retains braces and the encoded ampersand.

## Verification

`test/phoenix_storybook/rendering/markdown_renderer_test.exs` owns this story with the case
“decodes brace entities in unsupported fenced languages before rendering”. The case uses `async: true`.
