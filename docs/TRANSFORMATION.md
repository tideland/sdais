# SDAIS — Transformation Workflow

**Version:** v0.14.0 | See [INTRODUCTION.md](INTRODUCTION.md) for concepts and prerequisites.

The SDAIS-T (Transformation) workflow applies when an existing codebase precedes the specification. Most real-world systems do not start with a clean specification. They start with code — accumulated over years, built by people who are often no longer around, with intent that lives in git history at best and in tribal knowledge at worst. SDAIS-T is the workflow for those systems.

The starting point is not an exact specification. It is the existing codebase, whatever documentation exists, and your own working knowledge of what the system is supposed to do. From that rough starting point, you will build a formal specification in a loop — annotating, auditing, refining — and then apply targeted transformations to bring the system to a new target state.

---

## When to Use SDAIS-T

- You are migrating an existing system to a new language, framework, or platform.
- You are extracting a monolith into modules or services.
- You need a formal specification for a system that was built without one.
- You are adding observability, a new persistence layer, or a new API style to an existing system.

If you are building from scratch, use the greenfield workflow ([GREENFIELD.md](GREENFIELD.md)).

---

## Process Overview

```mermaid
flowchart TD
    A([Start: existing codebase]) --> B[Step −1\nInstall scaffold]
    B --> B2{Draft prose?}
    B2 -- Yes --> B3[Step 0\nWrite loose prose\nspecification/tspec/v1/]
    B3 --> BI{Environment\ndimensions open?}
    BI -- Yes --> BJ[TransformationEngineer\ninterview round\nas-is + to-be form]
    BJ --> BK[Fill in the form\nAnswered or Delegated\nre-run writes environment.md]
    BK --> BI
    BI -- No / Delegated --> B4[TransformationEngineer\nround specification/proposals/tspec/vR/]
    B4 --> B5{Open questions?}
    B5 -- Yes --> B6[Accept exactly one\ntspec Solution Proposal\nre-run applies it]
    B6 --> B4
    B5 -- No --> B7[TransformationEngineer\nOutput Generation]
    B7 --> B8[Review TRS items\nPromote CDFs to Active]
    B8 --> C
    B2 -- No: author directly --> C
    LIB[(Adopted pinned files\nspecification/library/id/vN)] --> C
    C[Step 1\nAuthor / review TRS items\nTRS-FR · TRS-NFR · TRS-C] --> D[Step 2\nAnalyzer\nannotate + derive RSF]
    D --> E[Step 3\nSemantic Audit Loop\nrounds in specification/proposals/rsf/vR/]
    E --> F{Cleared?}
    F -- No --> G[Accept exactly one\nRSF Solution Proposal]
    G --> E
    F -- Yes --> H[Step 4\nGrounder\nif E- items exist\nrounds in specification/proposals/env/vR/]
    H --> I[Step 5\nActivate CDF files\nlang · ui · pers · mod · plat · api · obs · i18n]
    I --> J[Step 6\nTransformation agent\nwrite implementation/ target]
    J --> K{Uncovered\nRSF items?}
    K -- Yes --> L[Step 7\nGenerator\nfill implementation/ gaps]
    L --> M
    K -- No --> M[Step 8\nReviewer\nround specification/proposals/impl/vR/]
    M --> N{Findings?}
    N -- Yes --> N2[Accept exactly one\nimplementation Solution Proposal]
    N2 --> O[Step 9\nRefiner\napplies it]
    O --> M
    LIB -. carry into RSF .-> D
    LIB -. resolve/audit .-> E
    LIB -. implement .-> J
    LIB -. verify/refine .-> M
    LIB -. verify/refine .-> O
    N -- No: Cleared --> P[Step 10\nHuman Approval Gate]
    P --> Q{Decision}
    Q -- Approve --> R([Done])
    Q -- Amend RSF --> E
    Q -- Reject --> J

    style A fill:#2d6a4f,color:#fff
    style R fill:#2d6a4f,color:#fff
    style B4 fill:#1d3557,color:#fff
    style B7 fill:#1d3557,color:#fff
    style D fill:#1d3557,color:#fff
    style E fill:#1d3557,color:#fff
    style H fill:#1d3557,color:#fff
    style J fill:#1d3557,color:#fff
    style L fill:#1d3557,color:#fff
    style M fill:#1d3557,color:#fff
    style O fill:#1d3557,color:#fff
    style P fill:#e76f51,color:#fff
```

