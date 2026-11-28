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

<<< @/snippets/window-lift.xml xml {all|1-3|4-19|20-26}{lines:true}

<style>
:deep(.slidev-code-wrapper) { overflow: visible !important; }
:deep(.slidev-code) { font-size: 11px !important; line-height: 1.3 !important; }
</style>

<SourceNote>

[Testing with CANoe  - https://robertscaplblog.wordpress.com/wp-content/uploads/2016/02/an-ind-1-002_testing_with_canoe.pdf](https://robertscaplblog.wordpress.com/wp-content/uploads/2016/02/an-ind-1-002_testing_with_canoe.pdf)

</SourceNote>

---
layout: top-title
color: sky
align: l
---

:: title ::

# Test Sequence: CAPL test case

:: content ::

<<< @/snippets/tc-constraint.can c {lines:true}

<style>
:deep(.slidev-code-wrapper) { overflow: visible !important; }
:deep(.slidev-code) { font-size: 16px !important; line-height: 1.4 !important; }
</style>

<SourceNote>

[Testing with CANoe  - https://robertscaplblog.wordpress.com/wp-content/uploads/2016/02/an-ind-1-002_testing_with_canoe.pdf](https://robertscaplblog.wordpress.com/wp-content/uploads/2016/02/an-ind-1-002_testing_with_canoe.pdf)

</SourceNote>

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

<!-- ---
layout: top-title
color: sky
align: l
---

:: title ::

# Test environment details

:: content ::

<div class="grid grid-cols-2 gap-4 mt-2">
  <img src="/img/canoe_test_env.png" alt="Test environment"
       class="h-40 w-full object-contain rounded shadow"
       v-motion
       :initial="{ x: -120, opacity: 0 }"
       :enter="{ x: 0, opacity: 1, transition: { delay: 100 } }" />
  <img src="/img/canoe_test_setup.png" alt="Test Setup"
       class="h-40 w-full object-contain rounded shadow"
       v-motion
       :initial="{ x: 120, opacity: 0 }"
       :enter="{ x: 0, opacity: 1, transition: { delay: 300 } }" />
  <img src="/img/canoe_capl.png" alt="CAPL node"
       class="h-40 w-full object-contain rounded shadow"
       v-motion
       :initial="{ y: 120, opacity: 0 }"
       :enter="{ y: 0, opacity: 1, transition: { delay: 500 } }" />
  <img src="/img/vn5620a_direct-access.png" alt="VN5620A direct access"
       class="h-40 w-full object-contain rounded shadow"
       v-motion
       :initial="{ y: 120, opacity: 0 }"
       :enter="{ y: 0, opacity: 1, transition: { delay: 700 } }" />
</div>

<SourceNote>
CANoe test setup with a VN5620A interface

Images: [CANoe documentation - https://www.vector.com/canoe](https://www.vector.com/canoe)

Photo: [VN5620A product page](https://www.vector.com/vn5620a)

</SourceNote> -->
