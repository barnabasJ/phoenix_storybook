# US-PSB-JSA-01 — Preserve plug initialization options

As a component developer using the owned PhoenixStorybook fork, I want to preserve plug initialization options.

```gherkin
Given a caller supplies plug initialization options
When the asset plug initializes
Then it returns those options unchanged
```

Canonical executable owner: `test/phoenix_storybook/controllers/js_assets_test.exs`.
Case: `init`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
