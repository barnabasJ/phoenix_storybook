# US-PSB-PGL-36 — Keep template-supplied fields read-only

As a component developer using the owned PhoenixStorybook fork, I want to keep template-supplied fields read-only.

```gherkin
Given a template example supplies fixed label and status values
When the developer opens that example playground
Then the preview uses the template values and those form fields are disabled
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `playground with template examples`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
