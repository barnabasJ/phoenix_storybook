# US-PSB-PGL-13 — Open a story without variations

As a component developer using the owned PhoenixStorybook fork, I want to open a story without variations.

```gherkin
Given a component story defines no variations
When the developer opens the playground
Then the page renders without crashing
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `with no variations, it does not crash`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
