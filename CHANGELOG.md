# CHANGELOG

All notable changes to SDAIS are documented here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
SDAIS uses semantic versioning in the v0.x.0 pre-release series. The major
version will advance to v1.0.0 on first stable release.

---

## [Unreleased]

### Changed

- **Breaking directory layout.** `sdais/` now contains only the application:
  `agents/`, `scaffold/`, `scripts/`, and `tests/`. Project specification
  domains move to `specification/`, protocols to `log/`; `implementation/`,
  `examples/`, `docs/`, and root entry points retain their roles.
- `update.sh` migrates legacy directories after checking destination conflicts.
  It rewrites old specification and custom-agent paths, retaining original
  versions and a migration protocol under `log/migrations/`. Binary contracts,
  historical logs, and implementation sources remain unchanged.
- Distribution archives now include application tooling, tests, and examples.

## [v0.14.0] — 2026-11-11

### Added

- **Interactive launcher menu.** Running `./sdais.sh` without arguments prints
  all ten roles in workflow order with the recommended model for Claude,
  Codex, Gemini, and Ollama. Each entry carries a menu code (`C01`–`C10`,
  `X01`–`X10`, `G01`–`G10`, `O01`–`O10`); entering a code at the prompt
  launches that role, tool, and model. `q` quits; invalid codes re-prompt.
- **Model tiers per tool.** Reasoning-heavy roles use `claude-opus-5-5`,
  `gpt-6.1-sol`, `gemini-4-argon`, or `gpt-oss:20b`; synthesis roles use
  `claude-sonnet-5-5`, `gpt-6-luna`, `gemini-3.8-flash`, or
  `qwen3-coder:30b`. Each default can be overridden with
  `SDAIS_<TOOL>_REASONING` / `SDAIS_<TOOL>_CODING`.
