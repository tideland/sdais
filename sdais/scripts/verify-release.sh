#!/usr/bin/env bash

set -euo pipefail

fail() {
    echo "FAIL: $*" >&2
    exit 1
}

checksum() {
    if command -v shasum >/dev/null 2>&1; then
        shasum -a 256 "$1" | awk '{print $1}'
    else
        sha256sum "$1" | awk '{print $1}'
    fi
}

if [ "$#" -ne 1 ]; then
    echo "Usage: sdais/scripts/verify-release.sh <sdais-vX.Y.Z.tgz>" >&2
    exit 1
fi

ARCHIVE_INPUT=$1
[ -f "$ARCHIVE_INPUT" ] || fail "archive not found: $ARCHIVE_INPUT"
ARCHIVE_DIR=$(cd "$(dirname "$ARCHIVE_INPUT")" && pwd)
ARCHIVE="$ARCHIVE_DIR/$(basename "$ARCHIVE_INPUT")"
ARCHIVE_NAME=$(basename "$ARCHIVE")
[[ "$ARCHIVE_NAME" =~ ^sdais-(v[0-9]+\.[0-9]+\.[0-9]+)\.tgz$ ]] ||
    fail "archive name must be sdais-vX.Y.Z.tgz: $ARCHIVE_NAME"
VERSION=${BASH_REMATCH[1]}

VERIFY_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/sdais-release-verify.XXXXXX")
LISTING="$VERIFY_ROOT/listing.txt"
EXTRACTED="$VERIFY_ROOT/extracted"
PROJECT="$VERIFY_ROOT/project"
LEGACY_PROJECT="$VERIFY_ROOT/legacy-project"
TEST_HOME="$VERIFY_ROOT/home"

cleanup() {
    rm -rf "$VERIFY_ROOT"
}
trap cleanup EXIT

tar -tzf "$ARCHIVE" > "$LISTING"

