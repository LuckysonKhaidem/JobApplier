#!/bin/sh
set -eu

REPO="${JOB_APPLIER_REPO:-LuckysonKhaidem/job-applier}"
REF="${JOB_APPLIER_REF:-main}"
DEST="${JOB_APPLIER_DEST:-$HOME/.agents/skills/job-applier}"
SOURCE=""
LINK_CLAUDE=1

usage() {
  cat <<'EOF'
Install the job-applier Agent Skill.

Usage:
  install.sh [options]

Options:
  --local PATH       Install from a local checkout instead of GitHub.
  --dest PATH        Install directory (default: ~/.agents/skills/job-applier).
  --repo OWNER/REPO  GitHub repository (default: LuckysonKhaidem/job-applier).
  --ref REF          Git ref to download (default: main).
  --no-claude        Do not link into ~/.claude/skills.
  -h, --help         Show this help.
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --local)
      [ "$#" -ge 2 ] || { echo "Missing value for --local" >&2; exit 1; }
      SOURCE="$2"
      shift 2
      ;;
    --dest)
      [ "$#" -ge 2 ] || { echo "Missing value for --dest" >&2; exit 1; }
      DEST="$2"
      shift 2
      ;;
    --repo)
      [ "$#" -ge 2 ] || { echo "Missing value for --repo" >&2; exit 1; }
      REPO="$2"
      shift 2
      ;;
    --ref)
      [ "$#" -ge 2 ] || { echo "Missing value for --ref" >&2; exit 1; }
      REF="$2"
      shift 2
      ;;
    --no-claude)
      LINK_CLAUDE=0
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

case "$DEST" in
  "~/"*) DEST="$HOME/${DEST#\~/}" ;;
  /*) ;;
  *) DEST="$(pwd -P)/$DEST" ;;
esac

TMP="$(mktemp -d "${TMPDIR:-/tmp}/job-applier.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

if [ -n "$SOURCE" ]; then
  SRC="$SOURCE"
else
  ARCHIVE="$TMP/skill.tar.gz"
  SRC="$TMP/src"
  mkdir -p "$SRC"
  URL="https://github.com/${REPO}/archive/${REF}.tar.gz"
  echo "Downloading $URL"
  curl -fsSL "$URL" -o "$ARCHIVE"
  tar -xzf "$ARCHIVE" -C "$SRC" --strip-components=1
fi

[ -f "$SRC/SKILL.md" ] || {
  echo "SKILL.md not found in $SRC" >&2
  exit 1
}

copy_skill() {
  target="$1"
  mkdir -p "$target"
  (
    cd "$SRC"
    tar -cf - \
      --exclude='.git' \
      --exclude='.git/*' \
      --exclude='.DS_Store' \
      --exclude='dist' \
      --exclude='dist/*' \
      --exclude='*.zip' \
      --exclude='*/profile.md' \
      --exclude='*/answers.md' \
      --exclude='*/preferences.md' \
      --exclude='*/applications.csv' \
      --exclude='*/shortlist-*.md' \
      .
  ) | (
    cd "$target"
    tar -xf -
  )
}

copy_skill "$DEST"

if [ "$LINK_CLAUDE" -eq 1 ]; then
  CLAUDE_PATH="$HOME/.claude/skills/job-applier"
  if [ -L "$CLAUDE_PATH" ]; then
    rm -f "$CLAUDE_PATH"
    ln -s "$DEST" "$CLAUDE_PATH"
  elif [ -d "$CLAUDE_PATH" ]; then
    copy_skill "$CLAUDE_PATH"
  elif [ -e "$CLAUDE_PATH" ]; then
    echo "Leaving existing $CLAUDE_PATH unchanged." >&2
  else
    mkdir -p "$(dirname "$CLAUDE_PATH")"
    if ! ln -s "$DEST" "$CLAUDE_PATH" 2>/dev/null; then
      copy_skill "$CLAUDE_PATH"
    fi
  fi
fi

echo "Installed job-applier to $DEST"
if [ "$LINK_CLAUDE" -eq 1 ]; then
  echo "Claude Code: $HOME/.claude/skills/job-applier"
fi
