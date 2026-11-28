#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
TEST_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/sdais-layout-test.XXXXXX")
trap 'rm -rf "$TEST_ROOT"' EXIT
TEST_HOME="$TEST_ROOT/home"
mkdir -p "$TEST_HOME"
mkdir -p "$TEST_HOME/.local/bin"
cp "$REPO_ROOT/sdais.sh" "$TEST_HOME/.local/bin/sdais"

fail() {
    echo "FAIL: $*" >&2
    exit 1
}

seed_legacy() {
    local project="$1" domain
    mkdir -p "$project/sdais/prompts" "$project/sdais/logs"
    mkdir -p "$project/scaffold/sdais/prompts"
    printf 'old scaffold\n' > "$project/scaffold/AGENTS.md"
    for domain in library gspec tspec rsf trs cdf adf props rar; do
        mkdir -p "$project/sdais/$domain/v1"
        printf 'original %s: sdais/library/v1/contract.md\n' "$domain" \
            > "$project/sdais/$domain/v1/content.md"
    done
    cat > "$project/AGENTS.md" <<'EOF'
# AGENTS — Migration Project
<!-- BEGIN: Custom Agents Extension -->
CustomAuditor — sdais/prompts/custom-auditor.md
<!-- END: Custom Agents Extension -->
EOF
    printf 'old methodology\n' > "$project/sdais/SDAIS.md"
    printf 'old managed prompt\n' > "$project/sdais/prompts/requirements-engineer.md"
    printf 'custom role\n' > "$project/sdais/prompts/custom-auditor.md"
    printf 'old transcript path=sdais/props/gspec/v1/content.md\n' > "$project/sdais/logs/run-history"
    printf 'module migration.test/legacy\n' > "$project/go.mod"
    printf 'legacy source\n' > "$project/main.go"
    printf 'binary\000sdais/library/unchanged\n' > "$project/sdais/library/v1/binary.bin"
}

PROJECT="$TEST_ROOT/legacy with spaces"
seed_legacy "$PROJECT"
cp "$PROJECT/sdais/gspec/v1/content.md" "$TEST_ROOT/original-gspec"
cp "$PROJECT/sdais/logs/run-history" "$TEST_ROOT/original-log"
cp "$PROJECT/sdais/library/v1/binary.bin" "$TEST_ROOT/original-binary"
cp "$PROJECT/main.go" "$TEST_ROOT/original-source"
chmod 444 "$PROJECT/sdais/library/v1/content.md"
(
    cd "$PROJECT"
    HOME="$TEST_HOME" "$REPO_ROOT/update.sh" --from v0.14.0 > "$TEST_ROOT/update.out"
)
for domain in library gspec tspec rsf trs cdf adf proposals rar; do
    [[ -f "$PROJECT/specification/$domain/v1/content.md" ]] ||
        fail "missing migrated $domain history"
    grep -Fq 'specification/library/v1/contract.md' \
        "$PROJECT/specification/$domain/v1/content.md" || fail "old references were not rewritten"
done
for old in library gspec tspec rsf trs cdf adf props rar logs prompts SDAIS.md; do
    [[ ! -e "$PROJECT/sdais/$old" ]] || fail "legacy '$old' remained in application"
done
[[ ! -e "$PROJECT/scaffold" ]] || fail "old application scaffold remained at root"
cmp "$TEST_ROOT/original-log" "$PROJECT/log/run-history" || fail "historical log contents changed"
cmp "$TEST_ROOT/original-binary" "$PROJECT/specification/library/v1/binary.bin" ||
    fail "binary library contents changed"
ls -l "$PROJECT/specification/library/v1/content.md" | grep -q '^-r--r--r--' ||
    fail "rewriting references changed read-only contract permissions"
cmp "$TEST_ROOT/original-source" "$PROJECT/main.go" || fail "legacy implementation moved or changed"
[[ ! -e "$PROJECT/implementation" ]] || fail "migration activated managed implementation root"
[[ -f "$PROJECT/sdais/agents/custom-auditor.md" ]] || fail "custom agent was lost"
grep -Fq 'Migration Project' "$PROJECT/AGENTS.md" || fail "project name was lost"
grep -Fq 'CustomAuditor — sdais/agents/custom-auditor.md' "$PROJECT/AGENTS.md" ||
    fail "custom extension path was not migrated"
