# US-PSB-PGL-40 — Inspect a single group template source

As a component developer using the owned PhoenixStorybook fork, I want to inspect a single group template source.

```gherkin
Given a variation group uses a single template
When the developer selects Code
Then the generated source includes the member value one
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `component code is visible for a variation_group with a single template`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
