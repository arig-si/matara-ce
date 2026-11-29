# Matara Community Edition

The development environment for Matara CE's components. Matara itself is used through its REST API and the `matara` command.

Status: early preview. Expect breaking changes.

## Quickstart

Prerequisites: Docker with Compose, and a running Docker daemon.

1. Install the `matara` CLI.

   TODO: install one-liner (published binaries coming)

   Until then: `cargo install --git https://github.com/arig-si/matara-cli`

2. Start a local Matara in Docker:

   ```sh
   matara docker up
   ```

3. Let the runners use your Claude account:

   ```sh
   matara docker login claude
   ```

4. Load the example Floor and make it the default:

   ```sh
   matara floor load floors/hello-world --make-default
   ```

5. Create a Work Order on it:

   ```sh
   matara wo create floors/hello-world/work-orders/say-hello.md
   ```

6. See how it is going and, when it is done, what came back:

   ```sh
   matara wo list
   matara wo show <id> --watch
   matara wo download <id>
   ```

   The Work Order's id is in the output of `wo create` and in `wo list`.

## Examples

- [floors/hello-world](floors/hello-world): one Station that answers a short request.

| Component | Description |
|---|---|
| [matara](https://github.com/arig-si/matara) | The engine: Work Orders, Floors, Stations and History over REST, SSE and WebSocket. |
| [matarunner](https://github.com/arig-si/matarunner) | The runner that runs an agent session for a Station. |
| [matara-floor-services](https://github.com/arig-si/matara-floor-services) | Per-Floor services for Stations. |
| [matara-cli](https://github.com/arig-si/matara-cli) | The `matara` command: work with a Matara from the terminal, including `matara docker up` for a local install. |
| [matara-docker](https://github.com/arig-si/matara-docker) | Runs a Floor's Stations as Docker containers on one machine. |

Questions, ideas and feedback: [Discussions](https://github.com/arig-si/matara-ce/discussions).

Contributing: see [CONTRIBUTING.md](CONTRIBUTING.md) (DCO sign-off required).

License: Apache-2.0. Copyright Engineering Freedom Ltd.
