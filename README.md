# Hemvist core

**Your AI forgets. Your project shouldn't.** Hemvist keeps each long-running project as plain files you own, so you and any AI agent can pick up exactly where you left off. This repository is Hemvist core: the shared way of working every Hemvist project carries a copy of, and the upstream each takes it from.

A project is plain markdown in git, on your own computer: what it's for, what's been decided, what's still open, and the data it depends on. The agent you already use (Claude Code, Codex, Antigravity) reads the rules at the start of every session and keeps the record current. The core is those rules and the tools around them:

- **An agent that starts informed.** A short written process (`AGENTS.md`) and a record of what the project is (`PROJECT.md`) load at the start of every session. The first session is a conversation: the agent asks what you're doing and writes it down.
- **A plan that lives in the repo.** `PLAN.md`, with `plan.py` to change it, a numbered plan page per item, and `DONE.md` for what's finished.
- **Numbers that are calculated, not guessed.** Put a formula under a markdown table and a script computes the columns.
- **Documents that stay consistent.** `/consistency` reads across your documents and reports where they contradict each other; `/fix-consistency` walks through the findings with you.
- **Changes you can undo.** Every material change is its own small commit; a pre-commit check refuses a stale table, a broken link or a failing test.
- **A way of working that spreads.** Each project's copy is pinned to a version of its upstream; newer versions come in without overwriting your own edits, improvements go back upstream, and any project can be the starting point for others.
- **A written contract** ([.hemvist/contract.md](.hemvist/contract.md)) of what a tool such as the desktop app may rely on, so the app and the core can change separately.

