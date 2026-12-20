# Several modules in one repository

Scope: core

## What it is about

Rasmus, 2026-12-20: modules can live several in the same repository, thematically grouped. `module.py` took a repository to be one module at its root; a repository may now hold several, each in a folder named after its module.

## What will change

`module.py` finds a module at `NAME/module.toml` when the repository has one, else at the root; installs only that folder; reviews, diffs and offers an update only for it. `test_module.py` covers a grouped repository; the contract and `PROJECT.md` say so.

## How it is checked

`test_module.py`, `test_contract.py`, `test_flow.py`.

## Outcome

Done 2026-12-20. `module.py` looks for `NAME/module.toml` first and falls back to the repository's root; install, review, diff and the question of being behind all use only that folder (`git archive commit:NAME`, `git diff --relative`, tree hashes). The review answer gains `folder`. `test_module.py` has a test with two modules in one repository (8 tests); the contract and `PROJECT.md` say so. The `design` repository keeps its module at the root, which still works.
