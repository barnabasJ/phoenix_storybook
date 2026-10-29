# US-PSB-THEME-01 — Root initializes the palette before assets

As a component developer, I want the initial and connected palettes to agree so a story does not flash the opposite theme.

```gherkin
Given a backend enables color mode with configured dark and light classes and a script nonce
When the document initializes
Then the rendered root includes the shared synchronous initializer before application assets
And the initializer uses the supplied nonce and escaped class data
```

The executable owner is `test/phoenix_storybook/views/color_mode_bootstrap_test.exs`.
Story 03 executes `test/javascript/color_mode_test.mjs` against the production resolver source.
These structural and JavaScript proofs supplement the real browser first-paint and LiveView join proof.
See [Color modes](../../../../guides/color_modes.md).
