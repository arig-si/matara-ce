defmodule Acceptance.Owner do
  @moduledoc "The owner of the acceptance stack: who they are and what they sign in with."

  alias Acceptance.Stack

  @enforce_keys [:email, :password]
  defstruct [:email, :password]

  def new do
    password = [Stack.dir(), "secrets", "owner-password"] |> Path.join() |> File.read!()
    %__MODULE__{email: "owner@example.com", password: String.trim(password)}
  end
end
