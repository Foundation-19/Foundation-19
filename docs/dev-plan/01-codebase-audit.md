# Codebase Audit — Aurora.3 / Daedalus Dock / TGStation

## Upstreams
| Tier | Repo | Lineage | License | Compatibility with ours |
|------|------|---------|---------|--------------------------|
| High | Aurora.3 | Baystation-derived | AGPLv3 | Closest; most systems reason about `gas_mixture`, `/decl` |
| Medium | Daedalus Dock | /tg/ + Goon + Bay amalgam | AGPLv3 (+Apache2/GPL3) | TG-style arch; avoid `goon/` |
| Medium-low | TGStation | /tg/ upstream | AGPLv3 | Highest quality/most modern; most arch divergence |

## License posture
- All three main licenses are AGPLv3 → merge-compatible with our AGPLv3.
- **HARD EXCLUSION:** Daedalus `goon/` tree and anything Goon-derived = CC BY-NC-SA (incompatible):
  `flockmind/`, `reagents/chemistry/goon_reagents/`, `tooltip/tooltip.dm` (Wire/Goon), `interview/` (goon sounds), `martial/wrestling.dm`. Use TG originals where Daedalus merely copies.

## Compatibility anchors (conversion tax on any port)
- `/decl` (ours) vs `/singleton` (Aurora/TG).
- `ITEM_SIZE_*` (ours) vs `WEIGHT_CLASS_*`.
- `/obj/machinery` (ours) vs `/obj/structure/machinery` (Aurora).
- Atmos: **ZAS** (ours) vs **LINDA** (TG/Daedalus) → only device-level ports realistic.
- Surgery: ours has **no `op_stage`** state machine (blocks some Aurora surgery ports).
- UIs: TG/Daedalus React vs our Inferno 4.3.1 → React→Inferno/TSX port per interface (decision: stay Inferno).

## Spot-verified absences in our tree (grep = 0)
supermatter · spatial grid / `oranges_ear` · `/obj/effect/anomaly` · profiler & `time_track` ·
weather · Tesla (`tesla_act`/`energy_ball`) · plumbing (`/datum/ductnet`) · `dump_harddel_info` ·
`glide_size_multiplier`.

## Confirmed bug in our code (non-audit, found during audit)
- `code/modules/ghosttrap/trap.dm` `request_player()`: `if(!assess_candidate(...)) return` inside the
  ghost loop aborts the broadcast for everyone on the first ineligible ghost. Fix: `continue`.
  (Will also be superseded by the Aurora ghost-role framework port, B4.)

## Other quality notes found
- `tgui_panel/telemetry.dm` inserts DB rows one-by-one (batch with `SSdbcore.MassInsert`).
- Admin notes are savefile-only; tickets in-memory only (address via A8/B16).
- `adminhelp` is a bare text verb (no modal/escalation).

## Deliberately excluded (parity or wrong-fit)
Shields (ours superior) · LINDA atmos rework (ZAS) · loadout/records/instruments/photography (at parity) ·
hallucinations (already Aurora-adapted) · NTSL2 (external Rust daemon) · all Goon/CC-BY-NC-SA.
