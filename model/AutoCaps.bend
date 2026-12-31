import Base
import ./Arith.bend as A
import ./AutoLine.bend as Li
import ./AutoFull.bend as Fl
import ./AutoLand.bend as La
import ./AutoPlan.bend as Pl
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoSums.bend as Su
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Timing.bend as T

# How much of an item a line and the smelters hold at most, and at least when all smelters are full.

# ---- At most ----

def melts(ks: +List<Sp.Spot>) -> Nat:
  match ks:
    case Nil{}:
      0n
    case Con{k, r}:
      Nat.add(M.ones(Pl.is_melt(Some{k})), melts(r))

# The most a spot holds of an item, in steps.
def cap(k: Sp.Spot, +item: M.Item) -> Nat:
  match k:
    case Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}:
      Nat.add(Nat.mul(10n, Sp.worth(item)), 40n)
    case Sp.Head{fresh, it, quick, due, h}:
      Ta.when(M.same_item(it, item), Nat.mul(8n, Sp.worth(item)))
    case Sp.Drain{fresh, quick, side, due, s}:
      0n
    case Sp.Idle{fresh}:
      0n
    case Sp.Link{fresh, it, n, odd, had, far}:
      Ta.when(M.same_item(it, item), Nat.mul(10n, Sp.worth(item)))
    case Sp.Tail{fresh, it, n, r, h, from}:
      Ta.when(M.same_item(it, item), Nat.mul(15n, Sp.worth(item)))
    case Sp.Rest{}:
      0n

def caps(ks: +List<Sp.Spot>, +item: M.Item) -> Nat:
  match ks:
    case Nil{}:
      0n
    case Con{k, r}:
      Nat.add(cap(k, item), caps(r, item))

def amount_ten(item: M.Item, +coal: Nat, +sand: Nat, +a: T.Le(coal, 10n), +b: T.Le(sand, 10n)) -> T.Le(Ta.amount(item, coal, sand), 10n):
  match item:
    case M.Coal{}:
      a
    case M.Sand{}:
      b
    case M.Silicon{}:
      {==}

def held_most(+w: Nat, +x: Nat, +n: Nat, +rest: Nat, +h: T.Le(x, n), +r: T.Le(rest, 39n)) -> T.Le(Nat.add(Nat.mul(w, x), 1n+rest), Nat.add(Nat.mul(n, w), 40n)):
  %Equal.sym(Nat, Nat.mul(n, w), Nat.mul(w, n), A.mul_comm(n, w)) : T.Le(Nat.add(Nat.mul(w, x), 1n+rest), Nat.add(_, 40n))
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{2n}}}, T.Plus{T.V{1n}, T.K{40n}}}, [T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{2n}, T.K{39n}}], [Nat.mul(w, x), Nat.mul(w, n), rest], (A.mul_le_mul_l(w, x, n, h), (r, Unit{})), {==})

def three(d: Dr.Due) -> T.Le(Dr.many(d), 3n):
  match d:
    case Dr.D0{}:
      {==}
    case Dr.D1{e}:
      {==}
    case Dr.D2{e, f}:
      {==}
    case Dr.D3{e, f, h}:
      {==}

def calm_five(+g: Nat, +owed: Nat, +q: Nat, +z: Nat, +r: Nat, +h: Li.Calm(g, owed, q, z, 0n, r)) -> T.Le(g, Nat.mul(5n, q)):
  T.lin(T.Claim{T.V{0n}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}], [g, Nat.mul(Li.wait(r, z), owed), Nat.mul(5n, q)], (h, Unit{}), {==})

# many: the items on the head. q: an item's worth.
def head_most(+q: Nat, +many: Nat, +g: Nat, +a: T.Le(many, 3n), +b: T.Le(g, Nat.mul(5n, q))) -> T.Le(Nat.add(Nat.mul(q, many), g), Nat.mul(8n, q)):
  +c = {(%A.mul_comm(q, 3n) : T.Le(Nat.mul(q, many), _)
    A.mul_le_mul_l(q, many, 3n, a)) : T.Le(Nat.mul(q, many), Nat.mul(3n, q))}
  T.lin(T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.Times{8n, T.V{0n}}}, [T.Claim{T.V{1n}, T.Times{3n, T.V{0n}}}, T.Claim{T.V{2n}, T.Times{5n, T.V{0n}}}], [q, Nat.mul(q, many), g], (c, (b, Unit{})), {==})

def eight(+n: Nat, +m: Nat, +w: Nat) -> {Nat.mul(n, Nat.mul(m, w)) == Nat.mul(m, Nat.mul(n, w)) : Nat}:
  Equal.trans(Nat, Nat.mul(n, Nat.mul(m, w)), Nat.mul(Nat.mul(n, m), w), Nat.mul(m, Nat.mul(n, w)), Equal.sym(Nat, Nat.mul(Nat.mul(n, m), w), Nat.mul(n, Nat.mul(m, w)), A.mul_assoc(n, m, w)),
    Equal.trans(Nat, Nat.mul(Nat.mul(n, m), w), Nat.mul(Nat.mul(m, n), w), Nat.mul(m, Nat.mul(n, w)), Equal.cong(Nat, Nat, x => Nat.mul(x, w), Nat.mul(n, m), Nat.mul(m, n), A.mul_comm(n, m)), A.mul_assoc(m, n, w)))

