# SDAIS — Greenfield Workflow

**Version:** v0.14.0 | See [INTRODUCTION.md](INTRODUCTION.md) for concepts and prerequisites.

The SDAIS-G (Greenfield) workflow applies when you are building a new system from a clean slate. The specification precedes the code — nothing is generated until the RSF has been validated and cleared.

---

## Process Overview

```mermaid
flowchart TD
    A([Start]) --> B[Step −1\nInstall scaffold]
    B --> B2{Draft prose?}
    B2 -- Yes --> B3[Step 0\nWrite loose prose\nspecification/gspec/v1/]
    B3 --> BI{Environment\ndimensions open?}
    BI -- Yes --> BJ[RequirementsEngineer\ninterview round\ninterview.md form]
    BJ --> BK[Fill in the form\nAnswered or Delegated\nre-run writes environment.md]
    BK --> BI
    BI -- No / Delegated --> B4[RequirementsEngineer\nround specification/proposals/gspec/vR/]
    B4 --> B5{Open questions?}
    B5 -- Yes --> B6[Accept exactly one\ngspec Solution Proposal\nre-run applies it]
    B6 --> B4
    B5 -- No --> B7[RequirementsEngineer\nRSF Generation]
    B7 --> C
    B2 -- No: author directly --> C
    LIB[(Adopted pinned files\nspecification/library/id/vN)] --> C
    C[Step 1\nAuthor / review RSF items\nFR · NFR · C · E · AC] --> D[Step 2\nSemanticAuditor]
    D --> E{Findings?}
    E -- Yes --> F[Accept exactly one\nRSF Solution Proposal\nspecification/proposals/rsf/vR/]
    F --> D
    E -- No: Cleared --> G{E- items?}
    G -- Yes --> H[Step 3\nGrounder]
    H --> I{ENV-UNRESOLVABLE\nfindings?}
    I -- Yes --> J[Accept exactly one\nenvironment Solution Proposal\nspecification/proposals/env/vR/]
    J --> H
    I -- No --> K
    G -- No --> K[Step 4\nArchitect\noptional]
    K --> L[Step 5\nGenerator\nwrite implementation/\ncode + tests]
    L --> M[Step 6\nReviewer\nround specification/proposals/impl/vR/]
    M --> N{Findings?}
    N -- Yes --> N2[Accept exactly one\nimplementation Solution Proposal]
    N2 --> O[Step 7\nRefiner\napplies it]
    O --> M
    LIB -. same resolved files .-> D
    LIB -. trace .-> K
    LIB -. implement .-> L
    LIB -. verify/refine .-> M
    LIB -. verify/refine .-> O
    N -- No: Cleared --> P[Step 8\nHuman Approval Gate]
    P --> Q{Decision}
    Q -- Approve --> R([Done])
    Q -- Amend RSF --> C
    Q -- Reject --> L

    style A fill:#2d6a4f,color:#fff
    style R fill:#2d6a4f,color:#fff
    style B4 fill:#1d3557,color:#fff
    style B7 fill:#1d3557,color:#fff
    style D fill:#1d3557,color:#fff
    style H fill:#1d3557,color:#fff
    style K fill:#457b9d,color:#fff
    style L fill:#1d3557,color:#fff
    style M fill:#1d3557,color:#fff
    style O fill:#1d3557,color:#fff
    style P fill:#e76f51,color:#fff
```

Dark blue = AI agent step. Teal = optional AI agent step. Orange = human decision gate.

---

## Step −1 — Install the Scaffold

Create the project root, copy or download the distribution archive into it,
unpack the archive there, and run the installer:

```sh
mkdir my-project
cd my-project
cp /path/to/sdais-v0.14.0.tgz .
tar xzf sdais-v0.14.0.tgz
./install.sh "My Project"
```

The archive expands directly into the current directory and includes the
root entry points, the `sdais/` application, examples, and documentation.
It does not create an extra version-named directory.
The installer argument is the human-readable project name written to
`AGENTS.md`; it does not have to match the directory name.

This creates `AGENTS.md` and separate application, specification,
implementation, and logging workspaces:

