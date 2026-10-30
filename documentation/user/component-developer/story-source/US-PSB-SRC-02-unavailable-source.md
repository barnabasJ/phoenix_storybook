# US-PSB-SRC-02 — Unavailable module source fails gracefully

This is an owned PhoenixStorybook fork contract for component developers. It is
not a Makewright product workflow.

Given an inline component story cannot resolve a source file

When the story requests its module source

Then the public source accessor returns nil

## Verification

`test/phoenix_storybook/stories/story_source_test.exs` owns this story with the case
“it fails gracefully if source cannot be loaded”. The case remains asynchronous.
