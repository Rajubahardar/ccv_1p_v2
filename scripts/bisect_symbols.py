#!/usr/bin/env python3
"""Test loading schematic with increasing number of symbols."""
import subprocess, re

kicad_cli = r"."
out_dir = r"\hardware\audit"

# Read full schematic
with open(r"\hardware\ccv_1p_v2.kicad_sch", 'r') as f:
    content = f.read()

# Find the last ')' position
last_paren = content.rindex(')')
header = content[:last_paren]

# Extract all symbol blocks and wire blocks
symbol_blocks = re.findall(r'\t\(symbol "([^"]+)"[\s\S]*?\n\t\)\n', content)
wire_blocks = re.findall(r'\t\(wire [\s\S]*?\)\n', content)
junction_blocks = re.findall(r'\t\(junction [\s\S]*?\)\n', content)

print(f"Symbols: {len(symbol_blocks)}, Wires: {len(wire_blocks)}, Junctions: {len(junction_blocks)}")

# Try loading with increasing numbers of symbols
for n in [1, 2, 5, 10, 20, 30, 40, 50, 67]:
    test = header + "\n"
    test += "".join(symbol_blocks[:n])
    test += "".join(wire_blocks[:n*2])  # proportional wires
    test += "".join(junction_blocks[:n])
    test += "\n)"
    
    test_path = r"\hardware\bisect_syms.kicad_sch"
    with open(test_path, 'w') as f:
        f.write(test)
    
    result = subprocess.run(
        [kicad_cli, "sch", "export", "netlist",
         "--output", f"{out_dir}\\bisect_syms.net",
         test_path],
        capture_output=True, text=True, timeout=30
    )
    status = "OK" if result.returncode == 0 else "FAIL"
    err = result.stderr.strip()[:80] if result.stderr else ''
    print(f"Symbols={n}: {status} {err}")
