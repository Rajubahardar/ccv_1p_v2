import re

def balanced_blocks(s, i):
    # yield (start, end) of top-level balanced blocks starting at s[i]=='('
    depth = 0; j = i; n = len(s); in_str = False; esc = False
    while j < n:
        c = s[j]
        if in_str:
            if esc: esc = False
            elif c == '\\': esc = True
            elif c == '"': in_str = False
        else:
            if c == '"': in_str = True
            elif c == '(': depth += 1
            elif c == ')':
                depth -= 1
                if depth == 0:
                    return j
        j += 1
    return -1

def find_all(s, pat):
    res = []
    i = 0
    while True:
        i = s.find(pat, i)
        if i == -1: break
        res.append(i)
        i += 1
    return res

path = r'.
txt = open(path, encoding='utf-8', errors='ignore').read()
for want in ['Q_SCR_AGK', 'Q_Triac', 'D_Small', 'Fuse_Polarized_Small', 'Varistor']:
    i = txt.find('(symbol "%s"' % want)
    end = balanced_blocks(txt, i)
    sub = txt[i:end+1]
    print('===== %s [%d chars]' % (want, len(sub)))
    # find all (pin ... ) blocks recursively
    for m in find_all(sub, '(pin'):
        j = balanced_blocks(sub, m)
        block = sub[m:j+1]
        at = re.search(r'\(at\s+([\d.\-]+)\s+([\d.\-]+)\s+([\d.\-]+)\)', block)
        num = re.search(r'\(number\s+"([^"]*)"\)', block)
        nm = re.search(r'\(name\s+"([^"]*)"\)', block)
        print('  at=%s num=%s name=%s' % (at.groups() if at else None, num.group(1) if num else '?', nm.group(1) if nm else '?'))
    print()
