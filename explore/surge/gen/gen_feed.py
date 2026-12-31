# Writes src_bend/SurgeFeed.bend (what a feed does to its belt in a tick) and src_bend/SurgeFill.bend (the same
# in the invariant), from the texts of the pyratite proof with a sharper bound on the belt's wait.
from lib import *
src = open(f'{HERE}/pyra_feed.src').read()
h1 = src[src.index("# What the outside brings"):src.index("'''\ns = s.replace(\"# One more round before:\"")]
h2 = src[src.index("'''def plus_one(") + 3:src.index("# One more round before:''', 1)")]
h3 = src[src.index("'''def room_more(") + 3:src.index("# ---- The feed of block 5 ----''', 1)")]
h1 = h1.replace('# One more round before:', h2 + '# One more round before:', 1).replace('4x2 of PyraOne.bend', '5x3 of SurgeOne.bend').replace('explore/pyratite/gen_feed.py', 'explore/surge/gen/gen_feed.py')
KM = lambda b, low, k: f'Ta.K(rs, {b}, {low}, Nat.add(w0, Nat.mul({k}, step)))'
def rep(s, a, b, n=1):
    assert s.count(a) == n, (s.count(a), a)
    return s.replace(a, b)
h1 = rep(h1, '# From (level, b, low, n) to the state r:', '# w0: the most visits the belt needed before; an item makes it at most step more.\n# From (level, b, low, n) to the state r:')
h1 = rep(h1, 'def Went(+rs: +List<Ta.Page>, +most: Nat,', 'def Went(+rs: +List<Ta.Page>, +step: Nat, +w0: Nat,')
h1 = rep(h1, 'Ta.K(rs, b2, low2, most), {n2', KM('b2', 'low2', '1n+k') + ', {n2').replace('1n++k', '1n+k').replace('case Fr{+lv, count, +b2, +low2, n2, 1n+k}:', 'case Fr{+lv, count, +b2, +low2, n2, 1n++k}:')
h1 = rep(h1, 'def went_on(r: Fr, +rs: +List<Ta.Page>, +most: Nat,', 'def went_on(r: Fr, +rs: +List<Ta.Page>, +step: Nat, +w0: Nat,')
h1 = rep(h1, '+k0: Ta.K(rs, Li.push(b), low, most), w: Went(rs, most,', '+k0: Ta.K(rs, Li.push(b), low, Nat.add(w0, step)), w: Went(rs, step, Nat.add(w0, step),')
h1 = rep(h1, '-> Went(rs, most, level, b, low, n, more(r)):', '-> Went(rs, step, w0, level, b, low, n, more(r)):')
h1 = rep(h1, 'case Fr{+lv, +count, +b2, +low2, +n2, 1n+k}:', 'case Fr{+lv, +count, +b2, +low2, +n2, 1n++k}:')
h1 = rep(h1, '(%Equal.sym(Li.Pos, b2, Li.push(b), e2) : Ta.K(rs, _, low2, most); %Equal.sym(U32, low2, low, e3) : Ta.K(rs, Li.push(b), _, most); k0)',
  f"(%Equal.sym(Li.Pos, b2, Li.push(b), e2) : {KM('_', 'low2', '1n')}; %Equal.sym(U32, low2, low, e3) : {KM('Li.push(b)', '_', '1n')}; Ta.k_more(rs, Li.push(b), low, Nat.add(w0, step), Nat.add(w0, Nat.mul(1n, step)), k0, @lin{{{{ w0 + step <= w0 + (step + 0) }}}}))")
