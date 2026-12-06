defmodule Acceptance.WebLoginHelpers do
  @moduledoc "What a person does to sign in to the web application."

  import Wallaby.Browser
  alias Wallaby.Query

  def navbar_log_in_link, do: Query.css("header .site-sign-in", text: "Log in")

  def navbar_link(text), do: Query.css("header a", text: text)

  def submit_login_form(session, owner) do
    find(session, Query.css("#login_form_password"), fn form ->
      form
      |> fill_in(Query.text_field("Email"), with: owner.email)
      |> fill_in(Query.text_field("Password"), with: owner.password)
      |> click(Query.button("Log in only this time"))
    end)
  end
end