def head_eight(+m: Nat, +w: Nat, +many: Nat, +g: Nat, +a: T.Le(many, 3n), +b: T.Le(g, Nat.mul(5n, Nat.mul(m, w)))) -> T.Le(Nat.add(Nat.mul(Nat.mul(m, w), many), g), Nat.mul(m, Nat.mul(8n, w))):
  %eight(8n, m, w) : T.Le(Nat.add(Nat.mul(Nat.mul(m, w), many), g), _)
  head_most(Nat.mul(m, w), many, g, a, b)

def head_cap(it: M.Item, item: M.Item, +fresh: Bool, +quick: Bool, +due: Dr.Due, +m: Nat, +g: Nat, +h: T.Le(g, Nat.mul(5n, Nat.mul(m, Sp.worth(it))))) -> T.Le(Ta.val(Ta.InLine{item, m}, Sp.Head{fresh, it, quick, due, g}), Nat.mul(m, cap(Sp.Head{fresh, it, quick, due, g}, item))):
  match it item:
    case M.Coal{} M.Coal{}:
      head_eight(m, Sp.worth(M.Coal{}), Dr.many(due), g, three(due), h)
    case M.Coal{} M.Sand{}:
      A.zero_le(Nat.mul(m, 0n))
    case M.Coal{} M.Silicon{}:
      A.zero_le(Nat.mul(m, 0n))
    case M.Sand{} M.Coal{}:
      A.zero_le(Nat.mul(m, 0n))
    case M.Sand{} M.Sand{}:
      head_eight(m, Sp.worth(M.Sand{}), Dr.many(due), g, three(due), h)
    case M.Sand{} M.Silicon{}:
      A.zero_le(Nat.mul(m, 0n))
    case M.Silicon{} M.Coal{}:
      A.zero_le(Nat.mul(m, 0n))
    case M.Silicon{} M.Sand{}:
      A.zero_le(Nat.mul(m, 0n))
    case M.Silicon{} M.Silicon{}:
      head_eight(m, Sp.worth(M.Silicon{}), Dr.many(due), g, three(due), h)

def link_most(+q: Nat, +n: Nat, +a: T.Le(n, 10n)) -> T.Le(Nat.mul(q, n), Nat.mul(10n, q)):
  %A.mul_comm(q, 10n) : T.Le(Nat.mul(q, n), _)
  A.mul_le_mul_l(q, n, 10n, a)

def link_ten(+m: Nat, +w: Nat, +n: Nat, +a: T.Le(n, 10n)) -> T.Le(Nat.mul(Nat.mul(m, w), n), Nat.mul(m, Nat.mul(10n, w))):
  %eight(10n, m, w) : T.Le(Nat.mul(Nat.mul(m, w), n), _)
  link_most(Nat.mul(m, w), n, a)

def tail_most(+q: Nat, +n: Nat, +g: Nat, +a: T.Le(n, 10n), +b: T.Le(g, Nat.mul(5n, q))) -> T.Le(Nat.add(Nat.mul(q, n), g), Nat.mul(15n, q)):
  T.lin(T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.Times{15n, T.V{0n}}}, [T.Claim{T.V{1n}, T.Times{10n, T.V{0n}}}, T.Claim{T.V{2n}, T.Times{5n, T.V{0n}}}], [q, Nat.mul(q, n), g], (link_most(q, n, a), (b, Unit{})), {==})

def tail_ten(+m: Nat, +w: Nat, +n: Nat, +g: Nat, +a: T.Le(n, 10n), +b: T.Le(g, Nat.mul(5n, Nat.mul(m, w)))) -> T.Le(Nat.add(Nat.mul(Nat.mul(m, w), n), g), Nat.mul(m, Nat.mul(15n, w))):
  %eight(15n, m, w) : T.Le(Nat.add(Nat.mul(Nat.mul(m, w), n), g), _)
  tail_most(Nat.mul(m, w), n, g, a, b)

