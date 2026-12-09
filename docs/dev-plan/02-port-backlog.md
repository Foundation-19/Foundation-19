# Port Backlog (ranked)

## Implementation status
- Phase-0 (A1-A4): DONE (profiler, time_track, GC harddel diagnostics, ghosttrap fix).
- A5 event gating: DONE.
- B1 spatial grid: **DONE** — Stages A-C wired, Stage D validated live (clean init, hearing works). See 07.
- B6 RTG: DONE (`code/modules/power/rtg.dm`; basic + advanced, circuitboards under `/obj/item/stock_parts/circuitboard/rtg`; needs a cable node on-turf to connect; icon uses `portgen0` placeholder until an "rtg" sprite is added).
- B7 TEG: DONE (`code/modules/power/teg.dm`; `/obj/machinery/power/thermoelectric_generator`, circuitboard `/obj/item/stock_parts/circuitboard/thermoelectric_generator`, TGUI `ThermoElectricGenerator.tsx`). ZAS-adapted: uses `return_transfer_air()` + merges back into circulator `air1`; requires a pressure differential for flow and a hot/cold temperature delta; icon uses `portgen0` placeholder.
- A4 multi-Z cable hub: DONE (`code/modules/power/multiz_cable.dm`, `/obj/structure/cable/multiz`). Direction-free bridge: connects all same-turf cables + stacked hubs above/below (via `get_connections`). Base `cable.get_connections` now also recognises a hub on the turf. Safe to ship: zero effect on maps with no hubs. Mappers place matching hubs on adjacent z-levels (same x/y) to bridge powernets. Uses `0-1` icon placeholder.
- B2 Supermatter: DONE — **full asset + behavior port** (`code/modules/power/supermatter.dm`, `/obj/machinery/power/supermatter` + `/shard`, circuitboard `/obj/item/stock_parts/circuitboard/supermatter`).
  - Assets: `icons/obj/supermatter.dmi` (supermatter/glow/darkmatter_shard), `sounds/machines/sm/**` (calm/delamming loops + supermatter accent sounds), `sounds/effects/nuclearsiren.ogg`.
  - Behaviors: looping `/datum/looping_sound/supermatter` + random accents, dynamic light/colour (`color_contrast`) + emergency "rays" filter animation, touch/impact instant-dust death (`Consume`/`dust`), detonation singularity-pull (`singularity_pull`), z-level + local radiation + hallucination, emitter charging via `bullet_act`, ZAS/XGM gas chemistry, TGUI `Supermatter.tsx` monitor (integrity/temp/pressure/detonating).
  - NOTE: Aurora references sounds as `sound/` (singular); our canonical root is `sounds/` (plural) — paths adapted accordingly.
  - BUILD GOTCHA: a running `dreamdaemon` locks `baystation12.rsc`; new resources then fail as "cannot find file". Stop dreamdaemon/dreamseeker and delete `baystation12.rsc` before compiling new assets.
  - In-game guide: `examine()` hints on the crystal + `/obj/item/book/manual/supermatter` ("Supermatter Operations Manual", Earth-oriented; spawnable/admin-given — not yet placed on maps/supply).
- B3 Anomaly system: PARTIAL (first slice) — `code/modules/SCP/anomalies/anomaly.dm`.
  - `/obj/effect/anomaly` base: timed pulse loop (`anomalyEffect`), lifetime → `detonate()` (small explosion), `neutralize()`, examine countdown, spawn announcement.
  - `/obj/effect/anomaly/grav`: gravitational pull pulse; `/obj/item/anomaly_neutralizer` (afterattack → 5s neutralize).
  - TODO: additional types (bluespace/flux/etc.), scanning/analysis, core harvesting, signallers, intensity-director spawning, and placement/sprites.


Effort: Drop-in / S / M / L / XL.

