#!/usr/bin/env bash
# Run from the root of a repo that has the template in .template/ (new-project.sh does this for a
# new project; run it again once in a fresh clone of an existing project to enable its hook).
# Copies the project-owned skeleton files (never overwriting), links the commands directory,
# enables the pre-commit hook and locks Python deps.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
[ -d .template/skeleton ] || { echo "No .template/skeleton: this repo has no template folder." >&2; exit 1; }

# -n: never overwrite a file the project already owns.
cp -Rn .template/skeleton/. . || true   # cp -n exits non-zero when it skips a file the project already has

mkdir -p .claude
[ -e .claude/commands ] || ln -s ../.template/commands .claude/commands

git config core.hooksPath .template/githooks
# The folder name becomes the package name, which may only hold letters, digits, - _ and .
name="$(basename "$PWD" | tr -cs 'A-Za-z0-9._-' '-' | sed 's/^[^A-Za-z0-9]*//; s/[^A-Za-z0-9]*$//')"
sed -i.bak "s/CHANGE-ME/${name:-project}/" pyproject.toml && rm pyproject.toml.bak
uv lock
echo "Done. Next: ask an agent to start — PROJECT.md holds its first task."
