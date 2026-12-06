defmodule Acceptance.WorkOrderHelpers do
  @moduledoc "What the owner does with Work Orders through the CLI."

  import ExUnit.Assertions, only: [flunk: 1]
  alias Acceptance.{CustomerMcp, Stack}

  @work_orders Path.expand("fixtures/work_orders", __DIR__)
  @ended ~w[accepted cancelled]
  @timeout 45_000
  @interval 500

  @doc "Creates a Work Order on the Floor from `test/support/fixtures/work_orders/<name>.md`."
  def create_work_order(floor, name) do
    file = Path.join(@work_orders, "#{name}.md")
    Stack.run_cli(["wo", "create", file, "--floor", floor, "--yes", "--detach"])
  end

  @doc """
  Waits until the Floor returns the Work Order and returns the review it waits for. Fails the test when the Work Order
  ends or gets into trouble first, or when a turn of the test's scripted agent fails.
  """
  def wait_for_review(id) do
    wait_for_review(id, System.monotonic_time(:millisecond) + @timeout)
  end

  defp wait_for_review(id, deadline) do
    shown = Stack.run_cli(~w[wo show #{id}])

    cond do
      review = Enum.find(shown["needs_you"], &(&1["kind"] == "review")) ->
        review

      shown["state"] in @ended ->
        flunk("Work Order #{id} ended #{shown["state"]} before the Floor returned it")

      shown["trouble"] != [] ->
        flunk("Work Order #{id} got into trouble: #{inspect(shown["trouble"])}")

      System.monotonic_time(:millisecond) > deadline ->
        flunk(
          "The Floor did not return Work Order #{id} within #{@timeout} ms; it is #{shown["status"]}"
        )

      true ->
        receive do
          {:scripted_agent_failed, failure} ->
            flunk("A turn of the scripted agent failed:\n#{failure}")
        after
          @interval -> wait_for_review(id, deadline)
        end
    end
  end

  def wait_for_ask(owner, id) do
    wait_for_ask(owner, id, System.monotonic_time(:millisecond) + @timeout)
  end

  defp wait_for_ask(owner, id, deadline) do
    shown = CustomerMcp.call(owner, "get_work_order", %{work_order_id: id})
    %{"asks" => %{"data" => asks}, "root" => root} = shown["needs_you"]
    trouble = shown["trouble"]["data"]

    cond do
      asks != [] ->
        hd(asks)

      match?(%{"kind" => "review"}, root) ->
        flunk("The Floor returned Work Order #{id} before it asked anything")

      trouble != [] ->
        flunk("Work Order #{id} got into trouble: #{inspect(trouble)}")

      System.monotonic_time(:millisecond) > deadline ->
        flunk("The Floor did not ask about Work Order #{id} within #{@timeout} ms")

      true ->
        receive do
          {:scripted_agent_failed, failure} ->
            flunk("A turn of the scripted agent failed:\n#{failure}")
        after
          @interval -> wait_for_ask(owner, id, deadline)
        end
    end
  end

  def wait_for_approval_request(owner, id) do
    wait_for_approval_request(owner, id, System.monotonic_time(:millisecond) + @timeout)
  end

  defp wait_for_approval_request(owner, id, deadline) do
    shown = CustomerMcp.call(owner, "get_work_order", %{work_order_id: id})
    %{"approval_requests" => %{"data" => approvals}, "root" => root} = shown["needs_you"]
    trouble = shown["trouble"]["data"]

    cond do
      approvals != [] ->
        hd(approvals)

      match?(%{"kind" => "review"}, root) ->
        flunk("The Floor returned Work Order #{id} before it asked for approval")

      trouble != [] ->
        flunk("Work Order #{id} got into trouble: #{inspect(trouble)}")

      System.monotonic_time(:millisecond) > deadline ->
        flunk("The Floor did not ask for approval on Work Order #{id} within #{@timeout} ms")

      true ->
        receive do
          {:scripted_agent_failed, failure} ->
            flunk("A turn of the scripted agent failed:\n#{failure}")
        after
          @interval -> wait_for_approval_request(owner, id, deadline)
        end
    end
  end
end
