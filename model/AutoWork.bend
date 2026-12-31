import Base
import ./Arith.bend as A
import ./AutoBooks.bend as Bk
import ./AutoSpot.bend as Sp
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Law.bend as Lw
import ./Machine.bend as M
import ./PhaseEnd.bend as En
import ./Timing.bend as T

# The work of a tick, as the laws of the game count it on the crafts' clocks,
# is what the smelters did.

def clock_melt(c: B.Cell, +r: +List<B.Cell>, +h: M.Yes(Sp.is_melt(c))) -> {Lw.clocks(c <> r) == Sp.clock_of(c) <> Lw.clocks(r) : +List<U32>}:
  match c:
    case B.Belt{+y0, +y1, +y2}:
      Empty.absurd({Lw.clocks(B.Belt{y0, y1, y2} <> r) == Sp.clock_of(B.Belt{y0, y1, y2}) <> Lw.clocks(r) : +List<U32>}, M.clash(h))
    case B.Smelt{+y0, +y1, +y2, +y3, +y4}:
      {==}
    case B.Held{+y0, +y1, +y2, +y3, +y4, +y5, +y6}:
      Empty.absurd({Lw.clocks(B.Held{y0, y1, y2, y3, y4, y5, y6} <> r) == Sp.clock_of(B.Held{y0, y1, y2, y3, y4, y5, y6}) <> Lw.clocks(r) : +List<U32>}, M.clash(h))
    case B.Lanes{+y0, +y1, +y2, +y3, +y4}:
      Empty.absurd({Lw.clocks(B.Lanes{y0, y1, y2, y3, y4} <> r) == Sp.clock_of(B.Lanes{y0, y1, y2, y3, y4}) <> Lw.clocks(r) : +List<U32>}, M.clash(h))
    case B.Stock{+y0, +y1, +y2, +y3, +y4, +y5, +y6, +y7}:
      Empty.absurd({Lw.clocks(B.Stock{y0, y1, y2, y3, y4, y5, y6, y7} <> r) == Sp.clock_of(B.Stock{y0, y1, y2, y3, y4, y5, y6, y7}) <> Lw.clocks(r) : +List<U32>}, M.clash(h))
    case B.Flips{+y0, +y1, +y2, +y3}:
      Empty.absurd({Lw.clocks(B.Flips{y0, y1, y2, y3} <> r) == Sp.clock_of(B.Flips{y0, y1, y2, y3}) <> Lw.clocks(r) : +List<U32>}, M.clash(h))
    case B.Lift{+y0, +y1, +y2}:
      Empty.absurd({Lw.clocks(B.Lift{y0, y1, y2} <> r) == Sp.clock_of(B.Lift{y0, y1, y2}) <> Lw.clocks(r) : +List<U32>}, M.clash(h))
    case B.Tray{+y0, +y1, +y2, +y3, +y4, +y5}:
      Empty.absurd({Lw.clocks(B.Tray{y0, y1, y2, y3, y4, y5} <> r) == Sp.clock_of(B.Tray{y0, y1, y2, y3, y4, y5}) <> Lw.clocks(r) : +List<U32>}, M.clash(h))
    case B.Still{}:
      Empty.absurd({Lw.clocks(B.Still{} <> r) == Sp.clock_of(B.Still{}) <> Lw.clocks(r) : +List<U32>}, M.clash(h))

def clock_other(c: B.Cell, +r: +List<B.Cell>, +h: M.No(Sp.is_melt(c))) -> {Lw.clocks(c <> r) == Lw.clocks(r) : +List<U32>}:
  match c:
    case B.Belt{+y0, +y1, +y2}:
      {==}
    case B.Smelt{+y0, +y1, +y2, +y3, +y4}:
      Empty.absurd({Lw.clocks(B.Smelt{y0, y1, y2, y3, y4} <> r) == Lw.clocks(r) : +List<U32>}, A.true_false(h))
    case B.Held{+y0, +y1, +y2, +y3, +y4, +y5, +y6}:
      {==}
    case B.Lanes{+y0, +y1, +y2, +y3, +y4}:
      {==}
    case B.Stock{+y0, +y1, +y2, +y3, +y4, +y5, +y6, +y7}:
      {==}
    case B.Flips{+y0, +y1, +y2, +y3}:
      {==}
    case B.Lift{+y0, +y1, +y2}:
      {==}
    case B.Tray{+y0, +y1, +y2, +y3, +y4, +y5}:
      {==}
    case B.Still{}:
      {==}

