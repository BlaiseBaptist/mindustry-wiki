# Writes model/BlastChainClock.bend: one craft clock for both mixers, as a function of the steps made.
from names import *
def rounded(s):
    h = 1
    if s < 1 << 24: return s
    while s >= h << 25: h *= 2
    bit = 2 * h; t = h - 1 if (s & bit) == 0 else h
    return (s + t) & ~(bit - 1)
fl = [0]
for _ in range(81): fl.append(rounded(fl[-1] + 13421773))
assert fl[81] >= 1 << 30
wrap = lambda l: '[' + ',\n    '.join(', '.join(map(str, l[i:i + 12])) for i in range(0, len(l), 12)) + ']'
s = f'''import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PressClock.bend as Pc
import ./PyraBeat.bend as Be
import ./PyraClock.bend as Ck
import ./Timing.bend as T

# Both mixers of the 4x3 take 80 ticks for a craft, so one clock tells for each how far
# it is after n steps: crafts done, progress, steps left at least, steps left at most.
# A craft takes 80 or 81 steps (81 only under Float). So a mixer that is 10 crafts
# ahead is at least 721 steps ahead, and with as many crafts done at most 81.
# Written by explore/blast/chain/gen_clock.py.

type Wk is Data:
  Wk{{k: Nat, p: U32, r: Nat, c: Nat}}

def on(+tm: M.Timing, go: Bool, +k: Nat, +p: U32, +r: Nat, +c: Nat) -> Wk:
  match go:
    case True{{}}:
      Wk{{k, M.lower(Be.after(tm, p), Be.whole()), A.pred(r), A.pred(c)}}
    case False{{}}:
      Wk{{1n+k, M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole()), 79n, 81n}}

def next(+tm: M.Timing, w: Wk) -> Wk:
  match w:
    case Wk{{+k, +p, +r, +c}}:
      on(tm, U32.is_lt(Be.after(tm, p), Be.full(tm)), k, p, r, c)

def walk(+tm: M.Timing, n: Nat) -> Wk:
  match n:
    case 0n:
      Wk{{0n, 0, 79n, 81n}}
    case 1n+m:
      next(tm, walk(tm, m))

# ---- At most 81 ----

def marks(tm: M.Timing) -> +List<U32>:
  match tm:
    case M.Nominal{{}}:
      {wrap(list(range(81, -1, -1)))}
    case M.Float{{}}:
      {wrap(fl[::-1])}

def mark(+tm: M.Timing, +c: Nat) -> U32:
  Pc.at(marks(tm), c)

def two(-P: M.Timing -> Data, a: P(M.Nominal{{}}), b: P(M.Float{{}}), tm: M.Timing) -> P(tm):
  match tm:
    case M.Nominal{{}}:
      a
    case M.Float{{}}:
      b

def climbs_ok(+tm: M.Timing) -> M.Yes(Pc.climbs(marks(tm), Be.gain(tm))):
  two(t => M.Yes(Pc.climbs(marks(t), Be.gain(t))), {{==}}, {{==}}, tm)

def gain_short(+tm: M.Timing) -> M.No(T.tall32(Be.gain(tm))):
  two(t => M.No(T.tall32(Be.gain(t))), {{==}}, {{==}}, tm)

def last_short(+tm: M.Timing) -> M.No(T.tall32((Be.full(tm) - 1 : U32))):
  two(t => M.No(T.tall32((Be.full(t) - 1 : U32))), {{==}}, {{==}}, tm)

def last_top(+tm: M.Timing) -> T.Under(((Be.full(tm) - 1 : U32) + Be.gain(tm) : U32), 2147483648):
  two(t => T.Under(((Be.full(t) - 1 : U32) + Be.gain(t) : U32), 2147483648), {{==}}, {{==}}, tm)

def full_mark(+tm: M.Timing) -> T.Below(Be.full(tm), mark(tm, 0n)):
  two(t => T.Below(Be.full(t), mark(t, 0n)), {{==}}, {{==}}, tm)

def full_whole(+tm: M.Timing) -> T.Below(Be.full(tm), Be.whole()):
  two(t => T.Below(Be.full(t), Be.whole()), {{==}}, {{==}}, tm)

def mark_none(+tm: M.Timing, +x: U32) -> T.Below(mark(tm, 81n), x):
  two(t => T.Below(mark(t, 81n), x), Pc.zero_least(x), Pc.zero_least(x), tm)

# One step takes one off the most that is left.
def nearer(+tm: M.Timing, +c: Nat, +p: U32, +low: T.Under(p, Be.full(tm)), +h: T.Below(mark(tm, 1n+c), p)) -> T.Below(mark(tm, c), Be.after(tm, p)):
  +e = {{T.lt_down(p, Be.full(tm), low) : T.Below(p, (Be.full(tm) - 1 : U32))}}
  +l = {{T.shift_le(p, (Be.full(tm) - 1 : U32), Be.gain(tm), last_short(tm), gain_short(tm), e) : T.Below((p + Be.gain(tm) : U32), ((Be.full(tm) - 1 : U32) + Be.gain(tm) : U32))}}
  Pc.on(marks(tm), c, Be.gain(tm), p, climbs_ok(tm), T.small(p, (Be.full(tm) - 1 : U32), e, last_short(tm)), gain_short(tm),
    T.lt_of((p + Be.gain(tm) : U32), ((Be.full(tm) - 1 : U32) + Be.gain(tm) : U32), 2147483648, l, last_top(tm)), h)

# ---- Under a whole craft ----

def under_80(r: Nat, +h: T.Le(r, 79n)) -> T.Under(Be.nth(Be.marks(), r), 80):
  match r:
''' + ''.join(f'    case {i}n:\n      {{==}}\n' for i in range(80)) + '''    case 80n++j:
      Empty.absurd(T.Under(Be.nth(Be.marks(), 80n+j), 80), M.clash(h))

def under_N(+r: Nat, +p: U32, +h: T.Le(r, 79n), +q: {p == Be.nth(Be.marks(), r) : U32}) -> T.Under(p, 80):
  %Equal.sym(U32, p, Be.nth(Be.marks(), r), q) : T.Under(_, 80)
  under_80(r, h)

def under(tm: M.Timing, +r: Nat, +p: U32, +l: Be.Left(tm, r, p)) -> T.Under(p, Be.full(tm)):
  match tm:
    case M.Nominal{}:
      (+h, +q) = l
      under_N(r, p, h, q)
    case M.Float{}:
      (+h, +q) = l
      T.lt_of(p, Ck.lim(r), 1073741824, q, Ck.lim_under(r, h))

# ---- What holds after every step ----

def Good(+tm: M.Timing, w: Wk) -> Data:
  match w:
    case Wk{+k, +p, +r, +c}:
      M.Both(Be.Left(tm, r, p), T.Below(mark(tm, c), p))

# The crafts and what is left, before and after j steps.
def Lo(+j: Nat, +k: Nat, +r: Nat, +k2: Nat, +r2: Nat) -> Data:
  T.Le(Nat.add(Nat.mul(80n, k2), r), Nat.add(j, Nat.add(r2, Nat.mul(80n, k))))

def Hi(+j: Nat, +k: Nat, +c: Nat, +k2: Nat, +c2: Nat) -> Data:
  T.Le(Nat.add(c2, Nat.add(j, Nat.mul(81n, k))), Nat.add(c, Nat.mul(81n, k2)))

def Gap(+j: Nat, +k: Nat, +r: Nat, +c: Nat, +k2: Nat, +r2: Nat, +c2: Nat) -> Data:
  M.Both(Lo(j, k, r, k2, r2), Hi(j, k, c, k2, c2))

def lo_of(+j: Nat, +k: Nat, +r: Nat, +c: Nat, +k2: Nat, +r2: Nat, +c2: Nat, g: Gap(j, k, r, c, k2, r2, c2)) -> Lo(j, k, r, k2, r2):
  (a, b) = g
  a

def hi_of(+j: Nat, +k: Nat, +r: Nat, +c: Nat, +k2: Nat, +r2: Nat, +c2: Nat, g: Gap(j, k, r, c, k2, r2, c2)) -> Hi(j, k, c, k2, c2):
  (a, b) = g
  b

def Far(+j: Nat, w: Wk, v: Wk) -> Data:
  match w v:
    case Wk{+k, +p, +r, +c} Wk{+k2, +p2, +r2, +c2}:
      M.Both(T.Le(k, k2), Gap(j, k, r, c, k2, r2, c2))

def Turn(w: Wk, v: Wk) -> Data:
  Far(1n, w, v)

def some_left(+tm: M.Timing, c: Nat, +p: U32, +low: T.Under(p, Be.full(tm)), +h: T.Below(mark(tm, c), p)) -> T.Le(1n, c):
  match c:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), T.apart(T.val(Be.full(tm)), T.val(p), T.lt_val(p, Be.full(tm), low), T.le_val(Be.full(tm), p, T.below_trans(Be.full(tm), mark(tm, 0n), p, full_mark(tm), h))))
    case 1n+k:
      A.zero_le(k)
'''
KP = 'k, p, r, c'; AF = 'Be.after(tm, p)'; FU = 'Be.full(tm)'
s += f'''
def good_on(+tm: M.Timing, +k: Nat, +p: U32, +r: Nat, c: Nat, +l: Be.Left(tm, r, p), +h: T.Below(mark(tm, c), p), go: Bool, +e: {{U32.is_lt({AF}, {FU}) == go : Bool}}) ->
    M.Both(Good(tm, on(tm, go, {KP})), Turn(Wk{{{KP}}}, on(tm, go, {KP}))):
  match c go:
    case 0n +go:
      Empty.absurd(M.Both(Good(tm, on(tm, go, k, p, r, 0n)), Turn(Wk{{k, p, r, 0n}}, on(tm, go, k, p, r, 0n))), M.clash(some_left(tm, 0n, p, under(tm, r, p, l), h)))
    case 1n++j True{{}}:
      +n = {{nearer(tm, j, p, under(tm, r, p, l), h) : T.Below(mark(tm, j), {AF})}}
      ((M.snd(Be.Real(tm, r), Be.Left(tm, A.pred(r), M.lower({AF}, Be.whole())), Be.beat_on(tm, r, p, l, e)),
        Pc.cut_ge(mark(tm, j), {AF}, T.below_trans(mark(tm, j), {AF}, Be.whole(), n, T.below_trans({AF}, {FU}, Be.whole(), T.lt_le({AF}, {FU}, e), full_whole(tm))), n)),
       (A.le_refl(k), (@lin{{{{ 80*k + r <= 1 + (q + 80*k) ||| r <= 1 + q :: Lp.pred_up(r) ||| q := A.pred(r) }}}}, @lin{{{{ j + (1 + 81*k) <= 1 + j + 81*k }}}})))
    case 1n++j False{{}}:
      +o = {{Be.beat_over(tm, r, p, l, e) : M.Both({{r == 0n : Nat}}, Be.Left(tm, 79n, M.lower(({AF} - {FU} : U32), Be.whole())))}}
      +r0 = {{M.fst({{r == 0n : Nat}}, Be.Left(tm, 79n, M.lower(({AF} - {FU} : U32), Be.whole())), o) : {{r == 0n : Nat}}}}
      ((M.snd({{r == 0n : Nat}}, Be.Left(tm, 79n, M.lower(({AF} - {FU} : U32), Be.whole())), o), mark_none(tm, M.lower(({AF} - {FU} : U32), Be.whole()))),
       (A.le_succ(k), (@lin{{{{ 80*(1 + k) + r <= 1 + (79 + 80*k) ||| r <= 0 :: A.le_of_eq(r, 0n, r0) }}}}, @lin{{{{ 81 + (1 + 81*k) <= 1 + j + 81*(1 + k) }}}})))

def good_next(+tm: M.Timing, w: Wk, g: Good(tm, w)) -> M.Both(Good(tm, next(tm, w)), Turn(w, next(tm, w))):
  match w:
    case Wk{{+k, +p, +r, +c}}:
      (l, h) = g
      good_on(tm, {KP}, l, h, U32.is_lt({AF}, {FU}), {{==}})

def good_start(+tm: M.Timing) -> Good(tm, Wk{{0n, 0, 79n, 81n}}):
  two(t => Good(t, Wk{{0n, 0, 79n, 81n}}), (({{==}}, {{==}}), {{==}}), (({{==}}, {{==}}), {{==}}), tm)

def good(n: Nat, +tm: M.Timing) -> Good(tm, walk(tm, n)):
  match n:
    case 0n:
      good_start(tm)
    case 1n++m:
      M.fst(Good(tm, next(tm, walk(tm, m))), Turn(walk(tm, m), next(tm, walk(tm, m))), good_next(tm, walk(tm, m), good(m, tm)))

def turn(+n: Nat, +tm: M.Timing) -> Turn(walk(tm, n), walk(tm, 1n+n)):
  M.snd(Good(tm, next(tm, walk(tm, n))), Turn(walk(tm, n), next(tm, walk(tm, n))), good_next(tm, walk(tm, n), good(n, tm)))

# ---- Over j steps ----

def far_none(w: Wk) -> Far(0n, w, w):
  match w:
    case Wk{{+k, +p, +r, +c}}:
      (A.le_refl(k), (@lin{{{{ 80*k + r <= 0 + (r + 80*k) }}}}, @lin{{{{ c + (0 + 81*k) <= c + 81*k }}}}))

def far_more(+j: Nat, w: Wk, v: Wk, x: Wk, f: Far(j, w, v), t: Turn(v, x)) -> Far(1n+j, w, x):
  match w v x:
    case Wk{{+k, +p, +r, +c}} Wk{{+k2, +p2, +r2, +c2}} Wk{{+k3, +p3, +r3, +c3}}:
      (+f1, +ff) = f
      (+t1, +tt) = t
      +f2 = {{lo_of(j, k, r, c, k2, r2, c2, ff) : Lo(j, k, r, k2, r2)}}
      +f3 = {{hi_of(j, k, r, c, k2, r2, c2, ff) : Hi(j, k, c, k2, c2)}}
      +t2 = {{lo_of(1n, k2, r2, c2, k3, r3, c3, tt) : Lo(1n, k2, r2, k3, r3)}}
      +t3 = {{hi_of(1n, k2, r2, c2, k3, r3, c3, tt) : Hi(1n, k2, c2, k3, c3)}}
      (A.le_trans(k, k2, k3, f1, t1),
       (@lin{{{{ 80*k3 + r <= 1 + j + (r3 + 80*k) ||| 80*k2 + r <= j + (r2 + 80*k) :: f2 ||| 80*k3 + r2 <= 1 + (r3 + 80*k2) :: t2 }}}},
        @lin{{{{ c3 + (1 + j + 81*k) <= c + 81*k3 ||| c2 + (j + 81*k) <= c + 81*k2 :: f3 ||| c3 + (1 + 81*k2) <= c2 + 81*k3 :: t3 }}}}))

def far(j: Nat, +n: Nat, +tm: M.Timing) -> Far(j, walk(tm, n), walk(tm, Nat.add(j, n))):
  match j:
    case 0n:
      far_none(walk(tm, n))
    case 1n++i:
      far_more(i, walk(tm, n), walk(tm, Nat.add(i, n)), walk(tm, 1n+Nat.add(i, n)), far(i, n, tm), turn(Nat.add(i, n), tm))

# ---- A mixer after n steps ----

def Same(+k2: Nat, +p2: U32, +r2: Nat, +k: Nat, +p: U32, +r: Nat) -> Data:
  M.Both({{k2 == k : Nat}}, M.Both({{p2 == p : U32}}, {{r2 == r : Nat}}))

def same_k(+k2: Nat, +p2: U32, +r2: Nat, +k: Nat, +p: U32, +r: Nat, i: Same(k2, p2, r2, k, p, r)) -> {{k2 == k : Nat}}:
  (a, b) = i
  a

def same_p(+k2: Nat, +p2: U32, +r2: Nat, +k: Nat, +p: U32, +r: Nat, i: Same(k2, p2, r2, k, p, r)) -> {{p2 == p : U32}}:
  (a, b) = i
  (x, y) = b
  x

def same_r(+k2: Nat, +p2: U32, +r2: Nat, +k: Nat, +p: U32, +r: Nat, i: Same(k2, p2, r2, k, p, r)) -> {{r2 == r : Nat}}:
  (a, b) = i
  (x, y) = b
  y

def Is(w: Wk, +k: Nat, +p: U32, +r: Nat) -> Data:
  match w:
    case Wk{{k2, p2, r2, c2}}:
      Same(k2, p2, r2, k, p, r)

def Ghost(+tm: M.Timing, +n: Nat, +k: Nat, +p: U32, +r: Nat) -> Data:
  Is(walk(tm, n), k, p, r)

def left_is(+tm: M.Timing, w: Wk, +k: Nat, +p: U32, +r: Nat, +i: Is(w, k, p, r), g: Good(tm, w)) -> Be.Left(tm, r, p):
  match w:
    case Wk{{+k2, +p2, +r2, +c2}}:
      (l, h) = g
      +i2 = {{same_p(k2, p2, r2, k, p, r, i) : {{p2 == p : U32}}}}
      +i3 = {{same_r(k2, p2, r2, k, p, r, i) : {{r2 == r : Nat}}}}
      %i2 : Be.Left(tm, r, _)
      %i3 : Be.Left(tm, _, p2)
      l

def ghost_left(+tm: M.Timing, +n: Nat, +k: Nat, +p: U32, +r: Nat, i: Ghost(tm, n, k, p, r)) -> Be.Left(tm, r, p):
  left_is(tm, walk(tm, n), k, p, r, i, good(n, tm))

def is_next(+tm: M.Timing, w: Wk, +k: Nat, +p: U32, +r: Nat, +i: Is(w, k, p, r), +c0: Nat) -> Is(next(tm, w), kof(on(tm, U32.is_lt({AF}, {FU}), k, p, r, c0)), pof(on(tm, U32.is_lt({AF}, {FU}), k, p, r, c0)), rof(on(tm, U32.is_lt({AF}, {FU}), k, p, r, c0))):
  match w:
    case Wk{{+k2, +p2, +r2, +c2}}:
      +i1 = {{same_k(k2, p2, r2, k, p, r, i) : {{k2 == k : Nat}}}}
      +i2 = {{same_p(k2, p2, r2, k, p, r, i) : {{p2 == p : U32}}}}
      +i3 = {{same_r(k2, p2, r2, k, p, r, i) : {{r2 == r : Nat}}}}
      %i1 : Is(next(tm, Wk{{k2, p2, r2, c2}}), kof(on(tm, U32.is_lt({AF}, {FU}), _, p, r, c0)), pof(on(tm, U32.is_lt({AF}, {FU}), _, p, r, c0)), rof(on(tm, U32.is_lt({AF}, {FU}), _, p, r, c0)))
      %i2 : Is(next(tm, Wk{{k2, p2, r2, c2}}), kof(on(tm, U32.is_lt(Be.after(tm, _), {FU}), k2, _, r, c0)), pof(on(tm, U32.is_lt(Be.after(tm, _), {FU}), k2, _, r, c0)), rof(on(tm, U32.is_lt(Be.after(tm, _), {FU}), k2, _, r, c0)))
      %i3 : Is(next(tm, Wk{{k2, p2, r2, c2}}), kof(on(tm, U32.is_lt(Be.after(tm, p2), {FU}), k2, p2, _, c0)), pof(on(tm, U32.is_lt(Be.after(tm, p2), {FU}), k2, p2, _, c0)), rof(on(tm, U32.is_lt(Be.after(tm, p2), {FU}), k2, p2, _, c0)))
      same_on(tm, U32.is_lt(Be.after(tm, p2), {FU}), k2, p2, r2, c2, c0)

def ghost_on(+tm: M.Timing, +n: Nat, +k: Nat, +p: U32, +r: Nat, i: Ghost(tm, n, k, p, r), +e: {{U32.is_lt({AF}, {FU}) == True{{}} : Bool}}) -> Ghost(tm, 1n+n, k, M.lower({AF}, Be.whole()), A.pred(r)):
  %e : Is(next(tm, walk(tm, n)), kof(on(tm, _, k, p, r, 0n)), pof(on(tm, _, k, p, r, 0n)), rof(on(tm, _, k, p, r, 0n)))
  is_next(tm, walk(tm, n), k, p, r, i, 0n)

def ghost_over(+tm: M.Timing, +n: Nat, +k: Nat, +p: U32, +r: Nat, i: Ghost(tm, n, k, p, r), +e: {{U32.is_lt({AF}, {FU}) == False{{}} : Bool}}) -> Ghost(tm, 1n+n, 1n+k, M.lower(({AF} - {FU} : U32), Be.whole()), 79n):
  %e : Is(next(tm, walk(tm, n)), kof(on(tm, _, k, p, r, 0n)), pof(on(tm, _, k, p, r, 0n)), rof(on(tm, _, k, p, r, 0n)))
  is_next(tm, walk(tm, n), k, p, r, i, 0n)

# ---- One mixer against the other ----

def pred_low(n: Nat) -> T.Le(A.pred(n), n):
  match n:
    case 0n:
      {{==}}
    case 1n++q:
      A.le_succ(q)

def cmost(+tm: M.Timing, w: Wk) -> Data:
  match w:
    case Wk{{+k, +p, +r, +c}}:
      M.Both(T.Le(r, 79n), T.Le(c, 81n))

def most_on(+tm: M.Timing, go: Bool, +k: Nat, +p: U32, +r: Nat, +c: Nat, hr: T.Le(r, 79n), hc: T.Le(c, 81n)) -> cmost(tm, on(tm, go, {KP})):
  match go:
    case True{{}}:
      (A.le_trans(A.pred(r), r, 79n, pred_low(r), hr), A.le_trans(A.pred(c), c, 81n, pred_low(c), hc))
    case False{{}}:
      ({{==}}, {{==}})

def most_next(+tm: M.Timing, w: Wk, h: cmost(tm, w)) -> cmost(tm, next(tm, w)):
  match w:
    case Wk{{+k, +p, +r, +c}}:
      (hr, hc) = h
      most_on(tm, U32.is_lt({AF}, {FU}), {KP}, hr, hc)

def most(n: Nat, +tm: M.Timing) -> cmost(tm, walk(tm, n)):
  match n:
    case 0n:
      ({{==}}, {{==}})
    case 1n++m:
      most_next(tm, walk(tm, m), most(m, tm))

def order(n: Nat, m: Nat) -> Either<&2, &2, Sigma<&2, &2, Nat, j => {{m == Nat.add(j, n) : Nat}}>, Sigma<&2, &2, Nat, j => {{n == 1n+Nat.add(j, m) : Nat}}>>:
  match n m:
    case 0n +m:
      Inl{{(m, Equal.sym(Nat, Nat.add(m, 0n), m, A.add_zero(m)))}}
    case 1n++a 0n:
      Inr{{(a, Equal.cong(Nat, Nat, x => 1n+x, a, Nat.add(a, 0n), Equal.sym(Nat, Nat.add(a, 0n), a, A.add_zero(a))))}}
    case 1n++a 1n++b:
      order_up(a, b, order(a, b))

# More crafts by ten: 721 steps ahead at least. w: the one behind.
def far_is(+j: Nat, w: Wk, v: Wk, +tm: M.Timing, f: Far(j, w, v), +k: Nat, +p: U32, +r: Nat, +k2: Nat, +p2: U32, +r2: Nat, +i: Is(w, k, p, r), +i2: Is(v, k2, p2, r2), m: cmost(tm, v), +h: T.Le(10n+k, k2)) -> T.Le(721n, j):
  match w v:
    case Wk{{+a, +b, +c, +d}} Wk{{+a2, +b2, +c2, +d2}}:
      (+f1, +ff) = f
      (+m1, m2) = m
      +e1 = {{same_k(a, b, c, k, p, r, i) : {{a == k : Nat}}}}
      +g1 = {{same_k(a2, b2, c2, k2, p2, r2, i2) : {{a2 == k2 : Nat}}}}
      +f2 = {{lo_of(j, a, c, d, a2, c2, d2, ff) : Lo(j, a, c, a2, c2)}}
      +f3 = {{hi_of(j, a, c, d, a2, c2, d2, ff) : Hi(j, a, d, a2, d2)}}
      @lin{{{{ 721 <= j ||| 80*a2 + c <= j + (c2 + 80*a) :: f2 ||| c2 <= 79 :: m1 ||| 10 + k <= k2 :: h ||| a <= k :: A.le_of_eq(a, k, e1) ||| k2 <= a2 :: A.le_of_eq(k2, a2, Equal.sym(Nat, a2, k2, g1)) }}}}

def not_far(+j: Nat, w: Wk, v: Wk, f: Far(j, w, v), +k: Nat, +p: U32, +r: Nat, +k2: Nat, +p2: U32, +r2: Nat, +i: Is(w, k, p, r), +i2: Is(v, k2, p2, r2), +h: T.Le(10n+k2, k)) -> Empty:
  match w v:
    case Wk{{+a, +b, +c, +d}} Wk{{+a2, +b2, +c2, +d2}}:
      (+f1, ff) = f
      +e1 = {{same_k(a, b, c, k, p, r, i) : {{a == k : Nat}}}}
      +g1 = {{same_k(a2, b2, c2, k2, p2, r2, i2) : {{a2 == k2 : Nat}}}}
      M.clash(@lin{{{{ 1 <= 0 ||| a <= a2 :: f1 ||| 10 + k2 <= k :: h ||| k <= a :: A.le_of_eq(k, a, Equal.sym(Nat, a, k, e1)) ||| a2 <= k2 :: A.le_of_eq(a2, k2, g1) }}}})

law ahead:
  for +tm: M.Timing
  for +n: Nat
  for +k: Nat
  for +p: U32
  for +r: Nat
  for +m: Nat
  for +k2: Nat
  for +p2: U32
  for +r2: Nat
  for i: Ghost(tm, n, k, p, r)
  for i2: Ghost(tm, m, k2, p2, r2)
  for +h: T.Le(10n+k, k2)
  T.Le(Nat.add(721n, n), m)

def ahead.at(+tm: M.Timing, +n: Nat, +k: Nat, +p: U32, +r: Nat, +m: Nat, +k2: Nat, +p2: U32, +r2: Nat, i: Ghost(tm, n, k, p, r), i2: Ghost(tm, m, k2, p2, r2), +h: T.Le(10n+k, k2), o: Either<&2, &2, Sigma<&2, &2, Nat, j => {{m == Nat.add(j, n) : Nat}}>, Sigma<&2, &2, Nat, j => {{n == 1n+Nat.add(j, m) : Nat}}>>) -> T.Le(Nat.add(721n, n), m):
  match o:
    case Inl{{s}}:
      (+j, +e) = s
      +z = {{far_is(j, walk(tm, n), walk(tm, Nat.add(j, n)), tm, far(j, n, tm), k, p, r, k2, p2, r2, i, (%e : Ghost(tm, _, k2, p2, r2); i2), most(Nat.add(j, n), tm), h) : T.Le(721n, j)}}
      @lin{{{{ 721 + n <= m ||| 721 <= j :: z ||| j + n <= m :: A.le_of_eq(Nat.add(j, n), m, Equal.sym(Nat, m, Nat.add(j, n), e)) }}}}
    case Inr{{s}}:
      (+j, +e) = s
      Empty.absurd(T.Le(Nat.add(721n, n), m), not_far(1n+j, walk(tm, m), walk(tm, 1n+Nat.add(j, m)), far(1n+j, m, tm), k2, p2, r2, k, p, r, i2, (%e : Ghost(tm, _, k, p, r); i), h))

def ahead(tm, n, k, p, r, m, k2, p2, r2, i, i2, h):
  ahead.at(tm, n, k, p, r, m, k2, p2, r2, i, i2, h, order(n, m))

# No more crafts than the other: at most 81 steps ahead of it.
def near_is(+j: Nat, w: Wk, v: Wk, +tm: M.Timing, f: Far(j, w, v), +k: Nat, +p: U32, +r: Nat, +k2: Nat, +p2: U32, +r2: Nat, +i: Is(w, k, p, r), +i2: Is(v, k2, p2, r2), m: cmost(tm, w), +h: T.Le(k2, k)) -> T.Le(j, 81n):
  match w v:
    case Wk{{+a, +b, +c, +d}} Wk{{+a2, +b2, +c2, +d2}}:
      (+f1, +ff) = f
      (m1, +m2) = m
      +e1 = {{same_k(a, b, c, k, p, r, i) : {{a == k : Nat}}}}
      +g1 = {{same_k(a2, b2, c2, k2, p2, r2, i2) : {{a2 == k2 : Nat}}}}
      +f2 = {{lo_of(j, a, c, d, a2, c2, d2, ff) : Lo(j, a, c, a2, c2)}}
      +f3 = {{hi_of(j, a, c, d, a2, c2, d2, ff) : Hi(j, a, d, a2, d2)}}
      @lin{{{{ j <= 81 ||| d2 + (j + 81*a) <= d + 81*a2 :: f3 ||| d <= 81 :: m2 ||| k2 <= k :: h ||| k <= a :: A.le_of_eq(k, a, Equal.sym(Nat, a, k, e1)) ||| a2 <= k2 :: A.le_of_eq(a2, k2, g1) }}}}

law near:
  for +tm: M.Timing
  for +n: Nat
  for +k: Nat
  for +p: U32
  for +r: Nat
  for +m: Nat
  for +k2: Nat
  for +p2: U32
  for +r2: Nat
  for i: Ghost(tm, n, k, p, r)
  for i2: Ghost(tm, m, k2, p2, r2)
  for +h: T.Le(k2, k)
  T.Le(m, Nat.add(81n, n))

def near.at(+tm: M.Timing, +n: Nat, +k: Nat, +p: U32, +r: Nat, +m: Nat, +k2: Nat, +p2: U32, +r2: Nat, i: Ghost(tm, n, k, p, r), i2: Ghost(tm, m, k2, p2, r2), +h: T.Le(k2, k), o: Either<&2, &2, Sigma<&2, &2, Nat, j => {{m == Nat.add(j, n) : Nat}}>, Sigma<&2, &2, Nat, j => {{n == 1n+Nat.add(j, m) : Nat}}>>) -> T.Le(m, Nat.add(81n, n)):
  match o:
    case Inl{{s}}:
      (+j, +e) = s
      +z = {{near_is(j, walk(tm, n), walk(tm, Nat.add(j, n)), tm, far(j, n, tm), k, p, r, k2, p2, r2, i, (%e : Ghost(tm, _, k2, p2, r2); i2), most(n, tm), h) : T.Le(j, 81n)}}
      @lin{{{{ m <= 81 + n ||| j <= 81 :: z ||| m <= j + n :: A.le_of_eq(m, Nat.add(j, n), e) }}}}
    case Inr{{s}}:
      (+j, +e) = s
      @lin{{{{ m <= 81 + n ||| 1 + (j + m) <= n :: A.le_of_eq(1n+Nat.add(j, m), n, Equal.sym(Nat, n, 1n+Nat.add(j, m), e)) }}}}

def near(tm, n, k, p, r, m, k2, p2, r2, i, i2, h):
  near.at(tm, n, k, p, r, m, k2, p2, r2, i, i2, h, order(n, m))

# ---- Under Nominal timing a craft is 80 steps ----

def Even(+n: Nat, w: Wk) -> Data:
  match w:
    case Wk{{+k, +p, +r, +c}}:
      T.Le(Nat.add(n, r), Nat.add(79n, Nat.mul(80n, k)))

def even_on(go: Bool, +n: Nat, +k: Nat, +p: U32, +r: Nat, +c: Nat, +l: Be.Left(M.Nominal{{}}, r, p), +h: T.Le(Nat.add(n, r), Nat.add(79n, Nat.mul(80n, k))), +e: {{U32.is_lt(Be.after(M.Nominal{{}}, p), Be.full(M.Nominal{{}})) == go : Bool}}) -> Even(1n+n, on(M.Nominal{{}}, go, {KP})):
  match go:
    case True{{}}:
      +y = {{M.fst(Be.Real(M.Nominal{{}}, r), Be.Left(M.Nominal{{}}, A.pred(r), M.lower(Be.after(M.Nominal{{}}, p), Be.whole())), Be.beat_on(M.Nominal{{}}, r, p, l, e)) : T.Le(1n, r)}}
      @lin{{{{ 1 + n + q <= 79 + 80*k ||| n + r <= 79 + 80*k :: h ||| 1 + q <= r :: down(r, y) ||| q := A.pred(r) }}}}
    case False{{}}:
      @lin{{{{ 1 + n + 79 <= 79 + 80*(1 + k) ||| n + r <= 79 + 80*k :: h }}}}

def even_next(+n: Nat, w: Wk, g: Good(M.Nominal{{}}, w), h: Even(n, w)) -> Even(1n+n, next(M.Nominal{{}}, w)):
  match w:
    case Wk{{+k, +p, +r, +c}}:
      (l, m) = g
      even_on(U32.is_lt(Be.after(M.Nominal{{}}, p), Be.full(M.Nominal{{}})), n, {KP}, l, h, {{==}})

def even(n: Nat) -> Even(n, walk(M.Nominal{{}}, n)):
  match n:
    case 0n:
      {{==}}
    case 1n++m:
      even_next(m, walk(M.Nominal{{}}, m), good(m, M.Nominal{{}}), even(m))

def even_is(+n: Nat, w: Wk, +k: Nat, +p: U32, +r: Nat, +i: Is(w, k, p, r), h: Even(n, w)) -> T.Le(n, Nat.add(79n, Nat.mul(80n, k))):
  match w:
    case Wk{{+a, +b, +c, +d}}:
      +e1 = {{same_k(a, b, c, k, p, r, i) : {{a == k : Nat}}}}
      %e1 : T.Le(n, Nat.add(79n, Nat.mul(80n, _)))
      @lin{{{{ n <= 79 + 80*a ||| n + c <= 79 + 80*a :: h }}}}

def crafts(+n: Nat, +k: Nat, +p: U32, +r: Nat, i: Ghost(M.Nominal{{}}, n, k, p, r)) -> T.Le(n, Nat.add(79n, Nat.mul(80n, k))):
  even_is(n, walk(M.Nominal{{}}, n), k, p, r, i, even(n))
'''
PRE = f'''def kof(w: Wk) -> Nat:
  match w:
    case Wk{{k, p, r, c}}:
      k

def pof(w: Wk) -> U32:
  match w:
    case Wk{{k, p, r, c}}:
      p

def rof(w: Wk) -> Nat:
  match w:
    case Wk{{k, p, r, c}}:
      r

def same_on(+tm: M.Timing, go: Bool, +k: Nat, +p: U32, +r: Nat, +c: Nat, +c0: Nat) -> Is(on(tm, go, {KP}), kof(on(tm, go, k, p, r, c0)), pof(on(tm, go, k, p, r, c0)), rof(on(tm, go, k, p, r, c0))):
  match go:
    case True{{}}:
      ({{==}}, ({{==}}, {{==}}))
    case False{{}}:
      ({{==}}, ({{==}}, {{==}}))

'''
s = s.replace('def is_next(', PRE + 'def is_next(')
s = s.replace('def order(n', '''def order_up(+a: Nat, +b: Nat, o: Either<&2, &2, Sigma<&2, &2, Nat, j => {b == Nat.add(j, a) : Nat}>, Sigma<&2, &2, Nat, j => {a == 1n+Nat.add(j, b) : Nat}>>) ->
    Either<&2, &2, Sigma<&2, &2, Nat, j => {1n+b == Nat.add(j, 1n+a) : Nat}>, Sigma<&2, &2, Nat, j => {1n+a == 1n+Nat.add(j, 1n+b) : Nat}>>:
  match o:
    case Inl{s}:
      (+j, +e) = s
      Inl{(j, Equal.trans(Nat, 1n+b, 1n+Nat.add(j, a), Nat.add(j, 1n+a), Equal.cong(Nat, Nat, x => 1n+x, b, Nat.add(j, a), e), Equal.sym(Nat, Nat.add(j, 1n+a), 1n+Nat.add(j, a), A.add_succ(j, a))))}
    case Inr{s}:
      (+j, +e) = s
      Inr{(j, Equal.cong(Nat, Nat, x => 1n+x, a, Nat.add(j, 1n+b), Equal.trans(Nat, a, 1n+Nat.add(j, b), Nat.add(j, 1n+b), e, Equal.sym(Nat, Nat.add(j, 1n+b), 1n+Nat.add(j, b), A.add_succ(j, b)))))}

def order(n''')
s = s.replace('# ---- Under Nominal timing', '''def down(r: Nat, +h: T.Le(1n, r)) -> T.Le(1n+A.pred(r), r):
  match r:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), M.clash(h))
    case 1n++q:
      A.le_refl(q)

# ---- Under Nominal timing''').replace('import ./Timing', 'import ./PyraLoop.bend as Lp\nimport ./Timing')
write('BlastChainClock', s)