def link_cap(it: M.Item, item: M.Item, +fresh: Bool, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, +m: Nat, +h: T.Le(n, 10n)) -> T.Le(Ta.val(Ta.InLine{item, m}, Sp.Link{fresh, it, n, odd, had, far}), Nat.mul(m, cap(Sp.Link{fresh, it, n, odd, had, far}, item))):
  match it item:
    case M.Coal{} M.Coal{}:
      link_ten(m, Sp.worth(M.Coal{}), n, h)
    case M.Coal{} M.Sand{}:
      A.zero_le(Nat.mul(m, 0n))
    case M.Coal{} M.Silicon{}:
      A.zero_le(Nat.mul(m, 0n))
    case M.Sand{} M.Coal{}:
      A.zero_le(Nat.mul(m, 0n))
    case M.Sand{} M.Sand{}:
      link_ten(m, Sp.worth(M.Sand{}), n, h)
    case M.Sand{} M.Silicon{}:
      A.zero_le(Nat.mul(m, 0n))
    case M.Silicon{} M.Coal{}:
      A.zero_le(Nat.mul(m, 0n))
    case M.Silicon{} M.Sand{}:
      A.zero_le(Nat.mul(m, 0n))
    case M.Silicon{} M.Silicon{}:
      link_ten(m, Sp.worth(M.Silicon{}), n, h)

def tail_cap(it: M.Item, item: M.Item, +fresh: Bool, +n: Nat, +r: Nat, +g: Nat, +from: Nat, +m: Nat, +h: T.Le(n, 10n), +b: T.Le(g, Nat.mul(5n, Nat.mul(m, Sp.worth(it))))) -> T.Le(Ta.val(Ta.InLine{item, m}, Sp.Tail{fresh, it, n, r, g, from}), Nat.mul(m, cap(Sp.Tail{fresh, it, n, r, g, from}, item))):
  match it item:
    case M.Coal{} M.Coal{}:
      tail_ten(m, Sp.worth(M.Coal{}), n, g, h, b)
    case M.Coal{} M.Sand{}:
      A.zero_le(Nat.mul(m, 0n))
    case M.Coal{} M.Silicon{}:
      A.zero_le(Nat.mul(m, 0n))
    case M.Sand{} M.Coal{}:
      A.zero_le(Nat.mul(m, 0n))
    case M.Sand{} M.Sand{}:
      tail_ten(m, Sp.worth(M.Sand{}), n, g, h, b)
    case M.Sand{} M.Silicon{}:
      A.zero_le(Nat.mul(m, 0n))
    case M.Silicon{} M.Coal{}:
      A.zero_le(Nat.mul(m, 0n))
    case M.Silicon{} M.Sand{}:
      A.zero_le(Nat.mul(m, 0n))
    case M.Silicon{} M.Silicon{}:
      tail_ten(m, Sp.worth(M.Silicon{}), n, g, h, b)

# n: how much of the item it has at most.
def melt_cap(+t: M.Timing, +m: Nat, +item: M.Item, +fresh: Bool, +did: Bool, +o: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, +n: Nat, +ck: U32, +h: T.Le(Ta.amount(item, coal, sand), n), +cr: Cr.Craft(t, rest, ck)) ->
    T.Le(Ta.val(Ta.InLine{item, m}, Sp.Melt{fresh, did, o, g, coal, sand, made, steps, rest}), Nat.mul(m, Nat.add(Nat.mul(n, Sp.worth(item)), 40n))):
  A.mul_le_mul_l(m, Ta.held(item, coal, sand, rest), Nat.add(Nat.mul(n, Sp.worth(item)), 40n), held_most(Sp.worth(item), Ta.amount(item, coal, sand), n, rest, h, Cr.craft_most(t, rest, ck, cr)))

def melt_ten(+r: Sp.Rule, +item: M.Item, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +did: Bool, +o: Nat, +g: Nat, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat, h: Sp.Fit(r, p, Sp.Melt{fresh, did, o, g, coal, sand, made, steps, rest}, c, c0)) ->
    T.Le(Ta.val(Ta.InLine{item, Sp.r_m(r)}, Sp.Melt{fresh, did, o, g, coal, sand, made, steps, rest}), Nat.mul(Sp.r_m(r), Nat.add(Nat.mul(10n, Sp.worth(item)), 40n))):
  (ep, h1) = h
  (ec, h2) = h1
  (tens, h3) = h2
  (a, b) = tens
  (cr, h4) = h3
  melt_cap(Sp.r_t(r), Sp.r_m(r), item, fresh, did, o, g, coal, sand, made, steps, rest, 10n, Sp.clock_of(c), amount_ten(item, coal, sand, a, b), cr)

def head_ten(+r: Sp.Rule, +item: M.Item, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +it: M.Item, +quick: Bool, +due: Dr.Due, +g: Nat, h: Sp.Fit(r, p, Sp.Head{fresh, it, quick, due, g}, c, c0)) ->
    T.Le(Ta.val(Ta.InLine{item, Sp.r_m(r)}, Sp.Head{fresh, it, quick, due, g}), Nat.mul(Sp.r_m(r), cap(Sp.Head{fresh, it, quick, due, g}, item))):
  (a, h1) = h
  (b, calm) = h1
  head_cap(it, item, fresh, quick, due, Sp.r_m(r), g, calm_five(g, Sp.r_owed(r), Nat.mul(Sp.r_m(r), Sp.worth(it)), Sp.room(quick, False{}), Sp.togo(fresh, Dr.rear(due)), calm))