The desktop app that creates, tracks and opens projects is its own repository: [hemvist-app](https://github.com/rasmusgiotasandersson/hemvist-app). Everything here works without it.

## The easy way: let your agent do it

You do not need to know git or use a terminal. Open an AI coding agent you already have (Claude Code, Codex, Antigravity and others) in an empty folder, give it the address of this repository and say: **"Start a Hemvist project from this: read SETUP.md."** It tells you what it needs to install and why, asks for your yes, installs it and makes the project. Windows is used through WSL (a Linux that runs inside Windows). The rest of this page is the same thing by hand.

## Or by hand: before you start

You need three things on your computer. By hand, you install them yourself; each has its own guide for every operating system, and these are the usual commands from them:

- **git**, to keep the history.
- [**uv**](https://docs.astral.sh/uv/), which runs the core's Python scripts the same way on every OS and brings the Python version they need, so you do not install Python separately.
- **An AI coding agent** that reads `AGENTS.md`, such as [Claude Code](https://claude.com/claude-code).

| | Windows (through WSL) | macOS | Linux |
|---|---|---|---|
| git ([guide](https://git-scm.com/downloads)) | inside WSL, as on Linux (usually already there) | run `git --version` in Terminal and accept the offer to install Apple's tools, or `brew install git` | your package manager, for example `sudo apt install git` or `sudo dnf install git` |
| uv ([guide](https://docs.astral.sh/uv/getting-started/installation/)) | inside WSL, as on Linux | `brew install uv` | `curl -LsSf https://astral.sh/uv/install.sh \| sh` |

Check with `git --version` and `uv --version` in a new terminal window. **Windows is used through [WSL](https://learn.microsoft.com/windows/wsl/install)**, a Linux that runs inside Windows: run `wsl --install` once, open its terminal, and follow the Linux column there.

## Start a project

No account anywhere is needed: a project starts and works on your own computer, and an upstream is any git address (GitHub, GitLab, Codeberg, a server of your own, or a folder). A host is worth having for backup, sharing and review, and never required.

With the [Hemvist app](https://github.com/rasmusgiotasandersson/hemvist-app), **New project** on its home view does this for you. Without it, clone this repo under your project's name, then run the script inside it. The commands are the same on every OS. For a project called `my-project`:

```bash
git clone <address of this repo> my-project
cd my-project
uv run new_project.py
```

The script turns that clone into a project. It checks that git, uv and an AI coding agent are installed (and tells you where to get any that are missing), then asks you to confirm. Then open the project in the app, or start your agent in the folder and say hello.

Claude Code loads the rules automatically and has the `/consistency` commands; other agents are pointed to the rules from the project's own `AGENTS.md`.

What the script does to the clone: the reusable parts (the core) stay in `.hemvist/`, pinned at the version you cloned, and the project gets starter files of its own (`PROJECT.md`, `AGENTS.md` and a few more). The clone's git history is replaced by a new one that starts with your project, so your project's log shows only your work. The history of this repo, the project's upstream, is fetched into the same repo as a separate remote, so you can read it with `git log upstream/main` (or the upstream's own branch name) without it ever appearing in your log or being pushed to your project's own remote. The script refuses to run in a clone with uncommitted changes or unpushed commits, or in the upstream's own repository.

If you clone an existing project on another machine, run `uv run .hemvist/bootstrap.py` once in it to enable its pre-commit hook.

The core was developed and tested on macOS. Everything in it is standard-library Python run by uv, so Linux and WSL are expected to work, but they have not been tried.

## Keep it current, and improve it

The Hemvist app keeps every project's core at its upstream's latest version on its own. Without it, a project stays on the core version it was created from until you move it. Run these from the project folder:

```bash
uv run .hemvist/update.py            # take the upstream's latest version of the core
uv run .hemvist/update.py <version>  # or a specific tag, branch or commit of the upstream
uv run .hemvist/contribute.py        # send an improvement you made to .hemvist/ back
```

`update.py` applies the changes between your version and the new one to `.hemvist/` and commits them as one commit in your log. Edits you made in `.hemvist/` are kept; if one conflicts with the update, you resolve it like any merge conflict. The upstream's address and version are recorded in `.hemvist/upstream`.

Improve the core from inside a real project, when you notice something that should work better: change it in `.hemvist/` in a commit of its own (the pre-commit hook refuses a commit that mixes `.hemvist/` with project files), then run `contribute.py`. It applies your `.hemvist/` commits, with their messages, to a branch cut from the upstream's latest version and pushes it, so you need permission to push to the upstream's repo; the branch is then merged into the upstream's base branch (an agent asked to contribute does that itself and reports the commit). For an upstream on GitHub it opens a pull request instead, from a fork unless the upstream is your own; GitLab and Forgejo (Codeberg, Gitea) upstreams get a merge or pull request through `glab` or `tea` when installed. With no account or write access anywhere, `uv run .hemvist/contribute.py --patch DIR` writes the same commits as patch files plus a description to send by email or chat. Only generic improvements belong in the core; anything about your project stays in the project.

## What's in this repo

This repo is laid out as a project itself. Everything reusable lives in `.hemvist/`; the root holds this repo's own files.

| Path | Role |
|---|---|
| `.hemvist/AGENTS.md` | The process rules the agent follows, tool-agnostic. |
| `.hemvist/scripts/` | `plan.py` (every change to `PLAN.md` and `DONE.md`), `task.py` (working copies), `transcripts.py` (conversations as markdown), `brief.py` (the opening briefs in `briefs/`), `eval_tables.py` (deterministic table formulas), `links.py` (rename-safe link rewriting), `check_links.py` (finds broken links), `sync_agent_context.py` (keeps the rules copied into `AGENTS.md` current), `test_flow.py` (the whole workflow, end to end) and their tests. |
| `.hemvist/contract.md`, `interview.md` | What a tool may rely on (its number in `contract`), and the first conversation in a new project. |
| `.hemvist/deliverables.md` | The format of `deliverables.toml`, where a project declares what it produces. |
| `.hemvist/githooks/` | Pre-commit: broken links, stale tables and failing tests block a commit, as does a commit that mixes `.hemvist/` with project files. |
| `.hemvist/commands/` | `/consistency` and `/fix-consistency` for Claude Code. |
| `.hemvist/scripts/module.py` | Takes optional modules, each a repository of its own, into a project at a pinned commit, after a review; `design` is the first. |
| `.hemvist/skeleton/` | Files each project owns (`PROJECT.md`, `PLAN.md`, `DONE.md`, `DECISIONS.md`, its `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `pyproject.toml`, `scratch/` and the files other agents read), copied once. |
| `.hemvist/update.py`, `contribute.py` | Take core changes into a project; send improvements back. |
| `.hemvist/bootstrap.py`, `start.py`, `lib.py` | Wire a repo to the core (run by `new_project.py`), turn a folder into a project (what `new_project.py` and the app run), and the helpers the scripts share. |
| `SETUP.md` | Instructions for an agent asked to start a project for someone who knows no git. |
| `new_project.py` | Turns a fresh clone into a project, after checking the tools you need. |
| `migrate_core.py` | Moves projects from the older `.soredia/` and `.template/` layouts to `.hemvist/`, or points them at this repo's new address after it moves. |

## The name

*Hemvist* is Swedish for one's home base, and in law one's domicile: the place you legally live. Here it's your project's home, and the place its data belongs, on your own computer. Say it *HEM-vist*.

## Licence

MIT, see [LICENSE](LICENSE).
