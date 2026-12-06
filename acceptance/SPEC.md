# Acceptance Suite

## Goal

`matara-ce` gets an initial acceptance test suite that verifies the integration of all its components.

## Requirements

- The suite SHOULD live in the `matara-ce` repository.
- The suite SHOULD run in GitHub Actions.
- The suite SHOULD run on a local dev machine. The two environments MAY be invoked differently; they need not share one command.
- The suite SHOULD run against the code checked out in each `components/<name>`.
- The suite SHOULD complete in under 5 minutes, excluding setup. This target may be relaxed later; it holds while the suite is small.
- The suite SHOULD be readable.
- The suite SHOULD function as an executable specification of the system.
- The suite SHOULD separate areas of concern into designated areas of its codebase.
- The suite SHOULD drive the system through the components' real APIs as much as possible.
- The suite MAY support running a single area of concern for faster iteration.

## Out of scope

- When the suite runs in GitHub Actions, and whether a failure blocks a merge.
- What to do about a test that fails only sometimes.
- What a failed test hands to whoever has to find out why.
- When a new test gets added, and who decides a path is critical.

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

### Component images

- A component's published image is the one for exactly the commit checked out in it.
- In GitHub Actions, the images of `matara`, `matara-docker` and `matarunner` MUST be the published ones, and a run MUST NOT build them. When one cannot be had, because the commit has no published image or the checkout has changes, the run MUST fail at once and name the component and the commit.
- On a local dev machine, a component with a clean checkout whose commit has a published image MUST run from that image. Any other component MUST run from an image built from its checkout.
- Bringing the stack up MUST say, for each of these components, whether its image was pulled or built.

### Isolation

- The suite SHOULD have a stack of its own, apart from the developer's. Everything that belongs to it lives in `~/.matara/acceptance`.
- The stack has one fixed name, so two suite runs cannot coexist on one machine. Numbered stacks may come later and are out of scope now.
- A started stack SHOULD serve as many suite runs as wanted. The 5-minute target is for one such run on a stack that is already up.
- To pick up changed component code, the stack SHOULD be taken down and brought up again from scratch, with no state kept.
- A GitHub Actions run always starts from scratch. A developer may keep the stack up all day, and SHOULD restart it from scratch when big things change.
- A Floor SHOULD be the unit of isolation between tests.
- Tests that touch instance-wide state SHOULD run in sequence, and MAY be run less often than the rest.

### Tests

- A test is code, and is first of all a test. It SHOULD be clean and well organized.
- The tests also serve as documentation. The likely readers are a contributor and an agent working for a user of Matara, who reads a test to see exactly what is supported.
- Tests SHOULD use the glossary of the system under test where possible.

### Scope and organization

- The suite covers the product's critical paths: the few behaviors the business cares about most. It is not expected to grow with every PR.
- Areas SHOULD be divided by what the product does, not by component or surface.
- The top level is open. A new top-level area MAY be added for tests that do not fit, such as system-level behavior, error conditions, or behavior that exists on one surface only.
- A behavior is not required to be tested on every surface. Testing it through one tool its actor would use is enough. It MAY be tested on another surface as well when that matters.

### Language

- The language SHOULD be the most expressive one with the least ceremony, so a test reads as what it says.
- The language SHOULD have a concurrency model that composes well for tests in parallel.
- The suite is written in Elixir with ExUnit. This is a first try and may be revisited.

### First critical paths

1. A new system comes up and its owner signs in.
2. An owner creates a Floor.
3. Work submitted to a Floor runs to the end, with the scripted agent doing the work.
4. A Station asks a question and a human answers it, and the work continues.
5. A Station needs approval for an action, and a human allows or rejects it.
