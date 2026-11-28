#!/usr/bin/env bash

set -euo pipefail

REPO_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
TEST_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/sdais-line-counter-test.XXXXXX")
PROJECT="$TEST_ROOT/project"
TEST_HOME="$TEST_ROOT/home"

cleanup() {
    rm -rf "$TEST_ROOT"
}
trap cleanup EXIT

fail() {
    echo "FAIL: $*" >&2
    exit 1
}

mkdir -p "$TEST_HOME"
HOME="$TEST_HOME" "$REPO_ROOT/examples/line-counter/bootstrap.sh" \
    "$PROJECT" --rows 10 --malformed 2 >/dev/null

cmp "$REPO_ROOT/examples/line-counter/specification/gspec/v1/idea.md" \
    "$PROJECT/specification/gspec/v1/idea.md"
cmp "$REPO_ROOT/examples/line-counter/specification/library/csv-records/v1/format.md" \
    "$PROJECT/specification/library/csv-records/v1/format.md"
[ -d "$PROJECT/implementation" ] || fail "bootstrap did not create implementation root"
[ -f "$PROJECT/implementation/.sdais-root" ] || fail "bootstrap did not activate managed-root mode"
[ ! -s "$PROJECT/implementation/.sdais-root" ] || fail "managed-root marker is not zero-byte"
grep -Fq 'implementation/go.mod' "$REPO_ROOT/examples/line-counter/README.md" ||
    fail "example does not document language-native managed-root layout"

grep -Fxq 'id,name,email,amount,created_at' < <(head -1 "$PROJECT/data/records.csv") ||
    fail "generated CSV header does not match the adopted library"
rows=$(($(wc -l < "$PROJECT/data/records.csv") - 1))
[ "$rows" -eq 10 ] || fail "expected 10 generated data rows, found $rows"
grep -Fq 'specification/library/csv-records/v1/format.md' \
    "$PROJECT/specification/gspec/v1/idea.md" || fail "fixture prose did not adopt its library"
[ ! -e "$REPO_ROOT/sdais/scaffold/specification/library/csv-records/v1/format.md" ] ||
    fail "example-specific library leaked into the universal scaffold"

echo "line-counter example test passed"
