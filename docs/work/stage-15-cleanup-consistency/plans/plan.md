# Plan: Stage 15 – cleanup and consistency pass

## 1. Goal

Close the six Stage 15 tasks of the master plan:
- **CPP-47:** no C++ exception leaves an exported function.
- **TEST-26:** tests for CPP-47.
- **BPE-13:** build-system cleanup and comment discipline.
- **BPE-48:** analyse the dispatch step in `release-pr.yml`.
- **TEST-9:** measured coverage audit.
- **REV-10:** final consistency review with dead code removed.

The export table, `/MT` and x86/x64 parity stay unchanged.

## 2. Constraints that apply to every step

- The export table `CAPL_DLL_INFO_LIST4` in `src/module/exports.cpp` is append-only. Stage 15 adds, renames, reorders and removes no row, and does not change `exports.def`.
- Existing `Status` values are never renumbered. Status codes change only as recorded in section 5.
- `/MT` stays for the project and every dependency. The product DLL's compiler and linker flags do not change. The normal `make test` build does not change.
- Every verification reports both architectures: `make build-x86`, `make build-x64`, `make test ARCH=x86`, `make test ARCH=x64` (and `make coverage ARCH=x86` / `ARCH=x64` where coverage is involved), and in CI both `build + test (x86)` and `build + test (x64)`. A report with only one architecture does not count as verification.
- Testable logic stays reachable without the CAPL export glue. Tests run outside CANoe.
- Squash merge for every branch. The squash subject is the branch name and appears in the release notes. The user commits, pushes and merges. `build-pipeline-engineer` cuts the branches. The last commit of each branch updates this plan's status. `plan-writer` makes that edit, on the planner's request.
- Comment rule in force (section 5, D5a): a comment states briefly what the code does and why, in its own words, and points nowhere. A trap comment is at most 10 lines. Comments, scripts and `docs/` carry no plan ties and no history notes.
- Files under `.claude/` are edited only with the texts in section 6. If an edit there is denied, that item stops and is reported. It is not worked around.

## 3. Findings and changes per task

### CPP-47 – exception boundary of rows 1-18

Under `/EHsc` an `extern "C"` function is assumed not to throw. An exception that reaches CANoe is undefined behaviour, in practice a crash of the CANoe process. None of the exported shims in `src/module/exports.cpp` has a `try`/`catch`. The JSON rows are safe because every function of `src/mapping/json-text-api.cpp` is wrapped in `try { ... } catch (...) { return Status::InternalError; }`. The HTTP text-API layer and row 1 have no such wrapper.

Row 1 (`restifyReadVersion`, `exports.cpp:150`): a `std::vector` at line 96 can throw `std::bad_alloc`, and there is no `try`.

Synchronous rows 2-7 (shims at `exports.cpp` 161, 178, 195, 212, 229, 246; logic in `src/http/sync-text-api.cpp`):
- `SyncClient()` (`exports.cpp:55`) is a function-local static `HttpClient`. Its construction and `DefaultTransport()` (`http-client.cpp:327`) do no work that throws today.
- `ExecuteNoBodyVerb` (56-84), `ExecuteBodyVerb` (86-131) and `ExecuteRequestSync` (185-236) have no `try`. These allocations can throw:
  - header parsing (`push_back`, line 175);
  - the URL and body string copies (lines 80-81, 115-116);
  - building the `HttpRequest` (lines 225-230).
- `BuildAndSend` (`sync-operations.cpp:5-19`) catches with `return Status::NetworkError;` (lines 16-17).
- `CurlTransport::Perform` (`http-client.cpp:171-289`) catches with `return Status::NetworkError;` (lines 286-288). `EnsureCurlInitialized()` (line 172, `std::call_once`, can throw `std::system_error`) is outside that `try`.
- `WriteCallback` (try at 119) and `HeaderCallback` (try at 146) already catch and stay unchanged.

