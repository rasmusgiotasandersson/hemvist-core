#!/usr/bin/env bash
# Run from the root of a new repo, after adding this template as a
# subtree at .template/:
#   git subtree add --prefix=.template ~/project-template master --squash
#   .template/bootstrap.sh
# Copies the project-owned skeleton files (never overwriting), links the
# commands directory, enables the pre-commit hook and locks Python deps.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
[ -d .template/skeleton ] || { echo "No .template/skeleton: add the subtree first." >&2; exit 1; }

# -n: never overwrite a file the project already owns.
cp -Rn .template/skeleton/. .

mkdir -p .claude
[ -e .claude/commands ] || ln -s ../.template/commands .claude/commands

git config core.hooksPath .template/githooks
sed -i.bak "s/CHANGE-ME/$(basename "$PWD")/" pyproject.toml && rm pyproject.toml.bak
uv lock
echo "Done. Next: ask an agent to start — PROJECT.md holds its first task."
