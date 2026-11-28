# SDAIS — Glossary

**Version:** v0.14.0 | Read `SDAIS.md` for the full normative specification.

---

## Paradigm Acronyms

| Acronym | Full Name | Meaning |
|---|---|---|
| **SDAIS** | Specification-Driven AI Synthesis | The core paradigm: humans author specifications; AI agents synthesise all implementation code. |
| **SDAIS-G** | SDAIS Greenfield | The greenfield workflow variant: specification is written before any code exists. |
| **SDAIS-T** | SDAIS Transformation | The transformation workflow variant: applied to existing codebases. |

---

## Document Sets

| Acronym | Full Name | Location | Purpose |
|---|---|---|---|
| **RSF** | Requirements Specification File | `specification/rsf/v<N>/` | Normative requirements defining what the system must do or be. |
| **GSP / TSP / RSP / ESP** | Solution Proposal for gspec, tspec, RSF, or environment | `specification/proposals/<gspec\|tspec\|rsf\|env>/v<R>/` | One complete, homogeneous resolution of all questions or findings of a round — written by the RequirementsEngineer, TransformationEngineer, SemanticAuditor, or Grounder — with answers or changes, impact, and compromises. Kinds: Recommended, Alternative, Own. Status: `Draft`, `Accepted`, `Applied`, `Rejected`. The human accepts exactly one per round; the next run applies it. |
| **Environment interview** | Interview round of the RequirementsEngineer or TransformationEngineer | `specification/proposals/<gspec\|tspec>/v<R>/interview.md` | Form with checkboxes and text fields about environment dimensions the prose leaves open (operating systems, user interface, existing systems, dependencies, deployment, …). Status: `Open`, `Answered` (ask more), `Delegated` ("It's your part, AI.": the agent decides the rest and continues), `Applied`. No proposals. |
| **environment.md** | Environment prose | `sdais/<gspec\|tspec>/v<N>/environment.md` | Spec file written from interview answers, one section per dimension (as-is/to-be for tspec), ending with the values the agent decided on delegation. Binding like accepted answers. |
| **IMP** | Implementation Solution Proposal | `specification/proposals/impl/v<R>/` | One complete, homogeneous resolution of all findings of a Reviewer round, as changes to code and tests (`Fix`, `Rewrite`, `Add`, `Remove`, `Move`, `Test`, `Escalate`) with impact and compromises. Kinds: Recommended, two Alternatives, Own. The human accepts exactly one; the Refiner applies it; the next Reviewer round verifies. |
| **RAR** | *(deprecated)* Requirements Audit Report | — | Previously used for separate finding files; SemanticAuditor and Grounder findings now live in `report.md` of their rounds under `specification/proposals/`, Analyzer findings in `## Findings` sections within RSF item files. |
| **TRS** | Transformation Specification | `specification/trs/v<N>/` | Hypotheses about the behaviour and structure of an existing codebase (SDAIS-T only). |
| **CDF** | Change Definition File | `specification/cdf/v<N>/` | Specifies a single transformation dimension to apply to an existing codebase (SDAIS-T only). |
| **ADF** | Architecture Definition Files | `specification/adf/v<N>/` | UTF-8 Markdown set containing context and goals, internal architecture, external architecture, requirement trace, glossary, and ADRs produced by the Architect. |
| **ADR** | Architecture Decision Record | `specification/adf/v<N>/decisions/adr-NNNN-<short-title>.md` | One significant architecture decision with rationale, consequences, alternatives, requirements, and verification tests. |
| **Library artifact** | Versioned reference contract | `specification/library/<library-id>/v<N>/` | Human-authored reusable contract, language, protocol, schema, notation, design system, or interface; normative only when explicitly adopted. |

## Library Terms

| Term | Meaning |
|---|---|
| **Adoption** | An explicit reference from human requirement prose or an RSF/TRS/CDF header that makes a library normative for that item. |
| **Library root** | `specification/library/` in an installed project. It may be absent or empty when unused. |
| **Short path** | `library/...`, interpreted relative to `specification/`; canonical headers use `specification/library/...`. |
| **Pinned reference** | Project-root-relative concrete file path containing an exact positive `v<N>` segment, optionally with a Markdown heading anchor. |
| **Resolved library closure** | The adopted file plus only reachable, valid local files in the same version or separately pinned library targets. |

---

## Implementation Layout Terms

| Term | Meaning |
|---|---|
| **Implementation root** | Fixed project-root directory `implementation/` containing the complete language-native product workspace. |
| **Managed-root mode** | Active only when the zero-byte `implementation/.sdais-root` marker exists; agent-managed product files must remain below the implementation root. |
| **Legacy mode** | Compatibility behavior for an unmarked upgraded project; agents retain the repository-wide, in-place placement rules used before v0.13.0. |
| **Legacy source** | Existing SDAIS-T input outside `implementation/`; Analyzer may annotate it in place, while Transformation writes a separate managed target. |
| **Managed target** | The complete transformed SDAIS-T product workspace under `implementation/`, used by downstream Generator, Reviewer, and Refiner. |

