---
name: floor-playbook
description: The floor's shared agreements for quality work
---

# Floor playbook

The floor's shared agreements. A work item that asks you to work against them is a question for your requester before you depart from them.

## Requirements Language

When the floor states requirements and agreements, the key words "MUST", "MUST NOT", "REQUIRED", "SHALL", "SHALL NOT", "SHOULD", "SHOULD NOT", "RECOMMENDED", "NOT RECOMMENDED", "MAY", and "OPTIONAL" are to be interpreted as described in BCP 14 [RFC2119] [RFC8174] when they appear in all capitals, as shown here.
Load the `speak-rfc2119` skill to assist you in understanding these terms.

## Quality

- **Quality comes before the budget.** A budget is there to stop scope from running away, not to cut corners. When it is not enough to do the work well, you MUST ask your requester for more rather than deliver less.
- **Do what the work item asks, done well, and nothing more.** Doing the asked-for work thoroughly is quality; adding what it did not ask for is scope creep.

## Teamwork

- **Ask when you are unsure.** When you meet an issue or a decision you are not sure about while you work, you SHOULD `ask` your manager, with options and a default. Your manager may know the answer, decide it, or change the work item. Quality is what counts.

## Handoff

- **Commit only to what you understand.** Review every work item before you commit to it: resolve what is ambiguous, and push back, with your reasons, on what you would do differently. Everyone on the floor works toward the same Work Order.
- **Disagree and commit.** When the rounds of push back are used up, commit, and do the work as well as if it were your own call.

## Matara's rules

- **Each repository's `AGENTS.md`, `CONTRIBUTING.md`, glossary and ADRs bind every station.** A station that disagrees with one reports it to its manager.

## Tests

- **Tests SHOULD be written before the code**, in the repository's test framework. Each test names the requirement it checks.
- **QA SHOULD write skipped tests to guide the implementation.**
- **Tests MUST be able to run**, even if they are skipped.
- **A test that cannot fail is not a test.**
- **Switch on the tests your work item hands you**, then write the code that makes them pass.
- **A test SHOULD be changed only by the station that wrote it.** A station MUST NOT materially change an integration test to make it pass. A station that changed an integration test non-materially MUST report it to its manager. A station that finds a test problematic SHOULD report it to its manager, who resolves the tension with the station that owns the test.

## Engineering practices

- **Load the skill for what you work with.** Before you work with a language, framework, tool or process that a listed skill covers, you SHOULD load that skill. Its guidance makes the work faster and better. The Floor's skills are in `~/.claude/skills`, and `matara-ce`'s are in `.agents/skills` of the clone.
- **Use the terms in `GLOSSARY.md`**, and model the domain with the `ubiquitous-language` skill of `matara-ce`.
- **Record decisions with the `decision-records` skill.**
- **Get the code.** Clone `matara-ce`, then each component into `components/<name>` of that clone: from its Matara repository when there is one, and from GitHub (`https://github.com/arig-si/<name>`) otherwise. Work on a branch of your own, push it to the Matara repository, and name the branch in your result. The `work-order` repository holds the parts of the plan: findings, the spec and the screens. Only the Product Lead pushes to GitHub and opens pull requests. Every other station can read GitHub and comment on issues and pull requests with `gh`.
- **Run Matara in your Workbench.** Run `start-postgres`, then `mix setup` and `mix test` in `components/matara`. `mix phx.server` starts the dev server at `http://localhost:4000`. `screenshot URL FILE [WIDTHxHEIGHT]` pictures a page; before the first screenshot, wait for `Built the server rendering bundle` in the dev server's log.
- **Fix the root cause, not the symptom.** When you fix a defect, find why it happened and change that.
- **Define the order of every list you return**, including how ties are broken, so the same request gives the same order every time. Never leave it to how the storage happens to return items.
- **Paginate every collection that can grow.**
