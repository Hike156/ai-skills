---
name: incremental-implementation
description: "Build in thin vertical slices: implement, test, commit."
---

Imported/adapted from https://github.com/addyosmani/agent-skills (incremental-implementation). MIT. Complements `test-driven-development` (the test-writing discipline within each slice) and `github-pr-workflow`/`github-repo-management` (the commit/branch mechanics) — this skill is the execution-sizing discipline that sits above both: how big a "slice" should be and when to stop and commit.

# Incremental Implementation

## Overview

Build in thin vertical slices — implement one piece, test it, verify it, then expand. Avoid implementing an entire feature in one pass. Each increment should leave the system in a working, testable state.

## When to Use

- Implementing any multi-file change
- Building a new feature from a task breakdown
- Refactoring existing code
- Any time you're tempted to write more than ~100 lines before testing (see Red Flags)

**When NOT to use:** single-file, single-function changes where the scope is already minimal.

## The Increment Cycle

```
Implement → Test → Verify → Commit → Next slice
```

For each slice:

1. **Implement** the smallest piece that can be tested independently — ideally under the ~100-line guideline (see When to Use)
2. **Test** — run the test suite (or write a test if none exists; see `test-driven-development`)
3. **Verify** — confirm the slice works as expected (tests pass, build succeeds, manual check)
4. **Commit** — save progress with a descriptive message
5. **Move to the next slice** — carry forward, don't restart

## Slicing Strategies

### Vertical Slices (Preferred)

Build one complete path through the stack:

```
Slice 1: Create a task (DB + API + basic UI) → user can create a task via the UI
Slice 2: List tasks (query + API + UI) → user can see their tasks
Slice 3: Edit a task (update + API + UI) → user can modify tasks
Slice 4: Delete a task (delete + API + UI + confirmation) → full CRUD complete
```

Each slice delivers working end-to-end functionality.

### Contract-First Slicing

When backend and frontend need to develop in parallel:

```
Slice 0: Define the API contract (types, interfaces, OpenAPI spec)
Slice 1a: Implement backend against the contract + API tests
Slice 1b: Implement frontend against mock data matching the contract
Slice 2: Integrate and test end-to-end
```

### Risk-First Slicing

Tackle the riskiest or most uncertain piece first — if it fails, you discover it before investing in the rest.

## Implementation Rules

### Rule 0: Simplicity First

Before writing any code, ask: "What is the simplest thing that could work?" After writing code, check: can this be done in fewer lines? Are these abstractions earning their complexity? Would a staff engineer say "why didn't you just..."? Am I building for hypothetical future requirements, or the current task?

Three similar lines of code is better than a premature abstraction. Implement the naive, obviously-correct version first. Optimize only after correctness is proven with tests. (This is the premature-abstraction idea referenced again under Red Flags below — this rule is the single source of truth for it.)

### Rule 0.5: Scope Discipline

Touch only the files/lines the task requires; leave adjacent code, imports, comments, and syntax in files you're only reading untouched.

If you notice something worth improving outside your task scope, note it — don't fix it:

```
NOTICED BUT NOT TOUCHING:
- src/utils/format.ts has an unused import (unrelated to this task)
→ Want me to create tasks for these?
```

### Rule 1: One Thing at a Time

Each increment changes one logical thing — a component, a refactor, or a config update, not several.

### Rule 2: Keep It Compilable

After each increment, the project must build and existing tests must pass.

### Rule 3: Feature Flags for Incomplete Features

If a feature isn't ready for users but you need to merge increments, gate it behind a flag so small increments can land without exposing incomplete work.

### Rule 4: Safe Defaults

New code should default to safe, conservative behavior (disabled/opt-in rather than enabled/opt-out).

### Rule 5: Rollback-Friendly

Each increment should be independently revertable. Additive changes are easy to revert; modifications to existing code should be minimal and focused. Split delete-and-replace into two commits: remove, then add.

## Increment Checklist

After each increment, verify with the repository's own commands:

- [ ] The change does one thing and does it completely
- [ ] All existing tests still pass
- [ ] The build succeeds
- [ ] Type checking passes, where the stack has one
- [ ] Linting passes
- [ ] The new functionality works as expected
- [ ] The change is committed with a descriptive message

**Note:** run each verification command after a change that could affect it. After a successful run, don't repeat the same command unless the code has changed since.

## Red Flags

Signs you're cutting corners, and why each one matters:

| Red flag | Reality |
|---|---|
| More than 100 lines of code written without running tests | Bugs compound — a bug in Slice 1 makes Slices 2-5 wrong, and the more code since the last test run, the harder it is to isolate. |
| "I'll test it all at the end" / "it's faster to do it all at once" | Feels faster until something breaks and you can't tell which of 500 changed lines caused it. |
| Multiple unrelated changes in a single increment, or "these changes are too small to commit separately" | Small commits are free. Large commits hide bugs and make rollbacks painful. |
| "Let me just quickly add this too" scope expansion | See Rule 0.5 (Scope Discipline) — note it, don't do it. |
| "I'll add the feature flag later" | If the feature isn't complete, it shouldn't be user-visible. Add the flag now (Rule 3). |
| Skipping the test/verify step to move faster, or build/tests broken between increments | Defeats the purpose of slicing — each increment must stay in a working, testable state. |
| "This refactor is small enough to include" | Refactors mixed with features make both harder to review and debug (Rule 1). |
| Building abstractions before the third use case demands it | Same premature-abstraction problem as Rule 0 (Simplicity First) — that's the single source of truth for it. |

## Verification

After completing all increments for a task:

- [ ] Each increment was individually tested and committed
- [ ] The full test suite passes
- [ ] The build is clean
- [ ] The feature works end-to-end as specified
- [ ] No uncommitted changes remain
