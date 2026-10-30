# US-PSB-PGL-21 — Select an enumerated attribute option

As a component developer using the owned PhoenixStorybook fork, I want to select an enumerated attribute option.

```gherkin
Given the typed component offers enumerated options
When the developer selects opt3
Then the preview shows opt3
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `component can be updated by selecting an option`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
