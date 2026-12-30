import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Final.bend as F
import ./Flow.bend as W
import ./Handover.bend as H
import ./Law.bend as L
import ./Machine.bend as M
import ./NoTight.bend as Nt
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Rate.bend as Rate
import ./SharedSize.bend as S
import ./SizesDraw.bend as D
import ./SizesFits.bend as Fi
import ./SizesMore.bend as Mo
import ./Tight.bend as Ti
import ./Timing.bend as T
import ./Yield.bend as Y

# Size limits out of the scans of SizesDraw.bend. Works is a law that gives Law.works, so all this holds
# for Law.works and for the official Rule.works alike.

# The units (0.05 silicon a second) that one of n copies makes of q.
def share(+q: Rate.Request, +n: Nat) -> Nat:
  F.units(M.split(q, Nat.sub(n, 1n)))

# What makes a share of u units or more covers at least a tiles.
def From(-Works: F.Rule(), +u: Nat, +a: Nat) -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> D.Yes(Nat.is_lt(0n, n)) -> D.Yes(Nat.is_le(u, share(q, n))) -> Works(q, d, n) -> D.Yes(Nat.is_le(a, F.area(d)))

# What is open where the scan leaves some drawings: none of these prints works. All its k smelters are
# needed, and it makes u units or more and less than one more smelter could.
def None(-Works: F.Rule(), +k: Nat, +u: Nat, +areas: +List<Nat>, +left: +List<S.Drawing>) -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> D.Yes(Nat.is_lt(0n, n)) -> D.Yes(Nat.is_le(u, share(q, n))) -> D.Yes(Nat.is_le(share(q, n), Nat.mul(30n, k))) ->
    {S.smelters_of(d) == k : Nat} -> W.All_needed(q, d, n) -> D.Yes(B.has_nat(areas, PF.area(d))) -> D.Yes(S.listed(left, S.drawing_of(d))) -> Works(q, d, n) -> Empty

# The same with more than k smelters, k of which are needed.
def None_more(-Works: F.Rule(), +k: Nat, +u: Nat, +areas: +List<Nat>, +left: +List<S.Drawing>) -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> D.Yes(Nat.is_lt(0n, n)) -> D.Yes(Nat.is_le(u, share(q, n))) -> D.Yes(Nat.is_le(1n+k, S.smelters_of(d))) ->
    D.Yes(B.has_nat(areas, PF.area(d))) -> D.Yes(S.listed(left, S.drawing_of(d))) -> Works(q, d, n) -> Empty

def none_nil(-Works: F.Rule(), +k: Nat, +u: Nat, +areas: +List<Nat>) -> None(Works, k, u, areas, Nil{}):
  q => d => n => want => pn => lo => hi => e => al => m => y => w => A.false_true(y)

def none_more_nil(-Works: F.Rule(), +k: Nat, +u: Nat, +areas: +List<Nat>) -> None_more(Works, k, u, areas, Nil{}):
  q => d => n => want => pn => lo => g => m => y => w => A.false_true(y)

# ---- Few smelters make few units ----

def few_units(+q: Rate.Request, +n: Nat, +k: Nat, want: Y.Wants(q), pn: D.Yes(Nat.is_lt(0n, n)), +m: Nat, +x: D.Yes(Nat.is_le(m, k)), am: D.Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, m)),
    c: D.Yes(Nat.is_le(share(q, n), Nat.mul(30n, k))) | D.Yes(Nat.is_lt(Nat.mul(30n, k), share(q, n)))) -> D.Yes(Nat.is_le(share(q, n), Nat.mul(30n, k))):
  match c:
    case Inl{y}:
      y
    case Inr{+y}:
      Empty.absurd(D.Yes(Nat.is_le(share(q, n), Nat.mul(30n, k))), A.lt_not_le(k, 1n+k, A.lt_succ(k),
        A.le_trans(1n+k, m, k, W.makers_need(q, n, m, k, want, pn, A.succ_le_of_lt(Nat.mul(30n, k), share(q, n), y), am), x)))

# ---- One band of areas ----

