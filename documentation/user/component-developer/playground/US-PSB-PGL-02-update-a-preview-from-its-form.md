# US-PSB-PGL-02 — Update a preview from its form

As a component developer using the owned PhoenixStorybook fork, I want to update a preview from its form.

```gherkin
Given the default label is visible in the component preview
When the developer changes the label form to world
Then the live preview renders world
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `playground preview is updated as form is changed`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
