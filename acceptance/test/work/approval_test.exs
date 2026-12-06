defmodule Acceptance.Work.ApprovalTest do
  use Acceptance.AcceptanceCase

  setup [:setup_owner, :setup_floor_scripted]

  test "a Station asks for the owner's approval and goes on once it is allowed", ctx do
    %{floor_name: floor, agent: agent, owner: owner} = ctx

    script(agent, fn turn ->
      turn = commit_work_item(turn)
      choice = request_approval(turn, "Send the greeting")
      return_result(turn, "The owner chose #{choice}.")
    end)

    %{"id" => id} = create_work_order(floor, "say-hello")

    assert %{"approval_request_id" => approval_id, "title" => "Send the greeting"} =
             wait_for_approval_request(owner, id)

    Stack.run_cli(~w[wo answer-approval #{approval_id} allow_once])

    assert %{"kind" => "review", "text" => "The owner chose allow_once."} = wait_for_review(id)
  end
end
