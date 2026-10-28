#!/usr/bin/env bash
# Turn a fresh clone of this repo into a project:
#   git clone <address of this repo> my-project
#   cd my-project && ./new-project.sh
# The clone's own history is replaced by a new project history in which the template sits in
# .template/, pinned at the version you cloned. Later versions are taken only with
# .template/update.sh. Checks for git, uv and an AI coding agent first (offering to install uv and
# Claude Code if missing), and opens the workspace in your browser when run from a terminal.
set -euo pipefail

ask() { local a; { read -rp "$1 [y/N] " a </dev/tty; } 2>/dev/null || return 1; [[ "${a:-n}" =~ ^[Yy] ]]; }
die() { echo "$*" >&2; exit 1; }

main() {
  [ $# -eq 0 ] || die "Usage: ./new-project.sh   (run it inside a fresh clone of the template)"
  export PATH="$HOME/.local/bin:$PATH"
  C="$(cd "$(dirname "$0")" && pwd -P)"
  cd "$C"

  # Tools. Anything that can be installed without admin rights is offered; git is explained, not installed.
  command -v git >/dev/null || {
    case "$(uname -s)" in
      Darwin) die "git is missing. Run: xcode-select --install   (or: brew install git), then run this again." ;;
      *)      die "git is missing. Install it with your package manager (e.g. sudo apt install git), then run this again." ;;
    esac; }
  git subtree >/dev/null 2>&1 || [ $? -eq 129 ] || die "git subtree is missing; it ships with git. Reinstall git, then run this again."

  command -v uv >/dev/null || {
    echo "uv (runs the template's Python scripts) is missing."
    ask "Install it now from astral.sh?" || die "Install it with: curl -LsSf https://astral.sh/uv/install.sh | sh"
    curl -LsSf https://astral.sh/uv/install.sh | sh; }
  command -v uv >/dev/null || die "uv did not install. See https://docs.astral.sh/uv/"

  if ! command -v claude >/dev/null && ! command -v codex >/dev/null && ! command -v opencode >/dev/null; then
    echo "No AI coding agent found (looked for claude, codex, opencode)."
    if ask "Install Claude Code now from claude.ai?"; then curl -fsSL https://claude.ai/install.sh | bash
    else echo "Continuing without one; install an agent that reads AGENTS.md before you start."; fi
  fi

  # Only a fresh clone is turned into a project: this replaces the folder's contents and history.
  [ -f bootstrap.sh ] && [ -d skeleton ] && [ -d workspace ] || die "Run this inside a clone of the template."
  [ ! -e .template ] || die "This folder is already a project."
  UPSTREAM="$(git remote get-url origin 2>/dev/null)" || die "No 'origin' remote: clone the template first (git clone <address> my-project)."
  [ "$(cd "$UPSTREAM" 2>/dev/null && pwd -P)" != "$C" ] || die "This is the template's own repository, not a clone of it. Clone it first (git clone <address> my-project)."
  [ -z "$(git status --porcelain)" ] || die "This clone has uncommitted changes; commit or discard them first."
  [ -z "$(git log --oneline HEAD --not --remotes | head -1)" ] || die "This clone has commits that exist nowhere else; push them first."

  echo "This turns $C into a project named $(basename "$C"), at template version $(git rev-parse --short HEAD)."
  echo "The clone's git history is replaced by a new one. Updates will come from $UPSTREAM."
  ask "Continue?" || die "Nothing changed."

  # Build the project beside the clone, then swap it in.
  SHA="$(git rev-parse HEAD)"
  TMP="$(mktemp -d)"; P="$TMP/$(basename "$C")"
  git init -q "$P" && cd "$P"
  git commit -q --allow-empty -m "Start project"
  git subtree add -q --prefix=.template "$C" "$SHA" --squash
  git config template.url "$UPSTREAM"   # where .template/update.sh and contribute.sh go
  .template/bootstrap.sh >/dev/null
  git add -A && git commit -q --no-verify -m "Bootstrap from project-template"

  mkdir "$TMP/old"
  find "$C" -mindepth 1 -maxdepth 1 -exec mv {} "$TMP/old/" \;
  find "$P" -mindepth 1 -maxdepth 1 -exec mv {} "$C/" \;
  cd "$C"

  echo "Created the project in $C. Start Claude Code in that folder to begin the interview."
  exec uv run .template/workspace/server.py --open
}
main "$@"
exit
