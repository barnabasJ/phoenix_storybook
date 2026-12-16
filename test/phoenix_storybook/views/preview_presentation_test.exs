defmodule PhoenixStorybook.PreviewPresentationTest do
  use ExUnit.Case, async: true
  import Phoenix.ConnTest
  import Phoenix.LiveViewTest
  alias PhoenixStorybook.LayoutView

  defmodule Presenter do
    use Phoenix.Component

    def document(assigns) do
      ~H"""
      <html class={@root_class} phx-socket={@live_socket_path}>
        <head>
          <meta :if={@csrf_token} name="csrf-token" content={@csrf_token} />
          <script
            :if={@user_script}
            nonce={@script_nonce}
            phx-track-static
            type={@user_script.type}
            src={@user_script.src}
          >
          </script>
          <script nonce={@script_nonce} defer={@defer_iframe_script} src={@iframe_script}>
          </script>
          <link rel="stylesheet" nonce={@style_nonce} href="/assets/preview.css" />
        </head>
        <body class={@sandbox_class} {@sandbox_attributes}>{@inner_content}</body>
      </html>
      """
    end

    def container(assigns) do
      {_style, options} = Keyword.pop(assigns.container_options, :style)
      {classes, options} = Keyword.pop(options, :class)
      {option_id, options} = Keyword.pop(options, :id)

      assigns =
        assign(assigns, options: options, classes: classes, container_id: assigns.id || option_id)

      ~H"""
      <section
        id={@container_id}
        class={[@classes, @theme_class]}
        data-kind={@kind}
        {@options}
        {@sandbox_attributes}
      >
        <style nonce={@csp_nonce}>
          section { padding: 1rem; }
        </style>
        {@inner_content}
      </section>
      """
    end

    def text(_assigns), do: "invalid"

    def invalid(_assigns),
      do: %Phoenix.LiveView.Component{id: "invalid", component: __MODULE__, assigns: %{}}
  end

  defmodule Backend do
    def config(key, default \\ nil) do
      Keyword.get(
        [
          owned_preview_document: {Presenter, :document},
          owned_preview_container: {Presenter, :container},
          themes_strategies: [root_class: "theme", data_attribute: "theme"],
          js_path: "/assets/hooks.js",
          js_script_type: "module"
        ],
        key,
        PhoenixStorybook.TestStorybook.config(key, default)
      )
    end

    def asset_hash(:js_path), do: "script-hash"
    def asset_hash(key), do: PhoenixStorybook.TestStorybook.asset_hash(key)
    def load_story(path), do: PhoenixStorybook.TestStorybook.load_story(path)
    defdelegate content_tree(), to: PhoenixStorybook.TestStorybook
    defdelegate leaves(), to: PhoenixStorybook.TestStorybook
    defdelegate flat_list(), to: PhoenixStorybook.TestStorybook
    defdelegate find_entry_by_path(path), to: PhoenixStorybook.TestStorybook
    defdelegate storybook_path(story), to: PhoenixStorybook.TestStorybook
  end

  defmodule DefaultBackend do
    def config(_key, default \\ nil), do: default
    def asset_hash(_key), do: nil
  end

  defmodule InvalidBackend do
    def config(key, default \\ nil) do
      if key in [:owned_preview_document, :owned_preview_container],
        do: {Presenter, :invalid},
        else: DefaultBackend.config(key, default)
    end
  end

  defmodule MissingBackend do
    def config(key, default \\ nil) do
      if key in [:owned_preview_document, :owned_preview_container],
        do: {Presenter, :missing},
        else: DefaultBackend.config(key, default)
    end
  end

  defmodule MalformedBackend do
    def config(key, default \\ nil) do
      if key in [:owned_preview_document, :owned_preview_container],
        do: :invalid,
        else: DefaultBackend.config(key, default)
    end
  end

  defmodule MissingModuleBackend do
    def config(key, default \\ nil) do
      if key in [:owned_preview_document, :owned_preview_container],
        do: {MissingPresenter, :render},
        else: DefaultBackend.config(key, default)
    end
  end

  defmodule FalseBackend do
    def config(key, default \\ nil) do
      if key in [:owned_preview_document, :owned_preview_container],
        do: false,
        else: DefaultBackend.config(key, default)
    end
  end

  defmodule TextBackend do
    def config(key, default \\ nil) do
      if key in [:owned_preview_document, :owned_preview_container],
        do: {Presenter, :text},
        else: DefaultBackend.config(key, default)
    end
  end

  defmodule Router do
    use Phoenix.Router
    import PhoenixStorybook.Router
    live_storybook("/preview", backend_module: Backend)
  end

  defmodule Endpoint do
    use Phoenix.Endpoint, otp_app: :phoenix_storybook
    plug Plug.Session, store: :cookie, key: "_preview_key", signing_salt: "preview-session"
    plug Router
  end

  @endpoint Endpoint

  setup_all do
    config =
      Application.fetch_env!(:phoenix_storybook, PhoenixStorybook.ComponentIframeLiveEndpoint)

    Application.put_env(:phoenix_storybook, Endpoint, config)
    start_supervised!(Endpoint)
    on_exit(fn -> Application.delete_env(:phoenix_storybook, Endpoint) end)
    :ok
  end

  defp conn(backend) do
    Phoenix.ConnTest.build_conn()
    |> Plug.Conn.put_private(:backend_module, backend)
    |> Plug.Conn.put_private(:assets_path, "/storybook/assets")
    |> Plug.Conn.put_private(:live_socket_path, "/preview/live")
    |> Plug.Conn.put_private(:csrf, true)
    |> Plug.Conn.put_private(:csp_nonce_assign_key, %{script: :script_nonce, style: :style_nonce})
    |> Plug.Conn.assign(:script_nonce, "script-nonce")
    |> Plug.Conn.assign(:style_nonce, "style-nonce")
  end

  test "owned document preserves lifecycle inputs and selects only caller styles" do
    for theme <- [:light, :dark] do
      html =
        render_component(&LayoutView.root_iframe/1,
          conn: conn(Backend),
          inner_content: "preview content",
          theme: theme
        )

      assert html =~ "<!DOCTYPE html>"
      assert html =~ ~s(class="theme-#{theme}")
      assert html =~ ~s(data-theme="#{theme}")
      assert html =~ ~s(phx-socket="/preview/live")
      assert html =~ ~s(name="csrf-token")
      assert html =~ ~s(nonce="script-nonce")
      assert html =~ ~s(nonce="style-nonce")
      assert html =~ "/assets/hooks.js?hash=script-hash"
      assert html =~ "/storybook/assets/iframejs-"
      assert html =~ "preview content"
      assert html =~ "/assets/preview.css"
      refute html =~ "phoenix_storybook.css"
      refute html =~ "phoenix_storybook_fonts.css"
      refute html =~ "kit.fontawesome.com"
    end
  end

  test "real direct iframe route uses document and container callbacks in both color modes" do
    for mode <- ["light", "dark"] do
      {:ok, _view, html} =
        live(
          Phoenix.ConnTest.build_conn(),
          "/preview/iframe/component?variation_id=hello&theme=default&color_mode=#{mode}"
        )

      assert html =~ "component: hello"
      assert html =~ ~s(data-kind="iframe")
      assert html =~ ~s(data-theme="default")

      [classes] =
        html
        |> LazyHTML.from_document()
        |> LazyHTML.query("[data-kind=iframe]")
        |> LazyHTML.attribute("class")

      assert mode in String.split(classes)
      assert html =~ "/assets/preview.css"
      refute html =~ "phoenix_storybook.css"
      refute html =~ "phoenix_storybook_fonts.css"
    end
  end

  test "real iframe playground drops standard inner and outer inline dimensions" do
    {:ok, _view, html} =
      live(
        Phoenix.ConnTest.build_conn(),
        "/preview/iframe/component?variation_id=hello&theme=default&playground=true"
      )

    assert html =~ "component: hello"
    assert html =~ ~s(data-kind="playground")
    assert html =~ ~s(id="psb-playground-sandbox")
    refute html =~ "padding: 10px"
    refute html =~ "100wh"
    refute html =~ "phoenix_storybook.css"
  end

  test "normal iframe variation uses the same document hook inside its srcdoc" do
    {:ok, _view, html} =
      live(
        Phoenix.ConnTest.build_conn(),
        "/preview/containers/components/iframe?theme=default"
      )

    [srcdoc | _] =
      html
      |> LazyHTML.from_document()
      |> LazyHTML.query("iframe[srcdoc]")
      |> LazyHTML.attribute("srcdoc")

    assert srcdoc =~ ~s(data-kind="srcdoc")
    assert srcdoc =~ ~s(id="psb-iframe-container")
    assert srcdoc =~ "/assets/preview.css"
    refute srcdoc =~ "phoenix_storybook.css"
    refute srcdoc =~ "phoenix_storybook_fonts.css"
    assert html =~ "phoenix_storybook.css"
  end

  test "normal inline variations retain the chrome document and existing renderer" do
    {:ok, _view, html} = live(Phoenix.ConnTest.build_conn(), "/preview/component?theme=default")
    assert html =~ "component: hello"
    assert html =~ "phoenix_storybook.css"
    refute html =~ "/assets/preview.css"
    refute html =~ ~s(data-kind="srcdoc")
  end

  test "srcdoc socket inputs preserve nonces, socket path and selected theme" do
    socket = %Phoenix.LiveView.Socket{
      endpoint: Endpoint,
      assigns: %Phoenix.LiveView.Socket.AssignsNotInSocket{
        __assigns__: %{
          backend_module: Backend,
          assets_path: "/storybook/assets",
          live_socket_path: "/preview/live",
          csrf: false,
          csp_nonces: %{script: "socket-script", style: "socket-style"}
        }
      }
    }

    html =
      render_component(&LayoutView.root_iframe/1,
        conn: socket,
        inner_content: "srcdoc content",
        theme: :dark
      )

    assert html =~ "srcdoc content"
    assert html =~ ~s(nonce="socket-style")
    assert html =~ ~s(nonce="socket-script")
    refute html =~ ~s(name="csrf-token")
    refute html =~ "phoenix_storybook.css"
  end

  test "container callback replaces presentation for all isolated kinds" do
    for kind <- [:iframe, :srcdoc, :playground] do
      html =
        render_component(&LayoutView.preview_container/1,
          backend_module: Backend,
          kind: kind,
          id: "preview-id",
          theme_class: "theme-dark",
          container_options: [style: "padding: 200px;"],
          sandbox_attributes: ["data-theme": "dark"],
          csp_nonce: "style-nonce",
          inner_content: "preview child"
        )

      assert html =~ ~s(<section id="preview-id")
      assert html =~ ~s(data-kind="#{kind}")
      assert html =~ ~s(data-theme="dark")
      assert html =~ ~s(class="theme-dark")
      assert html =~ "preview child"
      assert html =~ ~s(nonce="style-nonce")
      refute html =~ "padding: 200px"
    end
  end

  test "default container preserves caller attributes and standard presentation" do
    html =
      render_component(&LayoutView.preview_container/1,
        backend_module: DefaultBackend,
        kind: :iframe,
        theme_class: "light",
        container_options: [
          id: "caller-id",
          class: "caller-class",
          style: "padding: 5px;",
          title: "Caller"
        ],
        sandbox_attributes: ["data-theme": "light"],
        inner_content: "child"
      )

    assert html =~ ~s(id="caller-id")
    assert html =~ ~s(class="caller-class light")
    assert html =~ ~s(style="padding: 5px;")
    assert html =~ ~s(title="Caller")
    assert html =~ ~s(data-theme="light")
    assert html =~ "child"
  end

  test "missing document callback retains bundled styles and default fonts" do
    html =
      render_component(&LayoutView.root_iframe/1,
        conn: conn(DefaultBackend),
        inner_content: "child",
        theme: nil
      )

    assert html =~ "phoenix_storybook.css"
    assert html =~ "phoenix_storybook_fonts.css"
  end

  test "invalid callback contracts fail explicitly" do
    for backend <- [
          InvalidBackend,
          MissingBackend,
          MissingModuleBackend,
          MalformedBackend,
          FalseBackend
        ] do
      assert_raise ArgumentError, fn ->
        render_component(&LayoutView.root_iframe/1,
          conn: conn(backend),
          inner_content: "child",
          theme: nil
        )
      end

      assert_raise ArgumentError, fn ->
        render_component(&LayoutView.preview_container/1,
          backend_module: backend,
          kind: :iframe,
          inner_content: "child"
        )
      end
    end
  end

  test "non-rendered callback results fail for both document and container" do
    assert_raise RuntimeError, fn ->
      render_component(&LayoutView.root_iframe/1,
        conn: conn(TextBackend),
        inner_content: "child",
        theme: nil
      )
    end

    assert_raise RuntimeError, fn ->
      render_component(&LayoutView.preview_container/1,
        backend_module: TextBackend,
        kind: :iframe,
        inner_content: "child"
      )
    end
  end

  test "example iframe preserves story attributes and supplies the color-mode class once" do
    for mode <- ["light", "dark"] do
      {:ok, _view, html} =
        live(
          Phoenix.ConnTest.build_conn(),
          "/preview/iframe/examples/iframe?theme=default&color_mode=#{mode}"
        )

      assert html =~ "Iframe example content"
      assert html =~ "/assets/preview.css"
      doc = LazyHTML.from_document(html)
      container = LazyHTML.query(doc, "section[data-kind=iframe]")
      assert LazyHTML.attribute(container, "data-foo") == ["bar"]
      assert LazyHTML.attribute(container, "data-theme") == ["default"]
      [classes] = LazyHTML.attribute(container, "class")
      assert Enum.count(String.split(classes), &(&1 == mode)) == 1

      assert LazyHTML.query(doc, "section[data-kind=iframe] #iframe-example-story")
             |> LazyHTML.to_tree()
             |> length() == 1

      refute html =~ "padding: 16px"
      refute html =~ "phoenix_storybook.css"
    end
  end

  test "live-component iframe uses the configured document and container" do
    {:ok, view, html} =
      live(
        Phoenix.ConnTest.build_conn(),
        "/preview/iframe/live_component?variation_id=hello&theme=default&color_mode=dark"
      )

    assert html =~ ~s(data-kind="iframe")
    assert html =~ "/assets/preview.css"
    refute html =~ "phoenix_storybook.css"
    assert html =~ ~r/b component:\s*hello/
    assert has_element?(view, "section[data-kind=iframe]")
  end

  test "visual-test routes replace the document and retain the index wrappers" do
    for {path, params} <- [
          {"/preview/visual_tests/component", %{theme: "default"}},
          {"/preview/visual_tests", %{start: "c", end: "c", theme: "default"}}
        ] do
      {:ok, _view, html} = Phoenix.ConnTest.build_conn() |> get(path, params) |> live()
      assert html =~ "component: hello"
      assert html =~ "/assets/preview.css"
      assert html =~ "width: 650px"
      assert html =~ "color: #6366f1"
      refute html =~ "phoenix_storybook.css"
      refute html =~ "phoenix_storybook_fonts.css"
    end
  end

  test "owned playground accepts only a valid signed topic token" do
    for token_kind <- [:missing, :invalid, :signed] do
      topic = "preview-#{System.unique_integer([:positive])}"
      Phoenix.PubSub.subscribe(PhoenixStorybook.PubSub, topic)

      token_params =
        case token_kind do
          :missing ->
            %{}

          :invalid ->
            %{"playground_token" => "invalid"}

          :signed ->
            %{
              "playground_token" =>
                Phoenix.Token.sign(
                  Endpoint,
                  "phoenix_storybook:playground_topic",
                  %{"topic" => topic}
                )
            }
        end

      params =
        Map.merge(
          %{
            "variation_id" => "hello",
            "playground" => "true",
            "theme" => "default",
            "topic" => topic
          },
          token_params
        )

      {:ok, _view, html} =
        live(
          Phoenix.ConnTest.build_conn(),
          "/preview/iframe/component?#{URI.encode_query(params)}"
        )

      assert html =~ ~s(data-kind="playground")
      assert html =~ "/assets/preview.css"
      refute html =~ "phoenix_storybook.css"

      if token_kind == :signed do
        assert_receive {:component_iframe_pid, pid}
        assert is_pid(pid)
      else
        refute_receive {:component_iframe_pid, _pid}, 50
      end

      Phoenix.PubSub.unsubscribe(PhoenixStorybook.PubSub, topic)
    end
  end
end