def tight_or(-Works: F.Rule(), to: F.Stricter(Works), +q: Rate.Request, +d: B.Design, +n: Nat, +j: Nat, +u: Nat, +areas: +List<Nat>, +left: +List<S.Drawing>, +want: Y.Wants(q), +pn: D.Yes(Nat.is_lt(0n, n)), +lo: D.Yes(Nat.is_le(u, share(q, n))),
    hi: D.Yes(Nat.is_le(share(q, n), Nat.mul(30n, 1n+j))), e: {S.smelters_of(d) == 1n+j : Nat}, +al: W.All_needed(q, d, n), m: D.Yes(B.has_nat(areas, PF.area(d))), last: None(Works, 1n+j, u, areas, left), w: Works(q, d, n),
    f: W.Bits(Ti.Tighten(d), S.listed(left, S.drawing_of(d)))) -> Empty:
  match f:
    case Inl{x}:
      Nt.no_tight_holds()(q, d, n, want, pn, al, to(q, d, n, w), x)
    case Inr{y}:
      last(q, d, n, want, pn, lo, hi, e, al, m, y, w)

def band_sized(-Works: F.Rule(), to: F.Stricter(Works), +q: Rate.Request, +d: B.Design, +n: Nat, +j: Nat, +u: Nat, +top: Nat, +tt: D.Yes(Nat.is_le(19n, top)), +areas: +List<Nat>, +left: +List<S.Drawing>, +left2: +List<S.Drawing>,
    +c1: D.Clean(top, 1n+j, True{}, areas, left), +c2: D.Clean(top, 2n+j, False{}, areas, left2), +want: Y.Wants(q), +pn: D.Yes(Nat.is_lt(0n, n)), +big: D.Yes(Nat.is_le(1n+Nat.mul(30n, j), share(q, n))), +lo: D.Yes(Nat.is_le(u, share(q, n))),
    +m: D.Yes(B.has_nat(areas, PF.area(d))), +z: D.Yes(Nat.is_le(PF.area(d), 39n)), last: None(Works, 1n+j, u, areas, left), more: None_more(Works, 1n+j, u, areas, left2), w: Works(q, d, n),
    +lg: D.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), +am: D.Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d))), +hm: D.Yes(Nat.is_le(1n+j, C.makers(d))), +s: D.Yes(Nat.is_le(C.makers(d), S.smelters_of(d))),
    c: D.Yes(Nat.is_le(2n+j, S.smelters_of(d))) | D.Yes(Nat.is_lt(S.smelters_of(d), 2n+j))) -> Empty:
  match c:
    case Inl{+y}:
      more(q, d, n, want, pn, lo, y, m, Mo.more_left(d, M.split(q, Nat.sub(n, 1n)), 1n+j, top, tt, areas, left2, c2, lg, A.lt_le_trans(0n, 1n+j, PF.powered(d), {==}, A.le_trans(1n+j, C.makers(d), PF.powered(d), hm, W.makers_pf(d))), y, hm, m, z), w)
    case Inr{+y}:
      +x = {PF.lt_succ_e(S.smelters_of(d), 1n+j, y) : D.Yes(Nat.is_le(S.smelters_of(d), 1n+j))}
      +sl = {A.le_trans(1n+j, C.makers(d), S.smelters_of(d), hm, s) : D.Yes(Nat.is_le(1n+j, S.smelters_of(d)))}
      tight_or(Works, to, q, d, n, j, u, areas, left, want, pn, lo,
        few_units(q, n, 1n+j, want, pn, C.makers(d), A.le_trans(C.makers(d), S.smelters_of(d), 1n+j, s, x), am, A.le_or_gt(share(q, n), Nat.mul(30n, 1n+j))),
        A.le_antisym(S.smelters_of(d), 1n+j, x, sl), W.pred_least(S.smelters_of(d), j, share(q, n), big, x), m, last, w,
        Fi.exact_left(d, M.split(q, Nat.sub(n, 1n)), 1n+j, top, tt, areas, left, c1, lg, sl, A.le_trans(S.smelters_of(d), 1n+j, C.makers(d), x, hm), m, z))

