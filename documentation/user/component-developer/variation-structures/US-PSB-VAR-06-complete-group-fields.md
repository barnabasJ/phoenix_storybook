# US-PSB-VAR-06 — Complete groups retain every authored field

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given a group with description, markdown note, ordered variations and template

When the developer reads the group

Then all supplied fields retain their exact values

## Verification

`test/phoenix_storybook/stories/variation_test.exs` owns this story with the case
“can be created with all fields including note”. The case remains asynchronous.
