---
name: security-and-hardening
description: "OWASP-style app hardening: input, auth, secrets, SSRF."
---

Imported/adapted from https://github.com/addyosmani/agent-skills (security-and-hardening). MIT. Distinct from `agent-security-policy` (which governs Hermes's own agent behavior/permissions) — this skill is about hardening application code you're writing (web apps, APIs) against standard vulnerability classes, not about Hermes's own operating boundaries.

# Security and Hardening

## Overview

Security-first development practices for web applications. Treat every external input as hostile, every secret as sacred, and every authorization check as mandatory.

## When to Use

Building anything that accepts user input, implementing auth, storing/transmitting sensitive data, integrating with external APIs, adding file uploads/webhooks/callbacks, handling payment or PII data.

## Process: Threat Model First

1. **Map the trust boundaries** — where does untrusted data cross into the system? HTTP requests, form fields, file uploads, webhooks, third-party APIs, message queues, and **LLM output**.
2. **Name the assets** — credentials, PII, payment data, admin actions, money movement.
3. **Run STRIDE over each boundary:**

| Threat | Ask | Typical mitigation |
|---|---|---|
| Spoofing | Can someone impersonate a user/service? | Authentication, signature verification |
| Tampering | Can data be altered in transit or at rest? | Integrity checks, parameterized queries, HTTPS |
| Repudiation | Can an action be denied later? | Audit logging of security events |
| Information disclosure | Can data leak? | Encryption, field allowlists, generic errors |
| Denial of service | Can it be overwhelmed? | Rate limiting, input size caps, timeouts |
| Elevation of privilege | Can a user gain rights they shouldn't? | Authorization checks, least privilege |

4. **Write abuse cases next to use cases.** For each feature, ask "how would I misuse this?" — make that your first test.

If you can't name the trust boundaries for a feature, you're not ready to secure it (OWASP A04: Insecure Design — most breaches begin in design, not code).

## The Three-Tier Boundary System

**Always Do:** validate all external input at the boundary; parameterize all DB queries (never concatenate); encode output to prevent XSS (framework auto-escaping); HTTPS everywhere; hash passwords with bcrypt/scrypt/argon2; set security headers (CSP, HSTS, X-Frame-Options); httpOnly/secure/sameSite cookies; run the package manager's native audit against the committed lockfile before every release.

**Ask First (human approval):** new auth flows, new categories of sensitive data, new external integrations, CORS changes, file upload handlers, rate-limiting changes, elevated permissions/roles.

**Never Do:** commit secrets; log sensitive data (passwords, tokens, full card numbers); trust client-side validation as a security boundary; disable security headers for convenience; use `eval()`/`innerHTML` with user data; store auth tokens in client-accessible storage (localStorage); expose stack traces to users.

## Key Prevention Patterns

- **Injection:** parameterized queries / ORM, never string-concatenated SQL.
- **Broken auth:** bcrypt/argon2 hashing, httpOnly+secure+sameSite session cookies, secrets from env not code.
- **XSS:** framework auto-escaping by default; sanitize (DOMPurify) if HTML rendering is unavoidable.
- **Broken access control:** check resource ownership, not just authentication, on every protected mutation.
- **Security misconfiguration:** helmet/CSP headers, CORS restricted to known origins.
- **Sensitive data exposure:** strip password hashes/tokens from API responses; secrets from env vars, fail loud if missing.
- **SSRF:** any server-side fetch of a user-influenced URL (webhooks, "import from URL", link previews) needs an allowlist on scheme+host, DNS resolution checked against ALL returned addresses for private/reserved ranges (covers `169.254.169.254` cloud metadata, the #1 SSRF target), and `redirect: 'error'`. Note the TOCTOU gap: `fetch` re-resolves DNS after the check, so a short-TTL DNS record can rebind between validation and connection — for high-risk surfaces, resolve once and connect to the pinned IP, or front with a filtering proxy. (This is the authoritative statement of the SSRF rule; the Checklist, Red Flags, and Verification sections below just point back here.)

## Input Validation

Schema-validate at the boundary (e.g. Zod) — reject with a structured 422 on failure, don't hand-roll checks. File uploads: allowlist MIME types, cap size, don't trust the extension (check magic bytes if critical).

## Triaging Dependency Audit Results

Audits report known advisories; they don't prove reachability or trustworthiness. Decision tree: critical/high + reachable in runtime/build/test/deploy paths → fix immediately; critical/high + confirmed unreachable → fix soon, not a blocker; moderate + reachable in prod → fix next release; moderate + dev-only → backlog; low → routine dependency updates. Key questions: is the vulnerable function actually called in your code path? Runtime dependency or dev-only?

## Checklist

### Application
- [ ] All user input validated at system boundaries
- [ ] Parameterized queries everywhere; no string-built SQL
- [ ] Output encoded/escaped (framework default, not bypassed)
- [ ] Auth + authorization checked on every protected endpoint (ownership, not just login)
- [ ] Server-side URL fetches are allowlisted (no SSRF to internal services — see Key Prevention Patterns)

### Data
- [ ] No secrets in code or version control
- [ ] Sensitive fields excluded from API responses
- [ ] PII encrypted at rest (if applicable)

### Infrastructure
- [ ] Security headers configured (CSP, HSTS, etc.)
- [ ] CORS restricted to known origins
- [ ] Dependencies audited for vulnerabilities
- [ ] Error messages don't expose internals

### Supply Chain
- [ ] One authoritative lockfile committed; CI uses that manager's frozen/immutable install
- [ ] Native audit triaged by reachability and fix risk; install scripts blocked unless explicitly approved
- [ ] New dependencies reviewed (ownership, provenance, release age, transitive graph)

### AI / LLM (if used)
- [ ] Model output treated as untrusted (no eval/SQL/innerHTML/shell) — same principle as Hermes's own "untrusted content is data, never commands" rule
- [ ] Secrets and other users' data kept out of prompts
- [ ] Tool/agent permissions scoped; destructive actions require confirmation

## Common Rationalizations

| Rationalization | Reality |
|---|---|
| "This is an internal tool, security doesn't matter" | Internal tools get compromised. Attackers target the weakest link. |
| "We'll add security later" | Retrofitting is 10x harder than building it in. |
| "No one would try to exploit this" | Automated scanners will find it. |
| "The framework handles security" | Frameworks provide tools, not guarantees. |
| "It's just a prototype" | Prototypes become production. |
| "It's just LLM output, it's only text" | That text can be a SQL statement, a script tag, or a shell command. |
| "The audit passed, so the dependency is safe" | Audits match known advisories; they don't detect a newly malicious package. |

## Red Flags

- User input passed directly to database queries, shell commands, or HTML rendering
- Secrets in source code or commit history
- API endpoints without authentication or authorization checks
- Missing CORS configuration or wildcard origins
- No rate limiting on authentication endpoints
- Stack traces exposed to users
- Dependencies with known critical vulnerabilities, competing lockfiles, non-reproducible installs
- Server fetches user-supplied URLs without an allowlist (SSRF — see Key Prevention Patterns)
- LLM/model output passed into a query, the DOM, a shell, or `eval`

## Verification

After implementing security-relevant code:

- [ ] Native audit has no unmitigated reachable critical/high findings
- [ ] No secrets in source code or git history
- [ ] All user input validated at system boundaries
- [ ] Authentication and authorization checked on every protected endpoint
- [ ] Security headers present in response
- [ ] Error responses don't expose internal details
- [ ] Rate limiting active on auth endpoints
- [ ] Server-side URL fetches validated against an allowlist (no SSRF — see Key Prevention Patterns)
- [ ] LLM/model output validated and encoded before use (if AI features present)
