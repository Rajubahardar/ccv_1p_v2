import re
path = r'.
txt = open(path, encoding='utf-8', errors='ignore').read()
i = txt.find('(symbol "Q_SCR_AGK"')
print(txt[i:i+2500])
