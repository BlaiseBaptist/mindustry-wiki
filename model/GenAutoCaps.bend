import Base
import ./Arith.bend as A
import ./AutoSums.bend as Su
import ./Drift.bend as Dr
import ./GenAutoCert.bend as C
import ./GenAutoCount.bend as Co
import ./GenAutoDoor.bend as D
import ./GenAutoFull.bend as Fl
import ./GenAutoInv.bend as In
import ./GenAutoOk.bend as Ok
import ./GenAutoSpot.bend as Sp
import ./GenAutoTally.bend as Ta
import ./GenAutoRefuse.bend as Rf
import ./AutoLine.bend as Li
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Timing.bend as T

# How much of an item a line and the makers hold at most (GenAutoOk.caps, times the measure m), and at least when all
# makers are full. AutoCaps for any recipe: an item counts T, the ticks of a craft.

# ---- At most ----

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

def link_most(+q: Nat, +n: Nat, +a: T.Le(n, 10n)) -> T.Le(Nat.mul(q, n), Nat.mul(10n, q)):
  %A.mul_comm(q, 10n) : T.Le(Nat.mul(q, n), _)
  A.mul_le_mul_l(q, n, 10n, a)

def tail_most(+q: Nat, +n: Nat, +g: Nat, +a: T.Le(n, 10n), +b: T.Le(g, Nat.mul(5n, q))) -> T.Le(Nat.add(Nat.mul(q, n), g), Nat.mul(15n, q)):
  T.lin(T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.Times{15n, T.V{0n}}}, [T.Claim{T.V{1n}, T.Times{10n, T.V{0n}}}, T.Claim{T.V{2n}, T.Times{5n, T.V{0n}}}], [q, Nat.mul(q, n), g], (link_most(q, n, a), (b, Unit{})), {==})

def add_most(+m: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +x: T.Le(a, Nat.mul(m, c)), +y: T.Le(b, Nat.mul(m, d))) -> T.Le(Nat.add(a, b), Nat.mul(m, Nat.add(c, d))):
  %Equal.sym(Nat, Nat.mul(m, Nat.add(c, d)), Nat.add(Nat.mul(m, c), Nat.mul(m, d)), A.mul_add(m, c, d)) : T.Le(Nat.add(a, b), _)
  A.add_le_add(a, Nat.mul(m, c), b, Nat.mul(m, d), x, y)

def lack_here(+v: Nat, +s: Nat, +c: Nat, +cs: Nat, +t: Nat, +e: {t == Nat.add(c, cs) : Nat}, +h: T.Le(s, cs)) -> T.Le(Nat.add(Nat.add(v, s), c), Nat.add(t, v)):
  %Equal.sym(Nat, t, Nat.add(c, cs), e) : T.Le(Nat.add(Nat.add(v, s), c), Nat.add(_, v))
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{3n}}], [v, s, c, cs], (h, Unit{}), {==})

def lack_there(+v: Nat, +s: Nat, +c: Nat, +cs: Nat, +t: Nat, +a: Nat, +b: Nat, +e: {t == Nat.add(c, cs) : Nat}, +h: T.Le(v, c), +i: T.Le(Nat.add(s, a), Nat.add(cs, b))) -> T.Le(Nat.add(Nat.add(v, s), a), Nat.add(t, b)):
  %Equal.sym(Nat, t, Nat.add(c, cs), e) : T.Le(Nat.add(Nat.add(v, s), a), Nat.add(_, b))
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{5n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.Plus{T.V{1n}, T.V{4n}}, T.Plus{T.V{3n}, T.V{5n}}}], [v, s, c, cs, a, b], (h, (i, Unit{})), {==})

