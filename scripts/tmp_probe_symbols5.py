import re

def top_blocks(s):
    i = 0; n = len(s); in_str = False; esc = False
    while i < n:
        if s[i] == '(':
            depth = 0; j = i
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
                            yield s[i:j+1]; break
                j += 1
            i = j + 1
        else:
            i += 1

path = r'.
txt = open(path, encoding='utf-8', errors='ignore').read()
parts = re.split(r'\(symbol\s+"', txt)[1:]
for p in parts:
    name = p.split('"', 1)[0]
    if name == 'Q_SCR_AGK':
        for block in top_blocks(p):
            if block.startswith('(pin'):
                print(block)
                print('-----')
        break
