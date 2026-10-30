# US-PSB-SRC-13 — Component source extraction excludes other definitions

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given the component module contains attributes, a target function and unrelated content

When the public strip_function_source callable extracts the component function

Then the wrapper and target definition remain while unrelated functions, the Phoenix.Component use, later attributes and sentinel text are absent

## Verification

`test/phoenix_storybook/stories/story_source_test.exs` owns this story with the case
“it extracts function from module source”. The case remains asynchronous.
