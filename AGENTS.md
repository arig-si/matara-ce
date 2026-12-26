# Working in matara-ce

This file conforms to BCP 14.

This repository is the development environment for Matara Community Edition. The code lives in the component repositories listed in `components.yaml`, each cloned into `components/<name>` of this checkout by `task setup`. `components/` is gitignored, so each checkout or worktree has its own clones.

- Change a component only in `components/<name>` under this checkout's root. If it is missing, run `task components`.
- Matara's bounded contexts are inside the `matara` component, and `components/matara/GLOSSARY-MAP.md` lists them and where each one's glossary lives. The other components use Matara as their backend and speak its language.
- In a component, branch off `main` before changing anything, commit with `git commit -s` (DCO sign-off), and `git push -u origin <branch>`; `origin` is `github.com/arig-si/<name>`. To update a pull request, merge `main` into it; do not rebase pushed commits.
- An agent MUST read the component's `CONTRIBUTING.md` before opening a pull request in it.
- A pull request description becomes the commit message on `main`. Write it as one: what changed and why, in plain prose of at most 200 words, with no headings, checklists or text addressed to the reviewer.
- Put everything else for the reviewer, such as reviewer notes and how the change was checked, in a comment on the pull request. Post it right after opening the pull request, and edit that comment when the branch changes.
- When running `matara` tests in a worktree, set `MIX_TEST_PARTITION` to a short suffix unique to that worktree (for example, `_work_test_deadlock`). Reuse the same suffix for every run. Before removing the worktree, verify the database name and drop only the test database created for that worktree.
- Before the first `task up` in a checkout, pick a short name and set it in `.env.local`, for example `MATARA_HOST=gantt.localhost`. Give the user links with that host, such as `http://gantt.localhost:4100` (`task up` prints it, without the port while `localhost-proxy` runs), not plain `localhost`: browsers share cookies between the ports of one host, so signing in to one Matara there signs the user out of the others.
- Add a line for every user-visible change under `## [Unreleased]` in the component's CHANGELOG.md, as its CONTRIBUTING.md describes.
- An agent SHOULD list Matara's ADRs when a session starts, and read the ones that touch its work: `.agents/skills/decision-records/scripts/list-adrs.sh components/matara/docs/adr`
- `task fetch` fetches every component and fast-forwards the ones on a clean `main`.
- Changes to this repository itself (Taskfile, scripts, floors, README) are committed here.

## Skills

1. An agent MUST have the `ubiquitous-language` skill in context at all times.
2. An agent that reasons about, writes or needs to understand Elixir code SHOULD load the `elixir-thinking` skill.
