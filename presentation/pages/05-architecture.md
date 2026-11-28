# Architecture

```mermaid
flowchart TD
  core["core (level 0)"] --> http["http"]
  core --> mapping["mapping"]
  http --> module["module (CANoe/CAPL)"]
  mapping --> module
```

TODO: complete and check against the `src/` layout

---

# Export contract

TODO: `CAPL_DLL_INFO_LIST4`, `restLib` wrappers
