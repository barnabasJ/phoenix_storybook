defmodule PhoenixStorybook.IsolatedMixCase do
  @moduledoc """
  Owned child-VM fixture for the fork's real Mix task tests.

  Architecture: [Owned Storybook Mix children](../../../documentation/architecture/testing/async-tests.md#owned-storybook-mix-task-children).
  """
  import ExUnit.Assertions

  @spec setup_isolated_mix() :: :ok
  def setup_isolated_mix do
    if child?() do
      Mix.shell(Mix.Shell.Process)
      Mix.Task.clear()
    end

    :ok
  end

  @spec in_isolated_mix(context :: map(), callback :: (-> term())) :: term()
  def in_isolated_mix(context, callback) do
    if child?() do
      {result, diagnostics} = Code.with_diagnostics([log: true], callback)
      assert Enum.empty?(diagnostics), "owned Mix case emitted compiler diagnostics"
      result
    else
      root = private_root!(context.tmp_dir)

      receipt = run_case(context.file, Atom.to_string(context.test), root)
      log_path = root <> ".log"
      File.write!(log_path, receipt.output)
      assert receipt.outcome == :completed, "owned Mix child exceeded its deadline"
      assert receipt.exit_status == 0, "owned Mix case failed; see " <> log_path
      assert receipt.port_down
      assert receipt.output =~ "psb_mix_selected:1\n"
      :ok
    end
  end

  @spec tmp_dir_tag() :: boolean()
  def tmp_dir_tag, do: not child?()

  @spec private_root!(base :: String.t()) :: String.t()
  def private_root!(base) do
    assert is_binary(base)
    base = Path.expand(base)
    assert File.dir?(base)
    root = Path.join(base, "mix-" <> Base.encode16(:crypto.strong_rand_bytes(12), case: :lower))
    File.mkdir!(root)
    root
  end

  @spec run_case(file :: String.t(), test_name :: String.t(), root :: String.t()) :: map()
  def run_case(file, test_name, root) do
    package = Path.expand("..", __DIR__)

    script = """
    {result, diagnostics} = Code.with_diagnostics([log: true], fn ->
      Mix.start()
      Mix.env(:test)
      Mix.Project.in_project(:phoenix_storybook, #{inspect(package)}, fn _ ->
        Mix.Dep.load_and_cache()
        config = Config.Reader.read!(#{inspect(Path.join(package, "config/config.exs"))}, env: :test, target: :host)
        Application.put_all_env(config)
        {:ok, _} = Application.ensure_all_started(:phoenix_storybook)
        ExUnit.start(autorun: false, max_cases: 1, exclude: [:test], include: [test: #{inspect(test_name)}])
        Code.require_file(#{inspect(file)})
        ExUnit.run()
      end)
    end)
    selected = result.total - result.excluded - result.skipped
    IO.puts("psb_mix_selected:" <> Integer.to_string(selected))
    IO.puts("psb_mix_case_failures:" <> Integer.to_string(result.failures))
    IO.puts("psb_mix_bootstrap_diagnostics:" <> Integer.to_string(length(diagnostics)))
    success? = selected == 1 and result.failures == 0 and result.skipped == 0 and Enum.empty?(diagnostics)
    System.halt(if success?, do: 0, else: 42)
    """

    run_script(script, root: root)
  end

  @spec run_script(script :: String.t(), options :: keyword()) :: map()
  def run_script(script, options) do
    executable = System.find_executable("elixir")
    assert is_binary(executable)
    root = Keyword.fetch!(options, :root)
    eof_path = Path.join(root, "stdin-eof")
    callback = Keyword.get(options, :on_ready, fn _port, _pid -> :ok end)

    watchdog = """
    parent = self()
    capability = make_ref()
    watchdog = spawn_link(fn ->
      Process.register(self(), PhoenixStorybook.IsolatedMixCase.StdinWatchdog)
      Process.put({PhoenixStorybook.IsolatedMixCase, :capability}, {capability, #{inspect(root)}, parent})
      send(parent, {:stdin_watchdog_started, self(), capability})
      case IO.binread(:stdio, :eof) do
        :eof -> :ok
        data when is_binary(data) -> :ok
        {:error, _} -> :ok
      end
      File.write!(#{inspect(eof_path)}, "eof")
      System.halt(77)
    end)
    receive do
      {:stdin_watchdog_started, ^watchdog, ^capability} -> :ok
    end
    :persistent_term.put({PhoenixStorybook.IsolatedMixCase, :bootstrap}, {capability, watchdog, #{inspect(root)}, parent})
    IO.puts("psb_mix_watchdog_ready")
    """

    # Each CLI -pa prepends its path; reverse arguments to retain parent priority.
    paths =
      Enum.flat_map(Enum.reverse(:code.get_path()), fn path -> ["-pa", List.to_string(path)] end)

    arguments = ["--erl", "+S 1:1"] ++ paths ++ ["-e", watchdog <> script]

    environment =
      [
        {~c"ERL_FLAGS", false},
        {~c"ELIXIR_ERL_OPTIONS", false},
        {~c"PSB_MIX_TMP", String.to_charlist(root)}
      ] ++ Keyword.get(options, :env, [])

    port =
      Port.open({:spawn_executable, String.to_charlist(executable)}, [
        :binary,
        :exit_status,
        :use_stdio,
        :stderr_to_stdout,
        args: Enum.map(arguments, &String.to_charlist/1),
        cd: String.to_charlist(Path.expand("..", __DIR__)),
        env: environment
      ])

    {:os_pid, os_pid} = Port.info(port, :os_pid)
    monitor = :erlang.monitor(:port, port)
    deadline = System.monotonic_time(:millisecond) + Keyword.get(options, :timeout_ms, 30_000)

    key = {__MODULE__, port}
    Process.put(key, :running)

    try do
      {outcome, status, output} = await_child(port, os_pid, "", deadline, callback, false)
      status = if is_nil(status), do: terminate_child(port, os_pid), else: status
      join_port(port, monitor)
      %{outcome: outcome, exit_status: status, output: output, os_pid: os_pid, port_down: true}
    after
      try do
        cleanup_child(port, os_pid, monitor)
      after
        Process.delete(key)
        :erlang.demonitor(monitor, [:flush])
      end
    end
  end

  defp child? do
    case :persistent_term.get({__MODULE__, :bootstrap}, nil) do
      {capability, watchdog, root, bootstrap_owner}
      when is_reference(capability) and is_pid(watchdog) and is_binary(root) and
             is_pid(bootstrap_owner) ->
        registered_watchdog?(watchdog, capability, root, bootstrap_owner)

      _ ->
        false
    end
  end

  defp registered_watchdog?(watchdog, capability, root, bootstrap_owner) do
    Process.whereis(PhoenixStorybook.IsolatedMixCase.StdinWatchdog) == watchdog and
      Process.alive?(bootstrap_owner) and System.get_env("PSB_MIX_TMP") == root and
      File.dir?(root) and
      case Process.info(watchdog, :dictionary) do
        {:dictionary, entries} ->
          List.keyfind(entries, {__MODULE__, :capability}, 0) ==
            {{__MODULE__, :capability}, {capability, root, bootstrap_owner}}

        _ ->
          false
      end
  end

  defp await_child(port, os_pid, output, deadline, callback, notified?) do
    remaining = deadline - System.monotonic_time(:millisecond)

    if remaining <= 0 do
      {:timeout, nil, output}
    else
      receive_child(port, os_pid, output, deadline, callback, notified?, remaining)
    end
  end

  defp receive_child(port, os_pid, output, deadline, callback, notified?, remaining) do
    receive do
      {^port, {:data, data}} ->
        combined = output <> data
        assert byte_size(combined) <= 1_048_576, "owned Mix child output exceeded its bound"
        ready? = String.contains?(combined, "psb_mix_watchdog_ready\n")
        if ready? and not notified?, do: callback.(port, os_pid)
        await_child(port, os_pid, combined, deadline, callback, notified? or ready?)

      {^port, {:exit_status, status}} ->
        record_exit(port, status)
        {:completed, status, output}
    after
      remaining -> {:timeout, nil, output}
    end
  end

  defp terminate_child(port, os_pid) do
    receive do
      {^port, {:exit_status, status}} -> record_exit(port, status)
    after
      0 ->
        signal_owned_child(port, os_pid, "-TERM")
        wait_for_exit(port, os_pid, 1_000)
    end
  end

  defp wait_for_exit(port, os_pid, timeout) do
    receive do
      {^port, {:exit_status, status}} -> record_exit(port, status)
    after
      timeout ->
        signal_owned_child(port, os_pid, "-KILL")

        receive do
          {^port, {:exit_status, status}} -> record_exit(port, status)
        after
          5_000 -> flunk("owned Mix child exit status remains unproven")
        end
    end
  end

  defp signal_owned_child(port, os_pid, signal) do
    case Port.info(port) do
      info when is_list(info) ->
        if info[:connected] == self() and info[:os_pid] == os_pid do
          System.cmd("kill", [signal, "--", Integer.to_string(os_pid)], stderr_to_stdout: true)
        end

      nil ->
        :ok
    end
  end

  defp record_exit(port, status) do
    Process.put({__MODULE__, port}, {:exited, status})
    status
  end

  defp join_port(port, monitor) do
    assert_receive {:DOWN, ^monitor, :port, ^port, _reason}, 5_000
    Process.put({__MODULE__, port}, :joined)
    :ok
  end

  defp cleanup_child(port, os_pid, monitor) do
    case Process.get({__MODULE__, port}) do
      :joined ->
        :ok

      {:exited, _status} ->
        join_port(port, monitor)

      :running ->
        terminate_child(port, os_pid)
        join_port(port, monitor)
    end
  end
end
