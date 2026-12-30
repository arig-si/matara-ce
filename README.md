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

The stack is built from your checkouts under `components/` and run with Docker Compose ([`stack/`](stack)). It has:

- Matara
- Postgres
- [Versity S3 Gateway](https://github.com/versity/versitygw)
- [walgit](https://github.com/tobi/walgit)
- [Docker Workbench Provider](https://github.com/arig-si/ducktory-workbench-docker)
- GitHub Extension
- ChatGPT Extension
- OpenAI Extension
- Grok Extension
- ElevenLabs Extension
- Scenario Extension
- Moli Extension
- TypeSafe AI Extension

It needs Docker with Compose, `curl`, `jq`, `openssl` and, to sign in, the `claude` command.

```sh
task setup             # once per checkout
task login -- claude   # once per environment
task up
```

`task up` creates the owner, the Workbench Provider with its token and its offer `matara-workbench` for Claude Code, and registers the Extensions with the `websocket_url` Matara connects to, such as `ws://ducktory-github:8080/matara`, switched off. To turn an Extension on, sign in as the owner and move its switch on Matara's Settings page, or run `matara extension enable ai.ducktory.github`. `task up` returns once Matara is connected to the Extensions that are on, and leaves the switches as they are. It loads no Floors and does not change which Matara the `matara` command uses. It builds only missing images: after you change code, run `task update`. Running Workbenches keep the image they started from.

Matara starts no Work Item while an Extension that is on is not connected: a red dot in the top bar says why. So turn off an Extension you stop. A new Workbench goes through Setup before its agent starts: connected Extensions prepare it, then the Station's `setup` script runs in it. The GitHub Extension installs `gh` and writes a token there for a Station that declares `extensions.ai.ducktory.github`.

A stack from before the GitHub Extension became `ai.ducktory.github` needs its data removed: run `task down -- --remove-data`, `task components`, then `task update`. Otherwise Matara keeps waiting for `si.arig.matara.github` and starts no Work Item.

Workbench containers join the network `<name>-workbenches`, which only Matara shares with them, and Docker groups them under that name.

To load Floors, point the `matara` command at the stack, then let the provider serve them:

```sh
export MATARA_URL=http://localhost:4100                      # MATARA_PORT in .env.local
export MATARA_TOKEN=$(cat ~/.matara/dev-stack/secrets/owner-token)   # MATARA_ENV_NAME in .env.local
matara floor load floors/hello-world
task floors:grant
```

Run `task floors:grant` again after loading a new Floor. A Station runs on this stack when it declares a `worker` whose harness is `claude-code`, or `ducktory` with a [model from the ChatGPT plan](#models-from-the-chatgpt-plan).

`.env.local` is not committed. It holds what differs between checkouts, so that two can run a stack each:

| Setting | Meaning |
|---|---|
| `MATARA_ENV_NAME` | The environment: its Compose project is `matara-ce-<name>` and its folder `~/.matara/<name>` |
| `MATARA_HOST` | `localhost` (default) or a name of its own for this stack, such as `ducktory.localhost`. With [portless](https://portless.sh), it opens without a port |
| `MATARA_PORT` | Matara's port on this machine |
| `MIX_ENV` | `dev` (default) or `prod`, how Matara is built and run |

Secrets are in `~/.matara/<name>/secrets`, readable only by you. In `dev`, sign in as `owner@example.com` by email link and read the mail at `/dev/mailbox`. In `prod` the password is in `owner-password`. To connect a GitHub App, turn GitHub on and use its card on Matara's Settings page.

To sign in to ChatGPT, turn ChatGPT on and use its card there, in a browser on this machine. The [Extension's README](https://github.com/arig-si/ducktory-community-extensions/tree/main/extensions/chatgpt) says who may use this sign-in.

To use OpenAI with an API key, turn OpenAI on and add the key from its card there.

To use a Grok subscription, turn Grok on and sign in from its card there.

To use ElevenLabs, turn ElevenLabs on and add an API key from its card there.

To use a Scenario account, turn Scenario on and add an API key and its secret from its card there.

To let agents read web pages, turn Moli on. It needs no account.

To use TypeSafe AI, turn TypeSafe AI on and add an API key from its card there.

`task down` removes the stack's containers and networks, the Workbench containers included, and keeps its volumes. `task down -- --remove-data` deletes the volumes too. Neither deletes `~/.matara/<name>`, so your sign-ins stay.

A new Harness's sign-in is a script in [`scripts/login/`](scripts/login) that saves its variables in `~/.matara/<name>/secrets/harnesses/<harness>.env`; its entry in the provider's configuration is in [`scripts/stack/bootstrap.sh`](scripts/stack/bootstrap.sh).

### Models from the ChatGPT plan

Once ChatGPT is signed in, a Station can use the plan's models with the Ducktory Harness:

```yaml
harness:
  ducktory: { model: gpt-6-luna, inference: ai.ducktory.chatgpt }
```

[`stack/stand-in-openai/`](stack/stand-in-openai) takes OpenAI's place, so that you can try this without an account. It signs anyone in and plays one short Work Item, from committing to returning the result. Use it in an environment of its own:

```sh
STACK_COMPOSE_FILE=$PWD/stack/stand-in-openai/compose.yaml task up
```

## Acceptance suite

[`acceptance/`](acceptance) holds the tests of the components working together, written in Elixir with ExUnit. The suite runs against the [acceptance stack](#acceptance-stack), which must be up: when it is not, the suite stops before any test starts.

```sh
mise install
task acceptance:up
task acceptance
```

### Acceptance stack

The suite has a stack of its own, named `acceptance`, which runs next to yours on port 28080. It needs no model credential: a stand-in Harness and a stand-in Extension take the place of the real ones. [`acceptance/`](acceptance) holds what differs from the development stack.

```sh
task acceptance:up
task acceptance:down
```

The stack always starts from scratch: when it already exists, `task acceptance:up` refuses. It takes the images that `matara`, `ducktory-workbench-docker` and `ducktory-community-extensions` publish for the commits checked out under `components/`, and the `matara` command that `matara-cli` publishes. It builds what has no published image or command, and what comes from a checkout with changes; for Matara's image, changes in `ducktory-design-system` count too. To pick up changed code, take the stack down and bring it up again. `task acceptance:down` does not ask before it stops the stack and deletes its data and its folder. Images and build caches stay.

## Components

| Component | Description |
|---|---|
| [matara](https://github.com/arig-si/matara) | The coordination engine, web screens and APIs: Work Orders, Floors, Stations and their history. |
| [ducktory-design-system](https://github.com/arig-si/ducktory-design-system) | Shared Svelte components, design tokens and styles for Ducktory. |
| [matara-cli](https://github.com/arig-si/matara-cli) | The `matara` command: connects to a running Matara to load Floors and work with Work Orders. |
| [ducktory-community-extensions](https://github.com/arig-si/ducktory-community-extensions) | The Extensions of the community edition. The GitHub Extension gives Stations short-lived GitHub tokens for the repositories their Floor declares. The ChatGPT Extension signs the owner in to their ChatGPT account and lets agents use its plan's models. The OpenAI Extension holds the owner's OpenAI API key. The Grok Extension signs the owner in to their Grok subscription. The ElevenLabs Extension holds the owner's ElevenLabs API key. The Scenario Extension holds the API key of the owner's Scenario account. The Moli Extension reads web pages for agents with a headless browser. The TypeSafe AI Extension holds the owner's TypeSafe AI API key. |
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