def link_fit(+r: Sp.Rule, +item: M.Item, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +it: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, h: Sp.Fit(r, p, Sp.Link{fresh, it, n, odd, had, far}, c, c0)) ->
    T.Le(Ta.val(Ta.InLine{item, Sp.r_m(r)}, Sp.Link{fresh, it, n, odd, had, far}), Nat.mul(Sp.r_m(r), cap(Sp.Link{fresh, it, n, odd, had, far}, item))):
  (a, h1) = h
  (b, h2) = h1
  (t, k) = h2
  link_cap(it, item, fresh, n, odd, had, far, Sp.r_m(r), t)

def tail_fit(+r: Sp.Rule, +item: M.Item, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +it: M.Item, +n: Nat, +k: Nat, +g: Nat, +from: Nat, h: Sp.Fit(r, p, Sp.Tail{fresh, it, n, k, g, from}, c, c0)) ->
    T.Le(Ta.val(Ta.InLine{item, Sp.r_m(r)}, Sp.Tail{fresh, it, n, k, g, from}), Nat.mul(Sp.r_m(r), cap(Sp.Tail{fresh, it, n, k, g, from}, item))):
  (a, h1) = h
  (b, h2) = h1
  (t, u) = h2
  tail_cap(it, item, fresh, n, k, g, from, Sp.r_m(r), t, A.le_trans(g, Nat.add(g, Nat.mul(k, Sp.r_owed(r))), Nat.mul(5n, Nat.mul(Sp.r_m(r), Sp.worth(it))), A.le_add_r(g, Nat.mul(k, Sp.r_owed(r))), u))

def nothing(item: M.Item, +m: Nat, +n: Nat) -> T.Le(0n, Nat.mul(m, n)):
  A.zero_le(Nat.mul(m, n))

def val_cap(x: Sp.Spot, +r: Sp.Rule, +item: M.Item, +p: B.Part, +c: B.Cell, +c0: B.Cell, +h: Sp.Fit(r, p, x, c, c0)) -> T.Le(Ta.val(Ta.InLine{item, Sp.r_m(r)}, x), Nat.mul(Sp.r_m(r), cap(Pl.kind(x), item))):
  match x:
    case Sp.Melt{+fresh, +did, +o, +g, +coal, +sand, +made, +steps, +rest}:
      melt_ten(r, item, p, c, c0, fresh, did, o, g, coal, sand, made, steps, rest, h)
    case Sp.Head{+fresh, +it, +quick, +due, +h0}:
      head_ten(r, item, p, c, c0, fresh, it, quick, due, h0, h)
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      A.zero_le(Nat.mul(Sp.r_m(r), 0n))
    case Sp.Idle{+fresh}:
      A.zero_le(Nat.mul(Sp.r_m(r), 0n))
    case Sp.Link{+fresh, +it, +n, +odd, +had, +far}:
      link_fit(r, item, p, c, c0, fresh, it, n, odd, had, far, h)
    case Sp.Tail{+fresh, +it, +n, +k, +g, +from}:
      tail_fit(r, item, p, c, c0, fresh, it, n, k, g, from, h)
    case Sp.Rest{}:
      A.zero_le(Nat.mul(Sp.r_m(r), 0n))

def add_most(+m: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +x: T.Le(a, Nat.mul(m, c)), +y: T.Le(b, Nat.mul(m, d))) -> T.Le(Nat.add(a, b), Nat.mul(m, Nat.add(c, d))):
  %Equal.sym(Nat, Nat.mul(m, Nat.add(c, d)), Nat.add(Nat.mul(m, c), Nat.mul(m, d)), A.mul_add(m, c, d)) : T.Le(Nat.add(a, b), _)
  A.add_le_add(a, Nat.mul(m, c), b, Nat.mul(m, d), x, y)

def sum_cap(parts: +List<B.Part>, xs: +List<Sp.Spot>, cs: +List<B.Cell>, os: +List<B.Cell>, +r: Sp.Rule, +todo: +List<Nat>, +done: +List<Nat>, +k: Nat, +item: M.Item, +good: Sp.Good(parts, xs, cs, os, r, todo, done, k)) -> T.Le(Ta.sum(xs, Ta.InLine{item, Sp.r_m(r)}), Nat.mul(Sp.r_m(r), caps(Pl.kinds_of(xs), item))):
  match parts xs cs os:
    case +parts Nil{} +cs +os:
      A.zero_le(Nat.mul(Sp.r_m(r), 0n))
    case Con{+p, +ps} Con{+x, +xr} Con{+c, +cr} Con{+c0, +or}:
      (g1, g2) = good
      (fit, q) = g1
      add_most(Sp.r_m(r), Ta.val(Ta.InLine{item, Sp.r_m(r)}, x), Ta.sum(xr, Ta.InLine{item, Sp.r_m(r)}), cap(Pl.kind(x), item), caps(Pl.kinds_of(xr), item), val_cap(x, r, item, p, c, c0, fit), sum_cap(ps, xr, cr, or, r, todo, done, 1n+k, item, g2))
    case Nil{} Con{+x, +xr} +cs +os:
      Empty.absurd(T.Le(Ta.sum(x <> xr, Ta.InLine{item, Sp.r_m(r)}), Nat.mul(Sp.r_m(r), caps(Pl.kinds_of(x <> xr), item))), good)
    case Con{+p, +ps} Con{+x, +xr} Nil{} +os:
      Empty.absurd(T.Le(Ta.sum(x <> xr, Ta.InLine{item, Sp.r_m(r)}), Nat.mul(Sp.r_m(r), caps(Pl.kinds_of(x <> xr), item))), good)
    case Con{+p, +ps} Con{+x, +xr} Con{+c, +cr} Nil{}:
      Empty.absurd(T.Le(Ta.sum(x <> xr, Ta.InLine{item, Sp.r_m(r)}), Nat.mul(Sp.r_m(r), caps(Pl.kinds_of(x <> xr), item))), good)

