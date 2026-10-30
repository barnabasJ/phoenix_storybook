# US-PSB-PGL-26 — Apply the selected theme to the preview

As a component developer using the owned PhoenixStorybook fork, I want to apply the selected theme to the preview.

```gherkin
Given the component preview uses the default theme
When the developer selects Colorful
Then the refreshed preview uses the colorful theme
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `component preview is updated as a different theme is selected`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
