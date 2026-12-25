---
theme: neversink
title: restifycapl
info: |
  REST/HTTP for CAPL in CANoe: a native DLL.
mdc: true
layout: cover
color: navy
---

<div class="grid grid-cols-[1.1fr_1fr] gap-10 items-center">
<div>

<div class="text-sm tracking-widest uppercase opacity-70">Vector CANoe · CAPL · Claude Code</div>

# restifycapl

<div class="text-xl leading-snug opacity-90">
REST/HTTP and JSON for CAPL scripts,<br/>in a native Windows DLL
</div>

<div class="flex flex-wrap gap-2 mt-8 text-xs">
  <span class="chip">Sync + async</span>
  <span class="chip">JSON</span>
  <span class="chip">x86 + x64</span>
  <span class="chip">Built by AI agents</span>

</div>

</div>
<div class="code-card">

```c
char url[64] = "https://api.example.com/status";
char noHeaders[1] = "";
char body[4096];
long status, httpStatusCode;
dword responseBodyLength;
status = restLibGetSync(url, noHeaders, body, httpStatusCode, responseBodyLength);
```

</div>
</div>

<style>
.chip {
  padding: 0.25rem 0.75rem;
  border: 1px solid rgba(255, 255, 255, 0.45);
  border-radius: 9999px;
  letter-spacing: 0.03em;
}
.code-card {
  transform: rotate(-1.5deg);
  box-shadow: 0 20px 40px rgba(0, 0, 0, 0.35);
  border-radius: 8px;
}
.code-card :deep(.slidev-code) { font-size: 12px !important; line-height: 1.5 !important; }
</style>

---
layout: top-title-two-cols
color: sky
columns: is-6-6
align: c-cm-cm
---

:: title ::

# Slides and source

:: left ::

<QRCode value="https://can-tools.github.io/restifycapl/" :size="200" render-as="svg" class="mx-auto" />

**Slides**

<a href="https://can-tools.github.io/restifycapl/">can-tools.github.io/restifycapl</a>

:: right ::

<QRCode value="https://github.com/can-tools/restifycapl" :size="200" render-as="svg" class="mx-auto" />

**Source code**

<a href="https://github.com/can-tools/restifycapl">github.com/can-tools/restifycapl</a>

---
src: ./pages/01-vector-setup.md
---

---
src: ./pages/02-diagram.md
---

---
src: ./pages/03-restifycapl.md
---

---
src: ./pages/04-development-effort.md
---

---
src: ./pages/05-end.md
---