Dark blue = AI agent step. Orange = human decision gate.

---

## Step −1 — Install the Scaffold

Create the project root, copy or download `sdais-v0.14.0.tgz` into it, unpack
the archive there, and run `./install.sh <project-name>` as described in
[GREENFIELD.md](GREENFIELD.md) Step −1. The same scaffold and `./sdais.sh`
launcher are used for both workflows.

A fresh install activates managed-root mode with the zero-byte marker
`implementation/.sdais-root`. Existing source may remain elsewhere: it is the
Analyzer's input, while `implementation/` is the Transformation agent's
complete target. Update never activates this mode or moves code in an older
unmarked project; such a project keeps the legacy in-place workflow until the
human moves its implementation and creates the marker last.

---

## Step 0 — Draft Your Transformation Spec (optional)

**Prompt:** `sdais/agents/transformation-engineer.md` | **Recommended model:** High-reasoning (e.g. Claude Opus)

Writing formal TRS items and CDF files from scratch is hard, especially when the existing system is not well-understood. Step 0 is an optional on-ramp: you write rough prose about the system you have and the changes you want, and the TransformationEngineer turns it into formal TRS items and draft CDF files through an iterative clarification loop.

### When to use it

Use Step 0 when the existing system is complex, poorly documented, or when the desired transformations span multiple dimensions. Skip it if you are comfortable authoring TRS items and CDF files directly.

### How it works

1. Create `specification/tspec/v1/` and write one or more files describing: (a) what you believe the existing system does, and (b) what transformations you want applied. No filename convention or format constraint applies.
2. Run the **TransformationEngineer**. Each run is one round in `specification/proposals/tspec/v<R>/`. The first rounds are **interview rounds** about the environment, each dimension asked as **as-is** (the existing system) and **to-be** (the target). The agent pre-ticks as-is values found in build files, manifests, and configuration, citing the path. Fill in `interview.md` and set `**Status:**` to `Answered` (asks about what is still open) or `Delegated` ("It's your part, AI."; the agent decides the rest and moves on). Answers go to `specification/tspec/v<N+1>/environment.md`. After the interview, each clarification round's `report.md` lists every question that blocks TRS and CDF generation, each with the quoted passage it concerns, and at least three **tspec Solution Proposals (TSP)** answer all questions at once — `prop-a-*` **Recommended**, `prop-b-*` (optionally `prop-c-*`) **Alternative**, and `prop-own.md` for **your own** answers. Each proposal states its strategy, one answer per question with its evidence, the exact prose changes, the impact, and its compromises. Your tspec files stay pure prose.
3. Set `**Status:** Accepted` in exactly one proposal, optionally after editing it, or complete and accept `prop-own.md`.
4. Re-run the TransformationEngineer. It applies the accepted proposal to a new snapshot `specification/tspec/v<N+1>/` and analyses again. Accepting none or more than one yields new alternatives. Repeat until a round reports `Result: Cleared`.
5. In the run that reports `Cleared`, the agent generates its output: it writes TRS item files to `specification/trs/v1/` (each carrying `**Confidence:**` and `**Source:**` fields) and CDF files to `specification/cdf/v1/` (each carrying `**Status:** Draft`). When prose explicitly adopts a pinned library, the smallest applicable reference set is preserved in `**Libraries:**` immediately after `Source`.
6. Review `specification/trs/v1/`: amend wording, delete artefacts, and add anything the agent could not derive.
7. Review `specification/cdf/v1/`: for each CDF you intend to apply, change `**Status:**` from `Draft` to `Active`.

