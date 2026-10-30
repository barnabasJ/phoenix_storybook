defmodule PhoenixStorybook.Rendering.TemplateAttributeSpacingTest do
  @moduledoc """
  Architecture: [Authored placeholder attributes](../../../../../documentation/architecture/testing/visual-snapshot-tests.md#storybook-authored-placeholder-attributes).

  Actual authored placeholder attributes retain separation and inspection values.

  Story: [US-PSB-REN-01](../../../documentation/user/component-developer/component-rendering/US-PSB-REN-01-separate-authored-placeholder-attributes.md).
  """
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias PhoenixStorybook.Rendering.{ComponentRenderer, RenderingContext}
  alias PhoenixStorybook.Story.PlaygroundPreviewLive
  alias PhoenixStorybook.TreeStorybook

  @tag story: "US-PSB-REN-01"
  test "multiple authored placeholder attributes render without diagnostics and retain playground inspection" do
    assert {:ok, story} = TreeStorybook.load_story("/templates/template_component")
    variation = Enum.find(story.variations(), &(&1.id == :template_attributes))
    assert variation
    topic = "template-spacing-#{System.pid()}-#{System.unique_integer([:positive])}"
    assert :ok = Phoenix.PubSub.subscribe(PhoenixStorybook.PubSub, topic)

    options = [
      [],
      [playground_topic: topic, imports: [{PlaygroundPreviewLive, psb_inspect: 4}]]
    ]

    for rendering_options <- options do
      context = RenderingContext.build(TreeStorybook, story, variation, %{}, rendering_options)

      {html, diagnostics} =
        Code.with_diagnostics([log: true], fn ->
          context |> ComponentRenderer.render() |> rendered_to_string()
        end)

      assert html == "<span>template_component: from_template / status: true</span>"
      assert diagnostics == []
    end

    assert_receive {:new_template_attributes,
                    %{{:single, :template_attributes} => %{label: "from_template"}}}

    assert_receive {:new_template_attributes,
                    %{{:single, :template_attributes} => %{status: true}}}
  end
end
