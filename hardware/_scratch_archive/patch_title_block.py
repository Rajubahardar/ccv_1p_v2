import re
import sys
from pathlib import Path

AUTHOR_TEXT = "Author: Raju D. Bahardar"

def find_matching_paren(text, open_idx):
    depth = 0
    in_str = False
    esc = False
    for i in range(open_idx, len(text)):
        ch = text[i]
        if in_str:
            if esc:
                esc = False
            elif ch == "\\":
                esc = True
            elif ch == '"':
                in_str = False
        else:
            if ch == '"':
                in_str = True
            elif ch == "(":
                depth += 1
            elif ch == ")":
                depth -= 1
                if depth == 0:
                    return i
    raise ValueError(f"Unmatched '(' at index {open_idx}")

def find_top_level_block(text, keyword):
    depth = 0
    in_str = False
    esc = False
    pat = re.compile(r"\(" + re.escape(keyword) + r"(?=[\s)])")
    for i, ch in enumerate(text):
        if in_str:
            if esc:
                esc = False
            elif ch == "\\":
                esc = True
            elif ch == '"':
                in_str = False
            continue
        if ch == '"':
            in_str = True
            continue
        if ch == "(":
            depth += 1
            if depth == 2 and pat.match(text[i:]):
                return i, find_matching_paren(text, i)
        elif ch == ")":
            depth -= 1
    return None

def check_balanced(text):
    depth = 0
    in_str = False
    esc = False
    for ch in text:
        if in_str:
            if esc:
                esc = False
            elif ch == "\\":
                esc = True
            elif ch == '"':
                in_str = False
        else:
            if ch == '"':
                in_str = True
            elif ch == "(":
                depth += 1
            elif ch == ")":
                depth -= 1
                if depth < 0:
                    return False
    return depth == 0 and not in_str

def patch_text(text):
    if not check_balanced(text):
        raise ValueError("Unbalanced parentheses/quotes in input file; aborted safely.")
    nl = "\r\n" if "\r\n" in text else "\n"
    tb = find_top_level_block(text, "title_block")
    if tb is not None:
        s, e = tb
        block = text[s:e+1]
        if f'"{AUTHOR_TEXT}"' in block:
            return text, "ALREADY_SET"
        comment_pat = re.compile(r'\(comment\s+(\d+)\s+"((?:\\.|[^"\\])*)"\)')
        existing = {int(m.group(1)): m for m in comment_pat.finditer(block)}
        for num, m in sorted(existing.items()):
            if m.group(2).strip().lower().startswith("author:"):
                new_block = block[:m.start()] + f'(comment {num} "{AUTHOR_TEXT}")' + block[m.end():]
                out = text[:s] + new_block + text[e+1:]
                if not check_balanced(out):
                    raise ValueError("Post-edit parenthesis check failed.")
                return out, f"REPLACED_COMMENT_{num}"
        slot = next((k for k in range(1, 10) if k not in existing), None)
        if slot is None:
            raise ValueError("All comment slots 1..9 in title_block are full.")
        ind_m = re.search(r'\n([ \t]+)\(', block)
        child_ind = ind_m.group(1) if ind_m else "\t\t"
        close_m = re.search(r'\n([ \t]*)\)$', block)
        if close_m:
            pos = close_m.start()
            new_block = block[:pos] + f'{nl}{child_ind}(comment {slot} "{AUTHOR_TEXT}")' + block[pos:]
        else:
            new_block = block[:-1] + f' (comment {slot} "{AUTHOR_TEXT}")' + ")"
        out = text[:s] + new_block + text[e+1:]
        if not check_balanced(out):
            raise ValueError("Post-edit parenthesis check failed.")
        return out, f"ADDED_COMMENT_{slot}"
    anchor = (find_top_level_block(text, "paper")
              or find_top_level_block(text, "uuid")
              or find_top_level_block(text, "generator_version")
              or find_top_level_block(text, "version"))
    if anchor is None:
        raise ValueError("No top-level anchor found to insert title_block.")
    _, end_i = anchor
    tb_str = f'{nl}\t(title_block{nl}\t\t(comment 1 "{AUTHOR_TEXT}"){nl}\t)'
    out = text[:end_i+1] + tb_str + text[end_i+1:]
    if not check_balanced(out):
        raise ValueError("Post-edit parenthesis check failed.")
    return out, "CREATED_TITLE_BLOCK_COMMENT_1"

target = Path(sys.argv[1])
raw = target.read_text(encoding="utf-8")
updated, status = patch_text(raw)
if updated != raw:
    target.write_text(updated, encoding="utf-8", newline="")
print(f"{target.name} -> {status}")

tb = find_top_level_block(updated, "title_block")
if tb:
    print(updated[tb[0]:tb[1]+1])
