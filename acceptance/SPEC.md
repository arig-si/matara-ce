# Acceptance Suite

## Goal

`matara-ce` gets an initial acceptance test suite that verifies the integration of all its components.

## Requirements

- The suite SHOULD live in the `matara-ce` repository.
- The suite SHOULD run in GitHub Actions.
- The suite SHOULD run on a local dev machine. The two environments MAY be invoked differently; they need not share one command.
- The suite SHOULD run against the code checked out in each `components/<name>`.
- The suite SHOULD measure code coverage per component.
- The suite SHOULD complete in under 5 minutes, excluding setup. This target may be relaxed later; it holds for the small initial coverage.
- The suite SHOULD be readable.
- The suite SHOULD function as an executable specification of the system.
- The suite SHOULD separate areas of concern into designated areas of its codebase.
- The suite SHOULD drive the system through APIs the components expose, either actor APIs or test-specific APIs.
- The suite MAY use previously compiled artifacts for components that sit on a released version, building only what differs.
- The suite MAY support running a single area of concern for faster iteration.

## Decisions

### System under test

- The systems under test are `matara-ce` components: `matara`, `matara-cli`, `matara-docker`, `matara-ext-github` and `matarunner`.
- The initial suite MUST NOT involve an LLM. This may be revisited.
- `matara-ext-github` SHOULD NOT be in the initial suite's scope. This may be revisited.
- GitHub SHOULD NOT be part of the system under test.
- The suite process SHOULD run on the host, next to the CLI, against the Docker stack.
- The suite Github actions workflow SHOULD bring the system up with the same scripts a developer uses, so that breaking those scripts shows up as a failing run. The suite is not required to assert on the setup path itself.
- Flows that reach a model SHOULD stay in scope, with the model replaced at the ACP seam by a scripted agent speaking HTTP ACP.
- The scripted agent SHOULD be outside the system under test and SHOULD live in the suite's codebase.
- Tests SHOULD drive the system through the real tools used by the actor they represent. For agents: `matara cli`, REST API and the MCP endpoint. For humans `matara cli` and the web application. A test MAY use a direct API when it has a good reason, for example when the surface being tested is not one the CLI goes through.

### Isolation

- The suite SHOULD have a stack of its own, apart from the developer's. Everything that belongs to it lives in `~/.matara/acceptance`.
- The stack has one fixed name, so two suite runs cannot coexist on one machine. Numbered stacks may come later and are out of scope now.
- A started stack SHOULD serve as many suite runs as wanted. The 5-minute target is for one such run on a stack that is already up.
- To pick up changed component code, the stack SHOULD be taken down and brought up again from scratch, with no state kept.
- A GitHub Actions run always starts from scratch. A developer may keep the stack up all day, and SHOULD restart it from scratch when big things change.
- A Floor SHOULD be the unit of isolation between tests.
- Tests that touch instance-wide state SHOULD run in sequence, and MAY be run less often than the rest.
