defmodule Acceptance.Work.BlockerTest do
  use Acceptance.AcceptanceCase

  setup :setup_floor_scripted

  test "a Station's agent gives up, and the owner retries the blocked Work Item", ctx do
    %{floor_name: floor, agent: agent} = ctx

    script(agent, fn _turn -> raise "the agent cannot go on" end)

    %{"id" => id} = create_work_order(floor, "say-hello")

    assert %{"trouble" => [%{"what" => what}], "items" => [%{"id" => item}]} =
             wait_for_blocker(id, timeout: 40_000)

    assert what =~ "its agent gave up (The agent failed 4 Turns in a row"

    script(agent, fn turn ->
      turn |> commit_work_item() |> return_result("Hello, done.")
    end)

    assert [_] = clear_blockers(item)

    assert %{"state" => "in_review"} = wait_for_review(id, timeout: 45_000)
  end
end
