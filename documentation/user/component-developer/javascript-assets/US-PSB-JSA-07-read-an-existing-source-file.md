# US-PSB-JSA-07 — Read an existing source file

As a component developer using the owned PhoenixStorybook fork, I want to read an existing source file.

```gherkin
Given the fixture story source file exists
When the asset file reader reads that path
Then it returns the module source text
```

Canonical executable owner: `test/phoenix_storybook/controllers/js_assets_test.exs`.
Case: `JSFile.read returns file contents when file exists`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
