# US-PSB-SRC-16 — Source ranges identify the complete authored component

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given the component fixture has documentation at line four and the component closes at line fifty-three

When the public function_source_line_range callable returns its one-based range

Then the range is exactly four through fifty-three, its endpoints identify the authored documentation and closing end, and its extracted content includes the target component but excludes the later component and sentinel text

## Verification

`test/phoenix_storybook/stories/story_source_test.exs` owns this story with the case
“returns a 1-based range for a component function”. The case remains asynchronous.
