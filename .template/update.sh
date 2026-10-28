#!/usr/bin/env bash
# Take a newer template version into this project. Run from the project:
#   .template/update.sh            (the template's latest master)
#   .template/update.sh v1.2       (a specific tag, branch or commit of the template)
# The changes between your version and the new one are applied to .template/ as a three-way patch,
# so edits you made there are kept. Conflicts are left for you to resolve.
set -euo pipefail
. "$(dirname "$0")/lib.sh"
require_project

[ -z "$(git status --porcelain -- .template)" ] || die "Commit your changes to .template/ first."
[ -z "$(git diff --cached --name-only)" ] || die "Commit or unstage what is staged first."
ensure_remote

old="$(source_get commit)"
new="$(resolve "${1:-${TEMPLATE_REF:-master}}")" || die "No such template version: ${1:-${TEMPLATE_REF:-master}}"
short() { git rev-parse --short "$1"; }
[ "$old" != "$new" ] || { echo "Already at $(short "$new")."; exit 0; }

patch="$(git diff "$old" "$new" -- .template)" || die "Cannot compare with $(short "$old"): it is missing from the template's history."
source_set commit "$new"
git add "$SOURCE_FILE"
if [ -n "$patch" ] && ! git apply --3way --index <<<"$patch"; then
  echo >&2
  echo "Some changes conflict with your edits to .template/. Fix the files listed above, git add them," >&2
  echo "then commit. To give up instead: git reset --hard HEAD" >&2
  exit 1
fi
git commit -q --no-verify -m "Update .template to $(short "$new") (from $(short "$old"))"
echo "Updated .template/ to $(short "$new")."
