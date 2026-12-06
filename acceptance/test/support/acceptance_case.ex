defmodule Acceptance.AcceptanceCase do
  @moduledoc "The case every acceptance test uses; `browser: true` adds a browser session and its helpers."

  defmacro __using__(opts) do
    async = Keyword.get(opts, :async, true)
    browser = Keyword.get(opts, :browser, false)

    quote do
      use ExUnit.Case, async: unquote(async)

      alias Acceptance.{Owner, Stack}
      import Acceptance.SetupHelpers

      if unquote(browser) do
        use Wallaby.Feature
        import Acceptance.BrowserHelpers
        import Acceptance.WebLoginHelpers
      end
    end
  end
end
