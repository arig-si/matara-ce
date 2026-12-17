defmodule Acceptance.StandIn do
  @moduledoc """
  A stand-in for the agent a Station runs: an ACP server over WebSocket, in the suite's own process.

  `start!/0` starts it and builds a runner image whose Stations dial it with the `remote-acp` harness. A scripted Floor runs
  its Stations on that image. The stand-in hands each turn to the `Acceptance.ScriptedAgent` the Station's prompt names.
  """

  alias Acceptance.Stack
  alias Acceptance.StandIn.AcpServer.Endpoint

  @image "matara-acceptance/scripted-runner"

  def image, do: @image

  def registry, do: Acceptance.StandIn.Agents

  @doc "Starts the stand-in, builds the image, and removes the image when the suite is done."
  def start! do
    secret = 24 |> :crypto.strong_rand_bytes() |> Base.url_encode64(padding: false)
    {:ok, _} = Registry.start_link(keys: :unique, name: registry())

    {:ok, server} =
      Bandit.start_link(plug: {Endpoint, secret}, ip: {0, 0, 0, 0}, port: 0, startup_log: false)

    {:ok, {_, port}} = ThousandIsland.listener_info(server)
    build_image!("ws://#{host_seen_from_stations()}:#{port}/acp", secret)
    ExUnit.after_suite(fn _ -> System.cmd("docker", ["image", "rm", "--force", @image]) end)
  end

  defp build_image!(url, secret) do
    dir = Path.join(System.tmp_dir!(), "acceptance-scripted-runner")
    File.mkdir_p!(dir)

    File.write!(Path.join(dir, "Dockerfile"), """
    FROM #{Stack.runner_image()}
    ENV MATARUNNER_REMOTE_ACP_URL=#{url} MATARUNNER_REMOTE_ACP_SECRET=#{secret}
    ENV MATARUNNER_TURN_RETRIES=0
    """)

    case System.cmd("docker", ["build", "--quiet", "--tag", @image, dir], stderr_to_stdout: true) do
      {_, 0} -> File.rm_rf!(dir)
      {output, _} -> raise "could not build #{@image}:\n#{output}"
    end
  end

  defp host_seen_from_stations do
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
