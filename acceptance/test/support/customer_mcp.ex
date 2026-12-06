defmodule Acceptance.CustomerMcp do
  @moduledoc """
  Matara's customer MCP server, called as the owner. A test has one session, opened by its first call and closed when
  the test ends.
  """

  alias Acceptance.{Owner, Stack}
  alias Anubis.MCP.Response

  @protocol "2025-11-25"

  @doc "Calls a tool as the owner and returns its result. Raises, failing the test, when the tool reports an error."
  def call(%Owner{} = owner, tool, arguments) do
    case Anubis.Client.call_tool(client(owner), tool, arguments) do
      {:ok, %Response{is_error: false, result: result}} -> result |> text() |> JSON.decode!()
      {:ok, %Response{result: result}} -> raise "#{tool} failed: #{text(result)}"
      {:error, error} -> raise "#{tool} failed: #{inspect(error)}"
    end
  end

  defp text(%{"content" => content}), do: Enum.map_join(content, "\n", & &1["text"])

  defp client(owner) do
    with nil <- Process.get(__MODULE__) do
      name = :"acceptance_customer_mcp_#{System.unique_integer([:positive])}"

      ExUnit.Callbacks.start_supervised!(
        {Anubis.Client,
         name: name,
         transport:
           {:streamable_http,
            base_url: Stack.url(), headers: %{"authorization" => "Bearer #{owner.token}"}},
         client_info: %{"name" => "acceptance", "version" => "1"},
         capabilities: %{},
         protocol_version: @protocol}
      )

      :ok = Anubis.Client.await_ready(name)
      Process.put(__MODULE__, name)
      name
    end
  end
end