The implementation root includes source, tests, manifests, lockfiles, fixtures,
assets, migrations, build/deployment files, and product documentation. It is
committed source, not disposable generated output.

---

## Placeholder Notation

| Notation | Filled in by | Used in |
|---|---|---|
| `{{snake_case}}` | Human | Templates, `prop-own.md`, finding resolutions, custom agent entries, approval records — every value, unit, name, date, path, or text a human must supply. A remaining `{{…}}` makes an RSF item `INCOMPLETE` and an accepted proposal invalid. |
| `<placeholder>` | Agent | Format descriptions in `SDAIS.md` and output shapes in prompts. |

## RSF Item Types

Items are Markdown files named `<prefix>-NNNN-<description>.md`. Sequence numbers start at `0001` and are never reused. The template file for each type uses `0000`.

| Prefix | Full Name | Purpose |
|---|---|---|
| `fr-NNNN-` | Functional Requirement (FR) | Observable behaviour the system must exhibit. |
| `nfr-NNNN-` | Non-Functional Requirement (NFR) | Measurable quality attribute; must include a numeric bound. |
| `c-NNNN-` | Constraint (C) | Hard rule that narrows the solution space without describing a feature. |
| `e-NNNN-` | Environment (E) | Runtime and deployment facts the system must operate within. `**Verified:**` is `Pending` until the Grounder confirms it (`true`), or `Provisioned` when the project creates the element itself. |
| `ac-NNNN-` | Acceptance Criterion (AC) | Programmatically verifiable pass condition that confirms one or more FRs are satisfied. |

---

## RAR Finding Types

SemanticAuditor and Grounder findings are listed per round in `report.md` under `specification/proposals/rsf/` and `specification/proposals/env/`; Analyzer findings are appended to RSF item files.

| Category | Meaning |
|---|---|
| `AMBIGUOUS` | Requirement is too vague for deterministic synthesis. |
| `INCOMPLETE` | FR has no AC, or an AC does not reference a corresponding FR. |
| `CONTRADICTORY` | RSF items or adopted contracts are mutually exclusive. |
| `INFEASIBLE` | A constraint makes one or more FRs impossible to satisfy. |
| `UNTESTABLE` | An acceptance criterion cannot be verified programmatically. |
| `UNQUANTIFIED` | An NFR lacks a measurable numeric bound. |
| `LIBRARY-UNRESOLVABLE` | A `Libraries` entry is malformed, missing, unreadable, unversioned, escapes the library root, or names a missing heading anchor. |
| `ENV-UNRESOLVABLE` | A named infrastructure element cannot be confirmed in the target environment (Grounder finding). |
| `TRS-CONTRADICTS-CODE` | A TRS hypothesis is contradicted by actual code behaviour (SDAIS-T only). |
| `CODE-INTENT-UNCLEAR` | Code behaviour cannot be mapped to any requirement (SDAIS-T only). |

## Review Finding Types

Reviewer findings are listed per round in `report.md` under `specification/proposals/impl/`.

| Category | Meaning |
|---|---|
| `BUILD-FAILURE` | The build or the standard static check fails. |
| `TEST-FAILURE` | A test fails. |
| `SPEC-VIOLATION` | Behaviour contradicts an active RSF item, or an FR or AC is not addressed. |
| `CONTRACT-MISMATCH` | An `[ANN]` label does not match the code. |
| `TEST-GAP` | A required test is missing, skipped, or too weak. |
| `SECURITY` | A security constraint is not enforced or the code has a security weakness. |
| `LIBRARY-NONCONFORMANT` | The implementation breaks an adopted library contract. |
| `ROOT-PLACEMENT` | A product artefact lies outside `implementation/`. |

---

## TRS Item Types (SDAIS-T)

TRS items are hypotheses, not assertions. Files are named `trs-<prefix>-NNNN-<description>.md`.

| Prefix | Full Name | Purpose |
|---|---|---|
| `trs-fr-NNNN-` | Transformation Functional Requirement (TRS-FR) | Hypothesis about a functional behaviour of the existing system. |
| `trs-nfr-NNNN-` | Transformation Non-Functional Requirement (TRS-NFR) | Hypothesis about a quality attribute of the existing system. |
| `trs-c-NNNN-` | Transformation Constraint (TRS-C) | Hypothesis about a constraint observed in the existing system. |

Status values: `Hypothesis | Confirmed | Refuted | Refined`  
Confidence levels: `High | Medium | Low`

---

## CDF Category Prefixes (SDAIS-T)

Each CDF covers exactly one transformation dimension. Multiple CDFs may be applied to the same codebase. Files are named `<category>-NNNN-<description>.md`.

