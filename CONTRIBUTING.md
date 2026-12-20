# Contributing

This repository is Hemvist core: the rules, scripts, hook, commands, modules and starter files every Hemvist project carries a copy of in `.hemvist/`. The desktop app is [hemvist-app](https://github.com/rasmusgiotasandersson/hemvist-app).

- **The easiest route is from a project.** Change `.hemvist/` in a commit of its own in a project that carries the core, then run `uv run .hemvist/contribute.py`: it sends your `.hemvist/` commits here as a pull request. Only form travels: a process rule, a script fix, a command. Anything naming a project's domain, documents or people stays in the project.
- **Directly:** open an issue or a draft pull request describing the change first, for anything beyond a small fix.
- **Checks:** the quick tests and `uv run .hemvist/scripts/test_flow.py`, as in [PROJECT.md](PROJECT.md), "Verifying a change". The commit hook runs the quick ones.
- **The contract:** a change to what [.hemvist/contract.md](.hemvist/contract.md) promises raises `.hemvist/contract` and lands with its test in the same commit.
- A commit changes `.hemvist/` or the root, never both. One logical change per commit, with a plain message.
- One maintainer, Rasmus Andersson, decides what is merged. Contributions are licensed under the repository's [MIT licence](LICENSE).
