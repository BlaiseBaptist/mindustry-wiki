# How far an item on a belt is from the end, in visits. From claude/bend-fable-whole
# (explore/fable-whole/fourruns/belts.py at 22aa761), made to serve two belts: text(belt) gives the
# lemmas for the supply belts (fast, 5 visits between items) or the outlet belt (slow, 12), with every
# name ending in _f or _o.
from linarith import lin, le, nat

import re
# speed; visits that cover a gap and three roundings; entries of the table; from the start to the end; from an open entrance
BELTS = {'f': (43003360, 5, 30, 13, 8), 'o': (18790482, 12, 66, 29, 18)}
G96 = 214748464        # the gap between items plus what three roundings may lose
V = 'T.val'
def v(x): return 'T.val(%s)' % x
def nt(x): return 'M.No(T.tall32(%s))' % x

FACTS = {}
def K(ty):
    """A closed fact proved by computing, as a named def: the kernel runs out of fuel on inline ones next to literals."""
    if ty not in FACTS: FACTS[ty] = 'k%d' % (len(FACTS) + 1)
    return FACTS[ty] + '()'
def facts(late):
    return ''.join('def %s() -> %s:\n  {==}\n\n' % (n, ty) for ty, n in FACTS.items() if ('del(' in ty) == late)

def text(belt):
    SPEED, ST, N, NEW, OP = BELTS[belt]
    W = SPEED - 32         # what a free item gains a visit at least
    FACTS.clear()
    NT1 = K('M.No(T.tall32(M.one()))'); NTH = K('M.No(T.tall32(536870912))'); NTT = K('M.No(T.tall32(1073741824))')
    NT0 = K('M.No(T.tall32(0))'); NTW = K('M.No(T.tall32(%d))' % W)
    dels = ', '.join(str(W * k) for k in range(1, N + 1))
    dels12 = ', '.join(str(W * k) for k in range(ST + 1, N + 1))
    T = []
    T.append(f'''
# ---- The items of a belt ({'supply' if belt == 'f' else 'outlet'}), speed {SPEED} ----

def Le(a: Nat, b: Nat) -> Data:
  {{Nat.is_le(a, b) == True{{}} : Bool}}
# ---- How far an item is from the end of its belt ----

def speed() -> U32:
  {SPEED}

#FACTS#
def below_refl(+x: U32) -> T.Below(x, x):
  T.val_le(x, x, A.le_refl(T.val(x)))

def nlt_below(+a: U32, +b: U32, e: M.No(U32.is_lt(a, b))) -> T.Below(b, a):
  T.val_le(b, a, T.nlt_val(a, b, e))

def pos_pick(b: Bool, +o: U32, +x: U32, +y: U32, +D: U32, hx: T.Below(o, (x + D : U32)), hy: T.Below(o, (y + D : U32))) ->
    T.Below(o, (M.pick(b, x, y) + D : U32)):
  match b:
    case True{{}}:
      hx
    case False{{}}:
      hy

def self_add(+o: U32, +D: U32, +to: {nt('o')}, +tD: {nt('D')}) -> T.Below(o, (o + D : U32)):
  T.val_le(o, (o + D : U32), {lin('vo <= voD', [('vo + vD <= voD', 'T.add_least(o, D, to, tD)')], dict(vo=v('o'), vD=v('D'), voD=v('(o + D : U32)')))})

def add_le(+a: U32, +b: U32, +h: U32, +k: U32, +th: {nt('h')}, +tk: {nt('k')}, +x: T.Below(a, h), +y: T.Below(b, k)) ->
    T.Below((a + b : U32), (h + k : U32)):
  T.val_le((a + b : U32), (h + k : U32), {lin('vab <= vhk', [('vab <= va + vb', 'T.add_most(a, b, T.small(a, h, x, th), T.small(b, k, y, tk))'),
      ('vh + vk <= vhk', 'T.add_least(h, k, th, tk)'), ('va <= vh', 'T.le_val(a, h, x)'), ('vb <= vk', 'T.le_val(b, k, y)')],
      dict(vab=v('(a + b : U32)'), vhk=v('(h + k : U32)'), va=v('a'), vb=v('b'), vh=v('h'), vk=v('k')))})

def add_zero(+o: U32, +p: U32, +z: U32, +tp: {nt('p')}, +tz: {nt('z')}, +hz: Le(T.val(z), 0n), +h: T.Below(o, (p + z : U32))) -> T.Below(o, p):
  T.val_le(o, p, {lin('vo <= vp', [('vo <= vpz', 'T.le_val(o, (p + z : U32), h)'), ('vpz <= vp + vz', 'T.add_most(p, z, tp, tz)'),
      ('vz <= 0', 'hz')], dict(vo=v('o'), vp=v('p'), vpz=v('(p + z : U32)'), vz=v('z')))})

# Adding a small constant k, counted as n.
def add_k(+w: U32, +k: U32, +n: Nat, +tw: {nt('w')}, +tk: {nt('k')}, +hk: Le(n, T.val(k))) -> Le(Nat.add(T.val(w), n), T.val((w + k : U32))):
  {lin('vw + n <= vwk', [('vw + vk <= vwk', 'T.add_least(w, k, tw, tk)'), ('n <= vk', 'hk')], dict(vw=v('w'), vk=v('k'), vwk=v('(w + k : U32)')))}

# A sum of a position and a step no larger than s rounds to 32 less at worst and stays short.
def round_sum(+p: U32, +x: U32, +s: U32, +tp: T.Below(p, M.one()), +xs: T.Below(x, s), +ys: T.Under(s, 536870912),
  +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824))) ->
    M.Both(Le(T.val((p + x : U32)), Nat.add(T.val(M.rounded((p + x : U32))), 32n)), {nt('M.rounded((p + x : U32))')}):
  +ts = {{T.small(s, 536870912, T.lt_le(s, 536870912, ys), {NTH}) : {nt('s')}}}
  +top = {{T.push_top(p, x, tp, T.lt_of(x, s, 536870912, xs, ys)) : T.Under((p + x : U32), 1073741824)}}
  +le = {{add_le(p, x, M.one(), s, {NT1}, ts, tp, xs) : T.Below((p + x : U32), (M.one() + s : U32))}}
  (T.round_loses((p + x : U32), top),
    T.small(M.rounded((p + x : U32)), 1073741824, T.rounded_under((p + x : U32), (M.one() + s : U32), 1073741824, le, top, cap), {NTT}))

def round_lo(+p: U32, +x: U32, +s: U32, +tp: T.Below(p, M.one()), +xs: T.Below(x, s), +ys: T.Under(s, 536870912),
  +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824))) -> Le(T.val((p + x : U32)), Nat.add(T.val(M.rounded((p + x : U32))), 32n)):
  T.first(Le(T.val((p + x : U32)), Nat.add(T.val(M.rounded((p + x : U32))), 32n)), {nt('M.rounded((p + x : U32))')}, round_sum(p, x, s, tp, xs, ys, cap))

def round_nt(+p: U32, +x: U32, +s: U32, +tp: T.Below(p, M.one()), +xs: T.Below(x, s), +ys: T.Under(s, 536870912),
  +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824))) -> {nt('M.rounded((p + x : U32))')}:
  T.second(Le(T.val((p + x : U32)), Nat.add(T.val(M.rounded((p + x : U32))), 32n)), {nt('M.rounded((p + x : U32))')}, round_sum(p, x, s, tp, xs, ys, cap))

# The heart of a free move: r is the rounded sum p + s, and D1 <= D0 + w with w + 32 <= s.
def lead_core(+o: U32, +p: U32, +s: U32, +w: U32, +D1: U32, +D0: U32, +r: U32,
  +tp: {nt('p')}, +ts: {nt('s')}, +tw: {nt('w')}, +t1: {nt('D1')}, +t0: {nt('D0')}, +tr: {nt('r')},
  +hr: Le(T.val((p + s : U32)), Nat.add(T.val(r), 32n)), +hw: T.Below((w + 32 : U32), s),
  +h: T.Below(o, (p + D1 : U32)), +t: T.Below(D1, (D0 + w : U32))) -> T.Below(o, (r + D0 : U32)):
  T.val_le(o, (r + D0 : U32), {lin('vo <= vrD0', [
      ('vo <= vpD1', 'T.le_val(o, (p + D1 : U32), h)'), ('vpD1 <= vp + v1', 'T.add_most(p, D1, tp, t1)'),
      ('v1 <= vD0w', 'T.le_val(D1, (D0 + w : U32), t)'), ('vD0w <= v0 + vw', 'T.add_most(D0, w, t0, tw)'),
      ('vp + vs <= vps', 'T.add_least(p, s, tp, ts)'), ('vps <= vr + 32', 'hr'),
      ('vw32 <= vs', 'T.le_val((w + 32 : U32), s, hw)'), ('vw + 32 <= vw32', 'add_k(w, 32, 32n, tw, %s, %s)' % (K('M.No(T.tall32(32))'), K('Le(32n, T.val(32))'))),
      ('vr + v0 <= vrD0', 'T.add_least(r, D0, tr, t0)')],
      dict(vo=v('o'), vp=v('p'), vs=v('s'), vw=v('w'), v1=v('D1'), v0=v('D0'), vr=v('r'), vps=v('(p + s : U32)'),
           vpD1=v('(p + D1 : U32)'), vD0w=v('(D0 + w : U32)'), vw32=v('(w + 32 : U32)'), vrD0=v('(r + D0 : U32)')))})

# The lead item: within D1 of the end before its move, within D0 after it.
def lead_gen(+p: U32, +s: U32, +w: U32, +D1: U32, +D0: U32,
  +tp: T.Below(p, M.one()), +ys: T.Under(s, 536870912), +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824)),
  +tw: {nt('w')}, +t1: {nt('D1')}, +t0: {nt('D0')}, +hw: T.Below((w + 32 : U32), s),
  +h: T.Below(M.one(), (p + D1 : U32)), +t: T.Below(D1, (D0 + w : U32))) ->
    T.Below(M.one(), (M.lead(p, s, M.one()) + D0 : U32)):
  +r = {{M.rounded((p + s : U32)) : U32}}
  +ts = {{T.small(s, 536870912, T.lt_le(s, 536870912, ys), {NTH}) : {nt('s')}}}
  +hr = {{round_lo(p, s, s, tp, below_refl(s), ys, cap) : Le(T.val((p + s : U32)), Nat.add(T.val(M.rounded((p + s : U32))), 32n))}}
  +tr = {{round_nt(p, s, s, tp, below_refl(s), ys, cap) : {nt('M.rounded((p + s : U32))')}}}
  +same = {{self_add(M.one(), D0, {NT1}, t0) : T.Below(M.one(), (M.one() + D0 : U32))}}
  +core = {{lead_core(M.one(), p, s, w, D1, D0, r, T.small(p, M.one(), tp, {NT1}), ts, tw, t1, t0, tr, hr, hw, h, t) : T.Below(M.one(), (r + D0 : U32))}}
  +low = {{pos_pick(U32.is_lt(M.one(), r), M.one(), M.one(), r, D0, same, core) : T.Below(M.one(), (M.lower(r, M.one()) + D0 : U32))}}
  pos_pick(U32.is_lt(M.one(), M.lower(r, M.one())), M.one(), M.one(), M.lower(r, M.one()), D0, same, low)

# max(a - b, 0) loses 32 at worst and stays on the belt.
def above_if(c: Bool, +a: U32, +b: U32, +z: U32, +ta: T.Below(a, M.one()), +hz: T.Below(z, M.one()), +e: {{U32.is_lt(b, a) == c : Bool}}) ->
    M.Both(Le(T.val(a), Nat.add(Nat.add(T.val(M.pick(c, M.rounded((a - b : U32)), z)), T.val(b)), 32n)),
      T.Below(M.pick(c, M.rounded((a - b : U32)), z), M.one())):
  match c:
    case True{{}}:
      +hb = {{{lin('vb <= va', [('1 + vb <= va', 'T.lt_val(b, a, e)')], dict(va=v('a'), vb=v('b')))} : Le(T.val(b), T.val(a))}}
      +in = {{T.below_trans((a - b : U32), a, M.one(), T.val_le((a - b : U32), a,
          {lin('vd <= va', [('vd + vb <= va', 'T.sub_val(a, b, hb)')], dict(va=v('a'), vb=v('b'), vd=v('(a - b : U32)')))}), ta) : T.Below((a - b : U32), M.one())}}
      +top = {{T.lt_of((a - b : U32), M.one(), 1073741824, in, {K('T.Under(M.one(), 1073741824)')}) : T.Under((a - b : U32), 1073741824)}}
      ({lin('va <= vr + vb + 32', [('va <= vd + vb', 'T.sub_keeps(a, b)'), ('vd <= vr + 32', 'T.round_loses((a - b : U32), top)')],
          dict(va=v('a'), vb=v('b'), vd=v('(a - b : U32)'), vr=v('M.rounded((a - b : U32))')))},
        T.rounded_under((a - b : U32), M.one(), M.one(), in, top, {K('M.Yes(T.capped(M.one(), M.one()))')}))
    case False{{}}:
      ({lin('va <= vz + vb + 32', [('va <= vb', 'T.nlt_val(b, a, e)')], dict(va=v('a'), vb=v('b'), vz=v('z')))}, hz)

def above_val(+a: U32, +b: U32, +ta: T.Below(a, M.one())) ->
    M.Both(Le(T.val(a), Nat.add(Nat.add(T.val(M.above(a, b)), T.val(b)), 32n)), T.Below(M.above(a, b), M.one())):
  above_if(U32.is_lt(b, a), a, b, 0, ta, {K('T.Below(0, M.one())')}, {{==}})

def above_lo(+a: U32, +b: U32, +ta: T.Below(a, M.one())) -> Le(T.val(a), Nat.add(Nat.add(T.val(M.above(a, b)), T.val(b)), 32n)):
  T.first(Le(T.val(a), Nat.add(Nat.add(T.val(M.above(a, b)), T.val(b)), 32n)), T.Below(M.above(a, b), M.one()), above_val(a, b, ta))

def above_in(+a: U32, +b: U32, +ta: T.Below(a, M.one())) -> T.Below(M.above(a, b), M.one()):
  T.second(Le(T.val(a), Nat.add(Nat.add(T.val(M.above(a, b)), T.val(b)), 32n)), T.Below(M.above(a, b), M.one()), above_val(a, b, ta))

# M.follow with the gap as an argument.
def follow_g(+q: U32, ahead: U32, g: U32, s: U32, limit: U32) -> U32:
  M.within(M.lower(M.rounded((q + M.lower(M.above(M.above(ahead, g), q), s) : U32)), limit))

# A follower held up by the item ahead ends within Dp + g96 of the end.
def jam_core(+o: U32, +q: U32, +ahead: U32, +g: U32, +g96: U32, +Dp: U32, +D: U32, +A2: U32, +r: U32,
  +tq: {nt('q')}, +ta: {nt('ahead')}, +tA: {nt('A2')}, +tr: {nt('r')}, +tg: {nt('g')}, +tg96: {nt('g96')}, +tDp: {nt('Dp')}, +tD: {nt('D')},
  +hg: T.Below((g + 96 : U32), g96), +hp: T.Below(o, (ahead + Dp : U32)), +t2: T.Below((Dp + g96 : U32), D),
  +f: Le(T.val(ahead), Nat.add(Nat.add(Nat.add(T.val(A2), T.val(q)), T.val(g)), 64n)),
  +hr: Le(T.val((q + A2 : U32)), Nat.add(T.val(r), 32n))) -> T.Below(o, (r + D : U32)):
  T.val_le(o, (r + D : U32), {lin('vo <= vrD', [
      ('vo <= vaDp', 'T.le_val(o, (ahead + Dp : U32), hp)'), ('vaDp <= va + vDp', 'T.add_most(ahead, Dp, ta, tDp)'),
      ('va <= vA2 + vq + vg + 64', 'f'), ('vq + vA2 <= vqA2', 'T.add_least(q, A2, tq, tA)'),
      ('vqA2 <= vr + 32', 'hr'), ('vDpg <= vD', 'T.le_val((Dp + g96 : U32), D, t2)'), ('vDp + vg96 <= vDpg', 'T.add_least(Dp, g96, tDp, tg96)'),
      ('vg96a <= vg96', 'T.le_val((g + 96 : U32), g96, hg)'), ('vg + 96 <= vg96a', 'add_k(g, 96, 96n, tg, %s, %s)' % (K('M.No(T.tall32(96))'), K('Le(96n, T.val(96))'))),
      ('vr + vD <= vrD', 'T.add_least(r, D, tr, tD)')],
      dict(vo=v('o'), va=v('ahead'), vq=v('q'), vg=v('g'), vDp=v('Dp'), vD=v('D'), vA2=v('A2'), vr=v('r'), vg96=v('g96'),
           vaDp=v('(ahead + Dp : U32)'), vqA2=v('(q + A2 : U32)'), vDpg=v('(Dp + g96 : U32)'), vg96a=v('(g + 96 : U32)'), vrD=v('(r + D : U32)')))})

# The step of a follower is the speed s (free) or what is left behind the item ahead, A2.
def follow_st(c: Bool, +q: U32, +ahead: U32, +g: U32, +s: U32, +w: U32, +g96: U32, +Dq: U32, +Dp: U32, +D: U32, +A2: U32,
  +tq: T.Below(q, M.one()), +ta: T.Below(ahead, M.one()), +ys: T.Under(s, 536870912), +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824)),
  +tw: {nt('w')}, +tg: {nt('g')}, +tg96: {nt('g96')}, +tDq: {nt('Dq')}, +tDp: {nt('Dp')}, +tD: {nt('D')},
  +hw: T.Below((w + 32 : U32), s), +hg: T.Below((g + 96 : U32), g96),
  +hq: T.Below(M.one(), (q + Dq : U32)), +hp: T.Below(M.one(), (ahead + Dp : U32)),
  +t1: T.Below(Dq, (D + w : U32)), +t2: T.Below((Dp + g96 : U32), D),
  +f: Le(T.val(ahead), Nat.add(Nat.add(Nat.add(T.val(A2), T.val(q)), T.val(g)), 64n)), +b2: T.Below(A2, M.one()),
  +e: {{U32.is_lt(s, A2) == c : Bool}}) ->
    T.Below(M.one(), (M.rounded((q + M.pick(c, s, A2) : U32)) + D : U32)):
  match c:
    case True{{}}:
      +hr = {{round_lo(q, s, s, tq, below_refl(s), ys, cap) : Le(T.val((q + s : U32)), Nat.add(T.val(M.rounded((q + s : U32))), 32n))}}
      +tr = {{round_nt(q, s, s, tq, below_refl(s), ys, cap) : {nt('M.rounded((q + s : U32))')}}}
      lead_core(M.one(), q, s, w, Dq, D, M.rounded((q + s : U32)), T.small(q, M.one(), tq, {NT1}), T.small(s, 536870912, T.lt_le(s, 536870912, ys), {NTH}), tw, tDq, tD, tr, hr, hw, hq, t1)
    case False{{}}:
      +xs = {{nlt_below(s, A2, e) : T.Below(A2, s)}}
      +hr = {{round_lo(q, A2, s, tq, xs, ys, cap) : Le(T.val((q + A2 : U32)), Nat.add(T.val(M.rounded((q + A2 : U32))), 32n))}}
      +tr = {{round_nt(q, A2, s, tq, xs, ys, cap) : {nt('M.rounded((q + A2 : U32))')}}}
      +r = {{M.rounded((q + A2 : U32)) : U32}}
      jam_core(M.one(), q, ahead, g, g96, Dp, D, A2, r, T.small(q, M.one(), tq, {NT1}), T.small(ahead, M.one(), ta, {NT1}), T.small(A2, M.one(), b2, {NT1}), tr, tg, tg96, tDp, tD, hg, hp, t2, f, hr)

# A follower: within Dq before its move and behind an item within Dp, within D after it,
# if D >= Dq - w (free) and D >= Dp + g96 (held up by the item ahead).
def follow_gen(+q: U32, +ahead: U32, +g: U32, +s: U32, +w: U32, +g96: U32, +Dq: U32, +Dp: U32, +D: U32,
  +tq: T.Below(q, M.one()), +ta: T.Below(ahead, M.one()), +ys: T.Under(s, 536870912), +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824)),
  +tw: {nt('w')}, +tg: {nt('g')}, +tg96: {nt('g96')}, +tDq: {nt('Dq')}, +tDp: {nt('Dp')}, +tD: {nt('D')},
  +hw: T.Below((w + 32 : U32), s), +hg: T.Below((g + 96 : U32), g96),
  +hq: T.Below(M.one(), (q + Dq : U32)), +hp: T.Below(M.one(), (ahead + Dp : U32)),
  +t1: T.Below(Dq, (D + w : U32)), +t2: T.Below((Dp + g96 : U32), D)) ->
    T.Below(M.one(), (follow_g(q, ahead, g, s, M.one()) + D : U32)):
  +A1 = {{M.above(ahead, g) : U32}}
  +A2 = {{M.above(A1, q) : U32}}
  +f1 = {{above_lo(ahead, g, ta) : Le(T.val(ahead), Nat.add(Nat.add(T.val(A1), T.val(g)), 32n))}}
  +b1 = {{above_in(ahead, g, ta) : T.Below(A1, M.one())}}
  +f2 = {{above_lo(A1, q, b1) : Le(T.val(A1), Nat.add(Nat.add(T.val(A2), T.val(q)), 32n))}}
  +b2 = {{above_in(A1, q, b1) : T.Below(A2, M.one())}}
  +f = {{{lin('va <= vA2 + vq + vg + 64', [('va <= vA1 + vg + 32', 'f1'), ('vA1 <= vA2 + vq + 32', 'f2')],
      dict(va=v('ahead'), vq=v('q'), vg=v('g'), vA1=v('A1'), vA2=v('A2')))} :
    Le(T.val(ahead), Nat.add(Nat.add(Nat.add(T.val(A2), T.val(q)), T.val(g)), 64n))}}
  +r = {{M.rounded((q + M.lower(A2, s) : U32)) : U32}}
  +same = {{self_add(M.one(), D, {NT1}, tD) : T.Below(M.one(), (M.one() + D : U32))}}
  +core = {{follow_st(U32.is_lt(s, A2), q, ahead, g, s, w, g96, Dq, Dp, D, A2, tq, ta, ys, cap, tw, tg, tg96, tDq, tDp, tD, hw, hg, hq, hp, t1, t2, f, b2, {{==}}) :
    T.Below(M.one(), (r + D : U32))}}
  +low = {{pos_pick(U32.is_lt(M.one(), r), M.one(), M.one(), r, D, same, core) : T.Below(M.one(), (M.lower(r, M.one()) + D : U32))}}
  pos_pick(U32.is_lt(M.one(), M.lower(r, M.one())), M.one(), M.one(), M.lower(r, M.one()), D, same, low)
''')
    T.append(f'''
# ---- Distances by visits: del(d) is what d free visits cover at least ----

def dels() -> +List<U32>:
  [{dels}]

def dels12() -> +List<U32>:
  [{dels12}]

def del(d: Nat) -> U32:
  T.lim_at(d, 0, dels())

#DELFACTS#

# Each entry is short, at least the one before and at most {W} more.
def falls(xs: +List<U32>, +low: U32) -> Bool:
  match xs:
    case Nil{{}}:
      True{{}}
    case Con{{+x, rest}}:
      Bool.not(T.tall32(x)) && (U32.is_le(low, x) && (U32.is_le(x, (low + {W} : U32)) && falls(rest, x)))

def falls_ok() -> M.Yes(falls(dels(), 0)):
  {{==}}

def del_nt(d: Nat, +low: U32, xs: +List<U32>, +tl: {nt('low')}, +ok: M.Yes(falls(xs, low))) -> {nt('T.lim_at(d, low, xs)')}:
  match d:
    case 0n:
      tl
    case 1n+p:
      match xs:
        case Nil{{}}:
          tl
        case Con{{+x, +rest}}:
          del_nt(p, x, rest, T.not_no(T.tall32(x), M.left(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + {W} : U32)) && falls(rest, x)), ok)),
            M.right(U32.is_le(x, (low + {W} : U32)), falls(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + {W} : U32)) && falls(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + {W} : U32)) && falls(rest, x)), ok))))

def del_up(d: Nat, +low: U32, xs: +List<U32>, +tl: {nt('low')}, +ok: M.Yes(falls(xs, low))) -> T.Below(T.lim_at(d, low, xs), T.lim_at(1n+d, low, xs)):
  match d:
    case 0n:
      match xs:
        case Nil{{}}:
          below_refl(low)
        case Con{{+x, +rest}}:
          M.left(U32.is_le(low, x), U32.is_le(x, (low + {W} : U32)) && falls(rest, x),
            M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + {W} : U32)) && falls(rest, x)), ok))
    case 1n+p:
      match xs:
        case Nil{{}}:
          below_refl(low)
        case Con{{+x, +rest}}:
          del_up(p, x, rest, T.not_no(T.tall32(x), M.left(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + {W} : U32)) && falls(rest, x)), ok)),
            M.right(U32.is_le(x, (low + {W} : U32)), falls(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + {W} : U32)) && falls(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + {W} : U32)) && falls(rest, x)), ok))))

def del_step(d: Nat, +low: U32, xs: +List<U32>, +tl: {nt('low')}, +ok: M.Yes(falls(xs, low))) ->
    T.Below(T.lim_at(1n+d, low, xs), (T.lim_at(d, low, xs) + {W} : U32)):
  match d:
    case 0n:
      match xs:
        case Nil{{}}:
          self_add(low, {W}, tl, {NTW})
        case Con{{+x, +rest}}:
          M.left(U32.is_le(x, (low + {W} : U32)), falls(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + {W} : U32)) && falls(rest, x),
            M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + {W} : U32)) && falls(rest, x)), ok)))
    case 1n+p:
      match xs:
        case Nil{{}}:
          self_add(low, {W}, tl, {NTW})
        case Con{{+x, +rest}}:
          del_step(p, x, rest, T.not_no(T.tall32(x), M.left(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + {W} : U32)) && falls(rest, x)), ok)),
            M.right(U32.is_le(x, (low + {W} : U32)), falls(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + {W} : U32)) && falls(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + {W} : U32)) && falls(rest, x)), ok))))

def del_ge(d: Nat, +low: U32, xs: +List<U32>, +ok: M.Yes(falls(xs, low))) -> T.Below(low, T.lim_at(d, low, xs)):
  match d:
    case 0n:
      below_refl(low)
    case 1n+(+p):
      match xs:
        case Nil{{}}:
          below_refl(low)
        case Con{{+x, +rest}}:
          T.below_trans(low, x, T.lim_at(p, x, rest),
            M.left(U32.is_le(low, x), U32.is_le(x, (low + {W} : U32)) && falls(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + {W} : U32)) && falls(rest, x)), ok)),
            del_ge(p, x, rest, M.right(U32.is_le(x, (low + {W} : U32)), falls(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + {W} : U32)) && falls(rest, x),
              M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + {W} : U32)) && falls(rest, x)), ok)))))

def del_mono_at(a: Nat, b: Nat, +low: U32, xs: +List<U32>, +ok: M.Yes(falls(xs, low)), h: Le(a, b)) ->
    T.Below(T.lim_at(a, low, xs), T.lim_at(b, low, xs)):
  match a b:
    case 0n q:
      del_ge(q, low, xs, ok)
    case 1n+p 0n:
      Empty.absurd(T.Below(T.lim_at(1n+p, low, xs), low), M.clash(h))
    case 1n+p 1n+q:
      match xs:
        case Nil{{}}:
          below_refl(low)
        case Con{{+x, +rest}}:
          del_mono_at(p, q, x, rest, M.right(U32.is_le(x, (low + {W} : U32)), falls(rest, x), M.right(U32.is_le(low, x), U32.is_le(x, (low + {W} : U32)) && falls(rest, x),
            M.right(Bool.not(T.tall32(x)), U32.is_le(low, x) && (U32.is_le(x, (low + {W} : U32)) && falls(rest, x)), ok))), h)

def del_tall(+d: Nat) -> {nt('del(d)')}:
  del_nt(d, 0, dels(), {NT0}, falls_ok())

def del_mono(+a: Nat, +b: Nat, h: Le(a, b)) -> T.Below(del(a), del(b)):
  del_mono_at(a, b, 0, dels(), falls_ok(), h)

def del_next(+d: Nat) -> T.Below(del(1n+d), (del(d) + {W} : U32)):
  del_step(d, 0, dels(), {NT0}, falls_ok())

# Twelve visits cover the gap between two items and three roundings.
def far(xa: +List<U32>, xb: +List<U32>, +la: U32, +lb: U32) -> Bool:
  match xa xb:
    case Con{{+x, ra}} Con{{+y, rb}}:
      U32.is_le((la + {G96} : U32), lb) && far(ra, rb, x, y)
    case _ _:
      U32.is_le((la + {G96} : U32), lb)

def far_ok() -> M.Yes(far(dels(), dels12(), 0, {W * ST})):
  {{==}}

def far_at(d: Nat, +la: U32, xa: +List<U32>, +lb: U32, xb: +List<U32>, +ok: M.Yes(far(xa, xb, la, lb)),
  +fa: Le(d, T.size_of(xa)), +fb: Le(d, T.size_of(xb))) -> T.Below((T.lim_at(d, la, xa) + {G96} : U32), T.lim_at(d, lb, xb)):
  match d:
    case 0n:
      match xa xb:
        case Con{{+x, +ra}} Con{{+y, +rb}}:
          M.left(U32.is_le((la + {G96} : U32), lb), far(ra, rb, x, y), ok)
        case Con{{x, ra}} Nil{{}}:
          ok
        case Nil{{}} rb:
          ok
    case 1n+p:
      match xa xb:
        case Con{{+x, +ra}} Con{{+y, +rb}}:
          far_at(p, x, ra, y, rb, M.right(U32.is_le((la + {G96} : U32), lb), far(ra, rb, x, y), ok), fa, fb)
        case Con{{x, ra}} Nil{{}}:
          Empty.absurd(T.Below((T.lim_at(1n+p, la, Con{{x, ra}}) + {G96} : U32), lb), M.clash(fb))
        case Nil{{}} rb:
          Empty.absurd(T.Below((la + {G96} : U32), T.lim_at(1n+p, lb, rb)), M.clash(fa))

def del_far(+d: Nat, +fit: Le(d, {N - ST}n)) -> T.Below((del(d) + {G96} : U32), del({ST}n+d)):
  far_at(d, 0, dels(), {W * ST}, dels12(), far_ok(), {lin('d <= %d' % N, [('d <= %d' % (N - ST), 'fit')])}, fit)

# ---- A deadline: the item reaches the end within d visits if nothing stops it ----

def pos(d: Nat, p: U32) -> Data:
  T.Below(M.one(), (p + del(d) : U32))

def pos_new() -> pos({NEW}n, 0):
  {{==}}

def pos_end(+p: U32, +tp: T.Below(p, M.one()), +h: pos(0n, p)) -> T.Below(M.one(), p):
  add_zero(M.one(), p, 0, T.small(p, M.one(), tp, {NT1}), {NT0}, {K('Le(T.val(0), 0n)')}, h)

def pos_at(+p: U32, +tp: T.Below(p, M.one()), +h: T.Below(M.one(), p)) -> pos(0n, p):
  T.below_trans(M.one(), p, (p + 0 : U32), h, self_add(p, 0, T.small(p, M.one(), tp, {NT1}), {NT0}))

def pos_mono(+d: Nat, +e: Nat, +p: U32, +tp: T.Below(p, M.one()), +le: Le(d, e), +h: pos(d, p)) -> pos(e, p):
  T.below_trans(M.one(), (p + del(d) : U32), (p + del(e) : U32), h,
    add_le(p, del(d), p, del(e), T.small(p, M.one(), tp, {NT1}), del_tall(e), below_refl(p), del_mono(d, e, le)))

def in_belt(+x: U32, h: M.AtMost(x)) -> T.Below(x, M.one()):
  nlt_below(M.one(), x, h)

# The lead item moves: one visit less.
def lead_far(+p: U32, +d: Nat, +tp: T.Below(p, M.one()), +h: pos(1n+d, p)) -> pos(d, M.lead(p, speed(), M.one())):
  lead_gen(p, speed(), {W}, del(1n+d), del(d), tp, {K('T.Under(speed(), 536870912)')}, {K('M.Yes(T.capped((M.one() + speed() : U32), 1073741824))')}, {NTW}, del_tall(1n+d), del_tall(d), {K('T.Below((%d + 32 : U32), speed())' % W)}, h, del_next(d))

def pk(c: Bool, x: Nat, y: Nat) -> Nat:
  match c:
    case True{{}}:
      x
    case False{{}}:
      y

def mx(+a: Nat, +b: Nat) -> Nat:
  pk(Nat.is_le(a, b), b, a)

def le_mx_l.if(c: Bool, +a: Nat, +b: Nat, e: {{Nat.is_le(a, b) == c : Bool}}) -> Le(a, pk(c, b, a)):
  match c:
    case True{{}}:
      e
    case False{{}}:
      A.le_refl(a)

def le_mx_l(+a: Nat, +b: Nat) -> Le(a, mx(a, b)):
  le_mx_l.if(Nat.is_le(a, b), a, b, {{==}})

def le_mx_r.if(c: Bool, +a: Nat, +b: Nat, e: {{Nat.is_le(a, b) == c : Bool}}) -> Le(b, pk(c, b, a)):
  match c:
    case True{{}}:
      A.le_refl(b)
    case False{{}}:
      A.lt_le(b, a, A.lt_of_le_false(a, b, e))

def le_mx_r(+a: Nat, +b: Nat) -> Le(b, mx(a, b)):
  le_mx_r.if(Nat.is_le(a, b), a, b, {{==}})

def mx_add_le.if(c: Bool, -a: Nat, -b: Nat, -k: Nat, -r: Nat, ha: Le(Nat.add(a, k), r), hb: Le(Nat.add(b, k), r)) -> Le(Nat.add(pk(c, b, a), k), r):
  match c:
    case True{{}}:
      hb
    case False{{}}:
      ha

def mx_add_le(+a: Nat, +b: Nat, -k: Nat, -r: Nat, ha: Le(Nat.add(a, k), r), hb: Le(Nat.add(b, k), r)) -> Le(Nat.add(mx(a, b), k), r):
  mx_add_le.if(Nat.is_le(a, b), a, b, k, r, ha, hb)

# The same for a deadline that was one more a visit ago.
def mxp_add_le(a: Nat, +b: Nat, -k: Nat, -r: Nat, ha: Le(Nat.add(a, k), 1n+r), hb: Le(Nat.add(b, k), r)) -> Le(Nat.add(mx(A.pred(a), b), k), r):
  match a:
    case 0n:
      %Equal.sym(Bool, Nat.is_le(0n, b), True{{}}, A.zero_le(b)) : Le(Nat.add(pk(_, b, 0n), k), r)
      hb
    case 1n+(+p):
      mx_add_le(p, b, k, r, ha, hb)

def free_of(dq: Nat, +m: Nat, h: Le(A.pred(dq), m)) -> T.Below(del(dq), (del(m) + {W} : U32)):
  match dq:
    case 0n:
      T.below_trans(del(0n), del(m), (del(m) + {W} : U32), del_mono(0n, m, A.zero_le(m)), self_add(del(m), {W}, del_tall(m), {NTW}))
    case 1n+(+k):
      T.below_trans(del(1n+k), (del(k) + {W} : U32), (del(m) + {W} : U32), del_next(k),
        T.shift_le(del(k), del(m), {W}, del_tall(m), {NTW}, del_mono(k, m, h)))

# A follower moves: one visit less, or twelve more than the item ahead.
def follow_far(+q: U32, +ahead: U32, +dq: Nat, +dp: Nat, +tq: T.Below(q, M.one()), +ta: T.Below(ahead, M.one()),
  +hq: pos(dq, q), +hp: pos(dp, ahead), +fit: Le(dp, {N - ST}n)) -> pos(mx(A.pred(dq), {ST}n+dp), M.follow(q, ahead, speed(), M.one())):
  +m = {{mx(A.pred(dq), {ST}n+dp) : Nat}}
  follow_gen(q, ahead, M.gap(), speed(), {W}, {G96}, del(dq), del(dp), del(m), tq, ta, {K('T.Under(speed(), 536870912)')}, {K('M.Yes(T.capped((M.one() + speed() : U32), 1073741824))')}, {NTW}, {K('M.No(T.tall32(M.gap()))')}, {K('M.No(T.tall32(%d))' % G96)},
    del_tall(dq), del_tall(dp), del_tall(m), {K('T.Below((%d + 32 : U32), speed())' % W)}, {K('T.Below((M.gap() + 96 : U32), %d)' % G96)}, hq, hp, free_of(dq, m, le_mx_l(A.pred(dq), {ST}n+dp)),
    T.below_trans((del(dp) + {G96} : U32), del({ST}n+dp), del(m), del_far(dp, fit), del_mono({ST}n+dp, m, le_mx_r(A.pred(dq), {ST}n+dp))))

# An item behind an open entrance is within 18 visits of the end.
def opened(+p: U32, +tp: T.Below(p, M.one()), +h: T.Below(M.gap(), p)) -> pos({OP}n, p):
  T.below_trans(M.one(), (M.gap() + del({OP}n) : U32), (p + del({OP}n) : U32), {K(f'T.Below(M.one(), (M.gap() + del({OP}n) : U32))')},
    T.shift_le(M.gap(), p, del({OP}n), T.small(p, M.one(), tp, {NT1}), del_tall({OP}n), h))

def shut_core(+o: U32, +g: U32, +lo: U32, +D: U32, +tlo: {nt('lo')}, +tg: {nt('g')}, +tD: {nt('D')}, +c: M.No(U32.is_le(g, lo)),
  +h: T.Below(o, (lo + D : U32)), +k: T.Under((g + D : U32), o)) -> Empty:
  T.false_le({lin('1 <= 0', [('vo <= vloD', 'T.le_val(o, (lo + D : U32), h)'), ('vloD <= vlo + vD', 'T.add_most(lo, D, tlo, tD)'),
      ('1 + vlo <= vg', 'T.nle_val(g, lo, c)'), ('vg + vD <= vgD', 'T.add_least(g, D, tg, tD)'), ('1 + vgD <= vo', 'T.lt_val((g + D : U32), o, k)')],
      dict(vo=v('o'), vlo=v('lo'), vg=v('g'), vD=v('D'), vloD=v('(lo + D : U32)'), vgD=v('(g + D : U32)')))})

def shut.if(c: Bool, +lo: U32, +d: Nat, +tlo: T.Below(lo, M.one()), +shut: M.No(U32.is_le(M.gap(), lo)), +h: pos(d, lo),
  +e: {{Nat.is_le({OP}n, d) == c : Bool}}) -> Le({OP}n, d):
  match c:
    case True{{}}:
      e
    case False{{}}:
      Empty.absurd(Le({OP}n, d), shut_core(M.one(), M.gap(), lo, del({OP - 1}n), T.small(lo, M.one(), tlo, {NT1}), {K('M.No(T.tall32(M.gap()))')}, del_tall({OP - 1}n), shut,
        pos_mono(d, {OP - 1}n, lo, tlo, A.succ_le_of_lt(d, {OP}n, A.lt_of_le_false({OP}n, d, e)), h), {K(f'T.Under((M.gap() + del({OP - 1}n) : U32), M.one())')}))

# An item behind a shut entrance is at least 18 visits from the end.
def shut(+lo: U32, +d: Nat, +tlo: T.Below(lo, M.one()), +shut: M.No(U32.is_le(M.gap(), lo)), +h: pos(d, lo)) -> Le({OP}n, d):
  shut.if(Nat.is_le({OP}n, d), lo, d, tlo, shut, h, {{==}})

def low_l.if(c: Bool, +a: U32, +b: U32, e: {{U32.is_lt(b, a) == c : Bool}}) -> T.Below(M.pick(c, b, a), a):
  match c:
    case True{{}}:
      T.lt_le(b, a, e)
    case False{{}}:
      below_refl(a)

def low_l(+a: U32, +b: U32) -> T.Below(M.lower(a, b), a):
  low_l.if(U32.is_lt(b, a), a, b, {{==}})

def low_r.if(c: Bool, +a: U32, +b: U32, e: {{U32.is_lt(b, a) == c : Bool}}) -> T.Below(M.pick(c, b, a), b):
  match c:
    case True{{}}:
      below_refl(b)
    case False{{}}:
      nlt_below(b, a, e)

def low_r(+a: U32, +b: U32) -> T.Below(M.lower(a, b), b):
  low_r.if(U32.is_lt(b, a), a, b, {{==}})

def pos_low(+d: Nat, +a: U32, +b: U32, ha: pos(d, a), hb: pos(d, b)) -> pos(d, M.lower(a, b)):
  pos_pick(U32.is_lt(b, a), M.one(), b, a, del(d), hb, ha)
''')
    body = '\n'.join(T)
    body = body.replace('#FACTS#\n', facts(False)).replace('#DELFACTS#\n', facts(True)).replace('Twelve visits', '%d visits' % ST)
    names = sorted(set(re.findall(r'^def ([\w.]+)\(', body, re.M)), key=len, reverse=True)
    return re.sub(r'(?<![\w.])(%s)(?=\()' % '|'.join(re.escape(n) for n in names), lambda m: re.sub(r'^([^.]*)', r'\1_' + belt, m.group(1)), body)

if __name__ == '__main__':
    import sys
    head = 'import Base\nimport ./Arith.bend as A\nimport ./Machine.bend as M\nimport ./Timing.bend as T\n'
    open(sys.argv[1], 'w').write(head + ''.join(text(b) for b in sys.argv[2]))
