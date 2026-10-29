# Color modes

Component developers need the configured palette before the first paint and after LiveView connects.

| Story | Behavior |
| --- | --- |
| [US-PSB-THEME-01](US-PSB-THEME-01-root-bootstrap.md) | Root initializes the configured palette before assets. |
| [US-PSB-THEME-02](US-PSB-THEME-02-iframe-bootstrap.md) | Iframe initializes the explicitly requested palette. |
| [US-PSB-THEME-03](US-PSB-THEME-03-resolver.md) | One resolver handles storage, system, denial and disabled modes. |

See the [color mode guide](../../../../guides/color_modes.md) and the
[root architecture](../../../../../../documentation/architecture/testing/visual-snapshot-tests.md#storybook-color-mode-before-first-paint).
