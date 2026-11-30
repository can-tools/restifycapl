---
layout: section
color: sky
---

# Test system

Vector hardware, CANoe test sequences in XML and CAPL, and test execution

---
layout: top-title-two-cols
color: sky
---

:: title ::

# Hardware and test framework

:: left ::

<div class="hw-card">
  <div class="hw-head"><span class="hw-icon"><carbon-chip /></span>Vector original hardware</div>
  <div class="hw-img"><img src="/img/vn5620a_direct-access.png" alt="VN5620A direct access" /></div>
  <div class="hw-text">The VN5620A interface connects CANoe on the PC to the vehicle networks</div>
</div>

:: right ::

<div class="hw-card">
  <div class="hw-head"><span class="hw-icon"><carbon-settings /></span>Test framework configuration</div>
  <div class="hw-img"><img src="/img/canoe_configuration.jpg" alt="CANoe configuration" /></div>
  <div class="hw-text"><b>CANoe</b> (CAN open environment) is Vector's tool for developing, simulating and testing ECUs and vehicle networks. It turns test descriptions and the CAN database into a configuration it runs, then writes a test report</div>
</div>

<style>
.hw-card { display: flex; flex-direction: column; height: 100%; border: 1px solid #bae6fd; border-radius: 10px; background: #f0f9ff; overflow: hidden; }
.hw-head { display: flex; align-items: center; gap: 0.5rem; padding: 0.5rem 0.8rem; font-weight: 700; font-size: 0.95rem; color: #0369a1; border-bottom: 1px solid #bae6fd; }
.hw-icon { width: 1.7rem; height: 1.7rem; border-radius: 9999px; background: #0ea5e9; color: white; display: flex; align-items: center; justify-content: center; font-size: 0.95rem; }
.hw-img { background: white; height: 17.5rem; display: flex; align-items: center; justify-content: center; padding: 0.6rem; }
.hw-img img { max-height: 100%; max-width: 100%; object-fit: contain; }
.hw-text { padding: 0.5rem 0.8rem; font-size: 0.75rem; line-height: 1.35; min-height: 5.1rem; }
</style>

<!-- CAPL node using the library -->

<SourceNote>

[CANoe VAG Testpackage - https://cdn.vector.com/cms/content/products/canoe_tp_vag/CANoe_VAG_Testpackage_FactSheet_EN.pdf](https://cdn.vector.com/cms/content/products/canoe_tp_vag/CANoe_VAG_Testpackage_FactSheet_EN.pdf)

[CANoe test setup with a VN5620A interface - https://www.vector.com/vn5620a](https://www.vector.com/vn5620a)

</SourceNote>

---
layout: top-title
color: sky
align: l
---

:: title ::

# Test Sequence: XML test module

:: content ::

<<< @/snippets/window-lift.xml xml {all|14-19|20-24}{lines:true}

<style>
:deep(.slidev-code-wrapper) { overflow: visible !important; }
:deep(.slidev-code) { font-size: 11px !important; line-height: 1.3 !important;  }
</style>

<SourceNote>

[Testing with CANoe  - https://robertscaplblog.wordpress.com/wp-content/uploads/2016/02/an-ind-1-002_testing_with_canoe.pdf](https://robertscaplblog.wordpress.com/wp-content/uploads/2016/02/an-ind-1-002_testing_with_canoe.pdf)

</SourceNote>

---
layout: top-title-two-cols
color: sky
columns: is-8-4
align: l-lt-lt
---

:: title ::

# Test Sequence: CAPL test case

:: left ::

<<< @/snippets/window-lift.can c {all|1-10|12|19|26-27|28-31}{lines:true}

:: right ::

<div class="text-sm mt-2 leading-snug">

**CAPL** (Communication Access Programming Language) is Vector's C-like scripting language for CANoe and CANalyzer.

The CAPL file loads the DLL and the restLib functions.

The XML calls this test case by its name and gives it the expected version, `2.1.0`.

</div>

<style>
:deep(.slidev-code-wrapper) { overflow: visible !important; }
:deep(.slidev-code) { font-size: 10px !important; line-height: 1.25 !important; }
</style>

---
layout: top-title-two-cols
color: sky
columns: is-9-3
align: l-lt-lt
---

:: title ::

# Test Execution GUI

:: left ::

<div class="gui-shot"><img src="/img/canoe_test_setup_run.jpg" alt="Test Setup run" /></div>

:: right ::

<div class="gui-list">
  <div class="gui-item">
    <div class="gui-icon"><carbon-list-checked /></div>
    <div><div class="gui-key">Test cases</div><div class="gui-text">Tree of test groups and test cases, with a verdict and run time for each</div></div>
  </div>
  <div class="gui-item">
    <div class="gui-icon"><carbon-play /></div>
    <div><div class="gui-key">Test setup</div><div class="gui-text">Test modules loaded in the configuration and their state while running</div></div>
  </div>
  <div class="gui-item">
    <div class="gui-icon"><carbon-data-table /></div>
    <div><div class="gui-key">Trace</div><div class="gui-text">Bus messages and test events with timestamps</div></div>
  </div>
  <div class="gui-item">
    <div class="gui-icon"><carbon-terminal /></div>
    <div><div class="gui-key">Write</div><div class="gui-text">System and CAPL output messages</div></div>
  </div>
</div>

<style>
.gui-shot { border: 1px solid #bae6fd; border-radius: 10px; background: white; padding: 0.3rem; box-shadow: 0 6px 18px rgba(3, 105, 161, 0.12); }
.gui-shot img { width: 100%; max-height: 25rem; object-fit: contain; }
.gui-list { display: flex; flex-direction: column; gap: 0.45rem; }
.gui-item { display: flex; gap: 0.45rem; align-items: flex-start; padding: 0.4rem 0.5rem; border-radius: 8px; background: #f0f9ff; border: 1px solid #bae6fd; }
.gui-icon { flex: none; width: 1.5rem; height: 1.5rem; border-radius: 9999px; background: #0ea5e9; color: white; display: flex; align-items: center; justify-content: center; font-size: 0.95rem; }
.gui-key { font-weight: 700; font-size: 0.85rem; color: #0369a1; line-height: 1.2; }
.gui-text { font-size: 0.66rem; line-height: 1.3; }
</style>


<SourceNote>

[CANoe VAG Testpackage - https://cdn.vector.com/cms/content/products/canoe_tp_vag/CANoe_VAG_Testpackage_FactSheet_EN.pdf](https://cdn.vector.com/cms/content/products/canoe_tp_vag/CANoe_VAG_Testpackage_FactSheet_EN.pdf)

</SourceNote>
