defmodule Acceptance.BrowserHelpers do
  @moduledoc "Checks on what the browser shows, for any page."

  import ExUnit.Assertions
  import Wallaby.Browser, only: [current_path: 1]

  @wait_ms 3_000

  @doc "Returns the session once it is at the path, failing when it is not there within a few seconds."
  def assert_path(session, path), do: wait_for_path(session, path, deadline())

  defp wait_for_path(session, path, deadline) do
    cond do
      current_path(session) == path ->
        session

      System.monotonic_time(:millisecond) > deadline ->
        flunk("expected the browser to be at #{path}, it is at #{current_path(session)}")

      true ->
        Process.sleep(50)
        wait_for_path(session, path, deadline)
    end
  end

  defp deadline, do: System.monotonic_time(:millisecond) + @wait_ms
end
