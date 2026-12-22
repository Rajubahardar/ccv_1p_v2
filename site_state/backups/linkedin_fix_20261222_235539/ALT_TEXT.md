Alt text for visual attachments (LinkedIn carousel PDF: ccv_1p_v2_carousel.pdf, 5 slides, 4:5):

Slide 1 (cover): "ccv_1p_v2 — 8-SCR Blocking-Mode Cycloconverter. Verified corner-to-corner in Simulink / Simscape Electrical. Real sps_lib blocks, PortHandles-wired — no behavioral plant bypass. Model: models/ccv_model.slx, 57 blocks, 19 library refs. Discrete powergui solver, Ts = 5 µs. Direct AC-AC cycloconverter, no DC link. Input 230 V RMS, output synthesized at 10 Hz. LCL output filter: Lf = 0.22 mH, Cf = 4.7 µF, Rcf = 15 Ω, Rfilt = 0.1 Ω."

Slide 2 (topology): "8 SCRs in a blocking-mode, interlocked bridge. 230 V RMS AC input, 10 Hz synthesized output. LCL filter: Lf = 0.22 mH, Cf = 4.7 µF, Rcf = 15 Ω, Rfilt = 0.1 Ω. 5 µs discrete powergui solver step. Built from library blocks only — every switch is a real device model."

Slide 3 (six-corner sweep): "Six-Corner Sweep — all passed. Corners: C1 Nominal 208.99 V / 956.6 W / 103.1% THD / 323.42 V max switch / 0 shoot-through; C2 Vin +10% 230.02 V / 1158.9 W / 355.93 V / 0; C3 Vin −10% 187.96 V / 773.7 W / 290.91 V / 0; C4 Ta = 70 °C 208.99 V / 956.6 W / 323.42 V / 0; C5 light load 206.71 V / 403.2 W / 88.7% THD / 323.47 V / 0; C6 heavy load 212.61 V / 1224.7 W / 116.0% THD / 323.42 V / 0. Every corner passed every limit — shoot-through = 0 across the board."

Slide 4 (non-negotiables): "The non-negotiables: shoot-through events 0 with 2310 µs minimum dead time (limit ≥ 200 µs); max device voltage 355.93 V under the 504 V limit; junction temperature 54.72 °C below 125 °C; fo/fi ratio 0.2 inside the ≤ 0.40 bound; truth gate openclaw_truth_gate_v5 PASS (3 pass, 0 fail, 0 warn; unit tests 3/3). One number still needs work: THD above 88% in every corner."

Slide 5 (next steps): "Where it goes next: THD > 88% everywhere — start at the heavy-load corner C6 (1224.7 W, THD 116%); re-check filter damping and dead-time margin. Full report: REPORT.md. Reproduction: scripts/init_params.m → scripts/build_model.m → scripts/run_corners.m. ccv_1p_v2 · LinkedIn ToS-safe launch kit · Slide 5 of 5."
