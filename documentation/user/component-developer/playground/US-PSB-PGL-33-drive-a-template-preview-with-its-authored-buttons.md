# US-PSB-PGL-33 — Drive a template preview with its authored buttons

As a component developer using the owned PhoenixStorybook fork, I want to drive a template preview with its authored buttons.

```gherkin
Given a template story exposes label and status buttons
When the developer uses the authored label and boolean controls
Then the preview reflects each requested label and status change
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `component rendering is updated as template buttons are clicked`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
