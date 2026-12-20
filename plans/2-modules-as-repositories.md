# Modules as repositories of their own

Scope: core

## What it is about

Decided 2026-12-19 in the app's `DECISIONS.md` (the split of core and app) and agreed in conversation with Rasmus: optional modules are repositories of their own, pinned per project, instead of folders carried by every project's core. Rasmus's go on 2026-12-20.

## What will change

1. `.hemvist/scripts/module.py` and its test: `add`, `update`, `remove`, `list`, `status`. A module installs at `modules/<name>/` in the project, its pin in `modules.toml` at the project root (the project's own files, so a module commit never touches `.hemvist/`). Safeguards: a review before every install or update, applied only at the reviewed commit; capabilities the module declares in its `module.toml` checked against what it contains; links and submodules refused; a revocation list, `.hemvist/modules-revoked.toml`; no update on its own.
2. The `design` module leaves the core: its repository is `hemvist-module-design`, with the history of its folder.
3. The commit hook, `task.py`, `links.py` and `AGENTS.md` find module tests and files in `modules/`; the contract documents the new commands and where modules live.
4. Not built here: a registry index, a cooling-off period, an advisory summary of an update, automatic updates, and the hook points a module declares for what it contributes (rules, commands, briefs, checks), which the formula tables move onto later.

## How it is checked

`test_module.py` (throwaway repositories), the quick tests and `test_contract.py` through the hook, `test_flow.py`.
