#!/usr/bin/env bash
# Start a new project in one step, from a clone of this repo:
#   ./new-project.sh                    (asks for a name and where to put it)
#   ./new-project.sh my-project         (created in the current folder)
#   ./new-project.sh ~/work/my-project  (created at that path)
# It also runs straight from GitHub, which fetches the template instead of using a clone:
#   curl -fsSL https://raw.githubusercontent.com/OWNER/project-template/master/new-project.sh | bash -s -- my-project
# Creates the folder, wires it to the template and opens its workspace.
# TEMPLATE_URL and TEMPLATE_REF override where the template comes from.
set -euo pipefail

TEMPLATE_URL="${TEMPLATE_URL:-https://github.com/OWNER/project-template}"
TEMPLATE_REF="${TEMPLATE_REF:-master}"

# With no arguments, ask for a name and where to put it (default: the current folder).
if [ $# -eq 0 ] && [ -r /dev/tty ]; then
  read -rp "Project name: " name </dev/tty
  read -rp "Create it in [$PWD]: " parent </dev/tty
  parent="${parent:-$PWD}"; parent="${parent/#\~/$HOME}"
  set -- "$parent/$name"
fi
[ $# -eq 1 ] && [ -n "${1##*/}" ] || { echo "Usage: new-project.sh [PATH/]PROJECT-NAME" >&2; exit 1; }
[ ! -e "$1" ] || { echo "$1 already exists." >&2; exit 1; }
command -v git >/dev/null || { echo "git is needed: https://git-scm.com/downloads" >&2; exit 1; }
git subtree >/dev/null 2>&1 || [ $? -eq 129 ] || { echo "git subtree is needed (it ships with git; reinstall git)." >&2; exit 1; }
command -v uv >/dev/null || { echo "uv is needed. Install it with: curl -LsSf https://astral.sh/uv/install.sh | sh" >&2; exit 1; }

# Run from a clone, use that clone; run piped from curl, fetch from GitHub.
SRC="$TEMPLATE_URL"
if [ -f "$(dirname "$0")/bootstrap.sh" ]; then
  SRC="$(cd "$(dirname "$0")" && pwd)"; TEMPLATE_REF="$(git -C "$SRC" rev-parse --abbrev-ref HEAD)"
fi

git init -q "$1" && cd "$1"
git commit -q --allow-empty -m "Start project"
git subtree add -q --prefix=.template "$SRC" "$TEMPLATE_REF" --squash
.template/bootstrap.sh >/dev/null
git add -A && git commit -q -m "Bootstrap from project-template"

echo "Created $PWD. Opening its workspace; start Claude Code in that folder to begin the interview."
exec uv run .template/workspace/server.py --open
