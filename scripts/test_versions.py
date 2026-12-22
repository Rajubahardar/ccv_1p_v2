#!/usr/bin/env python3
"""Test different KiCad schematic version strings."""
import subprocess, os

kicad_cli = r"."
out_dir = r"\hardware\audit"

versions = ["2025.02", "2024.01", "10.0.0", "6.0.0", "5.99", "20240312"]

for ver in versions:
    sch = f"""(kicad_sch
  (version {ver})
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
    path = f"\\hardware\\test_v{ver.replace('.', '_')}.kicad_sch"
    with open(path, 'w', encoding='utf-8') as f:
        f.write(sch)
    
    result = subprocess.run(
        [kicad_cli, "sch", "export", "netlist",
         "--output", f"{out_dir}\\test_v{ver.replace('.', '_')}.net",
         path],
        capture_output=True, text=True, timeout=30
    )
    status = "OK" if result.returncode == 0 else "FAIL"
    print(f"Version {ver}: {status} - {result.stderr.strip()[:100] if result.stderr else ''}")
