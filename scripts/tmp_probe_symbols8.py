import re
def balanced_blocks(s, i):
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
path = r'.
txt = open(path, encoding='utf-8', errors='ignore').read()
i = txt.find('(symbol "Q_Triac"')
end = balanced_blocks(txt, i)
sub = txt[i:end+1]
print(sub)