```
<project-root>/
├── AGENTS.md
├── SDAIS.md
├── sdais/
│   ├── agents/             # all ten role prompts
│   ├── scaffold/           # universal project templates
│   ├── scripts/            # application implementation and tooling
│   └── tests/
├── implementation/
│   └── .sdais-root          # zero-byte managed-root marker
├── log/
├── examples/
├── docs/
└── specification/
    ├── library/              # empty until your project adds a library
    ├── rsf/
    │   └── v1/
    │       ├── fr-0000-template.md
    │       ├── nfr-0000-template.md
    │       ├── c-0000-template.md
    │       ├── e-0000-template.md
    │       └── ac-0000-template.md
    └── proposals/            # Solution Proposals, created by the agents per round:
                              #   gspec/, tspec/, rsf/, env/, adf/, impl/
```

Do not edit `AGENTS.md` or any file in `sdais/agents/` by hand — run `update.sh` to refresh them when upgrading SDAIS.
The installer creates `specification/library/` empty. Its contents are project-owned;
SDAIS updates never replace or delete them.

The marker activates managed-root mode. Generator and Refiner place the
entire language-native product tree below `implementation/`, including source,
tests, package manifests, lockfiles, fixtures, assets, migrations, and
build/deployment files. For Go this means `implementation/go.mod`,
`implementation/cmd/`, and `implementation/internal/`, never those paths at the
project root. The implementation is committed project content; it is not an
ignored `generated/` directory.

To launch any agent, use `./sdais.sh` from the project root:

```
./sdais.sh                          # interactive menu
./sdais.sh <tool> <model> <role>    # direct launch
```

Without arguments, the launcher lists every role with the recommended model per
tool and asks for a menu code: `C01`–`C10` for Claude, `X01`–`X10` for Codex,
`G01`–`G10` for Gemini, and `O01`–`O10` for Ollama. `C01` is the Claude
RequirementsEngineer, the usual first step of SDAIS-G. See the README section
*Running Agents* for the model table and override variables.

Direct example: `./sdais.sh claude claude-opus-5-5 SemanticAuditor`. The role
may be CamelCase or kebab-case. Supported tools: `claude`, `codex`, `gemini`,
`ollama`.

---

## Step 0 — Draft Your Requirements (optional)

**Prompt:** `sdais/agents/requirements-engineer.md` | **Recommended model:** High-reasoning (e.g. Claude Opus)

Writing formal requirements from scratch is hard. Step 0 is an optional on-ramp: you write rough prose describing the system you want, and the RequirementsEngineer turns it into formal RSF items through an iterative clarification loop.

### When to use it

Use Step 0 when you have a clear idea of what you want but struggle to express it in the structured FR/NFR/C/E/AC format. Skip it if you are comfortable authoring RSF items directly.

### How it works

1. Create `specification/gspec/v1/` and write one or more files describing what the system should do. No filename convention or format constraint applies — bullet points, paragraphs, or any mixture.
2. Run the **RequirementsEngineer**. Each run is one round in `specification/proposals/gspec/v<R>/`. The first rounds are **interview rounds** about the environment you might take for granted: operating systems, user interface, existing systems and dependencies, deployment, operations, and more. The agent asks only about dimensions your prose leaves open, in `interview.md`, a form with checkboxes and text fields. Fill it in and set its `**Status:**` to `Answered` (the next run writes your answers to `specification/gspec/v<N+1>/environment.md` and asks about what is still open) or `Delegated`, meaning "It's your part, AI.": the next run decides everything still open, lists those decisions at the end of `environment.md`, and moves on. A `Your part, AI` box on a single question delegates just that question. After the interview, each clarification round's `report.md` lists every question that blocks RSF generation, each with the quoted passage it concerns, and at least three **gspec Solution Proposals (GSP)** answer all questions at once — `prop-a-*` is the **Recommended** answer set, `prop-b-*` (optionally `prop-c-*`) an **Alternative** strategy, and `prop-own.md` a template for **your own** answers. Each proposal states its strategy, one answer per question, the exact prose changes, the impact on other passages, and its compromises (narrowed scope, deferred features, assumptions). Your spec files stay pure prose.
3. Set `**Status:** Accepted` in exactly one proposal, optionally after editing it, or complete and accept `prop-own.md`. Feedback for the next round goes under `## Notes`.
4. Re-run the RequirementsEngineer. It applies the accepted proposal to a new snapshot `specification/gspec/v<N+1>/` and analyses again. Accepting none or more than one yields new alternatives. Accepted answers are binding and not asked again. Repeat until a round reports `Result: Cleared`.
5. In the run that reports `Cleared`, the agent generates the RSF: it reads the clean spec files and writes one RSF item file per derived requirement into `specification/rsf/v1/`, each carrying a `**Source:**` field pointing to the spec file it was derived from and, where explicitly adopted, the smallest applicable `**Libraries:**` set.
6. Review `specification/rsf/v1/`: amend wording, delete artefacts, and add anything the agent could not derive. The `**Source:**` field traces each item back to the original prose.

