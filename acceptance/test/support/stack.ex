defmodule Acceptance.Stack do
  @moduledoc "The acceptance stack as `task acceptance:up` leaves it."

  alias Acceptance.MataraCli

  @name "acceptance"
  @dir Path.join([System.user_home!(), ".matara", @name])

  def url, do: "http://localhost:28080"

  def dir, do: @dir

  @doc "Runs the `matara` command against the stack, as its owner, and returns its output."
  def run_cli(args), do: MataraCli.run!(["--target", @name | args])

  def up? do
    File.exists?(MataraCli.path()) and
      match?(
        {:ok, %{"data" => %{"running" => true}}},
        MataraCli.run(~w[docker status --name #{@name}])
      )
  end
end
