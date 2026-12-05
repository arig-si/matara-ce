defmodule Acceptance.Matara do
  @moduledoc "The `matara` command built from `components/matara-cli`, run against a saved target with its output read as JSON."

  @path Path.expand("../../../components/matara-cli/target/release/matara", __DIR__)
  @unset Enum.map(~w[MATARA_URL MATARA_TOKEN MATARA_TARGET], &{&1, nil})

  def path, do: @path

  def run(target, args) do
    case System.cmd(@path, ["--target", target, "--output", "json" | args], env: @unset) do
      {output, 0} -> JSON.decode!(output)
      {_, status} -> raise "matara #{Enum.join(args, " ")} exited with status #{status}"
    end
  end
end
