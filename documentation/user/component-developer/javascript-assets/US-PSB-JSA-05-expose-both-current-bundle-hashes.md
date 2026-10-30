# US-PSB-JSA-05 — Expose both current bundle hashes

As a component developer using the owned PhoenixStorybook fork, I want to expose both current bundle hashes.

```gherkin
Given the application and iframe bundles are embedded
When the caller asks for each current hash
Then both asset hashes are available
```

Canonical executable owner: `test/phoenix_storybook/controllers/js_assets_test.exs`.
Case: `current_hash`.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.
