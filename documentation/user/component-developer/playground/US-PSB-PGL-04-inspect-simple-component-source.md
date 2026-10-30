# US-PSB-PGL-04 — Inspect simple component source

As a component developer using the owned PhoenixStorybook fork, I want to inspect simple component source.

```gherkin
Given a simple component playground is open
When the developer selects Code
Then the generated source includes the current hello label
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `renders playground code a simple component`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
