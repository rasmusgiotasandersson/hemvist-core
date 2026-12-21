# #54 Finish an update with the new version's own step

Scope: core

## What this is about

`update.py` applies a core update and then runs its finish step (starter files, the preload in `AGENTS.md`, and since [#53](53-conversations-stay-local.md) keeping `transcripts/` out of the repository). It ran its own finish step, the one of the version being replaced, so whatever a new version adds to that step only took effect one update later. Found on 2026-12-21, when projects updated to #53 kept tracking `transcripts/`.

## What will change

`apply_update` hands the finish step to the new version's `update.py --finish OLD NEW`, and falls back to its own when that fails.

## How it is checked

`test_flow.py` and the quick tests. In the projects already on #53's version, `update.py --finish` is run once by hand.
