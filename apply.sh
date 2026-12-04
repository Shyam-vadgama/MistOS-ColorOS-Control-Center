#!/bin/bash
set -e

ROOT="${1:?Usage: ./apply.sh /path/to/mist}"
BACKUP="$(cd "$(dirname "$0")" && pwd)"

REPOS=(
"build/soong"
"frameworks/base"
"frameworks/native"
"hardware/qcom-caf/common"
"packages/apps/Mistify"
)

for REPO in "${REPOS[@]}"; do
    NAME="${REPO//\//_}"
    DIR="$ROOT/$REPO"

    echo "Checking $REPO..."

    if [ ! -d "$DIR/.git" ] && [ ! -f "$DIR/.git" ]; then
        echo "ERROR: Repository missing: $DIR"
        exit 1
    fi

    EXPECTED=$(cat "$BACKUP/metadata/$NAME.commit")
    ACTUAL=$(git -C "$DIR" rev-parse HEAD)

    if [ "$EXPECTED" != "$ACTUAL" ]; then
        echo "ERROR: Base commit mismatch in $REPO"
        echo "Expected: $EXPECTED"
        echo "Actual:   $ACTUAL"
        echo "Stopped safely. This source needs patch compatibility checking."
        exit 1
    fi

    PATCH="$BACKUP/patches/$NAME.patch"

    if [ -s "$PATCH" ]; then
        git -C "$DIR" apply --check "$PATCH"
    fi
done

for REPO in "${REPOS[@]}"; do
    NAME="${REPO//\//_}"
    DIR="$ROOT/$REPO"
    PATCH="$BACKUP/patches/$NAME.patch"
    ARCHIVE="$BACKUP/untracked/$NAME.tar.gz"

    echo "Applying $REPO..."

    if [ -s "$PATCH" ]; then
        git -C "$DIR" apply "$PATCH"
    fi

    if [ -f "$ARCHIVE" ]; then
        tar -xzf "$ARCHIVE" -C "$DIR"
    fi
done

echo "ColorOS Control Center patches applied successfully!"
