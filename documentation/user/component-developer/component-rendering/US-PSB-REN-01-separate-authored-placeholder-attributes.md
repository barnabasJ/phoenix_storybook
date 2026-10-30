# US-PSB-REN-01 — Separate authored placeholder attributes

As a component developer using the owned PhoenixStorybook fork, I want multiple authored placeholder attributes to render without parser diagnostics and to retain their inspected values.

```gherkin
Given an actual story variation supplies both a label and a boolean status on its placeholder
When the renderer renders that variation normally and with playground inspection enabled
Then both renders preserve the exact component HTML without parser diagnostics and inspection publishes each original attribute value on the case-owned topic
```

Canonical executable owner: `test/phoenix_storybook/rendering/template_attribute_spacing_test.exs`.
Case: `multiple authored placeholder attributes render without diagnostics and retain playground inspection`.

The case loads the actual template story through `PhoenixStorybook.TreeStorybook.load_story/1`, builds both contexts through `PhoenixStorybook.Rendering.RenderingContext.build/5`, and renders through `PhoenixStorybook.Rendering.ComponentRenderer.render/1`. It checks diagnostics with the process-local `Code.with_diagnostics/2` API. The inspection context uses the actual `PhoenixStorybook.Story.PlaygroundPreviewLive.psb_inspect/4` callback and checks its two PubSub messages on a unique topic.

This is fork behavior coverage. It does not authorize a Makewright provider request or change application policy.

Architecture: [authored placeholder rendering](../../../../../../documentation/architecture/testing/visual-snapshot-tests.md#storybook-authored-placeholder-attributes).