Asynchronous rows 8-18 (shims at `exports.cpp` 275, 284, 293, 304, 315, 326, 342, 347, 353, 364, 369; logic in `src/http/async-text-api.cpp` and `src/http/async-operations.cpp`):
- `DispatchNoBodyVerb` (11-43), `DispatchBodyVerb` (45-84) and `DispatchRequestAsync` (124-179) have no `try`. `requestId` is set to 0 first, which is correct. Header parsing and the string copies can throw.
- `AsyncEngine::StartWorkerLocked` (`async-operations.cpp:174-188`) takes the module reference (line 175) before `std::make_unique<WorkerStartContext>` (line 180). A failed allocation leaks the reference, and the DLL can then never be unloaded.
- `AsyncEngine::Dispatch` (243-280):
  - `std::unique_lock` (247) can throw `std::system_error`.
  - After `MintIdLocked` (255), the client copy (257) and the request copy (258) allocate. An exception there leaves a minted id partly written into the slot.
  - If the exception escapes after `StartWorkerLocked` has run, the slot can stay `Pending` with an id the caller never received. A live worker may then run it, and only `DiscardAll` reclaims the slot.
- `Poll` (282), `Await` (293), `Read` (325), `Discard` (352) and `DiscardAll` (369) can throw only from locking or waiting (`std::system_error`).
- `WorkerLoop` (199-241) calls `Perform` (228). An exception that escapes a thread function calls `std::terminate` and ends the host process.

Not in scope: null CAPL reference pointers, and SEH faults (`catch (...)` under `/EHsc` does not catch an access violation).

Changes (owner `cpp-implementer`):
1. `restifyReadVersion` gets a `try`/`catch (...)` that returns `-35`.
2. The text-API layer catches with `try`/`catch (...)` and returns `-35`, in the pattern of `json-text-api.cpp`. The `try` sits in the shared helpers `ExecuteNoBodyVerb`, `ExecuteBodyVerb` and `ExecuteRequestSync` (sync), in the three helpers `DispatchNoBodyVerb`, `DispatchBodyVerb` and `DispatchRequestAsync`, and in each `*AsyncResponse` function (async). `ParseHeaderBlock` keeps its own catch. The boundary sits in the text-API layer so tests reach it without CANoe.
3. The two existing catches (`sync-operations.cpp:16-17`, `http-client.cpp:286-288`) return `-35` instead of `-18`.
4. `EnsureCurlInitialized` moves inside `Perform`'s `try`.
5. `WorkerLoop` gets a last-resort `catch (...)` around the transfer. The request's result is then `-35`, and the slot completes normally.
6. `StartWorkerLocked` allocates the start context before taking the module reference, so no exception can leave a reference behind.
7. `Dispatch` builds the client and request copies in locals before an id is minted, and moves them into the slot with operations that cannot throw. An exception then leaves the slot `Free`, no id minted, and the caller's `requestId` at 0.
8. Docs:
   - `docs/status-codes.md`: `-18` is a network failure only; `-35` is shared by all layers and is returned by rows 1-29 for any unexpected failure inside the DLL; the range-ownership note says so.
   - Line 22 loses only its skill reference; the no-renumbering statement stays.
   - `docs/capl-sync-surface.md`, `docs/capl-async-surface.md`, and the row 1 description in `docs/capl-framework.md` list `-35`.
   - Error-code notes in `capl/includes/libs/*.cin` are aligned where they name these codes.
   - If README.md states one of these codes, `docs-writer` updates it.
9. The commit message announces the new `-35` for rows 1-18 and the narrowed meaning of `-18`, so the CHANGELOG records it.

### TEST-26 – tests for CPP-47 (owner `test-engineer`)

Existing seams:
- `HttpTransport` (`http-client.h:84-88`) can be replaced by a fake.
- The `WorkerLifetime` fakes in `tests/http/async-operations_test.cpp` (lines 30, 87, 135) and `async-text-api_test.cpp:44` count module references.

