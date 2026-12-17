#!/bin/sh
set -eu

export GH_PROMPT_DISABLED=1
export GH_NO_UPDATE_NOTIFIER=1

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$ROOT"

REPO="${JOB_APPLIER_REPO:-LuckysonKhaidem/JobApplier}"
VERSION="$(sed -n 's/^[[:space:]]*version:[[:space:]]*"\(.*\)"/\1/p' "$ROOT/SKILL.md" | head -n 1)"
TAG="${JOB_APPLIER_TAG:-v${VERSION:-1.0.1}}"
ZIP="$ROOT/dist/job-applier.zip"

if ! command -v gh >/dev/null 2>&1; then
  echo "GitHub CLI not found. Install it from https://cli.github.com/" >&2
  exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "Not logged in to GitHub. Run: gh auth login" >&2
  exit 1
fi

if [ ! -f "$ZIP" ]; then
  "$ROOT/scripts/build-release.sh"
fi

if gh repo view "$REPO" >/dev/null 2>&1; then
  if ! git remote get-url origin >/dev/null 2>&1; then
    git remote add origin "https://github.com/${REPO}.git"
  fi
  git push -u origin main
else
  gh repo create "$REPO" --public --source=. --remote=origin --push
fi

if ! git rev-parse "$TAG" >/dev/null 2>&1; then
  git tag -a "$TAG" -m "$TAG"
fi

git push origin "$TAG"

if gh release view "$TAG" --repo "$REPO" >/dev/null 2>&1; then
  echo "Release $TAG already exists."
else
  gh release create "$TAG" "$ZIP" \
    --repo "$REPO" \
    --title "$TAG" \
    --notes "Release $TAG of the job-applier Agent Skill."
fi

echo "Published https://github.com/${REPO}"
