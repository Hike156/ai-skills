---
name: audit-external-skill-sources
description: Review external skills for your library.
---

# Audit External Skill Sources

When maintaining a skill library, external sources — open-source projects, official org repos, well-maintained communities — regularly publish new skills and refined versions of existing patterns. This skill guides the discovery and evaluation process: **what to look for, how to filter, and how to decide what to port**.

## Target selection

Focus on sources that:

1. **Publish skills deliberately** — not incidental library code, but packaged "how to do X" guidance meant for reuse (e.g. `Anthropic/skills`, `google/skills`, `cloudflare/security-audit-skill`, not random tool repos).
2. **Are agent-neutral or cross-platform** — either explicitly designed to work on any agent (generic coding practices, language-agnostic debugging workflows), or small and self-contained enough to strip of platform-specific details during porting.
3. **Are actively maintained** — commit history in the last 3–6 months, responsive issues, sign that the author stands behind it.

Skip sources that are exclusively platform-specific (Azure-only, AWS-only, Figma-only) unless they contain a genuinely novel technique you can abstract.

## Initial filtering (before deep read)

For each candidate repo, check these in order **without reading the full content** — stop early if any disqualifier fires:

1. **License** — permissive open-source (MIT, Apache 2.0, BSD) ✓; proprietary/closed ✗; GPL-family uncertain (check if you can redistribute under your own license).
2. **Repo structure** — "skills" or "agents" directory present, files named like `SKILL.md` or similar ✓; random tool code ✗.
3. **Scope** — has a README summarizing what the skill does in 3–5 lines ✓; vague or requires reading 10 files to understand ✗.
4. **Recency** — last commit in the last 6 months ✓; last commit > 1 year ago (consider whether the technique is timeless or whether the author has moved on).

## Deep evaluation (for candidates that pass initial filter)

For each skill or skill-shaped entry that survived initial filtering, determine: **does this add value to our library that isn't already there, and is it portable?**

### Complementarity check

Read the SKILL.md (or equivalent top-level description) and ask:

- **Subject matter**: What does it teach or enable? (e.g. "local webapp testing with Playwright" vs. "remote browser inspection via DevTools MCP")
- **Existing coverage**: Do we have a skill that already covers this subject? If yes, is it the same technique, or genuinely different?
  - **Same technique, same subject**: Likely redundant — skip unless the external version is significantly newer or higher quality.
  - **Same subject, different technique**: Both are valuable — this is a "keep both" candidate if they're not too heavy.
  - **Different subject from anything we have**: Clear add — proceed to portability check.
- **Missing depth in existing skill**: Does the external skill fill a gap in one of our existing skills (e.g. we have auth-checklist but lack a full audit *process*, or we have generic security hardening but lack domain-specific hunting tactics)?
  - If yes, consider whether the external content should be **merged into the existing skill as a reference file** rather than ported as a standalone skill.

### Portability check

Read the full SKILL.md + any reference files and check:

1. **Platform coupling**:
   - Hard-coded tool names specific to one agent (e.g. "use Claude with this exact prompt", "call `delegate_subagent` and wait") ✗ → requires rewrite to generic agent language.
   - References to vendor APIs / services that can't be abstracted (AWS-only, Azure-only) ✗ → skip unless the technique is extractable.
   - Agent-neutral by design (e.g. "when your agent supports tool A, do this; when it doesn't, here's the alternative") ✓.

2. **Credentials and secrets**:
   - API keys, tokens, or secrets anywhere in the SKILL.md body or examples ✗ (redact before porting).
   - Instructions for where/how to obtain credentials ✓ (generic, re-usable).
   - Vendor-specific auth sections ("To use with OpenAI's platform...") ✓ (keep these but make them optional/conditional).

3. **Example code and fixtures**:
   - Company-specific examples (e.g. "given a Stripe payment flow") ✗ → requires abstraction or replacement.
   - Language-specific examples where the core technique is language-agnostic ✓ (keep one or two good examples, note alternatives).
   - Plausible, runnable examples ✓; pseudo-code or placeholder-heavy examples ⚠ (might need revision to be useful).

