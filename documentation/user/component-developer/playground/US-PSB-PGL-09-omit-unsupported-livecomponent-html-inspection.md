# US-PSB-PGL-09 — Omit unsupported LiveComponent HTML inspection

As a component developer using the owned PhoenixStorybook fork, I want to omit unsupported LiveComponent HTML inspection.

```gherkin
Given a LiveComponent playground is open
When the developer inspects its available tabs
Then an unsupported HTML tab is absent
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `playground rendered HTML is unavailable for live_components`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