h1 = rep(h1, '      (c0, so) = cs\n      (c1, c2) = pc', '      (c0, so) = cs\n      (r3, r4) = r2\n      (c1, c2) = pc')
h1 = rep(h1, 'A.add_succ(Li.count(b), 1n+k)))), so), r2)), st)', 'A.add_succ(Li.count(b), 1n+k)))), so), (Ta.k_more(rs, b2, low2, Nat.add(Nat.add(w0, step), Nat.mul(1n+k, step)), Nat.add(w0, Nat.mul(2n+k, step)), r3, @lin{{ w0 + step + (step + x) <= w0 + (step + (step + x)) ||| x := Nat.mul(k, step) }}), r4))), st)')
s = imports('A', 'B', 'Game', 'G', 'M', 'Li', 'On', 'Se', 'Sf', 'Ta', 'R', 'T') + '\n' + h1 + h3
body = src[src.index("    s += f'''# ---- The feed of block {i} ----"):src.index("s = s.replace(\"# ---- The feed of block 5 ----\"")]
body = body.replace('+rs: +List<Ta.Page>, +most: Nat) -> Data', '+rs: +List<Ta.Page>, +step: Nat, +w0: Nat) -> Data').replace('Went(rs, most, level, b, low, n, r)', 'Went(rs, step, w0, level, b, low, n, r)')
body = rep(body, '+count: Nat, +rs: +List<Ta.Page>, +most: Nat, +e:', '+count: Nat, +rs: +List<Ta.Page>, +step: Nat, +w0: Nat, +e:')
body = rep(body, '+kp: Ta.K(rs, Li.push(b), low, most),', '+kp: Ta.K(rs, Li.push(b), low, Nat.add(w0, step)),')
body = rep(body, '1n+count, rs, most)) -> End_{i}(1n+m, {ENVA}, {OA}, {BA}, level, count, rs, most):', '1n+count, rs, step, Nat.add(w0, step))) -> End_{i}(1n+m, {ENVA}, {OA}, {BA}, level, count, rs, step, w0):')
body = rep(body, 'went_on(r, rs, most, level,', 'went_on(r, rs, step, w0, level,')
body = rep(body, '+okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{{}})), +wt: Nat, +k:', '+okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{{}})), +step: Nat, +sf: M.Yes(Sf.pages_soft(rs, rs, step)), +wt: Nat, +k:')
body = body.replace('level, count, rs, most):\n  match m ok', 'level, count, rs, step, wt):\n  match m ok').replace('Empty.absurd(End_{i}(0n, {ENVA}, {OA}, {BA}, level, count, rs, most)', 'Empty.absurd(End_{i}(0n, {ENVA}, {OA}, {BA}, level, count, rs, step, wt)')
body = rep(body, '+kp = {{Ta.k_push(rs, speed, most, True{{}}, okT, b, low, wt, k, and_true(Li.takes(b, low), tk)) : Ta.K(rs, Li.push(b), low, most)}}', '+kp = {{Sf.k_climb(rs, speed, most, step, okT, sf, b, low, wt, k, and_true(Li.takes(b, low), tk), tk) : Ta.K(rs, Li.push(b), low, Nat.add(wt, step))}}')
body = rep(body, 'step_{i}(q, {ENVA}, {OA}, {BA}, level, count, rs, most, e,', 'step_{i}(q, {ENVA}, {OA}, {BA}, level, count, rs, step, wt, e,')
body = rep(body, 'rs, speed, most, okT, most, kp,', 'rs, speed, most, okT, step, sf, Nat.add(wt, step), kp,')
body = body.replace('M.pick', 'M.pick')
import textwrap
FENV = f'{ENV}, {MX}'; FENVA = f'{ENVA}, {MXA}'
def feed_text(i):
    X = f'B{i}'; back = BACK[i]; it = i - 1; rot = ROT[i]
    oth = [b for b in BS + ['O'] if b != X]
    OD = ', '.join(f'+{k}: On.Bt' for k in oth) + ', ' + nat(XS) + ', +done: +List<Nat>'; OA = ', '.join(oth) + ', ' + ', '.join(XS) + ', done'
    W = lambda b, todo: f"On.work({mx()}, {', '.join(b if k == X else k for k in BS + ['O'])}, {', '.join(XS)}, done, {todo}, sold)"
    w0 = W('On.Bt{b, low, n}', 'todo'); w1 = W('On.Bt{Li.push(b), low, 0n}', f'M.wake(Nat.is_eq(n, 60n), {i}n, todo)')
    PF = f'Se.parts(tm, late, codes), t, Some{{{i}n}}, Game.{rot}{{}}, B.supply({back}n), {it}n'
    g = f'G.give({PF}, {w0})'; sent = f'G.sent(G.taken(_), {PF}, {w0})'
    bi = f'G.belt_in(U32.is_le(M.gap(), low) && True{{}}, Li.load({it}n, b), {it}n, 0, low)'
    BD = '+todo: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat'; BA = 'todo, sold, b, low, n'
    new = f'G.Belt{{Li.load({it}n, Li.push(b)), low, 0n}}'
    rnd = f'G.ripe_give(Nat.is_le(1n, level), {PF}, {w0})'
    go = lambda m, st: f'G.fill.go({m}, Se.parts(tm, late, codes), t, Some{{{i}n}}, Game.{rot}{{}}, {back}n, 1n, {it}n, {st})'
    F0 = f'G.Fill{{level, count, {w0}}}'
    d = dict(locals(), s='', ENV=FENV, ENVA=FENVA)
    exec(textwrap.dedent(body.replace("    s += f'''", "s += f'''", 1)) if False else body.replace("    s += f'''", "s += f'''", 1), d)
    return d['s']
