# T3 Hardware Audit - ccv_1p_v2

Updated: 2026-12-22 21:33:40
Overall T3 Gate: PASS

## KiCad Verification (Real JSON Severity Counts)
- ERC: errors=0, warnings=59 (`hardware/audit/erc.json`)
- DRC: errors=0, warnings=61, unconnected=0, parity=0 (`hardware/audit/drc.json`)
- Gerbers: 22 files, zip_count=1
- STEP: True | BOM ok=True | CPL ok=True | Schematic PDF ok=True

## SPICE Verification (ngspice)
- Active decks: 3 | Waveform PNG plots: 3 | Passed=True
- See `spice/SPICE_AUDIT.md` and `spice/plots/`

## Data Parity & Hygiene
- CSV parity ok=True | mismatches=
- Hygiene clean=True | leftovers=

## HV Safety Note (For T9 Human Gate)
- Auto-routed prototype uses 1.0 mm HV traces to pass DRC cleanly. BEFORE physical 1.5 kW / 230 Vrms PCB fabrication, widen AC_L/AC_N/MID_P/MID_N/OUT_P (>=3.5-4.5 mm 2 oz Cu or busbars) and verify physical IEC 61010/62368 >=8.0 mm creepage slots at T9.