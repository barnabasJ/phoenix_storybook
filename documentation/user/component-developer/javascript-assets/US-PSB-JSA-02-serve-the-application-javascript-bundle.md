# US-PSB-JSA-02 — Serve the application JavaScript bundle

As a component developer using the owned PhoenixStorybook fork, I want to serve the application JavaScript bundle.

```gherkin
Given the application JavaScript asset is requested
When the asset plug serves the bundle
Then the response succeeds and includes the LiveSocket runtime
```

Canonical executable owner: `test/phoenix_storybook/controllers/js_assets_test.exs`.
Case: `plug can serve JS bundle`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
