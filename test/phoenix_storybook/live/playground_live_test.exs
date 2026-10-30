defmodule PhoenixStorybook.PlaygroundLiveTest do
  @moduledoc """
  Playground behavior of the owned Storybook fork under one endpoint lifetime.

  Architecture: [Async test ownership](../../../../../documentation/architecture/testing/async-tests.md).
  """
  use ExUnit.Case, async: true
  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @endpoint PhoenixStorybook.PlaygroundLiveTestEndpoint
  @moduletag :capture_log

  use Phoenix.VerifiedRoutes, endpoint: @endpoint, router: PhoenixStorybook.TestRouter

  setup_all do
    start_supervised!(@endpoint)
    {:ok, conn: build_conn()}
  end

  describe "simple component with one field" do
    @tag story: "US-PSB-PGL-01"
    test "renders playground", %{conn: conn} do
      # Given a component story has a label variation
      # When the developer opens its playground
      {:ok, view, _html} = live(conn, "/storybook/component?tab=playground")
      # Then the preview renders the default hello label
      assert view |> element("#psb-playground-preview-live") |> render() =~ "component: hello"
    end

    @tag story: "US-PSB-PGL-02"
    test "playground preview is updated as form is changed", %{conn: conn} do
      # Given the default label is visible in the component preview
      {:ok, view, _html} = live(conn, "/storybook/component?tab=playground")

      view
      |> form("#tree_storybook_component-playground-form", %{playground: %{label: "world"}})
      # When the developer changes the label form to world
      |> render_change()

      wait_for_preview_lv(view)
      # Then the live preview renders world
      assert view |> element("#psb-playground-preview-live") |> render() =~ "component: world"
    end

    @tag story: "US-PSB-PGL-03"
    test "playground psb-assign values are not evaluated as HEEx", %{conn: conn} do
      # Given a playground child can receive psb-assign text
      {:ok, view, _html} = live(conn, "/storybook/component?tab=playground")
      assert [playground_preview_view] = live_children(view)

      process_name = :"playground_rce_#{System.unique_integer([:positive])}"
      Process.register(self(), process_name)

      payload =
        ~s|safe" injected={send(Process.whereis(#{inspect(process_name)}), :rce)} bar="|

      # When the developer supplies a quoted HEEx-like process-send payload as a label
      render_hook(playground_preview_view, "psb-assign", %{
        "variation_id" => "hello",
        "label" => payload
      })

      # Then the payload does not execute a process message
      refute_received :rce
      Process.unregister(process_name)
    end

    @tag story: "US-PSB-PGL-04"
    test "renders playground code a simple component", %{conn: conn} do
      # Given a simple component playground is open
      {:ok, view, _html} = live(conn, "/storybook/component?tab=playground")
      # When the developer selects Code
      view |> element("a", "Code") |> render_click()
      # Then the generated source includes the current hello label
      assert view |> element("#psb-playground pre") |> render() =~ "hello"
    end

    @tag story: "US-PSB-PGL-05"
    test "playground code is updated as form is changed", %{conn: conn} do
      # Given a component playground is showing Code
      {:ok, view, _html} = live(conn, "/storybook/component?tab=playground")
      view |> element("a", "Code") |> render_click()

      view
      |> form("#tree_storybook_component-playground-form", %{playground: %{label: "world"}})
      # When the developer edits the label and returns to Preview
      |> render_change()

      # Then the generated code and preview both show the edited world label
      assert view |> element("#psb-playground pre") |> render() =~ "world"

      view |> element("a", "Preview") |> render_click()
      assert view |> element("#psb-playground-preview-live") |> render() =~ "component: world"
    end

    @tag story: "US-PSB-PGL-06"
    test "we can switch to another variation from the playground", %{conn: conn} do
      # Given a component playground exposes a variation selection form
      {:ok, view, _html} = live(conn, "/storybook/component?tab=playground")
      assert view |> element("#psb-playground-preview-live") |> render() =~ "component: hello"

      {:ok, view, _html} =
        view
        |> element("#psb-variation-selection-form_variation_id")
        # When the developer selects the world variation
        |> render_change(%{variation: %{variation_id: "world"}})
        |> follow_redirect(conn)

      # Then the redirected preview renders world
      assert view |> element("#psb-playground-preview-live") |> render() =~ "component: world"
    end

    @tag story: "US-PSB-PGL-07"
    test "we can switch to another variation group from the playground", %{conn: conn} do
      # Given a LiveComponent story exposes variation groups
      {:ok, view, _html} = live(conn, ~p"/storybook/a_folder/live_component?tab=playground")
      assert view |> element("#psb-playground-preview-live") |> render() =~ "component: hello"

      {:ok, view, _html} =
        view
        |> element("#psb-variation-selection-form_variation_id")
        # When the developer selects another group
        |> render_change(%{variation: %{variation_id: "default"}})
        |> follow_redirect(conn)

      # Then the redirected group preview remains available
      assert view |> element("#psb-playground-preview-live") |> render() =~ "component: hello"
    end

    @tag story: "US-PSB-PGL-08"
    test "playground rendered HTML is available", %{conn: conn} do
      # Given a function-component playground is open
      {:ok, view, _html} = live(conn, "/storybook/component?tab=playground")
      # When the developer selects its HTML tab
      view |> element("a", "HTML") |> render_click()

      view
      |> form("#tree_storybook_component-playground-form", %{playground: %{label: "world"}})
      |> render_change()

      # Then the rendered markup is available
      assert view |> element("#psb-playground pre") |> render() =~ "world"
    end

    @tag story: "US-PSB-PGL-09"
    test "playground rendered HTML is unavailable for live_components", %{conn: conn} do
      # Given a LiveComponent playground is open
      # When the developer inspects its available tabs
      {:ok, view, _html} = live(conn, "/storybook/live_component?tab=playground")
      # Then an unsupported HTML tab is absent
      refute has_element?(view, "a", "HTML")
    end
  end

  describe "attribute documentation" do
    @tag story: "US-PSB-PGL-10"
    test "renders simple attribute documentation", %{conn: conn} do
      # Given a story documents an ordinary attribute
      # When the developer opens its playground form
      {:ok, view, _html} = live(conn, "/storybook/let/let_component?tab=playground")

      # Then the form shows that attribute documentation
      assert view |> element("#tree_storybook_let_let_component-playground-form") |> render() =~
               "list of stories"
    end

    @tag story: "US-PSB-PGL-11"
    test "renders slot attribute documentation", %{conn: conn} do
      # Given a story documents a slot attribute
      # When the developer opens its playground form
      {:ok, view, _html} = live(conn, "/storybook/let/let_component?tab=playground")

      # Then the form shows the slot documentation
      assert view |> element("#tree_storybook_let_let_component-playground-form") |> render() =~
               "slot documentation"
    end
  end

  describe "component in an iframe" do
    @tag story: "US-PSB-PGL-12"
    test "renders the playground preview iframe", %{conn: conn} do
      # Given a LiveComponent playground uses an iframe preview
      # When the developer reads the rendered iframe source URL
      {:ok, view, html} = live(conn, "/storybook/live_component?tab=playground")
      # Then the query contains a playground token and does not expose the raw topic
      assert html =~ ~S|<iframe id="tree_storybook_live_component-playground-preview"|

      [src] =
        view
        |> element("#tree_storybook_live_component-playground-preview")
        |> render()
        |> LazyHTML.from_fragment()
        |> LazyHTML.attribute("src")

      query = src |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()

      assert Map.has_key?(query, "playground_token")
      refute Map.has_key?(query, "topic")
      refute src =~ "topic=playground-"
    end
  end

  describe "empty playground" do
    @tag story: "US-PSB-PGL-13"
    test "with no variations, it does not crash", %{conn: conn} do
      # Given a component story defines no variations
      # When the developer opens the playground
      {:ok, _view, html} = live(conn, "/storybook/b_folder/component?tab=playground")
      # Then the page renders without crashing
      assert html =~ "Component"
    end

    @tag story: "US-PSB-PGL-14"
    test "with no attributes, it prints a placeholder", %{conn: conn} do
      # Given a component story defines no editable attributes
      # When the developer opens the playground
      {:ok, _view, html} = live(conn, "/storybook/b_folder/nested_component?tab=playground")
      # Then the page explains that component attributes are required
      assert html =~ ~r|In order to use playground, you must define your component attributes|
    end
  end

  describe "component with all kinds of data types" do
    @tag story: "US-PSB-PGL-15"
    test "it shows the component preview", %{conn: conn} do
      # Given a story supplies its default typed attributes
      # When the developer opens its playground
      {:ok, view, _html} = live(conn, "/storybook/b_folder/all_types_component?tab=playground")

      # Then the preview renders the default label
      assert view |> element("#psb-playground-preview-live") |> render() =~
               "all_types_component: default label"
    end

    @tag story: "US-PSB-PGL-16"
    test "it show the component code", %{conn: conn} do
      # Given a typed component playground is open
      {:ok, view, _html} = live(conn, "/storybook/b_folder/all_types_component?tab=playground")

      # When the developer selects Code
      view |> element("a", "Code") |> render_click()

      # Then the preview remains visible and generated source names the component
      assert view |> element("#psb-playground-preview-live") |> render() =~
               "all_types_component: default label"

      assert view |> element("pre.highlight") |> render() =~ ".all_types_component"
    end

    @tag story: "US-PSB-PGL-17"
    test "component can be updated with a toggle switch", %{conn: conn} do
      # Given the typed component has a false toggle
      {:ok, view, _html} = live(conn, "/storybook/b_folder/all_types_component?tab=playground")
      assert view |> element("#psb-playground-preview-live") |> render() =~ "toggle: false"
      # When the developer clicks its switch
      view |> element("button[role=switch]") |> render_click()
      # Then the preview shows the true value
      assert view |> element("#psb-playground-preview-live") |> render() =~ "toggle: true"
    end

    @tag story: "US-PSB-PGL-18"
    test "component can be updated with a new integer value", %{conn: conn} do
      # Given the typed preview initially shows integer 42
      {:ok, view, _html} = live(conn, "/storybook/b_folder/all_types_component?tab=playground")
      assert view |> element("#psb-playground-preview-live") |> render() =~ "index_i: 42"

      view
      |> form("#tree_storybook_b_folder_all_types_component-playground-form", %{
        playground: %{index_i: "37"}
      })
      # When the developer changes the integer input to 37
      |> render_change()

      wait_for_preview_lv(view)

      # Then the preview shows 37
      assert view |> element("#psb-playground-preview-live") |> render() =~ "index_i: 37"
    end

    @tag story: "US-PSB-PGL-19"
    test "component can be updated with a new float value", %{conn: conn} do
      # Given the typed preview initially shows float 37.2
      {:ok, view, _html} = live(conn, "/storybook/b_folder/all_types_component?tab=playground")
      assert view |> element("#psb-playground-preview-live") |> render() =~ "index_f: 37.2"

      view
      |> form("#tree_storybook_b_folder_all_types_component-playground-form", %{
        playground: %{index_f: "42.1"}
      })
      # When the developer changes the float input to 42.1
      |> render_change()

      wait_for_preview_lv(view)

      # Then the preview shows 42.1
      assert view |> element("#psb-playground-preview-live") |> render() =~ "index_f: 42.1"
    end

    @tag story: "US-PSB-PGL-20"
    test "component can be updated with a invalid value", %{conn: conn} do
      # Given the typed preview initially shows a valid integer
      {:ok, view, _html} = live(conn, "/storybook/b_folder/all_types_component?tab=playground")
      assert view |> element("#psb-playground-preview-live") |> render() =~ "index_i: 42"

      view
      |> form("#tree_storybook_b_folder_all_types_component-playground-form", %{
        playground: %{index_i: "wrong"}
      })
      # When the developer enters wrong in that input
      |> render_change()

      wait_for_preview_lv(view)

      # Then the preview reflects the entered value rather than silently retaining the old one
      assert view |> element("#psb-playground-preview-live") |> render() =~ "index_i: wrong"
    end

    @tag story: "US-PSB-PGL-21"
    test "component can be updated by selecting an option", %{conn: conn} do
      # Given the typed component offers enumerated options
      {:ok, view, _html} = live(conn, "/storybook/b_folder/all_types_component?tab=playground")

      view
      |> form("#tree_storybook_b_folder_all_types_component-playground-form", %{
        playground: %{option: "opt3"}
      })
      # When the developer selects opt3
      |> render_change()

      wait_for_preview_lv(view)

      # Then the preview shows opt3
      assert view |> element("#psb-playground-preview-live") |> render() =~ "option: opt3"
    end

    @tag story: "US-PSB-PGL-22"
    test "required label is still defined in code when empty", %{conn: conn} do
      # Given a required label is included in generated code
      {:ok, view, _html} = live(conn, "/storybook/b_folder/all_types_component?tab=playground")
      view |> element("a", "Code") |> render_click()

      view
      |> form("#tree_storybook_b_folder_all_types_component-playground-form", %{
        playground: %{label: ""}
      })
      # When the developer clears the label input
      |> render_change()

      # Then the generated code still includes the required label attribute
      assert view |> element("pre.highlight") |> render() =~ "label"
    end

    @tag story: "US-PSB-PGL-23"
    test "a late evaluated attribute is properly displayed", %{conn: conn} do
      # Given a variation defines a late-evaluated integer expression
      # When the developer opens that variation playground
      {:ok, view, _html} =
        live(
          conn,
          "/storybook/b_folder/all_types_component?tab=playground&variation_id=with_eval"
        )

      # Then the integer control shows the expression 10 + 15
      assert view
             |> element("#tree_storybook_b_folder_all_types_component-playground-form_index_i")
             |> render() =~ ~s|value="10 + 15"|
    end
  end

  describe "live_component playground" do
    @tag story: "US-PSB-PGL-24"
    test "it shows the component preview", %{conn: conn} do
      # Given a LiveComponent story defines a label and inner block
      # When the developer opens the playground
      {:ok, view, _html} = live(conn, "/storybook/a_folder/live_component?tab=playground")

      html = view |> element("#psb-playground-preview-live") |> render()
      # Then the preview renders both hello and the inner block
      assert html =~ "component: hello"
      assert html =~ "inner block"
    end

    @tag story: "US-PSB-PGL-25"
    test "it shows the component code", %{conn: conn} do
      # Given a LiveComponent playground is open
      {:ok, view, _html} = live(conn, "/storybook/a_folder/live_component?tab=playground")
      # When the developer selects Code
      view |> element("a", "Code") |> render_click()
      # Then the generated source includes the current hello value
      assert view |> element("pre.highlight") |> render() =~ "hello"
    end
  end

  describe "theme switch in playground" do
    @tag story: "US-PSB-PGL-26"
    test "component preview is updated as a different theme is selected", %{conn: conn} do
      # Given the component preview uses the default theme
      {:ok, view, _html} = live(conn, "/storybook/component?tab=playground")
      html = view |> element("#psb-playground-preview-live") |> render()
      assert html =~ ~r|component:\s*hello\s*default|

      # When the developer selects Colorful
      view |> element("a.psb-theme", "Colorful") |> render_click()
      wait_for_preview_lv(view)
      html = view |> element("#psb-playground-preview-live") |> render()
      # Then the refreshed preview uses the colorful theme
      assert html =~ ~r|component:\s*hello\s*colorful|
    end

    @tag story: "US-PSB-PGL-27"
    test "playground form is updated as a different theme is selected", %{conn: conn} do
      # Given the playground form initially records the default theme
      {:ok, view, _html} = live(conn, "/storybook/component?tab=playground")
      form_theme_selector = "#tree_storybook_component-playground-form_theme"
      assert view |> element(form_theme_selector) |> render() =~ ~s|value=":default"|

      # When the developer selects Colorful
      view |> element("a.psb-theme", "Colorful") |> render_click()

      wait_for_lv(view)
      # Then the form records the colorful theme
      assert view |> element(form_theme_selector) |> render() =~ ~s|value=":colorful"|
    end

    @tag story: "US-PSB-PGL-28"
    test "it doees not fail with no theme strategies", %{conn: conn} do
      # Given a Storybook backend has no theme strategies
      # When the developer opens a component playground
      {:ok, view, _html} = live(conn, ~p"/tree_storybook/component?tab=playground")
      html = view |> element("#psb-playground-preview-live") |> render()
      # Then the preview renders hello without adding a default-theme value
      assert html =~ ~r|component:\s*hello|
      refute html =~ ~r|default|
    end
  end

  describe "color mode switch" do
    @tag story: "US-PSB-PGL-29"
    test "component preview is updated as a different color mode is selected", %{conn: conn} do
      # Given the playground preview is initially outside dark mode
      {:ok, view, _html} = live(conn, "/storybook/component?tab=playground")

      html = view |> element("#psb-playground-preview-live") |> render()
      refute html =~ ~s|class="dark"|
      assert html =~ ~r|component:\s*hello\s*default|

      view
      |> element("#psb-colormode-dropdown")
      # When the developer selects dark through the color-mode hook
      |> render_hook("psb:set-color-mode", %{"selected_mode" => "dark", "mode" => "dark"})

      wait_for_preview_lv(view)
      html = view |> element("#psb-playground-preview-live .psb-sandbox") |> render()
      [component_class] = html |> LazyHTML.from_fragment() |> LazyHTML.attribute("class")
      # Then the preview sandbox gains the dark class and retains component content
      assert component_class |> String.split(" ") |> Enum.member?("dark")
      assert html =~ ~r|component:\s*hello\s*default|
    end
  end

  describe "playground event logs" do
    @tag story: "US-PSB-PGL-30"
    test "it shows live_view type event log", %{conn: conn} do
      # Given a preview LiveView exposes a greet button
      {:ok, view, _html} = live(conn, "/storybook/event/event_component?tab=playground")

      events_tab_selector = "a[phx-click='lower-tab-navigation'][phx-value-tab='events']"
      refute view |> has_element?(events_tab_selector, "(1)")

      assert [playground_preview_view] = live_children(view)
      # When the developer triggers greet and opens Events
      assert playground_preview_view |> element("button[phx-click='greet']") |> render_click()
      # Then the log count increases and shows a live_view greet event
      assert view |> has_element?(events_tab_selector, "(1)")

      assert view |> element(events_tab_selector) |> render_click()

      event_log = view |> element("#event_logs-0") |> render()

      assert event_log =~ "<code"
      assert event_log =~ ~r|<span class=".*">live_view</span>|
      assert event_log =~ ~r|<span class=".*">event:</span|
      assert event_log =~ ~r|<span class=".*">greet</span>|
    end

    @tag story: "US-PSB-PGL-31"
    test "it shows component type event log from a live component", %{conn: conn} do
      # Given a preview LiveComponent exposes greet_self
      {:ok, view, _html} = live(conn, "/storybook/event/event_live_component?tab=playground")

      events_tab_selector = "a[phx-click='lower-tab-navigation'][phx-value-tab='events']"
      refute view |> has_element?(events_tab_selector, "(1)")

      assert [playground_preview_view] = live_children(view)

      # When the developer triggers that event and opens Events
      assert playground_preview_view
             |> element("button[phx-click='greet_self']")
             |> render_click()

      wait_for_lv(view)
      # Then the log identifies the component event
      assert view |> has_element?(events_tab_selector, "(1)")
      assert view |> element(events_tab_selector) |> render_click()

      event_log =
        view
        |> element("#event_logs-0")
        |> render()

      assert event_log =~ "<code"
      assert event_log =~ ~r|<span class=".*">component</span>|
      assert event_log =~ ~r|<span class=".*">event:</span|
      assert event_log =~ ~r|<span class=".*">greet_self</span>|
    end

    @tag story: "US-PSB-PGL-32"
    test "it shows live_view type event log from a live component", %{conn: conn} do
      # Given a preview LiveComponent exposes an event handled by its parent
      {:ok, view, _html} = live(conn, "/storybook/event/event_live_component?tab=playground")

      events_tab_selector = "a[phx-click='lower-tab-navigation'][phx-value-tab='events']"
      refute view |> has_element?(events_tab_selector, "(1)")

      assert [playground_preview_view] = live_children(view)

      # When the developer triggers that event and opens Events
      assert playground_preview_view
             |> element("button[phx-click='greet_parent']")
             |> render_click()

      # Then the log identifies the LiveView-handled event
      assert view |> has_element?(events_tab_selector, "(1)")

      assert view |> element(events_tab_selector) |> render_click()

      event_log =
        view
        |> element("#event_logs-0")
        |> render()

      assert event_log =~ "<code"
      assert event_log =~ ~r|<span class=".*">live_view</span>|
      assert event_log =~ ~r|<span class=".*">event:</span|
      assert event_log =~ ~r|<span class=".*">greet_parent</span>|
    end
  end

  describe "template component in playground" do
    @tag story: "US-PSB-PGL-33"
    test "component rendering is updated as template buttons are clicked", %{conn: conn} do
      # Given a template story exposes label and status buttons
      {:ok, view, _html} = live(conn, "/storybook/templates/template_component?tab=playground")
      assert [playground_preview_view] = live_children(view)
      playground_element = element(playground_preview_view, "#psb-playground-preview-live")
      assert render(playground_element) =~ "template_component: hello"

      playground_preview_view
      |> element("#set-foo-template-component-single-hello")
      # When the developer uses the authored label and boolean controls
      |> render_click()

      # Then the preview reflects each requested label and status change
      assert render(playground_element) =~ "template_component: foo / status: false"

      playground_preview_view
      |> element("#set-bar-template-component-single-hello")
      |> render_click()

      assert render(playground_element) =~ "template_component: bar / status: false"

      playground_preview_view
      |> element("#toggle-status-template-component-single-hello")
      |> render_click()

      assert render(playground_element) =~ "template_component: bar / status: true"

      playground_preview_view
      |> element("#toggle-status-template-component-single-hello")
      |> render_click()

      assert render(playground_element) =~ "template_component: bar / status: false"

      playground_preview_view
      |> element("#set-status-true-template-component-single-hello")
      |> render_click()

      assert render(playground_element) =~ "template_component: bar / status: true"

      playground_preview_view
      |> element("#set-status-false-template-component-single-hello")
      |> render_click()

      assert render(playground_element) =~ "template_component: bar / status: false"
    end

    @tag story: "US-PSB-PGL-34"
    test "playground form is in sync with variations assigns", %{conn: conn} do
      # Given a template variation exposes authored controls and editable fields
      {:ok, view, _html} = live(conn, "/storybook/templates/template_component?tab=playground")
      assert [playground_preview_view] = live_children(view)
      playground_element = element(playground_preview_view, "#psb-playground-preview-live")

      assert render(playground_element) =~ "template_component: hello"

      playground_preview_view
      |> element("#set-foo-template-component-single-hello")
      # When the developer changes label and status through both controls and the form
      |> render_click()

      # Then the preview and form retain the same current values
      assert render(playground_element) =~ "template_component: foo / status: false"

      form_selector = "#tree_storybook_template_component-playground-form"
      form_label_selector = "#tree_storybook_template_component-playground-form_label"
      form_toggle_selector = "#tree_storybook_template_component-playground-form_status"

      assert get_element_attribute(view, form_label_selector, "value") == "foo"

      view |> form(form_selector, %{playground: %{label: "bar"}}) |> render_change()
      wait_for_preview_lv(view)
      assert render(playground_element) =~ "template_component: bar / status: false"

      playground_preview_view
      |> element("#toggle-status-template-component-single-hello")
      |> render_click()

      assert render(playground_element) =~ "template_component: bar / status: true"

      wait_for_lv(view)
      assert get_element_attribute(view, form_toggle_selector, "value") == "true"
      view |> form(form_selector, %{playground: %{status: true}}) |> render_change()
      wait_for_preview_lv(view)
      assert render(playground_element) =~ "template_component: bar / status: true"
    end

    @tag story: "US-PSB-PGL-35"
    test "playground form is in sync with a group of variations", %{conn: conn} do
      # Given a template group has members with potentially different values
      {:ok, view, _html} =
        live(conn, "/storybook/templates/template_component?tab=playground&variation_id=group")

      assert [playground_preview_view] = live_children(view)
      playground_element = element(playground_preview_view, "#psb-playground-preview-live")

      assert render(playground_element) =~ "template_component: one"
      assert render(playground_element) =~ "template_component: two"

      playground_preview_view
      |> element("#set-foo-template-component-group-one")
      # When the developer changes individual members and then shared form values
      |> render_click()

      # Then the form indicates mixed values and shared updates reach the group
      assert render(playground_element) =~ "template_component: foo / status: false"
      assert render(playground_element) =~ "template_component: two / status: false"

      form_selector = "#tree_storybook_template_component-playground-form"
      form_label_selector = "#tree_storybook_template_component-playground-form_label"
      form_toggle_selector = "#tree_storybook_template_component-playground-form_status"

      assert get_element_attribute(view, form_label_selector, "value") == "[Multiple values]"

      playground_preview_view
      |> element("#set-foo-template-component-group-two")
      |> render_click()

      assert render(playground_element) =~ "template_component: foo / status: false"
      refute render(playground_element) =~ "template_component: bar / status: false"

      view |> form(form_selector, %{playground: %{label: "bar"}}) |> render_change()
      assert render(playground_element) =~ "template_component: bar / status: false"

      playground_preview_view
      |> element("#toggle-status-template-component-group-one")
      |> render_click()

      assert render(playground_element) =~ "template_component: bar / status: true"
      assert render(playground_element) =~ "template_component: bar / status: false"

      wait_for_lv(view)
      assert get_element_attribute(view, form_toggle_selector, "value") == "[Multiple values]"

      playground_preview_view
      |> element("#toggle-status-template-component-group-two")
      |> render_click()

      wait_for_lv(view)
      view |> form(form_selector, %{playground: %{status: "true"}}) |> render_change()

      wait_for_preview_lv(view)
      assert render(playground_element) =~ "template_component: bar / status: true"
      refute render(playground_element) =~ "template_component: bar / status: false"
    end

    @tag story: "US-PSB-PGL-36"
    test "playground with template examples", %{conn: conn} do
      # Given a template example supplies fixed label and status values
      # When the developer opens that example playground
      {:ok, view, _html} =
        live(
          conn,
          "/storybook/templates/template_component?tab=playground&variation_id=template_attributes"
        )

      # Then the preview uses the template values and those form fields are disabled
      assert [playground_preview_view] = live_children(view)
      playground_element = element(playground_preview_view, "#psb-playground-preview-live")

      assert render(playground_element) =~
               "<span>template_component: from_template / status: true</span>"

      form_label_selector = "#tree_storybook_template_component-playground-form_label"
      form_toggle_selector = "#tree_storybook_template_component-playground-form_status"

      assert view
             |> element(form_label_selector)
             |> render()
             |> LazyHTML.from_fragment()
             |> LazyHTML.attribute("disabled") == [""]

      assert view
             |> element(form_toggle_selector)
             |> render()
             |> LazyHTML.from_fragment()
             |> LazyHTML.attribute("disabled") == [""]
    end

    @tag story: "US-PSB-PGL-37"
    test "playground with a variation_group, and an empty template", %{conn: conn} do
      # Given a variation group uses an empty template
      # When the developer opens its playground
      {:ok, view, _html} =
        live(
          conn,
          "/storybook/templates/template_component?tab=playground&variation_id=no_placeholder_group"
        )

      # Then the preview renders the empty template wrapper
      assert [playground_preview_view] = live_children(view)
      playground_element = element(playground_preview_view, "#psb-playground-preview-live")
      assert render(playground_element) =~ "<div></div>"
    end

    @tag story: "US-PSB-PGL-38"
    test "component code is visible", %{conn: conn} do
      # Given a template component playground is open
      {:ok, view, _html} = live(conn, "/storybook/templates/template_component?tab=playground")

      # When the developer selects Code
      view |> element("a", "Code") |> render_click()
      # Then the generated template source includes hello
      assert view |> element("pre") |> render() =~ "hello"
    end

    @tag story: "US-PSB-PGL-39"
    test "component code is visible for a variation_group with a template", %{conn: conn} do
      # Given a variation group has a template
      {:ok, view, _html} =
        live(
          conn,
          "/storybook/templates/template_component?tab=playground&variation_id=group_template"
        )

      # When the developer selects Code
      view |> element("a", "Code") |> render_click()
      # Then the generated source includes the group member value one
      assert view |> element("pre") |> render() =~ "one"
    end

    @tag story: "US-PSB-PGL-40"
    test "component code is visible for a variation_group with a single template", %{conn: conn} do
      # Given a variation group uses a single template
      {:ok, view, _html} =
        live(
          conn,
          "/storybook/templates/template_component?tab=playground&variation_id=group_template_single"
        )

      # When the developer selects Code
      view |> element("a", "Code") |> render_click()
      # Then the generated source includes the member value one
      assert view |> element("pre") |> render() =~ "one"
    end
  end

  describe "component preview crash handling" do
    @tag story: "US-PSB-PGL-41"
    test "an error message is displayed when component crashes", %{conn: conn} do
      # Given the preview component raises for the label raise
      {:ok, view, _html} = live(conn, "/storybook/b_folder/all_types_component?tab=playground")
      wait_for_lv(view)
      Process.flag(:trap_exit, true)

      view
      |> form("#tree_storybook_b_folder_all_types_component-playground-form", %{
        playground: %{label: "raise"}
      })
      # When the developer submits that label under a process-local exit trap
      |> render_change()

      wait_for_lv(view)
      # Then the linked preview exits with the original booooom RuntimeError
      assert_receive {:EXIT, _, {%RuntimeError{message: "booooom!"}, _}}, 200
    end
  end

  defp get_element_attribute(view, selector, attribute) do
    view
    |> element(selector)
    |> render()
    |> LazyHTML.from_fragment()
    |> LazyHTML.attribute(attribute)
    |> Enum.at(0)
  end

  defp wait_for_lv(view) do
    :sys.get_state(view.pid)
  end

  defp wait_for_preview_lv(view) do
    [playground_preview_view] = live_children(view)
    :sys.get_state(playground_preview_view.pid)
  end
end
