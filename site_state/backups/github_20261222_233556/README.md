# ccv_1p_v2

> **Complete Multi-Tool Engineering Dossier** — `30` verified visuals, `4` data tables, and `1` video asset(s).

> **⚠️ HV REVIEW NOTICE:** `2` critical cross-tool warning(s) flagged in automated checks. Review `report_kit/main.pdf` Section 7 and `hardware/audit/T9_SAFETY_CHECKLIST.md` before building or energizing.

![Blender 3D mechanical/PCB assembly render (3d_top.png).](docs/media/images/blender_3d_top.png)

## Demo Video & 3D Walkthrough

![ccv_1p_v2_demo.mp4 animated preview](docs/media/videos/ccv_1p_v2_demo_preview.gif)

- Full HD MP4 (4.84 MB): [`ccv_1p_v2_demo.mp4`](docs/media/videos/ccv_1p_v2_demo.mp4)

## Deliverables

- **Full Engineering Report PDF:** [`report_kit/main.pdf`](report_kit/main.pdf) (36 pages)
- **Overleaf Source Package:** [`report_kit/ccv_1p_v2_overleaf.zip`](report_kit/ccv_1p_v2_overleaf.zip)
- **Full Visual Manifest:** [`report_kit/dossier_manifest.json`](report_kit/dossier_manifest.json)

## Nominal Operating Point

| Metric | Value | Unit | Limit | Pass |
| --- | --- | --- | --- | --- |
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

## Corner Sweep Summary

| Corner | Vin_rms_V | R_load_ohm | L_load_mH | Ta_C | fout_Hz | fo_fi_ratio | Vout_rms_V | Iout_rms_A | Pout_W | THD_pct | max_vsw_V | max_vout_V | ShootThru | MinDead_us | P_scr_W | Tj_C | CapDerateOK | Pass |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| C1_Nominal | 230 | 35 | 47 | 40 | 10 | 0.2 | 208.987 | 5.228 | 956.6 | 103.09 | 323.42 | 350.28 | 0 | 2310 | 1.0296 | 54.72 | 1 | 1 |
| C2_Vin_Plus10 | 253 | 35 | 47 | 40 | 10 | 0.2 | 230.015 | 5.7542 | 1158.86 | 103.06 | 355.93 | 385.49 | 0 | 2310 | 1.1481 | 56.42 | 1 | 1 |
| C3_Vin_Minus10 | 207 | 35 | 47 | 40 | 10 | 0.2 | 187.96 | 4.7017 | 773.72 | 103.12 | 290.91 | 315.06 | 0 | 2310 | 0.9138 | 53.07 | 1 | 1 |
| C4_Hot_Ta70 | 230 | 35 | 47 | 70 | 10 | 0.2 | 208.987 | 5.228 | 956.6 | 103.09 | 323.42 | 350.28 | 0 | 2310 | 1.0296 | 84.72 | 1 | 1 |
| C5_Light_R100 | 230 | 100 | 47 | 40 | 10 | 0.2 | 206.711 | 2.0079 | 403.15 | 88.73 | 323.47 | 350.36 | 0 | 2310 | 0.3578 | 45.12 | 1 | 1 |
| C6_Heavy_R23 | 230 | 23 | 47 | 40 | 10 | 0.2 | 212.612 | 7.297 | 1224.68 | 116.01 | 323.42 | 350.26 | 0 | 2310 | 1.5447 | 62.09 | 1 | 1 |

## Complete Data Tables

- [Nominal Operating Point Metrics](docs/tables/nominal_metrics.md) (11 rows)
- [Corner Sweep Robustness Table](docs/tables/corner_sweep.md) (6 rows)
- [Bill of Materials (BOM)](docs/tables/bom.md) (16 rows)
- [Pick-and-Place Centroid List (CPL)](docs/tables/cpl.md) (61 rows)

## Full Visual Gallery

### System Architecture (Mermaid)

**System-level block and control architecture flowchart (Mermaid).**

![System-level block and control architecture flowchart (Mermaid).](docs/media/images/flow_system_flowchart.png)

### MATLAB / Simulink Model Diagrams (.slx)