# T held + n rest, with rest at most T.
def stock_most(+t: Nat, +n: Nat, +c: Nat, +h: Nat, +rest: Nat, +a: T.Le(h, c), +b: T.Le(rest, t)) -> T.Le(Nat.add(Nat.mul(t, h), Nat.mul(n, rest)), Nat.mul(t, Nat.add(c, n))):
  %Equal.sym(Nat, Nat.mul(t, Nat.add(c, n)), Nat.add(Nat.mul(t, c), Nat.mul(t, n)), A.mul_add(t, c, n)) : T.Le(Nat.add(Nat.mul(t, h), Nat.mul(n, rest)), _)
  A.add_le_add(Nat.mul(t, h), Nat.mul(t, c), Nat.mul(n, rest), Nat.mul(t, n), A.mul_le_mul_l(t, h, c, a),
    (%A.mul_comm(n, t) : T.Le(Nat.mul(n, rest), _)
      A.mul_le_mul_l(n, rest, t, b)))

# A maker with at most c of the item.
def make_most(+mk: G.Maker, +item: Nat, +m: Nat, +held: +List<Nat>, +rest: Nat, +c: Nat, +a: T.Le(G.nth0(held, item), c), +b: T.Le(rest, G.ticks_of(mk))) -> T.Le(Nat.mul(m, Ta.stock(mk, item, held, rest)), Nat.mul(m, Nat.mul(G.ticks_of(mk), Nat.add(c, C.need(mk, item))))):
  A.mul_le_mul_l(m, Ta.stock(mk, item, held, rest), Nat.mul(G.ticks_of(mk), Nat.add(c, C.need(mk, item))), stock_most(G.ticks_of(mk), C.need(mk, item), c, G.nth0(held, item), rest, a, b))

def rest_most(+steps: Nat, +rest: Nat, +t: Nat, +e: {Nat.add(steps, rest) == t : Nat}) -> T.Le(rest, t):
  %e : T.Le(rest, _)
  (%A.add_comm(rest, steps) : T.Le(rest, _)
    A.le_add_r(rest, steps))

def cap_ones(b: Bool, +h: Nat, +c: Nat, +l: T.Le(h, Nat.mul(c, M.ones(b)))) -> T.Le(h, c):
  match b:
    case True{}:
      (%A.mul_one(c) : T.Le(h, _)
        l)
    case False{}:
      A.le_trans(h, 0n, c, (%A.mul_zero(c) : T.Le(h, _)
        l), A.zero_le(c))

def or_right(a: Bool, +b: Bool, +no: M.No(a), +h: M.Yes(a || b)) -> M.Yes(b):
  match a:
    case False{}:
      h
    case True{}:
      Empty.absurd(M.Yes(b), A.true_false(no))

# The room for an item that isn't the goal.
def room_at(held: +List<Nat>, ns: +List<Nat>, j: Nat, +i: Nat, +goal: Nat, +c: Nat, +ne: M.No(Nat.is_eq(Nat.add(j, i), goal)), +h: Sp.Room(held, ns, i, goal, c)) -> T.Le(G.nth0(held, j), c):
  match held ns j:
    case Nil{} +ns +j:
      A.zero_le(c)
    case Con{+x, +r} Con{+n, +s} 0n:
      cap_ones(Nat.is_le(1n, n), x, c, or_right(Nat.is_eq(i, goal), Nat.is_le(x, Nat.mul(c, M.ones(Nat.is_le(1n, n)))), ne, M.fst(M.Yes(Nat.is_eq(i, goal) || Nat.is_le(x, Nat.mul(c, M.ones(Nat.is_le(1n, n))))), Sp.Room(r, s, 1n+i, goal, c), h)))
    case Con{+x, +r} Con{+n, +s} 1n++k:
      room_at(r, s, k, 1n+i, goal, c, (%Equal.sym(Nat, Nat.add(k, 1n+i), 1n+Nat.add(k, i), A.add_succ(k, i)) : M.No(Nat.is_eq(_, goal))
        ne), M.snd(M.Yes(Nat.is_eq(i, goal) || Nat.is_le(x, Nat.mul(c, M.ones(Nat.is_le(1n, n))))), Sp.Room(r, s, 1n+i, goal, c), h))
    case Con{+x, +r} Nil{} +j:
      Empty.absurd(T.Le(G.nth0(x <> r, j), c), h)

