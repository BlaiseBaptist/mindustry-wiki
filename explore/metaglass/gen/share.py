"""share(text, [(alias, path)]): drops from a Bend text the definitions that an imported file has
word for word, and puts the alias in front of their names and of any other name of that file that
the text uses but doesn't define."""
import re
DEBUG = False

def blocks(t):
    "[(kind, name, text)]: definitions with the comments before them; kind '' for anything else"
    out = []; cur = []
    def flush():
        if cur:
            body = '\n'.join(cur).strip('\n')
            m = re.search(r'^(def|type) ([\w.]+)', body, re.M)
            out.append((m.group(1) if m else '', m.group(2) if m else '', body))
            cur.clear()
    for l in t.split('\n'):
        if re.match(r'(def|type) ', l) and any(re.match(r'(def|type) ', x) for x in cur): 
            k = len(cur)                      # comments right above belong to the new one
            while k and (cur[k - 1].startswith('#') and not cur[k - 1].startswith('# ----')): k -= 1
            tail = cur[k:]; del cur[k:]; flush(); cur.extend(tail)
        elif l == '' and any(re.match(r'(def|type) ', x) for x in cur):
            flush(); continue
        cur.append(l)
    flush()
    return out

def bare(b): return '\n'.join(l for l in b.split('\n') if not l.startswith('#')).strip()

def names(b):
    "what a block defines"
    n = [b[1]]
    if b[0] == 'type': n += re.findall(r'^  (\w+)\{', b[2], re.M)
    return n

TOK = re.compile(r"(?<![\w.])[A-Za-z_]\w*(?:\.\w+)*")
def idents(t): return set(TOK.findall('\n'.join(l for l in t.split('\n') if not l.startswith('#'))))

def share(text, files):
    at = re.search(r'^(# ----|def |type )', text, re.M).start()
    head, text = text[:at], text[at:]
    mine = blocks(text)
    for alias, path in files:
        its = open(path).read(); its = its[re.search(r'^(# ----|def |type )', its, re.M).start():]
        theirs = {b[1]: b for b in blocks(its) if b[1]}
        same = {b[1] for b in mine if b[1] and b[1] in theirs and bare(b[2]) == bare(theirs[b[1]][2])}
        while True:       # one that uses a name of ours that isn't dropped is ours too
            kept = {n for b in mine if b[1] and b[1] not in same for n in names(b)}
            bad = {b[1] for b in mine if b[1] in same and idents(bare(b[2])) & kept}
            if not bad: break
            if DEBUG: print({b: idents(bare(theirs[b][2])) & kept for b in bad})
            same -= bad
        mine = [b for b in mine if b[1] not in same]
        own = {n for b in mine for n in names(b)}
        have = {n for b in theirs.values() for n in names(b)}
        caps = {n for n in have if n[0].isupper()}
        def fix(b):
            t = b[2]; out = []; pos = 0
            for m in TOK.finditer(t):
                ls = t.rfind('\n', 0, m.start()) + 1; w = m.group(0); nxt = t[m.end():m.end() + 1]; prv = t[m.start() - 1:m.start()]
                if t[ls:ls + 1] == '#' or w in own or w not in have: continue
                if re.search(r'[(,] \+?%s:|\(\+?%s:' % (w, w), t): continue            # a parameter
                if w in caps or nxt == '(' or prv == '~' or ('_' in w and nxt in ',)' and not re.search(r'(?<![\w.])%s( =|:|\})' % w, t)):
                    out.append(t[pos:m.start()] + alias + '.' + w); pos = m.end()
            return (b[0], b[1], ''.join(out) + t[pos:])
        mine = [fix(b) for b in mine]
    return head + '\n\n'.join(b[2] for b in mine) + '\n'
