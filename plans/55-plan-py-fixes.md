# Two bugs in plan.py: a page written before its claim, and an item given by its number

Scope: core

## What it is about

Found by Rasmus's agent on 2026-12-21 while working in several projects.

1. **A page written before its claim shifts the number.** The core's rules say to write an item's plan page first, at `plans/<number>-<name>.md`, and then add the item with `plan.py add --file`. But `add` counts the numbers in the names of `plans/` files as used, the new page's included, so the item gets one more than the page's name says, and the page has to be renamed afterwards.
2. **`--item` does not take a number.** The contract (`contract.md`) says `--item` is the item's line as `show` gave it, or its number. Every command that takes `--item` only matched the line, so `finish --item 53` answered "That item is no longer in PLAN.md".

## What will change

- `add --file plans/N-name.md`: the file being claimed is left out of the count; when its name starts with a number nothing else uses, the item takes that number. When another item or page already has it, `add` refuses and says which, rather than giving two items one number.
- Every command that takes `--item` (`move`, `edit`, `claim`, `finish`, `link`, `page`) accepts `53` or `#53`, and works with the item's line in `PLAN.md`.

## How it is checked

New tests in `test_plan.py` for both, and the core's quick tests.

## Outcome

Done as planned, in commit 38c88be. `add --file plans/N-name.md` leaves the file being claimed out of the count and gives the item N when nothing else uses that number; when an item in `PLAN.md` or `DONE.md`, or another page, already has it, `add` refuses and says so. Every `--item` accepts `53` or `#53` and is turned into the item's line before the command runs; a number not in `PLAN.md` is an error naming it. One case first written as a clash, a page named `4-` that no item uses, turned out to be free, and the test says so. Checked with two new tests in `test_plan.py`; `test_plan`, `test_contract` and `test_flow` pass.
