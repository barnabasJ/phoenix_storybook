# US-PSB-JSA-04 — Reject unknown JavaScript assets

As a component developer using the owned PhoenixStorybook fork, I want to reject unknown JavaScript assets.

```gherkin
Given an asset identifier is not supported
When the asset plug receives that identifier
Then it returns HTTP 404
```

Canonical executable owner: `test/phoenix_storybook/controllers/js_assets_test.exs`.
Case: `renders 404 for unknown asset`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
