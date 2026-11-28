#!/usr/bin/env bash
set -euo pipefail
if [[ ! -f sdais/scripts/launch.sh ]]; then
    echo "error: run sdais from a project root containing sdais/scripts/launch.sh" >&2
    exit 1
fi
exec bash sdais/scripts/launch.sh "$@"