Proceed to Step 1 (or directly to Step 2 if satisfied with the generated RSF).

---

## Step 1 — Author Your Requirements (RSF)

Copy the relevant template, rename it with the next available sequence number and a short description, then replace every `{{placeholder}}` with real content. This is the only step in the entire process that is purely human.

### File naming

| Template | Example |
|---|---|
| `fr-0000-template.md` | `fr-0001-authenticate-requests.md` |
| `nfr-0000-template.md` | `nfr-0001-response-latency.md` |
| `c-0000-template.md` | `c-0001-go-version.md` |
| `e-0000-template.md` | `e-0001-database-connection.md` |
| `ac-0000-template.md` | `ac-0001-valid-key-accepted.md` |

Sequence numbers start at `0001` and are never reused. Items retired during an audit carry status tags and remain in the file as tombstones — the history of every decision is preserved in git.

### Writing good requirements

**Functional Requirements (FR):** Begin with "The system must" or "The \<component\> must". Describe observable behaviour, not implementation detail. Every FR must have at least one corresponding AC.

**Non-Functional Requirements (NFR):** Always include a numeric bound. "Low latency" is not a requirement. "95th-percentile latency must not exceed 200 ms under 1 000 concurrent requests" is.

**Constraints (C):** Hard rules that narrow the solution space without describing a feature. "The implementation must use Go 1.22 or later."

**Environment (E):** Runtime or deployment facts the AI must know. Set `**Verified:** Pending` on every E- item at authoring; the Grounder sets it to `true` after confirming the element exists. Use `**Verified:** Provisioned` for an element this project creates itself; the Grounder does not verify it.

**Acceptance Criteria (AC):** Programmatically verifiable conditions. Specify inputs, expected outputs, and observable side-effects. Every FR must be covered by at least one AC.

### Cross-references

Use `[FR-NNNN]`, `[NFR-NNNN]`, `[AC-NNNN]`, etc. inline in the `## Requirement` section to link related items. References resolve to the most recent active version.

### Adopt versioned reference libraries

Use a library for a reusable contract, language, protocol, schema, notation,
design system, or interface that should remain its own source of truth. Store it
as UTF-8 text under `specification/library/<lower-kebab-id>/v<N>/`. Published versions
are immutable.

Human prose must adopt an exact file and scope it clearly. A TUI requirement
might say:

```markdown
The puzzle screen must use the TDS workspace, coordinates, and widgets defined
by `specification/library/tds/v1/tds.md`.
```

RequirementsEngineer reads the referenced definition for terminology but does
not turn its contents into hundreds of requirements. The generated item keeps
provenance and normative support separate:

```markdown
- **Last modified:** v1 (2026-10-08)
- **Source:** specification/gspec/v1/ui.md
- **Libraries:** specification/library/tds/v1/tds.md

## Requirement

The puzzle screen must present the game workspace using TDS.
```

The mechanism is not UI-specific. An API requirement can adopt a schema section:

```markdown
- **Libraries:** specification/library/billing-api/v3/openapi.yaml#paths
```

Multiple paths are comma-separated. URLs, `latest`, unversioned paths,
directories, traversal, and missing files or anchors are invalid. If prose says
only “use TDS” or “follow the billing API,” the RequirementsEngineer asks for
the exact version, file, and adoption scope. A library file creates no
requirement merely by existing.

To amend TDS, add (for example) `specification/library/tds/v2/tds.md`; never rewrite
`v1`. Existing RSF items continue to use `v1` until a human-authored amendment
changes their `**Libraries:**` field. `update.sh` preserves both versions.

