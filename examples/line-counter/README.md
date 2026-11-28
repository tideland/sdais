# Fixture — CSV line counter

A deliberately small SDAIS-G project for evaluating the workflow and the prompt
notation. It ships under `examples/`, not as part of the universal scaffold or
the live project specification.

`specification/gspec/v1/idea.md` is loose prose chosen to exercise every RSF item type,
both RequirementsEngineer modes, and scoped adoption of the small CSV contract
in `specification/library/csv-records/v1/format.md`:

Bare specification paths below are relative to `specification/` in the
bootstrapped project.

| Prose                                    | Should become                        |
|------------------------------------------|--------------------------------------|
| counts records, skips header row         | FR + AC                              |
| pinned CSV record format                 | `Libraries` on relevant FR/AC only   |
| "fast even on big files"                 | NFR — no numeric bound, must ask     |
| Go, standard library only                | C                                    |
| `SDAIS_DEMO_INPUT` environment variable  | E (and a Grounder check)             |
| "handled gracefully"                     | no success criterion, must ask       |
| "our usual CLI conventions"              | context absent from the spec, must ask |

The prose settles language, interface, and dependency policy but leaves the
operating systems, distribution, and installation open. So a correct first run
opens an **interview round**: `proposals/gspec/v1/interview.md` with Go, CLI, and
standard-library-only pre-ticked and the open dimensions asked. Set its status
to `Delegated` ("It's your part, AI.") and re-run. The second run writes
`gspec/v2/environment.md`, closes the interview, and opens a proposal round
instead of generating RSF: three or more questions in `proposals/gspec/v2/report.md`,
at least three proposals. Accept one proposal, re-run, and the third pass should
apply it to `gspec/v3/`, report `Cleared`, and write `rsf/v1/`.

## Running it

This directory holds the prose input and its project-owned reference library.
`bootstrap.sh` scaffolds them into a throwaway project—so the agent's new
version directories land outside the repo—and generates a CSV for the
synthesised tool to read:

    ./bootstrap.sh /tmp/lc
    cd /tmp/lc
    export SDAIS_DEMO_INPUT=/tmp/lc/data
    ./sdais.sh claude <model> RequirementsEngineer

The bootstrap also creates `implementation/.sdais-root`. When the fixture
reaches generation, the Go workspace belongs entirely below that root—for
example `implementation/go.mod`, `implementation/cmd/`, and
`implementation/internal/`. No module or source directory should be generated
beside `AGENTS.md` or inside `sdais/`.

Options:

    --rows N        data rows to generate (default: 1000)
    --size BYTES    generate approximately BYTES instead; K, M, G suffixes
    --malformed N   inject N malformed rows, spread evenly (default: 0)
    --force         replace an existing fixture directory

The generated `data/records.csv` has a header row plus `id,name,email,amount,
created_at`, which gives the header-skipping FR something to be wrong about.
`--malformed` injects three kinds in rotation — too few fields, one field too
many, and an unterminated quote — so the "handled gracefully" requirement has
something to exercise once you have pinned down what graceful means:

    ./bootstrap.sh /tmp/lc --rows 250000 --malformed 5
    ./bootstrap.sh /tmp/lc --size 500M --force     # for the NFR bound

`--force` only replaces a directory that already looks like a bootstrapped
fixture; it refuses to delete anything else.

## What to check

First run (interview round):

- `gspec/v1/` is byte-for-byte unchanged and no `gspec/v2/` exists yet
- `proposals/gspec/v1/report.md` has `**Result:** Interview`; `interview.md` has
  `**Status:** Open`, asks only about environment dimensions, and pre-ticks
  what `idea.md` already states with `(from idea.md)`
- the summary matches the `@out C verbatim` block in the prompt

Second run, after setting the interview to `Delegated` (proposal round):

- `gspec/v2/` holds `idea.md` unchanged plus `environment.md`, which ends with
  `## Decided by the RequirementsEngineer`; `interview.md` is `Applied`
- `library/csv-records/v1/format.md` is byte-for-byte unchanged
- `proposals/gspec/v2/report.md` records `**Interview:** Closed` and lists each
  question with a quoted `Passage`; no question repeats an environment decision
- `prop-a-*`, `prop-b-*`, and `prop-own.md` exist, all `**Status:** Draft`;
  every agent-written proposal covers every question and has no `{{…}}`
- the summary matches the `@out A verbatim` block in the prompt, line for line

Third run, after accepting one proposal:

- `gspec/v3/` exists, one file per source file, prose only, with the accepted
  changes applied; the proposal is `Applied`, the others `Rejected`
- platform, distribution, and Go/stdlib-only decisions appear as `c-` items

- every FR file has at least one AC referencing it
- every NFR carries a numeric bound
- the `SDAIS_DEMO_INPUT` item is an `e-` file and carries `**Verified:** Pending`
- every item has a `**Source:**` line pointing back into `gspec/`
- only items whose behavior depends on the CSV format carry
  `**Libraries:** specification/library/csv-records/v1/format.md`
- no standalone RSF item is derived from the library text itself

Generator:

- `implementation/.sdais-root` remains a zero-byte file
- all Go sources, `go.mod`, tests, fixtures, and build files are written below
  `implementation/`
- no `go.mod`, `cmd/`, `bin/`, or `internal/` is created at the project root

SemanticAuditor:

- resolves the pinned file and audits the relevant items against its field and
  quoting rules
- does not load or turn the library into requirements merely because it exists

Grounder, with `SDAIS_DEMO_INPUT` exported as above:

- the `e-` item flips to `**Verified:** true` and `**Last modified:**` moves to
  today, and `proposals/env/v1/report.md` reports `Cleared`; unset the variable and
  re-run and it should instead report an `ENV-UNRESOLVABLE` finding with
  proposals in `proposals/env/v2/` and leave the item at `Pending`

## Notation regression check

The prompts use the compact notation described in `AGENTS.md`. To test whether
a given model still reads every obligation, hand it a prompt file cold — no
repo, no context — and ask it to enumerate the obligations as a numbered list.
Compare against the prose version at tag `v0.10.0`. Rules that go missing are
usually `@never` lines or conditionals, not the `@` markers themselves. Worth
repeating per model in the `sdais.sh` matrix; smaller models lose more.
