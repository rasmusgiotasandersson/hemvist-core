# Resolved consistency findings

So the same apparent inconsistency isn't spotted, investigated and re-raised on every run. Most valuable for things judged **not** to be defects: those leave no commit behind, so without a record here they get re-discovered forever.

Treat entries as priors, not verdicts. If the situation behind one has changed, flag it again and update the entry.

Format: date, what looked wrong, what was decided, why — plus what makes it lapse, if the decision holds only for now.

---

## 2026-12-20

A check of this repository and `hemvist-app` together, fixed by [#11](../plans/11-consistency-fixes.md) here and #65 in the app. Fixed here:

- The README's by-hand route gave native Windows commands while its easy route, `SETUP.md` and the app say Windows is used through WSL only; it also said nothing installs the tools for you, beside a route where the agent does.
- `master` left in the README (`git log upstream/master`) and in `PROJECT.md` ("the upstream's latest master"), after the rename to `main` and the scripts asking the upstream for its branch.
- The README's table of what is in the repository lacked `plan.py`, `task.py`, `transcripts.py`, `brief.py`, `start.py`, the contract, `interview.md` and `SETUP.md`; `PROJECT.md` lacked `brief.py`, `briefs/` and `SETUP.md`, and its list of quick tests lacked `test_contribute_host.py`, which the hook runs.
- The README said the GitHub route always forks; `PROJECT.md` and the script fork only when the upstream is not the person's own.
- `DECISIONS.md` lacked three calls of 2026-12-20 that cover this repository too (WSL only, setup by an agent, `main`), and did not say that the item numbers in the entries carried over from the app are the app's.
- The contract said a module's `module.toml` sits at its repository's root, though a repository may now hold several modules, each in its folder.

Kept as it is, deliberately: `test_flow.py` uses `master` on purpose, to check that the scripts ask the upstream for its branch rather than assume `main`; `DECISIONS.md` keeps "off for Rasmus" in the 2026-12-10 entry on eager execution, which records how it was then.
