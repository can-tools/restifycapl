---
name: capl-export-contract
description: The export contract between the DLL and CANoe/CAPL — the .def file, the CAPL_DLL_INFO_LIST4 table (rows CAPL_DLL_INFO4), and bitness rules. Load this before touching `src/module/exports.cpp`, `src/module/exports.def`, or anything in `include/vendor/capl-dll-sdk/`.
---

# CAPL export contract

## What the real contract is

The `.def` file (`src/module/exports.def`) is a transport mechanism — it
exposes whatever entry point CANoe needs to reach the description table. It
is **not** the actual API contract.

The actual contract seen by CAPL scripts is the `CAPL_DLL_INFO_LIST4` array
(of `CAPL_DLL_INFO4` rows) defined in `src/module/exports.cpp`. Each row of this
table defines, for one function:

- the name CAPL sees (which does not have to match the C++ function name),
- the function pointer,
- the return type,
- the number and types of parameters (encoded as type characters; see
  'Write every row out in full'),
- category/description metadata.

The first row of the table is a reserved version entry
(`CDLL_VERSION_NAME` / `CDLL_VERSION`) and must always be present.

## Rules

- **Never rename, reorder, or remove an existing entry.** CAPL scripts call
  functions by the name and signature declared in this table. A change here
  is invisible to the compiler but breaks existing CAPL scripts at runtime.
- **Only append new entries** for new functionality. If a function's
  signature must change, add a new entry with a new name rather than
  changing an existing one in place.
- **Write every row out in full.** `parTypes` and `array` are each written
  either as a string literal (one character per parameter, counted after
  decoding escapes; the implicit terminator does not count) or as a brace
  list of character or integer values. `parNames` is always a brace list of
  string literals. For `parCount` ≥ 1, each of the three gives exactly
  `parCount` entries: no `""` dimension string, and no omitted trailing
  types, dimensions or names. A reference parameter's type is written with
  a named constant (`kRefLong`, `kRefDword`, `kRefDouble`: the type
  character minus 128, defined in `exports.cpp`), never as an inline
  expression. A function without parameters is written in Vector's
  documented form: `parCount` 0, `parTypes` `""`, `array` `""`, `parNames`
  `{""}`. No other zero-parameter notation is used, and the first row in
  this form is compiled in CANoe before the release that ships it. This is
  stricter than Vector's own examples, and is enforced by
  `scripts/list-export-table.ps1` and its fixtures in `tests/export-table/`.
- Functions exposed through the table should be declared `extern "C"` to
  avoid C++ name-mangling issues tying the export to a specific compiler
  version.
- A new row gets its restLib wrapper in capl/includes/libs/ and its entry in
  docs/capl-framework.md and the matching docs/capl-*-surface.md in the same
  change. README.md changes only if one of its examples uses the function.
- Any change to this table, or to `src/module/exports.def`, requires a
  `code-reviewer` pass before being considered done.
- If a breaking change to the contract is genuinely required, treat it as a
  major version change and call it out explicitly — do not let it happen as
  a side effect of an unrelated feature.

## Bitness

- CANoe's runtime kernel loads a DLL matching its own bitness exactly: a
  32-bit CANoe configuration will refuse a 64-bit DLL and vice versa
  ("Requested CAPL DLL is invalid").
- Both `build/x86/restifycapl-x86.dll` and `build/x64/restifycapl-x64.dll`
  must always be built and kept behaviorally identical (same exported
  table, same behavior) — only the target architecture differs.
- Clients of this project select the correct DLL manually; there is no
  `.vmodule` auto-selection mechanism in scope for this project.

## The .def file must not contain a LIBRARY statement

`src/module/exports.def` is shared by both architecture builds, which
produce two differently-named DLLs. It must contain only an EXPORTS
section:

    EXPORTS
        caplDllGetTable4

Do NOT add a `LIBRARY` line (e.g. `LIBRARY restifycapl-x86`). It pins one
internal module name into a file both builds share, so it can only ever be
correct for one of the two — forcing either duplicate .def files kept in
sync by hand, or build-time generation. Omitting it lets each build's
`/OUT:` flag alone determine its filename, so one .def serves both
architectures. `code-reviewer` flags any added LIBRARY line as a defect.
