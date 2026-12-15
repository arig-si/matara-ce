defmodule Acceptance.WorkOrderHelpers do
  @moduledoc "What the owner does with Work Orders through the CLI."

  import ExUnit.Assertions, only: [flunk: 1]
  alias Acceptance.{CustomerMcp, Stack}

  @work_orders Path.expand("fixtures/work_orders", __DIR__)
  @ended ~w[accepted cancelled]
  @timeout 20_000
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
  def wait_for_review(id, opts \\ []) do
    wait(opts, fn timeout ->
      shown = Stack.run_cli(~w[wo show #{id}])

      cond do
        review = Enum.find(shown["needs_you"], &(&1["kind"] == "review")) ->
          {:done, review}

        shown["state"] in @ended ->
          {:fail, "Work Order #{id} ended #{shown["state"]} before the Floor returned it"}

        shown["trouble"] != [] ->
          {:fail, "Work Order #{id} got into trouble: #{inspect(shown["trouble"])}"}

        true ->
          {:pending,
           "The Floor did not return Work Order #{id} within #{timeout} ms; it is #{shown["status"]}"}
      end
    end)
  end

  @doc """
  Waits until a turn of the test's scripted agent fails and the Work Order is blocked, and returns it as `matara wo show`
  reports it. Fails the test when the Floor returns the Work Order, or it ends, first.
  """
  def wait_for_blocker(id, opts \\ []) do
    timeout = Keyword.get(opts, :timeout, @timeout)

    receive do
      {:scripted_agent_failed, _} -> :ok
    after
      timeout -> flunk("No turn of the scripted agent failed within #{timeout} ms")
    end

    wait(opts, fn timeout ->
      shown = Stack.run_cli(~w[wo show #{id}])
      kinds = Enum.map(shown["needs_you"], & &1["kind"])

      cond do
        "blocker" in kinds ->
          {:done, shown}

        "review" in kinds or shown["state"] in @ended ->
          {:fail, "Work Order #{id} was never blocked; it is #{shown["status"]}"}

        true ->
          {:pending,
           "Work Order #{id} was not blocked within #{timeout} ms; it is #{shown["status"]}"}
      end
    end)
  end

  def wait_for_ask(owner, id, opts \\ []) do
    wait(opts, fn timeout ->
      shown = CustomerMcp.call(owner, "get_work_order", %{work_order_id: id})
      %{"asks" => %{"data" => asks}, "root" => root} = shown["needs_you"]
      trouble = shown["trouble"]["data"]

      cond do
        asks != [] ->
          {:done, hd(asks)}

        match?(%{"kind" => "review"}, root) ->
          {:fail, "The Floor returned Work Order #{id} before it asked anything"}

        trouble != [] ->
          {:fail, "Work Order #{id} got into trouble: #{inspect(trouble)}"}

        true ->
          {:pending, "The Floor did not ask about Work Order #{id} within #{timeout} ms"}
      end
    end)
  end

  def wait_for_approval_request(owner, id, opts \\ []) do
    wait(opts, fn timeout ->
      shown = CustomerMcp.call(owner, "get_work_order", %{work_order_id: id})
      %{"approval_requests" => %{"data" => approvals}, "root" => root} = shown["needs_you"]
      trouble = shown["trouble"]["data"]

      cond do
        approvals != [] ->
          {:done, hd(approvals)}

        match?(%{"kind" => "review"}, root) ->
          {:fail, "The Floor returned Work Order #{id} before it asked for approval"}

        trouble != [] ->
          {:fail, "Work Order #{id} got into trouble: #{inspect(trouble)}"}

        true ->
          {:pending,
           "The Floor did not ask for approval on Work Order #{id} within #{timeout} ms"}
      end
    end)
  end

  defp wait(opts, read) do
    timeout = Keyword.get(opts, :timeout, @timeout)
    wait(read, timeout, System.monotonic_time(:millisecond) + timeout)
  end

  defp wait(read, timeout, deadline) do
    case read.(timeout) do
      {:done, result} ->
        result

      {:fail, message} ->
        flunk(message)

      {:pending, timeout_message} ->
        if System.monotonic_time(:millisecond) > deadline, do: flunk(timeout_message)

        receive do
          {:scripted_agent_failed, failure} ->
            flunk("A turn of the scripted agent failed:\n#{failure}")
        after
          @interval -> wait(read, timeout, deadline)
        end
    end
  end
end
