defmodule Acceptance.System.OwnerSignInTest do
  use Acceptance.AcceptanceCase, browser: true

  setup :setup_owner

  feature "owner signs in and lands on the Floors page", %{session: session, owner: owner} do
    session
    |> visit("/")
    |> click(navbar_log_in_link())
    |> submit_login_form(owner)
    |> assert_path("/floors")
  end
end