def room_in(+mk: G.Maker, +held: +List<Nat>, +item: Nat, +ne: M.No(Nat.is_eq(item, G.makes_of(mk))), +h: Sp.Room(held, G.needs_of(mk), 0n, G.makes_of(mk), G.cap_of(mk))) -> T.Le(G.nth0(held, item), G.cap_of(mk)):
  room_at(held, G.needs_of(mk), item, 0n, G.makes_of(mk), G.cap_of(mk), (%Equal.sym(Nat, Nat.add(item, 0n), item, A.add_zero(item)) : M.No(Nat.is_eq(_, G.makes_of(mk)))
    ne), h)

# w times the measure is an item's worth.
def worth_mul(+m: Nat, +t: Nat, +w: Nat, +x: Nat, +h: T.Le(x, Nat.mul(w, Nat.mul(m, t)))) -> T.Le(x, Nat.mul(m, Nat.mul(w, t))):
  %Li.left_comm(w, m, t) : T.Le(x, _)
  h

def when_most(b: Bool, +m: Nat, +t: Nat, +w: Nat, +x: Nat, +h: T.Le(x, Nat.mul(w, Nat.mul(m, t)))) -> T.Le(C.when(b, x), Nat.mul(m, C.when(b, Nat.mul(w, t)))):
  match b:
    case True{}:
      worth_mul(m, t, w, x, h)
    case False{}:
      A.zero_le(Nat.mul(m, 0n))

def of(+r: Sp.Rule) -> Ta.Of:
  Ta.Of{Sp.r_mk(r), Sp.r_short(r)}

def make_fit(+r: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +did: Bool, +held: +List<Nat>, +steps: Nat, +rest: Nat, h: Sp.Makes(r, p, c, c0, fresh, did, held, steps, rest)) ->
    M.Both(Sp.Room(held, G.needs_of(Sp.r_mk(r)), 0n, G.makes_of(Sp.r_mk(r)), G.cap_of(Sp.r_mk(r))), T.Le(rest, G.ticks_of(Sp.r_mk(r)))):
  (ep, h1) = h
  (ec, h2) = h1
  (room, h3) = h2
  (cr, h4) = h3
  (sum, h5) = h4
  (room, rest_most(steps, rest, G.ticks_of(Sp.r_mk(r)), sum))

def make_val(+r: Sp.Rule, +item: Nat, +held: +List<Nat>, +rest: Nat, +ne: M.No(Nat.is_eq(item, G.makes_of(Sp.r_mk(r)))), h: M.Both(Sp.Room(held, G.needs_of(Sp.r_mk(r)), 0n, G.makes_of(Sp.r_mk(r)), G.cap_of(Sp.r_mk(r))), T.Le(rest, G.ticks_of(Sp.r_mk(r))))) ->
    T.Le(Nat.mul(Sp.r_m(r), Ta.stock(Sp.r_mk(r), item, held, rest)), Nat.mul(Sp.r_m(r), Nat.mul(G.ticks_of(Sp.r_mk(r)), Nat.add(G.cap_of(Sp.r_mk(r)), C.need(Sp.r_mk(r), item))))):
  (room, low) = h
  make_most(Sp.r_mk(r), item, Sp.r_m(r), held, rest, G.cap_of(Sp.r_mk(r)), room_in(Sp.r_mk(r), held, item, ne, room), low)

def head_val(+r: Sp.Rule, +item: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +it: Nat, +quick: Bool, +due: Dr.Due, +g: Nat, h: Sp.Fit(r, p, C.Head{fresh, it, quick, due, g}, c, c0)) ->
    T.Le(Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, C.Head{fresh, it, quick, due, g}), Nat.mul(Sp.r_m(r), Ok.cap(C.Head{fresh, it, quick, due, g}, Sp.r_mk(r), item))):
  (a, h1) = h
  (b, calm) = h1
  when_most(Nat.is_eq(it, item), Sp.r_m(r), G.ticks_of(Sp.r_mk(r)), 8n, Nat.add(Nat.mul(Sp.item_worth(r), Dr.many(due)), g),
    head_most(Sp.item_worth(r), Dr.many(due), g, three(due), calm_five(g, Sp.item_owed(r, it), Sp.item_worth(r), C.room(quick, False{}), Sp.togo(fresh, Dr.rear(due)), calm)))

