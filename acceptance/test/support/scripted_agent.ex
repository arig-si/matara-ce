defmodule Acceptance.ScriptedAgent do
  @moduledoc """
  The agent that runs a test's Station in place of a model. The test scripts what it does on each turn.

  It lives as long as the test. The Station's prompt names it, so the stand-in knows whose script a turn runs. When a
  turn fails, the test process gets `{:scripted_agent_failed, failure}`.
  """

  @enforce_keys [:id, :test]
  defstruct @enforce_keys

  def new do
    %__MODULE__{id: 6 |> :crypto.strong_rand_bytes() |> Base.encode16(case: :lower), test: self()}
  end

  def child_spec(agent) do
    %{
      id: {__MODULE__, agent.id},
      start: {Agent, :start_link, [fn -> %{agent: agent, script: nil} end, [name: via(agent.id)]]}
    }
  end

  @doc "The words a Station's prompt uses to name the agent."
  def introduction(agent), do: "You are scripted agent #{agent.id}."

  @doc "The id of the agent a system prompt names, or nil."
  def named_in(text) do
    case Regex.run(~r/scripted agent ([0-9a-f]+)/, text) do
      [_, id] -> id
      nil -> nil
    end
  end

  @doc "Sets the function the agent runs on each turn. It gets an `Acceptance.StandIn.AcpServer.Turn` and returns it."
  def script(agent, fun), do: Agent.update(via(agent.id), &%{&1 | script: fun})

  @doc "Runs the agent's script for one turn, and tells the test when it fails."
  def run_turn(id, turn) do
    %{agent: agent, script: script} = Agent.get(via(id), & &1)

    try do
      if script == nil, do: raise("scripted agent #{id} has no script")
      script.(turn)
      :ok
    catch
      kind, reason ->
        failure = Exception.format(kind, reason, __STACKTRACE__)
        send(agent.test, {:scripted_agent_failed, failure})
        {:error, failure}
    end
  end

  defp via(id), do: {:via, Registry, {Acceptance.StandIn.registry(), id}}
end
