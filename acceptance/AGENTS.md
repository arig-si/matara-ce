# Acceptance suite

- [SPEC.md](SPEC.md) holds the suite's goal, requirements and decisions. Read it before changing anything here.
- [PROGRESS.md](PROGRESS.md) holds the sequence of work. Tick a box when its work is done.
- In a browser test, never sleep or poll: wait with `assert_has`, `refute_has` or a query, as [Wallaby's guide on asynchronous code](https://github.com/elixir-wallaby/wallaby#asynchronous-code) explains.

## How to run

In this folder, run `mix test`.