Tests to add:
- A fake transport that throws `std::bad_alloc` makes every sync and async text-API function return `-35`, with nothing propagating.
- `BuildAndSend` and `Perform` no longer return `-18` for an exception.
- An exception in the worker's transfer does not end the test process, and the request reads back `-35`.
- A failure at worker start leaves the acquire and release counts equal.
- After a failed dispatch the slot is `Free` and `requestId` is 0, a following dispatch succeeds, and all 8 slots are still usable.

Accepted gaps: the catch blocks in `restifyReadVersion` and in `PollAsyncResponse`, `AwaitAsyncResponse`, `ReadAsyncResponse`, `DiscardAsyncResponse` and `DiscardAllAsyncResponses` cannot be provoked without a hook in production code, and `EnsureCurlInitialized` throwing inside `Perform` is not reachable. No hook is added; TEST-9 lists these gaps in `docs/test-coverage.md`. Results are reported for x86 and x64.

### BPE-13 – build-system cleanup (owner `build-pipeline-engineer`)

These conditions are already met on disk and in git:
- **One project `Makefile`:** the copies under `.claude/worktrees/` and `presentation/node_modules/` are ignored.
- **No tracked build artifact or compiled dependency:** 614 tracked files, none with an `.lib`, `.dll`, `.exe`, `.obj`, `.res`, `.exp`, `.pdb`, `.ilk`, `.d`, `.tmp` or `.zip` extension. Nothing under `lib/` or `build/` is tracked. Under `include/vendor/` only the three Vector SDK headers and `json.hpp` are tracked.
- **`lib/<arch>/` holds only product libraries:** `libcurl.lib` and `zs.lib` on each architecture; GoogleTest is separate in `lib/gtest/<arch>/`.
- **`make clean` removes every build intermediate:** everything make produces is under `build/`, and no stray intermediate was found outside it.

Changes:
1. **`make clean` wording (D4):** `clean` keeps removing `build/` only. The help text ("clean remove build/"), `CLAUDE.md`'s Build bullet (T1) and `docs/development-environment.md` say exactly that, and say that provisioning output is kept: `vcpkg_installed-x86/`, `vcpkg_installed-x64/`, `lib/`, `include/vendor/curl/` and `include/vendor/gtest/`.
2. **Comments per D5a outside `src/` and `tests/`.** About 78 comment lines in 28 files point to a skill, a `docs/` file, `CLAUDE.md` or a plan; the `src/` and `tests/` part is done in stage 4. The first step lists every hit in `Makefile`, `.gitignore`, `src/module/version.rc`, `.github/workflows/*.yml`, `.github/actions/*/action.yml` and `scripts/**` by a search for skill names, `docs/`, `CLAUDE.md` and `plan`. Each hit is fixed in one of three ways: drop the pointer, inline the substance briefly, or delete the sentence. The `tests/changelog/` fixtures are data, not comments, and stay. Named items:
   - `Makefile`:
     - line 47 (skill pointer);
     - lines 59-65 (wrong: say no tag exists; `v0.1.0` exists);
     - lines 129-139 (GEN_DEPFILE trap, 11 lines, to at most 10);
     - lines 178-196: the `make -n` trap is trimmed; "line ~73" becomes a reference to `LAST_TAG`, and the history wording ("out of scope for this fix", "re-investigate from scratch") goes;
     - lines 206-216 (narrative header, to one line or none);
     - lines 240-246 (`/SUBSYSTEM` trap, rationale beyond the trap moves to `docs/development-environment.md`).
   - `.gitignore`: the long blocks at 36-43, 45-50, 71-73 and 83-88 shrink to one line each; the typo at line 101 is fixed; the unused CMake/Fortran template entries are removed.
   - `src/module/version.rc` lines 1-16: one short header, no skill pointer.
   - `.github/workflows/ci.yml:7` keeps "Keep in sync with auto-pr.yml's branch filter" and drops the skill part.
   - The `docs/...` pointers in workflow headers and in the `provision` action are removed. Two error messages in the `provision` action say "see the project documentation"; the message that names `scripts/setup-dev-env.ps1` keeps the name, because the two change together. Otherwise the `provision` action gets comment-only edits, no functional change.
   - The release notes generated by `release.yml` give the `gh attestation verify` command for both DLLs directly, without a pointer to `docs/release-process.md`.
