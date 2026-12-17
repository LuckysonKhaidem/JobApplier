#!/bin/sh
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
DIST="$ROOT/dist"
NAME="job-applier"

mkdir -p "$DIST"
rm -f "$DIST/$NAME.zip"

(
  cd "$(dirname "$ROOT")"
  zip -rq "$DIST/$NAME.zip" "$(basename "$ROOT")" \
    -x '*/.git/*' \
       '*.DS_Store' \
       '*/dist/*' \
       '*/references/profile.md' \
       '*/references/answers.md' \
       '*/references/preferences.md' \
       '*/references/applications.csv' \
       '*/references/shortlist-*.md'
)

echo "Built $DIST/$NAME.zip"
