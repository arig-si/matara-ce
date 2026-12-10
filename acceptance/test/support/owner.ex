defmodule Acceptance.Owner do
  @moduledoc "The owner of the acceptance stack: who they are and what they sign in with."

  alias Acceptance.Stack

  @enforce_keys [:email, :password, :token]
  defstruct @enforce_keys

  def new do
    %__MODULE__{
      email: "owner@example.com",
      password: secret("owner-password"),
      token: secret("owner-token")
    }
  end

  defp secret(name) do
    [Stack.dir(), "secrets", name] |> Path.join() |> File.read!() |> String.trim()
  end
end
