# US-PSB-MIX-15 — Compiler warnings cannot pass the owned child gate

As a component developer, I need compiler warnings in a loaded Mix case or its generated files to fail the isolated case.

Given an actual selected ExUnit case in the owned child VM.

When its source or a generated file emits a compiler warning.

Then the child completes the selected callback but returns failure and joins its exact Port and OS process.

A warning-free generated file is the positive control. Bootstrap and callback warnings have separate capture scopes because ExUnit executes the callback in a different process. The original nine real Mix task bodies and five lifetime proofs stay intact. Diagnostics remain in the private child output; the gate does not parse warning text to decide success.
