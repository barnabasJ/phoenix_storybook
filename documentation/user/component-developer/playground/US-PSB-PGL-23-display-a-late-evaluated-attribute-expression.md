# US-PSB-PGL-23 — Display a late-evaluated attribute expression

As a component developer using the owned PhoenixStorybook fork, I want to display a late-evaluated attribute expression.

```gherkin
Given a variation defines a late-evaluated integer expression
When the developer opens that variation playground
Then the integer control shows the expression 10 + 15
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `a late evaluated attribute is properly displayed`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
