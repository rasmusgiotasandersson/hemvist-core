#!/usr/bin/env bash
# Send improvements you committed to .template/ upstream as a pull request.
# Run from the project: .template/contribute.sh
# Needs the GitHub CLI, signed in once with `gh auth login`. Forks the template under your account if needed.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

TEMPLATE_REPO="${TEMPLATE_REPO:-OWNER/project-template}"   # keep in step with new-project.sh

command -v gh >/dev/null || { echo "The GitHub CLI is needed: https://cli.github.com, then run: gh auth login" >&2; exit 1; }
gh auth status >/dev/null 2>&1 || { echo "Sign in first: gh auth login" >&2; exit 1; }
[ -z "$(git status --porcelain -- .template)" ] || { echo "Commit your changes to .template/ first." >&2; exit 1; }

LOGIN="$(gh api user -q .login)"
BRANCH="contrib/$(date +%Y%m%d-%H%M%S)"
gh repo fork "$TEMPLATE_REPO" --clone=false >/dev/null 2>&1 || true   # no-op if you already have a fork
FORK="${FORK_URL:-https://github.com/$LOGIN/${TEMPLATE_REPO#*/}}"

git subtree push --prefix=.template "$FORK" "$BRANCH"
gh pr create --repo "$TEMPLATE_REPO" --head "$LOGIN:$BRANCH" --base master --fill
