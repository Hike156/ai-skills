# General Skills Repository

## Purpose

A portable collection of coding/workflow skills and working-style
preferences, maintained for reuse when bootstrapping new project
environments (new repos, new coding-agent setups, new enterprise instances).
Intended to eventually become a public GitHub repo, so **nothing here should
reference a specific person, company, or proprietary project** — only
generic, reusable practices.

## Structure

One folder/doc per skill, mirroring the standard `skill-name/SKILL.md`
layout used by most AI coding agents (Claude Code, GitHub Copilot, Hermes,
etc.) so these can be dropped directly into a new repo's skill directory
with minimal adaptation.

```
general-skills/
├── README.md                          (this file)
├── preferences.md                     (general working-style conventions)
├── ponytail/SKILL.md                   (minimal-code / lazy-dev discipline)
├── gitflow/SKILL.md                    (release-branch model)
├── github-pr-workflow/SKILL.md         (PR lifecycle: branch, CI, merge)
├── test-driven-development/SKILL.md    (RED-GREEN-REFACTOR)
├── systematic-debugging/SKILL.md       (4-phase root-cause debugging + error triage, safe fallbacks, untrusted-error-output rule)
├── security-and-hardening/SKILL.md     (OWASP-style app hardening)
├── incremental-implementation/SKILL.md (thin vertical slices)
├── code-review-and-quality/SKILL.md    (5-axis review: correctness, readability, architecture, security, performance)
├── frontend-ui-engineering/SKILL.md    (production-quality, accessible, responsive UI)
├── google-html-css-style-guide/SKILL.md (Google's HTML/CSS formatting rules)
├── doubt-driven-development/SKILL.md   (adversarial fresh-context review before non-trivial decisions stand)
├── planning-and-task-breakdown/SKILL.md (decompose work into small, verifiable tasks)
├── spec-driven-development/SKILL.md    (spec before code: specify -> plan -> tasks -> implement)
├── source-driven-development/SKILL.md  (ground framework decisions in official docs, cited)
├── deprecation-and-migration/SKILL.md  (sunset code safely; expand/migrate/contract schema changes)
├── observability-and-instrumentation/SKILL.md (logs/metrics/traces designed around on-call questions)
├── performance-optimization/SKILL.md   (measure -> identify -> fix -> verify -> guard)
├── shipping-and-launch/SKILL.md        (pre-launch checklist, staged rollout, rollback plan)
├── code-simplification/SKILL.md        (reduce complexity without changing behavior)
├── api-and-interface-design/SKILL.md   (stable API/interface design, Hyrum's Law, validation boundaries)
├── git-workflow-and-versioning/SKILL.md (trunk-based git discipline, semver, changelogs)
├── github-auth/SKILL.md                (gh CLI / token / SSH auth setup)
├── github-issues/SKILL.md              (create/triage/label/assign issues via gh or REST)
├── github-code-review/SKILL.md         (review PRs: diffs, inline comments, via gh or REST)
├── github-repo-management/SKILL.md     (clone/create/fork repos, branch protection, secrets, releases, Actions)
├── context-engineering/SKILL.md        (curate rules files/context for better agent output)
├── ci-cd-and-automation/SKILL.md       (quality-gate pipelines, deployment strategies, CI feedback loops)
├── documentation-and-adrs/SKILL.md     (architecture decision records, inline docs, changelogs)
├── browser-testing-with-devtools/SKILL.md (live browser verification via DevTools MCP, untrusted-content rules)
├── webapp-testing/SKILL.md             (scripted Playwright automation against a local dev server)
├── discernment-nudge/SKILL.md          (after substantive advice, prompt the user to verify facts/assumptions)
├── writing-great-skills/SKILL.md       (vocabulary/levers for authoring predictable skills)
├── debugging-and-error-recovery/SKILL.md (error-type triage trees, safe fallbacks, untrusted error output)
├── idea-refine/SKILL.md                (divergent/convergent thinking to sharpen a raw idea)
├── interview-me/SKILL.md               (one-question-at-a-time interview to extract real intent)
├── skill-library-maintenance/SKILL.md  (auditing/bulk-fixing/sanitizing a skill library)
├── audit-external-skill-sources/SKILL.md (vet external skills before porting: complementarity + portability)
└── resolving-merge-conflicts/SKILL.md  (resolve an in-progress git merge/rebase conflict)
```

## How to use this when starting a new project

1. Copy the relevant skill folders into the new repo's skill directory
   (location depends on the coding agent/tool — e.g. `.github/skills/`,
   `.claude/skills/`, `.agents/skills/`, or a Hermes-style `skills/` tree).
2. Read `preferences.md` and fold anything relevant into the new repo's
   root instructions file (e.g. `.github/copilot-instructions.md`,
   `AGENTS.md`, `CLAUDE.md`) — these aren't skills themselves, they're
   defaults to state explicitly up front.
3. Add project-specific skills/instructions on top — this repo is a
   starting point, not a complete setup.

## Scope note

This folder intentionally excludes anything tied to a specific
organization, codebase, or individual's business context. If a skill here
starts to accumulate project-specific detail, that's a sign it should be
forked into the target project's own instructions rather than edited here.
