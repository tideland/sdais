#!/usr/bin/env bash

set -euo pipefail

REPO_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
TEST_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/sdais-protocol-test.XXXXXX")
trap 'rm -rf "$TEST_ROOT"' EXIT

fail() {
    echo "FAIL: $*" >&2
    exit 1
}

PROJECT="$TEST_ROOT/project with spaces"
mkdir -p "$PROJECT/sdais/agents" "$PROJECT/sdais/scripts" "$TEST_ROOT/bin"
cp "$REPO_ROOT/sdais.sh" "$PROJECT/sdais.sh"
cp "$REPO_ROOT/sdais/scripts/launch.sh" "$PROJECT/sdais/scripts/launch.sh"
cp "$REPO_ROOT/sdais/agents/"*.md "$PROJECT/sdais/agents/"
export LAUNCHER="$PROJECT/sdais.sh"
export CAPTURE="$TEST_ROOT/prompt"
export PATH="$TEST_ROOT/bin:$PATH"

cat > "$TEST_ROOT/bin/mock-cli" <<'MOCK'
#!/usr/bin/env bash
set -euo pipefail
tool=$(basename "$0")
if [[ "$tool" == ollama ]]; then
    case "$1" in
        create)
            cp "$4" "$CAPTURE"
            exit "${CREATE_STATUS:-0}"
            ;;
        rm) exit "${CLEANUP_STATUS:-0}" ;;
        run) prompt=$(cat "$CAPTURE") ;;
    esac
else
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --append-system-prompt|--config|--system-instruction)
                prompt="$2"
                shift
                ;;
        esac
        shift
    done
    printf '%s\n' "$prompt" > "$CAPTURE"
fi
run_id=$(printf '%s\n' "$prompt" | grep -Eo 'run-[0-9]{8}T[0-9]{6}Z-[A-Za-z0-9]+' | head -1)
bash "$LAUNCHER" --log-step "$run_id" "3 write round" started
mkdir -p specification/proposals/gspec/v2
printf 'private artefact content\n' > specification/proposals/gspec/v2/prop-a-example.md
bash "$LAUNCHER" --log-step "$run_id" "3 write round" created specification/proposals/gspec/v2/prop-a-example.md
bash "$LAUNCHER" --log-step "$run_id" "3 write round" modified specification/proposals/gspec/v2/prop-a-example.md
bash "$LAUNCHER" --log-step "$run_id" "3 write round" completed
if [[ "${SIGNAL_RUN:-0}" == 1 ]]; then
    kill -TERM "$PPID"
fi
exit "${AGENT_STATUS:-0}"
MOCK
chmod +x "$TEST_ROOT/bin/mock-cli"
for tool in claude codex gemini ollama; do
    ln -s mock-cli "$TEST_ROOT/bin/$tool"
done

cd "$PROJECT"
for tool in claude codex gemini ollama; do
    if ! bash "$LAUNCHER" "$tool" test-model RequirementsEngineer "private initial prompt" \
        > "$TEST_ROOT/stdout" 2> "$TEST_ROOT/stderr"; then
        cat "$TEST_ROOT/stderr" >&2
        fail "$tool launch failed"
    fi
    log_file=$(sed -n 's/^Protocol: //p' "$TEST_ROOT/stderr")
    [[ -f "$log_file" ]] || fail "$tool lacks protocol"
    grep -Eq $'^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z\tstarted\t' \
        "$log_file" || fail "$tool lacks timestamped start"
    grep -Fq $'\tagent=RequirementsEngineer\ttool='"$tool"$'\tmodel=test-model' \
        "$log_file" || fail "$tool lacks invocation metadata"
    grep -Fq $'\tstep\tstep=3 write round\taction=created\tpath=specification/proposals/gspec/v2/prop-a-example.md' \
        "$log_file" || fail "$tool lacks exact created proposal path"
    grep -Fq $'\taction=modified\tpath=specification/proposals/gspec/v2/prop-a-example.md' \
        "$log_file" || fail "$tool lacks modified artefact"
    grep -Fq $'\tfinished\texit_code=0' "$log_file" || fail "$tool lacks finish"
    [[ $(wc -l < "$log_file" | tr -d ' ') == 6 ]] || fail "$tool protocol has unexpected shape"
    ! grep -Eq 'private|@role' "$log_file" || fail "$tool logged content or prompts"
    grep -Fq '@protocol mandatory for every workflow step' "$CAPTURE" ||
        fail "$tool did not receive logging instructions"
