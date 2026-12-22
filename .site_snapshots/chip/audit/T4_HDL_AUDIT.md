# T4 Digital Controller HDL Audit - ccv_1p_v2

Updated: 2026-12-22 20:37:49
- Verilator lint: exit=0
- iverilog compile: exit=0
- vvp sim: exit=0 (`RTL_PASS: errors=0 dt_nom=501us dt_clamp=201us shoot_through=0 | \rtl\tb_ccv_gate_ctrl.v:100: $finish called at 1271000 (1ns)`)
- yosys synth: exit=0 (`chip/audit/ccv_gate_ctrl_synth.json`)
Overall T4 Gate: PASS