## Tier A — Observability & near-drop-in (do first)
| ID | Item | Source | Domain | Effort |
|----|------|--------|--------|--------|
| A1 | Runtime + init profiler | Aurora | infra | Drop-in |
| A2 | `SStime_track` (TIDI) | Aurora/TG | infra | S |
| A3 | GC hard-del diagnostics (`dump_harddel_info`) | TG | infra | Drop-in |
| A4 | Multi-Z power cable hub | Daedalus/TG | eng | S |
| A5 | Event framework upgrades (pop/job req, false-alarm events, excluded modes) | Aurora | events | Drop-in/S |
| A6 | Spooky components (`spook_factor` + haunting) | Daedalus | SCP/ghost | S/M |
| A7 | `tgui_input` modals (checkbox/color/keycombo) | TG | UI | M |
| A8 | Aurora ticket DB persistence + reminders | Aurora | admin | M |

## Tier B — High-value feature ports (medium)
| ID | Item | Source | Domain | Effort |
|----|------|--------|--------|--------|
| B1 | **Spatial grid + oranges_ear** (highest-leverage perf) | Aurora | infra | M |
| B2 | **Supermatter** (ZAS-friendly) | Aurora | eng | M |
| B3 | **Generic anomaly lifecycle** (spawn→scan→signal→contain→harvest) | TG | SCP | M |
| B4 | Ghost-role spawner (`SSghostroles`) | Aurora | roles | M |
| B5 | Tesla engine | Aurora | eng | M |
| B6 | RTG | Aurora | eng | S/M |
| B7 | Thermoelectric generator (TEG) | TG | eng | M |
| B8 | Portable SMES bank + connector | TG | eng | M |
| B9 | Flatpak deployable machines | Aurora | fab | M |
| B10 | Station goals | TG | command | M |
| B11 | Mechanical directives subsystem | Daedalus | command | M |
| B12 | Internal-organ parasites + antiparasitic | Aurora | medical | M |
| B13 | Advanced-disease symptom/named roster | TG | medical | M |
| B14 | Surgery steps: tend-wounds/dental/brain-revival | Daedalus | medical | M |
| B15 | Chemistry reagent purity + HPLC/distillation | TG | chem | M |
| B16 | `sql_message_system` (notes/watchlist/messages) | TG | admin | M |
| B17 | `known_alts` + batched telemetry inserts | TG | security | M |
| B18 | Stickyban / PRISM | TG | security | M |

## Tier C — Strategic reworks / big content
| ID | Item | Source | Domain | Effort |
|----|------|--------|--------|--------|
| C1 | Chemistry equilibrium engine + plumbing network | TG | chem | L/XL |
| C2 | Weather system (Aurora FSM, or TG particles) | Aurora/TG | QoL | L |
| C3 | Mood expansion: sanity + area beauty + maptext | TG | QoL | L |
| C4 | LootPanel | TG | UI | M/L |
| C5 | Emote panel | TG | UI | M |
| C6 | Fishing + aquarium | TG | content | M/L |
| C7 | Mafia | TG | content | M/L |
| C8 | Chatter + tongue organ | TG | immersion | M/L |
| C9 | Compass / waypoint HUD | Aurora | QoL | M |
| C10 | SharedDream (psionics) | Aurora | psionics | L |
| C11 | ATC ambient radio | Daedalus | ambient | L |
| C12 | Behavior-tree AI controllers (per-mob, incremental) | TG | SCP AI | L |
| C13 | Batched spritesheets + `universal_icon` | TG | assets | L |
| C14 | `SSvis_overlays` | TG | perf | M/L |
| C15 | Lazy asset loading (`SSasset_loading`/`early_assets`) | TG | assets | M/L |
| C16 | Lag switch | TG | perf | M/L |
| C17 | IPC synthetic-organ suite | Aurora | species | L |
| C18 | Dynamic traitor objectives | Daedalus/TG | antag | L |
| C19 | Modular AI law rack + weighted lawsets | TG | silicon | L |
| C20 | Escape menu | TG | UI | L |
| C21 | EventLogger | TG | debug | L |
| C22 | VV Filteriffic + ColorMatrixEditor | TG | admin | L |
| C23 | Tram / industrial lift | Daedalus | eng | L (low necessity) |