3. **`scripts/setup-dev-env.ps1` (D5a and D5b):**
   - Delete "(mirrors 04-FLOW section 6.9)" at line 17.
   - Delete "Per the project plan it must be approved before its first run" in `.NOTES` (lines 80-81).
   - "as described in docs/development-environment.md" (lines 79-80) becomes "as described in the project documentation".
   - The other `docs/...#...` references in the comment-based help and in user-visible messages become "see the project documentation", without naming a file or section.
   - The "classic mode" history wording (lines 95-102, comments at 1138, 1320, 1375) is removed.
   - Step numbering is made consistent: `-SkipJson` says step 8 (line 105), and the directory-skeleton step matches the help's step 9 (line 1512).
4. **`docs/development-environment.md`:** lines 166-168 become "...the script tries installers in this order:". The sentence at lines 534-535 that requires plan approval before the first run is deleted. A section on OpenCppCoverage is added (see item 6).
5. **Skill `project-docs`:** the edits in section 6, T4.
6. **Coverage tooling (D7):**
   - `setup-dev-env.ps1` installs OpenCppCoverage 0.9.9.0 in step 12 with winget (`winget install -e --id OpenCppCoverage.OpenCppCoverage --version 0.9.9.0`), which asks for elevation. It is an external GPL-3.0 tool, never linked. Only the x64 tool is installed; it measures both the x64 and the x86 test executable. A `-SkipCoverageTool` switch and a result line in the summary follow the script's existing pattern.
   - New `make coverage` target (default `ARCH=x64`, `ARCH=x86` for the other). It builds the test executable with `/Zi` and `/DEBUG` into `build/coverage/<arch>/`, through the same single parameterized rule as `make test`, with only the output directory and the debug flags as parameters, so x86 and x64 cannot drift. It runs the tests under OpenCppCoverage with `src/` as the only source and `tests/` and `include/vendor/` excluded. HTML and Cobertura output goes to `build/coverage/<arch>/`. Line coverage only. The tool is run from `C:/Program Files/OpenCppCoverage/OpenCppCoverage.exe`; `OPENCPPCOVERAGE` overrides the path.
   - `make test`, `make build-x86` and `make build-x64` stay byte-for-byte the same in their command lines (compared with `make -n` before and after, on both architectures). `make clean` already covers `build/coverage/`. There is no CI job.
   - **Trial first,** on x86 and x64. If it fails (for example measuring a 32-bit test process, or reading PDBs from the installed toolset), the coverage part stops and is reported to the user. The other BPE-13 items continue.
7. **Verification:** build and test both architectures; `make coverage` on both; `make clean`, then `git status --short --ignored` shows `build/` gone and nothing new; actionlint on the workflows.

### BPE-48 – the dispatch step in `release-pr.yml` (owner `build-pipeline-engineer`)

Evidence in the repo:
- `release-pr.yml:367-379` dispatches `ci.yml` and `bump-label.yml` on `release/next` after every rebuild. The `build` job's `actions: write` exists only for this step.
- `ci.yml:13-14` and `bump-label.yml:8-9` carry `workflow_dispatch` triggers whose comments name the release bot.
- `docs/ci-pipeline.md:117-125`: according to the GitHub documentation, checks of a `workflow_dispatch` run do not satisfy a required status check in a branch ruleset. The release pull request relies on its `pull_request` runs, which the user approves with "Approve workflows to run".
- `docs/ci-pipeline.md:330-335`: the dispatch exists because the bot's own label changes start no run.
- `bump-label.yml` reads the labels live through the API, so an approved run sees the labels at run time.
- `docs/ci-flow.md` lists as not established which check run counts when a dispatch run and a `pull_request` run report the same check name on one commit.

