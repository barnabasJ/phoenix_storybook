# US-PSB-PGL-17 — Toggle a boolean attribute

As a component developer using the owned PhoenixStorybook fork, I want to toggle a boolean attribute.

```gherkin
Given the typed component has a false toggle
When the developer clicks its switch
Then the preview shows the true value
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `component can be updated with a toggle switch`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
