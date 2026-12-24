defmodule Acceptance.SetupHelpers do
  @moduledoc "Setup callbacks that put what a test needs in its context."

  alias Acceptance.{Owner, ScriptedAgent, Stack}

  @floors Path.expand("fixtures/floors", __DIR__)

  def setup_owner(_context), do: [owner: Owner.new()]

  def setup_floor_folder_minimal(_context) do
    {folder, name} = copy_floor("minimal", "Minimal", %{})
    [floor_folder: folder, floor_name: name]
  end

  @doc """
  Loads a Floor of the test's own whose Station is run by the stand-in, and gives the test the agent to script.
  `@tag floor: "<fixture>"` picks another fixture than `scripted`.
  """
  def setup_floor_scripted(context) do
    agent = ScriptedAgent.new()
    ExUnit.Callbacks.start_supervised!({ScriptedAgent, agent})

    {folder, name} =
      copy_floor(Map.get(context, :floor, "scripted"), "Scripted", %{
        "SCRIPTED_AGENT" => ScriptedAgent.introduction(agent)
      })

    Stack.run_cli(["floor", "load", folder])
    Stack.grant_floors()
    [floor_folder: folder, floor_name: name, agent: agent]
  end

  defp copy_floor(fixture, floor, replacements) do
    id = 6 |> :crypto.strong_rand_bytes() |> Base.encode16(case: :lower)
    name = "#{floor} #{id}"
    folder = Path.join(System.tmp_dir!(), "acceptance-floor-#{id}")
    File.cp_r!(Path.join(@floors, fixture), folder)
    ExUnit.Callbacks.on_exit(fn -> File.rm_rf!(folder) end)

    replacements = Map.put(replacements, "floor: #{floor}", "floor: #{name}")

    for file <- Path.wildcard(Path.join(folder, "**/*.{yaml,md}")) do
      File.write!(
        file,
        Enum.reduce(replacements, File.read!(file), fn {from, to}, text ->
          String.replace(text, from, to)
        end)
      )
    end

    {folder, name}
  end
end
