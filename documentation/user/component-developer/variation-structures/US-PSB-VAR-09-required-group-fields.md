# US-PSB-VAR-09 — Groups require both id and variations

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given group construction separately omits id and variations

When the developer calls struct! for each incomplete input

Then both missing-required-field inputs raise ArgumentError

## Verification

`test/phoenix_storybook/stories/variation_test.exs` owns this story with the case
“enforces required fields”. The case remains asynchronous.