# The same when what the spot i has is counted for itself.
def Lacks(+m: Nat, +item: M.Item, +xs: +List<Sp.Spot>, +y: Sp.Spot) -> Data:
  T.Le(Nat.add(Ta.sum(xs, Ta.InLine{item, m}), Nat.mul(m, cap(Pl.kind(y), item))), Nat.add(Nat.mul(m, caps(Pl.kinds_of(xs), item)), Ta.val(Ta.InLine{item, m}, y)))

def lack_here(+v: Nat, +s: Nat, +c: Nat, +cs: Nat, +t: Nat, +e: {t == Nat.add(c, cs) : Nat}, +h: T.Le(s, cs)) -> T.Le(Nat.add(Nat.add(v, s), c), Nat.add(t, v)):
  %Equal.sym(Nat, t, Nat.add(c, cs), e) : T.Le(Nat.add(Nat.add(v, s), c), Nat.add(_, v))
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{3n}}], [v, s, c, cs], (h, Unit{}), {==})

def lack_there(+v: Nat, +s: Nat, +c: Nat, +cs: Nat, +t: Nat, +a: Nat, +b: Nat, +e: {t == Nat.add(c, cs) : Nat}, +h: T.Le(v, c), +i: T.Le(Nat.add(s, a), Nat.add(cs, b))) -> T.Le(Nat.add(Nat.add(v, s), a), Nat.add(t, b)):
  %Equal.sym(Nat, t, Nat.add(c, cs), e) : T.Le(Nat.add(Nat.add(v, s), a), Nat.add(_, b))
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{5n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.Plus{T.V{1n}, T.V{4n}}, T.Plus{T.V{3n}, T.V{5n}}}], [v, s, c, cs, a, b], (h, (i, Unit{})), {==})

def sum_lack(parts: +List<B.Part>, xs: +List<Sp.Spot>, cs: +List<B.Cell>, os: +List<B.Cell>, j: Nat, +r: Sp.Rule, +todo: +List<Nat>, +done: +List<Nat>, +k: Nat, +item: M.Item, +good: Sp.Good(parts, xs, cs, os, r, todo, done, k), +y: Sp.Spot, +e: {List.get(&2, Sp.Spot, xs, j) == Some{y} : Maybe<&2, Sp.Spot>}) -> Lacks(Sp.r_m(r), item, xs, y):
  match parts xs cs os j:
    case +parts Nil{} +cs +os +j:
      Empty.absurd(Lacks(Sp.r_m(r), item, Nil{}, y), Su.none_no(~Sp.Spot, y, e))
    case Con{+p, +ps} Con{+x, +xr} Con{+c, +cr} Con{+c0, +or} 0n:
      (g1, g2) = good
      %Su.some_is(~Sp.Spot, x, y, e) : Lacks(Sp.r_m(r), item, x <> xr, _)
      lack_here(Ta.val(Ta.InLine{item, Sp.r_m(r)}, x), Ta.sum(xr, Ta.InLine{item, Sp.r_m(r)}), Nat.mul(Sp.r_m(r), cap(Pl.kind(x), item)), Nat.mul(Sp.r_m(r), caps(Pl.kinds_of(xr), item)), Nat.mul(Sp.r_m(r), Nat.add(cap(Pl.kind(x), item), caps(Pl.kinds_of(xr), item))),
        A.mul_add(Sp.r_m(r), cap(Pl.kind(x), item), caps(Pl.kinds_of(xr), item)), sum_cap(ps, xr, cr, or, r, todo, done, 1n+k, item, g2))
    case Con{+p, +ps} Con{+x, +xr} Con{+c, +cr} Con{+c0, +or} 1n++i:
      (g1, g2) = good
      (fit, q) = g1
      lack_there(Ta.val(Ta.InLine{item, Sp.r_m(r)}, x), Ta.sum(xr, Ta.InLine{item, Sp.r_m(r)}), Nat.mul(Sp.r_m(r), cap(Pl.kind(x), item)), Nat.mul(Sp.r_m(r), caps(Pl.kinds_of(xr), item)), Nat.mul(Sp.r_m(r), Nat.add(cap(Pl.kind(x), item), caps(Pl.kinds_of(xr), item))), Nat.mul(Sp.r_m(r), cap(Pl.kind(y), item)), Ta.val(Ta.InLine{item, Sp.r_m(r)}, y),
        A.mul_add(Sp.r_m(r), cap(Pl.kind(x), item), caps(Pl.kinds_of(xr), item)), val_cap(x, r, item, p, c, c0, fit), sum_lack(ps, xr, cr, or, i, r, todo, done, 1n+k, item, g2, y, e))
    case Nil{} Con{+x, +xr} +cs +os +j:
      Empty.absurd(Lacks(Sp.r_m(r), item, x <> xr, y), good)
    case Con{+p, +ps} Con{+x, +xr} Nil{} +os +j:
      Empty.absurd(Lacks(Sp.r_m(r), item, x <> xr, y), good)
    case Con{+p, +ps} Con{+x, +xr} Con{+c, +cr} Nil{} +j:
      Empty.absurd(Lacks(Sp.r_m(r), item, x <> xr, y), good)

