"""First draft of an Auto file for any recipe: the changes that are the same everywhere. The rest is done by hand.

  python3 explore/genauto/port.py DIR/AutoX.bend > model/GenAutoX.bend        DIR: model/ of claude/bend2-auto

Changed: Blocks to GenBlocks (explore/genphase/port.py does the same), spots to GenAutoCert's, items to places in the
recipe's list, and the constants of the sums as a first argument: every def that names a sum gets +qq: Ta.Of, unless
it has the hall e, whose constants are S.h_q(e). explore/genauto/sums.json remembers which defs those are.
"""
import json
import re
import sys
from pathlib import Path
ROOT = Path(__file__).parent.parent.parent
MEMO = ROOT / 'explore/genauto/sums.json'
gen = (ROOT / 'model/GenBlocks.bend').read_text()
NEW = set(re.findall(r'^(?:def|type) ([\w.]+)', gen, re.M))
for m in re.finditer(r'^type \w+ is Data:\n((?:  .*\n)+)', gen, re.M):
    NEW |= set(re.findall(r'^  ([A-Z]\w*)\{', m[1], re.M))
SUMS = {'Tally': ['val', 'sum', 'Outlet', 'Owes', 'Outlets']}
GEN = {'Moves', 'Luck', 'PhaseEnd', 'PhaseLag'}


def args(text, i):
    """text[i] is an opening bracket: the parts between the commas, and where it closes"""
    deep, start, out = 0, i + 1, []
    for k in range(i, len(text)):
        c = text[k]
        if c in '([{':
            deep += 1
        elif c in ')]}':
            deep -= 1
            if not deep:
                out.append(text[start:k])
                return [a.strip() for a in out if a.strip()], k
        elif c == ',' and deep == 1:
            out.append(text[start:k])
            start = k + 1
    raise ValueError(text[i:i + 80])


def blocks(text):
    text = re.sub(r'(?<![\w.])B\.([a-zA-Z_][\w.]*)', lambda m: ('G.' if m[1] in NEW else 'B.') + m[1], text)
    text = re.sub(r'(?<![\w.])M\.Item\b', 'Nat', text)
    text = re.sub(r'(?<![\w.])M\.same_item\b', 'Nat.is_eq', text)
    text = re.sub(r'(?<![\w.])M\.(Load|push|Empty|One|Two|Three)\b', r'G.\1', text)
    N = r'(\+?\w+)'
    text = re.sub(r'G\.Oven\{' + ', '.join([N] * 4) + r'\}', r'G.Oven{\1, \2l, \2, \3, \4}', text)
    text = re.sub(r'G\.Lifter\{' + ', '.join([N] * 3) + r'\}', r'G.Lifter{\1, \2k, \2g, \2, \3}', text)
    text = re.sub(r'(case [^\n]*)G\.Sink\{\}', r'\1G.Sink{+goal}', text)
    text = text.replace('G.Sink{}', 'G.Sink{goal}')
    text = re.sub(r'(?<![\w.])B\.Smelt\{' + ', '.join([N] * 5) + r'\}', lambda m: f"G.Craft{{{'+' if m[1][0] == '+' else ''}mk, {m[1]}, {m[4]}, {m[5]}}}", text)
    text = re.sub(r'G\.Held\{' + ', '.join([N] * 7) + r'\}', r'G.Held{\1, \2, \3, \4, \5}', text)
    return re.sub(r'G\.Stock\{' + ', '.join([N] * 8) + r'\}', r'G.Stock{\1, \4, \5, \6, \7, \8}', text)


def spots(text):
    text = re.sub(r'(?<![\w.])Sp\.(Spot|Head|Drain|Link|Tail|Idle|Rest)\b', r'C.\1', text)
    text = text.replace('Sp.Melt{', 'C.Make{')
    out, i = '', 0
    for m in re.finditer(r'C\.(Make|Tail)\{', text):
        if m.start() < i:
            continue
        a, end = args(text, m.end() - 1)
        plus = '+' if a and a[0].startswith('+') else ''
        if m[1] == 'Tail' and len(a) == 6:
            a.append(plus + 'lsd' if re.fullmatch(r'\+?\w+', a[0]) or a[0] in ('True{}', 'False{}') else 'lsd')
        if m[1] == 'Make' and len(a) == 9:
            three = [x.lstrip('+') for x in a[4:7]]
            if re.fullmatch(r'([a-z])4 (?:\1)5 (?:\1)6', ' '.join(three)) or three == ['e', 'f', 'g']:
                three = three[:1]
            a[4:7] = [plus + three[0]] if len(three) == 1 else [plus + ('held' if three == ['coal', 'sand', 'made'] else 'HELD<' + '|'.join(three) + '>')]
        out += text[i:m.start()] + f'C.{m[1]}{{' + ', '.join(a) + '}'
        i = end + 1
    text = out + text[i:]
    text = re.sub(r'\+coal: Nat, \+sand: Nat, \+made: Nat', '+held: +List<Nat>', text)
    text = re.sub(r'  for \+coal: Nat\n  for \+sand: Nat\n  for \+made: Nat\n', '  for +held: +List<Nat>\n', text)
    return text.replace('coal, sand, made', 'held')


