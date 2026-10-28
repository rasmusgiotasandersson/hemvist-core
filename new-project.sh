#!/usr/bin/env bash
# Start a new project in one step:  ~/project-template/new-project.sh my-project
# Creates the folder, wires it to this template, and opens its workspace.
set -euo pipefail

[ $# -eq 1 ] || { echo "Usage: $0 PROJECT-FOLDER" >&2; exit 1; }
T="$(cd "$(dirname "$0")" && pwd)"
[ ! -e "$1" ] || { echo "$1 already exists." >&2; exit 1; }

git init -q "$1" && cd "$1"
git commit -q --allow-empty -m "Start project"
git subtree add -q --prefix=.template "$T" "$(git -C "$T" rev-parse --abbrev-ref HEAD)" --squash
.template/bootstrap.sh
git add -A && git commit -q -m "Bootstrap from project-template"

echo "Created $PWD. Opening its workspace; in a Claude Code session here, say hi to begin the interview."
exec uv run .template/workspace/server.py --open
