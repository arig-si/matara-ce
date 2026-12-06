# Matara Community Edition

> **Looking to install and use Matara?** Go to **[arig-si.github.io](https://arig-si.github.io)** for the install, the quickstart and the guides.

This repository is the development environment for Matara Community Edition. It brings Matara's open components together in one checkout and holds the example Floors.

Status: early preview. Expect breaking changes.

## Set up

You need `git` and [`mise`](https://mise.jdx.dev) installed. `mise install` gets the rest; see [`mise.toml`](mise.toml) for details.

```sh
git clone https://github.com/arig-si/matara-ce
cd matara-ce
mise install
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
| `task acceptance:build_cli` | Always builds the `matara` command from `components/matara-cli`, whatever is published |
| `task acceptance:up` | Starts the [acceptance stack](#acceptance-stack) on your checkouts |
| `task acceptance:down` | Stops the acceptance stack and deletes everything it keeps |

`task update` needs a stack started by `matara docker up` and the `matara` command. It builds the images from your checkouts, including uncommitted changes, backs up the database to `~/.matara/docker/backups/` and restarts the stack on those images. It stops each runner still on an older version, interrupting any turn in progress. Its volumes are kept, and Matara starts it again when its Work Item needs it. A later plain `matara docker up` puts the stack back on the release images.

## Acceptance suite

[`acceptance/`](acceptance) holds the tests of the components working together, written in Elixir with ExUnit. The suite runs against the [acceptance stack](#acceptance-stack), which must be up: when it is not, the suite stops before any test starts.

```sh
mise install
task acceptance:up
task acceptance
```

### Acceptance stack

The suite has a stack of its own, named `acceptance`, which runs next to yours. Matara is on port 28080 and the model proxy on port 28317, its folder is `~/.matara/acceptance`, and the `matara` command reaches it as the target `acceptance`.

```sh
task acceptance:up
task acceptance:down
```

The stack always starts from scratch: when it already exists, `task acceptance:up` refuses. To pick up changed code, take it down and bring it up again. `task acceptance:down` does not ask before it stops the stack and deletes its data, its folder and its target. Images and build caches stay.

`task acceptance:up` runs the stack on the component images and the `matara` command that the components publish for every `main` commit, found by the full commit SHA of each checkout: images in `ghcr.io/arig-si/<component>`, the command as one tarball per target in `ghcr.io/arig-si/matara-cli` (downloaded with `oras`, which `mise install` provides, and put at `components/matara-cli/target/release/matara`). A clean checkout with a published commit uses what is published; anything else is built from the checkout, which needs Docker and Rust, and the output says for each which of the two happened. In GitHub Actions nothing is built: a component whose commit is not published, or whose checkout has changes, fails the run at once, naming the component and the commit.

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
