defmodule Acceptance.ScriptedAgentHelpers do
  @moduledoc "What a test scripts its agent to do: each step calls a work item tool of Matara's MCP server and returns the turn."

  alias Acceptance.ScriptedAgent
  alias Acceptance.StandIn.AcpServer.Turn

  defdelegate script(agent, fun), to: ScriptedAgent

  def commit_work_item(turn, understanding \\ "I will do as the request asks.") do
    Turn.call_tool(turn, "commit_work_item", %{understanding: understanding})
    turn
  end

  def return_result(turn, result) do
    Turn.call_tool(turn, "return_result", %{result: result})
    turn
  end
end
