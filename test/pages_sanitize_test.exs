defmodule Bonfire.Pages.SanitizeTest do
  @moduledoc "The body of a page or a section is stored sanitized, keeping the layout classes its author writes (`sanitise: :page`, which `Pages.create/1` and `Sections.upsert/1` pass)."
  use ExUnit.Case, async: true
  use Bonfire.Common.Repo

  import Bonfire.Me.Fake

  # bucketed into the backend CI leg, as the extension has no case template of its own (bare `ExUnit.Case` skips the tag a template applies)
  @moduletag :backend

  @body "<div class=\"grid gap-4 md:grid-cols-[1fr_2fr]\"><p onclick=\"x()\">hi</p><script>x()</script></div>"

  setup tags do
    Bonfire.Common.Test.Interactive.setup_test_repo(tags)

    {:ok, user: fake_user!()}
  end

  defp stored_body(post) do
    post
    |> repo().maybe_preload(:post_content)
    |> Map.get(:post_content)
    |> Map.get(:html_body)
  end

  test "a body stored with `sanitise: :page` keeps its layout classes, without script or event handlers",
       %{user: user} do
    assert {:ok, post} =
             Bonfire.Posts.publish(
               current_user: user,
               post_attrs: %{post_content: %{html_body: @body}},
               boundary: "public",
               sanitise: :page
             )

    html_body = stored_body(post)

    # the positive first, so a body that was not stored cannot pass the refutes below
    assert html_body =~ ~s|<div class="grid gap-4 md:grid-cols-[1fr_2fr]">|
    assert html_body =~ "<p>hi</p>"
    refute html_body =~ "<script"
    refute html_body =~ "onclick"
  end

  test "the same body without it loses the classes (the control)", %{user: user} do
    assert {:ok, post} =
             Bonfire.Posts.publish(
               current_user: user,
               post_attrs: %{post_content: %{html_body: @body}},
               boundary: "public"
             )

    html_body = stored_body(post)

    assert html_body =~ "hi"
    refute html_body =~ "grid"
    refute html_body =~ "<script"
  end
end
