"""Writes model/SwapKind.bend from the keep laws of model/SwapStep.bend: python3 explore/rename/make_kind.py > model/SwapKind.bend"""
import re
from pathlib import Path
HERE = Path(__file__).parent; ROOT = HERE.parent.parent
src = (ROOT / 'model/SwapStep.bend').read_text()
KS = '+ks: +List<Bool>'

def split(s):
    out, d, cur = [], 0, ''
    for i, c in enumerate(s):
        if c in '([{<': d += 1
        if c in ')]}' or (c == '>' and s[i - 1] not in '-=<' and not s[max(0, i-2):i+2].count('<>')): d -= 1
        if c == ',' and d == 0: out.append(cur.strip()); cur = ''
        else: cur += c
    return out + [cur.strip()] if cur.strip() else out

def close(s, i):
    d = 0
    for j in range(i, len(s)):
        d += {'(': 1, ')': -1}.get(s[j], 0)
        if d == 0: return j

def calls(s, name):
    """places of name( in s, last first"""
    return [m.start() for m in re.finditer(r'(?<![\w.])' + re.escape(name) + r'\(', s)][::-1]

def edit(s, name, f):
    for i in calls(s, name):
        j = s.index('(', i); k = close(s, j)
        s = s[:i] + f(split(s[j + 1:k])) + s[k + 1:]
    return s

chunk = lambda n: re.search(r'^def ' + re.escape(n) + r'\(.*?(?=^(?:def|law|#) ?|\Z)', src, re.S | re.M)[0].rstrip()
CON = {'Track': 5, 'Oven': 4, 'Hub': 1, 'Cross': 1, 'Span': 5, 'Gate': 3, 'Lifter': 3, 'Stack': 3, 'Sink': 0, 'Fixed': 0}
CEL = {'Belt': 3, 'Smelt': 5, 'Held': 7, 'Lanes': 5, 'Stock': 8, 'Flips': 4, 'Lift': 3, 'Tray': 6, 'Still': 0}
con = lambda n, k, p, plus=True: f'B.{n}{{{", ".join(("+" if plus else "") + p + str(i) for i in range(k))}}}'

def take():
    o = ['def own_take(part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +tock: Bool, +ks: +List<Bool>, +me: Maybe<&2, Nat>, +a: M.Yes(own(ks, me, cell))) ->\n    M.Yes(own(ks, me, B.take(part, cell, dir, f, item, tock))):\n  match part:\n    case None{}:\n      {==}']
    good = {('Track', 'Belt'): 'belt_kind(M.meet(0n, dir, p2), p1, B.belt_of(f), c0, item, c1)', ('Oven', 'Smelt'): 'oven_kind(c0, c1, c2, c3, c4, item)',
            ('Hub', 'Held'): 'hub_kind(c0, f, item, c4, c5, c6)', ('Cross', 'Lanes'): 'cross_kind(p0, c0, c1, c2, c3, c4, dir, item, tock)',
            ('Span', 'Stock'): 'span_kind(p2, c0, c1, c2, c3, c4, c5, c6, c7, dir, f, item)',
            ('Stack', 'Tray'): 'tray_kind(B.loads(p0) && (Nat.is_eq(c4, 0n) && ((Nat.is_eq(c1, 0n) || B.is_item(c0, item)) && (Nat.is_lt(c1, 10n) && Bool.not(B.is_place(p1, B.index_of(f)))))), item, c1, c3, c4, c5)'}
    for p, k in CON.items():
        o.append(f'    case Some{{{con(p, k, "p")}}}:')
        if not any(a == p for a, _ in good): o.append('      {==}'); continue
        o.append('      match cell:\n        case None{}:\n          {==}')
        for c, n in CEL.items():
            o.append(f'        case Some{{{con(c, n, "c")}}}:')
            g = good.get((p, c))
            o.append('          ' + (f'own_kind(B.take(Some{{{con(p, k, "p", False)}}}, Some{{{con(c, n, "c", False)}}}, dir, f, item, tock), {"True" if c == "Smelt" else "False"}{{}}, ks, me, {g}, a)' if g else '{==}'))
    return '\n'.join(o)

def less():
    o = ['def own_less(cell: Maybe<&2, B.Cell>, item: M.Item, +ks: +List<Bool>, +me: Maybe<&2, Nat>, +a: M.Yes(own(ks, me, cell))) -> M.Yes(own(ks, me, B.less_one(cell, item))):\n  match cell:\n    case None{}:\n      {==}']
    for c, n in CEL.items():
        o.append(f'    case Some{{{con(c, n, "c")}}}:')
        o.append('      match item:\n' + '\n'.join(f'        case M.{i}{{}}:\n          a' for i in ('Coal', 'Sand', 'Silicon')) if c == 'Smelt' else '      ' + ('a' if c == 'Tray' else '{==}'))
    return '\n'.join(o)

