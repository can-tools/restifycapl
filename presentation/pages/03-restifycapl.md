---
layout: section
color: sky
---

# CAPL REST DLL

REST/HTTP for CAPL scripts in CANoe

---
layout: top-title
color: sky
align: l
---

:: title ::

# Key features

:: content ::

<StickyNote v-click color="amber-light" width="125px" title="Agent-built" v-drag="[55,125,125,125,-3]">

Plans, code, tests, CI and reviews: all by AI agents.

</StickyNote>

<StickyNote v-click color="sky-light" width="125px" title="Native DLL" v-drag="[247,130,125,125,2]">

REST/HTTP for CAPL via a DLL loaded by CANoe.

</StickyNote>

<StickyNote v-click color="pink-light" width="125px" title="Sync" v-drag="[429,127,125,125,-1]">

Blocking calls in Measurement Setup and test nodes.

</StickyNote>

<StickyNote v-click color="rose-light" width="125px" title="Async" v-drag="[611,132,125,125,3]">

Dispatch, poll, read, discard where blocking is not allowed.

</StickyNote>

<StickyNote v-click color="emerald-light" width="125px" title="JSON" v-drag="[803,129,125,125,1]">

Flattening and typed JSON path accessors.

</StickyNote>

<StickyNote v-click color="violet-light" width="125px" title="restLib" v-drag="[150,316,125,125,-2]">

A CAPL function library with usage examples.

</StickyNote>

<StickyNote v-click color="orange-light" width="125px" title="Tested" v-drag="[335,321,125,125,3]">

GoogleTest unit tests, run outside CANoe.

</StickyNote>

<StickyNote v-click color="cyan-light" width="125px" title="x86 + x64" v-drag="[520,318,125,125,-3]">

Both builds, chosen to match CANoe's bitness.

</StickyNote>

<StickyNote v-click color="fuchsia-light" width="125px" title="Releases" v-drag="[705,320,125,125,1]">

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
