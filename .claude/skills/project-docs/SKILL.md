---
name: project-docs
description: Conventions for README.md, examples/*.can, and CHANGELOG.md — what each document is for, who updates it, and when — plus the project's comment-discipline rule for inline comments. Load this before touching README.md, anything under examples/, or CHANGELOG.md, and before any edit to src/, tests/, Makefile, scripts/, or .github/workflows/.
---

# Project documentation conventions

## Comment discipline

Inline comments explain **why**, never **what** or **how** — the code already says those. Three tiers, in order of preference:

1. **No comment.** The default. A clear name beats a comment.
2. **One line, WHY only.** When the reason for a non-obvious construct isn't recoverable from the code. One line, no wrapping.
3. **A multi-line block — only as an editing trap.** Permitted *only* when a future editor of that exact construct would otherwise reintroduce a specific, previously-observed bug, or violate a one-way-door decision. Must state the trap in its first line, must be ≤ 10 lines, must contain no historical narrative and no rejected-options discussion. If you cannot name the bug it prevents, it is not tier 3.

A comment states briefly what the code does and why, in its own words. It points nowhere: no skill, no `docs/` file, no `CLAUDE.md`, no plan. It names another source file only when the two must change together. Longer rationale lives in `docs/<topic>.md`, without a pointer from the code. Text a user reads at runtime (error messages, script help) may say to see the project documentation, without naming a file or section.

**Never write, anywhere in a source, build, or CI file:**

- a file-header block summarising "what this does and does not do", or enumerating traps/decisions;
- multi-paragraph rationale, or "why we chose Option A over Option B";
- **in an inline comment:** any reference to a plan section, stage number, or task ID (`plan.md §7.5`, `Stage 5`, `CPP-16`, `REV-3`, `D15`, `OQ3`), including bare criterion or section *numbers* that only resolve against a plan document. A comment must stand on its own and explain the current *why* without depending on an external tracker. Material worth recording at length goes in `docs/<topic>.md`, without a pointer from the comment;
- commit/PR archaeology ("the bug just fixed in `c11a5b6`", "found the hard way on the first real run");
- the same rationale in two files.

**Three categories are exempt from mechanical flagging, not from the rule:** program output read by a user at runtime (error messages, log lines, `echo`/`Write-Host` text); PowerShell comment-based help (`<# .SYNOPSIS … #>`), which `Get-Help` consumes; and generated artefacts such as auto-filled PR bodies. A sweep must not auto-file these as Must-fix — it cannot distinguish them from developer-facing comments, and a wrong edit breaks a working feature. **Each hit goes to human judgment, under the same principle: the citation never survives; what varies is only whether there is substance worth inlining in its place.**

**A comment that cites a plan, stage or task ID, or points to a skill, a `docs/` file or `CLAUDE.md`, is fixed in one of three ways:**

- **Delete the whole sentence** when the surrounding text already says everything the citation pointed to.
- **Inline the substance** when the citation stood in for real content: write the fact itself and drop the pointer.
- **Drop the prefix only** when the rest of the sentence already stands alone.

**Where explanatory material goes instead.** The discriminator is: **is this still a decision, or is it now just a fact?**

| Material | Home | Test |
|---|---|---|
| Rationale that still **constrains future work** — one-way doors, rejected options that must not be re-litigated, open trade-offs | `docs/work/<slug>/plans/plan.md` | *Could a future stage still decide this differently?* |
| A **settled** bug: what broke, how it was found, why the fix has the shape it has | `docs/<topic>.md` (e.g. `development-environment.md`, `ci-pipeline.md`) | *Is this now simply a fact about the world?* |
| The user-visible **fact** that something changed | `CHANGELOG.md` | — |
| Contributor/agent **conventions** | `CLAUDE.md` or the relevant skill | — |
| A bare plan/stage/task-ID citation, or a pointer to a skill, a `docs/` file, `CLAUDE.md` or a plan, with no substance of its own | Nowhere — delete it; only real substance (if any) migrates per the rows above | *Does removing it lose a fact, or only a pointer?* |

Documents under `docs/` are **topic-scoped, never stage-scoped.** Sections and headings carry no stage, task or plan identifiers (no `Stage 6`, `BPE-9`, plan section numbers), because a reader cannot resolve them.

**Protected existing comments — protection covers substance, not identifiers.** These stay under this rule; any stage/task identifier or pointer they carry does not. A trap comment that documents a real, non-obvious problem stays; trim it, but do not remove it. `exports.cpp`'s CAPL naming-convention statement must live in the file being edited — trim it, but never remove it.

## Three documents, three audiences — do not let them duplicate each other

This project already hit real drift twice from keeping the same fact in two
places (agent frontmatter vs. agent body; README.md vs. CLAUDE.md build instructions). The same
risk exists here, so each document has exactly one job:

- **`README.md`** — for a human finding this repo on GitHub, deciding
  whether/how to use the DLL from CAPL. Short: what the DLL does, how to
  build it (a pointer, not a duplicated tutorial), how a CAPL script
  references it, a link to `examples/`.
- **`CLAUDE.md`** — for agents and contributors working *on* this repo.
  Authoritative for build commands, directory layout, and conventions.
  `README.md` may restate the two or three facts a GitHub visitor needs
  (e.g. "run `make all`"), but never duplicates `CLAUDE.md`'s full detail —
  if a build instruction changes, it should need updating in one place,
  not two.
- **`examples/*.can`** — working, verified CAPL code showing real usage of
  exported operations. Not prose documentation; runnable samples.
- **`CHANGELOG.md`** — a dated record of what changed release over release, each
  release section identified by a commit hash, for someone upgrading between DLL
  versions.

If you're about to write the same sentence in two of these files, stop —
one of them should link to the other instead.

## CAPL signatures

CAPL signatures in `docs/`, `README.md`, `CHANGELOG.md`, release notes and
source comments use CAPL declaration style: return type first, then
`type name`, `char name[]` (`char name[][]` for two dimensions) and
`type& name` for references, with parameter names, e.g.
`long restifyJsonReadDouble(dword documentId, char path[], dword pathSize, float& value)`.
A function without parameters is written `long restifyFoo()`.

## README.md

- Keep it short. Link to `CLAUDE.md` for anything a contributor or agent
  needs; don't duplicate the Directory layout or Build sections there.
- Update it at these points, not continuously:
  - Development-environment-setup guidance (what `scripts/setup-dev-env.ps1`
    provisions and how to run it, linking to
    `docs/development-environment.md` for the detailed rationale) can land
    as soon as the script itself is real and proven — this is independent
    of, and not gated by, the build/usage-from-CAPL content below.
  - Once the DLL is proven in CANoe: add a real, verified
    build/usage-from-CAPL snippet — not before, since there's nothing real
    to show.
  - When an export is added: README.md changes only if one of its examples
    uses that function. It names only the functions its examples use and
    links to the reference documents (`docs/capl-framework.md` and the
    `docs/capl-*-surface.md` files); it does not list every export.
  - Once releases are published: add install/download
    instructions pointing at GitHub Releases.
- Do not write "coming soon" sections for features that are not built
  (such as struct mapping or request building) — same rule as `CLAUDE.md`'s
  `## Scope` section: don't document what hasn't been built and may never
  be. Planned, non-conditional work may appear only in a Roadmap section
  whose exact text the user has approved.
- Owner: `docs-writer` is the only agent that edits README.md. Other agents
  report "README impact" instead of editing it.
- Structure, formatting and the verification workflow come from the
  `readme-writer` skill; this section governs only what content may appear
  and when. Where the two conflict, this section wins, and the deviation is
  reported.
- README-specific overrides:
  - No internal stage numbers, task IDs or plan references in README prose
    or TODO lines — a visitor can't resolve them. Write "once tagged
    releases are published", not a stage number.
  - Not-yet-applicable content is a visible plain-language TODO line, not a
    silent omission.
  - Before any build instruction, show running `scripts/setup-dev-env.ps1`
    once and opening a new window; after that, `make build-x64`,
    `make build-x86` and `make all` work from any shell. Without that
    step, never instruct `make all` from a single shell — it fails at the
    other architecture's link step.
  - Runtime claims match what has actually been verified in CANoe; never
    show invented output.

## examples/*.can

- One example per operation group (sync, async, flattening, accessors),
  minimal and runnable — not a kitchen-sink demo file.
- **Mandatory before writing any example:** verify the CAPL syntax used
  against the official CANoe help, associative fields included. Do not
  trust a generated snippet's syntax without checking —
  an invented associative-field keyword was copied across many files in
  this project's previous iteration.
- Use the exact CAPL-visible operation names defined in `src/module/exports.cpp` (see
  `capl-export-contract`) — an example using a name that doesn't match
  the export table is worse than no example.

## CHANGELOG.md

- Format: Keep a Changelog. There is no `## [Unreleased]` and nobody writes
  release sections by hand: `scripts/ci/changelog.ps1 generate` creates
  `## [<12-char hash>] - YYYY-MM-DD` from the commit messages since the last
  tag (see `conventional-commits` and `docs/release-process.md`). Sections:
  Breaking changes, Added, Fixed, Development, in that order.
- The hash is the base commit of the cut, taken from git, never typed. The tag
  goes on the squash-merge commit of the release pull request only when its
  parent and tree equal those of the reviewed pull request head; its first
  parent is then that commit, and the release workflow checks this. No version
  is written into a heading (see `msvc-build-conventions`).
- Development entries (chore/ and docs/ PRs) stay in CHANGELOG.md and are removed
  from the GitHub release notes. No stage or task IDs in CHANGELOG.md.
- Links inside a release section are absolute; the heading's link definition
  `[<12-char hash>]: https://github.com/<owner>/<repo>/commit/<full 40-char hash>`
  is at the bottom of the file and never appears in the release notes.
- Who writes what: nobody edits release sections by hand. Authors write
  commit messages per `conventional-commits`; `build-pipeline-engineer` owns the
  generator and the release bot.