# ---- At least, when every smelter is full ----

def Fills(+m: Nat, +item: M.Item, +xs: +List<Sp.Spot>, +a: Nat) -> Data:
  T.Le(Nat.add(Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), melts(Pl.kinds_of(xs))), Ta.sum(xs, Ta.Yet{}))), a), Ta.sum(xs, Ta.InLine{item, m}))

def ten_amount(item: M.Item, +coal: Nat, +sand: Nat, +h: T.Le(10n, La.amount(item, coal, sand))) -> T.Le(Nat.mul(10n, Sp.worth(item)), Nat.mul(Sp.worth(item), Ta.amount(item, coal, sand))):
  match item:
    case M.Coal{}:
      A.mul_le_mul_l(40n, 10n, coal, h)
    case M.Sand{}:
      A.mul_le_mul_l(20n, 10n, sand, h)
    case M.Silicon{}:
      {==}

def one_most(b: Bool) -> T.Le(M.ones(b), 1n):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

# What a spot adds.
def part_of(+x: Sp.Spot, +item: M.Item) -> Nat:
  Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), M.ones(Pl.is_melt(Some{Pl.kind(x)}))), Ta.val(Ta.Yet{}, x))

def none_of(+m: Nat, +a: Nat) -> {Nat.mul(m, Nat.add(Nat.mul(a, 0n), 0n)) == 0n : Nat}:
  %Equal.sym(Nat, Nat.mul(a, 0n), 0n, A.mul_zero(a)) : {Nat.mul(m, Nat.add(_, 0n)) == 0n : Nat}
  A.mul_zero(m)

def part_least(x: Sp.Spot, +item: M.Item, +m: Nat, +h: Fl.full_at(x, item)) -> T.Le(Nat.mul(m, part_of(x, item)), Ta.val(Ta.InLine{item, m}, x)):
  match x:
    case Sp.Melt{+fresh, +did, +o, +g, +coal, +sand, +made, +steps, +rest}:
      A.mul_le_mul_l(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), 1n), M.ones(fresh)), Ta.held(item, coal, sand, rest),
        (%Equal.sym(Nat, Nat.mul(Nat.mul(10n, Sp.worth(item)), 1n), Nat.mul(10n, Sp.worth(item)), A.mul_one(Nat.mul(10n, Sp.worth(item)))) : T.Le(Nat.add(_, M.ones(fresh)), Ta.held(item, coal, sand, rest))
          A.add_le_add(Nat.mul(10n, Sp.worth(item)), Nat.mul(Sp.worth(item), Ta.amount(item, coal, sand)), M.ones(fresh), 1n+rest, ten_amount(item, coal, sand, h), A.le_trans(M.ones(fresh), 1n, 1n+rest, one_most(fresh), A.zero_le(rest)))))
    case Sp.Head{+fresh, +it, +quick, +due, +h0}:
      (%Equal.sym(Nat, Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), 0n), 0n)), 0n, none_of(m, Nat.mul(10n, Sp.worth(item)))) : T.Le(_, Ta.val(Ta.InLine{item, m}, Sp.Head{fresh, it, quick, due, h0}))
        A.zero_le(Ta.val(Ta.InLine{item, m}, Sp.Head{fresh, it, quick, due, h0})))
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      (%Equal.sym(Nat, Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), 0n), 0n)), 0n, none_of(m, Nat.mul(10n, Sp.worth(item)))) : T.Le(_, Ta.val(Ta.InLine{item, m}, Sp.Drain{fresh, quick, side, due, s}))
        A.zero_le(Ta.val(Ta.InLine{item, m}, Sp.Drain{fresh, quick, side, due, s})))
    case Sp.Idle{+fresh}:
      (%Equal.sym(Nat, Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), 0n), 0n)), 0n, none_of(m, Nat.mul(10n, Sp.worth(item)))) : T.Le(_, Ta.val(Ta.InLine{item, m}, Sp.Idle{fresh}))
        A.zero_le(Ta.val(Ta.InLine{item, m}, Sp.Idle{fresh})))
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      (%Equal.sym(Nat, Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), 0n), 0n)), 0n, none_of(m, Nat.mul(10n, Sp.worth(item)))) : T.Le(_, Ta.val(Ta.InLine{item, m}, Sp.Link{fresh, lit, lk, odd, had, far}))
        A.zero_le(Ta.val(Ta.InLine{item, m}, Sp.Link{fresh, lit, lk, odd, had, far})))
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      (%Equal.sym(Nat, Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), 0n), 0n)), 0n, none_of(m, Nat.mul(10n, Sp.worth(item)))) : T.Le(_, Ta.val(Ta.InLine{item, m}, Sp.Tail{fresh, lit, lk, lr, lh, from}))
        A.zero_le(Ta.val(Ta.InLine{item, m}, Sp.Tail{fresh, lit, lk, lr, lh, from})))
    case Sp.Rest{}:
      (%Equal.sym(Nat, Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), 0n), 0n)), 0n, none_of(m, Nat.mul(10n, Sp.worth(item)))) : T.Le(_, Ta.val(Ta.InLine{item, m}, Sp.Rest{}))
        A.zero_le(Ta.val(Ta.InLine{item, m}, Sp.Rest{})))

