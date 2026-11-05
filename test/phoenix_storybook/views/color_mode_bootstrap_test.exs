defmodule PhoenixStorybook.ColorModeBootstrapTest do
  use ExUnit.Case, async: true

  alias PhoenixStorybook.LayoutView

  defmodule Backend do
    @spec config(key :: atom(), default :: term()) :: term()
    def config(key, default \\ nil) do
      Keyword.get(
        [
          color_mode: true,
          color_mode_sandbox_dark_class: "theme-dark dark-extra",
          color_mode_sandbox_light_class: "theme-light light-extra",
          sandbox_class: "host-sandbox",
          css_path: "/theme.css",
          js_path: "/theme.js",
          font_awesome_css_path: "/icons.css"
        ],
        key,
        default
      )
    end

    @spec asset_hash(key :: atom()) :: nil
    def asset_hash(_key), do: nil
  end

  @tag story: "US-PSB-THEME-01"
  test "root emits the nonce-protected shared initializer before application assets" do
    html = render("root.html", page_title: "Theme")

    assert html =~ ~s(data-psb-color-mode="true")
    assert html =~ ~s(data-psb-color-mode-dark-class="theme-dark dark-extra")
    assert html =~ ~s(data-psb-color-mode-light-class="theme-light light-extra")
    assert html =~ ~s(<script nonce="owned-nonce">)
    assert html =~ LayoutView.color_mode_bootstrap()
    assert_before(html, "window.PhoenixStorybookColorMode", ~s(src="/theme.js"))
    assert_before(html, "window.PhoenixStorybookColorMode", ~s(href="/icons.css"))
  end

  @tag story: "US-PSB-THEME-02"
  test "iframe emits the same initializer with explicit frame semantics before assets" do
    html = render("root_iframe.html", theme: nil)

    assert html =~ ~s(data-psb-color-mode-frame="true")
    assert html =~ ~s(<script nonce="owned-nonce">)
    assert html =~ LayoutView.color_mode_bootstrap()
    assert_before(html, "window.PhoenixStorybookColorMode", ~s(src="/theme.js"))
  end

  @tag story: "US-PSB-THEME-03"
  test "actual shared JavaScript resolves persistence, media, denial, disabled and iframe paths" do
    script = Path.expand("../../javascript/color_mode_test.mjs", __DIR__)

    node =
      System.find_executable("node") ||
        flunk("Node.js is required for the shared theme resolver proof")

    {output, status} = System.cmd(node, ["--test", script], stderr_to_stdout: true)
    assert status == 0, output
  end

  defp render(template, assigns) do
    conn =
      Phoenix.ConnTest.build_conn()
      |> Plug.Conn.put_private(:backend_module, Backend)
      |> Plug.Conn.put_private(:assets_path, "/assets")
      |> Plug.Conn.put_private(:live_socket_path, "/live")
      |> Plug.Conn.put_private(:csrf, false)
      |> Plug.Conn.put_private(:csp_nonce_assign_key, %{script: :script_nonce})
      |> Plug.Conn.assign(:script_nonce, "owned-nonce")

    Phoenix.View.render_to_string(
      LayoutView,
      template,
      [conn: conn, inner_content: ""] ++ assigns
    )
  end

  defp assert_before(html, first, second) do
    {first_offset, _} = :binary.match(html, first)
    {second_offset, _} = :binary.match(html, second)
    assert first_offset < second_offset
  end
end
