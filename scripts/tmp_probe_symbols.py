import re, sys
path = r'.
txt = open(path, encoding='utf-8', errors='ignore').read()
syms = sorted(set(re.findall(r'\(symbol\s+"([^"]+)"', txt)))
want = ['scr', 'triac', 'fuse', 'varistor', 'resistor', 'capacitor', 'inductor', 'diode', 'conn', 'pinheader', 'pwr_flag']
for s in syms:
    if any(k in s.lower() for k in want):
        print(s)
