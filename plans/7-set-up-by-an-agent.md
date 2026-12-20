# Setting the core up by an agent, for people who are not developers

Scope: project

## What it is about

The core is used without the desktop app by people who work with an agent in a terminal or editor. Starting a project from it asks for git and uv and a few commands. The app repository now gives an agent instructions to do all of that for a person ([#63](https://github.com/rasmusgiotasandersson/hemvist-app) in the app's plan, `SETUP.md` there); the core needs the same for its own route.

## What will change

`SETUP.md` in this repository's root, for an agent asked to start a project from the core: install git and uv with the person's yes (Windows through WSL, as the app's decision of 2026-12-20), clone this repository under the project's name, run `new_project.py` answering its confirmation, and start working in the folder. The README and `AGENTS.md` point to it. This repository's root is its own content, so nothing under `.hemvist/` changes.

## How it will be checked

The clone and `new_project.py` steps are run on this Mac against a local clone, with the confirmation piped in. Installing git and uv on clean machines is not checked here.

## Needs deciding

Nothing.

## Outcome

`SETUP.md` at the root of this repository tells an agent how to start a project from the core for a person who knows no git: behave plainly and ask a yes before each install, install git and uv (Windows through WSL), ask the project's name, clone, run `new_project.py` with its confirmation piped in (`echo y |`), then begin the first conversation. The README leads with this route and `AGENTS.md` points a fresh agent to it. Checked on this Mac: a clone of the branch turned into a project with `echo y | uv run new_project.py`, which made the first commit and the starter files. Not checked: clean machines, Linux and WSL. Nothing under `.hemvist/` changed.
