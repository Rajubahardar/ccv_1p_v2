#!/usr/bin/env python3
"""Generate KiCad 10 schematic for ccv_1p_v2 8-SCR cycloconverter."""
import os, uuid

out_dir = r"\hardware"
os.makedirs(out_dir, exist_ok=True)

def sym(lib_id, ref, value, x, y, footprint="", mpn="", unit=1, orient=0):
    uuid_str = str(uuid.uuid4())
    lines = []
    lines.append(f'\t(symbol "{lib_id}"')
    lines.append(f'\t\t(property "Reference" "{ref}")')
    lines.append(f'\t\t(property "Value" "{value}")')
    if footprint:
        lines.append(f'\t\t(property "Footprint" "{footprint}")')
    if mpn:
        lines.append(f'\t\t(property "MPN" "{mpn}")')
    lines.append(f'\t\t(property "uuid" "{uuid_str}")')
    lines.append(f'\t\t(at {x} {y} {orient})')
    lines.append(f'\t\t(unit {unit})')
    lines.append(f'\t\t(in_bom yes)')
    lines.append(f'\t\t(on_board yes)')
    lines.append(f'\t)')
    return "\n".join(lines)

def wire(x1, y1, x2, y2):
    return f'\t(wire (pt {x1} {y1}) (pt {x2} {y2}))'

def junction(x, y):
    return f'\t(junction (pt {x} {y}))'

parts = []

parts.append('(kicad_sch')
parts.append('\t(version 20250114)')
parts.append('\t(generator "eeschema")')
parts.append('\t(generator_version "9.0")')
parts.append(f'\t(uuid "{str(uuid.uuid4())}")')
parts.append('\t(paper "A4")')
parts.append('\t(lib_symbols)')
parts.append('\t(sheet_instances')
parts.append('\t\t(path "/"')
parts.append('\t\t\t(page "1")')
parts.append('\t\t)')
parts.append('\t)')
parts.append('\t(embedded_fonts no)')

# --- Mains input power flags ---
parts.append(sym("power:PWR_FLAG", "PWR1", "", 50, 300))
parts.append(sym("power:PWR_FLAG", "PWR2", "", 50, 500))

# --- Fuse F1 ---
parts.append(sym("Device:Fuse_Polarized_Small", "F1", "10A", 200, 300,
                 footprint="Fuse:Fuse_0805_2012Metric",
                 mpn="10A HBC 250V 1500A"))

# --- MOV ---
parts.append(sym("Device:Varistor", "MOV1", "275VAC", 100, 100,
                 footprint="Package_DIP:DIP-6_W7.62mm",
                 mpn="MOV-275VAC"))

# --- 8 SCRs Q1-Q8 ---
scr_positions = {
    'Q1': (350, 150), 'Q2': (350, 250), 'Q3': (500, 150), 'Q4': (500, 250),
    'Q5': (350, 550), 'Q6': (350, 650), 'Q7': (500, 550), 'Q8': (500, 650),
}
scr_footprint = "Package_TO_SOT_THT:TO-220-3_Horizontal_TabDown"
scr_mpn = "CLA16E1200PN"
for q, (x, y) in scr_positions.items():
    parts.append(sym("Device:Q_SCR_AGK", q, scr_mpn, x, y,
                     footprint=scr_footprint, mpn=scr_mpn))

# --- 8 Optotriacs U1-U8 ---
for u, (x, y) in [('U1', (350, 50)), ('U2', (350, 350)), ('U3', (500, 50)), ('U4', (500, 350)),
                   ('U5', (350, 750)), ('U6', (350, 850)), ('U7', (500, 750)), ('U8', (500, 850))]:
    parts.append(sym("Device:Q_Triac", u, "MOC3052M", x, y,
                     footprint="Package_DIP:DIP-6_W10.16mm",
                     mpn="MOC3052M"))

# --- Gate resistors ---
for q, (x, y) in scr_positions.items():
    parts.append(sym("Device:R", f"Rg{q[1]}", "470R", x-100, y,
                     footprint="Resistor_SMD:R_0805_2012Metric"))

# --- Gate diodes ---
for q, (x, y) in scr_positions.items():
    parts.append(sym("Device:D_Small", f"Dg{q[1]}", "1N4007", x-50, y,
                     footprint="Diode_THT:D_DO-41_SOD81_P10.16mm_Horizontal",
                     mpn="1N4007"))

