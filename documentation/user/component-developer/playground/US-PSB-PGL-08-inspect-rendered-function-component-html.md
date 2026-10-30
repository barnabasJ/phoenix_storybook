# US-PSB-PGL-08 — Inspect rendered function-component HTML

As a component developer using the owned PhoenixStorybook fork, I want to inspect rendered function-component HTML.

```gherkin
Given a function-component playground is open
When the developer selects its HTML tab
Then the rendered markup is available
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `playground rendered HTML is available`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
