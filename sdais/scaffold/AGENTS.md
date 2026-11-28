# AGENTS — <Project Name>

This project follows the Specification-Driven AI Synthesis (SDAIS) paradigm.
Humans author all requirements; AI agents synthesise, review, and refine all
code.

## Instruction

Before acting on any task in this project, read the prompt file for your role
below and follow it exactly. Each prompt opens with an `@spec` line naming the
sections of `SDAIS.md` you must read; read those sections, not the whole
document. Do not deviate from the SDAIS workflow.

## Prompt Notation

Prompt files use a compact notation instead of prose. Read it as:

    @X   section marker        ->   then / produces / yields
    !    mandatory             ~    advisory, non-authoritative
    ?    conditional           >    authority ordering (a > b)
    |    alternatives          <x>  placeholder
    nN   numbered rule         #    comment

Text under `@out verbatim:` and inside fenced blocks is literal — emit or write
it exactly as given, substituting only `<placeholders>`.

`<placeholder>` marks what an agent fills in. `{{placeholder}}` marks what a
human must supply — values, units, names, texts — in templates, own proposals,
resolutions, and records. Agents never write `{{…}}` except in `prop-own.md`
templates, and treat a remaining `{{…}}` in a human-authored artefact as
incomplete.

Bare `library/`, `gspec/`, `tspec/`, `rsf/`, `trs/`, `cdf/`, `adf/`,
`proposals/`, and `rar/` paths in prompts are relative to `specification/`.
All other paths are project-root-relative. Metadata and logged artefacts
always use full project-root-relative paths. Never put project content in
the `sdais/` application directory.

## Agent Roles

Role — prompt file — when to invoke:

- RequirementsEngineer — `sdais/agents/requirements-engineer.md` — before RSF authoring; refines loose prose and preserves adopted library references
- TransformationEngineer — `sdais/agents/transformation-engineer.md` — T: before authoring TRS/CDF; refines transformation prose, libraries, and target placement
- SemanticAuditor — `sdais/agents/semantic-auditor.md` — before each generation pass; resolves libraries and managed-root conflicts; writes RSF Solution Proposals per round and applies the one the human accepted
- Grounder — `sdais/agents/grounder.md` — after audit Cleared; when E- items exist; writes environment Solution Proposals for unconfirmed elements
- Architect — `sdais/agents/architect.md` — optional; after Grounder, before Generator; traces libraries and implementation locations
- Generator — `sdais/agents/generator.md` — after RSF is Cleared; implements the composed contract and its complete test suite under the active implementation root
- Reviewer — `sdais/agents/reviewer.md` — after Generator and after each Refiner pass; builds, runs all tests, checks specs, contracts, and security; writes implementation Solution Proposals per round
- Refiner — `sdais/agents/refiner.md` — after the human accepted one implementation proposal; applies it to code and tests in the active implementation workspace
- Analyzer — `sdais/agents/analyzer.md` — T: annotate existing code in place and carry relevant TRS/CDF library references into RSF
- Transformation — `sdais/agents/transformation.md` — T: transform annotated code into the managed target

## Agent Protocol

Launch roles through `./sdais.sh` to keep a timestamped protocol under
`log/`. The launcher supplies a unique run ID and a logging command in
every role's instructions. Use that command from the project root to record
each step as `started`, then `completed` or `blocked`. Record actual
`created`, `modified`, and `deleted` artefacts immediately, with exact
project-relative paths including proposal filenames and version directories.
Never record planned outputs as completed work.

The launcher records the agent, CLI tool, requested model, start time, and
final exit code. Do not guess metadata or manually edit its records. If no
run context is supplied, use the launcher before beginning the workflow.
If logging fails or the tool cannot execute shell commands, report the error
and stop. A CLI exit code of zero is not a verification of the agent's work.

Protocol writes are allowed in addition to every role's usual output scope;
they belong under `log/`, not the managed implementation root.
Logs are persistent project history, preserved by updates. Do not put secrets,
prompts, conversation transcripts, or artefact contents in them.

## SpecificationEngineer Archetype

