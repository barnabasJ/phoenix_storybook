# US-PSB-PGL-37 — Render a group with an empty template

As a component developer using the owned PhoenixStorybook fork, I want to render a group with an empty template.

```gherkin
Given a variation group uses an empty template
When the developer opens its playground
Then the preview renders the empty template wrapper
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `playground with a variation_group, and an empty template`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
