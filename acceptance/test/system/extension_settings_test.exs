defmodule Acceptance.System.ExtensionSettingsTest do
  use Acceptance.AcceptanceCase, async: false, browser: true

  alias Wallaby.Query

  @extension "/extensions/com.example.acceptance"

  setup :setup_owner

  feature "owner follows an Extension's card on Settings, and what it stored survives a reconnect",
          %{session: session, owner: owner} do
    connections = wait_for_connections(1)
    Stack.rest!(:patch, @extension, %{enabled: false})
    Stack.rest!(:patch, @extension, %{enabled: true})
    wait_for_connections(connections + 1)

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

  defp wait_for_connections(least, tries \\ 100) do
    %{"data" => entries} = Stack.rest!(:get, @extension <> "/storage")

    case Enum.find(entries, &(&1["key"] == "connections")) do
      %{"value" => connections} when connections >= least ->
        connections

      _other when tries > 0 ->
        Process.sleep(100)
        wait_for_connections(least, tries - 1)
    end
  end
end
