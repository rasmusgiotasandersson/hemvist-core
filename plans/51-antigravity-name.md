# Name Antigravity, not Gemini, as the Google agent in the docs

Scope: project

## What it is about

Rasmus's call (2026-12-21): the Google agent is called Antigravity in the documentation, not Gemini.

## What will change

`README.md` names "Antigravity" where it lists the agents a person may use (two places). The `GEMINI.md` files and the mentions of them (skeleton table in `README.md`, `migrate_core.py`) are filenames a tool looks for and stay as they are until it is known which file Antigravity reads.

## How it will be checked

Quick tests, as in `PROJECT.md`; the change is prose only.

## Needs deciding

Whether `GEMINI.md` (root and `.hemvist/skeleton/`) should become, or be joined by, the file Antigravity reads. Rasmus to say which file that is.

## Outcome

`README.md` names Antigravity in both places it lists agents. The `GEMINI.md` files are untouched, pending the question above. A first, unplanned edit of the same lines was reverted and redone through the plan and a working copy.
