### 1. Gather Requirements

| Parameter | Required | Default | Description |
|-----------|----------|---------|-------------|
| **Module under test** | Yes | — | What is being tested (e.g., `BaconParser`, `LcMessage`) |
| **Test type** | No | `simple` | `simple` (functions), `fixture` (setup/teardown), `gobject` (type testing) |
| **Project** | Yes | — | Which project (determines include paths, library linking) |
| **Test cases** | No | infer | Specific scenarios to test |