def band_go(-Works: F.Rule(), to: F.Stricter(Works), +q: Rate.Request, +d: B.Design, +n: Nat, +j: Nat, +u: Nat, +top: Nat, +tt: D.Yes(Nat.is_le(19n, top)), +areas: +List<Nat>, +left: +List<S.Drawing>, +left2: +List<S.Drawing>,
    +c1: D.Clean(top, 1n+j, True{}, areas, left), +c2: D.Clean(top, 2n+j, False{}, areas, left2), +want: Y.Wants(q), +pn: D.Yes(Nat.is_lt(0n, n)), +big: D.Yes(Nat.is_le(1n+Nat.mul(30n, j), share(q, n))), +lo: D.Yes(Nat.is_le(u, share(q, n))),
    m: D.Yes(Nat.is_le(Nat.add(Nat.mul(4n, 1n+j), 3n), PF.area(d))) -> D.Yes(B.has_nat(areas, PF.area(d))), +z: D.Yes(Nat.is_le(PF.area(d), 39n)), last: None(Works, 1n+j, u, areas, left), more: None_more(Works, 1n+j, u, areas, left2), w: Works(q, d, n),
    c: D.Yes((B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)))) | D.Yes(Bool.not((B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)))))) -> Empty:
  match c:
    case Inl{+y}:
      +lg = {Pl.and_l(B.legal(d, M.split(q, Nat.sub(n, 1n))), H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)), y) : D.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n))))}
      +am = {Pl.and_r(B.legal(d, M.split(q, Nat.sub(n, 1n))), H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)), y) : D.Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)))}
      +hm = {W.makers_need(q, n, C.makers(d), j, want, pn, big, am) : D.Yes(Nat.is_le(1n+j, C.makers(d)))}
      band_sized(Works, to, q, d, n, j, u, top, tt, areas, left, left2, c1, c2, want, pn, big, lo,
        m(S.at_least(M.split(q, Nat.sub(n, 1n)), d, 1n+j, A.zero_le(j), A.le_trans(1n+j, C.makers(d), PF.powered(d), hm, W.makers_pf(d)), lg)), z, last, more, w, lg, am, hm,
        A.le_trans(C.makers(d), PF.powered(d), S.smelters_of(d), W.makers_pf(d), S.powered_some(d)), A.le_or_gt(2n+j, S.smelters_of(d)))
    case Inr{+y}:
      W.not_worked(q, d, n, y, C.worked(q, d, n, to(q, d, n, w)))

# Nothing that needs 1 + j smelters works on one of these areas, but for what the scans leave. The
# least area that 1 + j smelters need may be used to show that the area is one of them.
law band:
  for -Works: F.Rule()
  for to: F.Stricter(Works)
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +j: Nat
  for +u: Nat
  for +top: Nat
  for +tt: D.Yes(Nat.is_le(19n, top))
  for +areas: +List<Nat>
  for +left: +List<S.Drawing>
  for +left2: +List<S.Drawing>
  for +c1: D.Clean(top, 1n+j, True{}, areas, left)
  for +c2: D.Clean(top, 2n+j, False{}, areas, left2)
  for +want: Y.Wants(q)
  for +pn: D.Yes(Nat.is_lt(0n, n))
  for +big: D.Yes(Nat.is_le(1n+Nat.mul(30n, j), share(q, n)))
  for +lo: D.Yes(Nat.is_le(u, share(q, n)))
  for m: D.Yes(Nat.is_le(Nat.add(Nat.mul(4n, 1n+j), 3n), PF.area(d))) -> D.Yes(B.has_nat(areas, PF.area(d)))
  for +z: D.Yes(Nat.is_le(PF.area(d), 39n))
  for last: None(Works, 1n+j, u, areas, left)
  for more: None_more(Works, 1n+j, u, areas, left2)
  for w: Works(q, d, n)
  Empty

def band(Works, to, q, d, n, j, u, top, tt, areas, left, left2, c1, c2, want, pn, big, lo, m, z, last, more, w):
  band_go(Works, to, q, d, n, j, u, top, tt, areas, left, left2, c1, c2, want, pn, big, lo, m, z, last, more, w, Pl.decide(B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d))))

# ---- From one band to a limit ----

