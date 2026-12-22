#!/usr/bin/env python3
"""Debug: create a minimal KiCad schematic and test loading."""
import os

# Minimal valid KiCad 10 schematic
minimal = """(kicad_sch
  (version 2025.02)
  (generator "kicad")
  (generator_version "10.0.0")
  (uuid "11111111-2222-3333-4444-555555555555")
  (title_block
    (title "Test")
    (company "")
    (rev "1.0")
    (date "")
    (source "test")
    (company_rev "")
  )
  (lib_symbols ())
  (sheet
    (name "")
    (tstamps "")
    (title_block)
  )
)"""

path = r"\hardware\test_minimal.kicad_sch"
with open(path, 'w', encoding='utf-8') as f:
    f.write(minimal)

print(f"Wrote minimal schematic: {path}")

# Now test with kicad-cli
import subprocess
result = subprocess.run(
    [r".", "sch", "erc",
     "--format", "json",
     "--output", r"\hardware\audit\erc_test.json",
     path],
    capture_output=True, text=True, timeout=30
)
print(f"Return code: {result.returncode}")
print(f"Stdout: {result.stdout}")
print(f"Stderr: {result.stderr}")
