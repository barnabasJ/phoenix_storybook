# US-PSB-JSA-08 — Serve isolated compressed and plain bundles

As a component developer using the owned PhoenixStorybook fork, I want to serve isolated compressed and plain bundles.

```gherkin
Given the actual asset source is compiled in private namespaces for both gzip settings
When each variant serves application and iframe JavaScript
Then compressed responses declare gzip and decompress exactly to plain bytes while each hash matches its served bytes
```

Canonical executable owner: `test/phoenix_storybook/controllers/js_assets_test.exs`.
Case: `gzip assets add header and compress content`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
