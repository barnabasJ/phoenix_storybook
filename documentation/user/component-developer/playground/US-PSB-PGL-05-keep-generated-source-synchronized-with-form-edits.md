# US-PSB-PGL-05 — Keep generated source synchronized with form edits

As a component developer using the owned PhoenixStorybook fork, I want to keep generated source synchronized with form edits.

```gherkin
Given a component playground is showing Code
When the developer edits the label and returns to Preview
Then the generated code and preview both show the edited world label
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `playground code is updated as form is changed`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
