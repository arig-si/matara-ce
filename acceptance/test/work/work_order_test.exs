defmodule Acceptance.Work.WorkOrderTest do
  use Acceptance.AcceptanceCase

  setup :setup_floor_scripted

  test "owner creates a Work Order with a file, the Floor returns a result, and the owner accepts it",
       ctx do
    %{floor_name: floor, agent: agent} = ctx

    script(agent, fn turn ->
      turn
      |> commit_work_item()
      |> create_repository("greeting")
      |> return_result("Hello, done.")
    end)

    %{"id" => id} = create_work_order(floor, "say-hello", inputs: ["newcomer.txt"])

    assert %{"state" => "in_review"} = wait_for_review(id)
    assert %{"state" => "accepted"} = Stack.run_cli(~w[wo accept #{id} --yes])
  end
end