while IFS= read -r entry; do
    clean=${entry#./}
    [ -n "$clean" ] || continue
    case "/$clean/" in
        *'/../'*) fail "archive contains path traversal: $entry" ;;
    esac
    [[ "$clean" != /* ]] || fail "archive contains absolute path: $entry"
    case "$clean" in
        README.md|CHANGELOG.md|LICENSE|SDAIS.md|Makefile|install.sh|update.sh|sdais.sh|\
        docs|docs/|docs/*|sdais|sdais/|sdais/agents/*|sdais/scaffold/*|sdais/scripts/*|sdais/tests/*|\
        examples|examples/|examples/*) ;;
        *) fail "unexpected archive entry: $entry" ;;
    esac
    case "/$clean/" in
        *'/sdais/library/'*) fail "archive contains legacy project library content: $entry" ;;
    esac
done < "$LISTING"

for required in README.md CHANGELOG.md LICENSE SDAIS.md install.sh update.sh \
                sdais.sh sdais/scaffold/AGENTS.md \
                sdais/scripts/install.sh sdais/scripts/update.sh sdais/scripts/launch.sh \
                sdais/scripts/migrate-layout.sh sdais/tests/test-agent-protocol.sh \
                sdais/scaffold/implementation/.sdais-root \
                sdais/agents/semantic-auditor.md \
                sdais/scaffold/specification/rsf/v1/fr-0000-template.md; do
    grep -Fxq "$required" "$LISTING" || fail "archive is missing $required"
done

mkdir -p "$EXTRACTED" "$PROJECT" "$LEGACY_PROJECT" "$TEST_HOME"
tar -xzf "$ARCHIVE" -C "$EXTRACTED"
bash -n "$EXTRACTED/install.sh" "$EXTRACTED/update.sh" "$EXTRACTED/sdais.sh"

grep -Fq -- "- **Version:** $VERSION" "$EXTRACTED/SDAIS.md" ||
    fail "archive specification version does not match its filename"
grep -Fq -- "SDAIS_VERSION=\"$VERSION\"" "$EXTRACTED/sdais/scripts/install.sh" ||
    fail "archive installer version does not match its filename"
grep -Fq -- "SDAIS_VERSION=\"$VERSION\"" "$EXTRACTED/sdais/scripts/update.sh" ||
    fail "archive updater version does not match its filename"

(
    cd "$PROJECT"
    HOME="$TEST_HOME" "$EXTRACTED/install.sh" "Release Verification" >/dev/null
)
[ -d "$PROJECT/specification/library" ] || fail "fresh install did not create specification/library"
[ -f "$PROJECT/implementation/.sdais-root" ] ||
    fail "fresh install did not activate managed implementation root"
[ ! -s "$PROJECT/implementation/.sdais-root" ] ||
    fail "managed-root marker is not zero-byte"
[ -d "$PROJECT/log" ] || fail "fresh install did not create log/"
[ -d "$PROJECT/sdais/scripts" ] || fail "fresh install did not copy application scripts"
[ ! -e "$PROJECT/sdais/rsf" ] || fail "fresh install left specifications inside application"

mkdir -p "$PROJECT/specification/library/example/v1" \
         "$PROJECT/specification/library/example/v2"
printf 'release sentinel v1\n' > "$PROJECT/specification/library/example/v1/contract.md"
printf 'release sentinel v2\n' > "$PROJECT/specification/library/example/v2/contract.md"
V1_BEFORE=$(checksum "$PROJECT/specification/library/example/v1/contract.md")
V2_BEFORE=$(checksum "$PROJECT/specification/library/example/v2/contract.md")
mkdir -p "$PROJECT/implementation/internal/example"
printf 'module release.test/example\n' > "$PROJECT/implementation/go.mod"
printf 'package example\n' > "$PROJECT/implementation/internal/example/example.go"
MARKER_BEFORE=$(checksum "$PROJECT/implementation/.sdais-root")
IMPL_MOD_BEFORE=$(checksum "$PROJECT/implementation/go.mod")
IMPL_SOURCE_BEFORE=$(checksum "$PROJECT/implementation/internal/example/example.go")

CUSTOM_TEXT='ReleaseVerifier — preserve this custom agent extension.'
CUSTOM_TMP="$VERIFY_ROOT/custom-agents.tmp"
awk -v custom="$CUSTOM_TEXT" '
    /<!-- END: Custom Agents Extension -->/ { print custom }
    { print }
' "$PROJECT/AGENTS.md" > "$CUSTOM_TMP"
mv "$CUSTOM_TMP" "$PROJECT/AGENTS.md"

(
    cd "$PROJECT"
    HOME="$TEST_HOME" "$EXTRACTED/update.sh" --from v0.0.0 >/dev/null
)

[ "$V1_BEFORE" = "$(checksum "$PROJECT/specification/library/example/v1/contract.md")" ] ||
    fail "update changed project library v1"
[ "$V2_BEFORE" = "$(checksum "$PROJECT/specification/library/example/v2/contract.md")" ] ||
    fail "update changed project library v2"
[ "$MARKER_BEFORE" = "$(checksum "$PROJECT/implementation/.sdais-root")" ] ||
    fail "update changed managed-root marker"
[ "$IMPL_MOD_BEFORE" = "$(checksum "$PROJECT/implementation/go.mod")" ] ||
    fail "update changed implementation manifest"
[ "$IMPL_SOURCE_BEFORE" = "$(checksum "$PROJECT/implementation/internal/example/example.go")" ] ||
    fail "update changed implementation source"
grep -Fq "$CUSTOM_TEXT" "$PROJECT/AGENTS.md" ||
    fail "update did not preserve the Custom Agents Extension"

diff -qr "$EXTRACTED/sdais/agents" "$PROJECT/sdais/agents" >/dev/null
diff -qr "$EXTRACTED/sdais/scaffold/specification/rsf" "$PROJECT/specification/rsf" >/dev/null
diff -qr "$EXTRACTED/sdais/scaffold/specification/trs" "$PROJECT/specification/trs" >/dev/null
cmp "$EXTRACTED/SDAIS.md" "$PROJECT/SDAIS.md"

(
    cd "$LEGACY_PROJECT"
    HOME="$TEST_HOME" "$EXTRACTED/install.sh" "Release Legacy Verification" >/dev/null
)
rm -rf "$LEGACY_PROJECT/implementation"
mkdir -p "$LEGACY_PROJECT/internal/example"
printf 'module release.test/legacy\n' > "$LEGACY_PROJECT/go.mod"
printf 'package example\n' > "$LEGACY_PROJECT/internal/example/example.go"
LEGACY_MOD_BEFORE=$(checksum "$LEGACY_PROJECT/go.mod")
LEGACY_SOURCE_BEFORE=$(checksum "$LEGACY_PROJECT/internal/example/example.go")
(
    cd "$LEGACY_PROJECT"
    HOME="$TEST_HOME" "$EXTRACTED/update.sh" --from v0.12.2 >/dev/null
)
[ ! -e "$LEGACY_PROJECT/implementation" ] ||
    fail "update activated managed root in unmarked legacy project"
[ "$LEGACY_MOD_BEFORE" = "$(checksum "$LEGACY_PROJECT/go.mod")" ] ||
    fail "update changed legacy manifest"
[ "$LEGACY_SOURCE_BEFORE" = "$(checksum "$LEGACY_PROJECT/internal/example/example.go")" ] ||
    fail "update changed legacy source"

echo "Release archive verified: $ARCHIVE_NAME"
echo "  entries: $(wc -l < "$LISTING" | tr -d ' ')"
echo "  SHA-256: $(checksum "$ARCHIVE")"
