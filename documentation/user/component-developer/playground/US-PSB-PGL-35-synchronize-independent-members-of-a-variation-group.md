# US-PSB-PGL-35 — Synchronize independent members of a variation group

As a component developer using the owned PhoenixStorybook fork, I want to synchronize independent members of a variation group.

```gherkin
Given a template group has members with potentially different values
When the developer changes individual members and then shared form values
Then the form indicates mixed values and shared updates reach the group
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `playground form is in sync with a group of variations`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