def link_val(+r: Sp.Rule, +item: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +it: Nat, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, h: Sp.Fit(r, p, C.Link{fresh, it, n, odd, had, far}, c, c0)) ->
    T.Le(Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, C.Link{fresh, it, n, odd, had, far}), Nat.mul(Sp.r_m(r), Ok.cap(C.Link{fresh, it, n, odd, had, far}, Sp.r_mk(r), item))):
  (a, h1) = h
  (b, h2) = h1
  (t, k) = h2
  when_most(Nat.is_eq(it, item), Sp.r_m(r), G.ticks_of(Sp.r_mk(r)), 10n, Nat.mul(Sp.item_worth(r), n), link_most(Sp.item_worth(r), n, t))

def tail_val(+r: Sp.Rule, +item: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +it: Nat, +n: Nat, +k: Nat, +g: Nat, +from: Nat, +side: Game.Rot, h: Sp.Fit(r, p, C.Tail{fresh, it, n, k, g, from, side}, c, c0)) ->
    T.Le(Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, C.Tail{fresh, it, n, k, g, from, side}), Nat.mul(Sp.r_m(r), Ok.cap(C.Tail{fresh, it, n, k, g, from, side}, Sp.r_mk(r), item))):
  (a, h1) = h
  (b, h2) = h1
  (t, u) = h2
  when_most(Nat.is_eq(it, item), Sp.r_m(r), G.ticks_of(Sp.r_mk(r)), 15n, Nat.add(Nat.mul(Sp.item_worth(r), n), g),
    tail_most(Sp.item_worth(r), n, g, t, A.le_trans(g, Nat.add(g, Nat.mul(k, Sp.item_owed(r, it))), Nat.mul(5n, Sp.item_worth(r)), A.le_add_r(g, Nat.mul(k, Sp.item_owed(r, it))), u)))

def val_cap(x: C.Spot, +r: Sp.Rule, +item: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +ne: M.No(Nat.is_eq(item, G.makes_of(Sp.r_mk(r)))), +h: Sp.Fit(r, p, x, c, c0)) -> T.Le(Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, x), Nat.mul(Sp.r_m(r), Ok.cap(In.kind(x), Sp.r_mk(r), item))):
  match x:
    case C.Make{+fresh, +did, +o, +g, +held, +steps, +rest}:
      make_val(r, item, held, rest, ne, make_fit(r, p, c, c0, fresh, did, held, steps, rest, h))
    case C.Head{+fresh, +it, +quick, +due, +h0}:
      head_val(r, item, p, c, c0, fresh, it, quick, due, h0, h)
    case C.Drain{+fresh, +quick, +side, +due, +s}:
      A.zero_le(Nat.mul(Sp.r_m(r), 0n))
    case C.Idle{+fresh}:
      A.zero_le(Nat.mul(Sp.r_m(r), 0n))
    case C.Link{+fresh, +it, +n, +odd, +had, +far}:
      link_val(r, item, p, c, c0, fresh, it, n, odd, had, far, h)
    case C.Tail{+fresh, +it, +n, +k, +g, +from, +side}:
      tail_val(r, item, p, c, c0, fresh, it, n, k, g, from, side, h)
    case C.Rest{}:
      A.zero_le(Nat.mul(Sp.r_m(r), 0n))

