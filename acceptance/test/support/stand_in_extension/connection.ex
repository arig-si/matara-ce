defmodule Acceptance.StandInExtension.Connection do
  @moduledoc "Matara's connection to the stand-in Extension: the Extension protocol, JSON-RPC in text frames."

  @behaviour WebSock

  @impl WebSock
  def init(suite), do: {:ok, suite}

  @impl WebSock
  def handle_in({text, opcode: :text}, suite), do: text |> JSON.decode!() |> handle(suite)

  @impl WebSock
  def handle_info(_, suite), do: {:ok, suite}

  defp handle(%{"method" => "initialize", "id" => id}, suite) do
    send(suite, :stand_in_extension_connected)
    frame(%{id: id, result: %{protocolVersion: 1, hooks: ["workbench/prepare"]}}, suite)
  end

  defp handle(%{"method" => "workbench/prepare", "id" => id, "params" => params}, suite) do
    case params["configuration"] do
      %{"note" => note} ->
        exec = %{
          workbenchId: params["workbenchId"],
          command: ["sh", "-c", ~S(echo "$NOTE" >> notes.txt)],
          env: %{NOTE: note}
        }

        frame(%{id: "exec:" <> JSON.encode!(id), method: "workbench/exec", params: exec}, suite)

      _ ->
        frame(%{id: id, result: %{}}, suite)
    end
  end

  defp handle(%{"id" => "exec:" <> id} = answer, suite) do
    id = JSON.decode!(id)

    case answer do
      %{"result" => %{"exitCode" => 0}} ->
        frame(%{id: id, result: %{}}, suite)

      _ ->
        frame(%{id: id, error: %{code: -32603, message: inspect(answer)}}, suite)
    end
  end

  defp handle(_, suite), do: {:ok, suite}

  defp frame(message, suite) do
    {:push, {:text, message |> Map.put(:jsonrpc, "2.0") |> JSON.encode!()}, suite}
  end
end
