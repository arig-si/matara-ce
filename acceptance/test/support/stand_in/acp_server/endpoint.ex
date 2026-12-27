defmodule Acceptance.StandIn.AcpServer.Endpoint do
  @moduledoc "Lets a Harness that knows the secret open an ACP connection at `/acp`."

  @behaviour Plug
  import Plug.Conn
  alias Acceptance.StandIn.AcpServer.Connection

  @impl true
  def init(secret), do: secret

  @impl true
  def call(%{request_path: "/acp"} = conn, secret) do
    if get_req_header(conn, "authorization") == ["Bearer " <> secret] do
      conn
      |> WebSockAdapter.upgrade(Connection, %{notes: notes(conn), workbench: workbench(conn)},
        timeout: :infinity
      )
      |> halt()
    else
      send_resp(conn, 401, "")
    end
  end

  def call(conn, _secret), do: send_resp(conn, 404, "")

  defp workbench(conn), do: conn |> get_req_header("x-stand-in-workbench") |> Enum.join()

  defp notes(conn) do
    conn |> get_req_header("x-stand-in-notes") |> Enum.join() |> Base.decode64!()
  end
end
