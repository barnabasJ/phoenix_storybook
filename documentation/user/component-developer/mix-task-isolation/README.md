# Isolated real Mix task contracts

The owning fork keeps real generator behavior and VM-global Mix state in owned child VMs.

| Story | Behavior |
| --- | --- |
| [US-PSB-MIX-01](US-PSB-MIX-01-default-setup.md) | Development setup reports every install stage |
| [US-PSB-MIX-02](US-PSB-MIX-02-non-test-commands.md) | Development setup invokes every external command outside test env |
| [US-PSB-MIX-03](US-PSB-MIX-03-dependency-path.md) | Development setup resolves its dependency project |
| [US-PSB-MIX-04](US-PSB-MIX-04-missing-dependency.md) | Missing dependencies fail explicitly |
| [US-PSB-MIX-05](US-PSB-MIX-05-default-generator.md) | The default generator produces compilable Storybook files |
| [US-PSB-MIX-06](US-PSB-MIX-06-no-tailwind.md) | The generator supports a complete non-Tailwind setup |
| [US-PSB-MIX-07](US-PSB-MIX-07-component-names.md) | Generated component stories omit the Elixir prefix |
| [US-PSB-MIX-08](US-PSB-MIX-08-abort.md) | Declining setup leaves a truthful aborted result |
| [US-PSB-MIX-09](US-PSB-MIX-09-invalid-option.md) | Invalid generator flags fail explicitly |
| [US-PSB-MIX-10](US-PSB-MIX-10-owner-loss.md) | Actual owner death retires the child through stdin EOF |
| [US-PSB-MIX-11](US-PSB-MIX-11-deadline.md) | A ready child obeys its absolute deadline |
| [US-PSB-MIX-12](US-PSB-MIX-12-nonzero.md) | Nonzero child execution stays failed |
| [US-PSB-MIX-13](US-PSB-MIX-13-empty-selection.md) | An empty original-case selection cannot pass |
| [US-PSB-MIX-14](US-PSB-MIX-14-bootstrap-binding.md) | Inherited flags cannot replace live child bootstrap binding |
| [US-PSB-MIX-15](US-PSB-MIX-15-strict-compiler-warnings.md) | Source and generated-file compiler warnings fail the actual child gate |
