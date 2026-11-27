---
name: google-html-css-style-guide
description: Use when writing HTML/CSS - Google's formatting/style rules.
source: https://google.github.io/styleguide/htmlcssguide.html
license: CC-BY-3.0 (source guide); this summary MIT
---

# Google HTML/CSS Style Guide

Formatting and style rules for raw HTML and CSS (including Sass/GSS),
adapted from Google's published style guide. Goal: improve collaboration,
code quality, and tooling support. Applies to source files; compiled/
minified output doesn't need to match.

## General rules (apply to both HTML and CSS)

- **Protocol:** use `https:` for embedded resources (scripts, styles,
  images) unless genuinely unavailable over HTTPS. Never protocol-relative
  (`//...`) or plain `http:`.
- **Indentation:** 2 spaces per level, applied consistently — never tabs, never mixed.
- **Capitalization:** lowercase everywhere — element names, attributes,
  attribute values (except free text/CDATA), CSS selectors, properties,
  and property values (except strings).
- **Trailing whitespace:** remove it. It adds noise to diffs.
- **Encoding:** UTF-8, no BOM. Declare it in HTML via
  `<meta charset="utf-8">`. Omit the charset declaration in stylesheets
  (UTF-8 is assumed).
- **Comments:** explain non-obvious code — what it covers, why this
  approach was chosen. Optional for simple code.
- **TODO comments:** `TODO` in all caps, parenthesized reference to a
  tracked issue, colon, explanation: `TODO(b/12345): Revisit centering.`

## HTML

### Style rules

- **Doctype:** always `<!doctype html>` — forces no-quirks mode. Missing
  or wrong doctypes cause silent, hard-to-debug rendering differences.
- **Validity:** valid HTML except where file-size constraints force a
  trade-off. Check with the W3C HTML validator.
- **Semantics:** use elements for their intended purpose — headings for
  headings, `<p>` for paragraphs, `<a>` for links, not `<div onclick>`.
  Matters for accessibility, reuse, and efficiency.
- **Multimedia fallback:** meaningful `alt` text on images; transcripts/
  captions for audio/video where available. Purely decorative images get
  `alt=""`, not omitted `alt`.
- **Separation of concerns:** structure (HTML) / presentation (CSS) /
  behavior (JS) stay separate. No inline `style=`, no presentational
  markup like `<center>` or `<u>`. Changing HTML is more expensive than
  changing a stylesheet or script — keep that cost low by not mixing them.
- **Entity references:** type the literal UTF-8 character instead of named
  HTML entities like `&mdash;`/`&rdquo;`. Exceptions: characters with HTML
  meaning (`<`, `&`) and invisible/control characters, which still need
  entities.
- **Optional tags:** may be omitted per the HTML5 spec (e.g. `<html>`,
  `<head>`, `<body>` are often inferrable) — optional, apply consistently
  across a project if adopted, not selectively.
- **`type` attributes:** omit on `<link rel="stylesheet">` and `<script>`
  — HTML5 defaults to CSS/JS. Keep `type="module"` for JS modules, since
  that changes script semantics.
- **`id` attributes:** avoid unless required (prefer `class` for styling,
  `data-*` for scripting). When required, include a hyphen in the value
  (`user-profile`, not `userProfile`) so it can't collide with a global
  JS identifier — `id` values become properties on `window`.

### Formatting rules

- New line + indent for every block/list/table-level element and its
  children. (List items may go one-per-line without indentation issues if
  whitespace-sensitive; a linter should warn, not error, on that case.)
- Line-wrapping is optional; if used, indent continuation lines distinctly
  from child elements, and apply the chosen wrap style consistently —
  ideally enforced by a formatter, not by hand.
- Attribute values: double quotes (`"`), not single.

## CSS

### Style rules

- **Validity:** valid CSS except for documented validator bugs or required
  vendor-proprietary syntax. Check with the W3C CSS validator.
- **Class naming:** meaningful or generic, never presentational
  (`.button-green`) or cryptic (`.yee-1901`). Specific names (`.gallery`,
  `.login`) are preferred; generic ones (`.aux`, `.alt`) are an acceptable
  fallback for purely structural helpers.
- **Class name length:** as short as possible, as long as necessary —
  `.nav` not `.navigation`, `.author` not `.atr`.
- **Class name delimiters:** hyphens only (`.video-id`), never
  concatenated (`.videoid`) or underscored (`.video_id`).
- **Prefixes:** optional namespacing prefix for large/embedded projects,
  short + hyphenated (`.adw-help`, `.maia-note`), to avoid collisions.
- **Type selectors:** avoid qualifying a class with its element
  (`div.error`) — just `.error`. Extra specificity costs selector-matching
  performance for no benefit in the normal case.
- **ID selectors:** avoid entirely for styling. IDs are expected to be
  page-unique, which is hard to guarantee across many contributors/
  components; class selectors don't have that constraint.
- **Shorthand properties:** use them even when only one value differs from
  default (`font: 100%/1.6 palatino, georgia, serif;` not four separate
  `font-*` declarations).
- **Units on zero values:** omit (`margin: 0;` not `margin: 0px;`) unless
  the property requires a unit even at zero (e.g. `flex-basis`).
- **Leading zeros:** always include them (`0.8em`, not `.8em`).
- **Hex colors:** 3-character notation where the value permits it (`#ebc`
  not `#eebbcc`).
- **`!important`:** avoid. It breaks the normal cascade and makes styles
  hard to reason about or override — use selector specificity instead.
- **Hacks / UA detection:** avoid; treat as a last resort. Making hacks
  easy to reach for means they get reached for constantly, which compounds
  into a brittle, hard-to-maintain stylesheet over time.

### Formatting rules

- **Declaration order:** alphabetical, if there's no tooling to otherwise
  enforce a consistent order. Ignore vendor prefixes when sorting, but keep
  multiple prefixes for one property sorted (`-moz-` before `-webkit-`).
- **Block indentation:** indent all rules nested inside another rule
  (e.g. inside `@media`), and all declarations inside a rule.
- **Declaration stops:** every declaration ends with a semicolon, including
  the last one in a block — don't rely on the closing brace.
- **Property name stops:** one space after the colon, no space before it:
  `font-weight: bold;` not `font-weight:bold;`.
- **Declaration block separation:** one space between the last selector
  and the opening brace, brace on the same line as the selector — not on
  its own line, not touching the selector.
- **Selector/declaration separation:** each selector and each declaration
  on its own line.
- **Rule separation:** one blank line between rules.
- **Quotation marks:** single quotes for attribute selectors and property
  string values (`font-family: 'open sans', arial;`); no quotes in `url()`.
  Exception: `@charset` requires double quotes by spec.
- **Section comments:** group related rules under a comment banner
  (`/* Header */`) in larger stylesheets, separated by blank lines.

## Keep it consistent

If editing existing code, match the surrounding style even where it diverges from this guide — local consistency matters more than any single rule here.

## Verification

- [ ] Doctype present, UTF-8 declared
- [ ] HTML passes a validator (or the deviation is justified and documented)
- [ ] No inline styles, no presentational markup, no inline event handlers
- [ ] Images have meaningful `alt` (or `alt=""` if decorative)
- [ ] No ID selectors used for styling; classes use hyphen-delimited names
- [ ] No `!important` without a documented reason
- [ ] 2-space indentation, lowercase, no trailing whitespace throughout
- [ ] CSS passes a validator (or the deviation is justified and documented)
