# US-PSB-PGL-01 — Open a component playground

As a component developer using the owned PhoenixStorybook fork, I want to open a component playground.

```gherkin
Given a component story has a label variation
When the developer opens its playground
Then the preview renders the default hello label
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `renders playground`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