- `./sdais.sh --help` prints the usage summary to stdout.
- **Solution Proposals for four agents.** RequirementsEngineer,
  TransformationEngineer, SemanticAuditor, and Grounder no longer resolve
  questions or findings one by one. Each run is a round under
  `sdais/props/<gspec|tspec|rsf|env>/v<R>/` with a `report.md` (all open
  questions or findings and the result, `Cleared` | `Findings`) and at least
  three proposals with status `Draft`: Recommended (`prop-a-*`), Alternative
  (`prop-b-*`, optional `prop-c-*`), and Own (`prop-own.md`, a template for the
  human's solution). IDs are `GSP-`, `TSP-`, `RSP-`, and `ESP-<R>-<X>`.
- **Homogeneous, documented proposals.** Every proposal resolves everything in
  its round with one strategy and documents its changes (prose edits for
  gspec/tspec; Fix, Weaken, New, Supersede, Split, Drop, Waive, or Provision
  for RSF items), its impact on unchanged items or passages, and its
  compromises — weakened bounds or ACs (e.g. speed or resources), dropped
  requirements, narrowed scope, waivers, provisions, and assumptions, each
  with its reason.
- **Single acceptance, automatic application.** The human sets exactly one
  proposal to `Accepted`, optionally after editing it. The next run of the
  same agent applies it — to a new prose snapshot `gspec|tspec/v<N+1>/`, or to
  `rsf/v<N+1>/` with tombstones for dropped, superseded, and split items —
  marks it `Applied` and the others `Rejected`, and analyses again. Zero or
  multiple acceptances reject the round and produce substantially different
  alternatives that honour the human's `## Notes`. Answers, compromises,
  waivers, and provisions of an applied proposal are binding and not raised
  again.
- **Grounder proposals.** Unconfirmed `E-` elements become `ENV-UNRESOLVABLE`
  findings with what was observed instead, resolved by environment proposals.
  `Provision` records an element that this project creates; it is not verified
  again. A proposal that changes non-`E-` items requires a SemanticAuditor
  re-run before grounding continues.
- **Implementation loop uses Solution Proposals.** The Reviewer works in
  rounds under `sdais/props/impl/v<R>/`. Each round's `report.md` records the
  build, static-check, and test results, all findings, and open escalations.
  When there are findings, it adds implementation proposals (`IMP-<R>-<X>`):
  one Recommended, two Alternatives (`prop-c-*` is required unless the
  findings admit no third strategy), and Own. Each proposal resolves all
  findings with one strategy and documents its changes per unit or file
  (`Fix`, `Rewrite`, `Add`, `Remove`, `Move`, `Test`, `Escalate`), the
  dependent units and tests it affects, and its compromises (`Trade-off`,
  `Deferred`, `Escalated`). Results: `Cleared`, `Findings`, `Blocked`, and
  `Applied`.
- **Reviewer builds, tests, and audits security.** It runs the build, the
  standard static check, and the complete test suite every round, checks test
  coverage and fidelity, and performs the security audit formerly done by the
  SecurityAuditor. New review finding categories: `BUILD-FAILURE`,
  `TEST-FAILURE`, `SPEC-VIOLATION`, `CONTRACT-MISMATCH`, `TEST-GAP`,
  `SECURITY`, `LIBRARY-NONCONFORMANT`, `ROOT-PLACEMENT`. The Reviewer needs
  shell execution; without it a round reports `Blocked` and never `Cleared`.
- **Refiner applies the accepted proposal.** It implements exactly the
  accepted IMP proposal in code and tests, touches tests only through `Test`
  changes, and never sets `(VERIFIED) true`. With zero or several accepted
  proposals, or a proposal that cannot be applied as written, it writes
  nothing. To get new alternatives, re-run the Reviewer without accepting.
- **Generator writes the tests.** Implementation and complete test suite are
  produced in one pass; test functions carry `[ANN]` blocks whose `(ORIGIN)`
  names the ACs, FRs, or NFRs they verify.
- **Findings left the `[ANN]` blocks.** `(FINDING:n)`, `(SEVERITY:n)`,
  `(HINT:n)`, `(FINDING:n:STATUS)`, and `(FIELD-CHANGE:n)` are no longer
  written; the Refiner documents changed descriptive labels with
  `(FIELD-CHANGE) IMP-<R>-<X> F<n> — <why>`. Existing labels remain as legacy
  history.
- **Custom auditors are review extensions.** Custom agents whose Triggers name
  the review round are applied by the Reviewer in the same round, so their
  findings share its report and proposals.
- **Environment interview.** Customers often leave out the environment they
  take for granted. So before their clarification rounds the
  RequirementsEngineer and TransformationEngineer run interview rounds about
  environment dimensions the prose leaves open: operating systems, user
  interface, language and runtime, existing systems, dependency policy,
  deployment, operations, data, security, hardware, and development
  environment. Each round is an `interview.md` form with checkboxes and text
  fields in `props/gspec|tspec/v<R>/`. The human sets its status to
  `Answered` (ask more) or `Delegated` ("It's your part, AI."), and a
  per-question `Your part, AI` box delegates a single question. The next run
  writes the answers, plus the values the agent decided on delegation, into
  `environment.md` of a new gspec/tspec snapshot. After `Delegated` it
  continues with the normal clarification rounds. The TransformationEngineer
  asks about the as-is and the to-be environment and pre-ticks as-is values
  found in the codebase.
- **Provisioned environment items.** RSF generation turns `environment.md`
  into `C-` items and `E-` items. An `E-` item for infrastructure the project
  creates gets `**Verified:** Provisioned`, and the Grounder reports it as
  provisioned instead of failing to find it.

### Changed

- **Lifecycle diagrams in Mermaid.** The SDAIS-G lifecycle and the SDAIS-T
  extended lifecycle in the specification are Mermaid flowcharts instead of
  ASCII art. They show the RSF Solution Proposal loop, the approval gate's
  reject-and-regenerate path, and adopted libraries as inputs.
- **Usage guide steps in workflow order.** The specification's steps now run
  in execution order and match the greenfield guide: −1 Initialise, −1b
  Update, 0 Requirements Engineering (was −2), 1 RSF, 2 Semantic Audit (was 0),
  3 Infrastructure Grounding (was 0.4), 4 Architecture Definition (was the
  unnumbered Step 1b), 5 Generator, 6 Review, 7 Refine, 8 Approval (were
  2–5). SDAIS-T Transformation Engineering is Step 0 (was −2), matching the
  transformation guide.
- **Common `{{placeholder}}` notation.** Every value a human must supply —
  in RSF and TRS templates, `prop-own.md`, Analyzer finding resolutions,
  custom agent entries, and the approval record — uses `{{snake_case}}`.
  Template guidance moved from `[bracketed text]` into HTML comments; dates are
  `{{yyyy_mm_dd}}`. `<angle>` placeholders remain for agent-filled shapes. An
  active RSF item that still contains a `{{placeholder}}` is `INCOMPLETE`.
  `install.sh` no longer stamps the install date into templates.
- **Pure prose specs.** gspec and tspec files no longer receive `[[QN]]`
  markers or `## Questions` sections; questions and answers live in
  `sdais/props/`. Files from earlier versions with markers or question
  sections are still accepted: answered entries count as spec text, open ones
  become questions of the next round.
- **Findings placement.** Only the Analyzer still appends per-item
  `## Findings` with Hint and Resolution. The specification's generic
  "Solution Proposals" section, Steps 0, 2, and 3, the SDAIS-T steps, the
  greenfield and transformation guides, README, introduction, glossary,
  `AGENTS.md`, and the line-counter example describe the new rounds.
  `update.sh` treats `sdais/props/**` as project content. Pending old-style
  SemanticAuditor or Grounder findings in `rsf/v<N+1>/` should be resolved
  before upgrading; the new agents read only requirement text.
- Launcher help, README, specification, and greenfield guide use current model
  IDs and list all four supported tools.
- `install.sh` mentions the interactive menu in its next-step output.
- Version bumped from v0.13.0 to v0.14.0 in the specification, guides,
  installer, and updater.

### Removed

- **SecurityAuditor** and **TestGenerator** roles and their prompts;
  `update.sh` deletes `security-auditor.md` and `test-generator.md` from
  upgraded projects.
- **TDD mode**, the `C-NNNN: Generation mode: TDD` trigger, and the
  `(TEST-MODE)` label. An existing TDD constraint has no effect and can be
  dropped.

## [v0.13.0] — 2026-10-08

### Added

- **Versioned local reference libraries.** Installed projects now have an empty,
  project-owned `sdais/library/` root. Reusable contracts live under
  `sdais/library/<library-id>/v<N>/`; published versions are immutable and are
  normative only when explicitly adopted.
- **Canonical `Libraries` header.** RSF, TRS, and CDF items may adopt one or
  more exact files with `- **Libraries:** sdais/library/.../v<N>/<file>`, with
  optional Markdown heading anchors. `Source` remains provenance.
- **Library-aware lifecycle.** RequirementsEngineer and
  TransformationEngineer preserve scoped adoption; SemanticAuditor validates
  paths, anchors, UTF-8 files, confined links, and composed-contract semantics;
  Architect traces libraries; synthesis, transformation, review, refinement,
  testing, and relevant security audits use the same pinned files.
- **`LIBRARY-UNRESOLVABLE` finding category** for malformed, missing,
  unreadable, unversioned, escaping, or anchor-less references.
- **Library support verification** covering fresh installation, update
  preservation across two versions, Custom Agents Extension preservation,
  managed prompt mirrors, header placement, and positive/negative reference
  cases.
- **Line-counter library fixture.** The example now ships a small pinned CSV
  record-format contract, explicitly adopts it from prose, and documents that
  only dependent RSF items receive `Libraries` while the library creates no
  standalone requirements.
- **Developer release automation.** `make check`, `make release`, and
  `make verify` drive repository checks, temporary staging, archive creation,
  installation/update verification, preservation checks, and SHA-256 output.
  Generated archives are written to the ignored `dist/` directory; developer
  scripts, tests, and project libraries are excluded from distributions.
- **Managed implementation root.** Fresh projects activate the fixed,
  language-neutral `implementation/` workspace with a zero-byte `.sdais-root`
  marker. Source, tests, manifests, assets, migrations, and build/deployment
  files stay below it; managed SDAIS-T writes a separate complete target there.

### Changed

- All RSF and TRS templates include the optional `Libraries` field immediately
  after `Source`; normative and user documentation explain authority,
  lifecycle, TDS and external API examples, auditing, versioning, and
  compatibility.
- `install.sh` creates `sdais/library/` without bundled project contracts.
  `update.sh` explicitly treats every `sdais/library/**` file as project-owned
  content and never rewrites or removes it.
- Fresh installation creates `implementation/.sdais-root`. Update preserves
  existing implementation content, never activates the root in an unmarked
  legacy project, and never moves legacy code; unmarked projects retain the
  prior in-place behavior until an explicit human migration.
- Version bumped from v0.12.2 to v0.13.0 in the specification, guides,
  installer, and updater.

## [v0.12.2] — 2026-10-01

### Changed

- **The release tarball is now the complete distribution package.**
  `sdais-v0.12.2.tgz` contains the install, update, and launcher scripts;
  `SDAIS.md`, README, changelog, and license; and the complete `scaffold/` and
  `docs/` trees. It expands directly into the current directory without a
  version-named parent directory.
- **Installation is archive-first.** Create a project directory, copy or
  download the release tarball into it, unpack it, and run `./install.sh`.
  README, greenfield, transformation, and normative documentation now describe
  the same four-step flow.
- **Unpacked scaffold takes precedence.** `install.sh` and `update.sh` use the
  bundled `scaffold/` directory before considering a same-named release
  archive left in the project root after extraction.
- Version bumped to v0.12.2 in the specification, guides, installer, and
  updater.

## [v0.12.0] — 2026-09-28

### Changed

- **Designer renamed to Architect.** The role, compact prompt, launcher example,
  scaffold instructions, normative specification, workflow documentation, and
  glossary now consistently use `Architect` and `architect.md`. The updater
  removes the obsolete managed `designer.md` prompt from existing projects.
- **ADF expanded from one document to a reviewable document set.** The Architect
  now writes five sortable UTF-8 Markdown files named `adf-01-` through
  `adf-05-` for context and goals, internal architecture, external architecture,
  requirement trace, and glossary, plus one ADR per significant decision under
  `sdais/adf/v<N>/decisions/`.
- **Architecture approval is atomic.** The Generator consumes an ADF set only
  when all five core documents are Approved and every ADR is Accepted; partial
  sets are ignored. RSF remains authoritative over ADF.
- **Architect prompt follows the compact v0.11.0 notation.** It declares only
  inputs, artefacts, invariant shapes, and validation rules needed by the role,
  including cross-document component naming and complete RSF traceability.
- **Launcher examples use the distribution filename.** README, guides, examples,
  installer output, and launcher help now consistently invoke `./sdais.sh`
  from the project root instead of the optional global `sdais` alias.
- Version bumped from v0.11.0 to v0.12.0 in the specification, guides, installer,
  and updater.

### Added

- **Standalone Architecture Decision Records.** Every ADR contains Status,
  Context, Decision, Justification, Consequences, Alternatives, Relevant
  Requirements, and Verification Tests. Every entry in the final two sections
  uses `- **[<id>]:** <text>`, with a real specification ID and its exact title.
- **Internal and external Mermaid views.** Each architecture description
  requires at least one Mermaid diagram and additional flow or sequence diagrams
  wherever non-trivial behaviour or integration would otherwise be ambiguous.
- **Requirement-to-architecture trace.** Every active FR, NFR, C, E, and AC maps
  to architecture components, external interfaces, decisions, and verification;
  every active FR maps to at least one internal component and verification.

## [v0.11.0] — 2026-09-27

### Changed
- **All 12 agent prompts rewritten in a compact structural notation.** Prompts are
  now read by agents, not by humans, so they drop prose, Markdown decoration, and
  tables in favour of `@section` markers and ASCII sigils (`->`, `!`, `~`, `?`,
  `>`, `|`). The notation legend lives in `AGENTS.md` (read once per session)
  rather than in each prompt file. Semantics are unchanged: every obligation,
  finding category, file-format template, and `Output exactly:` block from
  v0.10.0 is preserved, with all literal output kept byte-for-byte under
  `@out verbatim:`. Net 17% smaller across the prompt set — 50% on rule-only
  prompts such as `generator.md`, 12–16% on prompts dominated by incompressible
  verbatim templates.
- **Prompts now declare the SDAIS.md sections they need** via an `@spec` line
  (e.g. `@spec SDAIS.md#annotation-syntax #syntax-table`), and `AGENTS.md`
  instructs agents to read those sections rather than the whole document.
  Per-role budgets range from 2% to 32% of SDAIS.md against 100% previously.
- **Artefact header fields are now list items** (`- **Status:** Active`
  instead of `**Status:** Active`). Consecutive plain field lines form one
  Markdown paragraph and run together in previewers. Applies to RSF and TRS
  templates, the formats in every prompt (RSF, TRS, CDF, ADF, finding entries),
  and the examples in `SDAIS.md` and `docs/TRANSFORMATION.md`. The Grounder now
  replaces the `**Verified:**` line in place rather than appending one.
- **SemanticAuditor findings offer solution variants instead of a hint.** The
  `**Hint:**` line and empty `**Resolution:**` field are replaced by two to
  four tickable variants (`- [ ] **V1 — Fix** (recommended): …`) plus a fixed
  `Own` option. Each variant is a complete resolution — for Fix, Supersede, and
  Split the exact replacement requirement text — with `{{snake_case}}`
  placeholders for details only the human can supply. The human ticks one and
  fills its placeholders; a finding counts as resolved when exactly one variant
  is ticked and contains no `{{placeholder}}`. Placeholders use double braces
  because previewers swallow `<angle>` text as HTML. Grounder and Analyzer
  findings keep the hint and resolution form.
- **`**Source:**` precedes `**Verified:**` in E- items.** The RSF file format
  in `SDAIS.md` and the E- template had `Verified` first, contradicting the
  RequirementsEngineer prompt; `Source` first is now canonical everywhere.
- **`AGENTS.md` role table replaced with a plain list.** Table pipes and
  alignment padding cost more than they conveyed to an agent reader.
- Version bumped from v0.10.0 to v0.11.0.
- `install.sh` and `update.sh` version strings updated to v0.11.0.

### Added
- **`examples/line-counter/`** — a minimal SDAIS-G fixture for evaluating the
  workflow end to end. Fifteen lines of deliberately loose prose that exercise
  every RSF item type and force a RequirementsEngineer Mode A pass before
  Mode B. Not part of the scaffold; nothing under `examples/` ships into user
  projects.
- **`examples/line-counter/bootstrap.sh`** — scaffolds the fixture into a
  target directory given as its argument and generates `data/records.csv` at a
  requested size (`--rows N` or `--size 500M`, with K/M/G suffixes).
  `--malformed N` injects malformed rows — too few fields, one field too many,
  and an unterminated quote, in rotation — spread evenly by progress through
  the file so the count is exact in both modes. The CSV directory is what the
  fixture's `SDAIS_DEMO_INPUT` environment item points at, giving the Grounder
  a real element to confirm. `--force` replaces only a directory that already
  looks like a bootstrapped fixture.

### Fixed
- **`sdais.sh` now launches Codex with role instructions.** The unsupported
  Codex `--system-prompt` flag is replaced with the `developer_instructions`
  configuration override, with multiline prompts safely encoded as TOML.
  Claude continues to receive the role through `--append-system-prompt`.
- **The line-counter fixture now generates locale-independent decimal values.**
  `bootstrap.sh` runs AWK with the C numeric locale so amounts use a decimal
  point and remain one CSV field on systems configured with a decimal comma.
- **`update.sh` aborted on every run.** It scanned
  `scaffold/sdais/rar/` for templates, a directory that has never existed in the
  scaffold; under `set -e` the failing `find` terminated the script before it
  restored the project name in `AGENTS.md` or re-injected the Custom Agents
  Extension block. The scan is now guarded by a directory check.

---

## [v0.10.0] — 2026-05-31

### Added
- **RequirementsEngineer agent** (`sdais/prompts/requirements-engineer.md`) — new
  role that bridges free-form human prose and the formal RSF. Operates in two
  auto-detected modes:
  - *Clarification mode*: reads `sdais/spec/v<N>/`, incorporates answered `[[AN]]`
    responses into prose, inserts new `[[QN question?]]` markers for every remaining
    ambiguity (undefined terms, missing measurable bounds, absent acceptance
    criteria), and writes the result to `sdais/spec/v<N+1>/`.
  - *RSF Generation mode*: triggered automatically when no open `[[QN]]` markers
    remain; derives FR, NFR, C, E, and AC items from the clean prose and writes
    them to `sdais/rsf/v1/`, each carrying a `**Source:**` field.
- **TransformationEngineer agent** (`sdais/prompts/transformation-engineer.md`) —
  first-class peer of RequirementsEngineer for the transformation workflow. Operates
  in the same two auto-detected modes with the same `[[QN]]/[[AN]]` clarification
  protocol, but reads from `sdais/tspec/v<N>/` and produces:
  - TRS hypothesis items in `sdais/trs/v1/`, each with a `**Confidence:**` field
    (High / Medium / Low) inferred from answer evidence quality, and a `**Source:**`
    field.
  - CDF files in `sdais/cdf/v1/` with `**Status:** Draft`; human promotes to
    `Active` before running the Transformation agent.
- **SpecificationEngineer archetype** — RequirementsEngineer and
  TransformationEngineer are named as the two built-in instances of the
  SpecificationEngineer pattern (prose in → formal spec out → `[[QN]]/[[AN]]`
  refinement loop). Documented in `SDAIS.md` and `scaffold/AGENTS.md`.
- **`sdais/spec/` directory** — versioned directory tree for pre-RSF prose.
- **`sdais/tspec/` directory** — versioned directory tree for transformation
  prose input (parallel to `spec/`).
- **`sdais/trs/` directory** (replaces `sdais/res/`) — versioned directory tree
  for TRS hypothesis items.
- **TRS item templates**: `trs-fr-0000-template.md`, `trs-nfr-0000-template.md`,
  `trs-c-0000-template.md` added to `scaffold/sdais/trs/v1/`.
- **`**Source:**` field** on all five RSF item templates and on CDF files. Also
  present on TRS item templates.
- **`**Status:** Draft`** value for CDF files — generated by TransformationEngineer;
  must be promoted to `Active` by the human before the Transformation agent runs.
- **Step −2 — Requirements Engineering** in `SDAIS.md` — normative section
  (five sub-steps) documenting the prose-to-RSF workflow.
- **SDAIS-T Step −2 — Transformation Engineering** in `SDAIS.md` — symmetric
  normative section (five sub-steps) documenting the prose-to-TRS+CDF workflow.
- **Step 0** added to `docs/GREENFIELD.md` — optional RequirementsEngineer
  on-ramp with updated Mermaid diagram.
- **Step 0** added to `docs/TRANSFORMATION.md` — optional TransformationEngineer
  on-ramp with updated Mermaid diagram.

### Changed
- **Full rename: "re-engineering" → "transformation"** across all documentation,
  artefact names, directory names, and agent names:
  - SDAIS-RE → SDAIS-T
  - `docs/RE-ENGINEERING.md` → `docs/TRANSFORMATION.md`
  - Re-engineering agent → Transformation agent
  - `scaffold/sdais/prompts/re-engineering.md` → `scaffold/sdais/prompts/transformation.md`
  - RES (Re-engineering Specification) → TRS (Transformation Specification)
  - `sdais/res/v<N>/` → `sdais/trs/v<N>/`
  - `res-fr-`, `res-nfr-`, `res-c-` item prefixes → `trs-fr-`, `trs-nfr-`, `trs-c-`
  - `(AGENT) Re-engineering` → `(AGENT) Transformation`
  - `RES-CONTRADICTS-CODE` RAR category → `TRS-CONTRADICTS-CODE`
- **Transformation prompt** (`transformation.md`): `(AGENT)` value updated to
  `Transformation`; references to `res/` updated to `trs/`; TRS item ID format
  updated to `TRS-FR-NNNN` etc.
- **Analyzer prompt**: `(ORIGIN)` now set to confirmed TRS item IDs where a
  confident mapping exists; finding category updated to `TRS-CONTRADICTS-CODE`.
- **Model tier table** in `SDAIS.md`: TransformationEngineer row added (High
  reasoning recommended); Transformation agent row updated.
- **Agent Role Values table** in `SDAIS.md`: `TransformationEngineer` and
  `Transformation` entries; `Re-engineering` removed.
- **Annotation mutation rules table** in `SDAIS.md`: `Re-engineering` row renamed
  to `Transformation`.
- **`(CONFIDENCE)` label** in `SDAIS.md`: now written by TransformationEngineer
  (on TRS items) in addition to Analyzer (on ANN blocks).
- **Directory structure** in `SDAIS.md` and `AGENTS.md`: `res/` → `trs/`; `tspec/`
  added; `transformation-engineer.md` and `transformation.md` in `prompts/`.
- **Version directory semantics** in `SDAIS.md`: `tspec/` and `trs/` semantics
  documented.
- **Update table** in `SDAIS.md`: `tspec/v*/*.md` and `trs/v*/*.md` added to the
  "left untouched" column.
- **`docs/INTRODUCTION.md`**: TransformationEngineer added to the agent table;
  "SDAIS-RE" → "SDAIS-T"; link updated from `RE-ENGINEERING.md` to `TRANSFORMATION.md`.
- **`docs/GLOSSARY.md`**: SDAIS-RE → SDAIS-T; RES section renamed to TRS; prefixes
  updated; Agent Role Values updated.
- **`README.md`**: "The Human Loop — Re-Engineering" → "The Human Loop —
  Transformation"; Phase 0 (TransformationEngineer) added; link updated.
- Version bumped from v0.9.0 to v0.10.0.
- `install`, `update`, and `sdais` version strings updated to v0.10.0.

---

## [v0.9.0] — 2026-05-09

### Added
- `docs/GLOSSARY.md` — new reference document listing all paradigm acronyms,
  document set acronyms (RSF, RAR, RES, CDF, ADF), RSF item types, RAR
  finding categories, RES item types, CDF category prefixes, and the complete
  `[ANN]` annotation block identifier set (core labels, specialised constraint
  labels, structural labels, traceability labels, review finding labels, and
  agent role values).

### Changed
- **`README.md`** rewritten: now a concise entry point covering the
  installation procedure and the human-controlled loops for both greenfield
  and re-engineering workflows. Detailed concepts and step-by-step
  instructions moved to the `docs/` guides. Links added to
  `docs/INTRODUCTION.md`, `docs/GREENFIELD.md`, `docs/RE-ENGINEERING.md`,
  and `docs/GLOSSARY.md`.
- **`docs/INTRODUCTION.md`** rewritten: narrative document taking the reader
  through the long-term problem SDAIS addresses (broken intent-to-artefact
  chain), the specification-as-truth premise, the team-of-specialists model
  with a full prompt-and-recommended-model table, the role of `[ANN]`
  annotation blocks as inter-agent memory, and the complete development
  lifecycle. Links added to `docs/GREENFIELD.md`, `docs/RE-ENGINEERING.md`,
  and `docs/GLOSSARY.md`.
- **`docs/GREENFIELD.md`** enhanced: Mermaid process diagram added; each
  step now carries a `Prompt` and `Recommended model` header; Generator step
  expanded with a table of all annotation labels and their initial values;
  explanatory context added to every step explaining *why* it matters.
- **`docs/RE-ENGINEERING.md`** enhanced: Mermaid process diagram added; each
  step now carries a `Prompt` and `Recommended model` header; language-reset
  behaviour for `lang-` CDFs documented; step numbering extended through 10
  to show alignment with the greenfield loop. Links added to
  `docs/GREENFIELD.md` and `docs/GLOSSARY.md`.
- Version bumped from v0.8.0 to v0.9.0 (2026-05-08).
- `install.sh` and `update.sh` version strings updated to v0.9.0.

---

## [v0.8.0] — 2026-05-03

### Added
- **`install.sh`** — shell script that installs the SDAIS scaffold into a new
  project from the tgz release or the `scaffold/` directory. Replaces the
  token-expensive Initialiser agent. Usage: `bash install.sh <project-name>`.
- **`update.sh`** — shell script that upgrades an existing project's scaffold
  to the current SDAIS version while leaving all project content (RSF, RAR,
  RES, CDF, ADF, source files) untouched. Preserves the Custom Agents
  Extension block in `AGENTS.md`. Usage: `bash update.sh [--from <version>]`.
- **`scaffold/`** directory — standalone scaffold files extracted from the
  former `SDAIS-INIT.md`: all 10 agent prompt files under
  `scaffold/sdais/prompts/`, all 6 template files, and the `AGENTS.md`
  template. These files are the source for the tgz release artefact.
- **Agent Environment and Model Contract** section — new normative section
  between Reasoning and Directory Structure. Defines minimum agent capability
  requirements, a recommended model-tier table (with examples for each agent
  role), guidance on pinning model versions per round, and agent output storage
  rules (`sdais/` + git history as the authoritative audit trail; optional
  `sdais/logs/` for execution transcripts).

### Changed
- **Conflict resolution rule** added to Reasoning section: RSF is always
  authoritative over ADF and generated code; ADF is authoritative over
  generated code when there is no RSF conflict. No agent may silently reconcile
  a conflict — disagreements must be surfaced as `(FINDING:n)` or RAR findings.
- **Step 5 — Human Approval Gate** extended with three normative sub-sections:
  - Rollback procedure: how to recover from an irrecoverably diverged codebase
    using git without discarding the RSF.
  - Escalation: mandatory halt-and-document rule when Waive → RSF-amend cycles
    repeat more than twice without convergence.
  - Approval record: minimum commit-message format `Approved: RSF v<N>, Round <R>`.
- **Step −1 and Step −1b** in `SDAIS.md` updated: replaced agent-based
  Initialiser/Updater instructions with `install.sh` and `update.sh` usage.
  Directory structure and distribution-file descriptions updated accordingly.
- **`AGENTS.md` template** updated: Initialiser and Updater rows removed
  (no longer AI agent roles); layout section updated to remove
  `SDAIS-INIT.md` and `SDAIS-UPDATE.md`.
- Version bumped from v0.7.0 to v0.8.0.

### Removed
- `SDAIS-INIT.md` — superseded by `install.sh` + `scaffold/`.
- `SDAIS-UPDATE.md` — superseded by `update.sh`.

---

## [v0.7.0] — 2026-05-03

### Added
- `sdais/prompts/security-auditor.md` — SecurityAuditor prompt defined for
  the first time; previously referenced but never written.
- `docs/` directory replacing `HOWTO.md`: three focused guides covering
  introduction and concepts (`docs/INTRODUCTION.md`), the greenfield workflow
  (`docs/GREENFIELD.md`), and the re-engineering workflow
  (`docs/RE-ENGINEERING.md`).

### Changed
- `SDAIS-INIT.md` made fully self-contained: all 10 agent prompts, 5 RSF item
  templates, and 1 RAR finding template are embedded using
  `--- BEGIN FILE / --- END FILE` delimiters. A fresh project deployment
  requires only the three distribution files.
- `SDAIS-UPDATE.md` updated to extract all prompt and template content from
  `SDAIS-INIT.md` delimiters rather than reading existing standalone files.
- `SDAIS-UPDATE.md` now explicitly preserves `sdais/adf/v*/*.md` files
  (Architecture Definition Files) in the protected file list.
- Version numbering changed from sequential integers (v1–v6) to semantic
  versioning (v0.1.0–v0.7.0).

### Removed
- `HOWTO.md` superseded by `docs/INTRODUCTION.md`, `docs/GREENFIELD.md`,
  and `docs/RE-ENGINEERING.md`.

---

## [v0.6.0] — 2026-05-02

### Added
- **Grounder agent** (Step 0.6): mandatory when `E-` items are present;
  verifies each named infrastructure element before generation; sets
  `**Verified:** true` on confirmed items; opens `ENV-UNRESOLVABLE` RAR
  findings for unconfirmed items.
- **Designer agent** (Step 1b, optional): produces an Architecture
  Definition File (ADF) at `sdais/adf/v<N>/design.md` from cleared RSF
  items; runs between Grounder and Generator; requires human approval gate.
- **ADF artefact** (`sdais/adf/v<N>/design.md`): covers module
  decomposition, API surfaces (signatures and contracts), data flows, and
  design decisions traceable to RSF item IDs.
- `adf/` directory in the project tree alongside `rsf/`, `res/`, `cdf/`,
  `rar/`.
- **TDD mode** (Step 2, optional): activated by a `C-` RSF item; the
  TestGenerator runs before the Generator and produces pre-implementation
  test stubs; the Generator then targets 100% pass rate on those tests.
- `(DEPENDS-ON)` annotation label: cardinality 0–n, scope function/method
  and type; written by Generator and Re-engineering; lists `ANN-<8-hex>`
  IDs of directly called or structurally required units on one line.
- `(TEST-MODE)` annotation label: cardinality 0–1, scope function/method;
  written by TestGenerator in TDD mode only; value `TDD`.
- `ENV-UNRESOLVABLE` RAR finding category: applies to greenfield and
  SDAIS-RE workflows; written by the Grounder agent.
- `**Verified:**` field on `E-` item files: values `Pending` (initial) or
  `true` (confirmed by Grounder).
- Dependency cascade check in the Reviewer: when a block is set
  `(VERIFIED) false`, all blocks whose `(DEPENDS-ON)` references that
  block's `(ANN-ID)` receive a Medium-severity cascade finding.
- `sdais/prompts/designer.md` and `sdais/prompts/grounder.md` — new
  standalone prompt files.
- `sdais/prompts/test-generator.md` — new standalone prompt file covering
  Standard and TDD modes.

### Changed
- Lifecycle diagram extended with Grounder and Designer boxes between the
  Semantic Audit Cleared gate and the Generator box.
- Generator prompt updated: reads ADF if present and Approved; writes
  `(DEPENDS-ON)` on every callable unit and type.
- Reviewer prompt updated: added cascade check (step 7) and updated
  summary format to report cascade findings count.
- TestGenerator prompt updated: describes Standard and TDD modes; TDD mode
  writes `(TEST-MODE) TDD` on every block.
- SDAIS-INIT.md and prompts/init.md updated: Grounder and Designer added
  to the Agent Roles table and Directory Layout.
- SDAIS-UPDATE.md and prompts/update-sdais.md updated: grounder and
  designer added to the prompt refresh list.
- Annotation Mutation Rules table: Generator row updated for `(DEPENDS-ON)`;
  TestGenerator row updated for TDD-mode block writing; Designer and
  Grounder rows added (neither writes `[ANN]` blocks).
- Agent Role Values table: Designer and Grounder entries added.
- RAR Finding Categories table: `ENV-UNRESOLVABLE` added.
- RSF Individual File Format: `**Verified:**` field added for `E-` items.
- `e-0000-template.md` template updated to include `**Verified:** Pending`.
- README.md Agent Roles table: Grounder and Designer added.

---

## [v0.5.0] — 2026-05-02

### Added
- `(ANN-ID)` label: stable, unique identifier on every `[ANN]` block; format
  `ANN-<8-hex>`; generated once by Generator or Analyzer; never modified thereafter.
- SDAIS-RE extension covering re-engineering of existing codebases:
  - RES artefact (`sdais/res/v<N>/`) — hypothesis files with Confidence and Status fields.
  - CDF artefact (`sdais/cdf/v<N>/`) — orthogonal, combinable transformation specifications.
  - Analyzer agent — annotates existing code additively, derives RSF items, opens RAR findings.
  - Re-engineering agent — applies CDF transformations while preserving all `(ANN-ID)` values.
  - Extended lifecycle diagram for the re-engineering workflow.
- `(CONFIDENCE)` annotation label — cardinality 0–1, written by Analyzer only, marks
  inferred annotations as `Inferred-High`, `Inferred-Medium`, or `Inferred-Low`.
- Two new RAR finding categories for SDAIS-RE workflows: `RES-CONTRADICTS-CODE` and
  `CODE-INTENT-UNCLEAR`.
- `AGENTS.md` Custom Agents Extension: HTML-comment markers
  `<!-- BEGIN: Custom Agents Extension -->` / `<!-- END: Custom Agents Extension -->`,
  update contract, entry schema, and two worked examples (`DomainAuditor`,
  `ComplianceAuditor-GDPR`).
- `(ANN-ID)` split/merge rules for the Re-engineering agent: original ID follows
  primary responsibility unit on split; merged units list all original IDs
  comma-separated.

### Changed
- All `[ANN]` code examples (Go, Python, Java — Generator, Reviewer, Refiner,
  FIELD-CHANGE states) updated to include `(ANN-ID)` as the first label.
- Generator prompt updated to require cryptographically random `(ANN-ID)` generation,
  unique across the entire codebase.
- All agent prompts extracted from inline SDAIS.md text into standalone files under
  `sdais/prompts/`.
- Directory structure extended with `res/` and `cdf/` directories and new prompt
  entries `analyzer.md` and `re-engineering.md`.
- Annotation Mutation Rules table extended with Analyzer and Re-engineering rows.
- Agent Role Values table extended with Analyzer and Re-engineering entries.

---

## [v0.4.0] — 2026-04-28

### Added
- `update-sdais.md` prompt and **Updater** agent role for refreshing scaffolding
  when `SDAIS.md` itself is upgraded without disturbing project-specific content.
- Explicit table distinguishing what the Updater refreshes vs. what it leaves untouched.
- `(FIELD-CHANGE:n)` label: Refiner documents which descriptive annotation field
  was changed and why when a code fix makes the original description incorrect.
- `(CONSTRAINT:AVAIL)`, `(CONSTRAINT:CONSIST)`, `(CONSTRAINT:COMPAT)` specialised
  constraint labels added to the Syntax Table.
- `SemanticAuditor` added as a named agent role value for `(AGENT)`.
- RAR finding `Status` values table (`Open`, `Resolved`, `Waived — <rationale>`).
- Reference syntax clarification: `[RSF-<TYPE>-NNNN-V<N>]` identifies a specific
  RSF item at a specific version.
- `Template` added as a valid RSF item `Status` value.
- Template Files section with inline content for all six scaffold files.
- Note explaining why dates are not embedded in filenames (git history is authoritative).
- `SDAIS-INIT.md` and `SDAIS-UPDATE.md` distribution files at the `sdais/` root;
  three-file deployment model introduced.

### Changed
- Directory structure moved all specification and workflow artefacts under `sdais/`
  at the project root; `AGENTS.md` remains at the project root.
- RSF and RAR items are now individual files (one file per item) rather than a
  single monolithic document per version.
- Version directory semantics clarified: only new or amended items live in `rsf/vN/`;
  unchanged items remain in their original version directory.
- Audit History section is now absent from RSF items until after the first amendment.
- `(WAIVED-RAR-V<N>-F<nn>)` resolution action added to the RSF item Audit History
  format for Waive resolutions.
- Reviewer and Refiner prompt outputs made more precise; both now end with an exact
  summary format.
- Refiner rule 3 refined: descriptive fields are updated only when a code fix makes
  them factually incorrect, not as a matter of course.

### Removed
- Date-embedded filenames (e.g. `rsf-myproject-v1-2026-04-21.md`) replaced by
  per-item files with date in header metadata.
- Monolithic RSF and RAR document formats superseded by individual file formats.

---

## [v0.3.0] — 2026-04-24

### Added
- `SemanticAuditor` agent and full Semantic Audit Loop (Step 0) before generation.
- RAR (Review/Audit Record) document format for capturing findings.
- Six finding categories: `AMBIGUOUS`, `INCOMPLETE`, `CONTRADICTORY`, `INFEASIBLE`,
  `UNTESTABLE`, `UNQUANTIFIED`.
- Five resolution actions: Fix in place, Drop, Supersede, Split, Waive.
- `AGENTS.md` file at project root; Initialiser agent to scaffold it.
- `sdais/prompts/` directory with one prompt file per agent role.
- `(CONSTRAINT:PERF)` and `(CONSTRAINT:SEC)` specialised constraint labels.
- `SecurityAuditor` agent role.
- `TestGenerator` agent role (read-only on `[ANN]` blocks).
- Annotation mutation rules table defining exactly what each agent may change.

### Changed
- Review finding labels co-indexed: `(FINDING:n)`, `(SEVERITY:n)`, `(HINT:n)`
  with shared index `n`; `(FINDING:n:STATUS)` appended by Refiner after `(HINT:n)`.
- Finding indices are 1-based, local to the block, and never reused across rounds.
- Lifecycle diagram updated to include semantic audit gate and Waive path.

---

## [v0.2.0] — 2026-04-22

### Added
- `(ROUND)` label to track the review pass in which a block was last updated.
- Round-tracking rule: new findings in round N get the next available local index;
  existing indices are never renumbered.
- Explicit rule that finding labels are never removed from `[ANN]` blocks.

### Changed
- `(AGENT)` label now records the agent role that last modified the block, not the
  agent that created it.
- Refiner permitted to update descriptive fields when they become incorrect after
  a code fix.

---

## [v0.1.0] — 2026-04-21

### Added
- Initial specification of the SDAIS paradigm.
- RSF document format covering FR, NFR, Constraint, Environment, and Acceptance
  Criterion item types.
- `[ANN]` annotation block syntax for Go, Python, and Java.
- Core annotation labels: `(TASK)`, `(CONTEXT)`, `(CONSTRAINT)`, `(PRE)`,
  `(INPUT)`, `(OUTPUT)`, `(POST)`, `(ORIGIN)`, `(AGENT)`, `(VERIFIED)`.
- Review finding labels: `(FINDING:n)`, `(SEVERITY:n)`, `(HINT:n)`.
- Refiner label: `(FINDING:n:STATUS)`.
- Scope levels: Library, Package, Type/Class, Function/Method.
- Lifecycle diagram: RSF → Semantic Audit → Generate → Review → Refine → Approve.
- Agent roles: Generator, Reviewer, Refiner.
