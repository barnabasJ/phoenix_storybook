# Sandboxing components

In `PhoenixStorybook` your components live within the storybook, so they share some context with
the storybook: **styling** and **scripts**.

While the original Storybook for React only [relies on iframes](https://storybook.js.org/docs/react/configure/story-rendering),
we find them quite slow and don't want them to be the default choice.

This guide will explain:

- what JS context do your components share with the storybook?
- how is the storybook styled to prevent most styling clashes?
- how you should provide the style of your components with scoped styles.
- how to, as a last resort, enable iframe rendering.

## What JS context do your components share with the storybook?

`PhoenixStorybook` runs with Phoenix LiveView and therefore requires its `LiveSocket`. This
LiveSocket is the same used by your components: you just need to inject it with your own `Hooks`,
`Params` and `Uploaders`.

To do so, create a JS file that will declare your `Hooks`, `Params` and `Uploaders` and set them in
`window.storybook`. This script will be loaded immediately before the storybook's script.

> :information_source: If you used `mix phx.gen.storybook` this file has already been created for you.

```javascript
// assets/js/storybook.js
import * as Hooks from "./hooks";
import * as Params from "./params";
import * as Uploaders from "./uploaders";
(function () {
  window.storybook = { Hooks, Params, Uploaders };
})();
```

Then set the `js_path: "/assets/js/storybook.js"` option to the storybook within your `storybook.ex`
file. This is a remote path (not a local file-system path) which means this file should be served
by your own application endpoint with the given path.

If you are using ESM-style imports, you can set the `js_script_type: "module"`" option as well.

You can also use this script to inject whatever content you want into document `HEAD`, such as
external scripts.

The `Params` will be available in page stories as `connect_params` assign.
There is currently no way to access them in component or live component stories.

## How is the storybook styled?

`PhoenixStorybook` is using [TailwindCSS 4.x](https://tailwindcss.com) with
[preflight](https://tailwindcss.com/docs/preflight) (which means all default HTML styles from your
browser are removed) and a [custom prefix](https://tailwindcss.com/docs/configuration#prefix):
`psb:` (which means that instead of using `bg-blue-400` the storybook uses `psb:bg-blue-400`).

Only elements with the `.psb` class are preflighted, in order to let your component styling as-is.

So unless your components use `psb` or `psb:` prefixed classes there should be no styling leak from
the storybook to you components.

## How should you provide the style of your components?

You need to inject your component's stylesheets into the storybook. Set the
`css_path: "/assets/css/storybook.css"` option in `storybook.ex`. This is a remote path (not a local
file-system path) which means this file should be served by your own application endpoint with the
given path.

Please note that your stylesheet is loaded within the `app` CSS layer. Layer are applied with the following order, giving your stylesheet priority over the storybook 
styles.
```css
@layer reset, theme, app, utilities;
```

The previous part was about storybook styles not leaking into your components. This part is
about the opposite: don't accidentally mess up Storybook styling with your styles.

All containers rendering your components in the storybook (`stories`, `playground`, `pages` ...)
carry the `.psb-sandbox` CSS class and a **custom sandboxing class of your choice**.

You can leverage this to scope your styles with this class. Here is how you can do it with
`TailwindCSS` (instructions provided for Tailwind 4.x):

- configure `phoenix_storybook` with a custom `sandbox_class`:

```elixir
# lib/my_app_web/storybook.ex
defmodule MyAppWeb.Storybook do
  use PhoenixStorybook,
    ...
    sandbox_class: "my-app",
```

- nest your own scoped component styles under your sandbox CSS class. Global `@plugin` /
  `@custom-variant` / theme directives (e.g. daisyUI) must stay at the top level — only your
  bespoke component CSS goes under the sandbox class.

```css
/* assets/css/storybook.css */
@import "tailwindcss" source(none);
@source "../css";
@source "../js";
@source "../../lib/my_app_web";
@source "../../storybook";

.my-app {
  * {
    font-family: "MyComponentsFont";
    @apply text-slate-600;
  }

  h1 {
    @apply text-2xl font-bold text-slate-700 mt-2 mb-6;
  }

  h2 {
    @apply text-xl font-bold text-slate-700 mt-2 mb-4;
  }
}
```

- set your sandbox CSS class to the body element of your main application.

```html
<!-- lib/my_app_web/components/layouts/root.html.heex -->

<html>
  <body class="my-app">
    <!-- ... -->
  </body>
</html>
```

## Enabling iframe rendering

As a last resort, if for whatever reason you cannot make your component live within the storybook,
it is possible to enable iframe rendering, component per component.

This could be required e.g. if you need to bind listeners on `document` or when
you want to make sure responsive css works as expected.

Just add the `iframe` option to it.

```elixir
# storybook/components/button.exs
defmodule MyAppWeb.Storybook.Components.Button do
 alias MyAppWeb.Components.Button
 use PhoenixStorybook.Story, :component

 def function, do: &Button.button/1
 def container, do: :iframe

 # ...
end
```

## Owning an isolated preview document

Scoped CSS prevents most selector clashes. It does not remove the Storybook
stylesheet, font stylesheet or layout wrappers from an iframe document.
For a preview that must own those inputs, configure function components:

```elixir
use PhoenixStorybook,
  otp_app: :example,
  owned_preview_document: {Example.Preview, :document},
  owned_preview_container: {Example.Preview, :container}
```

Each callback must name an exported arity-one function component and return
`Phoenix.LiveView.Rendered`. Invalid callback shapes, missing functions and
other return values raise. Returning a live component or raw HTML is invalid. Only an absent option or `nil` retains the standard
presentation. `false` is invalid for either option.

The document callback replaces the standalone HTML document after the doctype.
It applies to direct iframe routes, visual-test routes and
component variation srcdoc documents. The visual-test index retains its existing
inline wrappers, heading styles and variation containers inside that document.
These options do not replace the visual-test index presentation.

The callback receives the original layout assigns and prepared `live_socket_path`, `root_class`, `sandbox_class`,
`sandbox_attributes`, `script_nonce`, `style_nonce`, `csrf_token`, `user_script`
(`nil` or a map with `src` and `type`), `iframe_script` and `defer_iframe_script`.
`live_socket_path` is iodata and can be used directly as an HTML attribute value.
The callback owns the HTML root, head, body, CSS and fonts. Preserve the
socket attribute, CSRF element, CSP nonces, scripts, selected theme and `inner_content`. For example:

```elixir
def document(assigns) do
  ~H"""
  <html lang="en" class={@root_class} phx-socket={@live_socket_path}>
    <head>
      <meta :if={@csrf_token} name="csrf-token" content={@csrf_token} />
      <script :if={@user_script} nonce={@script_nonce} phx-track-static
        type={@user_script.type} src={@user_script.src}></script>
      <script nonce={@script_nonce} defer={@defer_iframe_script}
        src={@iframe_script}></script>
      <link rel="stylesheet" nonce={@style_nonce} href="/assets/preview.css" />
    </head>
    <body class={@sandbox_class} {@sandbox_attributes}>{@inner_content}</body>
  </html>
  """
end
```

The container callback receives `kind` (`:iframe`, `:srcdoc`, `:playground`),
`id`, `theme_class`, `container_options`, `sandbox_attributes`, `csp_nonce` and
`inner_content`. Examples and direct component iframes both use `kind: :iframe`;
`kind` identifies the rendering context, not the story type. Example
`container_options` include the story class without the selected color-mode class;
`theme_class` supplies that class separately. Example callbacks also receive
`sandbox_attributes` for the selected theme. Preserve identifiers, caller options,
theme attributes and content. The callback may translate the standard geometry
into caller-owned CSS. With this option, the direct iframe playground retains its LiveView root
element without its standard inline dimensions. The playground preview also
retains its lifecycle identifier without its outer inline dimensions.

Normal inline variations share the chrome document and retain their standard
renderer. Use the existing story `container/0` callback with `:iframe` for
document isolation. Playground selects the iframe path only for literal
`:iframe`; `{:iframe, opts}` still takes its existing inline playground path.
These callbacks add no new color-mode storage or bootstrap protocol.

