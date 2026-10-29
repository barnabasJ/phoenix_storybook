# US-PSB-THEME-03 — Preferences resolve through one shared source

As a component developer, I want the initial and connected palettes to agree so a story does not flash the opposite theme.

```gherkin
Given a document has a stored, system, denied-storage or disabled preference
When the document initializes
Then the actual shared JavaScript applies the correct root and chrome classes without losing unrelated classes
And repeat initialization preserves the live choice
And explicit iframe modes remain consistent
```

The executable owner is `test/phoenix_storybook/views/color_mode_bootstrap_test.exs`.
Story 03 executes `test/javascript/color_mode_test.mjs` against the production resolver source.
These structural and JavaScript proofs supplement the real browser first-paint and LiveView join proof.
See [Color modes](../../../../guides/color_modes.md).

The same JavaScript proof also executes the actual guarded LiveSocket storage
adapter. Getter or method denial preserves string/null get/set/remove behavior
without replacing browser globals. Root/iframe constructors use this supported
option before explicit host overrides. Browser connection proof remains required.
