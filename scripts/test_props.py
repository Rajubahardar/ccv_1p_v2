#!/usr/bin/env python3
"""Test adding symbols with properties to template schematic format."""
import shutil, subprocess

src = r"."
dst = r"\hardware\test_props.kicad_sch"
shutil.copy(src, dst)

with open(dst, 'r') as f:
    content = f.read()

# Add symbols with full properties
extra = '''
	(symbol "Device:R"
		(property "Reference" "R1")
		(property "Value" "10k")
		(property "Footprint" "Resistor_SMD:R_0805_2012Metric")
		(property "uuid" "11111111-2222-3333-4444-555555555555")
		(at 100 100 0)
		(unit 1)
		(in_bom yes)
		(on_board yes)
	)
	(symbol "Device:C"
		(property "Reference" "C1")
		(property "Value" "0.1uF")
		(property "Footprint" "Capacitor_SMD:C_0805_2012Metric")
		(property "uuid" "22222222-3333-4444-5555-666666666666")
		(at 200 100 0)
		(unit 1)
		(in_bom yes)
		(on_board yes)
	)
	(wire (pt 100 100) (pt 200 100))'''
content = content.rstrip() + "\n" + extra + "\n)"

with open(dst, 'w') as f:
    f.write(content)

result = subprocess.run(
    [r".", "sch", "export", "netlist",
     "--output", r"\hardware\audit\test_props.net",
     dst],
    capture_output=True, text=True, timeout=30
)
print(f"Return code: {result.returncode}")
print(f"Stderr: {result.stderr.strip()[:300] if result.stderr else ''}")
