# US-PSB-MIX-02 — Development setup invokes every external command outside test env

This is an owned PhoenixStorybook fork test contract, not a Makewright product flow.

Given the child changes its Mix env and uses the command-recording shell

When the real development task runs

Then deps.get, npm ci and assets.build are each passed to the shell with their original options

The executable owner is the distinct US-PSB-MIX-02 case in the package Mix task tests
or the dedicated MixCaseIsolationTest lifetime proofs. Original task assertions
run in the child VM; they are not copied into a fake task implementation.
