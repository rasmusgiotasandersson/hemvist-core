# PROJECT.md

## What this repo is

Hemvist core ("the core"): the shared way of working that every Hemvist project carries a copy of. A Hemvist project is plain markdown in git that people and AI agents carry together, so any agent can pick up where the last one left off; the core is what makes each such project work the same way: the process rules agents follow, the helper scripts, the commit hook, the slash commands, optional modules and the starter files a new project begins with.

This repository is the upstream of every project: the place each takes its core from, and sends improvements back to. It is laid out as a project itself, so a clone of it is one `new_project.py` run away from being a new project. The desktop app that creates, tracks and opens projects is a separate repository, `hemvist-app`, which carries a pinned copy of this core like any other project and talks to it only through the contract below. See [README.md](README.md) for the pitch and the user-facing steps.

- `.hemvist/`: the core, everything reusable, copied into every project at the same path. It holds `AGENTS.md` (the process rules), `contract.md` and `contract` (what a tool may rely on, and its number), `deliverables.md`, `interview.md` (the first conversation in a new project), `scripts/` (with `links.py`, `plan.py`, `task.py`, `transcripts.py`, `brief.py`, `module.py`), `briefs/` (the opening briefs `brief.py` prints), `githooks/`, `commands/`, `modules-revoked.toml` (modules withdrawn after publication), `skeleton/` (starter files each project owns, copied once by `bootstrap.py`), `bootstrap.py`, `start.py`, `update.py`, `contribute.py` and `lib.py`.
- Root: this repository's own content. `README.md` is the landing page, `SETUP.md` tells an agent how to start a project for someone who knows no git, `new_project.py` turns a fresh clone into a project, `migrate_core.py` moves projects from the core's older folders (`.soredia/`, `.template/`) and rewrites a project's `.hemvist/upstream` when this repository moves, and the rest (`AGENTS.md`, `CLAUDE.md`, `pyproject.toml`, `scratch/`) comes from the skeleton like in any project.

Everything under `.hemvist/` must stay generic. A commit changes `.hemvist/` or the root, never both; the pre-commit hook enforces it.

## The contract with the app

The app is the interface; the workflow lives here. Any action that changes a project's files or git history according to a rule (plan changes, saving transcripts, core updates, creating a project, formula tables, renames) is Python in `.hemvist/`, run by `uv`, with instructions to agents in markdown there too. The app calls the project's own copy of the core for every such action, so it behaves as that project's agents do and a terminal alone gets the same workflows. What the app may rely on is written in [.hemvist/contract.md](.hemvist/contract.md): the files a tool may read, each script's arguments and JSON answers, and the hook points modules will use. Its number is in `.hemvist/contract`; the app declares the numbers it supports and tells the person when a project's core is outside them, and `test_contract.py` fails when the contract and the scripts drift apart.

## How a project relates to its upstream

- A project is its own git repo with its own history. `.hemvist/` in it is a copy of its upstream's `.hemvist/`, pinned to one upstream commit recorded in `.hemvist/upstream` (address and commit, git-config format). This repo has no such file: its core is the source.
- The upstream's history is fetched into the project as a remote named `upstream`: fetch-only, branches as `upstream/*`, tags under `refs/upstream-tags/` (outside `refs/tags/`, so `git push --tags` never sends them). It never appears in the project's log and is never pushed to the project's `origin`. A remote named `upstream` that the person set up for something else is left alone, and the scripts say so.
- `uv run .hemvist/update.py [version]` applies the changes between the pinned commit and the new one to `.hemvist/` as a three-way patch, then commits. Local edits survive; conflicts are left for the person to resolve. `--status` says what an update would bring and what holds it back; `--auto` takes it when nothing does.
- `uv run .hemvist/contribute.py` applies the project's `.hemvist/`-only commits, with their messages, to a branch cut from the upstream's default branch and pushes it. When the upstream is on GitHub it opens a pull request, from a fork unless the upstream is the person's own, pushing with the GitHub CLI's sign-in.
- Any project can be the upstream of others, so starting from this repo, forking someone's project and sharing one within a team use one mechanism. The core's scripts leave an upstream's own `.hemvist/upstream` out of what they copy.

## No particular host

A project works with no hosting service at all: `new_project.py` and the app's **New project** start one from any upstream address, a folder on the same computer included, and everything the core does (plans, transcripts, updates from the upstream, modules, the commit hook) runs on git alone, with no account, sign-in or network once the core is there. A host is encouraged for what it adds (a backup, sharing, review, a phone to read it on) and never required, and no host is assumed: an address is any git address, GitHub, GitLab, Codeberg or another Forgejo or Gitea server, a server of one's own or a path. Where a host adds something, it is added per kind of host and degrades to plain git: `contribute.py` opens a pull request through `gh` (GitHub), a merge request through `glab` (GitLab) or a pull request through `tea` (Forgejo, Gitea, Codeberg) when that tool is installed, and otherwise pushes the branch and prints the text for the request; with `--patch DIR` it writes patch files and a description that can travel by email or chat, needing no account or write access anywhere. Branches are not assumed either: the upstream's default branch is asked of the upstream (`main`, `master` or any name), and `UPSTREAM_REF` names another.

## Optional modules

Some working instructions recur across projects without being universal. Each is a repository of its own (or a folder in one that groups several thematically related modules), taken into a project at a pinned commit with `.hemvist/scripts/module.py`, at `modules/<name>/` with the pin in `modules.toml`: the project's own files, so installing or updating one never touches `.hemvist/` and never travels back upstream by `contribute.py`. Every install and update is reviewed first (what the module declares in its `module.toml`, what it contains, what changed) and applied only at the reviewed commit; capabilities it does not declare, links and submodules, and anything in `.hemvist/modules-revoked.toml` are refused; nothing updates on its own. The first is [design](https://github.com/rasmusgiotasandersson/hemvist-module-design): brand and visual identity worked the way a design studio works with a founder. This departs from the earlier rule that only the upstream carries instructions an agent follows: a module is such an instruction source too, which is why it is pinned, reviewed and revocable (`DECISIONS.md`). Not built yet: a registry of modules, a cooling-off period before a new version is offered, an advisory summary of an update, and the hook points through which a module contributes rules, commands, briefs and checks (specified in the contract), which the formula tables are to move onto.

## Verifying a change

Commit your work first (the tests clone what is committed), and run from the repo root.

1. The quick tests, which the pre-commit hook runs: the `test_*.py` files in `.hemvist/scripts/` other than `test_flow.py` (`test_eval_tables.py`, `test_links.py`, `test_check_links.py`, `test_task.py`, `test_plan.py`, `test_brief.py`, `test_contract.py`, `test_transcripts.py`, `test_module.py`, `test_contribute_host.py`), each run with `uv run` (expect `OK`).
2. The whole workflow: `uv run .hemvist/scripts/test_flow.py`. It builds a bare copy of this repo to stand in for the upstream, turns a clone into a project with `new_project.py`, moves the upstream on, and checks `update.py`, `contribute.py`, the guards (unsafe clones, a commit that mixes `.hemvist/` with project files) and a teammate's clone. It takes about a minute, runs in a temp folder and never opens a browser.
3. Nothing here is specific to one operating system: the scripts are standard-library Python run by uv, and the tests use only git and uv. Run the flow test on Windows and Linux before relying on them there; it has only been run on macOS.

## Open

- A fresh clone of an existing project needs `uv run .hemvist/bootstrap.py` once, to enable the hook.
