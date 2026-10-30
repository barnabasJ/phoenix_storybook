# US-PSB-PGL-12 — Keep iframe preview correlation in a signed token

As a component developer using the owned PhoenixStorybook fork, I want to keep iframe preview correlation in a signed token.

```gherkin
Given a LiveComponent playground uses an iframe preview
When the developer reads the rendered iframe source URL
Then the query contains a playground token and does not expose the raw topic
```

Canonical executable owner: `test/phoenix_storybook/live/playground_live_test.exs`.
Case: `renders the playground preview iframe`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
