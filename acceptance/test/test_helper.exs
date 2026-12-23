unless Acceptance.Stack.up?() do
  IO.puts(:stderr, "The acceptance stack is not up. Start it with `task acceptance:up`.")
  System.halt(1)
end

Acceptance.Chrome.configure!()
Application.put_env(:wallaby, :base_url, Acceptance.Stack.url())
Application.put_env(:wallaby, :js_logger, nil)
Application.put_env(:wallaby, :screenshot_on_failure, true)
{:ok, _} = Application.ensure_all_started(:wallaby)

{:ok, _} = Finch.start_link(name: Anubis.Finch)
Logger.configure(level: :warning)
Acceptance.StandIn.start!()
Acceptance.StandInExtension.start!()
ExUnit.start()