def belt_other(+c: B.Cell, +e: {c == Sp.belt_cell(c) : B.Cell}) -> M.No(Sp.is_melt(c)):
  %Equal.sym(B.Cell, c, Sp.belt_cell(c), e) : M.No(Sp.is_melt(_))
  {==}

def idle_other(+c: B.Cell, +n: Nat, +e: {c == B.Belt{M.Empty{}, M.one(), n} : B.Cell}) -> M.No(Sp.is_melt(c)):
  %Equal.sym(B.Cell, c, B.Belt{M.Empty{}, M.one(), n}, e) : M.No(Sp.is_melt(_))
  {==}

def lazy_other(+p: B.Part, +c: B.Cell, h: Sp.Lazy(p, c)) -> M.No(Sp.is_melt(c)):
  match h:
    case Inl{x}:
      (b, e) = x
      idle_other(c, Sp.nap_of(c), e)
    case Inr{x}:
      (b, e) = x
      Equal.cong(B.Cell, Bool, y => Sp.is_melt(y), c, B.Still{}, e)

def ore_other(o: En.Ore, +n: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +had: Bool) -> M.No(Sp.is_melt(En.stock(o, n, tk, tu, count, had))):
  match o:
    case En.Coal{}:
      {==}
    case En.Sand{}:
      {==}

def stock_other(+c: B.Cell, +item: M.Item, +n: Nat, +count: Nat, +had: Bool, +e: {c == Sp.stock_cell(item, n, count, had, c) : B.Cell}) -> M.No(Sp.is_melt(c)):
  %Equal.sym(B.Cell, c, Sp.stock_cell(item, n, count, had, c), e) : M.No(Sp.is_melt(_))
  ore_other(Sp.ore(item), n, Sp.take_of(c), Sp.scan_of(c), count, had)

# did: the smelters that worked, work: what the laws count.
def Counts(+t: M.Timing, +did: Nat, +work: Nat) -> Data:
  M.Both(T.Le(did, work), Bk.Honest(t, work, did))

def none_new(t: M.Timing) -> Counts(t, 0n, 0n):
  match t:
    case M.Float{}:
      ({==}, Unit{})
    case M.Nominal{}:
      ({==}, {==})

def counts_add(t: M.Timing, +a: Nat, +b: Nat, +c: Nat, +d: Nat, x: Counts(t, a, b), y: Counts(t, c, d)) -> Counts(t, Nat.add(a, c), Nat.add(b, d)):
  match t:
    case M.Float{}:
      (x1, x2) = x
      (y1, y2) = y
      (A.add_le_add(a, b, c, d, x1, y1), Unit{})
    case M.Nominal{}:
      (x1, x2) = x
      (y1, y2) = y
      (A.add_le_add(a, b, c, d, x1, y1), A.add_le_add(b, a, d, c, x2, y2))

# ---- One smelter ----

def one_did(+t: M.Timing, +p0: U32) -> {M.ones(U32.is_eq(T.pace(t, p0), T.pace(t, p0))) == 1n : Nat}:
  %Equal.sym(Bool, U32.is_eq(T.pace(t, p0), T.pace(t, p0)), True{}, M.u32_same(T.pace(t, p0))) : {M.ones(_) == 1n : Nat}
  {==}

def one_new(t: M.Timing) -> Counts(t, 1n, 1n):
  match t:
    case M.Float{}:
      ({==}, Unit{})
    case M.Nominal{}:
      ({==}, {==})

def same_counts(+t: M.Timing, +n: Nat, +e: {n == 1n : Nat}) -> Counts(t, 1n, n):
  %Equal.sym(Nat, n, 1n, e) : Counts(t, 1n, _)
  one_new(t)

