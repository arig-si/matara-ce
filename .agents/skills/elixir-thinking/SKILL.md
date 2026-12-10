---
name: elixir-thinking
description: How to think in Elixir, Phoenix, OTP and Ecto. Use when designing, writing, testing or reviewing Elixir code.
---

# Elixir thinking

Read the asset for the work at hand:

- [assets/elixir.md](assets/elixir.md): functions, modules, data structures, pattern matching, control flow, error handling, protocols, behaviours, whether a process is needed, testing, and verifying a change
- [assets/phoenix.md](assets/phoenix.md): LiveView lifecycle and data loading, components, forms, routes, controllers, Plug, channels and PubSub
- [assets/otp.md](assets/otp.md): processes, GenServer, Supervisor, Task, Registry, ETS and supervision
- [assets/ecto.md](assets/ecto.md): schemas, changesets, queries, preloads, transactions, migrations and data access

## Dependencies: usage rules and documentation

Many packages ship usage rules for agents: `deps/<package>/usage-rules.md` and `deps/<package>/usage-rules/`.

- Read a dependency's usage rules in `deps/` before using it. Don't copy them into the project: `mix usage_rules.sync` is not used.
- Read the documentation of a module or function at the version in `deps/`, offline: `mix run --no-start -e 'require IEx.Helpers; IEx.Helpers.h(Oban.Job.new/2)'`.
- Search a dependency's documentation, guides included, at the version in `mix.lock` with `mix usage_rules.search_docs "<query>" -p <package> --output json`. The JSON carries each hit's full text; the default output is full of colour codes. It needs the `usage_rules` dev dependency and the network.