done
[[ $(find log -type f | wc -l | tr -d ' ') == 4 ]] ||
    fail "launches did not create unique protocol files"

run_id="${log_file##*/}"
bash "$LAUNCHER" --log-step "$run_id" $'step\twith\nnewline\\' blocked
tail -1 "$log_file" | grep -Fq 'step=step\twith\nnewline\\' ||
    fail "field escaping did not preserve one-line records"
before=$(wc -l < "$log_file")
for args in "unknown" "created"; do
    if bash "$LAUNCHER" --log-step "$run_id" step "$args" 2> "$TEST_ROOT/stderr"; then
        fail "invalid action or missing artefact was accepted"
    fi
    grep -Fq 'error:' "$TEST_ROOT/stderr" || fail "invalid input failed silently"
done
if bash "$LAUNCHER" --log-step "../escape" step completed 2> "$TEST_ROOT/stderr"; then
    fail "invalid run ID was accepted"
fi
if bash "$LAUNCHER" --log-step "$run_id" step created ../outside 2> "$TEST_ROOT/stderr"; then
    fail "non-project artefact path was accepted"
fi
[[ $(wc -l < "$log_file") == "$before" ]] || fail "invalid inputs appended records"

for tool in claude ollama; do
    status=0
    AGENT_STATUS=7 bash "$LAUNCHER" "$tool" test-model Reviewer \
        > "$TEST_ROOT/stdout" 2> "$TEST_ROOT/stderr" || status=$?
    [[ "$status" == 7 ]] || fail "$tool agent exit code was lost"
    log_file=$(sed -n 's/^Protocol: //p' "$TEST_ROOT/stderr")
    grep -Fq $'\tfinished\texit_code=7' "$log_file" || fail "$tool failure not recorded"
    grep -Fq 'error: agent session failed' "$TEST_ROOT/stderr" ||
        fail "$tool failure not reported"
done
status=0
CREATE_STATUS=9 bash "$LAUNCHER" ollama test-model Generator \
    > "$TEST_ROOT/stdout" 2> "$TEST_ROOT/stderr" || status=$?
[[ "$status" == 9 ]] || fail "Ollama create failure was lost"
log_file=$(sed -n 's/^Protocol: //p' "$TEST_ROOT/stderr")
grep -Fq $'\tfinished\texit_code=9' "$log_file" || fail "Ollama setup failure not recorded"

status=0
SIGNAL_RUN=1 bash "$LAUNCHER" claude test-model Reviewer \
    > "$TEST_ROOT/stdout" 2> "$TEST_ROOT/stderr" || status=$?
[[ "$status" == 143 ]] || fail "termination status was lost"
log_file=$(sed -n 's/^Protocol: //p' "$TEST_ROOT/stderr")
grep -Fq $'\tfinished\texit_code=143' "$log_file" || fail "termination not recorded"

count_before=$(find log -type f | wc -l | tr -d ' ')
printf 'C01\n\nX01\n\nq\n' |
    AGENT_STATUS=7 bash "$LAUNCHER" > "$TEST_ROOT/stdout" 2> "$TEST_ROOT/stderr"
count_after=$(find log -type f | wc -l | tr -d ' ')
[[ "$count_after" == $((count_before + 2)) ]] || fail "interactive sessions lack separate logs"
grep -Fq 'Agent failed; see the protocol above.' "$TEST_ROOT/stderr" ||
    fail "interactive failure was hidden"

mkdir -p "$TEST_ROOT/broken/sdais/agents" "$TEST_ROOT/broken/sdais/scripts"
cp "$REPO_ROOT/sdais/scripts/launch.sh" "$TEST_ROOT/broken/sdais/scripts/launch.sh"
cp "$REPO_ROOT/sdais.sh" "$TEST_ROOT/broken/sdais.sh"
cp "$PROJECT/sdais/agents/reviewer.md" "$TEST_ROOT/broken/sdais/agents/"
printf 'not a directory\n' > "$TEST_ROOT/broken/log"
if (cd "$TEST_ROOT/broken" && bash ./sdais.sh claude test-model Reviewer) \
    > "$TEST_ROOT/stdout" 2> "$TEST_ROOT/stderr"; then
    fail "launch continued without writable protocol storage"
fi
grep -Fq 'error: cannot create log/' "$TEST_ROOT/stderr" ||
    fail "protocol storage failure was hidden"

echo "agent protocol tests passed"
