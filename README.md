# Matara Community Edition

The development environment for Matara CE's components. Matara itself is used through its REST API and the `matara` command.

Status: early preview. Expect breaking changes.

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
