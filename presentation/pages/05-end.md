---
layout: cover
color: navy
---

<div class="grid grid-cols-[1.2fr_1fr] gap-10 items-center">
<div>

<div class="text-sm tracking-widest uppercase opacity-70">Thank you</div>

# Q&A

<div class="text-xl leading-snug opacity-90">
Questions, ideas, feedback
</div>

</div>
<div class="flex gap-6 justify-center">
  <div class="qr-card">
    <QRCode value="https://can-tools.github.io/restifycapl/" :size="130" render-as="svg" />
    <div class="mt-2 text-xs">Slides</div>
  </div>
  <div class="qr-card">
    <QRCode value="https://github.com/can-tools/restifycapl" :size="130" render-as="svg" />
    <div class="mt-2 text-xs">Source code</div>
  </div>
</div>
</div>

<style>
.qr-card {
  background: white;
  color: #1f2937;
  padding: 12px 12px 8px;
  border-radius: 8px;
  text-align: center;
  box-shadow: 0 20px 40px rgba(0, 0, 0, 0.35);
}
</style>
