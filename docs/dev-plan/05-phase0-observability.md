# Phase 0 — Observability Net + Ghosttrap Fix

Run before Sprint F-A. Each item ends with `build.bat dm` = 0 errors/1 warning.
Preconditions verified: `WRITE_FILE`, `MC_AVERAGE`, `TICK_USAGE_REAL`, `TICK_DELTA_TO_MS`,
`GLOB.log_directory`, `GLOB.round_id`, `LAZYADD`, `CHECK_TICK` exist. Config global = `config`;
config file = `config/config.txt`; subsystems are explicit `#include`s in `baystation12.dme`.
`glide_size_multiplier` is ABSENT.

## A4 — Ghosttrap broadcast bug (do first, 1 line)
`code/modules/ghosttrap/trap.dm` `request_player()` loop (~L76–78): `return` → `continue`.
Verify: build; ineligible ghost prefs no longer suppress others' prompts.

## A2 — SStime_track (TIDI)
New `code/controllers/subsystems/time_track.dm` = Aurora minimal port, **drop**
`GLOB.glide_size_multiplier` line (absent). Add `#include` in dme. `wait=100`,
`runlevels = RUNLEVEL_LOBBY|RUNLEVELS_DEFAULT`, `Initialize()=SS_INIT_SUCCESS`.
Exposes `time_dilation_current/avg_fast/avg/slow`. Verify via stat panel + movement.

## A3 — GC hard-del diagnostics
- `code/datums/datum.dm`: add `var/harddel_deets_dumped = FALSE`, `/datum/proc/dump_harddel_info()`
  (return), `/image/dump_harddel_info()` override.
- `code/controllers/subsystems/garbage.dm`:
  - `/datum/qdel_item` (L291): add `var/list/extra_details`.
  - GC_QUEUE_CHECK failure branch (L191–207): inside throttled block, `var/detail = D.dump_harddel_info();
    if(detail) LAZYADD(I.extra_details, detail)` (capture only when logging, to bound memory).
  - `HardDelete()` before `del(D)` (L258): capture guarded by `harddel_deets_dumped`.
  - `Shutdown()` dellog (L69–90): append `I.extra_details`.
Verify: force a harddel; `qdel.log` shows per-type detail.

## A1 — Runtime + Init profiler
- New `code/controllers/subsystems/profiler.dm`: Aurora port; `init_order = SS_INIT_PROFILER` (starts
  first); `world.Profile(PROFILE_START, type="sendmaps")`; periodic `DumpFile()`→JSON under
  `GLOB.log_directory`. Adapt `GLOB.config`→`config`; **drop `SSsentry`**.
- New `code/controllers/subsystems/init_profiler.dm`: one-shot, `init_order = SS_INIT_PROFILER_INIT`
  (last), dumps init profile once then `PROFILE_CLEAR` + disable.
- Defines (`code/__defines/subsystems.dm`): `SS_INIT_PROFILER 101`, `SS_INIT_PROFILER_INIT -101`.
- Config (`code/controllers/configuration.dm`): `var/profiler_is_enabled = 0`; add `load()` branch
  `if ("profiler_is_enabled") config.profiler_is_enabled = 1`; document in `config/example/config.txt`.
- Add `#include`s in `baystation12.dme`.
Verify: enable in `config/config.txt`; round writes `data/logs/<round>/profiler/profiler-*.json` + init dump.

## Order: A4 → A2 → A3 → A1 (each with build gate; then a user-run round).
