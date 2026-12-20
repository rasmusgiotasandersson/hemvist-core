# Consistency fixes of 2026-12-20

Scope: project

## What it is about

Rasmus asked (2026-12-20) for both Hemvist repositories to be checked for internal consistency and for suitable fixes to be made or suggested. This item fixes the findings in this repository's own documents; the app's are fixed by #65 in `hemvist-app`.

## What will change

`README.md`, `PROJECT.md`, `DECISIONS.md` and `.hemvist/contract.md`. The contract's change is to its text only (where a module's `module.toml` sits), so its number stays; it goes in a commit of its own, since `.hemvist/` and the root never share one.

## How it will be checked

The pre-commit hook (links, quick tests, `test_contract.py`).

## Needs deciding

Nothing new: the Windows change applies Rasmus's call of 2026-12-20 to scrap native Windows, made for the app, to the core's README, whose own easy route already says WSL.
