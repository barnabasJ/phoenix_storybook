# US-PSB-PGL-38 — Inspect ordinary template source

As a component developer using the owned PhoenixStorybook fork, I want to inspect ordinary template source.

```gherkin
Given a template component playground is open
When the developer selects Code
Then the generated template source includes hello
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `component code is visible`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
