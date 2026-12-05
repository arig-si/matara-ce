defmodule Acceptance.Stack do
  @moduledoc "The acceptance stack as `task acceptance:up` leaves it."

  alias Acceptance.Matara

  @port 28080

  def target, do: "acceptance"

  def up?, do: File.exists?(Matara.path()) and listening?()

  defp listening? do
    case :gen_tcp.connect(~c"localhost", @port, [], 2_000) do
      {:ok, socket} ->
        :gen_tcp.close(socket)
        true

      {:error, _} ->
        false
    end
  end
end
