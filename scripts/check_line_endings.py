with open(r"\hardware\ccv_1p_v2.kicad_sch", "rb") as f:
    my_data = f.read()
with open(r".", "rb") as f:
    tmpl_data = f.read()

print("My file has CRLF:", b"\r\n" in my_data)
print("My file has LF only:", b"\n" in my_data and b"\r\n" not in my_data)
print("Tmpl file has CRLF:", b"\r\n" in tmpl_data)
print("Tmpl file has LF only:", b"\n" in tmpl_data and b"\r\n" not in tmpl_data)
