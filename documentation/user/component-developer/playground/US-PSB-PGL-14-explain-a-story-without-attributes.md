# US-PSB-PGL-14 — Explain a story without attributes

As a component developer using the owned PhoenixStorybook fork, I want to explain a story without attributes.

```gherkin
Given a component story defines no editable attributes
When the developer opens the playground
Then the page explains that component attributes are required
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `with no attributes, it prints a placeholder`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
