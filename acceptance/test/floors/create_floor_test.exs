defmodule Acceptance.Floors.CreateFloorTest do
  use Acceptance.AcceptanceCase

  setup :setup_floor_folder_minimal

  test "owner loads a folder and gets a new Floor whose first Revision is its default", ctx do
    %{floor_folder: folder, floor_name: name} = ctx

    assert %{"floor" => ^name, "floor_created" => true, "default" => true} =
             Stack.run_cli(~w[floor load #{folder}])
  end
end
