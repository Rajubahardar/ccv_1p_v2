import re
path = r'.
txt = open(path, encoding='utf-8', errors='ignore').read()
parts = re.split(r'\(symbol\s+"', txt)[1:]
for want in ['Q_SCR_AGK', 'Q_Triac', 'D_Small', 'Fuse_Polarized_Small', 'Varistor', 'Resistor', 'Capacitor', 'Inductor']:
    for p in parts:
        name = p.split('"', 1)[0]
        if name == want:
            print('===== ', want)
            # crude pin dump: find (pin ... blocks with at and number/name
            for m in re.finditer(r'\(pin\b(.*?)\n\s*\)', p, re.S):
                block = m.group(1)
                at = re.search(r'\(at\s+([\d.\-]+)\s+([\d.\-]+)\s+([\d.\-]+)\)', block)
                num = re.search(r'\(number\s+"([^"]*)"\)', block)
                nm = re.search(r'\(name\s+"([^"]*)"\)', block)
                print('  at=(%s,%s,%s) num=%s name=%s' % (at.group(1), at.group(2), at.group(3), num.group(1) if num else '?', nm.group(1) if nm else '?'))
            break
