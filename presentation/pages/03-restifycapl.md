---
layout: section
color: sky
---

# restifycapl

Why I built it, key features, and the Claude Code setup behind it

---
layout: top-title
color: sky
align: l
---

:: title ::

# Why build the restifycapl DLL?

:: content ::

<div class="why-grid">
  <div class="why-item">
    <div class="why-icon"><carbon-api /></div>
    <div><div class="why-key">REST for CAPL</div><div class="why-text">To give CAPL scripts REST/HTTP access, which CAPL does not have built in</div></div>
  </div>
  <div class="why-item">
    <div class="why-icon"><carbon-book /></div>
    <div><div class="why-key">From zero</div><div class="why-text">To start from zero, based only on Vector's documentation, with AI agents doing the work</div></div>
  </div>
  <div class="why-item">
    <div class="why-icon"><carbon-bot /></div>
    <div><div class="why-key">Agent team</div><div class="why-text">To create a team of agents and work with them as they plan, write the code and tests, set up CI and review every change</div></div>
  </div>
  <div class="why-item">
    <div class="why-icon"><carbon-education /></div>
    <div><div class="why-key">Experience</div><div class="why-text">To gain hands-on experience of building a real application this way</div></div>
  </div>
  <div class="why-item">
    <div class="why-icon"><carbon-flow /></div>
    <div><div class="why-key">Zero-touch flow</div><div class="why-text">To set up a zero-touch flow: every new branch gets its own pull request, and releases are prepared automatically</div></div>
  </div>
  <div class="why-item">
    <div class="why-icon"><carbon-repeat /></div>
    <div><div class="why-key">Autonomous loop</div><div class="why-text">To prepare the ground for agents that work through tasks on their own, in an autonomous loop</div></div>
  </div>
  <div class="why-item">
    <div class="why-icon"><carbon-tool-kit /></div>
    <div><div class="why-key">For engineers</div><div class="why-text">To give other engineers a DLL and CAPL functions for testing and development</div></div>
  </div>
  <div class="why-item">
    <div class="why-icon"><carbon-logo-linkedin /></div>
    <div><div class="why-key">Share</div><div class="why-text">To share the results and lessons learned on LinkedIn</div></div>
  </div>
</div>

