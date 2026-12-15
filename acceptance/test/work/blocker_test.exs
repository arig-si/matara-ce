defmodule Acceptance.Work.BlockerTest do
  use Acceptance.AcceptanceCase

  setup :setup_floor_scripted

  test "a Station's agent gives up, and the owner retries the blocked Work Item", ctx do
    %{floor_name: floor, agent: agent} = ctx

    script(agent, fn _turn -> raise "the agent cannot go on" end)

    %{"id" => id} = create_work_order(floor, "say-hello")

    assert %{"needs_you" => needs_you, "trouble" => [_], "items" => [%{"id" => item}]} =
             wait_for_blocker(id)

    assert [%{"kind" => "blocker", "command" => command}] = needs_you
    assert command == "matara wo retry #{item}"

    script(agent, fn turn ->
      turn |> commit_work_item() |> return_result("Hello, done.")
    end)

    Stack.run_cli(~w[wo retry #{item}])

    assert %{"kind" => "review", "text" => "Hello, done."} = wait_for_review(id)
  end
end
