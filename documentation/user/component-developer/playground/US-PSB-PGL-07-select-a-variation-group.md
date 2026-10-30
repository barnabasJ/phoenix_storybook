# US-PSB-PGL-07 — Select a variation group

As a component developer using the owned PhoenixStorybook fork, I want to select a variation group.

```gherkin
Given a LiveComponent story exposes variation groups
When the developer selects another group
Then the redirected group preview remains available
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `we can switch to another variation group from the playground`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