<style>
.why-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 0.9rem 1.2rem; margin-top: 0.6rem; }
.why-item { display: flex; gap: 0.75rem; align-items: flex-start; padding: 0.7rem 0.85rem; border-radius: 8px; background: #f0f9ff; border: 1px solid #bae6fd; }
.why-icon { flex: none; width: 2.1rem; height: 2.1rem; border-radius: 9999px; background: #0ea5e9; color: white; display: flex; align-items: center; justify-content: center; font-size: 1.1rem; }
.why-key { font-weight: 700; font-size: 0.95rem; color: #0369a1; line-height: 1.2; }
.why-text { font-size: 0.82rem; line-height: 1.35; }
</style>

---
layout: top-title
color: sky
align: l
---

:: title ::

# Key features

:: content ::

<StickyNote v-click color="amber-light" width="125px" title="Agent-built" v-drag="[40,120,125,125,-3]">

Plan to review by AI agents; a human only approves and merges.

</StickyNote>

<StickyNote v-click color="teal-light" width="125px" title="Orchestrator" v-drag="[195,126,125,125,2]">

A console chat runs the plan's tasks and delegates them to agents.

</StickyNote>

<StickyNote v-click color="sky-light" width="125px" title="Native DLL" v-drag="[350,122,125,125,-1]">

REST/HTTP for CAPL via a DLL loaded by CANoe.

</StickyNote>

<StickyNote v-click color="pink-light" width="125px" title="Sync" v-drag="[505,128,125,125,3]">

Blocking calls in Measurement Setup and test nodes.

</StickyNote>

<StickyNote v-click color="rose-light" width="125px" title="Async" v-drag="[660,124,125,125,1]">

Dispatch, poll, read, discard where blocking is not allowed.

</StickyNote>

<StickyNote v-click color="emerald-light" width="125px" title="JSON" v-drag="[815,121,125,125,-2]">

Flattening and typed JSON path accessors.

</StickyNote>

<StickyNote v-click color="violet-light" width="125px" title="restLib" v-drag="[115,312,125,125,-2]">

A CAPL function library with usage examples.

</StickyNote>

<StickyNote v-click color="orange-light" width="125px" title="Tested" v-drag="[270,318,125,125,3]">

GoogleTest unit tests, run outside CANoe.

</StickyNote>

<StickyNote v-click color="cyan-light" width="125px" title="x86 + x64" v-drag="[425,314,125,125,-3]">

Both builds, chosen to match CANoe's bitness.

</StickyNote>

<StickyNote v-click color="fuchsia-light" width="125px" title="Releases" v-drag="[580,320,125,125,1]">

<p style="font-size:0.8em;line-height:1.25">The branch name sets the version bump; a bot tags the release and CI builds the DLLs.</p>

</StickyNote>

<StickyNote v-click color="lime-light" width="125px" title="Handoff" v-drag="[735,316,125,125,2]">

A written handoff file, not lossy auto-compaction.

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
| `CLAUDE.md` | Project, in git | Instructions loaded into every session: tech stack, scope, build targets, directory layout, constraints, agent roles, relaying subagent output |
| `.claude/settings.json` | Project, in git | Shared permission rules (allow, deny): build tools and local git allowed. Enabled plugins (`handoff`) |
| `.claude/agents/*.md` | Project, in git | One file per agent: frontmatter `name`, `description`, `tools`, `model`, `skills`, then the agent's instructions |
| `.claude/skills/*/SKILL.md` | Project, in git | One folder per skill: frontmatter `name`, `description`, then the rules loaded on demand |
| Memory (`~/.claude/projects/.../memory/`) | Personal, outside the repo | Feedback and project decisions kept between sessions, indexed by `MEMORY.md` |

</div>

<div class="text-xs mt-3 opacity-80">

Deny rules win over allow rules. `CLAUDE.md` says what to do; `settings.json` enforces what may run.

</div>

<style>
td, th { padding-top: 3px; padding-bottom: 3px; }
td:first-child, th:first-child { white-space: nowrap; width: 1%; }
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

Defined in `.claude/agents/*.md`. The main session coordinates and delegates; `planner` never writes files, it hands the plan to `plan-writer`. Permission rules in `.claude/settings.json` allow build and local git commands and deny `git push` to `main`.

</div>

<style>
td:first-child, th:first-child { white-space: nowrap; width: 1%; }
</style>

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
| `capl-export-contract` | `CAPL_DLL_INFO_LIST4`, the table of functions exported to CAPL | planner, cpp-implementer, code-reviewer, docs-writer |
| `msvc-build-conventions` | MSVC build rules: static runtime in project and dependencies, identical x86 and x64 builds, how dependencies are added, version taken only from the Git tag, local builds vs CI | planner, cpp-implementer, test-engineer, build-pipeline-engineer, code-reviewer |
| `cpp-testing-conventions` | GoogleTest rules for logic tested outside CANoe | planner, test-engineer, code-reviewer |
| `project-docs` | Rules for three documents (`README.md`, `CHANGELOG.md`, `examples/*.can`) and comment discipline | all except plan-writer |
| `conventional-commits` | How a commit message should look; the changelog is generated from it | cpp-implementer, build-pipeline-engineer |
| `readme-writer` | General GitHub README structure, checklist and verification workflow | docs-writer |
| `save-plan` | Persisting a finished plan verbatim | plan-writer |
| `stage-branch` | Branch naming, create-and-push procedure and branch safety rules | build-pipeline-engineer |

</div>

<div class="text-xs mt-4 opacity-80">

Defined in `.claude/skills/<name>/SKILL.md`. Agents preload their skills from the `skills:` list in their frontmatter, so project rules are applied the same way in every session.

</div>

<style>
td, th { padding-top: 3px; padding-bottom: 3px; }
td:first-child, th:first-child { white-space: nowrap; width: 1%; }
</style>