def swap_mid(+a: Nat, +b: Nat, +c: Nat, +d: Nat) -> {Nat.add(Nat.add(a, b), Nat.add(c, d)) == Nat.add(Nat.add(a, c), Nat.add(b, d)) : Nat}:
  A.le_antisym(Nat.add(Nat.add(a, b), Nat.add(c, d)), Nat.add(Nat.add(a, c), Nat.add(b, d)),
    T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{1n}, T.V{3n}}}}, [], [a, b, c, d], Unit{}, {==}),
    T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{1n}, T.V{3n}}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}}, [], [a, b, c, d], Unit{}, {==}))

def split(+m: Nat, +q: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat) -> {Nat.mul(m, Nat.add(Nat.mul(q, Nat.add(a, b)), Nat.add(c, d))) == Nat.add(Nat.mul(m, Nat.add(Nat.mul(q, a), c)), Nat.mul(m, Nat.add(Nat.mul(q, b), d))) : Nat}:
  %A.mul_add(m, Nat.add(Nat.mul(q, a), c), Nat.add(Nat.mul(q, b), d)) : {Nat.mul(m, Nat.add(Nat.mul(q, Nat.add(a, b)), Nat.add(c, d))) == _ : Nat}
  %Equal.sym(Nat, Nat.mul(q, Nat.add(a, b)), Nat.add(Nat.mul(q, a), Nat.mul(q, b)), A.mul_add(q, a, b)) : {Nat.mul(m, Nat.add(_, Nat.add(c, d))) == Nat.mul(m, Nat.add(Nat.add(Nat.mul(q, a), c), Nat.add(Nat.mul(q, b), d))) : Nat}
  Equal.cong(Nat, Nat, x => Nat.mul(m, x), Nat.add(Nat.add(Nat.mul(q, a), Nat.mul(q, b)), Nat.add(c, d)), Nat.add(Nat.add(Nat.mul(q, a), c), Nat.add(Nat.mul(q, b), d)), swap_mid(Nat.mul(q, a), Nat.mul(q, b), c, d))

def full_there(+v: Nat, +s: Nat, +a: Nat, +b: Nat, +t: Nat, +k: Nat, +e: {t == Nat.add(a, b) : Nat}, +h: T.Le(a, v), +i: T.Le(Nat.add(b, k), s)) -> T.Le(Nat.add(t, k), Nat.add(v, s)):
  %Equal.sym(Nat, t, Nat.add(a, b), e) : T.Le(Nat.add(_, k), Nat.add(v, s))
  T.lin(T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.V{2n}, T.V{0n}}, T.Claim{T.Plus{T.V{3n}, T.V{4n}}, T.V{1n}}], [v, s, a, b, k], (h, (i, Unit{})), {==})

def full_here(+v: Nat, +s: Nat, +b: Nat, +i: T.Le(Nat.add(b, 0n), s)) -> T.Le(Nat.add(b, v), Nat.add(v, s)):
  T.lin(T.Claim{T.Plus{T.V{2n}, T.V{0n}}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.Plus{T.V{2n}, T.K{0n}}, T.V{1n}}], [v, s, b], (i, Unit{}), {==})

