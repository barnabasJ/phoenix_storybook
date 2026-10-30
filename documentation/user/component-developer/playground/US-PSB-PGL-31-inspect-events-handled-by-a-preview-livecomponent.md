# US-PSB-PGL-31 — Inspect events handled by a preview LiveComponent

As a component developer using the owned PhoenixStorybook fork, I want to inspect events handled by a preview LiveComponent.

```gherkin
Given a preview LiveComponent exposes greet_self
When the developer triggers that event and opens Events
Then the log identifies the component event
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `it shows component type event log from a live component`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
