#!/usr/bin/env bash

set -euo pipefail
SOURCES=()
DESTINATIONS=()
LEGACY_SCAFFOLD=0

fail() {
    echo "error: layout migration: $*" >&2
    exit 1
}

is_managed_agent() {
    case "$1" in
        requirements-engineer.md|transformation-engineer.md|semantic-auditor.md|\
        grounder.md|architect.md|generator.md|reviewer.md|refiner.md|analyzer.md|\
        transformation.md|designer.md|security-auditor.md|test-generator.md) return 0 ;;
        *) return 1 ;;
    esac
}

rewrite_references() {
    local file="$1" status=0 tmp mode
    LC_ALL=C grep -Iq 'sdais/' "$file" || status=$?
    [[ "$status" != 1 ]] || return 0
    [[ "$status" == 0 ]] || fail "cannot read '$file'; originals are in $backup"
    iconv -f UTF-8 -t UTF-8 "$file" > /dev/null ||
        fail "'$file' is not UTF-8 text; originals are in $backup"
    tmp=$(mktemp "$file.migration-XXXXXX")
    if ! sed -E \
        -e 's@sdais/(library|gspec|tspec|rsf|trs|cdf|adf|proposals|rar)(/|$|[^[:alnum:]_-])@specification/\1\2@g' \
        -e 's@sdais/props(/|$|[^[:alnum:]_-])@specification/proposals\1@g' \
        -e 's@sdais/(prompts|agents)/@sdais/agents/@g' \
        -e 's@sdais/logs(/|$|[^[:alnum:]_-])@log\1@g' \
        -e 's@sdais/SDAIS\.md@SDAIS.md@g' \
        "$file" > "$tmp"; then
        rm -f "$tmp"
        fail "cannot rewrite '$file'; originals are in $backup"
    fi
    if cmp -s "$file" "$tmp"; then
        rm -f "$tmp"
        return 0
    fi
    if mode=$(stat -f '%Lp' "$file" 2>/dev/null); then
        :
    else
        mode=$(stat -c '%a' "$file") || {
            rm -f "$tmp"
            fail "cannot determine permissions for '$file'; originals are in $backup"
        }
    fi
    chmod "$mode" "$tmp" || {
        rm -f "$tmp"
        fail "cannot preserve permissions for '$file'; originals are in $backup"
    }
    mv "$tmp" "$file" || {
        rm -f "$tmp"
        fail "cannot replace '$file'; originals are in $backup"
    }
    printf 'rewrote paths in %s\n' "$file" >> "$backup/protocol.txt"
}

for parent in sdais specification log; do
    [[ ! -L "$parent" ]] || fail "'$parent' is a symlink; resolve it before upgrading"
    [[ ! -e "$parent" || -d "$parent" ]] || fail "'$parent' is not a directory"
done
for parent in sdais/agents sdais/scaffold sdais/scripts sdais/tests log/migrations sdais/logs/migrations; do
    [[ ! -L "$parent" ]] || fail "'$parent' is a symlink; resolve it before upgrading"
    [[ ! -e "$parent" || -d "$parent" ]] || fail "'$parent' is not a directory"
done
if [[ -d scaffold && -f scaffold/AGENTS.md && -d scaffold/sdais ]]; then
    [[ ! -L scaffold ]] || fail "legacy scaffold is a symlink"
    LEGACY_SCAFFOLD=1
fi

for domain in library gspec tspec rsf trs cdf adf proposals props rar logs; do
    source="sdais/$domain"
    [[ -e "$source" || -L "$source" ]] || continue
    [[ -d "$source" && ! -L "$source" ]] || fail "'$source' must be a regular directory"
    case "$domain" in
        logs) destination=log ;;
        props) destination=specification/proposals ;;
        *) destination="specification/$domain" ;;
    esac
    [[ ! -e "$destination" && ! -L "$destination" ]] ||
        fail "both '$source' and '$destination' exist; resolve the conflict before upgrading"
    for planned in "${DESTINATIONS[@]+"${DESTINATIONS[@]}"}"; do
        [[ "$destination" != "$planned" ]] || fail "multiple legacy directories map to '$destination'"
    done
    SOURCES+=("$source")
    DESTINATIONS+=("$destination")
done

while IFS= read -r -d '' entry; do
    case "${entry#sdais/}" in
        agents|scaffold|scripts|tests|prompts|SDAIS.md|library|gspec|tspec|rsf|trs|cdf|adf|proposals|props|rar|logs) ;;
        *) fail "unrecognized project content '$entry'; move it outside sdais/ before upgrading" ;;
    esac
