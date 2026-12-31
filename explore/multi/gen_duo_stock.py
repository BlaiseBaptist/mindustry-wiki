#!/usr/bin/env python3
"""Writes src/MultiDuoStockA.bend and ...B.bend: how each crucible of the 6x4 hands out its silicon, from src/MultiCruStock.bend."""
import os, re
H = os.path.dirname(os.path.abspath(__file__)); src = open(f'{H}/src/MultiCruStock.bend').read()
def one(X):
    s = src; a = X == 'A'; me, way, co = ('0n', '6n', 'na') if a else ('1n', '7n', 'nb')
    def rep(x, y, n=None):
        nonlocal s
        assert x in s, x
        s = s.replace(x, y)
    # the model
    def work(m):
        moving, todo = m.group(1), m.group(2)
        t = f'Con{{1n, {todo}}}' if a else todo
        return (f'D.work(m0, x, {moving}, M, S, C, Y' if a else f'D.work(x, m0, M, {moving}, S, C, Y') + f', z0, z1, z3, done, {t}, sold)'
    s = re.sub(r'Cu\.work\(m0, S, C, Y, (On\.Bt\{(?:[^{}]|\{[^{}]*\})*\}), z0, z1, z3, done, (todo|M\.wake\(Nat\.is_eq\(nap, 60n\), 7n, todo\)), sold\)', work, s); assert 'Cu.work' not in s
    rep('@def L = +late: Bool, +gain: U32, +full: U32, +codes: +List<Nat>, +t: B.Tick', '@def L = +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick'); rep('@def LA = late, gain, full, codes, t', '@def LA = tm, late, na, nb, t')
    rep('B.permute(codes, Co.sides())', f'B.permute({co}, D.sides_{X.lower()}())'); rep('Cu.parts(late, gain, full, @NEAR)', 'D.parts(tm, late, na, nb)')
    rep('@def E = +m0: Cu.Kt, +s', '@def E = +m0: Cu.Kt, +x: Cu.Kt, +M: On.Bt, +s'); rep('@def EA = m0, s', '@def EA = m0, x, M, s')
    rep('+n4: Nat, +n5: Nat, +n6: Nat', '+nm: Nat, +n8: Nat, +n9: Nat, +n10: Nat'); rep('n4, n5, n6, nap', ('nap, nm' if a else 'nm, nap') + ', n8, n9, n10'); rep('n4, n5, n6', 'nm, n8, n9, n10')
    s = s.replace('done, todo, ' + ('nap, nm' if a else 'nm, nap'), 'Nil{}, todo, ' + ('nap, nm' if a else 'nm, nap'))
    rep('t, 0n, @NEAR', f't, {me}, @NEAR'); rep('ord_wake_7', f'ord_wake_{way[0]}'); rep('7n, todo)', f'{way}, todo)')
    # the numbers
    rep(', +N: Nat, +V: Nat, +f', ', +f'); rep('ro, N, V, f', 'ro, f'); rep('+ro: +List<Ta.Page>, +N: Nat, +V: Nat, +nm', '+ro: +List<Ta.Page>, +nm'); rep('ro, N, V, 0n', 'ro, 0n'); rep('ro, N, V, ', 'ro, ')
    rep('3n+j', '2n+j'); s = re.sub(r'Nat\.mul\((due\([^()]*\)), N\)', r'\1', s); rep('Nat.mul(k, V)', 'Nat.mul(k, 10n)'); rep('Nat.mul(n, V)', 'Nat.mul(n, 10n)'); rep('Nat.add(Z, V)', 'Nat.add(Z, 10n)')
    rep('N15', '(10 + d)'.replace('(10', 'N10') if 0 else 'N10'); s = re.sub(r'@def N10 = .*', '@def N10 = (10 + d)', s); rep('(V + ', '(10 + '); rep('Z + V', 'Z + 10'); rep(' ||| 15 * N <= V :: hV', '')
    rep(', +hV: T.Le(Nat.mul(15n, N), V)', ''); rep('okO, jO, up, hV', 'okO, jO, up')
    rep('12n+due', '5n+due'); rep('12 + (x + f) <= 15 + (x + f)', '5 + (x + f) <= 10 + (x + f)')
    rep('On.slow(), 35n', 'On.quick(), 15n'); rep('Ex.rises', 'Qu.rises'); rep('Ex.k_rise', 'Qu.k_rise')
    # an offer
    i, j = s.index('def offered('), s.index('# ---- An item lands ----')
    B1 = 'On.Bt{b, low, nap}'; B2 = 'On.Bt{Li.push(b), low, 0n}'
    W = lambda b, t: (f'D.work(m0, x, {b}, M' if a else f'D.work(x, m0, M, {b}') + f', S, C, Y, z0, z1, z3, done, {t}, sold)'
    wk = f'M.wake(Nat.is_eq(nap, 60n), {way}, todo)'; T1, T2 = ('Con{1n, todo}', f'Con{{1n, {wk}}}') if a else ('todo', wk)
    k = lambda i: ', '.join(f'+{v}{i}' for v in 'sckypt'); kk = lambda i: ', '.join(f'{v}{i}' for v in 'sckypt')
    mv = 'b, low, nap'; oth = 'e1, e2, e3'
    call = f'Ou.offered_{X.lower()}(a, turn, tm, late, na, nb, {kk(0)}, {kk(1)}, {f"{mv}, {oth}" if a else f"{oth}, {mv}"}, a1, a2, a3, b1, b2, b3, g1, g2, g3, z0, z1, z3, done, {T1}, sold, t, e)'
    G = lambda t: f'Co.Gone(a, {W(B2, t)}, offer(turn, @LA, {W(B1, T1)}))'
    if a:
        full = lambda t: G(t).replace('m0', f'Cu.Kt{{{kk(0)}}}').replace(', x,', f', Cu.Kt{{{kk(1)}}},').replace(', M,', ', On.Bt{e1, e2, e3},').replace('S, C, Y', 'On.Bt{a1, a2, a3}, On.Bt{b1, b2, b3}, On.Bt{g1, g2, g3}')
        call = f'%wake_con(Nat.is_eq(nap, 60n), 6n, todo) : {full("_")}\n      {call}'
    s = s[:i] + (f'''def wake_con(b: Bool, +i: Nat, +todo: +List<Nat>) -> {{M.wake(b, i, Con{{1n, todo}}) == Con{{1n, M.wake(b, i, todo)}} : +List<Nat>}}:
  match b:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

''' if a else '') + f'''def offered(S: On.Bt, C: On.Bt, Y: On.Bt, M: On.Bt, m0: Cu.Kt, x: Cu.Kt, +a: Bool, @L, +turn: Nat, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +e: {{Li.takes(b, low) == a : Bool}}) ->
    {G(T2)}:
  match S C Y M m0 x:
    case On.Bt{{+a1, +a2, +a3}} On.Bt{{+b1, +b2, +b3}} On.Bt{{+g1, +g2, +g3}} On.Bt{{+e1, +e2, +e3}} Cu.Kt{{{k(0 if a else 1)}}} Cu.Kt{{{k(1 if a else 0)}}}:
      {call}

''' + s[j:]
    rep('offered(S, C, Y, Li.takes(b, low), @LA, tn, m0, z0', 'offered(S, C, Y, M, m0, x, Li.takes(b, low), @LA, tn, z0')
    s = s.replace('x => M.Both', 'w => M.Both').replace('moved(x, @EA) : G.Moved}, M.Both(Hold(x, @QA, done, tot, Z), calm_x(x))', 'moved(w, @EA) : G.Moved}, M.Both(Hold(w, @QA, done, tot, Z), calm_x(w))')
    # x is the other crucible: what the offers change is called w
    s = re.sub(r'\bsx\b', 'sx', s)
    out = []
    for block in re.split(r'(?=\n(?:def|@def|type|# ----) ?)', s):
        if re.match(r'\ndef ', block): block = block.replace('@+x:Sk', '@+w:Sk').replace('(x: Sk', '(w: Sk').replace('+x: Sk', '+w: Sk').replace('match x:\n    case Sk', 'match w:\n    case Sk').replace('match n x', 'match n w')
        out.append(block)
    s = ''.join(out).replace('fire: Bool, x: Sk', 'fire: Bool, w: Sk')
    s = re.sub(r'\b(moved|Hold|calm_x|calm_when|made_x|given_x|hold_as|count8|store|gives|on)\((n, |fire, )?x\b', lambda m: f'{m.group(1)}({m.group(2) or ""}w', s)
    s = s.replace('calm_when(fire, x)', 'calm_when(fire, w)')
    s = re.sub(r'\(\+x, r\) = s1', '(+w, r) = s1', s); s = s.replace('w => i => ends(n, w,', 'v2 => i => ends(n, v2,').replace('w => i => u => gives(n, w,', 'v2 => i => u => gives(n, v2,').replace('w => i => u => gives(7n, w,', 'v2 => i => u => gives(7n, v2,')
    s = re.sub(r'(case 0n:\n      )\(x, ', r'\1(w, ', s); s = re.sub(r'(case False\{\}:\n      )\(x, ', r'\1(w, ', s)
    # locals called x are sums
    s = re.sub(r'\+x = \{Nat\.mul\(k, 10n\) : Nat\}', '+xx = {Nat.mul(k, 10n) : Nat}', s); s = re.sub(r'(@lin\{\{[^@]*?(?:@N10)?[^@]*?\}\})', lambda m: re.sub(r'\bx\b', 'xx', m.group(1)), s)
    s = s.replace('import ./MultiCruOrder.bend as Or', 'import ./MultiDuoOne.bend as D\nimport ./MultiDuoOrder.bend as Or\nimport ./MultiDuoOut.bend as Ou\nimport ./MultiQuickUp.bend as Qu')
    s = re.sub(r'\n# How the crucible of the 3x4.*?\ndef due', f'''
# How crucible {X} of the 6x4 for two (MultiDuoOne.bend) hands out its silicon: eight
# offers when a craft ends, and from its store in every fifth tick.
# Written by explore/multi/gen_duo_stock.py and fill.py.
#
# k: silicon in it. f: ticks to the next tick with offers from the store. due(j, f) =
# 5 j + f: in so many ticks there is such a tick and its way out is open for sure. An
# item raises the belt's wait by 5 visits at most, and due by 10. tot: silicon in it and
# on the belt. Z: at least 10 k + due. x, M: the other crucible and its way out.

def due''', s, flags=re.S)
    open(f'{H}/src/MultiDuoStock{X}.bend', 'w').write(s)
one('A'); one('B')
