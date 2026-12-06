defmodule Acceptance.Work.AskTest do
  use Acceptance.AcceptanceCase

  setup [:setup_owner, :setup_floor_scripted]

  test "a Station asks the owner a question and gets the answer", ctx do
    %{floor_name: floor, agent: agent, owner: owner} = ctx

    script(agent, [
      fn turn -> turn |> commit_work_item() |> ask("Who should I greet?") end,
      fn turn -> turn |> return_result(inbox(turn)) end
    ])

    %{"id" => id} = create_work_order(floor, "say-hello")

    assert %{"ask_id" => ask_id, "text" => "Who should I greet?"} = wait_for_ask(owner, id)

    assert %{"state" => "answered"} =
             CustomerMcp.call(owner, "answer", %{ask_id: ask_id, answer: "Neer"})

    assert %{"kind" => "review", "text" => result} = wait_for_review(id)
    assert result =~ "Neer"
  end
end
