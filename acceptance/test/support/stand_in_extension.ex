defmodule Acceptance.StandInExtension do
  @moduledoc """
  A stand-in for an Extension, in the suite's own process, since the GitHub Extension cannot mint a token without GitHub.

  `start!/0` registers it on the acceptance stack and deletes the registration when the suite is done. For a Station that
  declares `extensions.com.example.acceptance.note`, its `workbench/prepare` adds the note to `notes.txt` in the Workbench.
  """

  @behaviour Plug

  import Plug.Conn
  alias Acceptance.Stack
  alias Acceptance.StandInExtension.Connection

  @path "/extensions/com.example.acceptance"

  @doc "Starts it, registers it, and returns once Matara has connected to it."
  def start! do
    {:ok, server} =
      Bandit.start_link(plug: {__MODULE__, self()}, ip: {0, 0, 0, 0}, port: 0, startup_log: false)

    {:ok, {_, port}} = ThousandIsland.listener_info(server)
    url = "ws://#{Stack.host_seen_from_containers()}:#{port}/matara"

    %{"data" => %{"key" => key}} = Stack.rest!(:put, @path, %{websocket_url: url})
    :persistent_term.put(__MODULE__, key)
    ExUnit.after_suite(fn _ -> Stack.rest!(:delete, @path) end)

    receive do
      :stand_in_extension_connected -> :ok
    after
      40_000 -> raise "Matara did not connect to the stand-in Extension at #{url}"
    end
  end

  @impl Plug
  def init(suite), do: suite

  @impl Plug
  def call(conn, suite) do
    if get_req_header(conn, "authorization") == [
         "Bearer " <> :persistent_term.get(__MODULE__, "")
       ] do
      conn
      |> WebSockAdapter.upgrade(Connection, suite, timeout: :infinity)
      |> halt()
    else
      send_resp(conn, 401, "")
    end
  end
end
