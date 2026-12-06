defmodule Acceptance.AcceptanceCase do
  @moduledoc "The case every acceptance test uses; `browser: true` adds a browser session and its helpers."

  defmacro __using__(opts) do
    quote do
      use ExUnit.Case, async: unquote(Keyword.get(opts, :async, true))

      alias Acceptance.{Owner, Stack}
      import Acceptance.SetupHelpers
    end
    |> then(&if(opts[:browser], do: [&1, browser()], else: &1))
  end

  defp browser do
    quote do
      use Wallaby.Feature
      import Acceptance.BrowserHelpers
      import Acceptance.WebLoginHelpers
    end
  end
end
