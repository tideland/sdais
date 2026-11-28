#!/usr/bin/env bash
# Run from the target project root; the distribution may be elsewhere.
set -euo pipefail

SDAIS_VERSION="v0.14.0"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT/sdais/scripts/project.sh"

if [[ $# -ne 1 ]]; then
    echo "Usage: install.sh <project-name>" >&2
    exit 1
fi
PROJECT="$1"
validate_distribution "$ROOT"
for existing in AGENTS.md specification implementation log; do
    if [[ -e "$existing" || -L "$existing" ]]; then
        echo "error: '$existing' already exists; use update.sh for an existing project" >&2
        exit 1
    fi
done
echo "SDAIS $SDAIS_VERSION — installing: $PROJECT"

copy_application "$ROOT"
cp -pR "$ROOT/sdais/scaffold/." .
mkdir -p specification/library specification/gspec/v1 specification/tspec/v1 \
    specification/adf/v1 specification/cdf/v1 specification/proposals log
if [[ ! -f implementation/.sdais-root || -s implementation/.sdais-root ]]; then
    echo "error: scaffold did not install a zero-byte implementation/.sdais-root" >&2
    exit 1
fi
tmp=$(mktemp)
awk -v project="$PROJECT" 'NR == 1 { print "# AGENTS — " project; next } { print }' \
    AGENTS.md > "$tmp"
mv "$tmp" AGENTS.md

LOCAL_BIN="$HOME/.local/bin"
mkdir -p "$LOCAL_BIN"
cp "$ROOT/sdais.sh" "$LOCAL_BIN/sdais"
chmod +x "$LOCAL_BIN/sdais"
echo "Done: sdais/ (application), specification/, implementation/, log/, docs/, examples/."
echo "Next: write specification/gspec/v1/ or specification/tspec/v1/ and run ./sdais.sh."
if ! command -v sdais >/dev/null 2>&1; then
    echo "Note: add $LOCAL_BIN to PATH to use the sdais convenience command."
fi
