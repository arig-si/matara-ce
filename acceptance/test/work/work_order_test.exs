defmodule Acceptance.Work.WorkOrderTest do
  use Acceptance.AcceptanceCase

  setup :setup_floor_scripted

  @tag :tmp_dir
  test "owner creates a Work Order with a file, the Floor returns a Repository, and the owner accepts it",
       ctx do
    %{floor_name: floor, agent: agent, tmp_dir: folder} = ctx

    script(agent, fn turn ->
      turn
      |> commit_work_item()
      |> download_file("newcomer.txt")
      |> write_file("hello.txt", "Hello")
      |> create_repository("greeting")
      |> push_commit("greeting", ["newcomer.txt", "hello.txt"])
      |> return_result("Hello, done.")
    end)

    %{"id" => id} = create_work_order(floor, "say-hello", inputs: ["newcomer.txt"])

    assert %{"state" => "in_review"} = wait_for_review(id)

    Stack.run_cli(~w[wo download #{id} --out #{folder}])

    assert File.read!(Path.join(folder, "greeting/newcomer.txt")) ==
             "The person who installed Matara is called Quack.\n"

    assert File.read!(Path.join(folder, "greeting/hello.txt")) == "Hello\n"

    assert %{"state" => "accepted"} = Stack.run_cli(~w[wo accept #{id} --yes])
  end
end