s += ''.join(feed_text(i) for i in I)
write('SurgeFeed', s)
# ---- the invariant ----
t = open(f'{HERE}/PyraFill.src').read()
t = t[t.index('@def CR ='):].replace('Or.awake', 'Oc.awake')
t = rep(t, ', +hN: T.Le(N, q), +hM: T.Le(Nat.mul(most, N), q)\n', ', +hN: T.Le(N, q), +hS: T.Le(Nat.mul(step, N), q), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q))\n')
t = rep(t, '# What waits and is owed', '''@def SF = +step: Nat, +sf: M.Yes(Sf.pages_soft(rs, rs, step))

# Items went onto the belt (k + 1), which now needs v visits, at most step more for each.
def item_fed(full: Bool, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +w: Nat, i: Su.Item(N, q, C, E, R, a, n, lag, w, 0n), +e: T.Le(E, Nat.mul(5n, q)), +z: Nat, +k: Nat, +step: Nat, +most: Nat, +v: Nat,
  +hv: T.Le(v, Nat.add(w, Nat.mul(1n+k, step))), +hm: T.Le(v, most), +sd: Cr.Side(full, z, q, E, N, Nat.mul(1n+k, q)), +hN: T.Le(N, q), +hS: T.Le(Nat.mul(step, N), q), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q))) -> Su.Item(N, q, C, z, R, a, Nat.add(n, 1n+k), Nat.add(lag, N), v, 1n):
  (+i1, r) = i
  (+i2, i3) = r
  +m = {(%A.add_mul(n, 1n+k, q) : T.Le(_, Nat.mul(Nat.add(n, 1n+k), q)); A.le_refl(Nat.mul(Nat.add(n, 1n+k), q))) : T.Le(Nat.add(Nat.mul(n, q), Nat.mul(1n+k, q)), Nat.mul(Nat.add(n, 1n+k), q))}
  +x = {(%A.add_mul(w, Nat.mul(1n+k, step), N) : T.Le(Nat.mul(v, N), _); A.mul_le_mul_r(v, Nat.add(w, Nat.mul(1n+k, step)), N, hv)) : T.Le(Nat.mul(v, N), Nat.add(Nat.mul(w, N), Nat.mul(Nat.mul(1n+k, step), N)))}
  +y = {(%Equal.sym(Nat, Nat.mul(Nat.mul(1n+k, step), N), Nat.mul(1n+k, Nat.mul(step, N)), A.mul_assoc(1n+k, step, N)) : T.Le(_, Nat.mul(1n+k, q)); A.mul_le_mul_l(1n+k, Nat.mul(step, N), q, hS)) : T.Le(Nat.mul(Nat.mul(1n+k, step), N), Nat.mul(1n+k, q))}
  (Cr.item_fed.one(full, N, q, C, E, R, a, n, lag, z, k, i1, e, sd, hN, m),
    (@lin{{ lag + N + vN <= aq + (nk + (R + C)) + (5*q + (N + 0)) ||| lag + wN <= aq + (nq + (R + C)) + (5*q + 0) :: i2 ||| nq + (q + kq) <= nk :: m ||| vN <= wN + sN :: x ||| sN <= q + kq :: y ||| aq := Nat.mul(a, q) ||| nq := Nat.mul(n, q) ||| kq := Nat.mul(k, q) ||| nk := Nat.mul(Nat.add(n, 1n+k), q) ||| vN := Nat.mul(v, N) ||| wN := Nat.mul(w, N) ||| sN := Nat.mul(Nat.mul(1n+k, step), N) }},
      A.le_trans(Nat.mul(v, N), Nat.mul(most, N), Nat.mul(5n, q), A.mul_le_mul_r(v, most, N, hm), h5)))

# What waits and is owed''')
OLD = 'old: In.In(rs, N, q, C, E, R, lag, a, 0n, b, low, n)'
i0 = t.index('# Items went in.'); i1 = t.index('def In_of(')
t = t[:i0] + '''# Items went in.
def went_two(@STOOD, @SF, +k: Nat, +b: Li.Pos, +low: U32, +n: Nat, +b2: Li.Pos, +low2: U32, +n2: Nat, +w: Nat, +ct: {Li.count(b2) == Nat.add(Li.count(b), 1n+k) : Nat}, +so: M.Yes(Li.some(b2)), kk: Sf.Two(rs, b2, low2, Nat.add(w, Nat.mul(1n+k, step)), most), +z2: {n2 == 0n : Nat},
  +ee: T.Le(E, Nat.mul(5n, q)), +sd: Cr.Side(Nat.is_le(5n, lv), @Z, q, E, N, Nat.mul(1n+k, q)), +hN: T.Le(N, q), +hS: T.Le(Nat.mul(step, N), q), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), i: Su.Item(N, q, C, E, R, a, Li.count(b), lag, w, 0n)) ->
    In.In(rs, N, q, C, @Z, R, Nat.add(lag, N), a, Oc.awake(n2), b2, low2, n2):
  (+v, r1) = kk
  (+k1, r2) = r1
  (hv, hm) = r2
  %Equal.sym(Nat, n2, 0n, z2) : In.In(rs, N, q, C, @Z, R, Nat.add(lag, N), a, Oc.awake(_), b2, low2, _)
  (v, (k1, ((%Equal.sym(Nat, Li.count(b2), Nat.add(Li.count(b), 1n+k), ct) : Su.Item(N, q, C, @Z, R, a, _, Nat.add(lag, N), v, 1n); item_fed(Nat.is_le(5n, lv), N, q, C, E, R, a, Li.count(b), lag, w, i, ee, @Z, k, step, most, v, hv, hm, sd, hN, hS, h5)), dry_some(b2, low2, 0n, so, {==}))))

''' + t[i1:]
t = rep(t, 'def fill_in(x: Fe.Fr, @TB, @CR, @CRF,', 'def fill_in(x: Fe.Fr, @TB, @SF, @CR, @CRF,')
t = rep(t, 'old: In.In(rs, N, q, C, Cr.credit(level, g, q, ew), R, lag, a, 0n, b, low, n), went: Fe.Went(rs, most, Nat', '+w: Nat, +kw: Ta.K(rs, b, low, w), +it: Su.Item(N, q, C, Cr.credit(level, g, q, ew), R, a, Li.count(b), lag, w, 0n), dr: In.Dry(b, low, n), went: Fe.Went(rs, step, w, Nat')
t = rep(t, 'op3, ee, ez, sd, old)), ez)', 'op3, ee, ez, sd, (w, (kw, (it, dr))))), ez)')
t = rep(t, '(went_in(@TBA, @CRA, C, Cr.credit(level, g, q, ew), R, a, lag, lv, came, k, b, low, n, b2, low2, n2, c0, so, kk, e4, ee, ez, sd, hN, hM, old), ez)',
  '(went_two(@TBA, @CRA, C, Cr.credit(level, g, q, ew), R, a, lag, lv, came, step, sf, k, b, low, n, b2, low2, n2, w, c0, so, Sf.k_two(rs, speed, most, ok, b2, low2, Nat.add(w, Nat.mul(1n+k, step)), kk), e4, ee, sd, hN, hS, h5, it), ez)')
t = imports('S', 'A', 'M', 'Cr', 'Fe', 'In', 'Li', 'Oc', 'Sf', 'Su', 'Ta', 'R', 'T') + '''
# The rounds of a feed and the item's inequality together: after the start of a
# tick a belt is as PyraIn.In says again, with what the supply still owes.
# Written by explore/surge/gen/gen_feed.py and fill.py.

''' + t
write('SurgeFill', t)
