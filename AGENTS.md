# Working in matara-ce

This repository is the development environment for Matara Community Edition. The code lives in the component repositories listed in `components.yaml`, each cloned into `components/<name>` of this checkout by `task setup`. `components/` is gitignored, so each checkout or worktree has its own clones.

- Change a component only in `components/<name>` under this checkout's root. If it is missing, run `task components`.
- In a component, branch off `main` before changing anything, commit with `git commit -s` (DCO sign-off), and `git push -u origin <branch>`; `origin` is `github.com/arig-si/<name>`. End the pull request description with the `Signed-off-by` lines of its commits: the required `dco` check fails without them.
- `task fetch` fetches every component and fast-forwards the ones on a clean `main`.
- Changes to this repository itself (Taskfile, scripts, floors, README) are committed here as usual.
