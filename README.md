# Matara Community Edition

> **Looking to install and use Matara?** Go to **[arig-si.github.io](https://arig-si.github.io)** for the install, the quickstart and the guides.

This repository is the development environment for Matara Community Edition. It brings Matara's open components together in one checkout and holds the example Floors.

Status: early preview. Expect breaking changes.

## Set up

You need git and [Task](https://taskfile.dev). The repository's `mise.toml` pins Task, and the Erlang and Elixir that the [acceptance suite](#acceptance-suite) needs, so `mise install` gets them for you.

```sh
git clone https://github.com/arig-si/matara-ce
cd matara-ce
task setup
```

`task setup` clones each component listed in [`components.yaml`](components.yaml) into `components/<name>`. The `components/` folder is ignored by this repository, so every checkout has its own clones.

| Command | What it does |
|---|---|
| `task setup` | Sets up the development environment and clones the missing components |
| `task components` | Clones the missing components only |
| `task fetch` | Fetches every component and fast-forwards the ones on a clean `main` |
| `task update` | Updates the local Matara in Docker to the code checked out under `components/` |
| `task acceptance` | Runs the [acceptance suite](#acceptance-suite) |

`task update` needs a stack started by `matara docker up` and the `matara` command. It builds the images from your checkouts, including uncommitted changes, backs up the database to `~/.matara/docker/backups/` and restarts the stack on those images. It stops each runner still on an older version, interrupting any turn in progress. Its volumes are kept, and Matara starts it again when its Work Item needs it. A later plain `matara docker up` puts the stack back on the release images.

## Acceptance suite

[`acceptance/`](acceptance) holds the tests of the components working together, written in Elixir with ExUnit. It is new: it has no real tests yet.

```sh
mise install
task acceptance
```

Arguments after `--` go to `mix test`, with paths relative to `acceptance/`:

```sh
task acceptance -- test/acceptance_test.exs
task acceptance -- test/acceptance_test.exs:4
task acceptance -- --only some_tag
```

## Components

| Component | Description |
|---|---|
| [matara](https://github.com/arig-si/matara) | The coordination engine, web screens and APIs: Work Orders, Floors, Stations and their history. |
| [matarunner](https://github.com/arig-si/matarunner) | Runs one Work Item as a Station Worker, driving the agent harness and reporting progress, usage and transcripts. |
| [matara-cli](https://github.com/arig-si/matara-cli) | The `matara` command: starts a local Matara with Docker or connects to an existing one to load Floors and work with Work Orders. |
| [matara-docker](https://github.com/arig-si/matara-docker) | Runs a Floor's Stations as Docker containers on one machine. |
| [matara-ext-github](https://github.com/arig-si/matara-ext-github) | The GitHub Extension: gives Stations short-lived GitHub tokens for the repositories their Floor declares. |

Each component's README says how to build and test it.

## Making a change

- Change a component in `components/<name>`. Branch off `main` before you change anything.
- Commit with `git commit -s` (see [Sign your commits](CONTRIBUTING.md#sign-your-commits-dco)), push your branch to the component's repository and open a pull request there.
- Changes to this repository itself (the Taskfile, scripts, example Floors, this README) are pull requests here.

[AGENTS.md](AGENTS.md) has the same rules for coding agents working in this checkout.

## Example Floors

- [floors/hello-world](floors/hello-world): one Station that answers a short request. The [quickstart](https://arig-si.github.io/getting-started/quickstart/) runs it.

## Feedback

Bug reports and requests for any of Matara's open components go to this repository's [Issues](https://github.com/arig-si/matara-ce/issues); the component repositories do not take issues. Questions and open-ended ideas: [Discussions](https://github.com/arig-si/matara-ce/discussions). Security problems: report them privately through the affected repository's Security tab.

## License

Apache-2.0. Copyright Engineering Freedom Ltd. Contributions are accepted under the same licence with a DCO sign-off; see [CONTRIBUTING.md](CONTRIBUTING.md).
