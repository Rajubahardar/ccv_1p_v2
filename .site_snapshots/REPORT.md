# REPORT.md - ccv_1p_v2

Verified R2024b 8-SCR sps_lib blocking-mode cycloconverter (powergui Discrete Ts=5e-6 s, Lf=0.22 mH, R_filt=0.1 ohm, Cf=4.7 uF, R_cf=15 ohm).

## Nominal Metrics

| Metric | Value | Unit | Limit | Pass | |---|---|---|---|---|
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

## Six-Corner Sweep

| Corner | Vin_rms_V | R_load_ohm | L_load_mH | Ta_C | fout_Hz | fo_fi_ratio | Vout_rms_V | Iout_rms_A | Pout_W | THD_pct | max_vsw_V | max_vout_V | ShootThru | MinDead_us | P_scr_W | Tj_C | CapDerateOK | Pass | |---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| C1_Nominal | 230 | 35 | 47 | 40 | 10 | 0.2 | 208.987 | 5.228 | 956.6 | 103.09 | 323.42 | 350.28 | 0 | 2310 | 1.0296 | 54.72 | 1 | 1 |
| C2_Vin_Plus10 | 253 | 35 | 47 | 40 | 10 | 0.2 | 230.015 | 5.7542 | 1158.86 | 103.06 | 355.93 | 385.49 | 0 | 2310 | 1.1481 | 56.42 | 1 | 1 |
| C3_Vin_Minus10 | 207 | 35 | 47 | 40 | 10 | 0.2 | 187.96 | 4.7017 | 773.72 | 103.12 | 290.91 | 315.06 | 0 | 2310 | 0.9138 | 53.07 | 1 | 1 |
| C4_Hot_Ta70 | 230 | 35 | 47 | 70 | 10 | 0.2 | 208.987 | 5.228 | 956.6 | 103.09 | 323.42 | 350.28 | 0 | 2310 | 1.0296 | 84.72 | 1 | 1 |
| C5_Light_R100 | 230 | 100 | 47 | 40 | 10 | 0.2 | 206.711 | 2.0079 | 403.15 | 88.73 | 323.47 | 350.36 | 0 | 2310 | 0.3578 | 45.12 | 1 | 1 |
| C6_Heavy_R23 | 230 | 23 | 47 | 40 | 10 | 0.2 | 212.612 | 7.297 | 1224.68 | 116.01 | 323.42 | 350.26 | 0 | 2310 | 1.5447 | 62.09 | 1 | 1 |

## Pipeline Log Highlights

- === CHECKCODE ===
- CHECKCODE_TOTAL_NOTES=0
- BUILT_OK: \models\ccv_model.slx
- CORNER_SWEEP_DONE: 6/6 PASS -> \results\corner_sweep.csv
- VERIFY_SWEEP_PASS: 6/6 corners physically responsive and within SPEC limits.
- {'test_ccv_model/testModelExistsAndLoads'    }    true      false       false        0.20723    {1x1 struct}
- {'test_ccv_model/testCornerCSVAndPhysics'    }    true      false       false        0.11966    {1x1 struct}
- {'test_ccv_model/testPlotsAndNominalCSVExist'}    true      false       false       0.018594    {1x1 struct}
- SUMMARY_TESTS: passed=3 failed=0 incomplete=0 total=3

## Plots

- plots/ccv_corner_comparison.png (202449 B)
- plots/ccv_interlock_zoom.png (99865 B)
- plots/ccv_nominal_waveforms.png (212592 B)
