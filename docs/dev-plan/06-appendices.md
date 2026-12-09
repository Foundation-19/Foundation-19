# Appendices — raw facts for auditability

## Upstream repo roots
- OURS: `C:\Users\Tichm\.local\share\opencode\worktree\677c3729c7dbf3dff1c73315662c23ed5e39d614\proud-river`
- AURORA: `C:\Users\Tichm\OneDrive\Documents\GitHub\Aurora.3-master`
- DAEDALUS: `C:\Users\Tichm\OneDrive\Documents\GitHub\daedalusdock-master`
- TG: `C:\Users\Tichm\OneDrive\Documents\GitHub\tgstation-master`

## Symbol availability in ours (verified present)
`WRITE_FILE`, `TICK_USAGE_REAL`, `TICK_DELTA_TO_MS`, `MC_AVERAGE`, `GLOB.log_directory`, `GLOB.round_id`,
`LAZYADD`, `CHECK_TICK`, `SSblackbox`. `GLOB.config` = absent (use `config`). `glide_size_multiplier` = absent.

## Tier-A integration anchors
- Config global: `var/datum/configuration/config` (referenced as `config`); loader `/datum/configuration/proc/load(filename, type="config")` does `switch(name)`; file `config/config.txt`.
- Subsystems: `code/controllers/subsystems/*.dm`, explicit `#include` in `baystation12.dme` ~L240–305.
- Init-order defines live in `code/__defines/subsystems.dm` (SS_INIT_*); priority defines in `code/__defines/subsystem-priority.dm`.
- GC: `code/controllers/subsystems/garbage.dm`; `/datum/qdel_item` at L291; failure branch L191–207; `HardDelete()` L251; `Shutdown()` L63.

## Dangling-system evidence (call-site counts)
- `add_morale_modifier`: 3 occurrences, all in `facility_morale_system.dm` (def L66 + console UI L208/L215). No gameplay callers.
- `get_speed_mult`: def L119 + console display L188. Not consumed.
- `get_breach_chance_mult`: def L137 + console display L190. Not consumed.
- `get_cooperation_mult`: 1 occurrence (def). No callers.
- `record_interaction`: 1 occurrence (def). No callers.
- `get_research_mult`: 7 occurrences — consumed (research_laboratory/director/console). Wired.
- Personality effect keys (`threat_modifier`, `blink_modifier`, `coordinated_hacking`, `power_sabotage`, `stalk_behavior`): each 1 occurrence (declaration only). Base `apply_effects` no-op.

## F-A1 evidence
- `scp_scanner.dm`: `attack(mob/living/target,...)` (L22); `scan_forensic()` builds `datum/forensic_scan_result` (L106); tiers BASIC/ADVANCED/EXPERIMENTAL.
- `scp.dm:77`: `pMob2.add_forensic_anomaly("scp_<desg>",50,"<desg>")`.
- `forensics.dm`: `add_forensic_fingerprint/dna/trace` wrappers have no external callers (dead producers); `add_anomaly` only from the `add_forensic_anomaly` wrapper.
- `evidence_board_system.dm`: `submit_evidence` (awards 8 research), `verify_evidence` (12), `close_investigation` (20+5*evidence), `link_evidence` (backend-only, unreachable in UI). `tgui_act` actions: submit_evidence, verify_evidence, create_investigation, link_evidence, close_investigation.
- UI `ScpEvidenceBoardProgram.tsx`: shows latest 30 evidence, verify button, create/close investigation. Types: evidence_id, submitter, type, description, zone, time, linked_investigation, verified.
