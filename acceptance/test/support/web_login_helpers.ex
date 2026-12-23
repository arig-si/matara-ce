defmodule Acceptance.WebLoginHelpers do
  @moduledoc "What a person does to sign in to the web application."

  import Wallaby.Browser
  alias Wallaby.Query

  def navbar_log_in_link, do: navbar_css("a[href='/users/log-in']", text: "Log in")

  def navbar_link(text), do: navbar_css("a", text: text)

  @doc "The dot the top bar shows while Extensions are not healthy."
  def extension_fault_dot, do: Query.css("button[aria-label='Extensions are not healthy']")

  def submit_login_form(session, owner) do
    session
    |> assert_has(Query.css("#login_form_password fieldset:not([disabled])"))
    |> find(Query.css("#login_form_password"), fn form ->
      form
      |> fill_in(Query.text_field("Email"), with: owner.email)
      |> fill_in(Query.text_field("Password"), with: owner.password)
      |> click(Query.button("Log in only this time"))
    end)
  end

  defp navbar_css(selector, opts),
    do: Query.css("nav[aria-label='Main navigation'] #{selector}", opts)
end