**MATLAB/Simulink model block diagram (ccv model top).**

![MATLAB/Simulink model block diagram (ccv model top).](docs/media/images/sim01_ccv_model_top.png)

**MATLAB/Simulink model block diagram (AC Source).**

![MATLAB/Simulink model block diagram (AC Source).](docs/media/images/sim02_ac_source.png)

**MATLAB/Simulink model block diagram (FiringCtrl).**

![MATLAB/Simulink model block diagram (FiringCtrl).](docs/media/images/sim03_firingctrl.png)

**MATLAB/Simulink model block diagram (Imeas bridge).**

![MATLAB/Simulink model block diagram (Imeas bridge).](docs/media/images/sim04_imeas_bridge.png)

**MATLAB/Simulink model block diagram (Q1).**

![MATLAB/Simulink model block diagram (Q1).](docs/media/images/sim06_q1.png)

**MATLAB/Simulink model block diagram (Vmeas bridge).**

![MATLAB/Simulink model block diagram (Vmeas bridge).](docs/media/images/sim14_vmeas_bridge.png)

**MATLAB/Simulink model block diagram (powergui).**

![MATLAB/Simulink model block diagram (powergui).](docs/media/images/sim17_powergui.png)

### MATLAB / Simulink Simulation Results

**Simulation result plot: Ccv Corner Comparison.**

![Simulation result plot: Ccv Corner Comparison.](docs/media/images/plot_ccv_corner_comparison.png)

**Simulation result plot: Ccv Interlock Zoom.**

![Simulation result plot: Ccv Interlock Zoom.](docs/media/images/plot_ccv_interlock_zoom.png)

**Simulation result plot: Ccv Nominal Waveforms.**

![Simulation result plot: Ccv Nominal Waveforms.](docs/media/images/plot_ccv_nominal_waveforms.png)

### ngspice Circuit Schematics (.cir)

**Generated ngspice circuit topology schematic for ccv_blocking_interlock.cir.**

![Generated ngspice circuit topology schematic for ccv_blocking_interlock.cir.](docs/media/images/spice_sch_ccv_blocking_interlock.png)

**Generated ngspice circuit topology schematic for ccv_gate_drive.cir.**

![Generated ngspice circuit topology schematic for ccv_gate_drive.cir.](docs/media/images/spice_sch_ccv_gate_drive.png)

**Generated ngspice circuit topology schematic for ccv_snubber_dvdt.cir.**

![Generated ngspice circuit topology schematic for ccv_snubber_dvdt.cir.](docs/media/images/spice_sch_ccv_snubber_dvdt.png)

### ngspice Verification Waveforms

**ngspice simulation waveform: Blocking Interlock.**

![ngspice simulation waveform: Blocking Interlock.](docs/media/images/spice_spice_blocking_interlock.png)

**ngspice simulation waveform: Gate Drive.**

![ngspice simulation waveform: Gate Drive.](docs/media/images/spice_spice_gate_drive.png)

**ngspice simulation waveform: Snubber Dvdt.**

![ngspice simulation waveform: Snubber Dvdt.](docs/media/images/spice_spice_snubber_dvdt.png)

### KiCad Full Electrical Schematic

**Full KiCad electrical schematic (landscape view; net-label connectivity verified by ERC and netlist).**

![Full KiCad electrical schematic (landscape view; net-label connectivity verified by ERC and netlist).](docs/media/images/kicad_schematic_full.png)

### KiCad Schematic Zoom Regions

**KiCad Schematic Zoom — Upper-Left Region (Power Stage)**

![KiCad Schematic Zoom — Upper-Left Region (Power Stage)](docs/media/images/kicad_sch_zoom_hv_upper_left.png)

**KiCad Schematic Zoom — Upper-Right Region (Drivers / Snubbers)**

![KiCad Schematic Zoom — Upper-Right Region (Drivers / Snubbers)](docs/media/images/kicad_sch_zoom_hv_upper_right.png)

**KiCad Schematic Zoom — Lower-Right Region (Control Header / Title Block)**

