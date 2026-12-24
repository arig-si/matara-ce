defmodule Acceptance.StandIn do
  @moduledoc """
  A stand-in for the agent a Station runs: an ACP server over WebSocket, in the suite's own process.

  `start!/0` starts it and tells the acceptance stack's `stand-in` Harness where to dial it. The stand-in hands each turn
  to the `Acceptance.ScriptedAgent` the Station's prompt names.
  """

  alias Acceptance.Stack
  alias Acceptance.StandIn.AcpServer.Endpoint

  def registry, do: Acceptance.StandIn.Agents

  @doc "Starts the stand-in, writes the Harness's `env_file`, and removes the file when the suite is done."
  def start! do
    secret = 24 |> :crypto.strong_rand_bytes() |> Base.url_encode64(padding: false)
    {:ok, _} = Registry.start_link(keys: :unique, name: registry())

    {:ok, server} =
      Bandit.start_link(plug: {Endpoint, secret}, ip: {0, 0, 0, 0}, port: 0, startup_log: false)

    {:ok, {_, port}} = ThousandIsland.listener_info(server)
    write_env_file!("ws://#{host_seen_from_workbenches()}:#{port}/acp", secret)
    ExUnit.after_suite(fn _ -> File.rm(env_file()) end)
  end

  defp env_file, do: Path.join(Stack.harness_env_dir(), "stand-in.env")

  defp write_env_file!(url, secret) do
    File.touch!(env_file())
    File.chmod!(env_file(), 0o600)
    File.write!(env_file(), "STAND_IN_URL=#{url}\nSTAND_IN_SECRET=#{secret}\n")
  end

  defp host_seen_from_workbenches do
    case :os.type() do
      {:unix, :linux} ->
        format = "{{(index .IPAM.Config 0).Gateway}}"

        {gateway, 0} =
          System.cmd("docker", ["network", "inspect", Stack.network(), "--format", format])

        String.trim(gateway)

      _ ->
        "host.docker.internal"
    end
  end
end