def still(t: M.Timing, +p0: U32, +r: Nat, +c: Cr.Craft(t, r, p0)) -> Counts(t, 0n, M.ones(U32.is_eq(p0, T.pace(t, p0)))):
  match t:
    case M.Float{}:
      (A.zero_le(M.ones(U32.is_eq(p0, T.pace(M.Float{}, p0)))), Unit{})
    case M.Nominal{}:
      %Equal.sym(Bool, U32.is_eq(p0, T.pace(M.Nominal{}, p0)), False{}, Cr.craft_still(r, p0, c)) : Counts(M.Nominal{}, 0n, M.ones(_))
      ({==}, {==})

def melt_counts(did: Bool, +t: M.Timing, +p0: U32, +r: Nat, +c: Cr.Craft(t, r, Sp.moved(did, t, p0))) -> Counts(t, M.ones(did), M.ones(U32.is_eq(Sp.moved(did, t, p0), T.pace(t, p0)))):
  match did:
    case True{}:
      same_counts(t, M.ones(U32.is_eq(T.pace(t, p0), T.pace(t, p0))), one_did(t, p0))
    case False{}:
      still(t, p0, r, c)

# ---- One block ----

# work: what the rest counts. a, b: the lists of the clocks.
def Paces(+t: M.Timing, +did: Nat, +olds: +List<B.Cell>, +cells: +List<B.Cell>) -> Data:
  Counts(t, did, T.paced(t, Lw.clocks(olds), Lw.clocks(cells)))

def skip(+t: M.Timing, +did: Nat, +c0: B.Cell, +os: +List<B.Cell>, +c: B.Cell, +cs: +List<B.Cell>, +a: M.No(Sp.is_melt(c0)), +b: M.No(Sp.is_melt(c)), +h: Paces(t, did, os, cs)) -> Paces(t, did, c0 <> os, c <> cs):
  %Equal.sym(+List<U32>, Lw.clocks(c0 <> os), Lw.clocks(os), clock_other(c0, os, a)) : Counts(t, did, T.paced(t, _, Lw.clocks(c <> cs)))
  %Equal.sym(+List<U32>, Lw.clocks(c <> cs), Lw.clocks(cs), clock_other(c, cs, b)) : Counts(t, did, T.paced(t, Lw.clocks(os), _))
  h

def cook(+t: M.Timing, +d: Bool, +did: Nat, +c0: B.Cell, +os: +List<B.Cell>, +c: B.Cell, +cs: +List<B.Cell>, +rest: Nat, +a: M.Yes(Sp.is_melt(c0)), +b: M.Yes(Sp.is_melt(c)), +e: {Sp.clock_of(c) == Sp.moved(d, t, Sp.clock_of(c0)) : U32}, +cr: Cr.Craft(t, rest, Sp.clock_of(c)), +h: Paces(t, did, os, cs)) -> Paces(t, Nat.add(M.ones(d), did), c0 <> os, c <> cs):
  %Equal.sym(+List<U32>, Lw.clocks(c0 <> os), Sp.clock_of(c0) <> Lw.clocks(os), clock_melt(c0, os, a)) : Counts(t, Nat.add(M.ones(d), did), T.paced(t, _, Lw.clocks(c <> cs)))
  %Equal.sym(+List<U32>, Lw.clocks(c <> cs), Sp.clock_of(c) <> Lw.clocks(cs), clock_melt(c, cs, b)) : Counts(t, Nat.add(M.ones(d), did), T.paced(t, Sp.clock_of(c0) <> Lw.clocks(os), _))
  counts_add(t, M.ones(d), M.ones(U32.is_eq(Sp.clock_of(c), T.pace(t, Sp.clock_of(c0)))), did, T.paced(t, Lw.clocks(os), Lw.clocks(cs)),
    (%Equal.sym(U32, Sp.clock_of(c), Sp.moved(d, t, Sp.clock_of(c0)), e) : Counts(t, M.ones(d), M.ones(U32.is_eq(_, T.pace(t, Sp.clock_of(c0)))))
      melt_counts(d, t, Sp.clock_of(c0), rest, (%e : Cr.Craft(t, rest, _)
        cr))), h)