---

## Step 2 — Semantic Audit

**Prompt:** `sdais/agents/semantic-auditor.md` | **Recommended model:** High-reasoning (e.g. Claude Opus)

Before any code is generated, the RSF must pass a semantic audit. This is the quality gate that catches problems in the specification itself — ambiguity, gaps, contradictions, NFRs without numeric bounds, and unresolvable library references — before they propagate into code that is hard to fix.

Rather than asking you to resolve every finding on its own, which tends to produce ever more detailed questions without converging, the auditor proposes complete solutions for the whole RSF.

1. Run the **SemanticAuditor**. Each run is one audit round written to `specification/proposals/rsf/v<R>/`:
   - `report.md` lists every finding of the round (category, severity, references, description) and the result, `Cleared` or `Findings`.
   - With findings, at least three **RSF Solution Proposals (RSP)**, all with `**Status:** Draft`: `prop-a-*` is the **Recommended** solution, `prop-b-*` (optionally `prop-c-*`) an **Alternative** with a different strategy, and `prop-own.md` a template for **your own** solution.
2. Each proposal covers every finding and documents its **Strategy**, the exact **Changes** per RSF item (Fix, Weaken, New, Supersede, Split, Drop, Waive) with the findings each change resolves, the **Impact** on items it leaves unchanged, and its **Compromises**: weakened bounds or ACs (e.g. speed or resources), dropped requirements, and waived findings, each with its reason.
3. Accept **exactly one** proposal by setting its status to `**Status:** Accepted`. You may edit it first. To use your own solution, complete `prop-own.md`, replacing every `{{placeholder}}`, and accept it. Optional feedback goes under `## Notes`.
4. Re-run the SemanticAuditor. It applies the accepted proposal verbatim into `specification/rsf/v<N+1>/` (dropped, superseded, and split items become tombstones), marks it `Applied` and the others `Rejected`, and audits the new version. If you accepted none or more than one, it rejects the whole set and offers new proposals that differ in substance, taking your notes into account.
5. Repeat until a round reports `Result: Cleared`. Compromises you accepted are binding and are not raised again.

For each `**Libraries:**` entry the auditor validates the pinned path, UTF-8
file, optional heading anchor, and confined local links, then audits the RSF
against the referenced definitions. Missing or malformed references produce
`LIBRARY-UNRESOLVABLE` and block Cleared status. Contract contradictions use
`CONTRADICTORY`; an untestable library-derived AC still uses `UNTESTABLE`.

---

## Step 3 — Ground Environment Items

**Prompt:** `sdais/agents/grounder.md` | **Recommended model:** High-reasoning (e.g. Claude Opus or Sonnet)

Mandatory when `E-` items are present. Skip this step only if the RSF has no environment items.

The Grounder verifies each `E-` item against real infrastructure — checking database connections, service endpoints, environment variables, file paths, secret mounts, etc. For each confirmed element it sets `**Verified:** true`. Like the SemanticAuditor, it works in rounds with Solution Proposals:

1. Run the **Grounder**. Each run is one round in `specification/proposals/env/v<R>/`: `report.md` lists the confirmed elements and one `ENV-UNRESOLVABLE` finding per element it could not confirm, including what it observed instead.
2. With findings, it writes at least three **environment Solution Proposals (ESP)** — Recommended, Alternative, and Own — each resolving all findings coherently with these actions:
   - **Fix:** align the `E-` item with what actually exists.
   - **Weaken:** keep a dependent requirement with less of the element.
   - **New:** add a replacement element or constraint.
   - **Drop:** remove the `E-` item together with every requirement that depends on it.
   - **Provision:** the element will be created by this project; it is not verified again.
   Every proposal lists its impact on dependent requirements and its compromises.
3. Accept exactly one proposal and re-run the Grounder. It writes the changes to `specification/rsf/v<N+1>/` and verifies again. If the proposal changed anything other than `E-` items, re-run the SemanticAuditor on the new version first.
4. Repeat until a round reports `Result: Cleared`.

---

## Step 4 — Architecture (optional)

**Prompt:** `sdais/agents/architect.md` | **Recommended model:** High-reasoning (e.g. Claude Opus or Sonnet)

