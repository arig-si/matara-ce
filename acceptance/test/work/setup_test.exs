defmodule Acceptance.Work.SetupTest do
  use Acceptance.AcceptanceCase

  setup :setup_floor_scripted

  # Matara can take until its next resync, 30 s, to take up a Work Item whose Blocker was cleared.
  @resume_timeout 45_000

  @tag floor: "setup_script"
  test "the agent finds the file the Station's setup script left", ctx do
    assert returned_notes(ctx) == "written by the setup script"
  end

  @tag floor: "prepared"
  test "an Extension prepares the Workbench before the Station's setup script runs", ctx do
    assert returned_notes(ctx) ==
             "prepared by the stand-in Extension\nwritten by the setup script"
  end

  @tag floor: "failing_setup"
  test "a failing setup script blocks the Work Item, and clearing the Blocker runs Setup again",
       %{floor_name: floor} do
    %{"id" => id} = create_work_order(floor, "say-hello")

    assert %{"trouble" => [%{"what" => what}], "items" => [%{"id" => item}]} =
             wait_for_blocker(id)

    assert what =~
             "setup_failed (Setup failed at the Station's setup script: ripgrep is not available)"

    assert [first] = clear_blockers(item)
    wait_for_blocker(id, timeout: @resume_timeout)
    assert [second] = clear_blockers(item)
    assert second != first
  end

  defp returned_notes(%{floor_name: floor, agent: agent}) do
    test = self()

    script(agent, fn turn ->
      send(test, {:notes, notes(turn)})
      turn |> commit_work_item() |> return_result("Hello, done.")
    end)

    %{"id" => id} = create_work_order(floor, "say-hello")
    wait_for_review(id)

    assert_received {:notes, notes}
    String.trim(notes)
  end
end
