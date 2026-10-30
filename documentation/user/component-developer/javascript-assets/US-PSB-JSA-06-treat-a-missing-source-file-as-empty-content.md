# US-PSB-JSA-06 — Treat a missing source file as empty content

As a component developer using the owned PhoenixStorybook fork, I want to treat a missing source file as empty content.

```gherkin
Given an asset source file does not exist
When the asset file reader reads that path
Then it returns empty content
```

Canonical executable owner: `test/phoenix_storybook/controllers/js_assets_test.exs`.
Case: `JSFile.read returns empty string for missing file`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
