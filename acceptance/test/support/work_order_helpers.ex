defmodule Acceptance.WorkOrderHelpers do
  @moduledoc "What the owner does with Work Orders through the CLI."

  import ExUnit.Assertions, only: [flunk: 1]
  alias Acceptance.Stack

  @work_orders Path.expand("fixtures/work_orders", __DIR__)
  @ended ~w[accepted cancelled]
  @timeout 20_000
  @interval 500

  @doc """
  Creates a Work Order on the Floor from `test/support/fixtures/work_orders/<name>.md`, with the files in `inputs:`
  attached.
  """
  def create_work_order(floor, name, opts \\ []) do
    file = Path.join(@work_orders, "#{name}.md")
    inputs = opts |> Keyword.get(:inputs, []) |> Enum.flat_map(&["--input", &1])
    Stack.run_cli(["wo", "create", file, "--floor", floor, "--yes", "--detach"] ++ inputs)
  end

  @doc """
  Waits until the Floor returns the Work Order and returns what `wo show` reports. Fails the test when the Work Order
  ends or gets into trouble first, or when a turn of the test's scripted agent fails.
  """
  def wait_for_review(id, opts \\ []) do
    wait(opts, fn timeout ->
      shown = Stack.run_cli(~w[wo show #{id}])

      cond do
        shown["state"] == "in_review" ->
          {:done, shown}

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
  Clears the open Blockers of a Work Item, which resumes its work, and returns their ids.

  Through the REST API: `matara wo retry` answers 409 for the Blockers of a Station that an LLM runs.
  """
  def clear_blockers(item) do
    %{"data" => %{"blockers" => blockers}} = Stack.rest!(:get, "/items/#{item}")

    for %{"id" => blocker, "cleared_at" => nil} <- blockers do
      Stack.rest!(:post, "/items/#{item}/blockers/#{blocker}/clear", %{})
      blocker
    end
  end

  @doc """
  Waits until the Work Order is blocked and returns it as `matara wo show` reports it. Turns of the scripted agent may
  fail meanwhile. Fails the test when the Floor returns the Work Order, or it ends, first.
  """
  def wait_for_blocker(id, opts \\ []) do
    shown = wait_for_trouble(id, opts)
    forget_failed_turns()
    shown
  end

  defp wait_for_trouble(id, opts) do
    wait([agent_may_fail: true] ++ opts, fn timeout ->
      shown = Stack.run_cli(~w[wo show #{id}])

      cond do
        Enum.any?(shown["trouble"], &String.starts_with?(&1["what"], "blocked: ")) ->
          {:done, shown}

        shown["state"] == "in_review" or shown["state"] in @ended ->
          {:fail, "Work Order #{id} was never blocked; it is #{shown["status"]}"}

        true ->
          {:pending,
           "Work Order #{id} was not blocked within #{timeout} ms; it is #{shown["status"]}"}
      end
    end)
  end

  defp forget_failed_turns do
    receive do
      {:scripted_agent_failed, _} -> forget_failed_turns()
    after
      0 -> :ok
    end
  end

  defp wait(opts, read) do
    timeout = Keyword.get(opts, :timeout, @timeout)
    fail_on_turn? = not Keyword.get(opts, :agent_may_fail, false)
    wait(read, timeout, System.monotonic_time(:millisecond) + timeout, fail_on_turn?)
  end

  defp wait(read, timeout, deadline, fail_on_turn?) do
    case read.(timeout) do
      {:done, result} ->
        result

      {:fail, message} ->
        flunk(message)

      {:pending, timeout_message} ->
        if System.monotonic_time(:millisecond) > deadline, do: flunk(timeout_message)

        receive do
          {:scripted_agent_failed, failure} when fail_on_turn? ->
            flunk("A turn of the scripted agent failed:\n#{failure}")
        after
          @interval -> wait(read, timeout, deadline, fail_on_turn?)
        end
    end
  end
end
