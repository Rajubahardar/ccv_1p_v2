#!/usr/bin/env python3
"""Check paren balance in KiCad schematic."""
path = r"\hardware\ccv_1p_v2.kicad_sch"
with open(path, 'r', encoding='utf-8', errors='replace') as f:
    data = f.read()

depth = 0
in_str = False
esc = False
line = 1
errors = []

for i, ch in enumerate(data):
    if ch == '\n':
        line += 1
    if in_str:
        if esc:
            esc = False
        elif ch == '\\':
            esc = True
        elif ch == '"':
            in_str = False
        continue
    if ch == '"':
        in_str = True
    elif ch == '(':
        depth += 1
    elif ch == ')':
        depth -= 1
        if depth < 0:
            errors.append(f"Unexpected ')' at line {line}, col {i}")
            depth = 0  # reset to continue checking

if in_str:
    errors.append("Unterminated string literal")
if depth != 0:
    errors.append(f"Unbalanced parentheses (net depth={depth})")

if errors:
    for e in errors:
        print(f"ERROR: {e}")
else:
    print("PARENS OK: balanced")

print(f"Total lines: {line}, final depth: {depth}")
