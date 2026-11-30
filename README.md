# Matara Community Edition

Start here to install and try Matara. The quickstart below takes you from nothing to a finished Work Order. Matara is used through its screens in the browser, its REST API and the `matara` command.

This repository also holds the example Floors and is the development environment for Matara's components (see [Develop Matara](#develop-matara)). You don't need to know the components to use Matara.

Status: early preview. Expect breaking changes.

## Quickstart

Prerequisites: Docker with Compose (2.24 or newer) and a running Docker daemon.

1. Install the `matara` CLI.

   ```sh
   curl -fsSL https://raw.githubusercontent.com/arig-si/matara-cli/main/install.sh | sh
   ```

   It installs the latest release for macOS or Linux (x86_64 or arm64) into `~/.local/bin`, without sudo. Binaries and checksums are on the [releases page](https://github.com/arig-si/matara-cli/releases).

2. Start a local Matara in Docker:

   ```sh
   matara docker up
   matara docker status
   ```

   The CLI saves the address and an owner API token for the commands below.

3. Give the runners access to a model by pointing them at a model proxy you run (the URL must be reachable from the runner containers):

   ```sh
   matara docker up --model-proxy http://proxy.example.com:8317 /path/to/proxy-key
   ```

   Pass `--model-proxy` each time you start the stack. Without it, `matara docker up` uses the built-in proxy; `matara docker login claude` signs that proxy in (see the [CLI README](https://github.com/arig-si/matara-cli#start-a-local-matara)).

4. Open the screens for Floors and Work Orders at <http://localhost:18080>. On the first start, Matara creates the owner `owner@example.com` and prints the path to the sign-in password, by default `~/.matara/docker/secrets/owner-password`.

5. Get the example Floor and load it:

   ```sh
   git clone https://github.com/arig-si/matara-ce
   cd matara-ce
   matara floor load floors/hello-world
   ```

6. Create a Work Order on it. The command shows a summary and asks you to confirm, then follows the Work Order until it ends or needs you:

   ```sh
   matara wo create floors/hello-world/work-orders/say-hello.md
   ```

7. Check on it and, when it is done, download what came back:

   ```sh
   matara wo list
   matara wo show <id> --watch
   matara wo download <id>
   ```

   The Work Order's id is in the output of `wo create` and in `wo list`.

## Examples

- [floors/hello-world](floors/hello-world): one Station that answers a short request.

## Develop Matara

Matara is made of these components. The `matara` command downloads and runs them for you, so you only need them to change Matara itself.

| Component | Description |
|---|---|
| [matara](https://github.com/arig-si/matara) | Coordinates work across agents: submit a brief and budget, then follow assignments, questions, spending and results in the web interface; also provides the APIs. |
| [matarunner](https://github.com/arig-si/matarunner) | Executes one Work Item on behalf of its supplying Station, driving the agent harness and reporting progress, usage and transcripts. |
| [matara-cli](https://github.com/arig-si/matara-cli) | The `matara` command: starts a local Matara with Docker or connects to an existing one to load Floors, submit and follow Work Orders, and act on deliveries. |
| [matara-docker](https://github.com/arig-si/matara-docker) | Runs Work Items in Docker containers on one machine. |

Questions, ideas and feedback: [Discussions](https://github.com/arig-si/matara-ce/discussions).

Contributing: see [CONTRIBUTING.md](CONTRIBUTING.md) (DCO sign-off required).

License: Apache-2.0. Copyright Engineering Freedom Ltd.
