# US-PSB-PGL-22 — Keep an empty required attribute in generated source

As a component developer using the owned PhoenixStorybook fork, I want to keep an empty required attribute in generated source.

```gherkin
Given a required label is included in generated code
When the developer clears the label input
Then the generated code still includes the required label attribute
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `required label is still defined in code when empty`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