PRED = 'fits_Work fitsM_Work fits_Moved fits_Passed fits_Sent fitsM_Sent fits_Fill fits_Pour fits_State fits_After'.split()
out = [(HERE / 'kind_head.bend').read_text().strip().replace('@TAKE@', take()).replace('@LESS@', less())]
m = re.search(r'^def own_down.*?(?=^def )', out[0], re.S | re.M)[0]
out[0] = out[0].replace(m, '', 1).replace('def own_get(', m + 'def own_get(', 1)
for p in PRED: out.append(re.sub(r'\bz\b', 'ks', chunk(p)).replace('ks: Nat', '+ks: +List<Bool>'))
names = [m[1] for m in re.finditer(r'^def keep_([\w.]+)\(', src, re.M) if m[1] not in ('after', 'step')]
fits = {n: re.search(r'-> M\.Yes\((\w+)\(z, ', chunk('keep_' + n).replace('\n', ' '))[1] if n not in ('tray_done', 'poured') else 'fits_Moved' for n in names}
BY_HAND = {'tray_done', 'poured', 'pour_out'}

def extra(n):
    """what a call of keep_n must bring besides"""
    return {'put': lambda a: 'YES', 'stored': lambda a: 'YES'}.get(n)

at = lambda w, to, h: f'own_at(ks, B.cells_of({w}), {to}, keep_cells_of(ks, {w}, {h}))'
def premise(n, t):
    head, body = t.split(':\n', 1)
    add = {'put': 'at(ks, i, smelt(c))', 'stored': 'own(ks, me, got)', 'flip': 'spot(ks, me, False{})', 'hand': 'own(ks, me, cell)', 'pass_to': 'own(ks, front, cell)',
           'requeue': 'at(ks, i, smelt(c))', 'settle': 'at(ks, i, smelt(moved(r)))', 'visit': 'own(ks, Some{i}, cell)'}.get(n)
    if add: head = head.replace(') -> M.Yes(fits', f', +own: M.Yes({add})) -> M.Yes(fits', 1)
    ap = lambda name, g: lambda a: f'{name}({", ".join(a + [g(a)])})'
    if n == 'stored': body = edit(body, 'keep_put', ap('keep_put', lambda a: 'own'))
    if n == 'flip': body = edit(body, 'keep_stored', ap('keep_stored', lambda a: '(%Equal.sym(Bool, smelt(B.toggle(f, y_3)), False{}, toggle_kind(f, y_3)) : M.Yes(spot(ks, me, _)); own)'))
    if n == 'hand':
        body = edit(body, 'keep_stored', ap('keep_stored', lambda a: 'own_take(' + a[1][len('B.take('):-1] + ', ks, me, own)'))
        # the flipped work's own proof first
        body = edit(body, 'keep_flip', ap('keep_flip', lambda a: 'own'))
        body = edit(body, 'keep_hand', lambda a: f'keep_hand({", ".join(a + [at(a[10], a[4], a[11])])})')
    elif n != 'hand': body = edit(body, 'keep_hand', lambda a: f'keep_hand({", ".join(a + [at(a[10], a[4], a[11])])})')
    if n == 'lifted': body = edit(body, 'keep_stored', ap('keep_stored', lambda a: f'own_less(B.cell_at(B.cells_of(y_1), Some{{from}}), item, ks, Some{{from}}, {at("y_1", "Some{from}", "h_got")})'))
    if n == 'pass_to': body = edit(body, 'keep_put', ap('keep_put', lambda a: 'own'))
    if n == 'pass_on': body = edit(body, 'keep_pass_to', ap('keep_pass_to', lambda a: at('w', 'front', 'h_w')))
    if n == 'requeue': body = re.sub(r'Sw\.set_fits\(ks, B\.Cell, (\w+), i, c, h_w\)', r'set_fits(ks, \1, i, c, h_w, own)', body)
    if n == 'put': body = re.sub(r'Sw\.set_fits\(ks, B\.Cell, (\w+), i, c, h_w\)', r'set_fits(ks, \1, i, c, h_w, own)', body)
    if n == 'settle': body = edit(body, 'keep_requeue', ap('keep_requeue', lambda a: 'own'))
    if n == 'visit': body = edit(body, 'keep_settle', ap('keep_settle', lambda a: '(%Equal.sym(Bool, smelt(moved(B.update(part, y_7, parts, t, i, w))), smelt(y_7), kind_update(part, y_7, parts, t, i, w)) : M.Yes(at(ks, i, _)); own)'))
    if n == 'run': body = edit(body, 'keep_visit', ap('keep_visit', lambda a: f'own_get(ks, cells_10, x_16, h_w)'))
    return head + ':\n' + body