**A note on Confidence:** accepted answers that cite concrete code paths, configuration keys, or documentation yield High-confidence TRS items. Vague answers stated from memory, and as-is values the agent decided on delegation, yield Low-confidence items — the Analyzer will perform deep analysis on these before accepting them.

Library adoption follows the same rules as greenfield prose. Use an exact path
such as `specification/library/legacy-api/v1/openapi.yaml`; an informal name, omitted
version/file, or unclear scope triggers a clarification question. The library
is read for terminology and contract details but never treated as another tspec
file or mined for standalone hypotheses.

Proceed to Step 1 (or directly to Step 2 if the generated TRS items are sufficient).

---

## Step 1 — Author TRS Items (optional but recommended)

Before running the Analyzer, capture what you believe the existing system does as Transformation Specification (TRS) hypothesis files in `specification/trs/v1/`. This primes the Analyzer and gives it hypotheses to confirm, refute, or refine — which produces better-quality derived RSF items than starting from zero.

File naming mirrors the RSF convention: `trs-fr-NNNN-<description>.md`, `trs-nfr-NNNN-<description>.md`, `trs-c-NNNN-<description>.md`.

### TRS item format

```markdown
# TRS-FR-0001: Short Title

- **Type:** Functional Requirement
- **Status:** Hypothesis
- **Introduced:** v1 ({{yyyy_mm_dd}})
- **Confidence:** {{confidence}}
- **Source:** specification/tspec/v2/system.md
- **Libraries:** specification/library/legacy-api/v1/openapi.yaml

## Hypothesis

{{hypothesis}}

## Evidence

{{evidence}}

## Open Questions

{{open_questions}}
```

**Confidence** governs Analyzer behaviour:

- `High` — strong evidence; Analyzer sample-checks.
- `Medium` — partial evidence; Analyzer validates carefully.
- `Low` — weak hypothesis; Analyzer performs deep analysis before accepting.

The code is always authoritative. When the Analyzer finds that a hypothesis contradicts the code, it opens a `TRS-CONTRADICTS-CODE` finding and you decide which is right.

**Status values:** `Hypothesis | Confirmed | Refuted | Refined`

---

## Step 2 — Run the Analyzer

**Prompt:** `sdais/agents/analyzer.md` | **Recommended model:** High-coding (e.g. Claude Sonnet)

Point the Analyzer at the existing codebase and any TRS files you authored in Step 1.

In managed-root mode, Analyzer may annotate legacy source outside
`implementation/` in place. This is the only exception to the managed-root
write boundary. It must not confuse a previously completed transformed target
with unrelated legacy input.

The Analyzer works additively — it never modifies existing logic, signatures, or comments. It only adds:

1. `[ANN]` blocks to every callable unit and type. Each block gets a freshly generated `(ANN-ID)`, a reconstructed `(TASK)`, inferred `(PRE)` and `(POST)`, and a `(CONFIDENCE)` label (`Inferred-High`, `Inferred-Medium`, or `Inferred-Low`). Where a TRS item ID can be confidently mapped to a unit, `(ORIGIN)` is set to that TRS item ID for traceability.
2. Formal RSF item files in `specification/rsf/v1/` derived from observed behaviour. When that behaviour depends on a validated TRS or active CDF library adoption, the Analyzer carries only the relevant pinned references into the RSF `**Libraries:**` field. Library content alone never creates an item.
3. Findings appended to RSF item files in `specification/rsf/v<N+1>/` for anything unclear — using categories `TRS-CONTRADICTS-CODE` (hypothesis contradicted by code) and `CODE-INTENT-UNCLEAR` (behaviour cannot be mapped to any requirement).

After the pass the Analyzer outputs a summary:

```
Analyzer pass complete.
Source files annotated: 24.
[ANN] blocks written: 187.
RSF items derived: 31 (fr: 18, nfr: 8, c: 5).
RAR findings opened: 4 (TRS-CONTRADICTS-CODE: 1, CODE-INTENT-UNCLEAR: 3).
Blocks with Inferred-High: 142.
Blocks with Inferred-Medium: 38.
Blocks with Inferred-Low: 7.
```

