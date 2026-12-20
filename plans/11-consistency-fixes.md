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

## Outcome

Done 2026-12-20 as planned: f8cf70e for the documents and a commit of its own for the contract's text, whose number stays 1 since nothing a tool relies on changed. Each finding, and what was kept deliberately, is in [scratch/consistency-resolved.md](../scratch/consistency-resolved.md). Checked by the commit hook, `test_contract.py` among its tests. The contract change is under `.hemvist/`, so it reaches projects with their next core update; the rest is this repository's own.