def sum_cap(parts: +List<G.Part>, xs: +List<C.Spot>, cs: +List<G.Cell>, os: +List<G.Cell>, +r: Sp.Rule, +todo: +List<Nat>, +done: +List<Nat>, +k: Nat, +item: Nat, +ne: M.No(Nat.is_eq(item, G.makes_of(Sp.r_mk(r)))), +good: Sp.Good(parts, xs, cs, os, r, todo, done, k)) -> T.Le(Ta.sum(of(r), xs, Ta.InLine{item, Sp.r_m(r)}), Nat.mul(Sp.r_m(r), Ok.caps(In.kinds_of(xs), Sp.r_mk(r), item))):
  match parts xs cs os:
    case +parts Nil{} +cs +os:
      A.zero_le(Nat.mul(Sp.r_m(r), 0n))
    case Con{+p, +ps} Con{+x, +xr} Con{+c, +cr} Con{+c0, +or}:
      (g1, g2) = good
      (fit, q) = g1
      add_most(Sp.r_m(r), Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, x), Ta.sum(of(r), xr, Ta.InLine{item, Sp.r_m(r)}), Ok.cap(In.kind(x), Sp.r_mk(r), item), Ok.caps(In.kinds_of(xr), Sp.r_mk(r), item), val_cap(x, r, item, p, c, c0, ne, fit), sum_cap(ps, xr, cr, or, r, todo, done, 1n+k, item, ne, g2))
    case Nil{} Con{+x, +xr} +cs +os:
      Empty.absurd(T.Le(Ta.sum(of(r), x <> xr, Ta.InLine{item, Sp.r_m(r)}), Nat.mul(Sp.r_m(r), Ok.caps(In.kinds_of(x <> xr), Sp.r_mk(r), item))), good)
    case Con{+p, +ps} Con{+x, +xr} Nil{} +os:
      Empty.absurd(T.Le(Ta.sum(of(r), x <> xr, Ta.InLine{item, Sp.r_m(r)}), Nat.mul(Sp.r_m(r), Ok.caps(In.kinds_of(x <> xr), Sp.r_mk(r), item))), good)
    case Con{+p, +ps} Con{+x, +xr} Con{+c, +cr} Nil{}:
      Empty.absurd(T.Le(Ta.sum(of(r), x <> xr, Ta.InLine{item, Sp.r_m(r)}), Nat.mul(Sp.r_m(r), Ok.caps(In.kinds_of(x <> xr), Sp.r_mk(r), item))), good)

# The same when what the spot i has is counted for itself.
def Lacks(+r: Sp.Rule, +item: Nat, +xs: +List<C.Spot>, +y: C.Spot) -> Data:
  T.Le(Nat.add(Ta.sum(of(r), xs, Ta.InLine{item, Sp.r_m(r)}), Nat.mul(Sp.r_m(r), Ok.cap(In.kind(y), Sp.r_mk(r), item))), Nat.add(Nat.mul(Sp.r_m(r), Ok.caps(In.kinds_of(xs), Sp.r_mk(r), item)), Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, y)))

