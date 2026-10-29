# Color modes

The storybook supports three color modes: _dark_, _light_ and _system_.

- The Storybook's styling adapts based on the selected color mode.
- Your components are wrapped in a `<div>` with a custom dark class.

The different modes are handled as follows:

- `dark`: the `dark` class (or custom dark class) is applied to your component's sandbox
- `light`: no class is applied by default (optional light class support below)
- `system`: The `dark` class is added if your system prefers dark mode (as determined by the `prefers-color-scheme` media query).

## Setup

To enable color mode support, you need to configure it in your Storybook setup:

```elixir
use PhoenixStorybook,
  # ...
  color_mode: true
```

This configuration adds a color theme picker to the Storybook header, allowing you to render the Storybook with the selected mode.

## Component rendering

When your components are rendered in Storybook, they are wrapped in a sandbox element (read [sandboxing guide](sandboxing.md)).

- If the current color mode is dark (or system mode with dark preference), the sandbox will have a `dark` CSS class.
- In light mode, no class is applied by default.

You can customize the default dark class by specifying it in your configuration:

```elixir
use PhoenixStorybook,
  # ...
  color_mode_sandbox_dark_class: "my-dark",
```

If your app requires an explicit light class, configure it as well:

```elixir
use PhoenixStorybook,
  # ...
  color_mode_sandbox_light_class: "my-light",
```

## Tailwind setup

If you use Tailwind 4.x for your components, update your main CSS file as follows:

```css
@custom-variant dark (&:where(.dark, .dark *));
```

In your application, ensure that the dark mode class is applied to your DOM element, particularly on or under your sandbox element:

```html
<html class="storybook-demo-sandbox dark">
  ...
</html>
```

## Before first paint and after connection

The root and iframe layouts run one synchronous head initializer before application assets.
It reads `psb_selected_color_mode` from localStorage and resolves `system` through
`matchMedia("(prefers-color-scheme: dark)")`. Unknown stored values use `system`.
If storage is denied, the document uses the system preference and keeps later
picker choices in memory. Both Storybook LiveSocket constructors also use guarded
local/session storage adapters. A denied getter or storage method switches that
adapter to document-local string/null get/set/remove behavior, so connection and
history/debug bookkeeping can continue. Explicit host `LiveSocketOptions` storage
overrides keep precedence. In-memory state does not persist across page loads. If media queries are unavailable, system resolves to light.

The initializer applies the configured dark or light classes to the document root,
and applies `psb:dark` for Storybook chrome. It preserves unrelated root classes.
The inline script uses the existing Storybook script CSP nonce. Configure that
nonce through the supported router CSP options when the host uses a nonce policy.
When `color_mode: false`, the resolver does not change the root palette classes.

The live hook uses this same resolver. Picker events, system preference changes
and cross-document storage events update the root and send the resolved mode to
`StoryLive.handle_event/3` through `psb:set-color-mode`. LiveSocket evaluates the
current selected and actual modes each time it connects, including reconnects.
The hook removes its exact event listeners when it is destroyed.

Iframe URLs with an explicit `color_mode=light` or `color_mode=dark` use that mode
before storage or system preferences. This matches `ComponentIframeLive.mount/3`.
An invalid or absent iframe mode uses the normal preference resolver. Parent
variation rendering identifies iframe instances by mode, so changing the parent
mode creates the corresponding iframe document.

The canonical resolver is `assets/js/lib/color_mode.js`. LayoutView embeds it at
compile time; both browser bundles import it. The package includes that exact
source file. After changing the hook or connect parameters, rebuild both JavaScript
bundles before recompiling the host: JSAssets embeds the built `priv/static/js`
files at compile time. Source edits alone do not update an already compiled host.

[Executable stories](../documentation/user/component-developer/color-modes/README.md)
cover rendered ordering/nonces and the actual resolver. A real browser must also
verify computed styles with LiveView mounting blocked, then after join and mode
changes. Structural tests do not establish absence of a visible flash.
