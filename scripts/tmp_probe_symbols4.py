import re

def top_blocks(s, start_ch='(', end_ch=')'):
    # yield top-level balanced blocks starting at positions of start_ch
    i = 0
    n = len(s)
    in_str = False
    esc = False
    while i < n:
        if s[i] == start_ch:
            depth = 0
            j = i
            while j < n:
                c = s[j]
                if in_str:
                    if esc: esc = False
                    elif c == '\\': esc = True
                    elif c == '"': in_str = False
                else:
                    if c == '"': in_str = True
                    elif c == start_ch: depth += 1
                    elif c == end_ch:
                        depth -= 1
                        if depth == 0:
                            yield s[i:j+1]
                            break
                j += 1
            i = j + 1
        else:
            i += 1

path = r'.
txt = open(path, encoding='utf-8', errors='ignore').read()
parts = re.split(r'\(symbol\s+"', txt)[1:]
for want in ['Q_SCR_AGK', 'Q_Triac', 'D_Small', 'Fuse_Polarized_Small', 'Varistor', 'Resistor', 'Capacitor', 'Inductor']:
    for p in parts:
        name = p.split('"', 1)[0]
        if name == want:
            print('===== ', want)
            for block in top_blocks(p):
                if block.startswith('(pin'):
                    at = re.search(r'\(at\s+([\d.\-]+)\s+([\d.\-]+)\s+([\d.\-]+)\)', block)
                    num = re.search(r'\(number\s+"([^"]*)"\)', block)
                    nm = re.search(r'\(name\s+"([^"]*)"\)', block)
                    print('  at=%s num=%s name=%s' % (at.groups() if at else None, num.group(1) if num else '?', nm.group(1) if nm else '?'))
            break
