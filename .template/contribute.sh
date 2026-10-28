#!/usr/bin/env bash
# Send improvements you committed to .template/ back to the template. Run from the project:
#   .template/contribute.sh
# Your commits that touched .template/ are applied, with their messages, to a new branch cut from the
# template's latest master and pushed. A github.com template gets a fork and a pull request (needs the
# GitHub CLI, signed in with `gh auth login`; untested). Any other address gets the branch to merge.
set -euo pipefail
. "$(dirname "$0")/lib.sh"
require_project

[ -z "$(git status --porcelain -- .template)" ] || die "Commit your changes to .template/ first."
ensure_remote
url="$(source_get url)"; base="${TEMPLATE_REF:-master}"
tip="$(resolve "$base")" || die "The template has no '$base' branch."

# What to send: commits that changed .template/ (not updates), after the last contribution.
since="$(git rev-parse -q --verify refs/template/contributed || true)"
commits=()
while read -r c; do
  [ -n "$c" ] || continue
  files="$(git diff-tree --root --no-commit-id --name-only -r "$c")"
  grep -qx "$SOURCE_FILE" <<<"$files" && continue
  if grep -qv '^\.template/' <<<"$files"; then
    die "Commit $(git log -1 --format='%h %s' "$c") changes .template/ and other files. Split it so the template part stands alone."
  fi
  commits+=("$c")
done < <(git log --reverse --no-merges --format=%H ${since:+$since..}HEAD -- .template)
[ "${#commits[@]}" -gt 0 ] || { echo "No new commits to .template/ to send."; exit 0; }

branch="contrib/$(date +%Y%m%d-%H%M%S)"
wt="$(mktemp -d)/wt"
git worktree add -q -b "$branch" "$wt" "$tip"
trap 'git worktree remove --force "$wt" 2>/dev/null || true; git branch -qD "$branch" 2>/dev/null || true' EXIT

sent=0
for c in "${commits[@]}"; do
  if ! git diff "$c^" "$c" -- .template | git -C "$wt" apply --3way --index; then
    die "Commit $(git log -1 --format='%h %s' "$c") does not apply to the template's latest version. Run .template/update.sh first, then try again."
  fi
  git -C "$wt" diff --cached --quiet && continue   # already in the template
  git -C "$wt" commit -q --no-verify -C "$c"
  sent=$((sent + 1))
done
[ "$sent" -gt 0 ] || { git update-ref refs/template/contributed HEAD; echo "Everything is already in the template."; exit 0; }

case "$url" in
  *github.com*)
    command -v gh >/dev/null || die "The GitHub CLI is needed: https://cli.github.com, then run: gh auth login"
    repo="$(sed -E 's#^.*github\.com[:/]##; s#\.git$##' <<<"$url")"
    login="$(gh api user -q .login)"
    gh repo fork "$repo" --clone=false >/dev/null 2>&1 || true   # no-op if you already have a fork
    git -C "$wt" push -q "${FORK_URL:-https://github.com/$login/${repo#*/}}" "$branch"
    gh pr create --repo "$repo" --head "$login:$branch" --base "$base" --fill ;;
  *)
    git -C "$wt" push -q "$url" "$branch"
    echo "Pushed $sent commit(s) as branch $branch to $url. Review it there and merge it into $base." ;;
esac
git update-ref refs/template/contributed HEAD
