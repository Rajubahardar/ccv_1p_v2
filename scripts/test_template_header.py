#!/usr/bin/env python3
"""Test loading schematic with template header + my symbols."""
import subprocess, re, shutil

kicad_cli = r"."
out_dir = r"\hardware\audit"

# Copy template
src = r"."
with open(src, 'r') as f:
    template = f.read()

# Read my schematic symbols
with open(r"\hardware\ccv_1p_v2.kicad_sch", 'r') as f:
    my_content = f.read()

symbol_blocks = re.findall(r'\t\(symbol "([^"]+)"[\s\S]*?\n\t\)\n', my_content)
wire_blocks = re.findall(r'\t\(wire [\s\S]*?\)\n', my_content)

print(f"My symbols: {len(symbol_blocks)}, wires: {len(wire_blocks)}")

# Build test schematic: template header + my symbols/wires + closing paren
test = template.rstrip() + "\n"
test += "".join(symbol_blocks[:5])
test += "".join(wire_blocks[:5])
test += "\n)"

test_path = r"\hardware\test_template_header.kicad_sch"
with open(test_path, 'w') as f:
    f.write(test)

result = subprocess.run(
    [kicad_cli, "sch", "export", "netlist",
     "--output", f"{out_dir}\\test_template_header.net",
     test_path],
    capture_output=True, text=True, timeout=30
)
print(f"Return code: {result.returncode}")
print(f"Stderr: {result.stderr.strip()[:200] if result.stderr else ''}")
