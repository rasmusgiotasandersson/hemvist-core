# Send a project's own changes to its maintainer

Scope: core

## What it is about

In a public project nobody outside has write access, so a contributor works in a **fork** (their own copy on the host) and sends a **pull request** (a request that the maintainer adds the change). `contribute.py` does this today for changes to `.hemvist/` only, towards the core's upstream. Rasmus's call (2026-12-20): maintainer modes need the same route for a project's own files. Related: [#47](47-working-together-rules.md), [#48](48-mode-aware-finish.md).

## What will change

`contribute.py` gets a mode that sends a project's own commits to the project's maintainer, with the same host support as now (`gh`, `glab`, `tea`, or a pushed branch with the text, or `--patch DIR`). It refuses to mix `.hemvist/` and project files in one request, as the hook already does for commits.

## How it will be checked

`test_contribute_host.py`, and `test_flow.py` with a contributor's clone sending a change to a bare stand-in for the maintainer's repo.

## Needs deciding

Where the project's maintainer address comes from: the project's `origin`, since a contributor's clone is of it. Proposed.

## Outcome

Done as planned, in the core commit `9f0918e`. `contribute.py --project` sends a project's own commits to its `origin`: the branch is cut from the default branch asked of `origin` (`PROJECT_REF` names another), the commits not yet in it that leave `.hemvist/` alone are applied with their messages, and the host handling is the existing one (fork and pull request on GitHub, a branch and a merge or pull request through `glab` or `tea`, a pushed branch elsewhere, `--patch DIR` for files). A commit mixing `.hemvist/` with project files is refused; one touching only `.hemvist/` is left to the core's own route. There is no record of what was sent (the core mode keeps one): the maintainer's branch is the record, and a commit that has landed there already is skipped. `lib.default_branch` takes an optional address for this. Four tests in `test_contribute_host.py` run it against a local bare origin. The process rules name the route for contributors without write access. The project's `origin` as the maintainer's address is as proposed.