The analysis is read-only, using the GitHub REST API and GitHub docs through a web-fetch agent (the repo is public). It establishes:
1. The required checks of the `main` ruleset, and whether they are bound to a source.
2. For each release pull request so far: the check runs on its head SHA, the event of each run, and which runs the merge box counted.
3. Whether every bot push of `release/next` produces `pull_request` runs of `CI` and `Bump label` that wait for approval.
4. Whether a bot label change after the push can leave the approved `Bump label` run with a stale result.
5. What the dispatch runs give that the approved runs do not.

The result is written to `docs/ci-pipeline.md` and `docs/ci-flow.md`; the not-established row is resolved or kept with its reason. Then the user decides D6.
- **If A:** remove the dispatch step and `actions: write` from the `build` job; remove the `workflow_dispatch` trigger and its comment from `bump-label.yml`; drop the release-bot wording in `ci.yml:13`, which keeps its manual dispatch.
- **If B:** docs only.

In both cases, the mention of the `stage-branch` skill at `docs/ci-pipeline.md:113` is removed; the rest of that sentence stays.

Workflow files change only after `chore/build-cleanup` is merged (see section 4).

### TEST-9 – coverage audit (owner `test-engineer`)

`test-engineer` runs `make coverage ARCH=x64` and `make coverage ARCH=x86` and walks the uncovered lines of `src/` module by module. Each uncovered path gets one of two outcomes:
- a test is added;
- it is listed as an intentional gap in the new `docs/test-coverage.md`, with its reason.

Known modules: `src/core` (buffer-copy, input-text, json-value, type-conversion, json-path), `src/http` (http-client, sync-operations, sync-text-api, async-operations, async-text-api), `src/mapping` (json-flatten, json-quotes, json-accessors, json-document-store, json-text-api). Expected gaps include `src/module/exports.cpp` (export glue, CANoe only), the real libcurl transfer in `CurlTransport`, allocation failures without a seam, and the accepted gaps listed under TEST-26.

`docs/test-coverage.md` holds only the intentional gaps and their reasons. It holds no coverage numbers, no history and no pointer to a plan.

### REV-10 – final consistency review (owner `code-reviewer`)

`code-reviewer` checks the whole repository:
- the export table against `exports.def`, the restLib wrappers in `capl/includes/libs/` (one per row) and `docs/capl-framework.md`;
- `status.h` against `docs/status-codes.md` and the surface docs;
- the level rules of `src/`;
- that no comment anywhere points to a skill, a `docs/` file, `CLAUDE.md` or a plan, and that no comment, script or `docs/` file carries a plan tie or history note;
- dead code: functions, headers, includes, Makefile variables, `.gitignore` entries, script functions.

`code-reviewer` has no write access. Dead code is removed in full in one commit by `cpp-implementer` (`src/`, `tests/`) or `build-pipeline-engineer` (build, CI, scripts). Removal never touches an export-table row or a `Status` value.

## 4. Branches, order and owners

| # | Branch | Content | Steps (owner) | Human checkpoint |
|---|---|---|---|---|
| 1 | `fix/exception-boundary` | CPP-47, TEST-26, the code docs (section 3) | 1a cut (`build-pipeline-engineer`); 1b code and docs (`cpp-implementer`); 1c tests (`test-engineer`); 1d build and test x86 and x64 (`test-engineer`); 1e review: no table or `/MT` change, codes as in section 5, every shim of rows 1-18 covered (`code-reviewer`); 1f plan status (`plan-writer` via `planner`). Releases a patch | The user merges |
| 2 | `chore/build-cleanup` | BPE-13 including D4, D5a outside `src/`/`tests/`, D5b, the coverage tool and `make coverage` with the trial, T1-T5 | 2a cut; 2b list of pointer hits; 2c edits (`build-pipeline-engineer`); 2d coverage trial x86 and x64, stop and report on failure; 2e verification from section 3 on both architectures; 2f review: flags unchanged, no pointer left in the files touched (`code-reviewer`); 2g plan status | None |
| 3 | `chore/release-dispatch-analysis` | BPE-48, D6, the `stage-branch` skill mention at `docs/ci-pipeline.md:113` | 3a analysis, read-only (`build-pipeline-engineer`); 3b docs finding and the `docs/ci-pipeline.md:113` edit; 3c the user decides D6; 3d workflow change if A, only after branch 2 is merged and branch 3 is updated from `main`; 3e actionlint and review (`code-reviewer`); 3f plan status | Before 3d |
| 4 | `chore/consistency-review` | TEST-9, D5a in `src/` and `tests/`, REV-10 | 4a cut after branches 1 and 2 are merged; 4b `make coverage` on x86 and x64, tests or gaps, `docs/test-coverage.md` (`test-engineer`); 4c comments in `src/` and `tests/` per D5a; the CAPL naming-convention statement in `exports.cpp` is trimmed, never removed (`cpp-implementer`); 4d consistency review (`code-reviewer`); 4e dead code in one commit; 4f build, test and coverage on x86 and x64; 4g re-review (`code-reviewer`); 4h master plan: Stage 15 complete, its rows removed (`plan-writer` via `planner`) | None unless 4e reaches a status code or CI output |

