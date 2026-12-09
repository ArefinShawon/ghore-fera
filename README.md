# ঘরে ফেরা (Ghore Fera)

A cozy 3D village life game set in Bangladesh. A city kid visits their
nanabari, helps Nani and Nana with farm chores, explores the village and
lives through all six seasons.

Status: early development (month 1, week 1).
Design: [docs/plans/2026-12-09-ghore-fera-design.md](docs/plans/2026-12-09-ghore-fera-design.md)
Plan: [docs/plans/2026-12-09-ghore-fera-month1-plan.md](docs/plans/2026-12-09-ghore-fera-month1-plan.md)

## Requirements

- Godot **4.7.2** (standard, not .NET), with export templates for Android and web
- `gdtoolkit` 4.x for lint and format
- Android SDK and JDK 17 for Android builds

## Run tests

```bash
tools/test.sh
```

Set `GODOT` and `GDLINT` if they are not at the default paths in the script.

## Assets

Every third-party asset is listed in [ASSETS.md](ASSETS.md). Files that can't
be shared publicly are kept in a private repo and are never committed here.
