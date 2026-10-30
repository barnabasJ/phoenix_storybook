# US-PSB-PGL-30 — Inspect events handled by a preview LiveView

As a component developer using the owned PhoenixStorybook fork, I want to inspect events handled by a preview LiveView.

```gherkin
Given a preview LiveView exposes a greet button
When the developer triggers greet and opens Events
Then the log count increases and shows a live_view greet event
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `it shows live_view type event log`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