# The areas from b up to b + len, where b tiles are known to be needed.
def next_go(-Works: F.Rule(), to: F.Stricter(Works), +q: Rate.Request, +d: B.Design, +n: Nat, +j: Nat, +u: Nat, +top: Nat, +tt: D.Yes(Nat.is_le(19n, top)), +b: Nat, +len: Nat, +small: D.Yes(Nat.is_le(Nat.add(b, len), 40n)), +left: +List<S.Drawing>, +left2: +List<S.Drawing>,
    +c1: D.Clean(top, 1n+j, True{}, S.upto(len, b), left), +c2: D.Clean(top, 2n+j, False{}, S.upto(len, b), left2), +want: Y.Wants(q), +pn: D.Yes(Nat.is_lt(0n, n)), +big: D.Yes(Nat.is_le(1n+Nat.mul(30n, j), share(q, n))), +lo: D.Yes(Nat.is_le(u, share(q, n))),
    base: D.Yes(Nat.is_le(Nat.add(Nat.mul(4n, 1n+j), 3n), PF.area(d))) -> D.Yes(Nat.is_le(b, PF.area(d))), last: None(Works, 1n+j, u, S.upto(len, b), left), more: None_more(Works, 1n+j, u, S.upto(len, b), left2), w: Works(q, d, n),
    c: D.Yes(Nat.is_le(Nat.add(b, len), PF.area(d))) | D.Yes(Nat.is_lt(PF.area(d), Nat.add(b, len)))) -> D.Yes(Nat.is_le(Nat.add(b, len), PF.area(d))):
  match c:
    case Inl{y}:
      y
    case Inr{+y}:
      Empty.absurd(D.Yes(Nat.is_le(Nat.add(b, len), PF.area(d))), band(Works, to, q, d, n, j, u, top, tt, S.upto(len, b), left, left2, c1, c2, want, pn, big, lo,
        x => S.upto_has(len, b, PF.area(d), base(x), y), PF.lt_succ_e(PF.area(d), 39n, A.lt_le_trans(PF.area(d), Nat.add(b, len), 40n, y, small)), last, more, w))

# The first band starts at the least area that 1 + j smelters need.
law first:
  for -Works: F.Rule()
  for to: F.Stricter(Works)
  for +j: Nat
  for +u: Nat
  for +top: Nat
  for +tt: D.Yes(Nat.is_le(19n, top))
  for +len: Nat
  for +small: D.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), 40n))
  for +c1: D.Clean(top, 1n+j, True{}, S.upto(len, Nat.add(Nat.mul(4n, 1n+j), 3n)), Nil{})
  for +c2: D.Clean(top, 2n+j, False{}, S.upto(len, Nat.add(Nat.mul(4n, 1n+j), 3n)), Nil{})
  for +hu: D.Yes(Nat.is_le(1n+Nat.mul(30n, j), u))
  From(Works, u, Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len))

def first(Works, to, j, u, top, tt, len, small, c1, c2, hu):
  +b = {Nat.add(Nat.mul(4n, 1n+j), 3n) : Nat}
  +q => +d => +n => +want => +pn => +lo => w => W.area_as(Nat.add(b, len), d, next_go(Works, to, q, d, n, j, u, top, tt, b, len, small, Nil{}, Nil{}, c1, c2, want, pn, A.le_trans(1n+Nat.mul(30n, j), u, share(q, n), hu, lo), lo,
    x => x, none_nil(Works, 1n+j, u, S.upto(len, b)), none_more_nil(Works, 1n+j, u, S.upto(len, b)), w, A.le_or_gt(Nat.add(b, len), PF.area(d))))

def pf_area(+a: Nat, d: B.Design, h: D.Yes(Nat.is_le(a, F.area(d)))) -> D.Yes(Nat.is_le(a, PF.area(d))):
  match d:
    case B.Design{B.Layout{w, h2, +tiles}, ins, os, grid}:
      (%Equal.sym(Nat, PF.area_of(B.bounds(tiles)), F.area(B.Design{B.Layout{w, h2, tiles}, ins, os, grid}), W.area_two(B.bounds(tiles))) : D.Yes(Nat.is_le(a, _)) h)

