# US-PSB-MIX-14 — Inherited flags cannot replace live child bootstrap binding

This is an owned PhoenixStorybook fork test contract, not a Makewright product flow.

Given an owned child has a live registered stdin watchdog with its reference capability and private root

When the probe changes its root binding, removes registration and then retains only the old inherited child flag

Then the helper rejects each invalid child context and leaves the separate probe VM shell unchanged when bootstrap authority is absent

The executable owner is the distinct US-PSB-MIX-14 case in the package Mix task tests
or the dedicated MixCaseIsolationTest lifetime proofs. Original task assertions
run in the child VM; they are not copied into a fake task implementation.
