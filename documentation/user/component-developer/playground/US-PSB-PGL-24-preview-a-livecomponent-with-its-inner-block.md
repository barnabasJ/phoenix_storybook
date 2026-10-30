# US-PSB-PGL-24 — Preview a LiveComponent with its inner block

As a component developer using the owned PhoenixStorybook fork, I want to preview a LiveComponent with its inner block.

```gherkin
Given a LiveComponent story defines a label and inner block
When the developer opens the playground
Then the preview renders both hello and the inner block
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `it shows the component preview`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
