"""Puts every definition after the ones it uses, and otherwise keeps the order. Bend checks definitions in file order."""
import re
def order(s):
    parts = re.split(r'\n(?=(?:# [^-]|def |type ))', '\n' + s); head = parts[0]; blocks = []; note = ''
    for p in parts[1:]:
        if p.startswith('#') and not re.search(r'^(?:def|type) ', p, re.M): note += '\n' + p; continue
        blocks.append((note, p)); note = ''
    name = lambda p: re.search(r'^(?:def|type) ([\w.]+)', p, re.M).group(1)
    at = {name(p): i for i, (_, p) in enumerate(blocks)}; out = []; seen = set()
    word = re.compile(r'(?<![\w.])[A-Za-z_][\w]*(?:\.[A-Za-z_]\w*)*')
    def put(i):
        if i in seen: return
        seen.add(i)
        for w in word.findall(re.sub(r'(?m)^#.*$', '', blocks[i][1])):
            if w in at and at[w] != i: put(at[w])
        out.append(''.join(blocks[i][0]) + '\n' + blocks[i][1])
    for i in range(len(blocks)): put(i)
    return head + ''.join(out) + note