Run the Architect if you want a human-approved architecture checkpoint before any code is written. This is particularly valuable for systems with non-trivial module boundaries or complex data flows — it surfaces structural disagreements early, when they are cheap to fix.

The Architect reads all cleared RSF items and their adopted libraries and produces this UTF-8 Markdown set under `specification/adf/v<N>/`:

- `adf-01-context-and-goals.md` — context, goals, stakeholders, scope, quality goals, and constraints.
- `adf-02-internal-architecture.md` — components, boundary contracts, data flows, and the Mermaid diagrams needed to describe the internal structure.
- `adf-03-external-architecture.md` — actors, external systems, integration contracts, trust boundaries, failure handling, flows, and the Mermaid diagrams needed to describe integrations.
- `adf-04-requirement-trace.md` — every active specification ID and title mapped to exact `Library References` (or `—`), architecture components, external interfaces, decisions, and verification.
- `adf-05-glossary.md` — project, domain, integration, component, data, and acronym terms.
- `decisions/adr-NNNN-<short-title>.md` — one ADR per significant architecture decision.

Every ADR contains Status, Context, Decision, Justification, Consequences, Alternatives, Relevant Requirements, and Verification Tests. Every entry in the final two sections uses `- **[<id>]:** <text>`, where the ID is a real specification ID and the text is its exact title.

Components and interfaces name the pinned libraries they realize. UI/design
languages belong in internal interfaces and relevant ADRs; API/schema/protocol
contracts belong in external architecture and integrations. The ADF links to
definitions instead of copying them and cannot weaken the composed RSF plus
library contract.

Review the complete ADF set and either approve it—set every core document to `**Status:** Approved` and every ADR to `**Status:** Accepted`—or reject it with written feedback for the Architect to revise. A fully approved ADF is read by the Generator as structural context; a partial set is ignored.

---

## Step 5 — Generate

**Prompt:** `sdais/agents/generator.md` | **Recommended model:** High-coding (e.g. Claude Sonnet)

The Generator reads the cleared RSF and synthesises a complete implementation
and its test suite under `implementation/` in one pass. It selects the
language-native structure, idioms, and implementation strategy within the
constraints you specified.

The Generator:

- Reads all active RSF items.
- Reads only the resolved libraries adopted by each active item.
- Reads the complete `specification/adf/v<N>/` set as structural context if all core documents are Approved and all ADRs are Accepted.
- Synthesises a complete implementation under `implementation/`.
- Writes the tests with the language's standard test framework: at least one test per active AC, a negative test per `(PRE)`, a positive test per `(POST)`, benchmarks for measurable NFR bounds where the build machine can check them, and boundary and conformance tests for adopted libraries.
- Writes one `[ANN]` block per callable unit, type, and test function. Every block starts with `(VERIFIED) false` and `(ROUND) 0`. Test blocks name the ACs, FRs, or NFRs they verify in `(ORIGIN)`.

Do not edit generated code by hand. Any manual change will be overwritten or will conflict with annotation state in the next round. Generator never writes product artefacts beside `AGENTS.md` or inside `sdais/`.

### What annotations the Generator writes

Every `[ANN]` block produced by the Generator contains:

| Label | Value at generation |
|---|---|
| `(ANN-ID)` | Freshly generated `ANN-<8-hex>`; stable for the lifetime of the unit |
| `(ORIGIN)` | RSF item IDs this unit implements, or that a test verifies |
| `(TASK)` | Declarative statement of what the unit does, or what a test verifies |
| `(CONTEXT)` | Where and why the unit is used |
| `(CONSTRAINT)` | Hard rules or invariants applying to this unit |
| `(PRE)` / `(POST)` | Preconditions and postconditions for functions and methods |
| `(INPUT)` / `(OUTPUT)` | Named parameters and return values with types |
| `(DEPENDS-ON)` | `ANN-<8-hex>` IDs of units this unit directly calls |
| `(AGENT)` | `Generator` |
| `(VERIFIED)` | `false` |
| `(ROUND)` | `0` |

These labels are the shared language that all subsequent agents read. They are what makes a stateless Reviewer or Refiner effective without needing access to the original conversation.

---

## Step 6 — Review

