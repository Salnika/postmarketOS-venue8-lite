#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PROJECT_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
PMAPORTS_DIR="$PROJECT_ROOT/src/pmaports-venue8"
OVERLAY_DIR="$PROJECT_ROOT/pmaports-overlay"

if [ ! -d "$PMAPORTS_DIR/.git" ]; then
	cat >&2 <<'EOF'
Missing src/pmaports-venue8.

Create it with:
  git clone https://gitlab.postmarketos.org/postmarketOS/pmaports.git src/pmaports-venue8
  cd src/pmaports-venue8
  git checkout -b venue8-lite
EOF
	exit 1
fi

cp "$PROJECT_ROOT/AGENT.md" "$PMAPORTS_DIR/AGENT.md"
cp -R "$OVERLAY_DIR"/. "$PMAPORTS_DIR"/
