# Plan: CAPL REST DLL (restifycapl)

## 1. Goal

Build and maintain the CAPL REST DLL (`restifycapl`), a native CANoe plugin for x86 and x64: synchronous and asynchronous REST/HTTP for CAPL scripts, JSON flattening and typed path accessors. Struct mapping and CAPL-side request building stay deferred until a demonstrated need. Business logic is unit-tested outside CANoe. The export table is a thin, append-only glue layer. Every version number derives from the Git tag.

## 2. Current state

The DLL exports 29 operations (rows 1-29 after the sentinel row): version, synchronous HTTP, asynchronous HTTP and JSON. Both architectures are built and tested in CI. All rows and the CAPL framework in `capl/` compile in CANoe on x64. Releases are made through the release pull request (`docs/release-process.md`); published versions are listed on GitHub Releases.

| Stage | Scope | Status |
|---|---|---|
| 1-4 | Configuration, local environment, CANoe setup, repository skeleton | Complete |
| 5 | First exported operation | Complete; runtime check open (HUM-13) |
| 6-7 | CI, branching, automatic pull requests | Complete |
| 8-9 | Core logic, HTTP layer | Complete |
| 10 | Synchronous operations (rows 2-7) | Complete; runtime check open (HUM-14) |
| 11 | Asynchronous operations (rows 8-18) | Complete; runtime check open (HUM-27) |
| 12 | JSON documents (rows 19-25), CAPL framework | Complete; runtime checks open (HUM-29, HUM-30) |
| 13 | Typed JSON reads (rows 26-29) | Complete; runtime check open (HUM-37) |
| 14 | Release pipeline and release automation | Complete |
| 15 | Cleanup and consistency pass | Next |
| 16 | Struct registry and JSON-to-struct mapping | Conditional (section 6) |
| 17 | CAPL-side request-body building | Conditional (section 6) |

## 3. Open work

| ID | Task | Owner |
|---|---|---|
| BPE-13 | Stage 15: build-system cleanup. One `Makefile`; `clean` removes every intermediate; no build artifact or compiled dependency is tracked; `lib/<arch>/` holds only product libraries (checked on disk); comment bloat in `docs/` and build files is removed | `build-pipeline-engineer` |
| CPP-47 | Stage 15: no C++ exception leaves an exported synchronous or asynchronous function. Each of rows 2-18 is checked on x86 and x64; a failure such as `std::bad_alloc` returns a status code, as the JSON rows already do with `-35`. Includes `AsyncEngine::StartWorkerLocked`, which takes the module reference before `std::make_unique`, so a failed allocation would leak the reference, and `AsyncEngine::Dispatch`, where an exception must not leave a slot or the caller's `requestId` in a wrong state. Known from reading the code only. A new status code or a changed meaning goes to the user first | `cpp-implementer` |
| TEST-26 | Stage 15: tests for CPP-47, run on x86 and x64 | `test-engineer` |
| BPE-48 | Stage 15: remove the dispatch of `ci.yml` and `bump-label.yml` on `release/next` from `release-pr.yml`; the release pull request's required checks come from its `pull_request` runs, which the user approves with "Approve workflows to run". The first release pull request after the change is observed | `build-pipeline-engineer` |
| TEST-9 | Stage 15: coverage audit of `src/`, with what stays untested and why | `test-engineer` |
| REV-10 | Stage 15: final consistency review. Dead code is removed in full in one commit | `code-reviewer` |
| HUM-13 | Call `restifyReadVersion` in a running measurement | user |
| HUM-14 | Runtime check of rows 2-7; also assesses the Stage 17 trigger | user |
| HUM-27 | Runtime check of rows 8-18, checklist below | user |
| HUM-29 | Items 1-6 of `docs/capl-framework.md`, "Verified in CANoe" | user |
| HUM-30 | Run both verification nodes (`docs/capl-framework.md`, "Verification nodes"), including cleanup when the measurement stops and JSON calls from a Simulation Setup node | user |
| HUM-37 | Runtime check of rows 26-29: keys `a` to `f` of `restify-verify-json.can`, items 7-8 of "Verified in CANoe" | user |
| CPP-11 | `examples/*.can`, built on `capl/includes/includes.cin`; needs HUM-16 first | `cpp-implementer` |
| HUM-16 | Check the CAPL associative-field syntax in the CANoe help | user |

