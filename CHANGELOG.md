# Matara releases

What changed in each Matara release, for people who run Matara. The component repositories have the full lists in their own CHANGELOG.md files: [matara](https://github.com/arig-si/matara/blob/main/CHANGELOG.md), [matarunner](https://github.com/arig-si/matarunner/blob/main/CHANGELOG.md), [matara-docker](https://github.com/arig-si/matara-docker/blob/main/CHANGELOG.md) and [matara-cli](https://github.com/arig-si/matara-cli/blob/main/CHANGELOG.md).

## [Unreleased]

- Add the Matara Product Development Floor (#80)
- Run the TypeSafe AI Extension in the development stack (#78)
- Run the Moli Extension in the development stack; run `task fetch`, then `task update` (#77)
- Keep Repositories in walgit in the development stack (#71)
- Replace Garage with Versity S3 Gateway in the development stack (#70)
- Use Garage for S3 storage in the development stack (#68)
- Leave the port out of links in development stacks behind portless; run `task fetch`, then `task update` (#67)
- Open a stack at its `MATARA_HOST` without a port, such as `https://ducktory.localhost`, with [portless](https://portless.sh) installed (#66)
- Run the Scenario Extension in the development stack; run `task fetch`, then `task update` (#65)
- Run the ElevenLabs Extension in the development stack; run `task fetch`, then `task update` (#64)
- Give a stack its own host with `MATARA_HOST` in `.env.local`, so that signing in to one does not sign you out of another; run `task fetch`, then `task update` (#63)
- Give Stations the ChatGPT plan's models with the Ducktory Harness; run `task fetch`, then `task update` (#62)
- Run the Grok Extension in the development stack; run `task fetch`, then `task update` (#60)
- Run the OpenAI Extension in the development stack; run `task fetch`, then `task update` (#61)
- **Upgrading:** Extensions have a title and the stack registers its own switched off; remove your stack's data with `task down -- --remove-data`, run `task fetch`, then `task update`, and turn on the Extensions you want on Matara's Settings page (#58)
- Run the ChatGPT Extension in the development stack; run `task fetch`, then `task update` (#57)
- **Upgrading:** the GitHub Extension is now `ai.ducktory.github`, from `ducktory-community-extensions`; remove your stack's data with `task down -- --remove-data`, run `task components`, then `task update`, and declare the new identifier in your Stations (#56)
- Run the `hello-world` Floor's Station on Claude Code through `worker` instead of Profiles (#54)
- **Upgrading:** the GitHub Extension no longer has a port or a page of its own; connect your GitHub App from Matara's Settings page (#52)
- **Upgrading:** Matara now connects to Extensions; run `task fetch`, then `task update` (#51)
- Stop checking out `matarunner` and `matara-docker`, and remove `task update:docker` (#50)
- Let the development stack run 12 Workbenches at once (#48)
- Run the development environment as its own stack with `task up` (#47)
- Check out the Ducktory design system alongside Matara (#41)
- Give the acceptance suite a home (#20)

## [0.3.0] - 2026-12-01

- **MCP servers:** Stations can use MCP servers, with Floor secrets stored encrypted by Matara.
- **Extensions:** Stations can call services registered with Matara, which holds their keys.
- **Station setup scripts:** a Station can run a script before its harness starts. If the script fails, the Work Item is held and shows the end of its output.
- **GitHub:** `matara docker up --extension github` runs the GitHub Extension, which gives Stations short-lived GitHub tokens.
- **Transcripts** hold one line per agent message instead of one per streamed piece.
- **Station images** no longer need the runner inside them: Matara mounts the runner into each Station container and starts it itself, so any compatible Linux image works. The image's ENTRYPOINT and CMD do not run; use a Station setup script instead. An image that cannot run the runner, such as stock Alpine, is held with an explanation.
- **Upgrading:** upgrade matara-docker and the matarunner image together. Matara encrypts secrets with `MATARA_SECRETS_KEY`; `matara docker up` creates it for a local stack.

## [0.2.0] - 2026-12-01

Changes up to this version are not listed here.
