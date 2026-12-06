defmodule Acceptance.System.OwnerSignInTest do
  use Acceptance.AcceptanceCase, browser: true

  setup :setup_owner

  feature "owner signs in and sees their Work Orders and Floors", %{
    session: session,
    owner: owner
  } do
    session
    |> visit("/")
    |> click(navbar_log_in_link())
    |> submit_login_form(owner)
    |> assert_has(navbar_link("Work Orders"))
    |> assert_has(navbar_link("Floors"))
    |> assert_has(navbar_link("Nothing like this"))
  end
end
