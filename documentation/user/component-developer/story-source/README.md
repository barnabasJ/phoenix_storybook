# Story source access and extraction

These contracts describe the owned PhoenixStorybook fork.

| Story | Behavior |
| --- | --- |
| [US-PSB-SRC-01](US-PSB-SRC-01-module-source.md) | Component module source remains available |
| [US-PSB-SRC-02](US-PSB-SRC-02-unavailable-source.md) | Unavailable module source fails gracefully |
| [US-PSB-SRC-03](US-PSB-SRC-03-multiple-definitions.md) | Ambiguous component definitions return no source |
| [US-PSB-SRC-04](US-PSB-SRC-04-story-source.md) | Stories expose their authored source file |
| [US-PSB-SRC-05](US-PSB-SRC-05-example-extra-sources.md) | Examples expose all declared extra sources |
| [US-PSB-SRC-06](US-PSB-SRC-06-extra-source-failure.md) | Failed extra-source callbacks return a logged empty map |
| [US-PSB-SRC-07](US-PSB-SRC-07-component-extra-fixture.md) | Component fixtures retain their declared helper path |
| [US-PSB-SRC-08](US-PSB-SRC-08-live-component-extra-fixture.md) | Live component fixtures retain their declared helper path |
| [US-PSB-SRC-09](US-PSB-SRC-09-component-extra-dynamic.md) | Component story callbacks resolve relative extra files |
| [US-PSB-SRC-10](US-PSB-SRC-10-live-component-extra-dynamic.md) | Live-component callbacks resolve relative extra files |
| [US-PSB-SRC-11](US-PSB-SRC-11-extra-source-full-paths.md) | Extra-source path accessors return resolved file paths |
| [US-PSB-SRC-12](US-PSB-SRC-12-story-file-path.md) | Stories expose their actual file path |
| [US-PSB-SRC-13](US-PSB-SRC-13-strip-component.md) | Component source extraction excludes other definitions |
| [US-PSB-SRC-14](US-PSB-SRC-14-last-function.md) | Source extraction supports the last function |
| [US-PSB-SRC-15](US-PSB-SRC-15-noninteger-doc-location.md) | Unsupported documentation locations raise explicitly |
| [US-PSB-SRC-16](US-PSB-SRC-16-one-based-component-range.md) | Source ranges identify the complete authored component |
