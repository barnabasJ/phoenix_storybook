# US-PSB-PGL-41 — Observe a real preview crash

As a component developer using the owned PhoenixStorybook fork, I want to observe a real preview crash.

```gherkin
Given the preview component raises for the label raise
When the developer submits that label under a process-local exit trap
Then the linked preview exits with the original booooom RuntimeError
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `an error message is displayed when component crashes`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
