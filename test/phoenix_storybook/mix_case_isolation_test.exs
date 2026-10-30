Code.require_file("../isolated_mix_case_helper.exs", __DIR__)

defmodule PhoenixStorybook.MixCaseIsolationTest do
  @moduledoc """
  Actual child-lifetime and bootstrap regression proofs for the owned test fixture.

  Architecture: [Owned Storybook Mix children](../../../../documentation/architecture/testing/async-tests.md#owned-storybook-mix-task-children).
  """
  use ExUnit.Case, async: true
  @moduletag :tmp_dir
  alias PhoenixStorybook.IsolatedMixCase

  @tag story: "US-PSB-MIX-10"
  test "owner death closes stdin and the actual child watchdog retires its VM", context do
    root = IsolatedMixCase.private_root!(context.tmp_dir)
    parent = self()
    child_identity = :atomics.new(1, [])

    {owner, owner_monitor} =
      spawn_monitor(fn ->
        IsolatedMixCase.run_script("receive do\n  :never -> :ok\nend",
          root: root,
          on_ready: fn port, os_pid ->
            :atomics.put(child_identity, 1, os_pid)
            send(parent, {:owned_child_ready, port, os_pid})
          end
        )
      end)

    on_exit(fn ->
      cleanup_monitor = Process.monitor(owner)
      if Process.alive?(owner), do: Process.exit(owner, :kill)
      assert_receive {:DOWN, ^cleanup_monitor, :process, ^owner, _reason}, 5_000
      os_pid = :atomics.get(child_identity, 1)
      if os_pid > 0, do: await_os_exit(os_pid, System.monotonic_time(:millisecond) + 5_000)
    end)

    assert_receive {:owned_child_ready, port, os_pid}, 10_000
    port_monitor = :erlang.monitor(:port, port)
    Process.exit(owner, :kill)
    assert_receive {:DOWN, ^owner_monitor, :process, ^owner, :killed}, 5_000
    assert_receive {:DOWN, ^port_monitor, :port, ^port, _reason}, 5_000
    assert :ok = await_os_exit(os_pid, System.monotonic_time(:millisecond) + 5_000)
    assert File.read!(Path.join(root, "stdin-eof")) == "eof"
  end

  @tag story: "US-PSB-MIX-11"
  test "a ready child exceeding its absolute deadline is killed and joined", context do
    root = IsolatedMixCase.private_root!(context.tmp_dir)
    parent = self()

    receipt =
      IsolatedMixCase.run_script("receive do\n  :never -> :ok\nend",
        root: root,
        timeout_ms: 5_000,
        on_ready: fn _port, _pid -> send(parent, :deadline_child_ready) end
      )

    assert_received :deadline_child_ready
    assert receipt.outcome == :timeout
    assert receipt.port_down
    refute os_alive?(receipt.os_pid)
  end

  @tag story: "US-PSB-MIX-12"
  test "a nonzero child result remains failure after its exact exit join", context do
    root = IsolatedMixCase.private_root!(context.tmp_dir)
    receipt = IsolatedMixCase.run_script("System.halt(23)", root: root)
    assert receipt.outcome == :completed
    assert receipt.exit_status == 23
    assert receipt.port_down
    refute os_alive?(receipt.os_pid)
  end

  @tag story: "US-PSB-MIX-13"
  test "a child selecting no original case cannot report successful isolation", context do
    root = IsolatedMixCase.private_root!(context.tmp_dir)
    file = Path.expand("../mix/tasks/dev.storybook_test.exs", __DIR__)
    receipt = IsolatedMixCase.run_case(file, "test nonexistent isolated selection", root)
    assert receipt.outcome == :completed
    assert receipt.exit_status == 42
    assert receipt.output =~ "psb_mix_selected:0\n"
    assert receipt.port_down
    refute os_alive?(receipt.os_pid)
  end

  @tag story: "US-PSB-MIX-14"
  test "an inherited flag cannot replace live watchdog capability and root binding", context do
    root = IsolatedMixCase.private_root!(context.tmp_dir)
    helper = Path.expand("../isolated_mix_case_helper.exs", __DIR__)

    script = """
    Code.require_file(#{inspect(helper)})
    false = PhoenixStorybook.IsolatedMixCase.tmp_dir_tag()
    System.put_env("PSB_MIX_TMP", #{inspect(root <> "-foreign")})
    true = PhoenixStorybook.IsolatedMixCase.tmp_dir_tag()
    System.put_env("PSB_MIX_TMP", #{inspect(root)})
    false = PhoenixStorybook.IsolatedMixCase.tmp_dir_tag()
    Process.unregister(PhoenixStorybook.IsolatedMixCase.StdinWatchdog)
    true = PhoenixStorybook.IsolatedMixCase.tmp_dir_tag()
    :persistent_term.erase({PhoenixStorybook.IsolatedMixCase, :bootstrap})
    System.put_env("PSB_MIX_CHILD", "1")
    Mix.start()
    Mix.env(:test)
    Mix.shell(Mix.Shell.IO)
    :ok = PhoenixStorybook.IsolatedMixCase.setup_isolated_mix()
    true = PhoenixStorybook.IsolatedMixCase.tmp_dir_tag()
    true = Mix.shell() == Mix.Shell.IO
    IO.puts("psb_mix_flag_only:denied")
    System.halt(0)
    """

    receipt = IsolatedMixCase.run_script(script, root: root)
    assert receipt.outcome == :completed
    assert receipt.exit_status == 0
    assert receipt.output =~ "psb_mix_flag_only:denied\n"
    assert receipt.port_down
    refute os_alive?(receipt.os_pid)
  end

  @tag story: "US-PSB-MIX-15"
  test "compiler warnings fail the real loaded case and generated-file callback after exact child joins",
       context do
    helper = Path.expand("../isolated_mix_case_helper.exs", __DIR__)

    for mode <- [:clean, :bootstrap_warning, :callback_warning] do
      root = IsolatedMixCase.private_root!(context.tmp_dir)
      generated = Path.join(root, "generated.ex")
      unused = if mode == :callback_warning, do: "  defp unused_generated, do: :ok\n", else: ""

      File.write!(
        generated,
        "defmodule StrictGeneratedProbe do\n  def value, do: :ok\n" <> unused <> "end\n"
      )

      bootstrap_unused =
        if mode == :bootstrap_warning, do: "  defp unused_bootstrap, do: :ok\n", else: ""

      file = Path.join(root, "strict_probe.exs")

      File.write!(file, """
      Code.require_file(#{inspect(helper)})
      defmodule StrictWarningProbe do
        use ExUnit.Case, async: true
        #{bootstrap_unused}
        test "strict warning probe", context do
          PhoenixStorybook.IsolatedMixCase.in_isolated_mix(context, fn ->
            [{module, _binary}] = Code.compile_file(#{inspect(generated)})
            assert module == StrictGeneratedProbe
            assert module.value() == :ok
            IO.puts("psb_mix_warning_control:callback_completed")
          end)
        end
      end
      """)

      receipt = IsolatedMixCase.run_case(file, "test strict warning probe", root)
      assert receipt.outcome == :completed
      assert receipt.port_down
      refute os_alive?(receipt.os_pid)
      assert receipt.output =~ "psb_mix_selected:1\n"
      assert receipt.output =~ "psb_mix_warning_control:callback_completed\n"

      case mode do
        :clean ->
          assert receipt.exit_status == 0
          assert receipt.output =~ "psb_mix_case_failures:0\n"
          assert receipt.output =~ "psb_mix_bootstrap_diagnostics:0\n"

        :bootstrap_warning ->
          assert receipt.exit_status == 42
          assert receipt.output =~ "unused_bootstrap"
          assert receipt.output =~ "psb_mix_case_failures:0\n"
          refute receipt.output =~ "psb_mix_bootstrap_diagnostics:0\n"

        :callback_warning ->
          assert receipt.exit_status == 42
          assert receipt.output =~ "unused_generated"
          assert receipt.output =~ "psb_mix_case_failures:1\n"
          assert receipt.output =~ "owned Mix case emitted compiler diagnostics"
      end
    end
  end

  defp await_os_exit(os_pid, deadline) do
    cond do
      not os_alive?(os_pid) ->
        :ok

      System.monotonic_time(:millisecond) >= deadline ->
        flunk("owned child VM survived owner loss")

      true ->
        receive do
        after
          10 -> await_os_exit(os_pid, deadline)
        end
    end
  end

  defp os_alive?(os_pid) do
    {_output, status} =
      System.cmd("kill", ["-0", "--", Integer.to_string(os_pid)], stderr_to_stdout: true)

    status == 0
  end
end
