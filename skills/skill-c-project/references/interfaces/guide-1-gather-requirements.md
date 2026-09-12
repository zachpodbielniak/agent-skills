### 1. Gather Requirements

Ask the user (or infer from context):

| Parameter | Required | Default | Description |
|-----------|----------|---------|-------------|
| **Project prefix** | Yes | — | Namespace prefix (e.g., `BACON`, `LC`, `DEMO`) |
| **Interface name** | Yes | — | PascalCase name (e.g., `BaconExecutable`, `LcChannel`) |
| **Prerequisite type** | No | `GObject` | Required parent type for implementors |
| **Virtual methods** | Yes | — | List of vfuncs with signatures |
| **Signals** | No | none | Signals defined on the interface |
| **Include guard style** | No | `#ifndef` | `#ifndef` or `#pragma once` |