def then_go(-Works: F.Rule(), to: F.Stricter(Works), +q: Rate.Request, +d: B.Design, +n: Nat, +j: Nat, +u: Nat, +top: Nat, +tt: D.Yes(Nat.is_le(19n, top)), +b: Nat, +len: Nat, +small: D.Yes(Nat.is_le(Nat.add(b, len), 40n)), +left: +List<S.Drawing>, +left2: +List<S.Drawing>,
    +c1: D.Clean(top, 1n+j, True{}, S.upto(len, b), left), +c2: D.Clean(top, 2n+j, False{}, S.upto(len, b), left2), +want: Y.Wants(q), +pn: D.Yes(Nat.is_lt(0n, n)), +big: D.Yes(Nat.is_le(1n+Nat.mul(30n, j), share(q, n))), +lo: D.Yes(Nat.is_le(u, share(q, n))),
    before: F.Stricter(Works) -> From(Works, u, b), last: None(Works, 1n+j, u, S.upto(len, b), left), more: None_more(Works, 1n+j, u, S.upto(len, b), left2), w: Works(q, d, n),
    c: D.Yes(Nat.is_le(b, PF.area(d))) | D.Yes(Nat.is_lt(PF.area(d), b))) -> D.Yes(Nat.is_le(Nat.add(b, len), PF.area(d))):
  match c:
    case Inl{+y}:
      next_go(Works, to, q, d, n, j, u, top, tt, b, len, small, left, left2, c1, c2, want, pn, big, lo, x => y, last, more, w, A.le_or_gt(Nat.add(b, len), PF.area(d)))
    case Inr{+y}:
      Empty.absurd(D.Yes(Nat.is_le(Nat.add(b, len), PF.area(d))), A.lt_not_le(PF.area(d), b, y, pf_area(b, d, before(to)(q, d, n, want, pn, lo, w))))

# A further band.
law then:
  for -Works: F.Rule()
  for to: F.Stricter(Works)
  for +j: Nat
  for +u: Nat
  for +top: Nat
  for +tt: D.Yes(Nat.is_le(19n, top))
  for +b: Nat
  for +len: Nat
  for +small: D.Yes(Nat.is_le(Nat.add(b, len), 40n))
  for +left: +List<S.Drawing>
  for +left2: +List<S.Drawing>
  for +c1: D.Clean(top, 1n+j, True{}, S.upto(len, b), left)
  for +c2: D.Clean(top, 2n+j, False{}, S.upto(len, b), left2)
  for +hu: D.Yes(Nat.is_le(1n+Nat.mul(30n, j), u))
  for before: F.Stricter(Works) -> From(Works, u, b)
  for last: None(Works, 1n+j, u, S.upto(len, b), left)
  for more: None_more(Works, 1n+j, u, S.upto(len, b), left2)
  From(Works, u, Nat.add(b, len))

def then(Works, to, j, u, top, tt, b, len, small, left, left2, c1, c2, hu, before, last, more):
  +q => +d => +n => +want => +pn => +lo => w => W.area_as(Nat.add(b, len), d, then_go(Works, to, q, d, n, j, u, top, tt, b, len, small, left, left2, c1, c2, want, pn, A.le_trans(1n+Nat.mul(30n, j), u, share(q, n), hu, lo), lo,
    before, last, more, w, A.le_or_gt(b, PF.area(d))))

# ---- The same, for lists of areas and numbers of smelters as they are written down ----

# The checker goes through a scan again if it has to compare two ways of writing it. So what is written is
# only said to be equal to what the laws above ask for.
def same_scan(+top: Nat, +k: Nat, +k1: Nat, +all: Bool, +areas: +List<Nat>, +areas1: +List<Nat>, +left: +List<S.Drawing>, +ek: {k == k1 : Nat}, +ea: {areas == areas1 : +List<Nat>}, c: D.Clean(top, k, all, areas, left)) -> D.Clean(top, k1, all, areas1, left):
  %ea : D.Clean(top, k1, all, _, left)
  %ek : D.Clean(top, _, all, areas, left)
  c