def smelt_is(+c: B.Cell, +a: Nat, +b: Nat, +m: Nat, +p: U32, +u: Nat, +e: {c == B.Smelt{a, b, m, p, u} : B.Cell}) -> M.Yes(Sp.is_melt(c)):
  %Equal.sym(B.Cell, c, B.Smelt{a, b, m, p, u}, e) : M.Yes(Sp.is_melt(_))
  {==}

def cook_fit(+r: Sp.Rule, +p: B.Part, +c0: B.Cell, +os: +List<B.Cell>, +c: B.Cell, +cs: +List<B.Cell>, +fresh: Bool, +d: Bool, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +did: Nat, +h: Paces(Sp.r_t(r), did, os, cs), fit: Sp.Melts(r, p, c, c0, fresh, d, coal, sand, made, steps, rest)) -> Paces(Sp.r_t(r), Nat.add(M.ones(d), did), c0 <> os, c <> cs):
  (ep, x1) = fit
  (ec, x2) = x1
  (tens, x3) = x2
  (cr, x4) = x3
  (e1, x5) = x4
  (x6, old) = x5
  (mc, ck) = x6
  cook(Sp.r_t(r), d, did, c0, os, c, cs, rest, mc, smelt_is(c, coal, sand, made, Sp.clock_of(c), Sp.turn_of(c), ec), ck, cr, h)

def runs_other(+r: Sp.Rule, +item: M.Item, +quick: Bool, +p: B.Part, +c: B.Cell, +due: Dr.Due, h: Sp.Runs(r, item, quick, p, c, due)) -> M.No(Sp.is_melt(c)):
  (a, h1) = h
  (b, h2) = h1
  belt_other(c, b)

def block(x: Sp.Spot, +r: Sp.Rule, +p: B.Part, +c0: B.Cell, +os: +List<B.Cell>, +c: B.Cell, +cs: +List<B.Cell>, +did: Nat, +h: Paces(Sp.r_t(r), did, os, cs), fit: Sp.Fit(r, p, x, c, c0)) -> Paces(Sp.r_t(r), Nat.add(Ta.val(Ta.Did{}, x), did), c0 <> os, c <> cs):
  match x:
    case Sp.Melt{+fresh, +d, +o, +g, +coal, +sand, +made, +steps, +rest}:
      cook_fit(r, p, c0, os, c, cs, fresh, d, coal, sand, made, steps, rest, did, h, fit)
    case Sp.Head{+fresh, +item, +quick, +due, +hh}:
      (a, h1) = fit
      (nm, u) = a
      (ru, k) = h1
      skip(Sp.r_t(r), did, c0, os, c, cs, nm, runs_other(r, item, quick, p, c, due, ru), h)
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      (nm, h1) = fit
      (ru, k) = h1
      skip(Sp.r_t(r), did, c0, os, c, cs, nm, runs_other(r, M.Silicon{}, quick, p, c, due, ru), h)
    case Sp.Idle{+fresh}:
      (nm, h1) = fit
      skip(Sp.r_t(r), did, c0, os, c, cs, nm, lazy_other(p, c, h1), h)
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      (nm, h1) = fit
      (a, h2) = h1
      (ep, ec) = a
      skip(Sp.r_t(r), did, c0, os, c, cs, nm, stock_other(c, lit, lk, M.ones(odd), had, ec), h)
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      (a, h1) = fit
      (nm, u) = a
      (b, h2) = h1
      (ep, ec) = b
      skip(Sp.r_t(r), did, c0, os, c, cs, nm, stock_other(c, lit, lk, Sp.count_of(c), Sp.had_of(c), ec), h)
    case Sp.Rest{}:
      (nm, h1) = fit
      (nc, e) = h1
      skip(Sp.r_t(r), did, c0, os, c, cs, nm, nc, h)

law work_is:
  for parts: +List<B.Part>
  for xs: +List<Sp.Spot>
  for cells: +List<B.Cell>
  for olds: +List<B.Cell>
  for +r: Sp.Rule
  for +todo: +List<Nat>
  for +done: +List<Nat>
  for +k: Nat
  for h: Sp.Good(parts, xs, cells, olds, r, todo, done, k)
  Paces(Sp.r_t(r), Ta.sum(xs, Ta.Did{}), olds, cells)

