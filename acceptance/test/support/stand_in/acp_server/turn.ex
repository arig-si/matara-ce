defmodule Acceptance.StandIn.AcpServer.Turn do
  @moduledoc "One turn of a scripted agent. Its script calls Matara's work item tools and runs commands in its Workbench through it."

  @enforce_keys [:connection, :session_id, :server_id, :notes, :workbench]
  defstruct @enforce_keys

  @answer_timeout 30_000
  @mcp_meta %{
    "io.modelcontextprotocol/protocolVersion" => "2026-07-28",
    "io.modelcontextprotocol/clientCapabilities" => %{}
  }

  @doc "Runs the agent's script for this turn in a process of its own, then ends the prompt."
  def start(turn, agent_id, prompt_id) do
    Task.start(fn ->
      response =
        case Acceptance.ScriptedAgent.run_turn(agent_id, turn) do
          :ok -> %{id: prompt_id, result: %{stopReason: "end_turn"}}
          {:error, failure} -> %{id: prompt_id, error: %{code: -32603, message: failure}}
        end

      send(turn.connection, {:push, response})
    end)
  end

  @doc "Calls a tool of Matara's MCP server and returns its text, raising when the tool reports an error."
  def call_tool(turn, name, arguments) do
    %{"content" => content} =
      result = mcp(turn, "tools/call", %{name: name, arguments: arguments})

    text = Enum.map_join(content, "\n", & &1["text"])
    if result["isError"], do: raise("#{name} failed: #{text}")
    text
  end

  @doc "Asks Matara for permission to run a tool and returns the id of the option the owner chose."
  def request_permission(turn, title, options) do
    result =
      request(turn, "session/request_permission", %{
        sessionId: turn.session_id,
        toolCall: %{toolCallId: "tool-#{System.unique_integer([:positive])}", title: title},
        options: options
      })

    case result do
      %{"outcome" => %{"outcome" => "selected", "optionId" => option_id}} ->
        option_id

      %{"outcome" => %{"outcome" => outcome}} ->
        raise "the owner did not choose an option: #{outcome}"
    end
  end

  def run_command(turn, command) do
    case System.cmd("docker", ["exec", turn.workbench, "sh", "-ec", command],
           stderr_to_stdout: true
         ) do
      {output, 0} -> output
      {output, status} -> raise "the command exited with status #{status}: #{output}"
    end
  end

  defp mcp(turn, method, params) do
    request_id = "request-#{System.unique_integer([:positive])}"
    params = Map.put(params, :_meta, @mcp_meta)
    message = %{serverId: turn.server_id, requestId: request_id, method: method, params: params}

    case request(turn, "mcp/message", message) do
      %{"result" => result} -> result
      %{"error" => error} -> raise "#{method} failed: #{inspect(error)}"
    end
  end

  defp request(turn, method, params) do
    ref = make_ref()
    send(turn.connection, {:request, self(), ref, method, params})

    receive do
      {^ref, %{"result" => result}} -> result
      {^ref, %{"error" => error}} -> raise "#{method} failed: #{inspect(error)}"
    after
      @answer_timeout -> raise "no answer to #{method} in #{@answer_timeout} ms"
    end
  end
end
