# US-PSB-PGL-27 — Keep the form synchronized with theme choice

As a component developer using the owned PhoenixStorybook fork, I want to keep the form synchronized with theme choice.

```gherkin
Given the playground form initially records the default theme
When the developer selects Colorful
Then the form records the colorful theme
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `playground form is updated as a different theme is selected`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
