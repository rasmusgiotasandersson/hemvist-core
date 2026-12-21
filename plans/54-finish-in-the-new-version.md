# #54 Finish an update with the new version's own step

Scope: core

## What this is about

`update.py` applies a core update and then runs its finish step (starter files, the preload in `AGENTS.md`, and since [#53](53-conversations-stay-local.md) keeping `transcripts/` out of the repository). It ran its own finish step, the one of the version being replaced, so whatever a new version adds to that step only took effect one update later. Found on 2026-12-21, when projects updated to #53 kept tracking `transcripts/`.

## What will change

`apply_update` hands the finish step to the new version's `update.py --finish OLD NEW`, and falls back to its own when that fails.

## How it is checked

`test_flow.py` and the quick tests. In the projects already on #53's version, `update.py --finish` is run once by hand.

## Outcome

Done as planned in 59099b9: `apply_update` runs the new version's `update.py --finish OLD NEW` (its output goes where the update's own talk goes, so `--auto` keeps standard output for its JSON) and falls back to its own finish step when that fails. Checked with the quick tests and `test_flow.py`, which failed once without a message and passed on the next run. The projects already on #53's version had `update.py --finish` run once by hand, so they keep `transcripts/` out now rather than at their next update.
