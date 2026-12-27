defmodule Acceptance.ScriptedAgentHelpers do
  @moduledoc "What a test scripts its agent to do: each step calls a work item tool of Matara's MCP server or runs a command in the agent's Workbench, and returns the turn."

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

  def push_commit(turn, name) do
    %{"data" => repositories} = turn |> Turn.call_tool("repositories", %{}) |> JSON.decode!()
    %{"clone_url" => url} = Enum.find(repositories, &(&1["name"] == name))

    Turn.run_command(turn, """
    git clone #{url} #{name}
    cd #{name}
    echo "Hello" > hello.txt
    git add hello.txt
    git -c user.name=Agent -c user.email=agent@example.com commit -m "Say hello"
    git push origin HEAD
    """)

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