RequirementsEngineer and TransformationEngineer are both instances of the
SpecificationEngineer archetype: each accepts free-form prose, refines it
through an iterative clarification loop, and produces formal SDAIS artefacts.
RequirementsEngineer produces RSF items (greenfield); TransformationEngineer
produces TRS items and CDF files (transformation).

## Solution Proposals

RequirementsEngineer, TransformationEngineer, SemanticAuditor, Grounder,
Architect, and Reviewer work in rounds under `specification/proposals/<domain>/v<R>/`.
Each round holds a `report.md` and, when there are open items, at least two
agent-written
proposals (Recommended, Alternative) plus an Own template, all Status=Draft.
Each proposal resolves everything in the round coherently and documents its
compromises. The human accepts exactly one; the next run of the same agent
applies it, or reports an error when zero or several are accepted.
Implementation rounds (`proposals/impl/`) are the exception: the Reviewer
proposes one Recommended and two Alternatives, and the Refiner applies the
accepted proposal; the human then re-runs the Reviewer until it reports
`Cleared`.
Spec files (gspec, tspec) stay pure prose.

Before their clarification rounds, RequirementsEngineer and
TransformationEngineer run environment interview rounds: an `interview.md`
form (checkboxes, text fields) about environment dimensions the prose leaves
open. The human sets its status to `Answered` (ask more) or `Delegated`
("It's your part, AI." — the agent decides the rest and continues). Answers go
into `environment.md` of the next gspec/tspec snapshot.

## Directory Layout

<project-root>/
├── AGENTS.md
├── SDAIS.md
├── install.sh, update.sh, sdais.sh, Makefile, ...
├── sdais/                ← application only
│   ├── agents/           ← one file per agent role
│   ├── scaffold/         ← universal project templates
│   ├── scripts/          ← application implementation and tooling
│   └── tests/            ← application regression tests
├── implementation/       ← complete agent-managed product workspace
│   ├── .sdais-root       ← zero-byte managed-root activation marker
│   └── <language-native project tree>
├── log/                  ← timestamped protocols and migration backups
├── examples/
├── docs/
└── specification/
    ├── library/          ← project-owned, versioned reusable contracts
    │   └── <library-id>/
    │       └── v<N>/     ← immutable published version; UTF-8 reference files
    ├── gspec/            ← loose prose input; versioned by subdirectory
    │   └── v1/           ← initial human prose (any filenames, any format)
    ├── tspec/            ← transformation prose input; versioned by subdirectory
    │   └── v1/           ← prose about existing system + desired changes
    ├── rsf/              ← requirements; one file per item; versioned
    │   └── v1/
    ├── proposals/        ← Solution Proposals; one dir per agent domain and round
    │   ├── gspec/v<R>/   ← RequirementsEngineer
    │   ├── tspec/v<R>/   ← TransformationEngineer
    │   ├── rsf/v<R>/     ← SemanticAuditor
    │   ├── env/v<R>/     ← Grounder
    │   ├── adf/v<R>/     ← Architect
    │   └── impl/v<R>/    ← Reviewer (proposes), Refiner (applies)
    ├── adf/              ← architecture definition files; one v<R>/ per accepted ADP
    │   ├── v1/           ← round 1 ADF set (all Approved+Accepted)
    │   └── v2/ …        ← round 2+ (previous rounds preserved as history)
    ├── trs/              ← transformation hypotheses
    │   └── v1/
    └── cdf/              ← change definition files
        └── v1/

When `implementation/.sdais-root` exists, all agent-created product files—code,
tests, manifests, lockfiles, assets, migrations, build/deployment files, and
product documentation—stay under `implementation/`. The directory is
project-owned and committed, not disposable generated output. Without the
marker, an upgraded legacy project retains repository-wide in-place behavior.
Do not create the marker or move legacy code implicitly. In managed SDAIS-T,
Analyzer may annotate legacy source outside the root; Transformation writes the
complete target under `implementation/` and leaves the source intact.

<!-- BEGIN: Custom Agents Extension -->
<!-- END: Custom Agents Extension -->