def sum_lack(parts: +List<G.Part>, xs: +List<C.Spot>, cs: +List<G.Cell>, os: +List<G.Cell>, j: Nat, +r: Sp.Rule, +todo: +List<Nat>, +done: +List<Nat>, +k: Nat, +item: Nat, +ne: M.No(Nat.is_eq(item, G.makes_of(Sp.r_mk(r)))), +good: Sp.Good(parts, xs, cs, os, r, todo, done, k), +y: C.Spot, +e: {List.get(&2, C.Spot, xs, j) == Some{y} : Maybe<&2, C.Spot>}) -> Lacks(r, item, xs, y):
  match parts xs cs os j:
    case +parts Nil{} +cs +os +j:
      Empty.absurd(Lacks(r, item, Nil{}, y), Su.none_no(~C.Spot, y, e))
    case Con{+p, +ps} Con{+x, +xr} Con{+c, +cr} Con{+c0, +or} 0n:
      (g1, g2) = good
      %Su.some_is(~C.Spot, x, y, e) : Lacks(r, item, x <> xr, _)
      lack_here(Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, x), Ta.sum(of(r), xr, Ta.InLine{item, Sp.r_m(r)}), Nat.mul(Sp.r_m(r), Ok.cap(In.kind(x), Sp.r_mk(r), item)), Nat.mul(Sp.r_m(r), Ok.caps(In.kinds_of(xr), Sp.r_mk(r), item)), Nat.mul(Sp.r_m(r), Nat.add(Ok.cap(In.kind(x), Sp.r_mk(r), item), Ok.caps(In.kinds_of(xr), Sp.r_mk(r), item))),
        A.mul_add(Sp.r_m(r), Ok.cap(In.kind(x), Sp.r_mk(r), item), Ok.caps(In.kinds_of(xr), Sp.r_mk(r), item)), sum_cap(ps, xr, cr, or, r, todo, done, 1n+k, item, ne, g2))
    case Con{+p, +ps} Con{+x, +xr} Con{+c, +cr} Con{+c0, +or} 1n++i:
      (g1, g2) = good
      (fit, q) = g1
      lack_there(Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, x), Ta.sum(of(r), xr, Ta.InLine{item, Sp.r_m(r)}), Nat.mul(Sp.r_m(r), Ok.cap(In.kind(x), Sp.r_mk(r), item)), Nat.mul(Sp.r_m(r), Ok.caps(In.kinds_of(xr), Sp.r_mk(r), item)), Nat.mul(Sp.r_m(r), Nat.add(Ok.cap(In.kind(x), Sp.r_mk(r), item), Ok.caps(In.kinds_of(xr), Sp.r_mk(r), item))), Nat.mul(Sp.r_m(r), Ok.cap(In.kind(y), Sp.r_mk(r), item)), Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, y),
        A.mul_add(Sp.r_m(r), Ok.cap(In.kind(x), Sp.r_mk(r), item), Ok.caps(In.kinds_of(xr), Sp.r_mk(r), item)), val_cap(x, r, item, p, c, c0, ne, fit), sum_lack(ps, xr, cr, or, i, r, todo, done, 1n+k, item, ne, g2, y, e))
    case Nil{} Con{+x, +xr} +cs +os +j:
      Empty.absurd(Lacks(r, item, x <> xr, y), good)
    case Con{+p, +ps} Con{+x, +xr} Nil{} +os +j:
      Empty.absurd(Lacks(r, item, x <> xr, y), good)
    case Con{+p, +ps} Con{+x, +xr} Con{+c, +cr} Nil{} +j:
      Empty.absurd(Lacks(r, item, x <> xr, y), good)

# ---- At least, when every maker is full ----

# What a full maker has, without the craft under way.
def tank(+r: Sp.Rule) -> Nat:
  Nat.mul(G.ticks_of(Sp.r_mk(r)), G.cap_of(Sp.r_mk(r)))

def Fills(+r: Sp.Rule, +item: Nat, +xs: +List<C.Spot>, +a: Nat) -> Data:
  T.Le(Nat.add(Nat.mul(Sp.r_m(r), Nat.mul(tank(r), Ok.makers_in(In.kinds_of(xs)))), a), Ta.sum(of(r), xs, Ta.InLine{item, Sp.r_m(r)}))

def part_of(+r: Sp.Rule, +x: C.Spot) -> Nat:
  Nat.mul(Sp.r_m(r), Nat.mul(tank(r), M.ones(D.is_make(Some{In.kind(x)}))))

def none_of(+m: Nat, +a: Nat, +v: Nat) -> T.Le(Nat.mul(m, Nat.mul(a, 0n)), v):
  %Equal.sym(Nat, Nat.mul(a, 0n), 0n, A.mul_zero(a)) : T.Le(Nat.mul(m, _), v)
  %Equal.sym(Nat, Nat.mul(m, 0n), 0n, A.mul_zero(m)) : T.Le(_, v)
  A.zero_le(v)

