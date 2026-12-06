defmodule Acceptance.StandIn.Endpoint do
  @moduledoc "Lets a Station that knows the secret open an ACP connection at `/acp`."

  @behaviour Plug
  import Plug.Conn

  @impl true
  def init(secret), do: secret

  @impl true
  def call(%{request_path: "/acp"} = conn, secret) do
    if get_req_header(conn, "authorization") == ["Bearer " <> secret] do
      conn
      |> WebSockAdapter.upgrade(Acceptance.StandIn.Connection, nil, timeout: :infinity)
      |> halt()
    else
      send_resp(conn, 401, "")
    end
  end

  def call(conn, _secret), do: send_resp(conn, 404, "")
end
