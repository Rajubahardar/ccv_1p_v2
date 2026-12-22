import re, sys

sym_file = r"."
with open(sym_file, 'r', encoding='utf-8', errors='ignore') as f:
    txt = f.read()

symbols = re.findall(r'\(symbol\s+"([^"]+)"', txt)
print(f"Total symbols: {len(symbols)}")
for s in sorted(symbols):
    if any(k in s.lower() for k in ['thyristor', 'scr', 'triac', 'optocoupler', 'opto', 'fuse', 'varistor', 'diode', 'resistor', 'capacitor', 'inductor', 'header', 'conn_01x02', 'conn_02x06']):
        print(s)