KIND = {'crafted': 'True{}', 'heat': 'True{}', 'cook': 'True{}', 'dumped': 'True{}', 'dump': 'smelt(moved(r))', 'update': 'smelt(c)'}
def kind(n, t):
    head, body = t.split(':\n', 1)
    head = re.sub(r', \+h_\w+: M\.Yes\(\w+\(ks, \w+\)\)', '', head).replace('def keep_', 'def kind_').replace('(+ks: +List<Bool>, ', '(')
    e = re.search(r'-> M\.Yes\(fits_Moved\(ks, (.*)\)\)$', head)[1]
    head = head[:head.index(' -> M.Yes(')] + f' -> {{smelt(moved({e})) == {KIND.get(n, "False{}")} : Bool}}'
    rows = []
    for l in body.split('\n'):
        s = l.strip()
        if s.startswith('h_'): l = l[:len(l) - len(s)] + '{==}'
        m = re.match(r'keep_([\w.]+)\(', s)
        if m:
            if fits.get(m[1]) != 'fits_Moved': l = l[:len(l) - len(s)] + '{==}'
            else:
                a = [x for x in split(s[s.index('(') + 1:-1])[1:] if not re.match(r'(keep_|h_)', x)]
                l = l[:len(l) - len(s)] + f'kind_{m[1]}({", ".join(a)})'
                if n == 'update' and m[1] == 'dump':
                    l = ' ' * 14 + f'Equal.trans(Bool, smelt(moved(B.dump({", ".join(a)}))), smelt(moved({a[-1]})), True{{}}, kind_dump({", ".join(a)}), kind_cook{a[-1][len("B.cook"):]})'
        if n == 'hub_send' and rows and rows[-1].strip() == 'case True{}:': l = '      emptied_kind(item, 1n+k, sand, coal, silicon)'
        if n == 'phase_back' and rows and rows[-1].strip() == 'case None{}:': l = '      same_true(smelt(B.stock_add(i, sand, coal, silicon, take, turn, Nil{}, count, True{})), False{}, stock_kind(i, sand, coal, silicon, take, turn, Nil{}, count, True{}))'
        if n == 'out_go' and rows and 'case B.Sent{' in rows[-1]: l = '          less_kind(item_3, sand, coal, silicon, take, turn_2, buffer, count)'
        rows.append(l)
    return head + ':\n' + '\n'.join(rows)

HAND = '''def kind_tray_done(done: Bool, +k: Nat, +v: B.Work, +p: Nat, +last: Maybe<&2, M.Item>, +c: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>,
  h: {smelt(moved(B.pour_out(p, last, c, k, parts, t, i, near, v))) == False{} : Bool}) ->
    {smelt(moved(B.tray_done(done, k, v, n => w => B.pour_out(p, last, c, n, parts, t, i, near, w)))) == False{} : Bool}:
  match done:
    case True{}:
      {==}
    case False{}:
      h

def kind_poured(out: Maybe<&2, B.Sent>, +p: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +w: B.Work, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>,
  h: @+k:Nat -> @+v:B.Work -> {smelt(moved(B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v))) == False{} : Bool}) ->
    {smelt(moved(B.poured(out, last, count, turn, w, n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, parts, t, i, near, x)))) == False{} : Bool}:
  match out:
    case None{}:
      {==}
    case Some{B.Sent{+k, item, +v}}:
      kind_tray_done(Nat.is_eq(count, 1n), k, v, p, last, Nat.sub(count, 1n), parts, t, i, near, h(k, v))

def kind_pour_out(fuel: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: B.Work) ->
    {smelt(moved(B.pour_out(fuel, last, count, turn, parts, t, i, near, w))) == False{} : Bool}:
  match fuel:
    case 0n:
      {==}
    case 1n++p:
      kind_poured(B.unload(parts, t, i, near, turn, B.tray_offer(last), w), p, last, count, turn, w, parts, t, i, near,
        +k => +v => kind_pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v))'''

for n in names:
    t = re.sub(r'\bz\b', 'ks', chunk('keep_' + n)).replace('+ks: Nat', KS)
    t = '\n'.join(l for l in t.split('\n'))
    if n in BY_HAND: out.append(t)
    else: out.append(premise(n, t))
    if n == 'pour_out': out.append(HAND)
    elif fits[n] == 'fits_Moved' and n not in BY_HAND: out.append(kind(n, t))
out.append('''def kinds(cells: +List<B.Cell>) -> +List<Bool>:
  match cells:
    case Nil{}:
      Nil{}
    case Con{c, r}:
      smelt(c) <> kinds(r)

def same_self(b: Bool) -> M.Yes(same(b, b)):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def kinds_self(cells: +List<B.Cell>) -> M.Yes(fitsL_Cell(kinds(cells), cells)):
  match cells:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      M.joined(same(smelt(c), smelt(c)), fitsL_Cell(kinds(r), r), same_self(smelt(c)), kinds_self(r))''')
print('\n\n'.join(out))