# --- G-K bleed resistors ---
for q, (x, y) in scr_positions.items():
    parts.append(sym("Device:R", f"Rgk{q[1]}", "1k", x+100, y,
                     footprint="Resistor_SMD:R_0805_2012Metric"))

# --- Snubber RC ---
for q, (x, y) in scr_positions.items():
    parts.append(sym("Device:R", f"Rsn{q[1]}", "100R", x+200, y-50,
                     footprint="Resistor_SMD:R_0805_2012Metric"))
    parts.append(sym("Device:C", f"Csn{q[1]}", "0.1uF", x+200, y+50,
                     footprint="Capacitor_SMD:C_0805_2012Metric"))

# --- LC filter ---
parts.append(sym("Device:L", "Lf", "2mH", 700, 300,
                 footprint="Inductor_SMD:L_0805_2012Metric"))
parts.append(sym("Device:C", "Cf", "4.7uF", 700, 500,
                 footprint="Capacitor_SMD:C_0805_2012Metric"))

# --- RL load ---
parts.append(sym("Device:R", "Rload", "35R", 900, 300,
                 footprint="Resistor_SMD:R_0805_2012Metric"))
parts.append(sym("Device:L", "Lload", "47mH", 900, 500,
                 footprint="Inductor_SMD:L_0805_2012Metric"))

# --- Output flags ---
parts.append(sym("power:PWR_FLAG", "PWR3", "", 950, 250))
parts.append(sym("power:PWR_FLAG", "PWR4", "", 950, 550))

# --- Header J_CTRL 2x06 (12-pin) ---
parts.append(sym("Connector:Conn_01x12_Pin", "J_CTRL", "2x06 Header", 500, 750,
                 footprint="Connector_PinHeader_2.54mm:PinHeader_1x12_P2.54mm_Horizontal",
                 mpn="2x06 Keyed Header"))

# --- Wires ---
parts.append(wire(80, 300, 180, 300))
parts.append(wire(220, 300, 300, 300))
parts.append(wire(300, 300, 300, 150))
parts.append(junction(300, 150))
parts.append(wire(300, 150, 350, 150))
parts.append(wire(300, 300, 300, 250))
parts.append(junction(300, 250))
parts.append(wire(300, 250, 350, 250))
parts.append(wire(300, 180, 500, 180))
parts.append(junction(500, 180))
parts.append(wire(500, 180, 500, 150))
parts.append(wire(300, 520, 500, 520))
parts.append(junction(500, 520))
parts.append(wire(500, 520, 500, 550))
parts.append(wire(420, 250, 420, 150))
parts.append(junction(420, 200))
parts.append(wire(420, 200, 600, 200))
parts.append(wire(600, 200, 600, 300))
parts.append(wire(600, 300, 700, 300))
parts.append(wire(420, 650, 420, 550))
parts.append(junction(420, 600))
parts.append(wire(420, 600, 600, 600))
parts.append(wire(600, 600, 600, 500))
parts.append(wire(600, 500, 700, 500))
parts.append(wire(700, 300, 700, 350))
parts.append(wire(700, 350, 700, 400))
parts.append(wire(700, 400, 700, 500))
parts.append(wire(700, 500, 700, 550))
parts.append(wire(850, 300, 900, 300))
parts.append(wire(850, 500, 900, 500))
parts.append(wire(80, 500, 180, 500))
parts.append(wire(180, 500, 300, 500))
parts.append(wire(300, 500, 500, 500))
parts.append(wire(450, 750, 470, 750))
parts.append(wire(470, 750, 470, 850))
parts.append(wire(80, 300, 80, 100))
parts.append(wire(80, 100, 120, 100))
parts.append(wire(120, 100, 120, 500))
for q, (x, y) in scr_positions.items():
    parts.append(wire(x-50, y+50, x-100, y))
parts.append(wire(70, 300, 100, 300))
parts.append(wire(70, 500, 100, 500))
parts.append(wire(970, 250, 1000, 250))
parts.append(wire(970, 550, 1000, 550))

parts.append(')')

sch_text = "\n".join(parts)

sch_path = os.path.join(out_dir, "ccv_1p_v2.kicad_sch")
with open(sch_path, "w", encoding="utf-8") as f:
    f.write(sch_text)

print(f"Wrote schematic: {sch_path} ({len(sch_text)} bytes)")

import re
sym_count = len(re.findall(r'\(symbol ', sch_text))
wire_count = len(re.findall(r'\(wire ', sch_text))
print(f"Symbols: {sym_count}, Wires: {wire_count}")