def pieces(text):
    """The text cut before every top-level line that isn't indented."""
    return re.split(r'(?m)^(?=(?:def|law|type) )', text)


def sums(text, me, names, memo):
    known = {f'{names[x]}.{f}' for x in memo for f in memo[x] if x in names}
    ps, own = pieces(text), set(SUMS.get(me, []))
    head = re.compile(r'(def|law) ([\w.]+)')
    def uses(p):
        return any(re.search(r'(?<![\w.])' + re.escape(k) + r'\(', p) for k in known) or \
            any(re.search(r'(?<![\w.])' + re.escape(k) + r'\(', p.split('\n', 1)[-1] if p.startswith('def ' + k + '(') else p) for k in own)
    byname = {}
    for p in ps:
        m = head.match(p)
        if m:
            byname.setdefault(m[2], '')
            byname[m[2]] += p
    def hall(p):
        return re.search(r'\+e: S\.Hall\b', p) is not None
    halls = {n for n, p in byname.items() if hall(p)}
    while True:
        more = {n for n, p in byname.items() if n not in own and n not in halls and uses(p)}
        if not more:
            break
        own |= more
    out = []
    for p in ps:
        m = head.match(p)
        if m:
            q = 'S.h_q(e)' if m[2] in halls else 'qq'
            for k in known | own:
                p = re.sub(r'(?<![\w.])(?<!def )(?<!law )' + re.escape(k) + r'\((?!~)', f'{k}({q}, ', p)
            if m[2] in own:
                if m[1] == 'law':
                    p = p.replace('\n', '\n  for +qq: Ta.Of\n', 1)
                elif f'law {m[2]}:' in text:
                    p = p.replace('(', '(qq, ', 1)
                else:
                    p = p.replace('(', '(+qq: Ta.Of, ', 1)
        out.append(p)
    memo[me] = sorted(own | set(SUMS.get(me, [])))
    return ''.join(out)


def main():
    path = Path(sys.argv[1])
    me = path.stem.replace('Auto', '')
    text = spots(blocks(path.read_text()))
    memo = json.loads(MEMO.read_text()) if MEMO.exists() else dict(SUMS)
    names = {x.replace('Auto', ''): y for x, y in re.findall(r'^import \./(\w+)\.bend as (\w+)', text, re.M)}
    text = sums(text, me, names, memo)
    heads = {}
    for x, y in re.findall(r'^import \./(\w+)\.bend as (\w+)\n', text, re.M):
        z = 'GenAuto' + x[4:] if x.startswith('Auto') and x not in ('AutoSums', 'AutoLine', 'AutoFill', 'AutoEntry', 'AutoPorts') else 'Gen' + x if x in GEN else x
        heads[z.replace('GenAutoPlan', 'GenAutoOk')] = y
    text = text.replace('Pl.door_way(', 'D.way_of(')
    body = re.sub(r'^import [^\n]*\n', '', text, flags=re.M)
    for y, z in (('C', 'GenAutoCert'), ('G', 'GenBlocks'), ('Ta', 'GenAutoTally'), ('Kn', 'GenAutoKind'), ('D', 'GenAutoDoor')):
        body = re.sub(r'(?<![\w.])Pl\.(kind|kinds_of)\b', r'Kn.\1', body)
        if re.search(r'(?<![\w.])' + y + r'\.', body) and z not in heads and y not in heads.values():
            heads[z] = y
    heads = {z: y for z, y in heads.items() if re.search(r'(?<![\w.])' + y + r'\.', body)}
    print('import Base\n' + ''.join(f'import ./{z}.bend as {y}\n' for z, y in sorted(heads.items())) + body, end='')
    MEMO.write_text(json.dumps(memo, indent=0, sort_keys=True) + '\n')


main()