The `(ANN-ID)` values assigned here are permanent. They will be preserved through every subsequent transformation and provide a stable audit trail linking every unit in the final transformed codebase back to the original.

---

## Step 3 — Semantic Audit Loop

**Prompt:** `sdais/agents/semantic-auditor.md` | **Recommended model:** High-reasoning (e.g. Claude Opus)

Run the standard semantic audit on the RSF items derived by the Analyzer. Follow the same procedure as [GREENFIELD.md](GREENFIELD.md) Step 2 exactly — each round writes its findings and RSF Solution Proposals to `specification/proposals/rsf/v<R>/`, and you accept exactly one proposal per round. Resolve all standard findings (`AMBIGUOUS`, `INCOMPLETE`, `CONTRADICTORY`, `INFEASIBLE`, `UNTESTABLE`, `UNQUANTIFIED`, `LIBRARY-UNRESOLVABLE`) before continuing.

Additionally resolve any transformation-specific findings:

- **`TRS-CONTRADICTS-CODE`** — either correct the TRS hypothesis (mark it `Refuted` and create a new RSF item reflecting what the code actually does) or correct the code if the hypothesis represents the intended behaviour.
- **`CODE-INTENT-UNCLEAR`** — clarify intent by examining surrounding context, documentation, or domain knowledge; then either derive an RSF item or mark the code explicitly as out of scope.

These findings require human judgement. The Analyzer surfaces them; you resolve them.

---

## Step 4 — Ground Environment Items

**Prompt:** `sdais/agents/grounder.md` | **Recommended model:** High-reasoning (e.g. Claude Opus or Sonnet)

Run the Grounder as described in [GREENFIELD.md](GREENFIELD.md) Step 3: each round writes its findings and environment Solution Proposals to `specification/proposals/env/v<R>/`, and you accept exactly one proposal per round. This step is especially important in transformation scenarios: `E-` items typically describe infrastructure that already exists and must be confirmed accurately before any transformation touches it.

---

## Step 5 — Activate CDF Files

Define or review the Change Definition Files (CDFs) in `specification/cdf/v<N>/`. One file per transformation dimension. CDFs are orthogonal and combinable — multiple active CDFs transform the same codebase in a single Transformation pass.

If you ran Step 0, the TransformationEngineer already generated draft CDFs. Change `**Status:**` from `Draft` to `Active` for each CDF you want to apply.

If authoring CDFs directly, use the naming scheme `<category>-NNNN-<description>.md`:

| Prefix | Transformation |
|---|---|
| `lang-` | Language migration (e.g. Java → Go, Python → TypeScript) |
| `ui-` | UI or frontend framework replacement |
| `i18n-` | Localisation — adding multi-language support |
| `pers-` | Persistence layer change (e.g. SQL → document store) |
| `mod-` | Modularisation — monolith ↔ modules ↔ services |
| `plat-` | Platform change — bare metal, container, cloud |
| `api-` | API style change — REST, gRPC, synchronous, asynchronous |
| `obs-` | Observability introduction — logging, metrics, tracing |

### CDF file format

```markdown
# LANG-0001: Java 8 to Go 1.22 Migration

- **Category:** lang-
- **Status:** Active
- **Affects:** all
- **Source:** specification/tspec/v3/migration-goals.md
- **Libraries:** specification/library/target-api/v2/openapi.yaml

## Source

Language: Java 8
Build tool: Maven
Runtime: JVM 8

## Target

Language: Go 1.22
Build tool: go build
Runtime: Linux/amd64 binary

## Transformation Rules

1. Replace each Java class with a Go struct and its associated functions.
2. Replace checked exceptions with Go error return values.
3. Replace Java interfaces with Go interfaces.
4. Replace Maven dependency declarations with Go module imports.
5. Replace Java generics with Go generics (1.18+) where applicable.

## Constraints to Preserve

- All (CONSTRAINT) labels from [ANN] blocks must be honoured in the target.
- All (POST) conditions must be preserved in the Go implementation.

## Acceptance

- All RSF items covered by the transformation produce equivalent behaviour
  in the Go implementation.
- All [ANN] blocks carry the same (ANN-ID) as the original Java unit.
```

