# Foundation-19 Dev Plan — Index

Durable record of environment facts, the external-codebase audit, the port backlog,
the feature roadmap, and in-flight sprint specs. **Read this first after any context
compaction.**

- Repo: `C:\Users\Tichm\.local\share\opencode\worktree\677c3729c7dbf3dff1c73315662c23ed5e39d614\proud-river`
- Base: Baystation12 fork, rebased onto TeguStation (Bay + TG hybrid). SCP-themed ("Site-53").
- License: **AGPLv3** (importing AGPLv3 upstreams is compatible).
- Status: **planning complete; no code written yet.**

## Environment / build quick reference
- BYOND **516.1689**.
- Compile: `tools\build\build.bat dm`. Expected: **0 errors, 1 warning** (the 1 warning is intentional `#warn USE_BYOND_TRACY`).
- TGUI changes: `tools\build\build.bat tgui` then `dm`.
- Force full recompile: delete `baystation12.dmb`.
- A running `dreamdaemon` locks `.dmb`/`.rsc`/`rust_g.dll` → `Stop-Process` it before compiling.
- `.dmb`/config changes take effect only after a **server restart** (user-run).
- Config file: `config/config.txt` (+ `config/example/config.txt`). The config global is **`config`** (NOT `GLOB.config`).
- Subsystems are explicit `#include`s in `baystation12.dme` (around lines 240–305).
- TGUI is **4.3.1 (Inferno)**; some interfaces are `.tsx`. Live UI entrypoint is `tgui_interact`; `ui_interact` is a dead NanoUI stub (`code/modules/nano/nanoexternal.dm:40`).

## Locked decisions
1. Audit all 3 upstreams across all domains; near-drop-in first, medium if high value; deliverable = ranked port backlog + plan.
2. Sequencing: **Observability first**, then Activation/features.
3. TGUI: **stay on Inferno; port components** (no tgui-core React migration).
4. SQL: **MySQL/MariaDB in use** → DB-backed moderation stack is viable.
5. Content weighting: **SCP / engineering / infrastructure over rec/leisure content**.
6. Features: all four tracks; sequence **Observability → Activation**; first specs centered on **Research / RP / investigation**; **stat-affecting wiring is approved**.
7. First feature WP = **F-A1 (auto-evidence)**; full spec written (doc 04).

## Document index
- `01-codebase-audit.md` — upstream lineage, license, compatibility anchors, verified gaps, confirmed bugs, exclusions.
- `02-port-backlog.md` — Tier A/B/C ranked port items.
- `03-feature-roadmap.md` — Tracks 1–4 + cross-links to ports; Sprint F-A order.
- `04-sprint-f-a.md` — Sprint F-A work packages + **F-A1 full spec**.
- `05-phase0-observability.md` — Phase-0 executable batch (profiler, time_track, GC diagnostics, ghosttrap fix).
- `06-appendices.md` — raw fact-snippets (line refs, symbol availability, grep results) for auditability.
- `07-spatial-grid-port.md` — B1 spatial grid staged plan & status.

## Outstanding approvals
- F-A1 defaults: **consolidated one-entry-per-scan** + **award-on-verify** (0 on auto-file). (Recommended; pending explicit OK.)
- Verify MySQL/MariaDB is actually configured/online before starting the moderation DB ports (A8/B16/B17/B18).

## Resume protocol
1. Read docs 01–05.
2. Continue in order: Phase-0 (doc 05) → Sprint F-A (doc 04) → port backlog by tier (doc 02), interleaving feature Tracks (doc 03).
3. Every build ends with the gate above; runtime checks need a user-run round.
