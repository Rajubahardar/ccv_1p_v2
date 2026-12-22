# ccv_1p_v2 — Release Notes v1.0.0

## What's New

First audited release of **ccv_1p_v2**, an 8-SCR sps_lib blocking-mode cycloconverter built from real Simulink/Simscape Electrical sps_lib blocks (PortHandles wiring, no behavioral plant bypass).

## v1.0.0 Highlights

- **Model:** `models/ccv_model.slx` — 57 blocks, 19 library references
- **Solver:** powergui Discrete, `Ts = 5e-6 s`
- **Plant:** `Lf = 0.22 mH`, `R_filt = 0.1 ohm`, `Cf = 4.7 uF`, `R_cf = 15 ohm`
- **Sweep:** 6 operating corners, all physically responsive and within SPEC limits
- **Unit tests:** 3/3 passed, 0 failed
- **Truth gate:** `openclaw_truth_gate_v5` verdict PASS (3 pass, 0 fail, 0 warn)

## Verified Nominal Metrics

Source: `results/nominal_metrics.csv` (11 data rows).

| Metric | Value | Unit | Limit | Pass |
|---|---|---|---|---|
| Vout_rms_V | 208.987 | V | responsive | 1 |
| Iout_rms_A | 5.228 | A | responsive | 1 |
| Pout_W | 956.6 | W | finite | 1 |
| THD_pct | 103.09 | % | finite | 1 |
| max_vsw_V | 323.42 | V | <504 | 1 |
| max_vout_V | 350.28 | V | <504 | 1 |
| ShootThru_Events | 0 | count | =0 | 1 |
| MinDeadTime_us | 2310 | us | >=200 | 1 |
| fo_fi_ratio | 0.2 | - | <=0.40 | 1 |
| P_scr_W | 1.0296 | W | finite | 1 |
| Tj_C | 54.72 | degC | <125 | 1 |

## Six-Corner Sweep Summary

Source: `results/corner_sweep.csv` (6 data rows, 6/6 PASS).

| Corner | Vin_rms_V | R_load_ohm | L_load_mH | Ta_C | fout_Hz | Vout_rms_V | Pout_W | THD_pct | max_vsw_V | ShootThru | Pass |
|---|---|---|---|---|---|---|---|---|---|---|---|
| C1_Nominal | 230 | 35 | 47 | 40 | 10 | 208.987 | 956.6 | 103.09 | 323.42 | 0 | 1 |
| C2_Vin_Plus10 | 253 | 35 | 47 | 40 | 10 | 230.015 | 1158.86 | 103.06 | 355.93 | 0 | 1 |
| C3_Vin_Minus10 | 207 | 35 | 47 | 40 | 10 | 187.96 | 773.72 | 103.12 | 290.91 | 0 | 1 |
| C4_Hot_Ta70 | 230 | 35 | 47 | 70 | 10 | 208.987 | 956.6 | 103.09 | 323.42 | 0 | 1 |
| C5_Light_R100 | 230 | 100 | 47 | 40 | 10 | 206.711 | 403.15 | 88.73 | 323.47 | 0 | 1 |
| C6_Heavy_R23 | 230 | 23 | 47 | 40 | 10 | 212.612 | 1224.68 | 116.01 | 323.42 | 0 | 1 |

## Verification Artifacts

- `REPORT.md` — full engineering report generated from the verified CSVs
- `results/verified_summary.json` — truth-gate verdict PASS
- `plots/` — nominal waveforms, corner comparison, interlock zoom (7 PNG files)
- `tests/test_ccv_model.m` — model existence, corner CSV/physics, plots/nominal CSV checks
- `hardware/` — KiCad schematic, routed PCB, BOM; ERC errors = 0
- `chip/` — RTL and Yosys synthesis outputs

## How to Reproduce

1. Open MATLAB R2024b with Simscape Electrical / sps_lib.
2. Run `scripts/init_params.m`, then `scripts/build_model.m` to rebuild `models/ccv_model.slx`.
3. Run `scripts/run_corners.m` for the six-corner sweep, then `scripts/verify_sweep.m` to check limits.
4. Run the unit test suite under `tests/`; expect `passed = 3, failed = 0`.
5. Metrics are written to `results/nominal_metrics.csv` and `results/corner_sweep.csv`.

## License

See `LICENSE` in this repository.