def part_make(+m: Nat, +t: Nat, +c: Nat, +h: Nat, +e: Nat, +l: T.Le(c, h)) -> T.Le(Nat.mul(m, Nat.mul(Nat.mul(t, c), 1n)), Nat.mul(m, Nat.add(Nat.mul(t, h), e))):
  %Equal.sym(Nat, Nat.mul(Nat.mul(t, c), 1n), Nat.mul(t, c), A.mul_one(Nat.mul(t, c))) : T.Le(Nat.mul(m, _), Nat.mul(m, Nat.add(Nat.mul(t, h), e)))
  A.mul_le_mul_l(m, Nat.mul(t, c), Nat.add(Nat.mul(t, h), e), A.le_trans(Nat.mul(t, c), Nat.mul(t, h), Nat.add(Nat.mul(t, h), e), A.mul_le_mul_l(t, c, h, l), A.le_add_r(Nat.mul(t, h), e)))

def part_least(x: C.Spot, +r: Sp.Rule, +item: Nat, +h: Fl.full_at(x, Sp.r_mk(r), item)) -> T.Le(part_of(r, x), Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, x)):
  match x:
    case C.Make{+fresh, +did, +o, +g, +held, +steps, +rest}:
      part_make(Sp.r_m(r), G.ticks_of(Sp.r_mk(r)), G.cap_of(Sp.r_mk(r)), G.nth0(held, item), Nat.mul(C.need(Sp.r_mk(r), item), rest), h)
    case C.Head{+fresh, +it, +quick, +due, +h0}:
      none_of(Sp.r_m(r), tank(r), Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, C.Head{fresh, it, quick, due, h0}))
    case C.Drain{+fresh, +quick, +side, +due, +s}:
      none_of(Sp.r_m(r), tank(r), Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, C.Drain{fresh, quick, side, due, s}))
    case C.Idle{+fresh}:
      none_of(Sp.r_m(r), tank(r), Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, C.Idle{fresh}))
    case C.Link{+fresh, +it, +n, +odd, +had, +far}:
      none_of(Sp.r_m(r), tank(r), Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, C.Link{fresh, it, n, odd, had, far}))
    case C.Tail{+fresh, +it, +n, +k, +g, +from, +side}:
      none_of(Sp.r_m(r), tank(r), Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, C.Tail{fresh, it, n, k, g, from, side}))
    case C.Rest{}:
      none_of(Sp.r_m(r), tank(r), Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, C.Rest{}))

def share(+m: Nat, +q: Nat, +a: Nat, +b: Nat) -> {Nat.mul(m, Nat.mul(q, Nat.add(a, b))) == Nat.add(Nat.mul(m, Nat.mul(q, a)), Nat.mul(m, Nat.mul(q, b))) : Nat}:
  %A.mul_add(m, Nat.mul(q, a), Nat.mul(q, b)) : {Nat.mul(m, Nat.mul(q, Nat.add(a, b))) == _ : Nat}
  Equal.cong(Nat, Nat, x => Nat.mul(m, x), Nat.mul(q, Nat.add(a, b)), Nat.add(Nat.mul(q, a), Nat.mul(q, b)), A.mul_add(q, a, b))

def full_there(+v: Nat, +s: Nat, +a: Nat, +b: Nat, +t: Nat, +k: Nat, +e: {t == Nat.add(a, b) : Nat}, +h: T.Le(a, v), +i: T.Le(Nat.add(b, k), s)) -> T.Le(Nat.add(t, k), Nat.add(v, s)):
  %Equal.sym(Nat, t, Nat.add(a, b), e) : T.Le(Nat.add(_, k), Nat.add(v, s))
  T.lin(T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.V{2n}, T.V{0n}}, T.Claim{T.Plus{T.V{3n}, T.V{4n}}, T.V{1n}}], [v, s, a, b, k], (h, (i, Unit{})), {==})

def full_here(+v: Nat, +s: Nat, +b: Nat, +i: T.Le(Nat.add(b, 0n), s)) -> T.Le(Nat.add(b, v), Nat.add(v, s)):
  T.lin(T.Claim{T.Plus{T.V{2n}, T.V{0n}}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.Plus{T.V{2n}, T.K{0n}}, T.V{1n}}], [v, s, b], (i, Unit{}), {==})

