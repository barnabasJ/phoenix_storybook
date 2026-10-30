# US-PSB-PGL-18 — Edit an integer attribute

As a component developer using the owned PhoenixStorybook fork, I want to edit an integer attribute.

```gherkin
Given the typed preview initially shows integer 42
When the developer changes the integer input to 37
Then the preview shows 37
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `component can be updated with a new integer value`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
