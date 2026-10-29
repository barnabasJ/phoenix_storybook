# US-PSB-THEME-02 — Iframe initializes the requested palette

As a component developer, I want the initial and connected palettes to agree so a story does not flash the opposite theme.

```gherkin
Given an iframe uses the owned Storybook root layout
When the document initializes
Then the layout emits the same nonce-protected initializer before assets and marks the document as an iframe
And a valid explicit color_mode parameter takes priority over stored preferences
```

The executable owner is `test/phoenix_storybook/views/color_mode_bootstrap_test.exs`.
Story 03 executes `test/javascript/color_mode_test.mjs` against the production resolver source.
These structural and JavaScript proofs supplement the real browser first-paint and LiveView join proof.
See [Color modes](../../../../guides/color_modes.md).
