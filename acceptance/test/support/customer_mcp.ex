defmodule Acceptance.CustomerMcp do
  @moduledoc "Matara's customer MCP server, called as a Person with their token."

  alias Acceptance.{Owner, Stack}

  @protocol "2025-11-25"

  @doc "Calls a tool as the owner and returns its result. Raises, failing the test, when the tool reports an error."
  def call(%Owner{token: token}, tool, arguments) do
    session = open_session(token)
    result = rpc(token, session, "tools/call", %{name: tool, arguments: arguments})
    text = Enum.map_join(result["content"], "\n", & &1["text"])
    if result["isError"], do: raise("#{tool} failed: #{text}")
    JSON.decode!(text)
  end

  defp open_session(token) do
    params = %{
      protocolVersion: @protocol,
      capabilities: %{},
      clientInfo: %{name: "acceptance", version: "1"}
    }

    {headers, _} = post(token, nil, "initialize", params, 1)
    {~c"mcp-session-id", session} = List.keyfind!(headers, ~c"mcp-session-id", 0)
    post(token, List.to_string(session), "notifications/initialized", %{}, nil)
    List.to_string(session)
  end

  defp rpc(token, session, method, params) do
    {_, body} = post(token, session, method, params, 1)
    %{"result" => result} = JSON.decode!(body)
    result
  end

  defp post(token, session, method, params, id) do
    message = %{jsonrpc: "2.0", method: method, params: params}
    message = if id, do: Map.put(message, :id, id), else: message

    headers =
      [{~c"authorization", ~c"Bearer #{token}"}, {~c"accept", ~c"application/json"}] ++
        if(session,
          do: [{~c"mcp-session-id", ~c"#{session}"}, {~c"mcp-protocol-version", ~c"#{@protocol}"}],
          else: []
        )

    request = {~c"#{Stack.url()}/mcp", headers, ~c"application/json", JSON.encode!(message)}

    case :httpc.request(:post, request, [], body_format: :binary) do
      {:ok, {{_, status, _}, response_headers, body}} when status in [200, 202] ->
        {response_headers, body}

      {:ok, {{_, status, _}, _, body}} ->
        raise "#{method} returned HTTP #{status}: #{body}"

      {:error, reason} ->
        raise "#{method} failed: #{inspect(reason)}"
    end
  end
end
