# Contributing to plcc-ng-devcontainer

This builds on the [ourPLCC developer guide](https://github.com/ourPLCC/dev/blob/main/CONTRIBUTING.md); read that first. Below is what's specific to this repo, and where it differs.

For how the images and feature are built, versioned, and released, see the [maintainer guide](docs/maintainer-guide.md).

## Where this repo differs from the org guide

Nowhere at present. Two leftovers from before the org guide are history, not
deviations: [docs/superpowers/specs/](docs/superpowers/specs/) and
[docs/superpowers/plans/](docs/superpowers/plans/) hold kept specs and plans.
Merged specs and plans are frozen, so they stay. New specs go in
[dev-docs/specs/](dev-docs/specs/), and no new plans are kept.

## Development environment

Open the repo in its devcontainer, on a Linux, macOS, or Windows host or in a
Codespace. Nothing runs on the host. The container mounts two named volumes
that every ourPLCC container on the machine shares: `ourplcc-dev` at
`/workspaces/dev` and `ourplcc-change-requests` at
`/workspaces/change-requests`. When it is created and each time it starts,
[bin/install/shared-clones.bash](bin/install/shared-clones.bash) clones
[ourPLCC/dev](https://github.com/ourPLCC/dev) and
[ourPLCC/change-requests](https://github.com/ourPLCC/change-requests) into
them if they are not there yet, and brings `dev`'s `main` up to date. If a
clone fails, say because you are offline, the container still starts; once
you are online, run that script again, then
[bin/install/backlog.bash](bin/install/backlog.bash), which installs the
version `dev` pins and is skipped when a clone fails. If only that install
fails, say offline after a rebuild, rerun just that script. The container
points the `backlog` CLI at the tracker through `BACKLOG_CWD`. In the
tracker, this repo's `project` value is `plcc-ng-devcontainer`.

You push from inside the container, through `gh`, with a token of your own
(in a Codespace, with the token GitHub gives it). A checkout whose `origin` is
an SSH URL works too: the container rewrites GitHub SSH URLs to HTTPS, since it
has no SSH agent. Setting up that token, pushing tracker changes with `dev`'s
`bin/push.bash`, what the container cannot do, and moving from the old host
clone of `dev` are in the org guide's
[Working in a devcontainer](https://github.com/ourPLCC/dev/blob/main/CONTRIBUTING.md#working-in-a-devcontainer).

Do not run an agent in a Codespace on this repo; use a local container for
that. A Codespace's token can push changes to `.github/workflows/`, which your
own token cannot, and a workflow pushed on a branch here can ask for
`packages: write` and overwrite the published images, such as `plcc-ng:2`,
that courses pull. Working in a Codespace yourself is fine.

On a Windows host, open the repo with VS Code's **Dev Containers: Clone
Repository in Container Volume**: bind mounts from Windows are slow, and a
Windows clone commits a new script without its executable bit (mark it with
`git update-index --chmod=+x`). It also speeds up macOS hosts. It is optional
on both.

The devcontainer also includes Node, Docker-in-Docker, and the devcontainer
CLI, so the commands below run inside it. If the devcontainer CLI fails to
install, say because you are offline, the container still starts; once you
are online, run `npm install -g @devcontainers/cli`.

[AGENTS.md](AGENTS.md) imports files from `../dev`. Claude Code loads imports
from outside the repo only once they are approved, and until then skips them
without an error, so agents never load the org guide. It does not reliably ask
for that approval, and the approval lives in `~/.claude.json`, which a rebuild
discards. So the container approves them when it is created, by running
[bin/install/claude-imports.bash](bin/install/claude-imports.bash). To check,
run `/memory` in a session and confirm it lists `ORG-AGENTS.md` and both
`CONTRIBUTING.md` files. If they are missing, quit every Claude Code session,
since a running one can overwrite `~/.claude.json`, then run the script and
start a new session.

Keep each import in `AGENTS.md` on its own line with nothing after the path:
Claude Code reads an import up to the next whitespace, so `@file.md,` looks
for a file named `file.md,` and silently skips it.

## Making a change

1. Fork and clone this repository, and open it in its devcontainer.
2. Make your changes, and test them with the commands below.
3. Open a PR. CI tests the feature, and builds and smoke-tests both images.
   It publishes no images; to try one, see the maintainer guide's
   [Testing a PR build](docs/maintainer-guide.md#testing-a-pr-build).

Commit types decide releases: `fix:` → patch, `feat:` → minor, `feat:`
**with a `BREAKING CHANGE:` footer** → major, and `ci:`/`docs:`/`chore:`/`test:`
→ no release.

Write the footer, not `feat!:`. semantic-release's Angular preset does not parse
the `!` shorthand, so `feat!:` on its own matches nothing and produces **no
release at all** — easy to miss, because the pipeline still goes green.

## Common commands

| Command | What it does |
|---|---|
| `devcontainer features test --project-folder . --features plcc-ng --base-image mcr.microsoft.com/devcontainers/base:ubuntu` | Test the feature. |
| `bash scripts/build-and-test.sh plcc-ng` | Build and smoke-test the standard image. Use `plcc-ng-full` for the full image (20–40 min). |
| `bash scripts/reuse.sh lint` | Check licensing with REUSE. |
| [bin/test.bash](bin/test.bash) | Run the bats suite in [bin/tests/](bin/tests/), or the test files given. |
| [bin/install/bats.bash](bin/install/bats.bash) | Install the pinned bats under `~/.local`. Run by the devcontainer on creation. Idempotent. |
| [bin/install/shared-clones.bash](bin/install/shared-clones.bash) | Clone `ourPLCC/dev` and `ourPLCC/change-requests` into the shared volumes if missing, point the tracker's hooks at `dev`'s, and fast-forward `dev`'s `main` when `dev` is a clean checkout of `main`. Run by the devcontainer on creation and on every start. Idempotent. |
| [bin/install/backlog.bash](bin/install/backlog.bash) | Install the `backlog` version pinned in `/workspaces/dev/.backlog-version`. With `--check`, only warn when the installed version differs (run on every start). Idempotent. |
| [bin/install/claude-imports.bash](bin/install/claude-imports.bash) | Approve [AGENTS.md](AGENTS.md)'s imports from `../dev` in `~/.claude.json`. Run by the devcontainer on creation. Idempotent. |
