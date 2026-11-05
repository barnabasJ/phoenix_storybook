# US-PSB-MD-11 — Prevent quoted-destination attribute forgery

This is an owned PhoenixStorybook contract for component developers.

Given the reported quoted-destination payload in a Markdown link and image.

When the public Storybook renderer formats both inputs.

Then the parsed HTML has no injected event attributes and an ordinary link retains its URL and title.

## Verification

`test/phoenix_storybook/rendering/markdown_renderer_test.exs` owns this story with the case
“quoted Markdown destinations do not create HTML event attributes”. The case uses `async: true`.
