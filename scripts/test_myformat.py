#!/usr/bin/env python3
"""Test my exact symbol format."""
import shutil, subprocess

src = r"."
dst = r"\hardware\test_myformat.kicad_sch"
shutil.copy(src, dst)

with open(dst, 'r') as f:
    content = f.read()

# My exact symbol format
extra = '''
	(symbol "Device:Q_SCR_AGK"
		(property "Reference" "Q1")
		(property "Value" "CLA16E1200PN")
		(property "Footprint" "Package_TO_SOT_THT:TO-220-3_Horizontal_TabDown")
		(property "MPN" "CLA16E1200PN")
		(property "uuid" "11111111-2222-3333-4444-555555555555")
		(at 350 150 0)
		(unit 1)
		(in_bom yes)
		(on_board yes)
		(pin_numbers ())
		(pin_names ())
	)
	(wire (pt 300 300) (pt 350 150))'''
content = content.rstrip() + "\n" + extra + "\n)"

with open(dst, 'w') as f:
    f.write(content)

result = subprocess.run(
    [r".", "sch", "export", "netlist",
     "--output", r"\hardware\audit\test_myformat.net",
     dst],
    capture_output=True, text=True, timeout=30
)
print(f"Return code: {result.returncode}")
print(f"Stderr: {result.stderr.strip()[:300] if result.stderr else ''}")
