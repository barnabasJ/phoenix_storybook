# US-PSB-PGL-28 — Render without theme strategies

As a component developer using the owned PhoenixStorybook fork, I want to render without theme strategies.

```gherkin
Given a Storybook backend has no theme strategies
When the developer opens a component playground
Then the preview renders hello without adding a default-theme value
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `it doees not fail with no theme strategies`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
