# US-PSB-PGL-25 — Inspect generated LiveComponent source

As a component developer using the owned PhoenixStorybook fork, I want to inspect generated LiveComponent source.

```gherkin
Given a LiveComponent playground is open
When the developer selects Code
Then the generated source includes the current hello value
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `it shows the component code`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