| Prefix | Transformation | Description |
|---|---|---|
| `lang-` | Language Migration | Converting the codebase from one programming language to another. |
| `ui-` | UI Framework Change | Replacing the UI or frontend framework. |
| `i18n-` | Localisation | Adding multi-language support or changing the localisation approach. (`i18n` = internationalisation, 18 letters between *i* and *n*.) |
| `pers-` | Persistence Layer Change | Replacing the database or data-storage technology. |
| `mod-` | Modularisation | Converting between monolith, modules, and services architectures. |
| `plat-` | Platform Change | Changing the deployment platform (bare metal, container, cloud). |
| `api-` | API Style Change | Converting between API paradigms (REST, gRPC, synchronous, asynchronous). |
| `obs-` | Observability Introduction | Adding monitoring, logging, and tracing capabilities. |

---

## Annotation Blocks

`[ANN]` blocks are structured comment blocks embedded in generated source code. They serve as the inter-agent protocol for multi-round synthesis, carrying intent, traceability, and verification state across Generator, Reviewer, Refiner, and other agent passes.

### Core Labels

| Identifier | Format | Scope | Meaning |
|---|---|---|---|
| `(ANN-ID)` | `ANN-<8-hex>` e.g. `ANN-7f3a9c2e` | All units | Stable unique identifier; first label in every block; never changed after creation. |
| `(TASK)` | Text | All units | Declarative statement of what the unit does. |
| `(CONTEXT)` | Text | All units | Where and why this unit is used; inherited from enclosing scope if absent. |
| `(CONSTRAINT)` | Text | All units | Hard rule, invariant, or limit applying to this unit. |
| `(PRE)` | Logical condition | Function/method | Precondition — must hold before execution. |
| `(INPUT)` | `name type — description` | Function/method | Named input parameter with type and description. |
| `(OUTPUT)` | `name type — description` | Function/method | Named output or return value with type and description. |
| `(POST)` | Logical condition | Function/method | Postcondition — must hold after execution. |

### Specialised Constraint Labels

| Identifier | Meaning |
|---|---|
| `(CONSTRAINT:PERF)` | Performance bound (latency, throughput, memory). |
| `(CONSTRAINT:SEC)` | Security classification or access-control rule. |
| `(CONSTRAINT:AVAIL)` | Availability or fault-tolerance expectation. |
| `(CONSTRAINT:CONSIST)` | Data consistency or transactional requirement. |
| `(CONSTRAINT:COMPAT)` | API, platform, or runtime compatibility requirement. |

### Structural Labels

| Identifier | Format | Meaning |
|---|---|---|
| `(DEPENDS-ON)` | Comma-separated `ANN-<8-hex>` IDs | Units this unit directly calls or structurally requires. |

### Traceability Labels

| Identifier | Format | Meaning |
|---|---|---|
| `(ORIGIN)` | Comma-separated RSF/TRS IDs e.g. `FR-0002, NFR-0001` | Specification item(s) this unit implements; never a library filesystem path. |
| `(AGENT)` | Agent role name | Role of the agent that last wrote or modified this block. |
| `(VERIFIED)` | `true` or `false` | Whether the Reviewer confirmed the block is correct. |
| `(ROUND)` | Integer (0, 1, 2, …) | Review round in which the block was last written or updated. |
| `(CONFIDENCE)` | `Inferred-High/Medium/Low` on ANN blocks; `High/Medium/Low` on TRS items | Set by Analyzer on ANN blocks (SDAIS-T); set by TransformationEngineer on TRS items. |

### Refinement Labels

| Identifier | Format | Meaning |
|---|---|---|
| `(FIELD-CHANGE)` | `IMP-<R>-<X> F<n> — <why>` | Placed by the Refiner directly after a descriptive label it changed. |

Review findings are not written into `[ANN]` blocks. `(FINDING:n)`, `(SEVERITY:n)`, `(HINT:n)`, `(FINDING:n:STATUS)`, `(FIELD-CHANGE:n)`, and `(TEST-MODE)` survive only as legacy history from the earlier per-finding review scheme.

### Agent Role Values for `(AGENT)`

| Value | Role |
|---|---|
| `Generator` | Initial synthesis of implementation and tests from RSF. |
| `Reviewer` | Review round: build, tests, specification, contracts, security; sets `(VERIFIED)`. |
| `Refiner` | Applies the accepted implementation Solution Proposal. |
| `SemanticAuditor` | RSF-level semantic validation before generation. |
| `TransformationEngineer` | Clarification and TRS/CDF derivation from free-form prose in `specification/tspec/`. |
| `Analyzer` | Transformation: annotates existing codebase and derives RSF items; references TRS item IDs in `(ORIGIN)`. |
| `Transformation` | Applies CDF transformations; preserves all `(ANN-ID)` values. |
| `Architect` | Produces the ADF document set from a cleared RSF. |
| `Grounder` | Verifies infrastructure assumptions in E- items. |
