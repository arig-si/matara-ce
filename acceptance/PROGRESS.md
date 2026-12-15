# Acceptance Suite: Progress

We build the thinnest thing that works end to end, get it running both locally and in GitHub Actions while it is still tiny, and then add one critical path at a time. Each path forces the suite to learn one new thing.

## 1. A home for the suite

A small Elixir project inside `matara-ce` with one trivial test, so there is a place to put things and a way to run them.

One pull request:

- [x] Pin Erlang and Elixir for `matara-ce`, at the versions `matara` uses.
- [x] Create the Elixir project in `acceptance/` with one trivial passing test.
- [x] Add a task that runs the suite and passes a file or a tag through to the test runner.
- [x] Say how to run it in the README, and add `acceptance/AGENTS.md` pointing at `SPEC.md` and `PROGRESS.md`.

## 2. A stack to test against

A way to bring the acceptance stack up from scratch out of the checked-out components, and take it down again. This reuses the developer scripts, and they will need to grow a little, because today they update a stack that already exists rather than create one. Once this works, the first real test is the first critical path: the system comes up and its owner signs in.

- [x] Named stacks in `matara-cli` (arig-si/matara-cli#13)
- [x] Bring the acceptance stack up and take it down
- [x] The first real test: the owner of a new system uses it through the CLI
- [x] The owner signs in through the web application

## 3. The same thing in GitHub Actions

Right away, while there is one test. This is where we learn how long setup really takes and what differs from a Mac, before the suite is big enough for that to hurt.

One pull request:

- [x] A workflow that runs the suite from a clean runner with the developer's tasks, on pull requests and by hand.
- [x] Measure how long each step takes on a cold runner, and find what differs on Linux.
- [x] Pull the images the components publish for every `main` commit instead of building them.
- [x] Download the `matara` command that `matara-cli` publishes for every `main` commit instead of building it.

## 4. Creating a Floor

The second critical path. Here the suite learns how a test acts as a person using the CLI, and how each test gets a Floor of its own.

- [x] The owner loads a Floor folder and gets a new Floor with its first Revision as its default

## 5. The scripted agent

The third critical path: work running to the end. This is the biggest unknown in the whole epic. We need a stand-in for the model that a test can script. We treat it as an exploration first, to find out how it can be done, and only then write the test.

- [x] The owner creates a Work Order, the Floor returns a result, and the owner accepts it

## 6. A question and an approval

The fourth and fifth critical paths. Both build on the scripted agent: now it asks something or wants permission, and the person in the test responds.

- [x] A Station asks the owner a question, and the owner answers it
- [x] A Station asks the owner for approval, and goes on once it is allowed

## 7. A look back

With five paths running, we see what shape the tests have taken, tidy how they are organized, and write down how to add the next one.

## 8. A Blocker

What a person does when work gets stuck.

- [x] A Station's agent gives up, the owner sees the Blocker and retries the Work Item
