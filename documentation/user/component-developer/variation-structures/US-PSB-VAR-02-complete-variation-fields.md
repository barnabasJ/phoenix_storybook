# US-PSB-VAR-02 — Complete variations retain every authored field

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given a variation with id, description, note, let, slots, attributes and template

When the developer reads the constructed variation

Then every field equals its authored value including markdown note text

## Verification

`test/phoenix_storybook/stories/variation_test.exs` owns this story with the case
“can be created with all fields including note”. The case remains asynchronous.
