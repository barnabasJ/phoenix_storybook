defmodule PhoenixStorybook.Rendering.MarkdownRendererTest do
  use ExUnit.Case, async: true

  alias PhoenixStorybook.Rendering.MarkdownRenderer

  describe "markdown_to_html/1" do
    @tag story: "US-PSB-MD-01"
    test "renders basic markdown to HTML" do
      markdown = "This is **bold** and *italic* text."
      result = MarkdownRenderer.markdown_to_html(markdown)

      assert result =~ "<strong>bold</strong>"
      assert result =~ "<em>italic</em>"
    end

    @tag story: "US-PSB-MD-02"
    test "renders code blocks with syntax highlighting" do
      markdown = """
      Here's some Elixir code:

      ```elixir
      def hello_world do
        "Hello, World!"
      end
      ```
      """

      result = MarkdownRenderer.markdown_to_html(markdown)

      assert result =~ ~r/<pre.*psb highlight.*\/pre>/s
      assert result =~ ~s[<span class="kd">def</span>]
    end

    @tag story: "US-PSB-MD-03"
    test "renders explicit heex fences with HEEx highlighting" do
      markdown = """
      ```heex
      <div>{@label}</div>
      ```
      """

      result = MarkdownRenderer.markdown_to_html(markdown)

      assert result =~ ~s[<span class="nt">div</span>]
      assert result =~ ~s[<span class="na">@label</span>]
    end

    @tag story: "US-PSB-MD-04"
    test "guesses Elixir for unlabeled non-tag code fences" do
      markdown = """
      ```
      x = 1 + 1
      ```
      """

      result = MarkdownRenderer.markdown_to_html(markdown)

      assert result =~ ~r/<pre.*psb highlight.*\/pre>/s
      assert result =~ ~s[<span class="n">x</span>]
    end

    @tag story: "US-PSB-MD-05"
    test "guesses HEEx for unlabeled tag-like code fences" do
      markdown = """
      ```
      <div>{@label}</div>
      ```
      """

      result = MarkdownRenderer.markdown_to_html(markdown)

      assert result =~ ~r/<pre.*psb highlight.*\/pre>/s
      assert result =~ ~s[<span class="nt">div</span>]
      assert result =~ ~s[<span class="na">@label</span>]
      assert result =~ ">{</span>"
      assert result =~ ">}</span>"
    end

    @tag story: "US-PSB-MD-06"
    test "falls back to unknown syntax highlighting for unsupported fenced languages" do
      markdown = """
      ```ruby
      puts "hello"
      ```
      """

      result = MarkdownRenderer.markdown_to_html(markdown)

      assert result =~ ~r/<pre.*psb highlight.*\/pre>/s
      assert result =~ "puts \"hello\""
      refute result =~ ~s[class="lumis"]
    end

    @tag story: "US-PSB-MD-07"
    test "supports raw HTML code blocks with non-prefixed classes" do
      markdown = ~s[<pre><code class="elixir">IO.puts(&quot;hello&quot;)</code></pre>]

      result = MarkdownRenderer.markdown_to_html(markdown)

      assert result =~ ~r/<pre.*psb highlight.*\/pre>/s
      assert result =~ ~s[<span class="nc">IO</span>]
      assert result =~ ~s[<span class="n">puts</span>]
      assert result =~ ~s[&quot;hello&quot;]
    end

    @tag story: "US-PSB-MD-08"
    test "supports raw HTML code blocks without a class by guessing the language" do
      markdown = ~s[<pre><code>&lt;div&gt;{@label}&lt;/div&gt;</code></pre>]

      result = MarkdownRenderer.markdown_to_html(markdown)

      assert result =~ ~s[<span class="nt">div</span>]
      assert result =~ ~s[<span class="na">@label</span>]
    end

    @tag story: "US-PSB-MD-09"
    test "trims fenced code blocks before guessing the language" do
      markdown = """
      ```

          <div>{@label}</div>
      ```
      """

      result = MarkdownRenderer.markdown_to_html(markdown)

      assert result =~ ~s[<span class="nt">div</span>]
      assert result =~ ~s[<span class="na">@label</span>]
    end

    @tag story: "US-PSB-MD-10"
    test "decodes brace entities in unsupported fenced languages before rendering" do
      markdown = """
      ```ruby
      map = %&lbrace;title: "Tom &amp; Jerry"&rbrace;
      ```
      """

      result = MarkdownRenderer.markdown_to_html(markdown)

      assert result =~ ~s|map = %{title: "Tom &amp; Jerry"}|
      refute result =~ "&lbrace;"
      refute result =~ "&rbrace;"
    end

    @tag story: "US-PSB-MD-11"
    test "quoted Markdown destinations do not create HTML event attributes" do
      # Given the reported Earmark attribute-forgery input in a link and an image.
      for markdown <- [
            ~S|[click](http://example.com/?a=x" onerror="alert(1))|,
            ~S|![click](http://example.com/?a=x" onerror="alert(1))|
          ] do
        # When Storybook renders authored Markdown through its public renderer.
        result = MarkdownRenderer.markdown_to_html(markdown)
        document = LazyHTML.from_fragment(result)

        # Then the payload cannot introduce an executable event attribute.
        assert result =~ "click"

        assert document
               |> LazyHTML.query("[onerror], [onmouseover], [onclick]")
               |> LazyHTML.to_tree() == []
      end

      control =
        MarkdownRenderer.markdown_to_html(~s|[normal](https://example.com/docs "A normal title")|)

      document = LazyHTML.from_fragment(control)

      assert document |> LazyHTML.query("a") |> LazyHTML.attribute("href") == [
               "https://example.com/docs"
             ]

      assert document |> LazyHTML.query("a") |> LazyHTML.attribute("title") == ["A normal title"]
    end

    @tag story: "US-PSB-MD-12"
    test "preserves inline HTML for compatibility" do
      markdown = ~s[Before <span class="demo">inline</span> after.]

      result = MarkdownRenderer.markdown_to_html(markdown)

      assert result =~ ~s[<span class="demo">inline</span>]
    end
  end
end