def work_is(parts, xs, cells, olds, r, todo, done, k, h):
  match parts xs cells olds:
    case Nil{} Nil{} Nil{} Nil{}:
      none_new(Sp.r_t(r))
    case Con{+p, +ps} Con{+x, +xr} Con{+c, +cs} Con{+c0, +os}:
      (hd, tl) = h
      (fit, q) = hd
      block(x, r, p, c0, os, c, cs, Ta.sum(xr, Ta.Did{}), work_is(ps, xr, cs, os, r, todo, done, 1n+k, tl), fit)
    case Nil{} Nil{} Nil{} Con{+c0, +os}:
      Empty.absurd(Paces(Sp.r_t(r), Ta.sum(Nil{}, Ta.Did{}), c0 <> os, Nil{}), h)
    case Nil{} Nil{} Con{+c, +cs} Nil{}:
      Empty.absurd(Paces(Sp.r_t(r), Ta.sum(Nil{}, Ta.Did{}), Nil{}, c <> cs), h)
    case Nil{} Nil{} Con{+c, +cs} Con{+c0, +os}:
      Empty.absurd(Paces(Sp.r_t(r), Ta.sum(Nil{}, Ta.Did{}), c0 <> os, c <> cs), h)
    case Nil{} Con{+x, +xr} Nil{} Nil{}:
      Empty.absurd(Paces(Sp.r_t(r), Ta.sum(x <> xr, Ta.Did{}), Nil{}, Nil{}), h)
    case Nil{} Con{+x, +xr} Nil{} Con{+c0, +os}:
      Empty.absurd(Paces(Sp.r_t(r), Ta.sum(x <> xr, Ta.Did{}), c0 <> os, Nil{}), h)
    case Nil{} Con{+x, +xr} Con{+c, +cs} Nil{}:
      Empty.absurd(Paces(Sp.r_t(r), Ta.sum(x <> xr, Ta.Did{}), Nil{}, c <> cs), h)
    case Nil{} Con{+x, +xr} Con{+c, +cs} Con{+c0, +os}:
      Empty.absurd(Paces(Sp.r_t(r), Ta.sum(x <> xr, Ta.Did{}), c0 <> os, c <> cs), h)
    case Con{+p, +ps} Nil{} Nil{} Nil{}:
      Empty.absurd(Paces(Sp.r_t(r), Ta.sum(Nil{}, Ta.Did{}), Nil{}, Nil{}), h)
    case Con{+p, +ps} Nil{} Nil{} Con{+c0, +os}:
      Empty.absurd(Paces(Sp.r_t(r), Ta.sum(Nil{}, Ta.Did{}), c0 <> os, Nil{}), h)
    case Con{+p, +ps} Nil{} Con{+c, +cs} Nil{}:
      Empty.absurd(Paces(Sp.r_t(r), Ta.sum(Nil{}, Ta.Did{}), Nil{}, c <> cs), h)
    case Con{+p, +ps} Nil{} Con{+c, +cs} Con{+c0, +os}:
      Empty.absurd(Paces(Sp.r_t(r), Ta.sum(Nil{}, Ta.Did{}), c0 <> os, c <> cs), h)
    case Con{+p, +ps} Con{+x, +xr} Nil{} Nil{}:
      Empty.absurd(Paces(Sp.r_t(r), Ta.sum(x <> xr, Ta.Did{}), Nil{}, Nil{}), h)
    case Con{+p, +ps} Con{+x, +xr} Nil{} Con{+c0, +os}:
      Empty.absurd(Paces(Sp.r_t(r), Ta.sum(x <> xr, Ta.Did{}), c0 <> os, Nil{}), h)
    case Con{+p, +ps} Con{+x, +xr} Con{+c, +cs} Nil{}:
      Empty.absurd(Paces(Sp.r_t(r), Ta.sum(x <> xr, Ta.Did{}), Nil{}, c <> cs), h)
