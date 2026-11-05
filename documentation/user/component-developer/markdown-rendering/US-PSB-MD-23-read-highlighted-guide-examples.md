# US-PSB-MD-23 — Read highlighted guide examples

This is an owned PhoenixStorybook contract for component developers.

Given the bundled component guide with code examples.

When the guide macro compiles the Markdown through the shared renderer.

Then the compiled guide contains Storybook syntax-highlighted code blocks.

## Verification

`test/phoenix_storybook/guides/guides_test.exs` owns this story with the case
“code blocks in guides are syntax-highlighted via MarkdownRenderer”. The case uses `async: true`.
