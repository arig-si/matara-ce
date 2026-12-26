defmodule Acceptance.ScriptedAgentHelpers do
  @moduledoc "What a test scripts its agent to do: each step calls a work item tool of Matara's MCP server and returns the turn."

  alias Acceptance.ScriptedAgent
  alias Acceptance.StandIn.AcpServer.Turn

  defdelegate script(agent, script), to: ScriptedAgent

  def commit_work_item(turn, understanding \\ "I will do as the request asks.") do
    Turn.call_tool(turn, "commit_work_item", %{understanding: understanding})
    turn
  end

  def create_repository(turn, name) do
    Turn.call_tool(turn, "create_repository", %{name: name, deliverable: true})
    turn
  end

  def return_result(turn, result) do
    Turn.call_tool(turn, "return_result", %{result: result})
    turn
  end

  def ask(turn, text) do
    Turn.call_tool(turn, "ask", %{text: text})
    turn
  end

  def request_approval(turn, title) do
    Turn.request_permission(turn, title, [
      %{optionId: "allow_once", name: "Allow once", kind: "allow_once"},
      %{optionId: "reject_once", name: "Reject", kind: "reject_once"}
    ])
  end

  @doc "What the file `notes.txt` in the agent's folder held when the agent started."
  def notes(turn), do: turn.notes

  def inbox(turn), do: Turn.call_tool(turn, "inbox", %{})
end
