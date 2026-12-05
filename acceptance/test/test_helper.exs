unless Acceptance.Stack.up?() do
  IO.puts(:stderr, "The acceptance stack is not up. Start it with `task acceptance:up`.")
  System.halt(1)
end

ExUnit.start()