**Prompt:** `sdais/agents/reviewer.md` | **Recommended model:** High-reasoning (e.g. Claude Opus), run with a tool that can execute shell commands

Run the Reviewer after the Generator and after every Refiner pass. Each run is
one round in `specification/proposals/impl/v<R>/` and reviews the whole implementation, so
a fix that breaks an earlier one shows up again.

The Reviewer:

- Builds the implementation, runs the standard static check (for Go `go vet`), and runs the complete test suite.
- Checks every `[ANN]` block: `(ORIGIN)` points to active RSF items, the code does what `(TASK)` declares, `(PRE)`, `(POST)`, and `(CONSTRAINT)` hold, `(DEPENDS-ON)` is accurate, adopted libraries are honoured, and everything lies under `implementation/`.
- Checks that every active FR and AC is implemented and every AC is tested, and that no test is skipped, tautological, or weaker than its AC.
- Performs the security audit on every block: each `(CONSTRAINT:SEC)`, injection, broken authentication or access control, insecure defaults, sensitive data exposure, unsafe cryptography, hard-coded secrets, and unvalidated input to sensitive operations.
- Applies the checks of any review extension in your `AGENTS.md`.
- Sets `(VERIFIED)` on every block and never changes code or tests.

`report.md` lists the commands it ran and their results, all findings
(`BUILD-FAILURE`, `TEST-FAILURE`, `SPEC-VIOLATION`, `CONTRACT-MISMATCH`,
`TEST-GAP`, `SECURITY`, `LIBRARY-NONCONFORMANT`, `ROOT-PLACEMENT`), and the open
escalations. When there are findings, it writes **implementation Solution
Proposals (IMP)** that each resolve all findings with one strategy:
`prop-a-*` **Recommended** (the simplest coherent fix), `prop-b-*` and
`prop-c-*` two **Alternatives** that differ in strategy (for example a local fix
against a restructuring), and `prop-own.md` for **your own** solution. Each
proposal lists its changes per unit or file (`Fix`, `Rewrite`, `Add`, `Remove`,
`Move`, `Test`, `Escalate`), the dependent units and tests it affects, and its
compromises (`Trade-off`, `Deferred`, `Escalated`).

Proposals never weaken a requirement. A finding that can only be resolved by
changing the RSF or an architecture decision is **escalated** to you.

Results: `Cleared` (all builds and tests pass, no findings), `Findings`, or
`Blocked` (the build or tests could not be executed — use a tool that can run
them).

---

## Step 7 — Accept and Refine

**Prompt:** `sdais/agents/refiner.md` | **Recommended model:** High-coding (e.g. Claude Sonnet)

1. Read `specification/proposals/impl/v<R>/`. Set `**Status:** Accepted` in exactly one proposal, optionally after editing it, or complete and accept `prop-own.md`. Write feedback under `## Notes` if you like.
2. Run the **Refiner**. It implements every change of the accepted proposal exactly as written — code and tests — and nothing else. It touches tests only through `Test` changes, so tests are never weakened to make them pass. On every touched block it sets `(AGENT) Refiner`, `(VERIFIED) false`, and the round number, and documents changed descriptive labels with `(FIELD-CHANGE)`. It marks the proposal `Applied` and the round `Applied`.
3. Return to Step 6.

If you do not like any proposal, accept none and re-run the Reviewer: it
rejects the round and writes new proposals that differ in substance and follow
your Notes. The Refiner refuses to run with zero or several accepted proposals,
or when the accepted proposal cannot be applied as written.

Escalated findings stay listed in every following round until you amend the RSF
(increment the RSF version and re-audit from Step 2) or revise the architecture.
They are evidence that the specification and implementation cannot be
reconciled without changing the requirements.

---

## Step 8 — Human Approval Gate

When the Reviewer reports `Cleared` — the build and all tests pass and no finding remains — you make the final call. Settle open escalations first.

- **Approve** — synthesis is complete. Archive RSF files and annotated codebase together in git. Record the approval: `Approved: RSF v{{rsf_version}}, Review v{{review_round}}`.
- **Amend RSF** — requirements have changed or the result reveals a gap. Increment the RSF version, restart from Step 2 with the existing annotated codebase as context.
- **Reject** — the implementation is correct but you want a different approach. Provide written rationale and restart from Step 5.
