# US-PSB-JSA-03 — Serve the iframe JavaScript bundle

As a component developer using the owned PhoenixStorybook fork, I want to serve the iframe JavaScript bundle.

```gherkin
Given the iframe JavaScript asset is requested
When the asset plug serves the iframe bundle
Then the response succeeds and includes the LiveSocket runtime
```

Canonical executable owner: `test/phoenix_storybook/controllers/js_assets_test.exs`.
Case: `plug can serve iframe JS bundle`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
