defmodule Acceptance.SetupHelpers do
  @moduledoc "Setup callbacks that put what a test needs in its context."

  alias Acceptance.Owner

  @floors Path.expand("../fixtures/floors", __DIR__)

  def setup_owner(_context), do: [owner: Owner.new()]

  def setup_floor_folder_minimal(_context) do
    id = 6 |> :crypto.strong_rand_bytes() |> Base.encode16(case: :lower)
    name = "Minimal #{id}"
    folder = Path.join(System.tmp_dir!(), "acceptance-floor-#{id}")

    File.cp_r!(Path.join(@floors, "minimal"), folder)
    yaml = Path.join(folder, "floor.yaml")
    File.write!(yaml, yaml |> File.read!() |> String.replace("floor: Minimal", "floor: #{name}"))
    ExUnit.Callbacks.on_exit(fn -> File.rm_rf!(folder) end)

    [floor_folder: folder, floor_name: name]
  end
end
