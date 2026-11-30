---
layout: section
color: sky
---

# OTA flashing tests

From manual flash campaigns to automated test sequences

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
    subgraph paths["Test path (one of)"]
      subgraph semi["Semi-automated test path"]
        subgraph seqS["Test sequence"]
          seqM["Test steps"]
        end
        seqS -->|"manual"| browser["Web browser"]
      end
      subgraph auto["Automated test path"]
        subgraph seqA["Test sequence"]
          direction TB
          stepsA["Test steps"] ~~~ dll["CAPL REST DLL"]
        end
        seqA -->|"REST"| proxy["Local proxy API"]
      end
    end
  end

  ecu --- device
  ecu --- paths
  gw -->|"MQTT"| broker
  browser -->|"user<br/>credentials"| web
  proxy -->|"REST, credentials<br/>in headers"| api

  style device fill:#f5ebe0,stroke:#8b5a2b,stroke-width:3px
  style paths fill:#ffffff,stroke:#64748b,stroke-width:2px,stroke-dasharray:6 4
  style semi fill:#f0fdf4,stroke:#16a34a,stroke-width:2px
  style seqS fill:#dcfce7,stroke:#16a34a
  style auto fill:#fdf2f8,stroke:#db2777,stroke-width:2px
  style seqA fill:#fce7f3,stroke:#db2777

  classDef ours fill:#dbeafe,stroke:#2563eb,stroke-width:2px
  class dll ours
```

:: right ::

<div class="text-xs leading-snug mt-4">

<p><b style="color:#8b5a2b">Device path, always active</b><br/>ECU data reaches the supplier cloud over MQTT. The cloud knows whether the device is available and what its condition is. Both test paths rely on it.</p>

<p class="mt-3"><b style="color:#64748b">Test path, one of two</b></p>

<p class="mt-1 pl-3" style="border-left:3px solid #16a34a"><b style="color:#16a34a">Semi-automated</b><br/>Test steps run automatically, except flashing: the sequence stops, and flashing is done by hand in the web GUI.</p>

<div class="mt-2 pl-3" style="border-left:3px solid #db2777">
  <b style="color:#db2777">Automated</b><br/>
  All test steps run automatically, flash campaign included, through three elements:
  <ol class="list-decimal pl-5 my-1">
    <li class="!my-0">Local proxy API</li>
    <li class="!my-0">CAPL REST DLL</li>
    <li class="!my-0">CAPL functions library</li>
  </ol>
</div>

</div>

---
layout: top-title
color: sky
align: l
---

:: title ::

# From semi-automated to automated tests

:: content ::

<div class="tr-grid">
<div class="tr-col tr-semi">
  <div class="tr-head">Without flash campaign automation</div>
  <div class="tr-item">
    <div class="tr-icon"><carbon-play /></div>
    <div><div class="tr-key">Automated steps</div><div class="tr-text">Test steps run automatically, except the OTA (Over The Air) flashing domain</div></div>
  </div>
  <div class="tr-item">
    <div class="tr-icon"><carbon-touch-1 /></div>
    <div><div class="tr-key">Manual flashing</div><div class="tr-text">OTA flashing is done by hand in the web GUI, with the user's own credentials</div></div>
  </div>
  <div class="tr-item">
    <div class="tr-icon"><carbon-pause /></div>
    <div><div class="tr-key">Waiting</div><div class="tr-text">The sequence stops and waits for the manual steps</div></div>
  </div>
  <div class="tr-item">
    <div class="tr-icon"><carbon-cloud /></div>
    <div><div class="tr-key">Cloud connection</div><div class="tr-text">Checking in the web GUI that the device is connected to the cloud</div></div>
  </div>
  <div class="tr-item">
    <div class="tr-icon"><carbon-chip /></div>
    <div><div class="tr-key">Flash logs</div><div class="tr-text">Reading the logs in the web GUI to check that each system domain was flashed</div></div>
  </div>
  <div class="tr-item">
    <div class="tr-icon"><carbon-compare /></div>
    <div><div class="tr-key">Version check</div><div class="tr-text">Comparing the previous firmware version with the new one in the web GUI</div></div>
  </div>
</div>
<div class="tr-col tr-auto">
  <div class="tr-head">With automation</div>
  <div class="tr-item">
    <div class="tr-icon"><carbon-password /></div>
    <div><div class="tr-key">Credentials in the proxy</div><div class="tr-text">A local proxy holds the API credentials, kept out of the repository</div></div>
  </div>
  <div class="tr-item">
    <div class="tr-icon"><carbon-container-software /></div>
    <div><div class="tr-key">Simulator check</div><div class="tr-text">The proxy checks that the local simulator's container is running, as setup before a campaign</div></div>
  </div>
  <div class="tr-item">
    <div class="tr-icon"><carbon-data-structured /></div>
    <div><div class="tr-key">Composite responses</div><div class="tr-text">The proxy combines selected endpoints into one response with only what the test needs</div></div>
  </div>
  <div class="tr-item">
    <div class="tr-icon"><carbon-api /></div>
    <div><div class="tr-key">REST client in CAPL</div><div class="tr-text">The CAPL REST DLL calls the proxy; its sync and async functions keep the sequence from blocking</div></div>
  </div>
  <div class="tr-item">
    <div class="tr-icon"><carbon-book /></div>
    <div><div class="tr-key">CAPL library</div><div class="tr-text">Tests import a CAPL library built on the DLL; it was not fully finished, and the tests were not fully functional</div></div>
  </div>
  <div class="tr-item">
    <div class="tr-icon"><carbon-task-complete /></div>
    <div><div class="tr-key">Automated checks</div><div class="tr-text">Tests check the cloud connection, flash logs and firmware version; runs need no one present</div></div>
  </div>
</div>
</div>

<style>
.tr-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 1.2rem; }
.tr-col { display: flex; flex-direction: column; gap: 0.4rem; }
.tr-head { font-weight: 700; font-size: 0.95rem; margin-bottom: 0.1rem; }
.tr-item { display: flex; gap: 0.6rem; align-items: center; padding: 0.35rem 0.6rem; border-radius: 8px; }
.tr-icon { flex: none; width: 1.8rem; height: 1.8rem; border-radius: 9999px; color: white; display: flex; align-items: center; justify-content: center; font-size: 0.95rem; }
.tr-key { font-weight: 700; font-size: 0.78rem; line-height: 1.2; }
.tr-text { font-size: 0.7rem; line-height: 1.3; }
.tr-semi .tr-head, .tr-semi .tr-key { color: #475569; }
.tr-semi .tr-item { background: #f8fafc; border: 1px solid #e2e8f0; }
.tr-semi .tr-icon { background: #94a3b8; }
.tr-auto .tr-head, .tr-auto .tr-key { color: #0369a1; }
.tr-auto .tr-item { background: #f0f9ff; border: 1px solid #bae6fd; }
.tr-auto .tr-icon { background: #0ea5e9; }
</style>
