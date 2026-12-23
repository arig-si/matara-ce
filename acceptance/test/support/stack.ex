defmodule Acceptance.Stack do
  @moduledoc "The acceptance stack as `task acceptance:up` leaves it."

  alias Acceptance.MataraCli

  @root Path.expand("../../..", __DIR__)
  @settings_file Path.join(@root, "acceptance/stack.env")
  @external_resource @settings_file
  @settings @settings_file
            |> File.read!()
            |> String.split("\n", trim: true)
            |> Map.new(&(&1 |> String.split("=", parts: 2) |> List.to_tuple()))

  @name Map.fetch!(@settings, "MATARA_ENV_NAME")
  @url "http://localhost:#{Map.fetch!(@settings, "MATARA_PORT")}"

  def url, do: @url

  def dir, do: Path.join([System.user_home!(), ".matara", @name])

  @doc "The Docker network the stack's Workbenches join."
  def network, do: "#{@name}-workbenches"

  @doc "The name under which the stack's containers reach this machine."
  def host_seen_from_containers do
    case :os.type() do
      {:unix, :linux} ->
        format = "{{(index .IPAM.Config 0).Gateway}}"

        {gateway, 0} =
          System.cmd("docker", ["network", "inspect", network(), "--format", format])

        String.trim(gateway)

      _ ->
        "host.docker.internal"
    end
  end

  @doc "The folder whose files the Workbench Provider reads as its Harnesses' `env_file`."
  def harness_env_dir, do: Path.join([dir(), "secrets", "harnesses"])

  @doc "Runs the `matara` command against the stack, as its owner, and returns its output."
  def run_cli(args), do: MataraCli.run!(args, env())

  @doc "Calls the stack's REST API as its owner, for what the `matara` command cannot do, and returns the answer."
  def rest!(method, path, body \\ nil) do
    headers = [
      {"authorization", "Bearer " <> owner_token()},
      {"content-type", "application/json"}
    ]

    request = Finch.build(method, "#{@url}/rest/v1#{path}", headers, body && JSON.encode!(body))
    %{status: 200, body: answer} = Finch.request!(request, Anubis.Finch)
    JSON.decode!(answer)
  end

  @doc "Grants every Floor to the stack's Workbench Provider, as `task floors:grant` does."
  def grant_floors do
    :global.trans({__MODULE__, self()}, fn ->
      script = Path.join(@root, "scripts/stack/grant.sh")

      case System.cmd(script, [], env: [{"STACK_SETTINGS", @settings_file}]) do
        {_, 0} -> :ok
        {_, status} -> raise "#{script} exited with status #{status}"
      end
    end)
  end

  def up? do
    File.exists?(MataraCli.path()) and File.exists?(token_file()) and
      match?({:ok, _}, MataraCli.run(~w[wo list], env()))
  end

  @doc "The access token of the stack's owner."
  def owner_token, do: token_file() |> File.read!() |> String.trim()

  defp token_file, do: Path.join([dir(), "secrets", "owner-token"])

  defp env, do: [{"MATARA_URL", url()}, {"MATARA_TOKEN", owner_token()}]
end
