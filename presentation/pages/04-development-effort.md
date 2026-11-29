---
layout: section
color: sky
---

# Development effort

Time spent per stage and per topic, 16 Sep–2 Nov 2026

---
layout: top-title
color: sky
align: l
---

:: title ::

# Development effort per stage

:: content ::

<div class="text-xs">

| Stage | Scope | Dates (2026) | Days | Commits | Hours |
|---|---|---|---:|---:|---|
| 1 | Agents and skills setup | 16–17 Sep | 1.7 | 11 | <span class="effort-bar" style="width:42px;background:#db2777"></span> 8.4 |
| 2–6 | Environment, skeleton, hello DLL, CI baseline | 17–18 Sep | 1.3 | 6 | <span class="effort-bar" style="width:18px;background:#2563eb"></span> 3.6 |
| 7 | Workflow, auto-PR, branch rules | 20–22 Sep | 2.5 | 24 | <span class="effort-bar" style="width:48px;background:#16a34a"></span> 9.5 |
| 8 | Core pure logic | 22 Sep | 0.5 | 12 | <span class="effort-bar" style="width:15px;background:#2563eb"></span> 3.0 |
| 9 | HTTP sync logic | 23–26 Sep | 2.0 | 19 | <span class="effort-bar" style="width:50px;background:#2563eb"></span> 9.9 |
| 10 | Sync CAPL exports | 27 Sep | 1.0 | 11 | <span class="effort-bar" style="width:32px;background:#2563eb"></span> 6.5 |
| 11 | Async CAPL exports | 28–30 Sep | 3.0 | 32 | <span class="effort-bar" style="width:47px;background:#2563eb"></span> 9.4 |
| 12 | JSON flatten | 1–6 Oct | 3.5 | 48 | <span class="effort-bar" style="width:58px;background:#2563eb"></span> 11.6 |
| 13 | JSON accessors | 6–7 Oct | 1.0 | 5 | <span class="effort-bar" style="width:20px;background:#2563eb"></span> 3.9 |
| 14 | Release pipeline, v0.1.0 | 7–12 Oct | 3.0 | 40 | <span class="effort-bar" style="width:86px;background:#16a34a"></span> 17.1 |
| CI plan | Current and optimized CI flow, plan (in Antigravity) | 11–12 Oct | 1.5 | 2 | <span class="effort-bar" style="width:48px;background:#16a34a"></span> 9.6 |
| CI 0–5a | CHANGELOG parser, actionlint | 13–15 Oct | 2.8 | 10 | <span class="effort-bar" style="width:25px;background:#16a34a"></span> 5.0 |
| CI 6a–6c | Generated CHANGELOG, release PR bot | 15–21 Oct | 5.2 | 33 | <span class="effort-bar" style="width:64px;background:#16a34a"></span> 12.8 |
| CI 6d–7 | Tagging bot, v0.1.1, CI flow doc | 28 Oct–2 Nov | 6.0 | 75 | <span class="effort-bar" style="width:133px;background:#16a34a"></span> 26.6 |

</div>

<div class="text-xs mt-3 opacity-80">

<span class="effort-bar" style="width:10px;background:#2563eb"></span>DLL · <span class="effort-bar" style="width:10px;background:#16a34a"></span>CI and release · <span class="effort-bar" style="width:10px;background:#db2777"></span>Agent tooling setup · total ≈ 137 h over 35 days with work, 328 commits. A day shared by two stages is split between them by hours.

</div>

<style>
td, th { padding-top: 2px; padding-bottom: 2px; }
.effort-bar { display: inline-block; height: 8px; border-radius: 2px; vertical-align: middle; margin-right: 4px; }
.stack-bar { display: inline-flex; height: 8px; border-radius: 2px; overflow: hidden; vertical-align: middle; margin-right: 4px; }
.stack-bar span { display: block; height: 100%; }
</style>

---
layout: top-title
color: sky
align: l
---

:: title ::

# Development effort per topic

:: content ::

<div class="effort-topics text-sm w-4/5">

