# US-PSB-MIX-10 — Actual owner death retires the child through stdin EOF

This is an owned PhoenixStorybook fork test contract, not a Makewright product flow.

Given a separate owned VM has started its stdin watchdog and waits indefinitely

When the actual Port owner process is killed

Then the Port goes down, the watchdog records EOF and the exact OS child is gone before fixture cleanup

The executable owner is the distinct US-PSB-MIX-10 case in the package Mix task tests
or the dedicated MixCaseIsolationTest lifetime proofs. Original task assertions
run in the child VM; they are not copied into a fake task implementation.
