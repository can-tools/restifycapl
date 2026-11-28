# Development effort

An estimate of the time spent on restifycapl from the first commit (16 Sep 2026) to release v0.1.1 and the Node 24 closeout (2 Nov 2026). It is derived from commit timestamps, not from tracked working time.

## Method

- Commits are taken from `main` up to `33acd51` (Stages 1–6, committed directly) and from the head branches of all 48 pull requests (`refs/pull/*/head`), because squash merges keep only one commit per PR on `main`. Merge commits and duplicates across PRs are dropped: 328 commits in total.
- Commits less than 2 hours apart form one session. A session lasts from its first to its last commit, plus 30 minutes for the work before the first commit: 68 sessions in total.
- The time of a session is shared equally among its commits. Each commit counts towards the topic with the most changed files in it, so hours add up to the total.
- Columns: **Dates** is the first and last day with a commit, **Days** the number of days with at least one commit, **Sessions** the sessions with at least one commit of that row, **Commits** the commits assigned to that row, **Hours** the estimated active time.
- The result is a lower bound. Planning and discussions that ended without a commit, manual checks in CANoe and repository settings on GitHub are not counted.

## By stage

This table uses the same sessions as the topic tables, including the 14.8 hours measured in Antigravity, so all three tables add up to the same total. Each commit belongs to the stage of the pull request it came from; Stages 1–6 were committed directly to `main`.

| Stage | Scope | Dates (2026) | Days | Sessions | Commits | Hours |
|---|---|---|---|---|---|---|
| 1 | Agents and skills setup | 16–17 Sep | 1.7 | 3.6 | 11 | 8.4 |
| 2–6 | Environment, skeleton, hello DLL, CI baseline | 17–18 Sep | 1.3 | 3.4 | 6 | 3.6 |
| 7 | Workflow, auto-PR, branch rules | 20–22 Sep | 2.5 | 5.0 | 24 | 9.5 |
| 8 | Core pure logic | 22 Sep | 0.5 | 1.0 | 12 | 3.0 |
| 9 | HTTP sync logic | 23–26 Sep | 2.0 | 3.0 | 19 | 9.9 |
| 10 | Sync CAPL exports | 27 Sep | 1.0 | 2.0 | 11 | 6.5 |
| 11 | Async CAPL exports | 28–30 Sep | 3.0 | 3.0 | 32 | 9.4 |
| 12 | JSON flatten | 1–6 Oct | 3.5 | 8.0 | 48 | 11.6 |
| 13 | JSON accessors | 6–7 Oct | 1.0 | 2.5 | 5 | 3.9 |
| 14 | Release pipeline, v0.1.0 | 7–12 Oct | 3.0 | 5.5 | 40 | 17.1 |
| CI plan | Current and optimized CI flow, optimization plan | 11–12 Oct | 1.5 | 4.0 | 2 | 9.6 |
| CI 0–5a | CHANGELOG parser, actionlint | 13–15 Oct | 2.8 | 6.8 | 10 | 5.0 |
| CI 6a–6c | Generated CHANGELOG, release PR bot | 15–21 Oct | 5.2 | 8.2 | 33 | 12.8 |
| CI 6d–7 | Tagging bot, v0.1.1, CI flow document | 28 Oct–2 Nov | 6.0 | 14.0 | 75 | 26.6 |
| **Total** | | 16 Sep–2 Nov | **35** | **70** | **328** | **136.9** |