def same_none(-Works: F.Rule(), +k: Nat, +k1: Nat, +u: Nat, +areas: +List<Nat>, +areas1: +List<Nat>, +left: +List<S.Drawing>, +ek: {k == k1 : Nat}, +ea: {areas == areas1 : +List<Nat>}, c: None(Works, k, u, areas, left)) -> None(Works, k1, u, areas1, left):
  %ea : None(Works, k1, u, _, left)
  %ek : None(Works, _, u, areas, left)
  c

def same_more(-Works: F.Rule(), +k: Nat, +k1: Nat, +u: Nat, +areas: +List<Nat>, +areas1: +List<Nat>, +left: +List<S.Drawing>, +ek: {k == k1 : Nat}, +ea: {areas == areas1 : +List<Nat>}, c: None_more(Works, k, u, areas, left)) -> None_more(Works, k1, u, areas1, left):
  %ea : None_more(Works, k1, u, _, left)
  %ek : None_more(Works, _, u, areas, left)
  c

law first_as:
  for -Works: F.Rule()
  for to: F.Stricter(Works)
  for +j: Nat
  for +u: Nat
  for +top: Nat
  for +tt: D.Yes(Nat.is_le(19n, top))
  for +len: Nat
  for +small: D.Yes(Nat.is_le(Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len), 40n))
  for +k: Nat
  for +k2: Nat
  for +areas: +List<Nat>
  for +ek: {k == 1n+j : Nat}
  for +ek2: {k2 == 2n+j : Nat}
  for +ea: {areas == S.upto(len, Nat.add(Nat.mul(4n, 1n+j), 3n)) : +List<Nat>}
  for +c1: D.Clean(top, k, True{}, areas, Nil{})
  for +c2: D.Clean(top, k2, False{}, areas, Nil{})
  for +hu: D.Yes(Nat.is_le(1n+Nat.mul(30n, j), u))
  From(Works, u, Nat.add(Nat.add(Nat.mul(4n, 1n+j), 3n), len))

def first_as(Works, to, j, u, top, tt, len, small, k, k2, areas, ek, ek2, ea, c1, c2, hu):
  +bands = {S.upto(len, Nat.add(Nat.mul(4n, 1n+j), 3n)) : +List<Nat>}
  first(Works, to, j, u, top, tt, len, small, same_scan(top, k, 1n+j, True{}, areas, bands, Nil{}, ek, ea, c1), same_scan(top, k2, 2n+j, False{}, areas, bands, Nil{}, ek2, ea, c2), hu)

law then_as:
  for -Works: F.Rule()
  for to: F.Stricter(Works)
  for +j: Nat
  for +u: Nat
  for +top: Nat
  for +tt: D.Yes(Nat.is_le(19n, top))
  for +b: Nat
  for +len: Nat
  for +small: D.Yes(Nat.is_le(Nat.add(b, len), 40n))
  for +left: +List<S.Drawing>
  for +left2: +List<S.Drawing>
  for +k: Nat
  for +k2: Nat
  for +areas: +List<Nat>
  for +ek: {k == 1n+j : Nat}
  for +ek2: {k2 == 2n+j : Nat}
  for +ea: {areas == S.upto(len, b) : +List<Nat>}
  for +c1: D.Clean(top, k, True{}, areas, left)
  for +c2: D.Clean(top, k2, False{}, areas, left2)
  for +hu: D.Yes(Nat.is_le(1n+Nat.mul(30n, j), u))
  for before: F.Stricter(Works) -> From(Works, u, b)
  for last: None(Works, k, u, areas, left)
  for more: None_more(Works, k, u, areas, left2)
  From(Works, u, Nat.add(b, len))

def then_as(Works, to, j, u, top, tt, b, len, small, left, left2, k, k2, areas, ek, ek2, ea, c1, c2, hu, before, last, more):
  +bands = {S.upto(len, b) : +List<Nat>}
  then(Works, to, j, u, top, tt, b, len, small, left, left2, same_scan(top, k, 1n+j, True{}, areas, bands, left, ek, ea, c1), same_scan(top, k2, 2n+j, False{}, areas, bands, left2, ek2, ea, c2), hu, before,
    same_none(Works, k, 1n+j, u, areas, bands, left, ek, ea, last), same_more(Works, k, 1n+j, u, areas, bands, left2, ek, ea, more))
