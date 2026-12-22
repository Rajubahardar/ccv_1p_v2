#!/usr/bin/env python3
"""Test adding wires to template schematic format."""
import shutil, subprocess

src = r"."
dst = r"\hardware\test_wires.kicad_sch"
shutil.copy(src, dst)

with open(dst, 'r') as f:
    content = f.read()

# Add symbols and wires before closing paren
extra = '''
	(symbol "Device:R")
	(symbol "Device:C")
	(wire (pt 100 100) (pt 200 100))
	(wire (pt 200 100) (pt 200 200))'''
content = content.rstrip() + "\n" + extra + "\n)"

with open(dst, 'w') as f:
    f.write(content)

result = subprocess.run(
    [r".", "sch", "export", "netlist",
     "--output", r"\hardware\audit\test_wires.net",
     dst],
    capture_output=True, text=True, timeout=30
)
print(f"Return code: {result.returncode}")
print(f"Stderr: {result.stderr.strip()[:200] if result.stderr else ''}")
