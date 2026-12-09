# Sprint F-A — Research / RP / Investigation

| WP | Feature | Type | Effort | Deps |
|----|---------|------|--------|------|
| F-A1 | Auto-evidence pipeline (scanner→board) | Activation | S–M | — |
| F-A2 | Living morale for science | Activation | M | — |
| F-A3 | Department cooperation/reputation | Activation | M | F-A2 |
| F-A4 | Test pipeline (propose→ethics→execute→results→insight) | New loop | M–L | F-A2,F-A3 |
| F-A5 | Real breach aftermath + lessons→insight | Activation | M | F-A4 |
| F-A6 | Engagement XP sinks | Activation | M | — |
| F-A7 | Research/Site Command dashboard | UI | M | F-A2,F-A3 |
| F-A8 | Dossier/codex integration | UI | S–M | F-A4,F-A5 |

## F-A1 FULL SPEC — Scanner → Evidence Board Auto-Filing

### Goal
When an SCP scanner detects anomalous/forensic evidence, auto-create a structured evidence-board
entry with chain-of-custody, dedupe, and optional auto-link to an open investigation. Manual
submit + verify stay intact.

### Existing anchors (verified)
- `scp_scanner.dm:106` builds `datum/forensic_scan_result` in `scan_forensic()`.
- `scp.dm:77` calls `add_forensic_anomaly("scp_<desg>",50,"<desg>")` for playable mob SCPs.
- Evidence board `code/modules/SCP/systems/evidence_board_system.dm`: `submit_evidence`,
  `verify_evidence`, `create_investigation`, `link_evidence`, `close_investigation`.
- UI `tgui/packages/tgui/interfaces/ScpEvidenceBoardProgram.tsx` (latest 30 + verify + investigations).
- Note: fingerprint/dna/trace currently have no producers → realistic payload is **anomaly** evidence.

### Data model (evidence_board_system.dm)
Add fields per entry (backward-compatible): `source` ("manual"/"scanner"/"forensic"), `target_name`,
`scp_id`, `scan_tier` (0 manual), `custody` = list("collected_by","ckey","zone","tool"),
`hazard` (memetic), `dedupe_key` = `"\ref[target]|[category]|[tier]"`.
Add `var/list/filed_signatures = list()` cleared on `Shutdown()`/new round.

New proc:
```
/datum/controller/subsystem/evidence_board/proc/file_scan_evidence(
    mob/living/carbon/human/collector, atom/target,
    datum/forensic_scan_result/result, obj/item/scp_scanner/tool)
```
- Bail if `!collector?.ckey` or no evidence.
- One **consolidated** entry per scan (summary counts) to avoid spam.
- Dedupe via `dedupe_key` (allow re-file on tier bump / new round).
- Zone = area of **target**; custody = collector name/ckey + tool name.
- **0 research on auto-file**; reward stays on `verify_evidence` (12) / `close_investigation`.
- Auto-link to an open investigation with matching `scp_id`.
- `log_game(...)` filing & dedupe.

### Scanner changes (scp_scanner.dm)
- `scan_forensic()`: call `SSevidence_board.file_scan_evidence(user,target,result,src)`.
- `scan_anomaly()` (advanced/experimental): also file an `anomaly` entry (captures object-SCPs w/o holder).
- Add `afterattack(atom/target,mob/user,proximity)` → generalized `resolve_scan_atom()` so non-living
  SCP atoms can be scanned (keep `attack` path for living mobs).
- Guard `user?.ckey`.

### Backend UI (evidence_board_system.dm)
- `tgui_data`: expose new fields + `open_investigations`; helper `get_open_investigations_for_scp(scp_id)`.
- `link_evidence` action already exists but is unreachable in UI → expose it.

### UI (ScpEvidenceBoardProgram.tsx)
- Extend `Evidence` type with new fields; evidence row shows `[SOURCE] target — TYPE`,
  `SCP-<id> · tier · zone · collected_by · time`, `HAZARD` badge, and a **LINK** control when unlinked.
- Keep manual submit (`source="manual"`). Follow existing mono/SCP styling.

### Safeguards
No-ckey → no file · dedupe · research only on verify/close · memetic → hazard badge · non-human
collector uses `real_name`.

### Verification
Build `dm` (0/1), `tgui` if TSX changed. Round: scan SCP-173 → entry filed (source=scanner);
rescan → deduped; verify → research once; create SCP-173 investigation → auto-link; close → reward;
object-SCP via afterattack → anomaly entry; NPC scan → nothing.

### Effort / risk
S–M, 3 files (+ tgui build). Low risk (no maps/DB, backward-compatible, reward deferred to verify).

### PENDING DEFAULTS (confirm)
1. Consolidated one-entry-per-scan (recommended) vs per-category.
2. Award-on-verify 0-on-auto-file (recommended) vs small award on auto-file.
