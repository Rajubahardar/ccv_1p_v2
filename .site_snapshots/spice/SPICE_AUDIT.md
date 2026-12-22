# SPICE Audit - ccv_1p_v2

Runner: `D:\Apps\Spice64\bin\ngspice_con.exe`

| Deck | Exit | Plot PNG | Key Measurements |
|---|---:|---|---|
| `ccv_blocking_interlock.cir` | 0 | `spice_blocking_interlock.png` (OK) | ov_max=0, v_cf_max=373.6, v_cf_min=-545.5, v_sw_max=641.6, v_sw_min=-413.9, v_out_rms=259.5 |
| `ccv_gate_drive.cir` | 0 | `spice_gate_drive.png` (OK) | i_max_358v=0.753, i_min_358v=3.576e-06, v_gk_358v=2.4, i_max_20v=0.0387, i_min_20v=1.987e-07 |
| `ccv_snubber_dvdt.cir` | 0 | `spice_snubber_dvdt.png` (OK) | v_un_max=684.8, v_sn_max=396.8, i_sn_pk=2.71, t_un_10=2.083e-06, t_un_90=2.199e-06, t_sn_10=2.264e-06 |
