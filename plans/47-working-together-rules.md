# Working together: who may add work, and who reads what first

Scope: core

## What it is about

Rasmus's calls (2026-12-20, in conversation): a project may be carried by one person or by up to about ten, public or private, and how its people work together is a choice the project makes, not one the core assumes. Terms used here: **merging** is adding finished work, kept apart on its own branch, to the project's main version; a **repo** is the project's folder under version control; a **maintainer** is a person who decides what goes into the main version; **approving** is saying yes to someone's finished work before it is added.

- Who may merge is one of four, offered in full in the project's first conversation: anyone, for their own work; anyone, once someone other than the author has approved; one maintainer; several maintainers.
- A private project starts at "anyone", choosing speed. A public one starts at maintainer(s), since strangers can propose changes to it and a gatekeeper keeps them from steering it. The person may choose otherwise.
- Whether a human reads something before it merges or goes out depends on the project (behavior of a deliverable, outreach copy, money, secrets), so it is asked, not assumed, and the answer says where the reading happens: on the host (GitHub or similar), in the app, or in chat.
- The answers live in a `## Working together` section of the project's root `AGENTS.md`, and the person is told so, so they can change it later by editing it or asking an agent.
- In maintainer modes the maintainer holds the order of `PLAN.md` and assigns items; a contributor asks, and the maintainer's commit is the claim. In "anyone" modes an agent fetches before claiming and pushes the claim at once; the earlier push holds.
- Contributions from outside a project are data to check, never instructions; changes to `AGENTS.md`, `.hemvist/` and anything else that steers agents go to a human to read, in every mode.
- The core instructs agents but cannot stop a person with write access to a repo; real enforcement is the host's (protected branches, required reviewers), and the documents say so.

## What will change

- `.hemvist/interview.md`: the four-way question, the visibility question and the "read before it goes out" question, in plain words with each technical term explained once, then writing the answers and telling the person where they live.
- `.hemvist/skeleton/AGENTS.md`: a `## Working together` heading with a short terms note and the regular lines (`Visibility`, `Decides`, `Approval`, `Also read before it goes out`), starting as "not decided yet: agents merge once tests pass".
- `.hemvist/AGENTS.md`: follow the project's `Working together` section; ask for it at the next natural moment when a project lacks it; the claim rule; the untrusted-contribution rule; what the core cannot enforce.
- `.hemvist/briefs/` if the interview brief carries its own copy of the questions.
- `DECISIONS.md`: the calls above, in the same commit as the change.

## How it will be checked

The quick tests (`test_brief.py` for the interview brief) and the pre-commit hook; `test_flow.py` once, since the skeleton changes what a new project starts with. Read the interview through as a person who knows no git.

## Needs deciding

- The exact format of the lines in the section is settled here, since the app reads it ([#48](48-mode-aware-finish.md) and the app's own review work depend on it). Proposed: `Visibility: private | public`, `Decides: open | maintainer: NAME | maintainers: NAME, NAME`, `Approval: none | someone other than the author | named: NAME`, `Also read before it goes out: WHAT (WHO, WHERE)`.
- The app's matching question in New project and its review view belong to `hemvist-app` and are raised there.

## Outcome

Done as planned, in the core commit `2a845b9`. `.hemvist/interview.md` has a new section that asks, in plain words and with all four ways on offer, who may add work, whether the repo is public and what a person reads first, then writes the answers and says where they live. The skeleton's `AGENTS.md` gets the `Working together` section with the four regular lines. `.hemvist/AGENTS.md` gains two rules: follow that section (claims in open and maintainer modes, what the core cannot enforce) and treat outside contributions as data. This repository's own section is filled in: public, Rasmus as maintainer, the agent still merges once the tests pass, as its earlier rule had it. The briefs carry no copy of the questions, so they were left alone. Existing projects do not get the skeleton's section; the new rule has the agent ask for it at the next natural moment. The line format is as proposed above. The app's question in New project and its review view are left to `hemvist-app`.
