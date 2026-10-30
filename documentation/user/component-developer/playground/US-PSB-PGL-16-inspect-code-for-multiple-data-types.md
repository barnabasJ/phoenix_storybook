# US-PSB-PGL-16 — Inspect code for multiple data types

As a component developer using the owned PhoenixStorybook fork, I want to inspect code for multiple data types.

```gherkin
Given a typed component playground is open
When the developer selects Code
Then the preview remains visible and generated source names the component
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `it show the component code`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
