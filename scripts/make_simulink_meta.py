import json, os

out_dir = r'\report_kit'
os.makedirs(out_dir, exist_ok=True)

meta = {
    "schema": "openclaw_simulink_meta_v1",
    "project": "ccv_1p_v2",
    "model_file": "models/ccv_model.slx",
    "matlab_release": "R2024b (24.2)",
    "toolbox": "Simscape Electrical 24.2 (sps_lib)",
    "library": "sps_lib (Specialized Power Systems)",
    "engine": "discrete",
    "solver": "Fixed-step (discrete)",
    "Ts": 5e-6,
    "stop_time": 0.1,
    "block_count": 12,
    "blocks": [
        "powergui", "AC Voltage Source (Src)", "Thyristor Q1..Q8 (8x)",
        "Scope (ScopeVout)", "To Workspace (LogVout)"
    ],
    "topology": "8-SCR anti-parallel dual full bridge, transformerless",
    "switching": "blocking-mode, zero-current + zero-cross interlock, dead-time 500us",
    "snubber": "100 ohm / 0.1 uF RC per SCR",
    "mains": "230 Vrms, 50 Hz, single-phase",
    "output_range": "5-20 Hz (fo/fi <= 0.40)",
    "load": "R=35 ohm, L=47 mH nominal",
    "devices": {
        "scr": "IXYS/Littelfuse CLA16E1200PN (1200 V, 16 A RMS, TO-220ABFP)",
        "gate_driver": "MOC3052M optotriac (600 Vpk)",
        "fuse": "10 A, 250-300 VAC, >=1500 A HBC ceramic",
        "cap": "4.7 uF, >=630 VDC/450 VAC MKP film"
    },
    "corners": 6,
    "corner_list": [
        "C1_nominal", "C2_plus10Vin", "C3_minus10Vin",
        "C4_hot_Ta70", "C5_light_R100", "C6_heavy_R23"
    ],
    "figures": ["sim01_ccv_model_top.png"],
    "generated_by": "build_ccv_model.m + make_simulink_meta.py"
}

json_path = os.path.join(out_dir, 'simulink_meta.json')
with open(json_path, 'w') as f:
    json.dump(meta, f, indent=2)

print(f'Wrote {json_path}')
