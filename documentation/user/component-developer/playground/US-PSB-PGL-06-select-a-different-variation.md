# US-PSB-PGL-06 — Select a different variation

As a component developer using the owned PhoenixStorybook fork, I want to select a different variation.

```gherkin
Given a component playground exposes a variation selection form
When the developer selects the world variation
Then the redirected preview renders world
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `we can switch to another variation from the playground`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