def full_sum(xs: +List<Sp.Spot>, +item: M.Item, +m: Nat, +h: Fl.Full(xs, item)) -> Fills(m, item, xs, 0n):
  match xs:
    case Nil{}:
      %Equal.sym(Nat, Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), 0n), 0n)), 0n, none_of(m, Nat.mul(10n, Sp.worth(item)))) : T.Le(Nat.add(_, 0n), 0n)
      {==}
    case Con{+x, +xr}:
      (a, b) = h
      full_there(Ta.val(Ta.InLine{item, m}, x), Ta.sum(xr, Ta.InLine{item, m}), Nat.mul(m, part_of(x, item)), Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), melts(Pl.kinds_of(xr))), Ta.sum(xr, Ta.Yet{}))), Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), Nat.add(M.ones(Pl.is_melt(Some{Pl.kind(x)})), melts(Pl.kinds_of(xr)))), Nat.add(Ta.val(Ta.Yet{}, x), Ta.sum(xr, Ta.Yet{})))), 0n,
        split(m, Nat.mul(10n, Sp.worth(item)), M.ones(Pl.is_melt(Some{Pl.kind(x)})), melts(Pl.kinds_of(xr)), Ta.val(Ta.Yet{}, x), Ta.sum(xr, Ta.Yet{})), part_least(x, item, m, a), full_sum(xr, item, m, b))

# What a spot has comes on top, if it is no smelter.
def full_one(xs: +List<Sp.Spot>, j: Nat, +item: M.Item, +m: Nat, +y: Sp.Spot, +ny: M.No(Pl.is_melt(Some{Pl.kind(y)})), +vy: {Ta.val(Ta.Yet{}, y) == 0n : Nat}, +e: {List.get(&2, Sp.Spot, xs, j) == Some{y} : Maybe<&2, Sp.Spot>}, +h: Fl.Full(xs, item)) -> Fills(m, item, xs, Ta.val(Ta.InLine{item, m}, y)):
  match xs j:
    case Nil{} +j:
      Empty.absurd(Fills(m, item, Nil{}, Ta.val(Ta.InLine{item, m}, y)), Su.none_no(~Sp.Spot, y, e))
    case Con{+x, +xr} 0n:
      (a, b) = h
      %Equal.sym(Sp.Spot, x, y, Su.some_is(~Sp.Spot, x, y, e)) : Fills(m, item, _ <> xr, Ta.val(Ta.InLine{item, m}, y))
      %Equal.sym(Bool, Pl.is_melt(Some{Pl.kind(y)}), False{}, ny) : T.Le(Nat.add(Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), Nat.add(M.ones(_), melts(Pl.kinds_of(xr)))), Nat.add(Ta.val(Ta.Yet{}, y), Ta.sum(xr, Ta.Yet{})))), Ta.val(Ta.InLine{item, m}, y)), Nat.add(Ta.val(Ta.InLine{item, m}, y), Ta.sum(xr, Ta.InLine{item, m})))
      %Equal.sym(Nat, Ta.val(Ta.Yet{}, y), 0n, vy) : T.Le(Nat.add(Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), melts(Pl.kinds_of(xr))), Nat.add(_, Ta.sum(xr, Ta.Yet{})))), Ta.val(Ta.InLine{item, m}, y)), Nat.add(Ta.val(Ta.InLine{item, m}, y), Ta.sum(xr, Ta.InLine{item, m})))
      full_here(Ta.val(Ta.InLine{item, m}, y), Ta.sum(xr, Ta.InLine{item, m}), Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), melts(Pl.kinds_of(xr))), Ta.sum(xr, Ta.Yet{}))), full_sum(xr, item, m, b))
    case Con{+x, +xr} 1n++i:
      (a, b) = h
      full_there(Ta.val(Ta.InLine{item, m}, x), Ta.sum(xr, Ta.InLine{item, m}), Nat.mul(m, part_of(x, item)), Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), melts(Pl.kinds_of(xr))), Ta.sum(xr, Ta.Yet{}))), Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), Nat.add(M.ones(Pl.is_melt(Some{Pl.kind(x)})), melts(Pl.kinds_of(xr)))), Nat.add(Ta.val(Ta.Yet{}, x), Ta.sum(xr, Ta.Yet{})))), Ta.val(Ta.InLine{item, m}, y),
        split(m, Nat.mul(10n, Sp.worth(item)), M.ones(Pl.is_melt(Some{Pl.kind(x)})), melts(Pl.kinds_of(xr)), Ta.val(Ta.Yet{}, x), Ta.sum(xr, Ta.Yet{})), part_least(x, item, m, a), full_one(xr, i, item, m, y, ny, vy, e, b))

# What the head has.
def full_head(+xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +m: Nat, +fresh: Bool, +it: M.Item, +quick: Bool, +due: Dr.Due, +g: Nat, +e: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Head{fresh, it, quick, due, g}} : Maybe<&2, Sp.Spot>}, +h: Fl.Full(xs, item)) -> Fills(m, item, xs, Ta.val(Ta.InLine{item, m}, Sp.Head{fresh, it, quick, due, g})):
  full_one(xs, j, item, m, Sp.Head{fresh, it, quick, due, g}, {==}, {==}, e, h)