HUM-27 checklist:
1. Dispatch from an `on timer` handler in Simulation Setup, then poll, then read.
2. `-2` on a buffer that is too small, then a successful read with a larger one.
3. Eight requests in flight; the ninth is rejected.
4. Single discard, and discard-all with `stillRunning`.
5. How long cancelling a running transfer takes.
6. Await from a test node.
7. Idle workers exit; note when CANoe unloads the DLL.
8. After async use: rebuild the DLL, recompile, start a new measurement, and confirm that `restifyReadVersion` reports the new build.

The runtime checks do not block other work. Their results go into `docs/capl-framework.md` and README.md.

Open decisions for the user:
- When the CAPL framework stops being preliminary and becomes append-only.

Last used IDs: BPE-48, CPP-47, TEST-26, REV-24, HUM-45. An ID is used once it is written in this section.

## 4. Next step

Stage 15. Its plan is in `docs/work/stage-15-cleanup-consistency/plans/plan.md`, and branches 1-3 start. Stage 15 needs no human approval unless it touches the export table, the status codes, `/MT`, or what CI ships.

## 5. Rules

### Export contract
- The export table is append-only: rows are written in full and `exports.def` has no `LIBRARY`. A different name is a new row; the old row stays.
- Names are `restify<VerbNoun>` (head of `src/module/exports.cpp`). HTTP operations carry no family noun, every other family does (`Json`). The `Sync`/`Async` suffix appears only where both modes exist; lifecycle rows and `restifyReadVersion` have none.
- No exported name is a strict prefix of another. `code-reviewer` checks this for every new row.
- `categoryName` and `hintText` are display text, not contract, and may change on existing rows. The groups are `Common`, `Sync`, `Async` and `Json`; they are compared case-sensitively (`docs/capl-sync-surface.md`).
- The table stays `CAPL_DLL_INFO4`. Versions 1-3 allow at most 10 parameters and row 7 has 15. The `usageMask` of `CAPL_DLL_INFO5` states what a function needs, so it cannot express "not from a simulation node".
- Every function pointer is `CAPLPASCAL`, and 1-byte packing covers the whole table including the terminator (comments in `src/module/exports.cpp`).
- An operation never returns a text pointer. It writes into a buffer the caller passes with its size.
- Every input `char[]` is followed by its `dword` size (`docs/capl-sync-surface.md`, "`elcount()`").
- Status codes are never renumbered. Free codes are in `docs/status-codes.md`, "Reserved ranges"; anything beyond them is a new decision.

### HTTP and async
- TLS verification is on by default and cannot be turned off from CAPL. `skipTlsVerification` (`docs/http-layer.md`) reaches CAPL only as its own row with its own name and its own approval.
- Blocking operations are for Measurement Setup and test nodes only; the rows safe in Simulation Setup are listed in `docs/capl-async-surface.md`, "Realtime-safety summary". JSON rows are allowed in any context (`docs/capl-json-surface.md`, "Risk").
- Worker threads follow `docs/http-layer.md`, "Worker lifecycle of the async layer". Any new concurrent code follows the same rules.

### JSON
- Paths, keys, entry order, value types and limits are contract (`docs/json-path.md`, `docs/json-flatten.md`, `docs/capl-json-surface.md`). Limits may be raised, not lowered; the accepted input notation may be widened, not narrowed.
- Typed reads convert nothing: `To*` functions never call `Parse*` (`docs/type-conversion.md`).
- Number parsing and floating-point formatting in `src/` use `std::from_chars` or the nlohmann serializer, never `sprintf`, `atof`, `strtod` or `std::stod`, which depend on the process locale.
- Request bodies are sent byte for byte; apostrophe notation is converted only by `restifyJsonNormalize`.

### CAPL framework
- Layout, wrapper rules and the preliminary status are in `docs/capl-framework.md`. Every new row gets its wrapper in the same change.

### Build and dependencies
- Compiled dependencies are never committed. The local setup and CI each build their own from `vcpkg.json`; they share the pin, not the mechanism or the output.
- `builtin-baseline` is the commit the pinned vcpkg tag points to (`docs/development-environment.md`, "Pinning the vcpkg tool itself").
- Tests run outside CANoe; `src/module/` is excluded.