![KiCad Schematic Zoom — Lower-Right Region (Control Header / Title Block)](docs/media/images/kicad_sch_zoom_lv_lower_right.png)

### KiCad PCB Layers

**KiCad PCB fabrication copper/silkscreen layers preview.**

![KiCad PCB fabrication copper/silkscreen layers preview.](docs/media/images/kicad_pcb_layers.png)

### KiCad PCB 3D CAD Renders

**KiCad Pcb 3D Bottom (High Quality) CAD render.**

![KiCad Pcb 3D Bottom (High Quality) CAD render.](docs/media/images/kicad_pcb_3d_bottom_hq.png)

**KiCad Pcb 3D Iso CAD render.**

![KiCad Pcb 3D Iso CAD render.](docs/media/images/kicad_pcb_3d_iso.png)

**KiCad Pcb 3D Top (High Quality) CAD render.**

![KiCad Pcb 3D Top (High Quality) CAD render.](docs/media/images/kicad_pcb_3d_top_hq.png)

### Digital Controller RTL Block Diagram

**Digital controller RTL top-level block diagram (ccv_gate_ctrl, auto-parsed from ccv_gate_ctrl.v).**

![Digital controller RTL top-level block diagram (ccv_gate_ctrl, auto-parsed from ccv_gate_ctrl.v).](docs/media/images/rtl_block_ccv_gate_ctrl.png)

### HDL Simulation & Yosys Synthesis Results

**Digital controller HDL verification figure: Cell Breakdown.**

![Digital controller HDL verification figure: Cell Breakdown.](docs/media/images/hdl_chip_cell_breakdown.png)

**Digital controller HDL verification figure: Waveform.**

![Digital controller HDL verification figure: Waveform.](docs/media/images/hdl_chip_waveform.png)

### 3D Mechanical Assembly Renders

**Blender 3D mechanical/PCB assembly render (3d_top.png).**

![Blender 3D mechanical/PCB assembly render (3d_top.png).](docs/media/images/blender_3d_top.png)

### Demo Video Keyframes

**Demo video keyframe storyboard (ccv_1p_v2_demo.mp4; full MP4 published with GitHub media).**

![Demo video keyframe storyboard (ccv_1p_v2_demo.mp4; full MP4 published with GitHub media).](docs/media/images/video_storyboard_ccv_1p_v2_demo.png)

## Automated Engineering Findings

| Severity | Area | Finding |
| --- | --- | --- |
| CRITICAL | SPICE (ccv_blocking_interlock.cir) | Measured v_cf_min = -545.5 V exceeds the 504 V derated ceiling reported in nominal metrics (check snubber/clamp/component rating before HV build). |
| CRITICAL | SPICE (ccv_blocking_interlock.cir) | Measured v_sw_max = 641.6 V exceeds the 504 V derated ceiling reported in nominal metrics (check snubber/clamp/component rating before HV build). |
| CHECK | SPICE Gate Drive (ccv_gate_drive.cir) | Peak gate pulse current i_max_358v = 0.753 A at 358 Vpk — verify optotriac/SCR repetitive peak pulse & resistor surge-energy rating against datasheets. |
| NOTICE | Power Quality (Simulink) | Nominal output THD is 103.09% (heavy-load corners can be higher). Add/tune output filtering or harmonic mitigation if driving sensitive AC loads. |
| CHECK | KiCad ERC | 59 ERC warning(s) reported alongside 0 errors; review each warning (unconnected pins, power flags, net-label connectivity) before fabrication. |
| CHECK | KiCad DRC | 61 DRC warning(s) reported alongside 0 errors; inspect copper clearance, creepage slots, and silkscreen overlap in KiCad PCB Editor. |
| AUDIT | Nominal Metrics CSV | Metrics (Vout_rms_V, Iout_rms_A, Pout_W, THD_pct, P_scr_W) used non-numeric limits ('responsive'/'finite') in CSV; relabeled as Info (measured) instead of PASS. |

## Safety Disclaimer

Simulation, SPICE, and DRC/ERC checks do not substitute for datasheet peak-energy audits, thermal testing, IEC 61010 / IEC 62368 creepage inspection, or isolated bench commissioning before mains energization.
