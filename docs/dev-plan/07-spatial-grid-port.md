# Spatial Grid Port (B1) — staged plan & status

Flagship infra port from Aurora. This is a **core-architecture** change, not a subsystem drop-in.
Done in build-gated stages so the tree stays green.

## Upstream source (Aurora.3)
- `code/__DEFINES/spatial_gridmap.dm`
- `code/__DEFINES/important_recursive_contents.dm`
- `code/__DEFINES/dcs/signals/signals_spatial_grid.dm`
- `code/__HELPERS/spatial_info.dm` (get_hearers_in_view/range/LOS, oranges_ear helpers)
- `code/controllers/subsystems/spatial_gridmap.dm` (~934 lines) + `/datum/spatial_grid_cell`
- `code/game/atoms_movable.dm` (important_recursive_contents management + become_area_sensitive/lose_area_sensitivity)
- `code/game/turfs/turf.dm` (`assigned_oranges_ear` var)
- Daedalus variant adds defensive guards (`return` instead of `CRASH`).

## What our tree lacks (verified 0)
`important_recursive_contents`, `spatial_grid_key`, `assigned_oranges_ear`, `become_area_sensitive`,
`lose_area_sensitivity`, `COMSIG_GLOB_NEW_Z`, `IS_OPAQUE_TURF`, `get_hearers_in_view/range`,
`orthogonal_range_search`, `/mob/oranges_ear`.
We DO have: `RANGE_TURFS`, `LinkBlocked`, `datum/heap`, `get_angle`, `INCREMENT_WORLD_Z_SIZE` (z growth),
`COMSIG_ENTER_AREA`/`COMSIG_EXIT_AREA`. `ceil()` is used repo-wide (so `GET_SPATIAL_INDEX` uses `ceil`, not `ROUND_UP`).

## Integration points (ours)
- `code/_helpers/game.dm:50` — `/proc/hear(range, atom/source)` (current hearing path).
- `code/game/sound.dm` — uses `GLOB.player_list & hearers(...)`.
- z-growth: `INCREMENT_WORLD_Z_SIZE` (must emit a new-z signal).
- dme defines include inserted after `code\__defines\_tick.dm`.

## Stages
- **Stage A — defines/foundations.** DONE (green).
  - Added `code/__defines/important_recursive_contents.dm`, `code/__defines/spatial_gridmap.dm` (incl. cell-entered/exited signal macros), dme includes. `GET_SPATIAL_INDEX` uses `ceil`.
- **Stage B — recursive-contents core + subsystem.** DONE (compiles green).
  - Copied Aurora `spatial_gridmap.dm` subsystem (cell datum + SS + oranges-ear pool; debug proc removed; `SS_INIT_SPATIAL_GRID 9`, `COMSIG_PARENT_QDELETING`, `return ..()`; pool 768).
  - `code/game/atom_movable_spatial_grid.dm`: `/atom/movable` `important_recursive_contents` + `spatial_grid_key`; Entered/Exited propagation; become/lose hearing/area sensitive; client/target channel procs; COMSIG_MOVED cell tracking; qdel cleanup.
  - `code/_helpers/spatial_grid.dm`: `get_nested_locs`, `stack_trace` shim, `turf/assigned_oranges_ear`, `/mob/oranges_ear`, `get_hearers_in_view/range/LOS`.
  - Added `ASSOC_UNSETEMPTY`, traits `TRAIT_HEARING_SENSITIVE`/`TRAIT_AREA_SENSITIVE`/`TRAIT_GENERIC`; `Entered` hook in `atoms_temperature.dm`; dme includes.
  - **Inert:** nothing calls become_*/get_hearers yet → gameplay unchanged.
- **Stage C — helpers + hearing wiring.** DONE (wired; needs live test).
  - `login.dm` `/mob/Login`: `become_hearing_sensitive()` + `enable_client_mobs_in_contents()`.
  - `logout.dm` `/mob/Logout`: `clear_important_client_contents()` + `lose_hearing_sensitivity()`.
  - `sound.dm` wall branch (`ignore_walls==FALSE`): `listeners & get_hearers_in_view(maxdistance, turf_source)`, with `hearers()` fallback if grid not initialized.
  - `INCREMENT_WORLD_Z_SIZE` now emits `SEND_GLOBAL_SIGNAL(COMSIG_GLOB_NEW_Z, world.maxz)`.
- **Stage D — verify.** DONE — validated in a live round: clean init (no runtime errors), hearing works.
  - Confirmed: players hear wall-blocked sounds; init creates cells + 768 ears + SSdcs signals without error.
  - Optional future: route remaining `hearers(src, null)` sites (machinery/vending/newscaster) through the grid, and drop the `hearers()` fallback after prolonged soak.

## Verification
- Build gate per stage (`0 errors, 1 warning`).
- Runtime: enable profiler; confirm things still hear sounds; check profiler sendmaps/proc cost before/after.

## Correctness blocker found (Stage B)
- `code/game/sound.dm` iterates `GLOB.player_list` (correctly includes players inside mechs/lockers/vehicles)
  and uses `hearers(maxdistance, turf_source)` only as a **wall filter**, and only when `ignore_walls == FALSE`
  (default is TRUE, so that branch is skipped by default).
- A turf-keyed grid that only tracks mobs by their own movement will MISS contained players unless we port
  Aurora's `important_recursive_contents` architecture (recursive propagation through nested movable locs).
  Splitting into that risk = "can't hear while in a vehicle" bugs.
- Therefore Stage B must port the recursive-contents core faithfully (plus `get_nested_locs`,
  `ASSOC_UNSETEMPTY`, and hearing/area-sensitive traits or equivalent ref-counting), and refactor our
  `Move`/`forceMove` (we have no unified `Moved()`; we use `COMSIG_MOVED` and direct area Exited/Entered).

## Recommendation
1. **Measure first** with the profiler (enable `profiler_is_enabled`, run a round, read
   `data/logs/<round>/profiler-*.json`) to confirm hearing/`hearers()` is actually a hot cost here.
   If it isn't material, the full grid port may not justify its risk.
2. If we proceed, do it as the faithful recursive-contents port (multi-step, build-gated, live-tested),
   not a shortcut grid.
3. Interim safe win (optional, low-risk): optimize `sound.dm`'s `ignore_walls == FALSE` branch to a
   per-nearby-listener line-of-opacity check (via `get_line`) instead of building `hearers()` lists.

