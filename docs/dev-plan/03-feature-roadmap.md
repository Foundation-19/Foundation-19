# Feature Roadmap (design + activation)

## Key insight: many SCP systems are declared but unwired (verified)
- `add_morale_modifier` — only called from the morale console UI; morale never moves in gameplay.
- `get_speed_mult`, `get_breach_chance_mult` — only used for console display; never consumed.
  (`get_research_mult` *is* consumed.)
- `get_cooperation_mult`, `record_interaction` — defined, zero callers.
- Personality `effects` keys (`threat_modifier`, `blink_modifier`, `coordinated_hacking`,
  `power_sabotage`, `stalk_behavior`) — declared only; base `apply_effects` is a no-op, no consumers.
- `breach_aftermath` damage/contamination/casualties are `rand()`.
- Evidence board is manual; not fed by the forensics scanner.

## Track 1 — Activate & Connect
| ID | Feature | Notes |
|----|---------|-------|
| F1.1 | Living morale (events→morale; apply speed + breach mults; zone display) | stats approved |
| F1.2 | Department cooperation/reputation (wire interaction/coop mult) | |
| F1.3 | SCP personalities that matter (implement trait effects) | |
| F1.4 | Engagement XP sinks (titles/cosmetics/perks) | |
| F1.5 | Real breach aftermath (measured damage/casualties) | |
| F1.6 | Forensics → evidence automation | first WP (F-A1) |

## Track 2 — New SCP gameplay loops
- F2.1 Containment procedure loop (containment_stress work_responses/escape_events).
- F2.2 Site objectives ("shift contracts").
- F2.3 SCP-079 intrusion loop (door/camera/comms hacking + firewall counter).
- F2.4 Anomaly response (needs B3).
- F2.5 MTF deployment protocol (needs B4).
- F2.6 D-class dissent / contraband loop.
- F2.7 Cognitohazard workflow (exposure→quarantine→amnestic→goggles).
- F2.8 After-action review.

## Track 3 — Atmosphere & UI
- F3.1 Site Command dashboard.
- F3.2 Ambient dread / psych escalation (needs C2/C3).
- F3.3 Tiered alarms / PA hierarchy.
- F3.4 SCP dossier / codex integration.

## Track 4 — Content (optional)
New SCPs, cross-tests, MTF roles, anomaly archetypes.

## Cross-links to port backlog
B3→F2.4 · B4→F2.5 · B10/B11→F2.2 · C3→F3.2/F2.7 · C2→F3.2 · C12→richer SCP tactics · A7→F3.1.

## Sprint F-A (Research / RP / Investigation) — order
F-A1 auto-evidence → F-A2 living morale (science) → F-A3 department reputation →
F-A4 test pipeline (centerpiece) → F-A5 real aftermath+lessons→insight → F-A6 XP sinks →
F-A7 dashboard → F-A8 dossier/codex.  (See doc 04 for details/spec.)
