# US-PSB-PGL-29 — Apply a selected color mode to the preview

As a component developer using the owned PhoenixStorybook fork, I want to apply a selected color mode to the preview.

```gherkin
Given the playground preview is initially outside dark mode
When the developer selects dark through the color-mode hook
Then the preview sandbox gains the dark class and retains component content
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `component preview is updated as a different color mode is selected`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
