#!/usr/bin/env bash
# Take the latest template into this project. Run from the project: .template/update.sh
# TEMPLATE_REPO (OWNER/NAME) or TEMPLATE_URL override where it comes from.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

TEMPLATE_REPO="${TEMPLATE_REPO:-OWNER/project-template}"   # keep in step with new-project.sh
TEMPLATE_URL="${TEMPLATE_URL:-https://github.com/$TEMPLATE_REPO}"

git subtree pull --prefix=.template "$TEMPLATE_URL" master --squash -m "Update .template from upstream"
