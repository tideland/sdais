#!/usr/bin/env bash
# Refresh application files and templates; migrate legacy specification paths.
set -euo pipefail

SDAIS_VERSION="v0.14.0"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT/sdais/scripts/project.sh"
FROM_VERSION=""
while [[ $# -gt 0 ]]; do
    case "$1" in
        --from)
            [[ $# -ge 2 ]] || { echo "error: --from requires a version" >&2; exit 1; }
            FROM_VERSION="$2"
            shift 2
            ;;
        *) echo "error: unknown argument: $1" >&2; exit 1 ;;
    esac
done
validate_distribution "$ROOT"
if [[ ! -f AGENTS.md || ! -d sdais ]]; then
    echo "error: run update.sh from an SDAIS project root (AGENTS.md and sdais/)" >&2
    exit 1
fi

# Migration checks all destination conflicts before changing project files.
bash "$ROOT/sdais/scripts/migrate-layout.sh"
echo "SDAIS — updating application to $SDAIS_VERSION${FROM_VERSION:+ (from $FROM_VERSION)}"
PROJECT=$(head -1 AGENTS.md | sed 's/^# AGENTS — //')
CUSTOM_BLOCK=$(mktemp)
tmp=$(mktemp)
trap 'rm -f "$CUSTOM_BLOCK" "$tmp"' EXIT
awk '/<!-- BEGIN: Custom Agents Extension -->/,/<!-- END: Custom Agents Extension -->/' \
    AGENTS.md > "$CUSTOM_BLOCK"

copy_application "$ROOT"
awk -v project="$PROJECT" 'NR == 1 { print "# AGENTS — " project; next } { print }' \
    "$ROOT/sdais/scaffold/AGENTS.md" > "$tmp"
awk -v block="$CUSTOM_BLOCK" '
    /<!-- BEGIN: Custom Agents Extension -->/ {
        while ((getline line < block) > 0) print line
        skip = 1; next
    }
    /<!-- END: Custom Agents Extension -->/ { skip = 0; next }
    !skip { print }
' "$tmp" > AGENTS.md

# Refresh only managed templates, including TRS, never numbered project items.
while IFS= read -r -d '' src; do
    rel="${src#"$ROOT/sdais/scaffold/"}"
    mkdir -p "$(dirname "$rel")"
    cp -p "$src" "$rel"
done < <(find "$ROOT/sdais/scaffold/specification" -type f -name '*-0000-template.md' -print0)
rm -f sdais/agents/designer.md sdais/agents/security-auditor.md sdais/agents/test-generator.md

LOCAL_BIN="$HOME/.local/bin"
if [[ -f "$LOCAL_BIN/sdais" ]]; then
    cp "$ROOT/sdais.sh" "$LOCAL_BIN/sdais"
    chmod +x "$LOCAL_BIN/sdais"
fi
echo "Done: application and templates refreshed; project specifications, logs and implementation preserved."
if [[ ! -f implementation/.sdais-root ]]; then
    echo "Legacy implementation placement remains active; no code was moved or marker created."
fi
echo "Review SDAIS.md for workflow changes introduced in $SDAIS_VERSION."
