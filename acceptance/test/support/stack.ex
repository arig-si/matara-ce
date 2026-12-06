defmodule Acceptance.Stack do
  @moduledoc "The acceptance stack as `task acceptance:up` leaves it."

  alias Acceptance.MataraCli

  @name "acceptance"
  @dir Path.join([System.user_home!(), ".matara", @name])

  def url, do: "http://localhost:28080"

  def dir, do: @dir

  @doc "The image the stack runs a Station Worker on by default."
  def runner_image, do: docker_env()["IMAGE_RUNNER"]

  @doc "The Docker network the stack and its Stations run on."
  def network, do: docker_env()["PROJECT"]

  @doc "Runs the `matara` command against the stack, as its owner, and returns its output."
  def run_cli(args), do: MataraCli.run!(["--target", @name | args])

  def up? do
    File.exists?(MataraCli.path()) and
      match?(
        {:ok, %{"data" => %{"running" => true}}},
        MataraCli.run(~w[docker status --name #{@name}])
      )
  end

  defp docker_env do
    [@dir, "docker.env"]
    |> Path.join()
    |> File.read!()
    |> String.split("\n", trim: true)
    |> Map.new(&(&1 |> String.split("=", parts: 2) |> List.to_tuple()))
  end
end
