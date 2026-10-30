defmodule PhoenixStorybook.JSAssetsTest do
  @moduledoc """
  Asset delivery and isolated compile-time compression contracts for the owned fork.

  Architecture: [Async test ownership](../../../../../documentation/architecture/testing/async-tests.md).
  """
  use ExUnit.Case, async: true

  alias PhoenixStorybook.JSAssets
  alias PhoenixStorybook.JSAssets.JSFile

  import Phoenix.ConnTest
  import Plug.Conn, only: [get_resp_header: 2]

  @tag story: "US-PSB-JSA-01"
  test "init" do
    # Given a caller supplies plug initialization options
    # When the asset plug initializes
    # Then it returns those options unchanged
    assert JSAssets.init(:foo) == :foo
  end

  @tag story: "US-PSB-JSA-02"
  test "plug can serve JS bundle" do
    # Given the application JavaScript asset is requested
    # When the asset plug serves the bundle
    conn = build_conn() |> JSAssets.call(:js)
    # Then the response succeeds and includes the LiveSocket runtime
    assert conn.status == 200
    assert conn.resp_body =~ "LiveSocket"
  end

  @tag story: "US-PSB-JSA-03"
  test "plug can serve iframe JS bundle" do
    # Given the iframe JavaScript asset is requested
    # When the asset plug serves the iframe bundle
    conn = build_conn() |> JSAssets.call(:iframejs)
    # Then the response succeeds and includes the LiveSocket runtime
    assert conn.status == 200
    assert conn.resp_body =~ "LiveSocket"
  end

  @tag story: "US-PSB-JSA-04"
  test "renders 404 for unknown asset" do
    # Given an asset identifier is not supported
    # When the asset plug receives that identifier
    conn = build_conn() |> JSAssets.call(:no)
    # Then it returns HTTP 404
    assert conn.status == 404
  end

  @tag story: "US-PSB-JSA-05"
  test "current_hash" do
    # Given the application and iframe bundles are embedded
    # When the caller asks for each current hash
    assert JSAssets.current_hash(:js)
    # Then both asset hashes are available
    assert JSAssets.current_hash(:iframejs)
  end

  @tag story: "US-PSB-JSA-06"
  test "JSFile.read returns empty string for missing file" do
    # Given an asset source file does not exist
    # When the asset file reader reads that path
    # Then it returns empty content
    assert JSFile.read("/tmp/phoenix_storybook_missing.js") == ""
  end

  @tag story: "US-PSB-JSA-07"
  test "JSFile.read returns file contents when file exists" do
    # Given the fixture story source file exists
    path =
      Path.expand("../../fixtures/storybook_content/flat_list/a_component.story.exs", __DIR__)

    # When the asset file reader reads that path
    # Then it returns the module source text
    assert JSFile.read(path) =~ "defmodule"
  end

  @tag story: "US-PSB-JSA-08"
  test "gzip assets add header and compress content" do
    # Given the actual asset source is compiled in private namespaces for both gzip settings
    production =
      {:code.get_object_code(JSAssets), :code.get_object_code(JSFile),
       Application.fetch_env(:phoenix_storybook, :gzip_assets)}

    plain = compile_assets!(false)
    compressed = compile_assets!(true)

    # When each variant serves application and iframe JavaScript
    for asset <- [:js, :iframejs] do
      plain_conn = build_conn() |> plain.call(asset)
      conn = build_conn() |> compressed.call(asset)

      # Then compressed responses declare gzip and decompress exactly to plain bytes while each hash
      # matches its served bytes
      assert conn.status == 200
      assert plain_conn.status == 200
      assert get_resp_header(conn, "content-encoding") == ["gzip"]
      assert get_resp_header(plain_conn, "content-encoding") == []
      assert get_resp_header(conn, "content-type") == get_resp_header(plain_conn, "content-type")
      assert get_resp_header(conn, "cache-control") == ["public, max-age=31536000, immutable"]
      assert :zlib.gunzip(conn.resp_body) =~ "LiveSocket"
      assert :zlib.gunzip(conn.resp_body) == plain_conn.resp_body
      assert compressed.current_hash(asset) == content_hash(conn.resp_body)
      assert plain.current_hash(asset) == content_hash(plain_conn.resp_body)
    end

    assert production ==
             {:code.get_object_code(JSAssets), :code.get_object_code(JSFile),
              Application.fetch_env(:phoenix_storybook, :gzip_assets)}
  end

  @spec content_hash(content :: binary()) :: String.t()
  defp content_hash(content),
    do: Base.encode16(:crypto.hash(:md5, content), case: :lower)

  @spec compile_assets!(gzip? :: boolean()) :: module()
  defp compile_assets!(gzip?) do
    path = Path.expand("../../../lib/phoenix_storybook/controllers/js_assets.ex", __DIR__)
    module = Module.concat(__MODULE__, "Assets#{System.unique_integer([:positive, :monotonic])}")
    nested = Module.concat(module, "JSFile")

    on_exit(fn ->
      for owned <- [module, nested] do
        :code.purge(owned)
        :code.delete(owned)
      end
    end)

    source = Code.string_to_quoted!(File.read!(path), file: path)

    {quoted, counts} =
      Macro.prewalk(source, %{root: 0, nested_alias: 0, config: 0}, fn
        {:defmodule, metadata, [{:__aliases__, _names, [:PhoenixStorybook, :JSAssets]}, body]},
        counts ->
          {{:defmodule, metadata, [module, body]}, Map.update!(counts, :root, &(&1 + 1))}

        {:alias, metadata, [{:__aliases__, names, [:PhoenixStorybook, :JSAssets, :JSFile]}]},
        counts ->
          aliases = Enum.map(Module.split(nested), &String.to_atom/1)

          {{:alias, metadata, [{:__aliases__, names, aliases}]},
           Map.update!(counts, :nested_alias, &(&1 + 1))}

        {{:., _dot, [{:__aliases__, _names, [:Application]}, :compile_env]}, _call,
         [:phoenix_storybook, :gzip_assets, false]},
        counts ->
          {gzip?, Map.update!(counts, :config, &(&1 + 1))}

        other, counts ->
          {other, counts}
      end)

    assert counts == %{root: 1, nested_alias: 1, config: 2}
    compiled = quoted |> Code.compile_quoted(path) |> Enum.map(&elem(&1, 0))
    assert Enum.sort(compiled) == Enum.sort([module, nested])
    module
  end
end
