# T9 HV PCB Fabrication Safety Checklist — ccv_1p_v2

Gate: Human Safety & Fabrication Approval (T9)
Board: ccv_1p_v2, 1.5 kW / 230 Vrms class HV power PCB
Status: Pending human sign-off (never auto-ship)

## Mandatory Reminders for the Human Reviewer

1. **Widen HV traces** — Replace auto-routed 1.0 mm HV traces (AC_L, AC_N, MID_P, MID_N, OUT_P) with >=3.5-4.5 mm traces in 2 oz Cu or busbars before physical fabrication. DRC-clean narrow traces are NOT safe for 1.5 kW / 230 Vrms.

2. **Verify creepage slots** — Confirm physical IEC 61010 / IEC 62368 creepage of >=8.0 mm across HV isolation slots on the fabricated board. Measure the actual PCB, not the DRC model.

3. **Confirm datasheet pad pitch and drills** — Verify pad pitch and drill sizes against the datasheet for F1, Cf1, and H1-H4 class parts before sending to fabrication.

## Pre-Fabrication Checks

- [ ] HV traces widened (2 oz Cu / busbars), not relying on prototype auto-route
- [ ] >=8.0 mm IEC 61010/62368 creepage slots verified on physical board design
- [ ] F1 datasheet pad pitch and drill confirmed
- [ ] Cf1 datasheet pad pitch and drill confirmed
- [ ] H1-H4 datasheet pad pitch and drill confirmed
- [ ] ERC/DRC error count = 0 (`hardware/audit/erc.json`, `hardware/audit/drc.json`)
- [ ] Gerbers and STEP exported; BOM and CPL parity OK
- [ ] No physical fabrication command run without this checklist signed off

Updated: 2026-12-22
