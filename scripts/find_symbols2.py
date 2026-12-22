import re

sym_file = r"."
with open(sym_file, 'r', encoding='utf-8', errors='ignore') as f:
    txt = f.read()

symbols = re.findall(r'\(symbol\s+"([^"]+)"', txt)
for s in sorted(symbols):
    if any(k in s.lower() for k in ['opto', 'd_sma', 'd_do', 'led', 'photo', 'triac']):
        print(s)

# Check Connector library for 2x06 header
conn_file = r"."
with open(conn_file, 'r', encoding='utf-8', errors='ignore') as f:
    txt = f.read()
symbols = re.findall(r'\(symbol\s+"([^"]+)"', txt)
print("\n--- Connector symbols (header related) ---")
for s in sorted(symbols):
    if 'header' in s.lower() or '02x' in s.lower() or '01x' in s.lower():
        print(s)
