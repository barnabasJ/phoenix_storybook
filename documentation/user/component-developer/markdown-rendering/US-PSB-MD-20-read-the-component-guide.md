# US-PSB-MD-20 — Read the component guide

This is an owned PhoenixStorybook contract for component developers.

Given the bundled component guide.

When the guide reader loads the compiled guide.

Then the component-story heading is present.

## Verification

`test/phoenix_storybook/guides/guides_test.exs` owns this story with the case
“components guide”. The case uses `async: true`.