- Stage 14 includes 5.7 hours of Antigravity (sessions 1 and 2 on 9 Oct: the Antigravity trial and the v0.1.0 closeout).
- CI plan includes 9.1 hours of Antigravity (sessions 3 to 5 on 11 Oct) and the plan rewrite of 12 Oct. It was committed on the Stage 14 branch (PR #17), but it is the start of the CI optimization, so it is a row of its own.
- Stages 1–6 were committed directly to `main`; they are split at the commit that marked Stage 1 complete (`76d5161`, 17 Sep, 20:01).
- **Days** add up to 35: a day on which two stages were worked on is split between them in proportion to their hours that day. Six days are shared: 17 Sep (Stage 1 0.73, Stages 2–6 0.27), 22 Sep (7: 0.48, 8: 0.52), 6 Oct (12 and 13: 0.5 each), 7 Oct (13 and 14: 0.5 each), 12 Oct (14 and CI plan: 0.5 each) and 15 Oct (CI 0–5a 0.83, CI 6a–6c 0.17).
- **Sessions** add up to 70 the same way: a session with commits of two stages is split between them in proportion to their hours in it. Three sessions are shared: 17 Sep from 17:29 (Stage 1 0.62, Stages 2–6 0.38), 7 Oct from 17:56 (13 and 14: 0.5 each) and 15 Oct from 21:39 (CI 0–5a 0.8, CI 6a–6c 0.2). The five Antigravity sessions belong to one stage each.
- An earlier version of this table counted each PR branch on its own, including merge commits and the commits shared by PRs #15 and #17: 333 commits and about 126 hours, without Antigravity.

## By topic

Topics are assigned by the paths a commit changes:

| Topic | Paths |
|---|---|
| Concept and planning | `docs/work/`, `docs/planning/`, `docs/vector-capl-dll-docs/` |
| Claude Code setup | `.claude/` (agents, skills, settings), `CLAUDE.md` |
| DLL | `src/`, `tests/`, `include/`, `lib/`, `scripts/` (except `scripts/ci/`), `Makefile`, `vcpkg.json`, technical documents in `docs/` |
| CAPL framework | `capl/`, `examples/`, `docs/capl-framework.md` |
| CI and release | `.github/`, `scripts/ci/`, `CHANGELOG.md`, `docs/ci-*.md`, `docs/release-process.md` |
| README changes | `README.md`, `LICENSE`: counted with the work each change documented (see "Where the README time went" below) |

| Topic | Dates (2026) | Days | Sessions | Commits | Commits touching | Hours | Share |
|---|---|---|---|---|---|---|---|
| CI and release | 20 Sep–2 Nov | 12.3 | 26.0 | 122 | 143 | 41.5 | 34% |
| DLL | 16 Sep–28 Oct | 9.4 | 19.9 | 111 | 123 | 40.6 | 33% |
| Concept and planning | 17 Sep–2 Nov | 8.4 | 15.0 | 59 | 76 | 25.2 | 20% |
| Claude Code setup | 16 Sep–28 Oct | 3.6 | 5.1 | 29 | 44 | 13.4 | 11% |
| CAPL framework | 2 Oct–28 Oct | 1.3 | 2.0 | 7 | 12 | 2.9 | 2% |
| **Total** | 16 Sep–2 Nov | 35 | 68 | 328 | | 123.5 | 100% |

**Days** and **Sessions** add up to the total row: a day or a session spent on several topics is split between them in proportion to their hours in it. **Commits touching** counts every commit that changes at least one file of the topic, so a commit can appear in several rows; a README change counts for the topic it was moved to. Hours are rounded, so the rows add up to 123.6.

The answers to the four questions:

- **Concept:** about 25 hours of planning and research. With the Claude Code setup (agents, skills, permission rules) it is about 39 hours, 31% of the total.
- **DLL:** about 41 hours, 33%.
- **CAPL framework:** about 3 hours, 2%. The `restLib` wrappers were added in the same commits as the DLL exports from Stage 12 on, so most of that work is counted under DLL.
- **CI and release:** about 41 hours, 34%: 12 hours to v0.1.0 and about 29 hours in the CI rework that followed (see below).

## By topic, including Antigravity

The topic table above counts only git, where the Antigravity period (9–11 Oct) shows as three short sessions. The two tables below use the 14.8 hours measured in Antigravity instead (see "Antigravity period" below), and they have no README topic: each README change is counted with the work it documented (see "Where the README time went"). Both tables add up to the same total: about 137 hours over 35 days with commits or Antigravity sessions.

### Table 1: by topic, Antigravity work included in the topics

| Topic | Dates (2026) | Days | Sessions | Commits | Hours | Share |
|---|---|---|---|---|---|---|
| CI and release | 20 Sep–2 Nov | 11.8 | 25.2 | 122 | 49.3 | 36% |
| DLL | 16 Sep–28 Oct | 9.4 | 19.9 | 111 | 40.6 | 30% |
| Concept and planning | 17 Sep–2 Nov | 8.8 | 17.5 | 59 | 29.2 | 21% |
| Agent tooling setup | 16 Sep–28 Oct | 3.7 | 5.4 | 29 | 14.9 | 11% |
| CAPL framework | 2 Oct–28 Oct | 1.3 | 2.0 | 7 | 2.9 | 2% |
| **Total** | 16 Sep–2 Nov | **35** | **70** | **328** | **136.9** | 100% |

Agent tooling setup is the Claude Code setup (agents, skills, settings, `CLAUDE.md`) plus the first Antigravity trial on 9 Oct. Days and sessions spent on several topics are split between them in proportion to their hours, so they add up to the total row.

### Table 2: by topic, Antigravity as a topic of its own

The 14.8 hours of work with Antigravity are one topic and are subtracted from the topics of Table 1: 9.3 h from CI and release, 4.0 h from concept and planning and 1.5 h from agent tooling setup.

| Topic | Dates (2026) | Days | Sessions | Commits | Hours | Share |
|---|---|---|---|---|---|---|
| DLL | 16 Sep–28 Oct | 9.4 | 19.9 | 111 | 40.6 | 30% |
| CI and release | 20 Sep–2 Nov | 10.7 | 23.0 | 119 | 40.0 | 29% |
| Concept and planning | 17 Sep–2 Nov | 8.3 | 15.0 | 59 | 25.2 | 18% |
| Work with Antigravity | 9–11 Oct | 1.7 | 5.0 | 3 | 14.8 | 11% |
| Agent tooling setup | 16 Sep–28 Oct | 3.6 | 5.1 | 29 | 13.4 | 10% |
| CAPL framework | 2 Oct–28 Oct | 1.3 | 2.0 | 7 | 2.9 | 2% |
| **Total** | 16 Sep–2 Nov | **35** | **70** | **328** | **136.9** | 100% |

Work with Antigravity covers 25 conversations (4 main conversations and 21 subagent runs, 1,724 steps) and three commits: `eb9a58a` (CHANGELOG cut for v0.1.0), `55bc0f2` (README and roadmap for v0.1.0) and `8097bb7` (current and optimized CI flow, first optimization plan). The plan rewrite `87845fc` on 12 Oct was made outside the Antigravity agent and stays in concept and planning.

### How the 14.8 Antigravity hours are split in Table 1

This split is an assumption: the conversation history records when each agent ran, not what the time was spent on.

- Session 1 (4.5 h): the trial conversation before the first agent run is agent tooling setup (1.5 h); the rest, with `build-pipeline-engineer`, is CI and release (3.0 h).
- Session 2 (1.25 h): v0.1.0 closeout: CHANGELOG cut and README with `docs-writer` (CI and release, 1.0 h), plan update with `plan-writer` (concept and planning, 0.25 h).
- Sessions 3 and 4 (1.5 h): `planner` and `plan-writer` only: concept and planning.
- Session 5 (7.65 h): split by the lines it produced: 494 lines of CI flow documents (CI, 5.3 h) and 216 lines of optimization plan (concept and planning, 2.3 h).

### Where the README time went

The README was kept in step with each stage, so its time is counted with the change it documented. Commits split half and half count once, under the first topic, in the Commits column.

| Commit | README change | Hours | Counted under |
|---|---|---|---|
| `4476a73` | Build and usage from CAPL | 0.33 | DLL |
| `e88a26c` | Rewrite under the `readme-writer` and `project-docs` rules | 0.21 | DLL |
| `25f2f6f` | JSON operations, CAPL framework, stored build environment | 0.54 | DLL and CAPL framework, half each |
| `1b977f4` | Setup script as one command | 0.54 | DLL |
| `1278e0f` | `restifyJsonNormalize`, apostrophe JSON notation, CANoe compile status | 0.20 | DLL |
| `91204b7` | Forms A and B and the verification status | 0.20 | CAPL framework |
| `9758c04` | Stage 13 README and master plan fold-in | 0.52 | DLL and concept and planning, half each |
| `375b521` | Line-ending guard (Stage 14) | 0.24 | CI and release |
| `55bc0f2` | v0.1.0 README and roadmap, in Antigravity | 0.60 | CI and release |
| `1009a05` | CHANGELOG sections no longer called tag-linked | 0.23 | CI and release |
| `c0f28bb` | Hand-written version and stage number removed | 0.23 | CI and release |

In total: DLL +1.8 h, CI and release +1.3 h, CAPL framework +0.5 h, concept and planning +0.3 h.

In total, **CI and release** took about 49 hours, the **DLL** about 41 hours, the **concept** about 29 hours (44 hours with the agent tooling setup) and the **CAPL framework** about 3 hours. Of the 137 hours, 14.8 were done with Antigravity.

## By period

| Period | Dates (2026) | Days | Sessions | Commits | Hours |
|---|---|---|---|---|---|
| Concept to v0.1.0 | 16 Sep–9 Oct | 19 | 36 | 207 | 77.6 |
| Antigravity: CI optimization plan | 10–12 Oct | 2 | 3 | 3 | 1.5 (12–15 measured in Antigravity, 9–11 Oct; see below) |
| CI rework to v0.1.1 | 13 Oct–2 Nov | 14 | 29 | 118 | 44.5 |

Inside the CI rework period, the time splits by topic as follows:

| Topic | Commits | Hours |
|---|---|---|
| CI and release | 85 | 29.0 |
| Concept and planning | 19 | 8.9 |
| DLL | 9 | 4.4 |
| Claude Code setup | 4 | 2.0 |
| CAPL framework | 1 | 0.2 |

### Assistant used

298 of the 328 commits carry the `Co-Authored-By: Claude` trailer (106.9 hours); 30 commits have no trailer (16.6 hours). ### Antigravity period

Between Stage 14 and the CI rework, the work moved from Claude to Antigravity and back:

| Point | When | Commit |
|---|---|---|
| Last commit with Claude before the switch | 9 Oct, 11:44 | `d7ca5c6`, Stage 14 plan fold-in |
| Release closeout, no trailer | 9 Oct, 19:16 and 21:41 | `eb9a58a` CHANGELOG cut for v0.1.0, `55bc0f2` README and roadmap |
| Antigravity: current and optimized CI flow | 11 Oct, 16:13 | `8097bb7`: `docs/ci-flow.md` (301 lines), `docs/ci-optimized-flow.md` (193 lines), first optimization plan (216 lines) |
| Antigravity: optimization plan rewritten | 12 Oct, 18:21 | `87845fc`: plan rewritten (103 lines added, 216 removed) |
| First commit with Claude again | 12 Oct, 21:20 | `a241a7c`, auto-PR checklist fix |

The Antigravity work began with the CI flow: describing how it worked at that point and how an optimized flow should look. It produced about 900 lines of flow documents and plan in two commits. The commit-based method counts it as only about 1.5 hours, because two commits on different days make two short sessions.

#### Measured from the Antigravity conversation history

Antigravity keeps its local conversation history (`~/.gemini/antigravity/conversation_summaries.db`). For restifycapl it holds 25 conversations from 9 Oct, 14:47 to 11 Oct, 21:19 (local time): 4 main conversations and 21 subagent runs, 1,724 steps in total. The subagents are the project's own agents from `.claude/agents/`: `planner`, `plan-writer`, `build-pipeline-engineer`, `docs-writer`, `code-reviewer` and `test-engineer`.

| Session | Time (local) | Length | Work |
|---|---|---|---|
| 1 | 9 Oct, 14:47–18:45 | 4.0 h | Trying Antigravity on the Claude project, then the main conversation with `build-pipeline-engineer` |
| 2 | 9 Oct, 21:23–22:08 | 0.75 h | `docs-writer` and `plan-writer`: v0.1.0 release closeout (`eb9a58a` CHANGELOG cut, `55bc0f2` README and roadmap), handoff to a new conversation |
| 3 | 11 Oct, 00:19–00:41 | 0.4 h | `planner` and `plan-writer` |
| 4 | 11 Oct, 11:44–11:50 | 0.1 h | `planner` and `plan-writer` |
| 5 | 11 Oct, 14:10–21:19 | 7.2 h | `planner`, `plan-writer`, `build-pipeline-engineer` (167 steps), `code-reviewer`, `test-engineer`: current and optimized CI flow, optimization plan (`8097bb7`) |
| **Total** | 9–11 Oct | **12.3 h** | 14.8 h with the same 30-minute allowance per session as the commit-based method; lengths in the rows are rounded, the total is summed from exact times |

The same 2-hour gap rule is used to form sessions, but from the start and end times of each conversation and subagent run, not from commits. So the Antigravity period starts on 9 Oct in the afternoon, earlier than the commits without a Claude trailer suggest, and the two release-closeout commits from that evening belong to it. The main conversation of 9–11 Oct (750 steps) records no activity in the daytime of 10 Oct. The plan rewrite of 12 Oct (`87845fc`) has no matching conversation; it was made outside the Antigravity agent.

In total, the work with Antigravity took about **12–15 hours over 3 days (9–11 Oct)**, plus the plan rewrite on 12 Oct. Git alone shows about 2 hours of it: 0.5 h for the two closeout commits on 9 Oct and 1.5 h for 10–12 Oct.

The CI rework from 13 Oct on implements the plan written in Antigravity, now with Claude again: the first commits after the return (`docs/ci-flow-target-state`, 14–15 Oct) rewrote the same flow documents and replaced the plan with the zero-touch release plan. One later commit without a trailer, `fd174aa` on 15 Oct, added the Conventional Commits, Keep a Changelog and SemVer reference texts under `docs/recommendations/`.
