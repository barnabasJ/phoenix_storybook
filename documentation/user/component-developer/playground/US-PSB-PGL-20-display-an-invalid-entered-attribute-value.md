# US-PSB-PGL-20 — Display an invalid entered attribute value

As a component developer using the owned PhoenixStorybook fork, I want to display an invalid entered attribute value.

```gherkin
Given the typed preview initially shows a valid integer
When the developer enters wrong in that input
Then the preview reflects the entered value rather than silently retaining the old one
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `component can be updated with a invalid value`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
