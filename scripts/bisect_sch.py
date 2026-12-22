#!/usr/bin/env python3
"""Bisect: try loading schematic with subsets of symbols."""
import subprocess, os, re

sch_path = r"\hardware\ccv_1p_v2.kicad_sch"
kicad_cli = r"."
out_dir = r"\hardware\audit"

# Read the schematic
with open(sch_path, 'r') as f:
    content = f.read()

# Find the last ')' and insert content before it
# Count how many symbols we can add before it fails
symbol_pattern = re.compile(r'\t\(symbol "([^"]+)"', re.MULTILINE)
all_symbols = symbol_pattern.findall(content)
print(f"Total symbols in schematic: {len(all_symbols)}")

# Try loading with just the header (no symbols)
header = content[:content.rindex(')')]
test_sch = header + "\n)"
test_path = r"\hardware\bisect_test.kicad_sch"
with open(test_path, 'w') as f:
    f.write(test_sch)

result = subprocess.run(
    [kicad_cli, "sch", "export", "netlist",
     "--output", f"{out_dir}\\bisect_test.net",
     test_path],
    capture_output=True, text=True, timeout=30
)
print(f"Empty schematic (header only): {result.returncode} - {result.stderr.strip()[:100] if result.stderr else ''}")
