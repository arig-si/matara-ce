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

`task setup` clones each component listed in [`components.yaml`](components.yaml) into `components/<name>` and creates `.env.local`, the settings of this checkout's [development stack](#development-stack). The `components/` folder is ignored by this repository, so every checkout has its own clones.

Edit shared Svelte components and styles in `components/ducktory-design-system/src/`.
Matara reads that checkout directly during development and when `task update` builds its image.
Run `task components` once in an older checkout to get the components added since.

| Command | What it does |
|---|---|
| `task setup` | Clones the missing components and creates `.env.local` if it is missing |
| `task components` | Clones the missing components only |
| `task fetch` | Fetches every component and fast-forwards the ones on a clean `main` |
| `task up` | Starts the [development stack](#development-stack) |
| `task down` | Stops it |
| `task update` | Rebuilds its images from `components/`, then starts it |
| `task login -- claude` | Signs Claude Code in for it |
| `task floors:grant` | Grants every Floor to its Workbench Provider |
| `task acceptance` | Runs the [acceptance suite](#acceptance-suite) |
| `task acceptance:headful` | Runs the acceptance suite with the browser visible |
| `task acceptance:build_cli` | Builds the `matara` command from `components/matara-cli` |
| `task acceptance:up` | Starts the [acceptance stack](#acceptance-stack) on your checkouts |
| `task acceptance:down` | Stops the acceptance stack and deletes everything it keeps |

## Development stack

Matara, Postgres, the [Docker Workbench Provider](https://github.com/arig-si/ducktory-workbench-docker) and the GitHub Extension, built from your checkouts under `components/` and run with Docker Compose ([`stack/`](stack)). It needs Docker with Compose, `curl`, `jq`, `openssl` and, to sign in, the `claude` command.

```sh
task setup             # once per checkout
task login -- claude   # once per environment
task up
```

`task up` creates the owner, the Workbench Provider with its token and its offer `matara-workbench` for Claude Code, and registers the GitHub Extension with the `websocket_url` Matara connects to, `ws://matara-ext-github:8080/matara`. It returns once Matara is connected to it. It loads no Floors and does not change which Matara the `matara` command uses. It builds only missing images: after you change code, run `task update`. Running Workbenches keep the image they started from.

Matara starts no Work Item while a registered Extension is not connected: a red dot in the top bar says why. So delete the registration of an Extension you stop for good. A new Workbench goes through Setup before its agent starts: connected Extensions prepare it, then the Station's `setup` script runs in it. The GitHub Extension installs `gh` and writes a token there for a Station that declares `extensions.si.arig.matara.github`.

A stack from before Matara connected to Extensions needs `task fetch`, then `task update`, not `task up` alone, which keeps the old images. It registers the GitHub Extension again, with a new key. Remove `github-station-login` from your Stations.

Workbench containers join the network `<name>-workbenches`, which only Matara shares with them, and Docker groups them under that name.

To load Floors, point the `matara` command at the stack, then let the provider serve them:

```sh
export MATARA_URL=http://localhost:4100                      # MATARA_PORT in .env.local
export MATARA_TOKEN=$(cat ~/.matara/dev-stack/secrets/owner-token)   # MATARA_ENV_NAME in .env.local
matara floor load floors/hello-world
task floors:grant
```

Run `task floors:grant` again after loading a new Floor. A Station runs on this stack when it declares a `worker` whose harness is `claude-code`.

`.env.local` is not committed. It holds what differs between checkouts, so that two can run a stack each:

| Setting | Meaning |
|---|---|
| `MATARA_ENV_NAME` | The environment: its Compose project is `matara-ce-<name>` and its folder `~/.matara/<name>` |
| `MATARA_PORT` | Matara's port on this machine |
| `GITHUB_PORT` | The GitHub Extension's port on this machine |
| `MIX_ENV` | `dev` (default) or `prod`, how Matara is built and run |

Secrets are in `~/.matara/<name>/secrets`, readable only by you. In `dev`, sign in as `owner@example.com` by email link and read the mail at `/dev/mailbox`. In `prod` the password is in `owner-password`. To connect a GitHub App, open `http://localhost:<GITHUB_PORT>/#key=<MATARA_EXTENSION_OWNER_KEY>`, with the key from `extension-github.env`.

`task down` removes the stack's containers and networks, the Workbench containers included, and keeps its volumes. `task down -- --remove-data` deletes the volumes too. Neither deletes `~/.matara/<name>`, so your sign-ins stay.

A new Harness's sign-in is a script in [`scripts/login/`](scripts/login) that saves its variables in `~/.matara/<name>/secrets/harnesses/<harness>.env`; its entry in the provider's configuration is in [`scripts/stack/bootstrap.sh`](scripts/stack/bootstrap.sh).

## Acceptance suite

[`acceptance/`](acceptance) holds the tests of the components working together, written in Elixir with ExUnit. The suite runs against the [acceptance stack](#acceptance-stack), which must be up: when it is not, the suite stops before any test starts.

```sh
mise install
task acceptance:up
task acceptance
```

### Acceptance stack

The suite has a stack of its own, named `acceptance`, which runs next to yours. It is the [development stack](#development-stack) with `MIX_ENV=prod` and the settings in [`acceptance/stack.env`](acceptance/stack.env): Matara is on port 28080, the GitHub Extension on port 28081 and its folder is `~/.matara/acceptance`. It needs no model credential: the Workbench Provider offers one Harness, `stand-in`, which carries an agent's messages with `websocat` from a Workbench ([`acceptance/workbench/`](acceptance/workbench)) to a scripted agent inside the running suite. It also has a stand-in Extension, `com.example.acceptance`, registered by `task acceptance:up`: for a Station that declares `extensions.com.example.acceptance.note`, it adds the note to `notes.txt` in the Workbench. [`acceptance/compose.yaml`](acceptance/compose.yaml) and [`acceptance/stack-overrides.sh`](acceptance/stack-overrides.sh) hold these differences.

```sh
task acceptance:up
task acceptance:down
```

The stack always starts from scratch: when it already exists, `task acceptance:up` refuses. It builds the images from your checkouts under `components/` and takes the `matara` command that `matara-cli` publishes for your commit, or builds it. To pick up changed code, take the stack down and bring it up again. `task acceptance:down` does not ask before it stops the stack and deletes its data and its folder. Images and build caches stay.

## Components

| Component | Description |
|---|---|
| [matara](https://github.com/arig-si/matara) | The coordination engine, web screens and APIs: Work Orders, Floors, Stations and their history. |
| [ducktory-design-system](https://github.com/arig-si/ducktory-design-system) | Shared Svelte components, design tokens and styles for Ducktory. |
| [matara-cli](https://github.com/arig-si/matara-cli) | The `matara` command: starts a local Matara with Docker or connects to an existing one to load Floors and work with Work Orders. |
| [matara-ext-github](https://github.com/arig-si/matara-ext-github) | The GitHub Extension: gives Stations short-lived GitHub tokens for the repositories their Floor declares. |
| [ducktory-workbench-docker](https://github.com/arig-si/ducktory-workbench-docker) | A Workbench Provider: runs the agents of Stations in Docker containers it offers to Matara. |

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