4. **Reference files and dependencies**:
   - References to files within the source repo that we're porting ✓ → plan to copy those files too.
   - References to external public docs ("see https://..." or "consult GitHub's API docs") ✓ → fine to link, no need to mirror.
   - References to closed/proprietary docs or private repos ✗ → will be broken after porting.
   - Validator scripts or tests that depend on Node.js/Python/language-specific tools ✓ (portable, but check whether the language is available in our target environment).

5. **Weight/friction**:
   - 1 file (SKILL.md only) ✓ very light.
   - 2–5 files (SKILL.md + a few references or scripts) ✓ acceptable.
   - 10+ files (heavy multi-phase workflow with extensive reference libraries) ⚠ → worth it only if the technique is high-value and you plan to use it regularly; otherwise the maintenance burden exceeds the utility.

### Go/no-go decision

After complementarity + portability checks, pick **exactly one** outcome:

- **Port as standalone skill** — the external skill is distinct from what we have, portable with no or minor rewrites, and substantial enough to justify its own entry. Plan for full porting: SKILL.md + references + scripts + sanitization.
- **Merge into existing skill as a reference file** — the external skill fills a gap in one of our existing skills (deeper examples, additional tactics, a different approach to the same problem). Extract the new content, write it up as a `references/<topic>.md` file under the existing umbrella, and update the umbrella's SKILL.md to point to it.
- **Skip** — either redundant with existing work, requires substantial rewrite to be useful (not worth the effort), or platform-specific in a way that doesn't abstract cleanly.
- **Deferred** — genuinely valuable but too heavy to port right now (e.g. a 30-file multi-stage audit framework when our library is light on infra-scale skills). Note it in a "candidates-for-future-import" reference file within this skill, and revisit when library scope shifts.

## Porting workflow

When go/no-go lands on **port as standalone skill**:

1. **Stage in a scratch directory first** — do NOT edit the source repo directly or write into live skill storage. Use `/tmp/` or a dedicated `.staging/` subdirectory under your workspace.
2. **Copy the SKILL.md and all reference/script files** that the SKILL.md depends on. If the source lists dependencies, check whether they exist and are accessible; if not, note the missing dependency in a comment within the ported SKILL.md.
3. **Sanitize for portability**:
   - Rewrite any hard-coded platform/agent references to agent-neutral language ("if your platform supports X, do this; otherwise, here's the fallback").
   - Redact or replace any company-specific examples with generic ones (or remove if too niche).
   - Strip author attributions and company names from the body (frontmatter attribution is fine; body prose that reads as "here's how our team at $COMPANY does this" should become "here's the approach").
   - Verify no API keys, tokens, or secrets remain in any file.
4. **Verify all internal cross-references resolve** — if the SKILL.md references `RECONNAISSANCE.md`, confirm that file is in the ported set and correctly named.
5. **Verify all external references are still valid** — if the SKILL.md links to upstream docs or public APIs, spot-check a few URLs to confirm they haven't moved.
6. **Review for legibility and correctness** — ported material should read as if written for a general audience, not as an internal runbook for one company's agents.
7. **Test a pilot run** (if applicable) — for skills with executable content (scripts, code examples), do a quick dry run to verify they parse and execute without obvious errors.

## Deferred candidates tracking

Maintain a `references/external-skill-candidates.md` file documenting:

- Skill name and source repo URL.
- Why it's deferred (too heavy, waiting for library scope to shift, requires upstream changes).
- Rough porting effort estimate (hours, blockers).
- Last evaluation date and version checked.

Review this list once per quarter or when library scope changes (e.g. "we're now building security audit workflows" makes the deferred heavy-weight audit skill worth revisiting).

## Outputs

After auditing a set of external sources, produce a summary:

- **New skills to port** (name, source, go/no-go rationale).
- **Skills to merge into existing umbrellas** (which external skill content, into which existing skill, as which reference file).
- **Deferred candidates** (noted for future, with rationale).
- **Skipped** (name, reason — useful for future context so the same source isn't re-evaluated immediately).

Present this summary to the user for discussion before beginning the porting/merge workflow — this is a **decision point**, not a unilateral action. The user's discussion response determines which of the go/no-go options proceed.
