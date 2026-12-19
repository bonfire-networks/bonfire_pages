defmodule Bonfire.Pages.PageSEOTest do
  use ExUnit.Case, async: true

  # bucketed into the backend CI leg, as the extension has no case template of its own (bare `ExUnit.Case` skips the tag a template applies)
  @moduletag :backend

  alias Bonfire.Data.Social.PostContent

  setup do
    id = Needle.UID.generate()

    # the real struct rather than a map, so that reading a field the schema doesn't have fails here
    post_content = %PostContent{id: id, name: "About us", html_body: "<p>Who we are</p>"}

    {:ok, page: Map.merge(%Bonfire.Pages.Page{id: id}, %{post_content: post_content})}
  end

  test "the page title is used as the site title", %{page: page} do
    assert %{title: "About us"} = SEO.Site.Build.build(page, nil)
  end

  test "the page title is used as the link preview title", %{page: page} do
    assert %{title: "About us"} = SEO.OpenGraph.Build.build(page, nil)
  end
end
