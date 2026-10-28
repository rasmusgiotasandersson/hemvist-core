#!/usr/bin/env bash
# Start a new project in one step, from your clone of this repo:
#   ./new-project.sh                    (asks for a name and where to put it)
#   ./new-project.sh my-project         (created in the current folder)
#   ./new-project.sh ~/work/my-project  (created at that path)
# Checks for git, uv and an AI coding agent (offering to install uv and Claude Code if missing),
# creates the folder, copies this template into it as .template/, and opens its workspace
# (in your browser, when run from a terminal).
set -euo pipefail

# With no arguments, ask for a name and where to put it (default: the current folder).
if [ $# -eq 0 ] && [ -r /dev/tty ]; then
  read -rp "Project name: " name </dev/tty
  read -rp "Create it in [$PWD]: " parent </dev/tty
  parent="${parent:-$PWD}"; parent="${parent/#\~/$HOME}"
  set -- "$parent/$name"
fi
[ $# -eq 1 ] && [ -n "${1##*/}" ] || { echo "Usage: new-project.sh [PATH/]PROJECT-NAME" >&2; exit 1; }
[ ! -e "$1" ] || { echo "$1 already exists." >&2; exit 1; }
# Tools. Anything that can be installed without admin rights is offered; git is explained, not installed.
ask() { local a; { read -rp "$1 [Y/n] " a </dev/tty; } 2>/dev/null || return 1; [[ "${a:-y}" =~ ^[Yy] ]]; }
export PATH="$HOME/.local/bin:$PATH"

command -v git >/dev/null || {
  case "$(uname -s)" in
    Darwin) echo "git is missing. Run: xcode-select --install   (or: brew install git), then run this again." ;;
    *)      echo "git is missing. Install it with your package manager (e.g. sudo apt install git), then run this again." ;;
  esac; exit 1; }
git subtree >/dev/null 2>&1 || [ $? -eq 129 ] || { echo "git subtree is missing; it ships with git. Reinstall git, then run this again." >&2; exit 1; }

command -v uv >/dev/null || {
  echo "uv (runs the template's Python scripts) is missing."
  ask "Install it now from astral.sh?" || { echo "Install it with: curl -LsSf https://astral.sh/uv/install.sh | sh" >&2; exit 1; }
  curl -LsSf https://astral.sh/uv/install.sh | sh; }
command -v uv >/dev/null || { echo "uv did not install. See https://docs.astral.sh/uv/" >&2; exit 1; }

if ! command -v claude >/dev/null && ! command -v codex >/dev/null && ! command -v opencode >/dev/null; then
  echo "No AI coding agent found (looked for claude, codex, opencode)."
  if ask "Install Claude Code now from claude.ai?"; then curl -fsSL https://claude.ai/install.sh | bash
  else echo "Continuing without one; install an agent that reads AGENTS.md before you start."; fi
fi

SRC="$(cd "$(dirname "$0")" && pwd)"
REF="$(git -C "$SRC" rev-parse --abbrev-ref HEAD)"
# Later updates come from where this clone came from (its origin), or from the clone itself if it has none.
UPSTREAM="$(git -C "$SRC" remote get-url origin 2>/dev/null || echo "$SRC")"

git init -q "$1" && cd "$1"
git commit -q --allow-empty -m "Start project"
git subtree add -q --prefix=.template "$SRC" "$REF" --squash
git config template.url "$UPSTREAM"   # where .template/update.sh and contribute.sh go
.template/bootstrap.sh >/dev/null
git add -A && git commit -q --no-verify -m "Bootstrap from project-template"

echo "Created $PWD. Start Claude Code in that folder to begin the interview."
exec uv run .template/workspace/server.py --open
