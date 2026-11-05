# US-PSB-MD-22 — Read the icon guide

This is an owned PhoenixStorybook contract for component developers.

Given the bundled icon guide.

When the guide reader loads the compiled guide.

Then the custom-icon heading is present.

## Verification

`test/phoenix_storybook/guides/guides_test.exs` owns this story with the case
“icons guide”. The case uses `async: true`.
