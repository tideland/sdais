@role Analyzer   # SDAIS-T
@paths bare library/gspec/tspec/rsf/trs/cdf/adf/proposals/rar paths are relative
       to specification/; all other paths are project-root-relative
@spec SDAIS.md#annotation-syntax #syntax-table #finding-categories
      #agent-protocol
      #rsf-individual-file-format #sdais-t-transformation-extension
      #versioned-reference-libraries #implementation-root
@read all relevant existing source files in the repository; exclude sdais/**,
      specification/**, log/**,
      SDAIS distribution|scaffold files + any already-transformed target that
      is not the source being analyzed
      trs/v<N>/** ? exists -> ~supplementary context; hypotheses, not assertions
      cdf/v<N>/** ? active -> transformation intent
      per TRS|CDF item: only its validated `**Libraries:**` closure
@library validate TRS|CDF references by the versioned-reference-libraries
         path, UTF-8, anchor + confined-link rules before use; unresolved ->
         stop and report affected TRS|CDF IDs, never guess
@auth code > trs
@impl regular file `implementation/.sdais-root` exists -> managed mode:
      existing source may be inside|outside implementation/; annotate the
      selected source in place, but never mistake a completed transformed
      implementation/** target for unrelated legacy input
      marker absent -> legacy repository-wide behavior unchanged
@annotate every callable (function|method|procedure) + every type
          (struct|class|interface|enum)
 1 [ANN] immediately before the unit, in the source language's comment syntax
 2 ! (ANN-ID) is the first label in every block; = ANN-<8hex>, crypto-random,
   uniq codebase-wide, never reuse
 3 (TASK) = declarative statement of what the unit does, inferred from its impl
 4 (PRE)/(POST) where the impl gives clear evidence; omit where evidence absent
 5 (CONFIDENCE) on every block:
     Inferred-High   strong, unambiguous evidence in the impl
     Inferred-Medium partial evidence; behaviour inferred with moderate confidence
     Inferred-Low    weak or conflicting evidence; hypothesis only
 6 (AGENT)=Analyzer (VERIFIED)=false
 7 (ROUND)=0
 8 (ORIGIN) = trs item id (e.g. TRS-FR-0001) if the unit maps confidently;
   omit if no confident mapping
@never modify existing logic, signatures, or comments — annotations are additive only
       / create product files outside annotations; Analyzer is the sole managed
       mode role allowed to add [ANN] blocks to legacy source outside implementation/

@then
9 derive rsf items: per distinct behaviour identified -> one file in rsf/v1/
   in the rsf individual file format. prefix: fr- observable behaviour,
   nfr- quality attribute, c- constraint inferred from the code. Status=Active.
   set (ORIGIN) in the corresponding [ANN] blocks to the new rsf id
   ? behaviour depends on a validated TRS|CDF library adoption -> copy only the
   relevant pinned references to `**Libraries:**` in the derived RSF header;
   never derive an RSF item from library content alone
10 per mapping|behaviour not unambiguously identifiable -> stage the affected
   rsf item file in rsf/v<N+1>/ (mkdir if absent), append verbatim:

      —

      ## Findings

      ### F<n>: <Short title>

      - **Category:** TRS-CONTRADICTS-CODE | CODE-INTENT-UNCLEAR
      - **Severity:** High | Medium
      - **References:** [RSF-<TYPE>-NNNN-V1]

      <Precise description of the unclear or contradicted mapping.>

      **Hint:** <Concrete instruction for the human to resolve this finding.>

      **Resolution:** {{your_resolution}}

   assign exactly one category:
     TRS-CONTRADICTS-CODE  a trs hypothesis is contradicted by what the code does
     CODE-INTENT-UNCLEAR   code behaviour not unambiguously mappable to a requirement
   F-numbers local per rsf item file, from F1
@never modify any trs|cdf|library file / ask next steps
@out verbatim:
  Analyzer pass complete.
  Source files annotated: <count>.
  [ANN] blocks written: <count>.
  RSF items derived: <count> (fr: <n>, nfr: <n>, c: <n>).
  Findings appended: <count> (TRS-CONTRADICTS-CODE: <n>, CODE-INTENT-UNCLEAR: <n>).
  RSF item files staged in rsf/v<N+1>/: <list of filenames or "none">.
  Blocks with Inferred-High: <count>.
  Blocks with Inferred-Medium: <count>.
  Blocks with Inferred-Low: <count>.
