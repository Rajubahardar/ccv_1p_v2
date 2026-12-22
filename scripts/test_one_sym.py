#!/usr/bin/env python3
"""Test adding one symbol to template schematic format."""
import shutil

# Copy template
src = r"."
dst = r"\hardware\test_one_sym.kicad_sch"
shutil.copy(src, dst)

# Read and add a symbol before the closing paren
with open(dst, 'r') as f:
    content = f.read()

# Insert a simple symbol before the last ')'
symbol = '''
	(symbol "Device:R")
	(symbol "Device:C")'''
content = content.rstrip() + "\n" + symbol + "\n)"

with open(dst, 'w') as f:
    f.write(content)

print(f"Wrote test schematic: {dst}")

import subprocess
result = subprocess.run(
    [r".", "sch", "export", "netlist",
     "--output", r"\hardware\audit\test_one_sym.net",
     dst],
    capture_output=True, text=True, timeout=30
)
print(f"Return code: {result.returncode}")
print(f"Stderr: {result.stderr.strip()[:200] if result.stderr else ''}")
