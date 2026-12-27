defmodule Acceptance.StandIn.AcpServer.Connection do
  @moduledoc """
  One agent's ACP version 2 connection: JSON-RPC in text frames.

  It answers Matara as an agent would, runs each prompt as a turn of the session's scripted agent, and
  carries the turn's own requests (Matara's MCP tools) to Matara and their answers back.
  """

  @behaviour WebSock

  alias Acceptance.ScriptedAgent
  alias Acceptance.StandIn.AcpServer.Turn

  @protocol_version 2

  @impl true
  def init(%{notes: notes, workbench: workbench}) do
    {:ok, %{next_id: 1, pending: %{}, sessions: %{}, notes: notes, workbench: workbench}}
  end

  @impl true
  def handle_in({text, opcode: :text}, state), do: text |> JSON.decode!() |> handle(state)

  @impl true
  def handle_info({:request, from, ref, method, params}, state) do
    id = state.next_id
    state = %{state | next_id: id + 1, pending: Map.put(state.pending, id, {from, ref})}
    push(%{id: id, method: method, params: params}, state)
  end

  def handle_info({:push, message}, state), do: push(message, state)

  def handle_info(_, state), do: {:ok, state}

  defp handle(
         %{"method" => "initialize", "id" => id, "params" => %{"protocolVersion" => requested}},
         state
       )
       when requested >= @protocol_version do
    push(
      %{
        id: id,
        result: %{
          protocolVersion: @protocol_version,
          capabilities: %{session: %{mcp: %{acp: %{}}, systemPrompt: %{}}},
          info: %{name: "acceptance-stand-in", version: "0"}
        }
      },
      state
    )
  end

  defp handle(
         %{"method" => "initialize", "id" => id, "params" => %{"protocolVersion" => requested}},
         state
       ) do
    error = %{
      code: -32022,
      message: "Unsupported protocol version",
      data: %{requested: requested, supported: [@protocol_version]}
    }

    push(%{id: id, error: error}, state)
  end

  defp handle(%{"method" => "session/new", "id" => id, "params" => params}, state) do
    case ScriptedAgent.named_in(system_prompt(params)) do
      nil ->
        push(
          %{
            id: id,
            error: %{code: -32602, message: "The Station's prompt names no scripted agent"}
          },
          state
        )

      agent_id ->
        session_id = "session-#{System.unique_integer([:positive])}"
        session = %{agent_id: agent_id, server_id: matara_server(params)}

        push(
          %{id: id, result: %{sessionId: session_id}},
          put_in(state.sessions[session_id], session)
        )
    end
  end

  defp handle(
         %{
           "method" => "session/prompt",
           "id" => id,
           "params" => %{"sessionId" => session_id, "prompt" => prompt}
         },
         state
       ) do
    %{agent_id: agent_id, server_id: server_id} = state.sessions[session_id]

    turn = %Turn{
      connection: self(),
      session_id: session_id,
      server_id: server_id,
      notes: state.notes,
      workbench: state.workbench
    }

    message_id = "message-#{System.unique_integer([:positive])}"
    Turn.start(turn, agent_id)

    push(
      [
        %{id: id, result: %{messageId: message_id}},
        Turn.update(turn, %{
          sessionUpdate: "user_message",
          messageId: message_id,
          content: prompt
        }),
        Turn.update(turn, %{sessionUpdate: "state_update", state: "running"})
      ],
      state
    )
  end

  defp handle(%{"method" => method, "id" => id}, state) do
    push(
      %{id: id, error: %{code: -32601, message: "The stand-in does not know #{method}"}},
      state
    )
  end

  defp handle(%{"method" => _}, state), do: {:ok, state}

  defp handle(%{"id" => id} = response, state) do
    case Map.pop(state.pending, id) do
      {nil, _} ->
        {:ok, state}

      {{from, ref}, pending} ->
        send(from, {ref, response})
        {:ok, %{state | pending: pending}}
    end
  end

  defp push(messages, state) do
    frames =
      for message <- List.wrap(messages) do
        {:text, message |> Map.put(:jsonrpc, "2.0") |> JSON.encode!()}
      end

    {:push, frames, state}
  end

  defp system_prompt(params) do
    params
    |> get_in(["systemPrompt", "content"])
    |> List.wrap()
    |> Enum.map_join("\n", & &1["text"])
  end

  defp matara_server(params) do
    Enum.find_value(params["mcpServers"] || [], &(&1["name"] == "matara" && &1["serverId"]))
  end
end
