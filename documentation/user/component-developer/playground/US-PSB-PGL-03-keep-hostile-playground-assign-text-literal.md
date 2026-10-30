# US-PSB-PGL-03 — Keep hostile playground assign text literal

As a component developer using the owned PhoenixStorybook fork, I want to keep hostile playground assign text literal.

```gherkin
Given a playground child can receive psb-assign text
When the developer supplies a quoted HEEx-like process-send payload as a label
Then the payload does not execute a process message
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `playground psb-assign values are not evaluated as HEEx`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