### Branches, merging and releases
- No work is committed to `main` directly.
- The user pushes and merges. Every branch is squash-merged into `main`. The release bot reads the change type and the pull request number from the squash subject `<branch name> (#N)`.
- A branch is merged when `build + test (x86)`, `build + test (x64)` and `bump label` are green, `code-reviewer` has no Must-fix on `git diff main...HEAD`, the human gate (if the change has one) has passed against the CI artifact, and the branch is up to date with `main`. A plan-only branch needs no review and no human gate.
- A Should-fix finding may be left for a later `chore/` branch only if it is listed in the description of the pull request.
- The review is repeated only after a conflict was resolved by hand. In a conflict in the export table, the rows of `main` come first.
- Never have two open pull requests that touch `src/module/exports.cpp`.
- On a pull request opened by a bot, the user first selects "Approve workflows to run".
- The protection of `main` is the GitHub ruleset; the deny list in `.claude/settings.json` only discourages. The user edits `.claude/settings.json` by hand.
- Releases follow `docs/release-process.md`. Version tags are created only by `tag-release.yml`, never by hand.
- The rules of the release automation and the repository settings are in `docs/work/github-actions-optimization/plans/plan.md`.

### Documents and comments
- A removed comment block has a named destination (a document, or the reason it is redundant), and `code-reviewer` checks the destination; a missing one is a Must-fix.
- This plan holds only the current state, rules in force and open work. A unit of work updates it in the last commit of its branch, before the pull request is marked Ready for review. A work folder is deleted once its work is finished and nothing in it is still needed.
- A human gate is written as passed only after it has passed.

## 6. Decisions and conditional stages

**Conditional stages.** Both need the user's approval before any work.
- Stage 16, struct registry and JSON-to-struct mapping (CPP-14, TEST-10, REV-11). Trigger: the typed reads are not enough for a concrete use case. The CAPL ABI cannot pass a struct.
- Stage 17, CAPL-side request-body building (CPP-15, TEST-11, REV-12). Trigger: assembling JSON by hand in CAPL is observed to be cumbersome (HUM-14).

**Unscheduled: integration tests.** They must be automated and run locally and in CI on both architectures, against an HTTP/HTTPS server in a container, without any external network. That is a new toolchain dependency. The required coverage is in `docs/http-layer.md`, "What cannot be verified without a live server". Owners: `build-pipeline-engineer` for the tooling, `test-engineer` for the suite.

**Rejected options.**
- A long-lived `develop` branch: a second integration point without benefit.
- A personal access token or GitHub App for the bots: no secret is needed.
- A marketplace action for opening pull requests: a short script without dependencies does it.
- A second skill for comment rules: one rule, one place.
- Per-architecture vcpkg manifests: a second source of pins.

**Not exposed.** Response headers are not available from CAPL; exposing them means new rows.

**Accepted.** The Vector SDK headers and `docs/vector-capl-dll-docs/` are committed in a public repository.

## 7. Risks

- **Frozen contract.** Rows 0-29, the status codes and the JSON limits cannot be changed, only extended.
- **Row order.** Two branches that append rows can merge in the wrong order without a compiler error. Guard: one open pull request on `exports.cpp` and an up-to-date branch.
- **A clean review or a compile is not a runtime proof.** Table, calling-convention and packing errors appear only when CANoe calls the function; a wrong type character corrupts the stack on x86.
- **`float&` (row 27)** is the only reference to an 8-byte type and is not checked at runtime. If the `float &` wrapper parameter fails, the wrapper uses a one-element `float` array; the export row stays.
- **32-bit CANoe.** The x86 DLL is covered by CI only.
- **Stale DLL.** A hand-copied DLL that does not match `capl/` fails at CAPL compile or runs old code (`docs/capl-framework.md`, "One-time setup").
- **Library claims.** The worker lifecycle relies on how the pinned libcurl ends its DNS threads. A libcurl update repeats that check in the source.
- **vcpkg.** Separate install roots depend on the experimental flag `--x-install-root`; the tool pin is kept in two files that must match. On a cache miss CI downloads `vcpkg.exe` without a retry.
- **Jobs with write permissions.** `auto-pr.yml`, `release-pr.yml`, `tag-release.yml`, the `attest` and `publish` jobs of `release.yml` and the `deploy` job of `pages.yml` run unattended. Guards: permissions per job and actions pinned by commit SHA.
- **Export-table check.** A red `export-table` job blocks a release, not a merge (`docs/ci-pipeline.md`).
- **Attestation outage.** A Sigstore outage fails `attest`; the job is re-run (`docs/release-process.md`).
- **Local-only test failures.** CI can be green while a local x86 run fails (`docs/ci-pipeline.md`, "CI x86 stayed green while a local x86 run showed a locale leak").
- **Scope creep.** Stages 16 and 17 start only on their trigger and the user's decision. The path accessors are not extended (for example with wildcards or batch reads) before struct mapping is decided.
