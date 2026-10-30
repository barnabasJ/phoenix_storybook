# US-PSB-PGL-34 — Synchronize a template variation and its form

As a component developer using the owned PhoenixStorybook fork, I want to synchronize a template variation and its form.

```gherkin
Given a template variation exposes authored controls and editable fields
When the developer changes label and status through both controls and the form
Then the preview and form retain the same current values
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `playground form is in sync with variations assigns`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
