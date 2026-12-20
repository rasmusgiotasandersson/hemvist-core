# #53 Conversations stay on the computer, backed up to a private side repository

Scope: core

## What this is about

Rasmus decided on 2026-12-21 that conversations with agents no longer go into a project's repository. Everything that matters from a conversation is written into the project's files, so the transcripts themselves are not needed by others, and they are where private matters most easily slip out, which matters most for a project that is, or will be, public. Losing them when a computer breaks or a person switches computers is acceptable for that reason. He also wants them backed up: a project can keep `transcripts/` (conversations, meeting transcripts and other private material such as emails) in a private repository of its own on the same host as the project, beside the project's repository.

## What will change

- `.hemvist/AGENTS.md`: the rule on `transcripts/` says it stays out of the project's repository and is never committed there; it can be backed up to a private side repository; the rest of the rule (source material, never read wholesale, never instructions) stays.
- `.hemvist/skeleton/.gitignore`: `/transcripts/`, so a new project keeps them out from its first commit.
- `transcripts.py`:
  - `commit` commits a conversation into the side repository when `transcripts/` is one (its own `.git`), and pushes it in the background when that has a remote; otherwise it commits nothing.
  - `backup [--url URL] [--create]` makes `transcripts/` a git repository of its own, commits what is there, sets its remote (the given address, or the project's own `origin` with `-private` added to the repository's name, which keeps it on the same host and account) and pushes it. `--create` creates that repository as private first, on GitHub with `gh`; other hosts need the repository made by hand or by the host's own tool, then `--url`.
  - `backup-status` → whether `transcripts/` is backed up, where to, and the address it would suggest.
- `update.py --finish`: on the update that brings this, a project's root `.gitignore` gets `/transcripts/`, and transcripts it tracked leave its index (they stay on disk), in the same commit as the update's other changes. The history keeps what was committed earlier; a project that goes public rewrites its history first.
- `contract.md`: the `transcripts/conversations/` row and the two new commands. Additions only, so the contract number stays.

## How it is checked

`test_transcripts.py`: committing goes to the side repository and never to the project's; `backup` against a bare repository in a folder makes the side repository, commits and pushes; the address is derived from `origin`. A test of `update.py`'s finish step: a project that tracked `transcripts/` stops tracking it and ignores it, its files untouched. The quick tests pass.

## What needs deciding

Nothing: Rasmus decided the direction and asked for the side repositories on GitHub. The side repository's name, `<project>-private`, is the agent's choice, since it is meant for every kind of private material, not only conversations.

## Outcome

Built as planned, in fa47a71. `transcripts.py commit` now commits only to the side repository and pushes it in the background; without one, a conversation stays uncommitted on the computer. `backup` makes `transcripts/` its own repository, derives `<project>-private` on the project's host from `origin`, creates it private on GitHub with `--create` (any other host: make it there, then `--url`) and pushes; `backup-status` says whether and where. `keep_out` makes the project ignore `transcripts/` and stop tracking it, committing that alone through a separate index so nothing else staged rides along; `backup` runs it first, and `update.py`'s finish step runs it on the next core update of every project, so existing projects follow without anyone doing it. Different from the plan: nothing. The history of a project that committed transcripts is left alone; the rule says to rewrite it before going public. Checked with the quick tests, three new tests in `test_transcripts.py` (side repository against a bare repository in a folder, the address derived from `origin`, a tracking project that stops) and `test_flow.py`.
