# SPEC.md — 1.5 kW Single-Phase AC-AC Blocking-Mode Cycloconverter (ccv_1p_v2)

**Project:** ccv_1p_v2 | **Track:** hardware | **Topic:** cycloconverter | **Stage:** T1 Research / SPEC
**Source of truth:** This file + `references.bib` (12 verified entries, 100% cycloconverter-topic, all with 4-digit years).

---

## 1. System topology and physical architecture

**Function:** Single-phase AC-AC cycloconverter (frequency changer), no DC link, no transformer isolation on the power path.
**Mains input:** 230 Vrms, 50 Hz, single-phase (L, N).
**Output:** Single-phase variable frequency, 5 Hz – 20 Hz, into nominal RL load.
**Frequency ratio:** fo/fi <= 0.40 everywhere (20/50 = 0.40 < 0.50 enforced hard limit).
**Power rating:** 1.5 kW nominal at RL = 35 Ω + 47 mH.

**Topology (hard requirement — transformerless, 8 SCRs, anti-parallel dual full bridge):**
Two full bridges share the same output terminals OUT_A and OUT_B:

- **Positive bridge** (current flows OUT_A -> Load -> OUT_B):
  - vin > 0: P1 (L -> A) + P4 (B -> N) conduct
  - vin < 0: P2 (N -> A) + P3 (B -> L) conduct
- **Negative bridge** (current flows OUT_B -> Load -> OUT_A):
  - vin > 0: N1 (L -> B) + N4 (A -> N) conduct
  - vin < 0: N2 (N -> B) + N3 (A -> L) conduct

Devices Q1..Q8 map 1:1 to P1,P2,P3,P4,N1,N2,N3,N4. Only one bridge conducts at a time, selected by instantaneous input polarity and output current direction (circulating-current-free / blocking mode).

**Blocking-mode interlock (per gate event):**
1. Zero-current check: output current must be near zero (|i_out| < I_zc threshold) before any bridge changeover.
2. Dead time: t_dt = 500 µs nominal between gate turn-off of outgoing devices and gate turn-on of incoming devices; hard clamp minimum 200 µs enforced in RTL and gate hardware.

**Output filter:** LC filter (Lf, Cf) at bridge output; Cf = 4.7 µF >= 630 VDC / 450 VAC MKP film; max(|v_sw|) < 0.8 * V_cap_rating enforced (peak switch stress ~ 1.1 * sqrt(2) * 230 = 357 Vpk < 0.8 * 630 = 504 V).

**Nominal load:** R = 35 Ω, L = 47 mH (|Z| at 10 Hz ≈ 64.6 Ω, I ≈ 3.6 A, P ≈ 450 W continuous; 1.5 kW rating refers to device thermal capability at 35 Ω with heatsink).

## 2. Governing equations

Input: v_in(t) = sqrt(2)*230*sin(2*pi*50*t).
Bridge output (ideal switching function s(t) in {-1, 0, +1}):
v_bridge(t) = s(t) * v_in(t), s(t) selected by input polarity and current direction per Section 1.
Output filter:
Lf * di_L/dt = v_bridge - v_o ; Cf * dv_o/dt = i_L - i_o ; v_o = i_o * (R + s*L) for RL load.
Load: v_o = R*i_o + L*di_o/dt.
Fundamental output voltage approx: V_o1 ≈ m * V_in1 (m = modulation index 0..1), f_o = n * f_i, n in {0.1 .. 0.4}.

Device stress:
- Repetitive peak off-state voltage V_drm >= 1200 V required across each SCR (230 Vrms -> 325 Vpk -> 357 V max transient -> margin > 3x).
- On-state RMS current per SCR <= 16 A RMS (CLA16E1200PN rating); actual ~ 3.6 A nominal.
- Gate: I_GT <= 30 mA, V_GT <= 1.3 V; LED bias >= 15 mA via ~120-130 Ω at 3.3 V.

## 3. Verified components (single source of truth: schematic, PCB, BOM, CPL, report)

| Refdes | Qty | Part | Key ratings | Notes |
|---|---|---|---|---|
| Q1..Q8 | 8 | IXYS/Littelfuse CLA16E1200PN | 1200 V, 16 A RMS, I_GT <= 30 mA, V_GT <= 1.3 V, TO-220ABFP isolated | Heatsink R_thHA included in thermal math |
| U1..U8 | 8 | MOC3052M | 600 Vpk optotriac, I_TSM = 1 A, I_FT <= 10 mA | Random-phase, anode-to-gate, DIP-6 wide |
| Rg1..Rg8 | 8 | 470 Ω | Pulse-rated | Gate resistor |
| Dg1..Dg8 | 8 | 1N4007 | 1000 V, 1 A | Series reverse-blocking diode in gate |
| Rgk1..Rgk8 | 8 | 1 kΩ | G-K bleed | Holds SCR off |
| MOV1 | 1 | 275-300 VAC | Surge clamp | Eliminates floating 15 V rail |
| F1 | 1 | 10 A | 250-300 VAC, >= 1500 A HBC sand-filled ceramic | Real MPN verified; no 100 A glass fuse |
| Cf | 1 | 4.7 µF | >= 630 VDC / 450 VAC MKP film | max(|v_sw|) < 0.8*V_cap |
| J_CTRL | 1 | 2x06 | 12-pin keyed header | P1,P4,P2,P3,N1,N4,N2,N3,ZC_POL,3V3,GND,KEY/EN |
| Heatsink | 1 | Extruded Al | R_thHA <= value from thermal math | For 8 SCRs |

## 4. Quantitative pass/fail specs

| Item | Limit | Verification |
|---|---|---|
| Output frequency range | 5 – 20 Hz | HDL clamp matches SPEC; Simulink corners |
| fo/fi ratio | <= 0.40 (< 0.50) | All corners |
| Dead time | 500 µs nominal, >= 200 µs hard min | RTL + SPICE gate deck |
| Simultaneous-ON shoot-through | 0 events | SPICE decks; RTL assertion |
| SCR V_drm margin | >= 1200 V vs 357 Vpk stress | BOM + thermal |
| Capacitor derating | max |v_sw| < 0.8 * 630 V = 504 V | Simulink + SPICE |
| Fuse | 10 A HBC ceramic >= 1500 A | BOM parity check |
| Tj at 70 C ambient | Below SCR limit | Simulink corner Ta=70 C |
| Vout_rms vs R | Physically responsive (never frozen) | corner_sweep.csv |

## 5. Disturbance / corner matrix (6 corners, run in Simulink)

C1 Nominal: 230 Vrms, 50 Hz, R=35 Ω, L=47 mH, Ta=40 C, fout=10 Hz
C2 +10% Vin: 253 Vrms
C3 -10% Vin: 207 Vrms
C4 Hot: Ta = 70 C
C5 Light load: R = 100 Ω
C6 Heavy load: R = 23 Ω

## 6. MATLAB script plan (portable, no hardcoded local paths)

- scripts/build_ccv_model.m — builds models/ccv_model.slx (8x sps_lib Thyristor + RC snubber 100 Ω/0.1 µF, AC source, LC filter, RL load, firing controller, powergui Ts=5e-6 s)
- scripts/run_corners.m — runs the 6 corners, writes results/corner_sweep.csv + plots/*.png (300 DPI)
- scripts/verify_sweep.m — asserts Vout_rms/THD/Tj vary physically with R (never frozen)
- tests/test_ccv_model.m — matlab.unittest: model loads, 6 corners exit 0, outputs finite

Run entry: run_matlab_pipeline.ps1 (max 2 self-healing tries).
