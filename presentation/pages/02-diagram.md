---
layout: section
color: sky
---

# System context

Device, semi-automated and automated test paths

---
layout: top-title-two-cols
color: sky
columns: is-6-6
align: l-lt-lt
---

:: title ::

# Why automate the flash path?

:: left ::

<div class="why-card why-semi">

### Today: semi-automated

- Test steps run automatically, **except flashing**
- The sequence stops and waits for a person
- Flashing is done by hand in the web GUI, with the user's own credentials
- A run needs someone at the test bench

</div>

:: right ::

<div class="why-card why-auto">

### Goal: fully automated

- Flashing becomes a test step like any other
- The CAPL test sequence calls the cloud API over REST, through a local proxy
- The flash campaign result is checked by the test itself
- Runs need no one present and can be repeated identically

</div>

<div class="absolute left-14 right-14 bottom-10 text-center font-bold">
Flashing is the only manual step. CAPL has no built-in REST/HTTP, so removing that step needs the CAPL REST DLL.
</div>

<style>
.why-card { border-left: 4px solid; padding: 0.25rem 1rem; border-radius: 4px; }
.why-card h3 { margin-top: 0 !important; margin-bottom: 0.5rem; font-size: 1.1rem; }
.why-card ul { padding-left: 1.1rem; }
.why-card li { font-size: 0.9rem; margin: 0.2rem 0; }
.why-semi { border-color: #16a34a; background: #f0fdf4; }
.why-auto { border-color: #db2777; background: #fdf2f8; }
:deep(.col-left), :deep(.col-right) { min-width: 0; }
</style>

---
layout: top-title-two-cols
color: sky
columns: is-7-5
align: l-lt-lt
---

:: title ::

# ECU Flash concepts

:: left ::

```mermaid {scale: 0.53}
%%{init: {"flowchart": {"rankSpacing": 20}}}%%
flowchart RL
  subgraph supplier["Supplier cloud application"]
    broker["MQTT broker"] --> storage[("Cloud storage")]
    web["Web app (GUI)"] --> storage
    api["Cloud REST API"] --> storage
  end

  subgraph ts["Test system"]
    ecu["ECU"]
    subgraph device["Device path"]
      gw["Gateway simulator<br/>(Docker)"]
    end
    subgraph semi["Semi-automated test path"]
      subgraph seqS["Test sequence"]
        seqM["Test steps"]
      end
    end
    subgraph auto["Automated test path"]
      subgraph seqA["Test sequence"]
        direction TB
        stepsA["Test steps"] ~~~ dll["CAPL REST DLL"]
      end
      seqA -->|"REST"| proxy["Local proxy API"]
    end
  end

  ecu --- device
  ecu --- semi
  ecu --- auto
  gw -->|"MQTT"| broker
  seqS -->|"browser, user<br/>credentials"| web
  proxy -->|"REST, credentials<br/>in headers"| api

  style device fill:#f5ebe0,stroke:#8b5a2b,stroke-width:2px
  style semi fill:#f0fdf4,stroke:#16a34a,stroke-width:2px
  style seqS fill:#dcfce7,stroke:#16a34a
  style auto fill:#fdf2f8,stroke:#db2777,stroke-width:2px,stroke-dasharray:6 4
  style seqA fill:#fce7f3,stroke:#db2777

  classDef ours fill:#dbeafe,stroke:#2563eb,stroke-width:2px
  class dll ours
```

:: right ::

<div class="text-xs leading-snug mt-4">

<p><b style="color:#8b5a2b">Device path</b><br/>ECU data reaches the supplier cloud over MQTT. The cloud knows whether the device is available and what its condition is.</p>

<p class="mt-3"><b style="color:#16a34a">Semi-automated test path</b><br/>Test steps run automatically, except flashing: the sequence stops so that flashing can be run manually through the web GUI in a browser.</p>

<div class="mt-3">
  <b style="color:#db2777">Automated test path</b><br/>
  Full test steps automation, given by three main elements:
  <ol class="list-decimal pl-5 my-1">
    <li class="!my-0">Local proxy API</li>
    <li class="!my-0">CAPL REST DLL</li>
    <li class="!my-0">CAPL functions library</li>
  </ol>
  All test steps run automatically, including those related to the flash campaign.
</div>

</div>