backup=$(find "$PROJECT/log/migrations" -mindepth 1 -maxdepth 1 -type d)
[[ -n "$backup" ]] || fail "migration did not persist its backup"
cmp "$TEST_ROOT/original-gspec" "$backup/original/sdais/gspec/v1/content.md" ||
    fail "original specification history was not retained"
[[ -f "$backup/protocol.txt" ]] || fail "migration protocol is missing"
[[ -f "$backup/original/scaffold/AGENTS.md" ]] || fail "original distribution scaffold was lost"
(
    cd "$PROJECT"
    HOME="$TEST_HOME" "$REPO_ROOT/update.sh" > "$TEST_ROOT/update.out"
)
[[ $(find "$PROJECT/log/migrations" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ') == 1 ]] ||
    fail "repeat update remigrated project history"
(
    cd "$PROJECT"
    HOME="$TEST_HOME" "$TEST_HOME/.local/bin/sdais" --help > "$TEST_ROOT/help"
)
grep -Fq 'log/<run-id>' "$TEST_ROOT/help" || fail "installed convenience launcher does not work"

CONFLICT="$TEST_ROOT/conflict"
seed_legacy "$CONFLICT"
mkdir -p "$CONFLICT/specification/rsf"
printf 'destination sentinel\n' > "$CONFLICT/specification/rsf/sentinel.md"
if (cd "$CONFLICT" && HOME="$TEST_HOME" "$REPO_ROOT/update.sh") \
    > "$TEST_ROOT/conflict.out" 2>&1; then
    fail "conflicting specification destination was accepted"
fi
grep -Fq "both 'sdais/rsf' and 'specification/rsf' exist" "$TEST_ROOT/conflict.out" ||
    fail "conflict was not explicitly reported"
cmp "$TEST_ROOT/original-gspec" "$CONFLICT/sdais/gspec/v1/content.md" ||
    fail "preflight moved or rewrote files before finding a conflict"
[[ ! -e "$CONFLICT/specification/library" ]] || fail "preflight partially migrated project"
[[ ! -e "$CONFLICT/log" ]] || fail "conflict created logs or migration backups"

DUPLICATE="$TEST_ROOT/duplicate"
seed_legacy "$DUPLICATE"
mkdir -p "$DUPLICATE/sdais/proposals"
if (cd "$DUPLICATE" && HOME="$TEST_HOME" "$REPO_ROOT/update.sh") \
    > "$TEST_ROOT/conflict.out" 2>&1; then
    fail "props and proposals with the same destination were accepted"
fi
grep -Fq 'multiple legacy directories' "$TEST_ROOT/conflict.out" ||
    fail "duplicate legacy destinations were not reported"

CUSTOM="$TEST_ROOT/custom-conflict"
seed_legacy "$CUSTOM"
mkdir -p "$CUSTOM/sdais/agents"
printf 'different custom role\n' > "$CUSTOM/sdais/agents/custom-auditor.md"
if (cd "$CUSTOM" && HOME="$TEST_HOME" "$REPO_ROOT/update.sh") \
    > "$TEST_ROOT/conflict.out" 2>&1; then
    fail "conflicting custom agent was accepted"
fi
grep -Fq 'custom agent conflicts' "$TEST_ROOT/conflict.out" || fail "custom agent conflict hidden"

UNPACKED="$TEST_ROOT/unpacked-upgrade"
seed_legacy "$UNPACKED"
cp -pR "$REPO_ROOT/sdais/." "$UNPACKED/sdais/"
for entry in README.md CHANGELOG.md LICENSE SDAIS.md Makefile install.sh update.sh sdais.sh docs examples; do
    cp -pR "$REPO_ROOT/$entry" "$UNPACKED/"
done
(
    cd "$UNPACKED"
    HOME="$TEST_HOME" ./update.sh > "$TEST_ROOT/update.out"
    HOME="$TEST_HOME" ./update.sh > "$TEST_ROOT/update.out"
)
[[ -f "$UNPACKED/specification/proposals/v1/content.md" ]] ||
    fail "in-place unpack/update did not migrate proposal history"
[[ -f "$UNPACKED/sdais/agents/custom-auditor.md" ]] ||
    fail "in-place unpack/update did not retain custom agents"
[[ ! -e "$UNPACKED/sdais/prompts" && ! -e "$UNPACKED/scaffold" ]] ||
    fail "in-place unpack/update left old application directories"
cmp "$TEST_ROOT/original-log" "$UNPACKED/log/run-history" ||
    fail "in-place unpack/update changed historical logs"

echo "layout migration tests passed"
