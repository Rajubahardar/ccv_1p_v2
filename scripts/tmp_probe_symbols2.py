import re
path = r'.
txt = open(path, encoding='utf-8', errors='ignore').read()
# Split into symbol definitions
parts = re.split(r'\(symbol\s+"', txt)[1:]
for want in ['Q_SCR_AGK', 'Q_Triac', 'Resistor', 'Resistor_Small', 'Capacitor', 'Capacitor_Small', 'Inductor', 'Inductor_Small', 'D_Small', 'Diode', 'Fuse_Polarized_Small', 'Varistor']:
    for p in parts:
        name = p.split('"', 1)[0]
        if name == want:
            print('===== ', want)
            # find pins
            for m in re.finditer(r'\(pin\s+(?:([\w_]+)\s+)?([\w_]+)\s+line\s+\(at\s+([\d.\-]+)\s+([\d.\-]+)\s+([\d.\-]+)\)\s+\(length\s+([\d.]+)\)\s+\(name\s+"([^"]*)"\)\s+\(number\s+"([^"]*)"\)', p):
                print('  pin type=%s orient=%s at=(%s,%s,%s) len=%s name=%s num=%s' % (m.group(1), m.group(2), m.group(3), m.group(4), m.group(5), m.group(6), m.group(7), m.group(8)))
            break
