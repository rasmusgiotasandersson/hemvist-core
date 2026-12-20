# Send a project's own changes to its maintainer

Scope: core

## What it is about

In a public project nobody outside has write access, so a contributor works in a **fork** (their own copy on the host) and sends a **pull request** (a request that the maintainer adds the change). `contribute.py` does this today for changes to `.hemvist/` only, towards the core's upstream. Rasmus's call (2026-12-20): maintainer modes need the same route for a project's own files. Related: [#44](44-working-together-rules.md), [#45](45-mode-aware-finish.md).

## What will change

`contribute.py` gets a mode that sends a project's own commits to the project's maintainer, with the same host support as now (`gh`, `glab`, `tea`, or a pushed branch with the text, or `--patch DIR`). It refuses to mix `.hemvist/` and project files in one request, as the hook already does for commits.

## How it will be checked

`test_contribute_host.py`, and `test_flow.py` with a contributor's clone sending a change to a bare stand-in for the maintainer's repo.

## Needs deciding

Where the project's maintainer address comes from: the project's `origin`, since a contributor's clone is of it. Proposed.
