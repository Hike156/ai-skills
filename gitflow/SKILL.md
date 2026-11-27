---
name: gitflow
description: Use for release repos needing main/develop/hotfix branches.
version: 1.0.0
license: MIT
metadata:
  hermes:
    tags: [Git, Gitflow, Branching, Releases, GitHub]
    related_skills: [git-fork-architecture, github-pr-workflow]
    sources:
      - https://www.atlassian.com/git/tutorials/comparing-workflows/gitflow-workflow
      - https://nvie.com/posts/a-successful-git-branching-model/
---

# Gitflow

The branching model originated by Vincent Driessen (nvie, 2010), as documented
by Atlassian. Two long-lived branches plus three types of short-lived
supporting branches, each with strict rules on origin/merge target.

## When to use this vs. GitHub Flow

Gitflow fits **explicitly-versioned software, or software that must support
multiple live versions simultaneously** (on-prem/enterprise apps, IIS-deployed
internal tools, anything with a release cycle rather than continuous deploy).

It does **not** fit continuously-delivered web apps / SaaS with no need to
support old versions in the wild — nvie's own 2020 update to the original post
recommends GitHub Flow (single `main`, short-lived feature branches, deploy on
merge) for that case instead, and explicitly warns against treating Gitflow as
a default/dogma.

**Rule of thumb:** if the project ships discrete, numbered releases that
customers/users run for a while, Gitflow's release/hotfix separation is worth
the branch overhead. If it's deployed continuously and old versions are never
supported, use GitHub Flow instead — don't apply this skill there.

(For the general trunk-based-vs-release-cycle branching rationale shared across skills, see `git-workflow-and-versioning`; this section is the specific gitflow-vs-GitHub-Flow call.)

## The branches

| Branch | Lifetime | Branches from | Merges into | Purpose |
|---|---|---|---|---|
| `main` | permanent | — | — | Production-ready history only. Every merge here = a release, by definition. Tag it. |
| `develop` | permanent | `main` (once) | — | Integration branch. `HEAD` = latest delivered dev changes for the next release. |
| `feature/*` | temporary | `develop` | `develop` | One feature each. Never touches `main` directly. |
| `release/*` | temporary | `develop` | `main` AND `develop` | Release hardening: bug fixes, version bump, docs — no new features once cut. |
| `hotfix/*` | temporary | `main` | `main` AND `develop` (or the active `release/*` if one exists) | Emergency production fix, bypassing `develop`'s in-flight work. |

Naming convention: anything except `main`, `develop`, `release-*`, `hotfix-*`
for feature branches. Use `feature/`, `release/`, `hotfix/` prefixes for clarity.

## Core workflow

### Set up once
```bash
git branch develop
git push -u origin develop
# Set develop as the repo's default branch so contributors clone into it
```

### Feature branch
```bash
git checkout -b feature/my-feature develop
# ...work...
git checkout develop
git merge --no-ff feature/my-feature   # --no-ff preserves feature history as a block
git branch -d feature/my-feature
git push origin develop
```
Prefer a PR (`feature/my-feature` -> `develop`) over a local merge when the
repo enforces review/CI gates.

### Release branch
Cut when `develop` has enough features for a release, or a release date is
approaching. No new features land here — only fixes, version bump, metadata.
```bash
git checkout -b release/1.2.0 develop
# bump version, fix release-blocking bugs only
git checkout main
git merge --no-ff release/1.2.0
git tag -a 1.2.0 -m "Release 1.2.0"   # annotated tag mechanics: see git-workflow-and-versioning's tagging section
git checkout develop
git merge --no-ff release/1.2.0        # carries release-branch fixes back in
git branch -d release/1.2.0
git push origin main develop --tags
```

### Hotfix branch
Only branch that forks directly from `main`. Use for production-breaking bugs
that can't wait for the next release cycle.
```bash
git checkout -b hotfix/1.2.1 main
# fix, commit
git checkout main
git merge --no-ff hotfix/1.2.1
git tag -a 1.2.1 -m "Hotfix 1.2.1"   # same annotated-tag mechanic as a release; see git-workflow-and-versioning
git checkout develop
git merge --no-ff hotfix/1.2.1         # or into the active release/* branch if one exists
git branch -d hotfix/1.2.1
git push origin main develop --tags
```
**If a `release/*` branch is currently open**, merge the hotfix into that
release branch instead of `develop` directly — it will reach `develop` when
the release finishes. Merge into `develop` immediately too only if `develop`
needs the fix before the release branch closes.

## Hard rules

- Never commit directly to `main` or `develop`. Every change arrives via a
  supporting branch and a merge (ideally a reviewed PR).
- Every merge into `main` is a release. Tag it with a version number, no
  exceptions — this is what makes `main` a reliable release history.
- `main` only receives merges from `release/*` or `hotfix/*` — never from
  `feature/*` directly.
- Use `--no-ff` for all these merges. A fast-forward merge erases the fact
  that a feature/release/hotfix branch ever existed, which breaks "revert
  the whole feature" later.
- A hotfix always goes to both `main` and `develop` (or the open release
  branch) — skipping `develop` means the next release regresses the bug.

## Optional tooling: git-flow CLI extension

If installed, these wrap the same operations:
```bash
git flow init
git flow feature start my-feature
git flow feature finish my-feature
git flow release start 1.2.0
git flow release finish 1.2.0
git flow hotfix start 1.2.1
git flow hotfix finish 1.2.1
```
Not required — the manual `git checkout`/`git merge` sequences above work with
plain Git and are what CI/CD and most teams actually script against.

## Relationship to other skills

- Not the same as `git-fork-architecture` — that skill is for a **diverge-forever
  private fork** (frozen `main` pinned to an upstream tag, never merges new
  upstream work automatically). Gitflow's `main` is the opposite: it's the
  living release history of your own repo, updated by every release/hotfix.
- Pair with `github-pr-workflow` for the actual PR mechanics (opening, CI,
  merge) once a `feature/*`/`release/*`/`hotfix/*` branch is ready.
- Tag mechanics (`git tag -a`, pushing tags, deriving versions from tags) are
  covered in full in `git-workflow-and-versioning`'s Release & Versioning
  reference — this skill only notes where hotfix tagging follows the same
  pattern as a release tag.

## Verification

After applying this workflow:

- [ ] The correct branch type was created from the correct base (`feature/*`/`release/*` from `develop`, `hotfix/*` from `main`)
- [ ] Branch name follows the `feature/`, `release/`, `hotfix/` convention
- [ ] Merge target(s) match the branch type (`release/*` and `hotfix/*` → both `main` and `develop`; `feature/*` → `develop` only)
- [ ] Every merge into `main` is tagged with a version number
- [ ] All merges used `--no-ff`
- [ ] A hotfix reached `develop` (or the open `release/*` branch) as well as `main`