The `**Affects:**` field lists either specific `(ANN-ID)` references (comma-separated) or `all`. When `all`, the transformation rules apply to every unit in the codebase.

Note: when switching languages (e.g. Python to Go), the Transformation agent discards the source language syntax entirely and re-synthesises in the target language. The `[ANN]` blocks, including their `(ANN-ID)` values, are reset to `(VERIFIED) false` and `(ROUND) 0` since the implementation is new — but the IDs themselves are preserved, maintaining the audit trail.

---

## Step 6 — Run the Transformation Agent

**Prompt:** `sdais/agents/transformation.md` | **Recommended model:** High-coding (e.g. Claude Sonnet)

Run the Transformation agent, providing the annotated codebase, all active CDF files, all active RSF items, and only their resolved library closures.

The Transformation agent:

- Applies each CDF's transformation rules to the units listed in `Affects`.
- Implements the composed RSF plus adopted-library contract and stops with affected IDs if a reference or conflict remains unresolved.
- In managed mode, produces a complete target below `implementation/`, including source, tests, manifests, lockfiles, assets, migrations, and build/deployment files.
- Leaves legacy input outside `implementation/` intact; if the source already resides under the managed root, transforms it there.
- Preserves all `(ANN-ID)` values according to these rules:
  - **One-to-one:** transformed unit carries the original `(ANN-ID)` unchanged.
  - **Split:** when one unit splits into multiple, the original `(ANN-ID)` stays with the unit retaining primary responsibility; new units receive freshly generated IDs.
  - **Merge:** when multiple units merge into one, the merged unit lists all original `(ANN-ID)` values comma-separated.
- Identifies any RSF items not covered by the transformation and hands them off to the Generator with an explicit list.

After the pass the Transformation agent outputs a summary:

```
Transformation pass complete.
CDFs applied: 1 (lang-0001-java-to-go.md).
Units transformed: 187.
(ANN-ID) preserved (one-to-one): 178.
(ANN-ID) split: 3 original IDs → 9 new units.
(ANN-ID) merged: 6 original IDs → 2 merged units.
New (ANN-ID) generated: 9.
RSF items covered: 29.
RSF items not covered (handed to Generator): 2 — FR-0027, FR-0031.
```

---

## Step 7 — Fill Gaps with the Generator

**Prompt:** `sdais/agents/generator.md` | **Recommended model:** High-coding (e.g. Claude Sonnet)

If the Transformation agent reports uncovered RSF items, run the Generator to
synthesise implementations for those items only. In managed mode it reads the
partially transformed `implementation/` target and writes gaps only within that
root. It does not touch legacy input or units already transformed by the
Transformation agent.

---

## Steps 8–10 — Standard Review Loop

From this point, follow the greenfield workflow:

- **Step 8 (Review):** The Reviewer builds and tests only the managed target, checks its `[ANN]` blocks against active RSF and every adopted pinned file, checks test coverage, and audits security. Findings — including library or root-placement failures and ACs that the transformed tests do not cover — go to a round in `specification/proposals/impl/v<R>/` with implementation Solution Proposals; `(ORIGIN)` remains specification IDs.
- **Step 9 (Refine):** Accept exactly one proposal and run the Refiner; it applies the proposal to code and tests using the same pinned files. RSF and library content never change; findings that need such a change are escalated.
- **Step 10 (Approval Gate):** Approve, amend RSF and re-audit, or reject and re-run the Transformation agent.

The `(ANN-ID)` values established by the Analyzer and preserved by the Transformation agent provide a stable audit trail linking every unit in the transformed codebase back to the original annotated unit — even across a complete language change.

---

## Further Reading

- [GREENFIELD.md](GREENFIELD.md) — The canonical SDAIS workflow, which the transformation loop merges into from Step 8 onwards.
- [GLOSSARY.md](GLOSSARY.md) — TRS item types, CDF category prefixes, and all annotation identifiers.
