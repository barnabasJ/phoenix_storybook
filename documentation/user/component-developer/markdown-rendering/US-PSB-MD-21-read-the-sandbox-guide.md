# US-PSB-MD-21 — Read the sandbox guide

This is an owned PhoenixStorybook contract for component developers.

Given the bundled sandbox guide.

When the guide reader loads the compiled guide.

Then the sandboxing heading is present.

## Verification

`test/phoenix_storybook/guides/guides_test.exs` owns this story with the case
“sandboxing guide”. The case uses `async: true`.
