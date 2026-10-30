# US-PSB-PGL-32 — Inspect events sent from a component to its LiveView

As a component developer using the owned PhoenixStorybook fork, I want to inspect events sent from a component to its LiveView.

```gherkin
Given a preview LiveComponent exposes an event handled by its parent
When the developer triggers that event and opens Events
Then the log identifies the LiveView-handled event
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `it shows live_view type event log from a live component`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
