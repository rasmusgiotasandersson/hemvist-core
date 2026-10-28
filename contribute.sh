#!/usr/bin/env bash
# Send improvements you committed to .template/ back to the template. Run from the project: .template/contribute.sh
# The template is the repo this project was created from (git config template.url).
# Today that is a local clone: your commits are pushed there as a new branch, and you merge it.
# If the template is ever hosted on GitHub, a github.com url makes this fork it and open a pull
# request instead (needs the GitHub CLI, signed in with `gh auth login`). That path is untested.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

URL="${TEMPLATE_URL:-$(git config --get template.url || true)}"
[ -n "$URL" ] || { echo "Unknown template location. Run: git config template.url /path/to/project-template" >&2; exit 1; }
[ -z "$(git status --porcelain -- .template)" ] || { echo "Commit your changes to .template/ first." >&2; exit 1; }
BRANCH="contrib/$(date +%Y%m%d-%H%M%S)"

case "$URL" in
  *github.com*)
    command -v gh >/dev/null || { echo "The GitHub CLI is needed: https://cli.github.com, then run: gh auth login" >&2; exit 1; }
    REPO="$(echo "$URL" | sed -E 's#^.*github\.com[:/]##; s#\.git$##')"
    LOGIN="$(gh api user -q .login)"
    gh repo fork "$REPO" --clone=false >/dev/null 2>&1 || true   # no-op if you already have a fork
    git subtree push --prefix=.template "${FORK_URL:-https://github.com/$LOGIN/${REPO#*/}}" "$BRANCH"
    gh pr create --repo "$REPO" --head "$LOGIN:$BRANCH" --base master --fill ;;
  *)
    git subtree push --prefix=.template "$URL" "$BRANCH"
    echo "Pushed branch $BRANCH to $URL. Review it there and merge it into master." ;;
esac
