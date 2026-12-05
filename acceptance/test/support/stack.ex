defmodule Acceptance.Stack do
  @moduledoc "The acceptance stack as `task acceptance:up` leaves it."

  @root Path.expand("../../..", __DIR__)
  @port 28080

  def cli, do: Path.join(@root, "components/matara-cli/target/release/matara")

  def target, do: "acceptance"

  def up?, do: File.exists?(cli()) and listening?()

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
