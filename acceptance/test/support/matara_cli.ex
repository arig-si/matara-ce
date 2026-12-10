defmodule Acceptance.MataraCli do
  @moduledoc "The `matara` command that `task acceptance:up` provides for `components/matara-cli`, with its output read as JSON."

  @path Path.expand("../../../.local/bin/matara", __DIR__)
  @unset Enum.map(~w[MATARA_URL MATARA_TOKEN MATARA_TARGET], &{&1, nil})

  def path, do: @path

  @doc "Runs the command and returns its output, raising when it fails."
  def run!(args) do
    case System.cmd(@path, json(args), env: @unset) do
      {output, 0} -> JSON.decode!(output)
      {_, status} -> raise "matara #{Enum.join(args, " ")} exited with status #{status}"
    end
  end

  @doc "Runs the command without printing anything, returning `{:ok, output}` or `{:error, reason}`."
  def run(args) do
    case System.cmd(@path, json(args), env: @unset, stderr_to_stdout: true) do
      {output, 0} -> JSON.decode(output)
      {output, _} -> {:error, output}
    end
  end

  defp json(args), do: ["--output", "json" | args]
end
