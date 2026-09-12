### 1. Gather Requirements

Ask the user (or infer from context):

| Parameter | Required | Default | Description |
|-----------|----------|---------|-------------|
| **Project prefix** | Yes | — | Namespace prefix (e.g., `BACON`, `LC`, `DEMO`) |
| **Type name** | Yes | — | PascalCase name (e.g., `BaconShell`, `LcApp`) |
| **Parent type** | No | `GObject` | What it inherits from |
| **Type kind** | No | `final` | `final`, `derivable`, or `boxed` |
| **Properties** | No | none | List of GObject properties |
| **Signals** | No | none | List of GObject signals |
| **Interfaces** | No | none | Interfaces to implement |
| **Private fields** | No | none | Struct fields for private data |
| **Include guard style** | No | `#ifndef` | `#ifndef` or `#pragma once` |
