---
layout: section
color: sky
---

# Test system

CANoe, Vector hardware and test sequences

---
layout: top-title-two-cols
color: sky
---

:: title ::

# Hardware and test framework

:: left ::

<div class="flex flex-col items-center">
  <img src="/img/vn5620a_direct-access.png" alt="VN5620A direct access" class="h-80 w-full object-contain" />
  <div class="mt-3 text-center font-bold">Vector Original Hardware</div>
</div>

:: right ::

<div class="flex flex-col items-center">
  <img src="/img/canoe_configuration.jpg" alt="CANoe configuration" class="h-80 w-full object-contain" />
  <div class="mt-3 text-center font-bold">Test Framework configuration</div>
</div>

<!-- CAPL node using the library -->

<SourceNote>

[CANoe VAG Testpackage - https://cdn.vector.com/cms/content/products/canoe_tp_vag/CANoe_VAG_Testpackage_FactSheet_EN.pdf](https://cdn.vector.com/cms/content/products/canoe_tp_vag/CANoe_VAG_Testpackage_FactSheet_EN.pdf)

[CANoe test setup with a VN5620A interface - https://www.vector.com/vn5620a]

</SourceNote>

---
layout: top-title
color: sky
align: l
---

:: title ::

# Test Sequence: XML test module

:: content ::

<<< @/snippets/window-lift.xml xml {all|1-3|4-19|20-25|21-23}{lines:true}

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

<<< @/snippets/window-lift.can c {all|1-10|12|19-24|26-27|28-32}{lines:true}

:: right ::

<div class="text-sm mt-2 leading-snug">

The CAPL file loads the DLL and the restLib functions.

The XML calls this test case by its name and gives it the expected version, `2.1.0`.

</div>

<style>
:deep(.slidev-code-wrapper) { overflow: visible !important; }
:deep(.slidev-code) { font-size: 10px !important; line-height: 1.25 !important; }
</style>

---
layout: top-title
color: sky
align: l
---

:: title ::

# Test Execution GUI

:: content ::

<img src="/img/canoe_test_setup_run.jpg" alt="Test Setup run" class="max-h-104 mx-auto" />


<SourceNote>

[CANoe VAG Testpackage - https://cdn.vector.com/cms/content/products/canoe_tp_vag/CANoe_VAG_Testpackage_FactSheet_EN.pdf](https://cdn.vector.com/cms/content/products/canoe_tp_vag/CANoe_VAG_Testpackage_FactSheet_EN.pdf)

</SourceNote>
