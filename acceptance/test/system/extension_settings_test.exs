defmodule Acceptance.System.ExtensionSettingsTest do
  use Acceptance.AcceptanceCase, browser: true

  alias Wallaby.Query

  setup :setup_owner

  feature "owner follows an Extension's card on Settings, and what it stored is there",
          %{session: session, owner: owner} do
    %{"data" => entries} = Stack.rest!(:get, "/extensions/com.example.acceptance/storage")
    assert %{"value" => connections} = Enum.find(entries, &(&1["key"] == "connections"))
    assert connections >= 1

    session
    |> visit("/")
    |> click(navbar_log_in_link())
    |> submit_login_form(owner)
    |> assert_has(navbar_link("Work Orders"))
    |> visit("/settings")
    |> assert_has(Query.css("[data-extension='com.example.acceptance']", text: "Stand-in"))
    |> click(Query.link("Open the stand-in page"))
    |> assert_has(Query.css("body", text: "The page of the stand-in Extension"))

    assert current_path(session) == "/ext/com.example.acceptance/page"
  end
end
