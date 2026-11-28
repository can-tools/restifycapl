---
layout: section
color: sky
---

# CAPL REST DLL

REST/HTTP for CAPL scripts in CANoe

---
layout: full
color: white
---

<StickyNote v-click color="amber-light" width="160px" title="Why?" v-drag="[40,15,160,160,-3]">

CAPL has no built-in REST/HTTP access.

</StickyNote>

<StickyNote v-click color="sky-light" width="160px" title="What" v-drag="[287,26,160,160,2]">

Native Windows DLL loaded by CANoe.

</StickyNote>

<StickyNote v-click color="pink-light" width="160px" title="Sync" v-drag="[534,25,160,160,-1]">

Blocking calls in Measurement Setup and test nodes.

</StickyNote>

<StickyNote v-click color="rose-light" width="160px" title="Async" v-drag="[766,24,160,160,3]">

Dispatch, poll, read, discard where blocking is not allowed.

</StickyNote>

<StickyNote v-click color="emerald-light" width="160px" title="JSON" v-drag="[53,203,160,160,1]">

Flattening and typed JSON path accessors.

</StickyNote>

<StickyNote v-click color="violet-light" width="160px" title="restLib" v-drag="[285,202,160,160,-2]">

CAPL functions library, one wrapper per DLL export.

</StickyNote>

<StickyNote v-click color="orange-light" width="160px" title="Tested" v-drag="[532,201,160,160,3]">

GoogleTest unit tests, run outside CANoe.

</StickyNote>

<StickyNote v-click color="cyan-light" width="160px" title="x86 + x64" v-drag="[764,200,160,160,-3]">

Both builds, chosen to match CANoe's bitness.

</StickyNote>

<StickyNote v-click color="lime-light" width="160px" title="TLS" v-drag="[51,379,160,160,2]">

libcurl with the Windows Schannel backend.

</StickyNote>

<StickyNote v-click color="yellow-light" width="160px" title="Static" v-drag="[283,378,160,160,-1]">

/MT runtime, no extra DLLs to deploy.

</StickyNote>

<StickyNote v-click color="teal-light" width="160px" title="Contract" v-drag="[530,377,160,160,-2]">

Export table rows are never renamed, reordered or removed.

</StickyNote>

<StickyNote v-click color="fuchsia-light" width="160px" title="Releases" v-drag="[762,376,160,160,1]">

Version comes only from the Git tag; CI builds the DLLs.

</StickyNote>

---
layout: top-title
color: sky
align: l
---

:: title ::

# Claude Code control files

:: content ::

<div class="text-xs">

| File | Scope | What it controls |
|---|---|---|
| `CLAUDE.md` | Project, in git | Instructions loaded into every session: tech stack, scope, build targets, directory layout, non-negotiable constraints (export contract, `/MT`, bitness, versioning), agent roles, relaying subagent output |
| `.claude/settings.json` | Project, in git | Shared permission rules (31 allow, 22 deny): build tools and local git allowed; `git push` to `main`, tags, force push, `rm -rf` and secret files denied. Enabled plugins (`handoff`) |
| `.claude/settings.local.json` | Personal | Machine-specific permission rules (39 allow, 17 deny) on top of the shared ones |
| `.claude/agents/*.md` | Project, in git | One file per agent: frontmatter `name`, `description`, `tools`, `model`, `skills`, then the agent's instructions |
| `.claude/skills/*/SKILL.md` | Project, in git | One folder per skill: frontmatter `name`, `description`, then the rules loaded on demand |
| Memory (`~/.claude/projects/.../memory/`) | Personal, outside the repo | Feedback and project decisions kept between sessions, indexed by `MEMORY.md` |

</div>

<div class="text-xs mt-3 opacity-80">

Deny rules win over allow rules. `CLAUDE.md` says what to do; `settings.json` enforces what may run.

</div>

<style>
td, th { padding-top: 3px; padding-bottom: 3px; }
</style>

---
layout: top-title
color: sky
align: l
---

:: title ::

# Claude Code agents

:: content ::

<div class="text-xs">

| Agent | Model | Tools | Role |
|---|---|---|---|
| `planner` | Opus | Read, Glob, Grep, Agent | Breaks a goal into stages, risks, open questions; picks the agent per step |
| `plan-writer` | Haiku | Read, Glob, Write, Edit | Saves an approved plan verbatim to `docs/work/<slug>/plans/plan.md` |
| `cpp-implementer` | Sonnet | Read, Glob, Grep, Edit, Write, Bash | C++ in `src/`: sync and async REST, JSON flattening and accessors |
| `test-engineer` | Sonnet | Read, Glob, Grep, Edit, Write, Bash | GoogleTest unit tests, run outside CANoe |
| `build-pipeline-engineer` | Sonnet | Read, Glob, Grep, Edit, Write, Bash | Makefile, GitHub Actions, versioning, release artifacts |
| `code-reviewer` | Sonnet | Read, Glob, Grep, Bash | Reviews diffs: export contract, ABI, build configuration |
| `docs-writer` | Sonnet | Read, Glob, Grep, Edit, Write | Sole owner of `README.md` |

</div>

<div class="text-xs mt-4 opacity-80">

Defined in `.claude/agents/*.md`. The main session coordinates and delegates; `planner` never writes files, it hands the plan to `plan-writer`. Permission rules in `.claude/settings.json` allow build and local git commands and deny `git push` to `main`, tags and force pushes.

</div>

---
layout: top-title
color: sky
align: l
---

:: title ::

# Claude Code skills

:: content ::

<div class="text-xs">

| Skill | What it holds | Loaded by |
|---|---|---|
| `capl-export-contract` | `.def` file, `CAPL_DLL_INFO_LIST4` table, bitness rules | planner, cpp-implementer, code-reviewer, docs-writer |
| `msvc-build-conventions` | `/MT` runtime, x86/x64 targets, dependencies, versioning from Git tag | planner, cpp-implementer, test-engineer, build-pipeline-engineer, code-reviewer |
| `cpp-testing-conventions` | GoogleTest rules for logic tested outside CANoe | planner, test-engineer, code-reviewer |
| `project-docs` | README, examples, CHANGELOG, comment discipline | all except plan-writer |
| `conventional-commits` | Commit message rules feeding CHANGELOG and release notes | cpp-implementer, build-pipeline-engineer |
| `readme-writer` | README rules for GitHub | docs-writer |
| `save-plan` | Persisting a finished plan verbatim | plan-writer |
| `stage-branch` | Branch naming and create-and-push procedure | not preloaded by any agent |

</div>

<div class="text-xs mt-4 opacity-80">

Defined in `.claude/skills/<name>/SKILL.md`. Agents preload their skills from the `skills:` list in their frontmatter, so project rules are applied the same way in every session.

</div>

<style>
td, th { padding-top: 3px; padding-bottom: 3px; }
</style>
