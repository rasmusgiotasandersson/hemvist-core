#!/usr/bin/env bash
# Take the latest template into this project. Run from the project: .template/update.sh
# The template comes from the repo this project was created from (git config template.url).
# Set it for an older project with: git config template.url /path/to/project-template
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

URL="${TEMPLATE_URL:-$(git config --get template.url || true)}"
[ -n "$URL" ] || { echo "Unknown template location. Run: git config template.url /path/to/project-template" >&2; exit 1; }

git subtree pull --prefix=.template "$URL" "${TEMPLATE_REF:-master}" --squash -m "Update .template from upstream"