Branches 1, 2 and 3 may run in parallel:
- Branch 1 shares no file with 2 or 3. New test files need no `Makefile` edit, because the test sources are collected by `$(wildcard ...)`. `docs/status-codes.md` belongs to branch 1.
- Branches 2 and 3 overlap only in `ci.yml`, `bump-label.yml` and `release-pr.yml`, which is why step 3d waits for branch 2.

Branch 4 starts after branches 1 and 2 are merged.

Status of branch 1 (`fix/exception-boundary`): CPP-47 and TEST-26 are done. The builds on x86 and x64 have 0 warnings, the tests pass 748 of 748 on x86 and on x64, and `code-reviewer` found no Must-fix and no Should-fix. The branch is merged into main (#59).

Status of branch 2 (`chore/build-cleanup`): BPE-13 is done. Main, with branch 1, is merged into the branch. The builds on x86 and x64 succeed, the tests pass 748 of 748 on x86 and on x64, `make coverage` measures 86.6% of lines on x86 and 85.9% on x64, `make -n` of the build and test targets is unchanged on both architectures, actionlint is clean, and `code-reviewer` found no Must-fix. The branch waits for the user's push and merge.

## 5. Decisions in force

- **D1:** every exception caught in rows 2-18 returns `-35` (`InternalError`), including the catches in `BuildAndSend` and `CurlTransport::Perform`. `-18` (`NetworkError`) means only a network failure or an unmapped `CURLcode`. `-35` is shared by all layers.
- **D2:** `EnsureCurlInitialized` runs inside `Perform`'s `try`. `WorkerLoop` has a last-resort `catch (...)` around the transfer, and the request's result is then `-35`.
- **D3:** row 1 `restifyReadVersion` has the same boundary and returns `-35`, a new documented value for row 1.
- **D4:** `make clean` removes `build/` only, and the help and docs say exactly that.
- **D5a:** comments point nowhere. Rule text (into the `project-docs` skill, T4): "A comment states briefly what the code does and why, in its own words. It points nowhere: no skill, no `docs/` file, no `CLAUDE.md`, no plan. It names another source file only when the two must change together. Longer rationale lives in `docs/<topic>.md`, without a pointer from the code. Text a user reads at runtime (error messages, script help) may say to see the project documentation, without naming a file or section."
- **D5b:** the plan-tie rule covers scripts.
- **D6 (open):** after the BPE-48 analysis, either A (remove the dispatch, as in section 3) or B (keep it and document what it gives).
- **D7:** coverage is measured locally with OpenCppCoverage 0.9.9.0 through `make coverage`, line coverage of `src/` only, without a CI job. `docs/test-coverage.md` lists only intentional gaps with reasons.
- **Dependabot:** not used. Action pins and dependencies are updated by hand.

## 6. Texts for branch 2

- **T1, `CLAUDE.md` Build:** the `make clean` bullet becomes "`make clean` — removes `build/`, which holds all build output and intermediate files. Provisioning output (`lib/`, `vcpkg_installed-*/`, `include/vendor/curl/`, `include/vendor/gtest/`) is kept." After the `make test` bullet, add "`make coverage` — builds the GoogleTest suite with debug information in `build/coverage/<arch>/` and measures line coverage of `src/` with OpenCppCoverage (default x64; `ARCH=x86` for the other). Writes HTML and Cobertura output there. Local only; CI does not run it."
- **T2, `CLAUDE.md` Tech stack:** add "Coverage: OpenCppCoverage 0.9.9.0, an external tool installed by `scripts/setup-dev-env.ps1`, never linked."
- **T3, skill `msvc-build-conventions`, section "Local builds":** the target list reads "(`make build-x86`, `make build-x64`, `make test`, `make coverage`, `make clean`)". In the directory conventions, after `build/x86/, build/x64/`, add the line "`build/coverage/<arch>/` coverage build and reports — gitignored".
- **T4, skill `project-docs`, section "Comment discipline":**
  1. Insert the D5a rule text from section 5 verbatim as its own paragraph, directly before "**Never write, anywhere in a source, build, or CI file:**".
  2. In the bullet "**in an inline comment:** ...", replace "Material worth recording at length goes in `docs/<topic>.md` — point **there**;" with "Material worth recording at length goes in `docs/<topic>.md`, without a pointer from the comment;".
  3. In the bullet "the same rationale in two files. One substantive explanation plus a pointer from the other.", delete the second sentence.
  4. "**A comment that cites a plan, stage or task ID is fixed in one of three ways:**" becomes "**A comment that cites a plan, stage or task ID, or points to a skill, a `docs/` file or `CLAUDE.md`, is fixed in one of three ways:**".
  5. In the routing table, the last row's first cell becomes "A bare plan/stage/task-ID citation, or a pointer to a skill, a `docs/` file, `CLAUDE.md` or a plan, with no substance of its own".
  6. In "Protected existing comments", "These stay under this rule; any stage/task identifier they carry does not." becomes "These stay under this rule; any stage/task identifier or pointer they carry does not."
  7. In "Protected existing comments", the sentence that names individual trap comments becomes "A trap comment that documents a real, non-obvious problem stays; trim it, but do not remove it."

  The rest of the section stays.
- **T5, skill `cpp-testing-conventions`:** under "Required coverage per module", add "Line coverage of `src/` is measured with `make coverage` on x86 and x64; every uncovered path is either tested or listed with its reason in `docs/test-coverage.md`."

## 7. Risks

- `-35` replacing `-18` on a failure path, and the new `-35` on row 1, are visible to scripts. They are released as a patch and announced through the commit message.
- A shim that does its own work before calling the text-API layer escapes the boundary. Review step 1e checks every shim of rows 1-18.
- The `Dispatch` refactor can change slot or id behaviour. The existing async tests, including the 8-slot test, pass unchanged on x86 and x64.
- `catch (...)` hides programming errors. It sits only at the boundary and in the worker loop, never deeper.
- OpenCppCoverage is archived upstream. A future toolset whose PDBs it cannot read stops `make coverage` until the tool is replaced.
- The coverage build parameters must not leak into `make test` or the DLL build. The `make -n` comparison on both architectures guards this.
- The pointer sweep can break a runtime message or the comment-based help. Review step 2f reads every changed runtime text.
- D6 A without solid evidence can leave the release pull request without required checks. The workflow changes only after the user decides, and the next release pull request is observed.

## 8. What Stage 15 does not do

- No change to the export table, `exports.def`, `/MT`, or the compiler and linker flags of the DLL and of `make test`.
- No Dependabot.
- No functional change to the `provision` action.
- No coverage job in CI, no branch coverage, and no coverage numbers in the docs.
- No struct registry and no CAPL-side request building.
- No handling of SEH faults or null CAPL reference pointers.
- No removal of the ignored leftover worktrees under `.claude/worktrees/`. That is the user's call.
