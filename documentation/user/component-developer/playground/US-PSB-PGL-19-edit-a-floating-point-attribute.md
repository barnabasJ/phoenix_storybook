# US-PSB-PGL-19 — Edit a floating-point attribute

As a component developer using the owned PhoenixStorybook fork, I want to edit a floating-point attribute.

```gherkin
Given the typed preview initially shows float 37.2
When the developer changes the float input to 42.1
Then the preview shows 42.1
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `component can be updated with a new float value`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