done < <(find sdais -mindepth 1 -maxdepth 1 -print0)

if [[ -e sdais/prompts || -L sdais/prompts ]]; then
    [[ -d sdais/prompts && ! -L sdais/prompts ]] || fail "sdais/prompts must be a regular directory"
    while IFS= read -r -d '' file; do
        fail "custom prompt symlink '$file' must be resolved before upgrading"
    done < <(find sdais/prompts -type l -print0)
    while IFS= read -r -d '' file; do
        rel="${file#sdais/prompts/}"
        case "$rel" in
            designer.md|security-auditor.md|test-generator.md) continue ;;
        esac
        if is_managed_agent "$rel"; then continue; fi
        destination="sdais/agents/$rel"
        parent="$(dirname "$destination")"
        while [[ "$parent" != sdais ]]; do
            [[ ! -L "$parent" && ( ! -e "$parent" || -d "$parent" ) ]] ||
                fail "custom agent parent conflicts at '$parent'"
            parent="$(dirname "$parent")"
        done
        if [[ -e "$destination" || -L "$destination" ]]; then
            cmp -s "$file" "$destination" || fail "custom agent conflicts at '$destination'"
        fi
    done < <(find sdais/prompts -type f -print0)
fi

if [[ ${#SOURCES[@]} -eq 0 && ! -e sdais/prompts && ! -e sdais/SDAIS.md && "$LEGACY_SCAFFOLD" == 0 ]]; then
    exit 0
fi

timestamp=$(date -u '+%Y%m%dT%H%M%SZ')
backup=$(mktemp -d ".sdais-migration-$timestamp-XXXXXX")
final="log/migrations/${backup#.}"
if [[ -e "$final" || -L "$final" || -e "sdais/logs/migrations/${backup#.}" ]]; then
    rmdir "$backup"
    fail "backup destination '$final' already exists"
fi
echo "Migration originals saved under $backup/original/ until completion." >&2
mkdir -p "$backup/original/sdais"
cp -p AGENTS.md "$backup/original/"
for source in "${SOURCES[@]+"${SOURCES[@]}"}" sdais/prompts sdais/SDAIS.md; do
    [[ ! -e "$source" ]] || cp -pR "$source" "$backup/original/sdais/"
done
if [[ -d specification ]]; then
    cp -pR specification "$backup/original/"
fi
if [[ "$LEGACY_SCAFFOLD" == 1 ]]; then
    cp -pR scaffold "$backup/original/"
fi
printf 'UTC migration: %s\n' "$timestamp" > "$backup/protocol.txt"

for index in "${!SOURCES[@]}"; do
    destination="${DESTINATIONS[$index]}"
    mkdir -p "$(dirname "$destination")"
    mv "${SOURCES[$index]}" "$destination"
    printf 'moved %s -> %s\n' "${SOURCES[$index]}" "$destination" >> "$backup/protocol.txt"
done

# Retain original immutable versions in the backup; rewrite only text references.
if [[ -d specification ]]; then
    while IFS= read -r -d '' file; do
        rewrite_references "$file"
    done < <(find specification -type f -print0)
fi
rewrite_references AGENTS.md

if [[ -d sdais/prompts ]]; then
    while IFS= read -r -d '' file; do
        rel="${file#sdais/prompts/}"
        case "$rel" in
            designer.md|security-auditor.md|test-generator.md) continue ;;
        esac
        if is_managed_agent "$rel"; then continue; fi
        mkdir -p "$(dirname "sdais/agents/$rel")"
        cp -p "$file" "sdais/agents/$rel"
        rewrite_references "sdais/agents/$rel"
    done < <(find sdais/prompts -type f -print0)
    # Moving rather than deleting also preserves nested files and custom agents.
    mv sdais/prompts "$backup/legacy-prompts"
fi
if [[ -e sdais/SDAIS.md ]]; then
    mv sdais/SDAIS.md "$backup/legacy-SDAIS.md"
fi
if [[ "$LEGACY_SCAFFOLD" == 1 ]]; then
    mv scaffold "$backup/legacy-scaffold"
fi
mkdir -p log/migrations
[[ ! -e "$final" && ! -L "$final" ]] || fail "backup destination '$final' already exists"
mv "$backup" "$final"
echo "Layout migrated; original files and migration protocol: $final"
