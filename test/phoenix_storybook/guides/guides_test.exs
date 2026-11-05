defmodule PhoenixStorybook.Guides.GuidesTest do
  use ExUnit.Case, async: true

  defmodule Guides do
    use PhoenixStorybook.Guides.Macros
  end

  @tag story: "US-PSB-MD-20"
  test "components guide" do
    guide = Guides.markup("components.md")
    assert guide =~ "<h1>Component stories</h1>"
  end

  @tag story: "US-PSB-MD-21"
  test "sandboxing guide" do
    guide = Guides.markup("sandboxing.md")
    assert guide =~ "<h1>Sandboxing components</h1>"
  end

  @tag story: "US-PSB-MD-22"
  test "icons guide" do
    guide = Guides.markup("icons.md")
    assert guide =~ "<h1>Custom Icons</h1>"
  end

  @tag story: "US-PSB-MD-23"
  test "code blocks in guides are syntax-highlighted via MarkdownRenderer" do
    guide = Guides.markup("components.md")
    assert guide =~ ~r/<pre.*psb highlight.*\/pre>/s
  end
end
