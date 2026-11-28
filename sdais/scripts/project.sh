#!/usr/bin/env bash

validate_distribution() {
    local root="$1" entry
    for entry in sdais/agents sdais/scaffold sdais/scripts sdais/tests docs examples; do
        if [[ ! -d "$root/$entry" ]]; then
            echo "error: incomplete distribution; missing $entry" >&2
            return 1
        fi
    done
    for entry in README.md CHANGELOG.md LICENSE SDAIS.md Makefile \
        sdais/scaffold/AGENTS.md install.sh update.sh sdais.sh; do
        if [[ ! -f "$root/$entry" ]]; then
            echo "error: incomplete distribution; missing $entry" >&2
            return 1
        fi
    done
}

copy_application() {
    local root="$1" entry
    if [[ "$(pwd -P)" == "$(cd "$root" && pwd -P)" ]]; then
        return
    fi
    mkdir -p sdais
    for entry in agents scaffold scripts tests; do
        cp -pR "$root/sdais/$entry" sdais/
    done
    for entry in README.md CHANGELOG.md LICENSE SDAIS.md Makefile install.sh update.sh sdais.sh; do
        cp -p "$root/$entry" "$entry"
    done
    cp -pR "$root/docs" "$root/examples" .
}
