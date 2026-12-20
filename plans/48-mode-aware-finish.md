# `task.py finish` follows the project's working-together mode

Scope: core

## What it is about

Once a project states who may add work to its main version (see [#47](47-working-together-rules.md)), `task.py finish --merge` must respect it. Terms: **merging** is adding finished work, kept on its own branch, to the main version; **pushing** is sending a branch to the project's shared copy.

## What will change

- `task.py` reads the `Working together` section. With `Decides: open` and no approval it behaves as now. With approval by someone other than the author, or a maintainer mode, `finish` still rebases and runs the tests, then pushes the branch `task/NAME` and says who has to approve; `--merge` is refused for a person not named as an approver.
- `.hemvist/contract.md` says what a tool may read from the section and how `finish` answers in each mode; its number goes up if the answers change, and `test_contract.py` changes in the same commit.
- Tests in `test_task.py` for each mode.

## How it will be checked

`test_task.py`, `test_contract.py`, then `test_flow.py`.

## Needs deciding

Who counts as the current person: `git config user.name` against the names in the section. Proposed, since that is what the core already uses to name people.