def full_sum(xs: +List<C.Spot>, +r: Sp.Rule, +item: Nat, +h: Fl.Full(xs, Sp.r_mk(r), item)) -> Fills(r, item, xs, 0n):
  match xs:
    case Nil{}:
      %Equal.sym(Nat, Nat.add(Nat.mul(Sp.r_m(r), Nat.mul(tank(r), 0n)), 0n), Nat.mul(Sp.r_m(r), Nat.mul(tank(r), 0n)), A.add_zero(Nat.mul(Sp.r_m(r), Nat.mul(tank(r), 0n)))) : T.Le(_, 0n)
      none_of(Sp.r_m(r), tank(r), 0n)
    case Con{+x, +xr}:
      (a, b) = h
      full_there(Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, x), Ta.sum(of(r), xr, Ta.InLine{item, Sp.r_m(r)}), part_of(r, x), Nat.mul(Sp.r_m(r), Nat.mul(tank(r), Ok.makers_in(In.kinds_of(xr)))), Nat.mul(Sp.r_m(r), Nat.mul(tank(r), Nat.add(M.ones(D.is_make(Some{In.kind(x)})), Ok.makers_in(In.kinds_of(xr))))), 0n,
        share(Sp.r_m(r), tank(r), M.ones(D.is_make(Some{In.kind(x)})), Ok.makers_in(In.kinds_of(xr))), part_least(x, r, item, a), full_sum(xr, r, item, b))

# What a spot has comes on top, if it is no maker.
def full_one(xs: +List<C.Spot>, j: Nat, +r: Sp.Rule, +item: Nat, +y: C.Spot, +ny: M.No(D.is_make(Some{In.kind(y)})), +e: {List.get(&2, C.Spot, xs, j) == Some{y} : Maybe<&2, C.Spot>}, +h: Fl.Full(xs, Sp.r_mk(r), item)) -> Fills(r, item, xs, Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, y)):
  match xs j:
    case Nil{} +j:
      Empty.absurd(Fills(r, item, Nil{}, Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, y)), Su.none_no(~C.Spot, y, e))
    case Con{+x, +xr} 0n:
      (a, b) = h
      %Equal.sym(C.Spot, x, y, Su.some_is(~C.Spot, x, y, e)) : Fills(r, item, _ <> xr, Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, y))
      %Equal.sym(Bool, D.is_make(Some{In.kind(y)}), False{}, ny) : T.Le(Nat.add(Nat.mul(Sp.r_m(r), Nat.mul(tank(r), Nat.add(M.ones(_), Ok.makers_in(In.kinds_of(xr))))), Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, y)), Nat.add(Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, y), Ta.sum(of(r), xr, Ta.InLine{item, Sp.r_m(r)})))
      full_here(Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, y), Ta.sum(of(r), xr, Ta.InLine{item, Sp.r_m(r)}), Nat.mul(Sp.r_m(r), Nat.mul(tank(r), Ok.makers_in(In.kinds_of(xr)))), full_sum(xr, r, item, b))
    case Con{+x, +xr} 1n++i:
      (a, b) = h
      full_there(Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, x), Ta.sum(of(r), xr, Ta.InLine{item, Sp.r_m(r)}), part_of(r, x), Nat.mul(Sp.r_m(r), Nat.mul(tank(r), Ok.makers_in(In.kinds_of(xr)))), Nat.mul(Sp.r_m(r), Nat.mul(tank(r), Nat.add(M.ones(D.is_make(Some{In.kind(x)})), Ok.makers_in(In.kinds_of(xr))))), Ta.val(of(r), Ta.InLine{item, Sp.r_m(r)}, y),
        share(Sp.r_m(r), tank(r), M.ones(D.is_make(Some{In.kind(x)})), Ok.makers_in(In.kinds_of(xr))), part_least(x, r, item, a), full_one(xr, i, r, item, y, ny, e, b))
