defmodule Acceptance.AcceptanceCase do
  @moduledoc "The case every acceptance test uses; `browser: true` adds a browser session and its helpers."

  defmacro __using__(opts) do
    quote do
      use ExUnit.Case, async: unquote(Keyword.get(opts, :async, true))

      alias Acceptance.{CustomerMcp, Owner, Stack}
      import Acceptance.SetupHelpers
      import Acceptance.WorkOrderHelpers
      import Acceptance.ScriptedAgentHelpers
    end
    |> then(&if(opts[:browser], do: [&1, browser()], else: &1))
  end

  defp browser do
    quote do
      use Wallaby.Feature
      import Acceptance.WebLoginHelpers
    end
  end
end
