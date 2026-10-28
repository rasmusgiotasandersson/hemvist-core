# Shared by update.sh and contribute.sh. Sourced, not run.
# A project records where its .template/ came from in .template-source (git-config format):
#   [template] url = <address>   commit = <template commit .template/ was last synced to>

SOURCE_FILE=.template-source
source_get() { git config -f "$SOURCE_FILE" "template.$1"; }
source_set() { git config -f "$SOURCE_FILE" "template.$1" "$2"; }
die() { echo "$*" >&2; exit 1; }

require_project() {
  cd "$(git rev-parse --show-toplevel)"
  [ -f "$SOURCE_FILE" ] || die "This is not a project made from the template (no $SOURCE_FILE)."
}

# The template is a fetch-only remote. Its branches arrive as template/*, its tags under
# refs/template-tags/ (outside refs/tags/, so `git push --tags` never sends them), and nothing of it
# is pushed to the project's own origin.
ensure_remote() {
  local url; url="$(source_get url)"
  if git remote get-url template >/dev/null 2>&1; then
    git remote set-url template "$url"
  else
    git remote add template "$url"
    git config remote.template.pushurl DISABLED
    git config remote.template.tagopt --no-tags
    git config --replace-all remote.template.fetch '+refs/heads/*:refs/remotes/template/*'
    git config --add remote.template.fetch '+refs/tags/*:refs/template-tags/*'
  fi
  git fetch -q template
}

# A tag, branch or commit in the template's history -> commit id.
resolve() {
  local r
  for r in "refs/template-tags/$1" "refs/remotes/template/$1" "$1"; do
    git rev-parse -q --verify "$r^{commit}" 2>/dev/null && return 0
  done
  return 1
}