| Topic | Days | Commits | Hours | Share |
|---|---:|---:|---:|---|
| DLL | 9.4 | 111 | 40.6 | <span class="share-bar" style="width:180px;background:#2563eb"></span> 30% |
| CI and release | 10.7 | 119 | 40.0 | <span class="share-bar" style="width:174px;background:#16a34a"></span> 29% |
| Concept, planning | 8.3 | 59 | 25.2 | <span class="share-bar" style="width:108px;background:#8b5cf6"></span> 18% |
| Work with Antigravity | 1.7 | 3 | 14.8 | <span class="share-bar" style="width:66px;background:#f59e0b"></span> 11% |
| Agent tooling setup | 3.6 | 29 | 13.4 | <span class="share-bar" style="width:60px;background:#db2777"></span> 10% |
| CAPL framework | 1.3 | 7 | 2.9 | <span class="share-bar" style="width:12px;background:#0891b2"></span> 2% |
| **Total** | **35** | **328** | **136.9** | |

</div>

<style>
.effort-topics table { width: 100%; }
.effort-topics td, .effort-topics th { padding: 5px 10px; }
.effort-topics th { font-weight: 600; opacity: 0.7; }
.share-bar { display: inline-block; height: 10px; border-radius: 2px; vertical-align: middle; margin-right: 6px; }
</style>

---
layout: top-title
color: sky
align: l
---

:: title ::

# What was achieved

:: content ::

<StickyNote v-click color="emerald-light" width="140px" title="Agent-built ✓" v-drag="[25,105,140,140,-2]">

Plans, code, tests, CI and docs by agents; merges stay human.

</StickyNote>

<StickyNote v-click color="emerald-light" width="140px" title="Sync ✓" v-drag="[180,107,140,140,2]">

Blocking GET, POST, PUT, PATCH and DELETE.

</StickyNote>

<StickyNote v-click color="emerald-light" width="140px" title="Async ✓" v-drag="[335,109,140,140,-1]">

Dispatch, poll, await, read and discard responses.

</StickyNote>

<StickyNote v-click color="emerald-light" width="140px" title="JSON ✓" v-drag="[490,105,140,140,3]">

Parse, flatten, typed path reads: long, double, bool.

</StickyNote>

<StickyNote v-click color="emerald-light" width="140px" title="Tested ✓" v-drag="[645,107,140,140,1]">

Unit tests pass on x86 and x64 in CI, outside CANoe.

</StickyNote>

<StickyNote v-click color="emerald-light" width="140px" title="Releases ✓" v-drag="[800,109,140,140,-3]">

Git tag starts CI: both DLLs built, CHANGELOG generated.

</StickyNote>

<StickyNote v-click color="emerald-light" width="140px" title="Handoff ✓" v-drag="[100,300,140,140,2]">

Work passed between sessions and assistants; /clear cuts token use and context rot.

</StickyNote>

<StickyNote v-click color="emerald-light" width="140px" title="CANoe compile ✓" v-drag="[255,302,140,140,-2]">

CAPL compiler in CANoe accepts the library; all functions recognized.

</StickyNote>

<StickyNote v-click color="amber-light" width="140px" title="restLib ◐" v-drag="[410,304,140,140,1]">

Every DLL function has an easier CAPL version; usage examples still missing.

</StickyNote>

<StickyNote v-click color="emerald-light" width="140px" title="x86 + x64 ✓" v-drag="[565,300,140,140,-3]">

Both built and tested in CI.

</StickyNote>

<StickyNote v-click color="rose-light" width="140px" title="Runtime use ✗" v-drag="[720,302,140,140,2]">

No CANoe license, so the library has never run in a measurement.

</StickyNote>

---
layout: top-title
color: sky
align: l
---

:: title ::

# Lessons learned

:: content ::

<StickyNote v-click color="amber-light" width="180px" title="Cost" v-drag="[110,105,180,180,-2]">

CI, planning and agent tooling took two thirds of the time; the DLL code one third.

</StickyNote>

<StickyNote v-click color="violet-light" width="180px" title="Right place for rules" v-drag="[410,95,180,180,-1]">

The comment-discipline rule, kept only in plan.md, was never applied; rules belong in agents and skills.

</StickyNote>

<StickyNote v-click color="orange-light" width="180px" title="Bad plan, bad code" v-drag="[710,110,180,180,3]">

A plan said to copy an error-to-status-code table into a header; the agent did, breaking the comment-discipline rule.

</StickyNote>

<StickyNote v-click color="cyan-light" width="180px" title="Records drift" v-drag="[260,320,180,180,1]">

Work was done but the plan was updated later; the next agent read the stale plan and reused a task ID.

</StickyNote>

<StickyNote v-click color="fuchsia-light" width="180px" title="Tool switch" v-drag="[560,310,180,180,2]">

Antigravity and back cost about 15 h; the CI flow was written twice.

</StickyNote>
