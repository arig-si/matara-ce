# Acceptance suite

- [SPEC.md](SPEC.md) holds the suite's goal, requirements and decisions. Read it before changing anything here.
- [PROGRESS.md](PROGRESS.md) holds the sequence of work. Tick a box when its work is done.
- In a browser test, never sleep or poll: wait with `assert_has`, `refute_has` or a query, as [Wallaby's guide on asynchronous code](https://github.com/elixir-wallaby/wallaby#asynchronous-code) explains.

## How to run

In this folder, run `mix test`, against the stack that `task acceptance:up` starts.

The stack is the development stack of `stack/` and `scripts/stack/`, with its settings in `stack.env` and its differences in `stack-overrides.sh`. No model is involved: a Station names the Harness `stand-in`, which dials `Acceptance.StandIn`. The stack has a stand-in Extension of its own (`stand-in-extension/`), which the suite neither starts nor registers. A Floor must be granted to the Workbench Provider after it is loaded (`Acceptance.Stack.grant_floors/0`).
