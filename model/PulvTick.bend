import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./PulvClock.bend as C
import ./PressOrder.bend as O
import ./PulvSums.bend as S
import ./PulvFeed.bend as Fd
import ./PulvLoop.bend as Lo
import ./PulvOne.bend as P
import ./PulvTurns.bend as U
import ./Rate.bend as R
import ./Timing.bend as T

# A whole tick of the print of PulvOne.
# Written by explore/pulver/proof/pre.py from tick.src, after PulvTick of claude/bend2-graphite.

# ---- At most five wait ----

def Capped(+lv: Nat) -> Type:
  &lv2:Nat -> {Nat.min(lv, 5n) == lv2 : Nat} & (({lv == lv2 : Nat} & {Nat.is_le(5n, lv2) == False{} : Bool}) | (&q:Nat -> {lv == 5n+q : Nat} & {lv2 == 5n : Nat}))

def cap_five(q: Nat) -> {Nat.min(5n+q, 5n) == 5n : Nat}:
  match q:
    case 0n:
      {==}
    case 1n+x:
      {==}

def cap_at(lv: Nat) -> Capped(lv):
  match lv:
    case 0n:
      (0n, ({==}, Inl{({==}, {==})}))
    case 1n:
      (1n, ({==}, Inl{({==}, {==})}))
    case 2n:
      (2n, ({==}, Inl{({==}, {==})}))
    case 3n:
      (3n, ({==}, Inl{({==}, {==})}))
    case 4n:
      (4n, ({==}, Inl{({==}, {==})}))
    case 5n++q:
      (5n, (cap_five(q), Inr{(q, ({==}, {==}))}))

# What the supply still owes: nothing to a full inlet.
def kept(full: Bool, +h: Nat) -> Nat:
  match full:
    case True{}:
      0n
    case False{}:
      h

def full_stock(r: P.Ride, +k: Nat, +h: Nat, +q: Nat, +a: Nat, +w: Nat, +d: Nat, +e: Nat, wet: Fd.Wet(r, 5n+q), st: S.Stock(k, h, 5n+q, a, w, d, P.len(r), e, 1n, 1n)) -> M.Both(S.Stock(k, 0n, 5n, a, w, d, P.len(r), e, 1n, 1n), Fd.Wet(r, 5n)):
  match r:
    case P.R0{}:
      Empty.absurd(M.Both(S.Stock(k, 0n, 5n, a, w, d, 0n, e, 1n, 1n), {5n == 0n : Nat}), A.succ_zero(4n+q, wet))
    case P.R1{x}:
      (S.stock_full(k, h, q, a, w, d, 0n, e, st), Unit{})
    case P.R2{x, y}:
      (S.stock_full(k, h, q, a, w, d, 1n, e, st), Unit{})
    case P.R3{x, y, z}:
      (S.stock_full(k, h, q, a, w, d, 2n, e, st), Unit{})

def fit_stock(+r: P.Ride, +k: Nat, +h: Nat, +lv: Nat, +lv2: Nat, +a: Nat, +w: Nat, +d: Nat, +e: Nat, wet: Fd.Wet(r, lv), st: S.Stock(k, h, lv, a, w, d, P.len(r), e, 1n, 1n),
  or: ({lv == lv2 : Nat} & {Nat.is_le(5n, lv2) == False{} : Bool}) | (&q:Nat -> {lv == 5n+q : Nat} & {lv2 == 5n : Nat})) -> M.Both(S.Stock(k, kept(Nat.is_le(5n, lv2), h), lv2, a, w, d, P.len(r), e, 1n, 1n), Fd.Wet(r, lv2)):
  match or:
    case Inl{both}:
      (+same, no) = both
      %Equal.sym(Bool, Nat.is_le(5n, lv2), False{}, no) : M.Both(S.Stock(k, kept(_, h), lv2, a, w, d, P.len(r), e, 1n, 1n), Fd.Wet(r, lv2))
      ((%same : S.Stock(k, h, _, a, w, d, P.len(r), e, 1n, 1n); st), (%same : Fd.Wet(r, _); wet))
    case Inr{more}:
      (+q, both) = more
      (+big, five) = both
      %Equal.sym(Nat, lv2, 5n, five) : M.Both(S.Stock(k, kept(Nat.is_le(5n, _), h), _, a, w, d, P.len(r), e, 1n, 1n), Fd.Wet(r, _))
      full_stock(r, k, h, q, a, w, d, e, (%big : Fd.Wet(r, _); wet), (%big : S.Stock(k, h, _, a, w, d, P.len(r), e, 1n, 1n); st))

# ---- Whoever is awake has its turn ----

def awake_one(+i: Nat, +todo: +List<Nat>, +f: Nat, h: U.Turn(i, todo, Nil{}, 0n, f)) -> {f == 1n : Nat}:
  (a, b) = h
  %b : {_ == 1n : Nat}
  %A.add_zero(L.count(todo, i)) : {_ == 1n : Nat}
  a

def dry_any(f1: Nat, +l: Nat, wet: {l == 0n : Nat}) -> P.Dry(P.R0{}, f1, l):
  match f1:
    case 0n:
      Unit{}
    case 1n+x:
      wet

def restock(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +e: Nat, +f1: Nat, +z: {l == 0n : Nat}, st: S.Stock(k, g, l, a, w, d, 0n, e, 1n, 1n)) -> S.Stock(k, g, l, a, w, d, 0n, e, 1n, f1):
  (one, (two, (due, so))) = st
  (one, (two, (S.due_dry(a, l, k, e, w, f1, d, z), so)))

def belt_flag(r: P.Ride, +k: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +e: Nat, +n1: Nat, +todo: +List<Nat>, +f1: Nat, turn: U.Turn(3n, todo, Nil{}, P.nap1(r, n1), f1),
  +wet: Fd.Wet(r, l), st: S.Stock(k, g, l, a, w, d, P.len(r), e, 1n, 1n)) -> M.Both(S.Stock(k, g, l, a, w, d, P.len(r), e, 1n, f1), P.Dry(r, f1, l)):
  match r:
    case P.R0{}:
      (restock(k, g, l, a, w, d, e, f1, wet, st), dry_any(f1, l, wet))
    case P.R1{x}:
      ((%Equal.sym(Nat, f1, 1n, awake_one(3n, todo, f1, turn)) : S.Stock(k, g, l, a, w, d, 1n, e, 1n, _); st), Unit{})
    case P.R2{x, y}:
      ((%Equal.sym(Nat, f1, 1n, awake_one(3n, todo, f1, turn)) : S.Stock(k, g, l, a, w, d, 2n, e, 1n, _); st), Unit{})
    case P.R3{x, y, z}:
      ((%Equal.sym(Nat, f1, 1n, awake_one(3n, todo, f1, turn)) : S.Stock(k, g, l, a, w, d, 3n, e, 1n, _); st), Unit{})

def belt_flags(r: P.Ride, +k: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +e: Nat, +n1: Nat, +todo: +List<Nat>, +f0: Nat, +f1: Nat, +is0: {f0 == 1n : Nat}, turn: U.Turn(3n, todo, Nil{}, P.nap1(r, n1), f1),
  +wet: Fd.Wet(r, l), st: S.Stock(k, g, l, a, w, d, P.len(r), e, 1n, 1n)) -> M.Both(S.Stock(k, g, l, a, w, d, P.len(r), e, f0, f1), P.Dry(r, f1, l)):
  %Equal.sym(Nat, f0, 1n, is0) : M.Both(S.Stock(k, g, l, a, w, d, P.len(r), e, _, f1), P.Dry(r, f1, l))
  belt_flag(r, k, g, l, a, w, d, e, n1, todo, f1, turn, wet, st)

def out_flags(u: P.Out, +o1: U32, +v: Nat, +eo: Nat, +w: Nat, +n2: Nat, +todo: +List<Nat>, +f0: Nat, +f2: Nat, +is0: {f0 == 1n : Nat}, turn: U.Turn(4n, todo, Nil{}, P.nap2(u, n2), f2), lv: P.Leaving(o1, v, u, eo, w, 0n, 0n)) -> P.Leaving(o1, v, u, eo, w, f0, f2):
  match u:
    case P.O0{}:
      Unit{}
    case P.O1{+x}:
      (a, (b, c)) = lv
      (a, (b, (%Equal.sym(Nat, f0, 1n, is0) : T.Le(Nat.add(eo, _), Nat.add(w, f2))
        (%Equal.sym(Nat, f2, 1n, awake_one(4n, todo, f2, turn)) : T.Le(Nat.add(eo, 1n), Nat.add(w, _))
        T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.K{0n}}}], [eo, w], (c, Unit{}), {==})))))

# ---- From the evening to the next evening ----

def state_of(x: P.St, +done: +List<Nat>, +lv: Nat, +now: Nat) -> G.State:
  match x:
    case P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold}:
      G.State{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [lv], now, True{}, False{}}

def sold_of(x: P.St) -> Nat:
  match x:
    case P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}:
      sold

# h: what is owed, unless the inlet is full.
def Evening(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +h: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +now: Nat, +r: G.After) -> Type:
  &lv:Nat -> &x:P.St -> &z:P.Gh -> &done:+List<Nat> -> {r == G.After{state_of(x, done, lv, now), sold_of(x)} : G.After} & P.Good(t, tk, o1, v, k, kept(Nat.is_le(5n, lv), h), lv, base, was, p0, had, x, z, Nil{}, done)

def closed(x: P.St, z: P.Gh, +done: +List<Nat>, +lv: Nat, +t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +h: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +now: Nat, good: P.Good(t, tk, o1, v, k, kept(Nat.is_le(5n, lv), h), lv, base, was, p0, had, x, z, Nil{}, done)) ->
    Evening(t, tk, s, s2, o1, gp, v, k, h, base, was, p0, had, now, G.close(G.Pour{[lv], P.work(x, Nil{}, done)}, now, False{})):
  match x z:
    case P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +w, +d, +e, +eo, +y, +f0, +f1, +f2}:
      (lv, (P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, (P.Gh{left, w, d, e, eo, y, f0, f1, f2}, (done, ({==}, good)))))

def after_turns(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +h: Nat, +lv: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +now: Nat, +wo: G.Work, ended: Lo.Ended(t, tk, s, s2, o1, gp, v, k, kept(Nat.is_le(5n, lv), h), lv, base, was, p0, had, wo)) -> Evening(t, tk, s, s2, o1, gp, v, k, h, base, was, p0, had, now, G.close(G.Pour{[lv], wo}, now, False{})):
  (+x, more1) = ended
  (+z, more2) = more1
  (+done, more3) = more2
  (its, good) = more3
  %Equal.sym(G.Work, wo, P.work(x, Nil{}, done), its) : Evening(t, tk, s, s2, o1, gp, v, k, h, base, was, p0, had, now, G.close(G.Pour{[lv], _}, now, False{}))
  closed(x, z, done, lv, t, tk, s, s2, o1, gp, v, k, h, base, was, p0, had, now, good)

def fuel_sum(+x: Nat, +f: Nat, +h: T.Le(x, 5n), +its: {f == 1n : Nat}) -> T.Le(Nat.add(x, f), 28n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{28n}}, [T.Claim{T.V{0n}, T.K{5n}}, T.Claim{T.V{1n}, T.K{1n}}], [x, f], (h, (A.le_of_eq(f, 1n, its), Unit{})), {==})


def dawn_pace(+t: M.Timing, +f0: Nat, +p0: U32, +p: U32, +is0: {f0 == 1n : Nat}, +same: {p == p0 : U32}) -> P.Pace(t, f0, 0n, p0, p):
  %Equal.sym(Nat, f0, 1n, is0) : P.Pace(t, _, 0n, p0, p)
  (same, {==})

def dawn_cold(+c: Bool, +f0: Nat, +k: Nat, +d: Nat, +is0: {f0 == 1n : Nat}, cold: P.Chill(c, 1n, k, d)) -> P.Chill(c, f0, k, d):
  %Equal.sym(Nat, f0, 1n, is0) : P.Chill(c, _, k, d)
  cold

def after_fit(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +h: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +now: Nat, +a: Nat, +p: U32, +turn: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +left: Nat, +w: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f2: Nat,
  +lv: Nat, +lv2: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +todo: +List<Nat>, +f1: Nat, +gear: P.Gear(s, o1, gp, v), +gear2: P.Gear(s2, o1, gp, v), +five: U.Five(todo, Nil{}, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2), +rid: P.Riding(o1, v, r, e), +stw: M.Both(S.Stock(k, kept(Nat.is_le(5n, lv2), h), lv2, a, w, d, P.len(r), e, 1n, 1n), Fd.Wet(r, lv2)),
  did: M.Both(S.Done(k, base, had, d), S.Tally(t, had, left, Nat.add(P.out(u), was))), wound: C.Wound(t, left, w, p), +same: {p == p0 : U32}, +cold: P.Chill(B.warm_of(tk), 1n, k, d), leaves: P.Leaving(o1, v, u, eo, w, 0n, 0n)) ->
    Evening(t, tk, s, s2, o1, gp, v, k, h, base, was, p0, had, now, G.close(G.Pour{[lv2], G.run(28n, P.parts(t, s, s2), tk, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}})}, now, False{})):
  +is0 = {awake_one(0n, todo, f0, T.first(U.Turn(0n, todo, Nil{}, 0n, f0), M.Both(U.Turn(3n, todo, Nil{}, P.nap1(r, n1), f1), M.Both(U.Turn(4n, todo, Nil{}, P.nap2(u, n2), f2), M.Both(O.Once(5n, todo, Nil{}, n3), M.Both(O.Once(6n, todo, Nil{}, 0n), M.Both(Or.All(~(x => U.small(x)), todo), Or.All(~(x => U.small(x)), Nil{})))))), five)) : {f0 == 1n : Nat}}
  +tl1 = {T.second(U.Turn(0n, todo, Nil{}, 0n, f0), M.Both(U.Turn(3n, todo, Nil{}, P.nap1(r, n1), f1), M.Both(U.Turn(4n, todo, Nil{}, P.nap2(u, n2), f2), M.Both(O.Once(5n, todo, Nil{}, n3), M.Both(O.Once(6n, todo, Nil{}, 0n), M.Both(Or.All(~(x => U.small(x)), todo), Or.All(~(x => U.small(x)), Nil{})))))), five) : M.Both(U.Turn(3n, todo, Nil{}, P.nap1(r, n1), f1), M.Both(U.Turn(4n, todo, Nil{}, P.nap2(u, n2), f2), M.Both(O.Once(5n, todo, Nil{}, n3), M.Both(O.Once(6n, todo, Nil{}, 0n), M.Both(Or.All(~(x => U.small(x)), todo), Or.All(~(x => U.small(x)), Nil{}))))))}
  +tl2 = {T.second(U.Turn(3n, todo, Nil{}, P.nap1(r, n1), f1), M.Both(U.Turn(4n, todo, Nil{}, P.nap2(u, n2), f2), M.Both(O.Once(5n, todo, Nil{}, n3), M.Both(O.Once(6n, todo, Nil{}, 0n), M.Both(Or.All(~(x => U.small(x)), todo), Or.All(~(x => U.small(x)), Nil{}))))), tl1) : M.Both(U.Turn(4n, todo, Nil{}, P.nap2(u, n2), f2), M.Both(O.Once(5n, todo, Nil{}, n3), M.Both(O.Once(6n, todo, Nil{}, 0n), M.Both(Or.All(~(x => U.small(x)), todo), Or.All(~(x => U.small(x)), Nil{})))))}
  +g2 = {kept(Nat.is_le(5n, lv2), h) : Nat}
  +sd = {belt_flags(r, k, g2, lv2, a, w, d, e, n1, todo, f0, f1, is0, T.first(U.Turn(3n, todo, Nil{}, P.nap1(r, n1), f1), M.Both(U.Turn(4n, todo, Nil{}, P.nap2(u, n2), f2), M.Both(O.Once(5n, todo, Nil{}, n3), M.Both(O.Once(6n, todo, Nil{}, 0n), M.Both(Or.All(~(x => U.small(x)), todo), Or.All(~(x => U.small(x)), Nil{}))))), tl1),
    T.second(S.Stock(k, g2, lv2, a, w, d, P.len(r), e, 1n, 1n), Fd.Wet(r, lv2), stw), T.first(S.Stock(k, g2, lv2, a, w, d, P.len(r), e, 1n, 1n), Fd.Wet(r, lv2), stw)) : M.Both(S.Stock(k, g2, lv2, a, w, d, P.len(r), e, f0, f1), P.Dry(r, f1, lv2))}
  after_turns(t, tk, s, s2, o1, gp, v, k, h, lv2, base, was, p0, had, now, G.run(28n, P.parts(t, s, s2), tk, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}),
    Lo.loop(28n, todo, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, 0n}, P.Gh{left, w, d, e, eo, 0n, f0, f1, f2}, t, tk, s, s2, o1, gp, v, k, g2, lv2, base, was, p0, had, Nil{}, gear, gear2,
      (five, ((T.first(S.Stock(k, g2, lv2, a, w, d, P.len(r), e, f0, f1), P.Dry(r, f1, lv2), sd), (did, wound)), ((dawn_pace(t, f0, p0, p, is0, same), dawn_cold(B.warm_of(tk), f0, k, d, is0, cold)), ((rid, T.second(S.Stock(k, g2, lv2, a, w, d, P.len(r), e, f0, f1), P.Dry(r, f1, lv2), sd)),
        out_flags(u, o1, v, eo, w, n2, todo, f0, f2, is0, T.first(U.Turn(4n, todo, Nil{}, P.nap2(u, n2), f2), M.Both(O.Once(5n, todo, Nil{}, n3), M.Both(O.Once(6n, todo, Nil{}, 0n), M.Both(Or.All(~(x => U.small(x)), todo), Or.All(~(x => U.small(x)), Nil{})))), tl2), leaves))))),
      fuel_sum(M.len(todo), f0, U.five_len(todo, Nil{}, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, five), is0)))

def after_cap(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +h: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +now: Nat, +a: Nat, +p: U32, +turn: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +left: Nat, +w: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f2: Nat,
  +lv: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +todo: +List<Nat>, +f1: Nat, +gear: P.Gear(s, o1, gp, v), +gear2: P.Gear(s2, o1, gp, v), +five: U.Five(todo, Nil{}, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2), +rid: P.Riding(o1, v, r, e),
  st: S.Stock(k, h, lv, a, w, d, P.len(r), e, 1n, 1n), wet: Fd.Wet(r, lv), did: M.Both(S.Done(k, base, had, d), S.Tally(t, had, left, Nat.add(P.out(u), was))), wound: C.Wound(t, left, w, p), +same: {p == p0 : U32}, +cold: P.Chill(B.warm_of(tk), 1n, k, d), leaves: P.Leaving(o1, v, u, eo, w, 0n, 0n), fit: Capped(lv)) ->
    Evening(t, tk, s, s2, o1, gp, v, k, h, base, was, p0, had, now, G.close(G.Pour{[Nat.min(lv, 5n)], G.run(28n, P.parts(t, s, s2), tk, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}})}, now, False{})):
  (+lv2, both) = fit
  (its, or) = both
  %Equal.sym(Nat, Nat.min(lv, 5n), lv2, its) : Evening(t, tk, s, s2, o1, gp, v, k, h, base, was, p0, had, now, G.close(G.Pour{[_], G.run(28n, P.parts(t, s, s2), tk, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}})}, now, False{}))
  after_fit(t, tk, s, s2, o1, gp, v, k, h, base, was, p0, had, now, a, p, turn, u, low2, n2, n3, left, w, d, e, eo, f0, f2, lv, lv2, r, low1, n1, todo, f1, gear, gear2, five, rid, fit_stock(r, k, h, lv, lv2, a, w, d, e, wet, st, or), did, wound, same, cold, leaves)

def after_feed(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +h: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +now: Nat, +a: Nat, +p: U32, +turn: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +left: Nat, +w: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f2: Nat,
  +r0: P.Ride, +w0: U32, +m0: Nat, +todo0: +List<Nat>, +f: G.Fill, +gear: P.Gear(s, o1, gp, v), +gear2: P.Gear(s2, o1, gp, v), did: M.Both(S.Done(k, base, had, d), S.Tally(t, had, left, Nat.add(P.out(u), was))), wound: C.Wound(t, left, w, p), +same: {p == p0 : U32}, +cold: P.Chill(B.warm_of(tk), 1n, k, d), leaves: P.Leaving(o1, v, u, eo, w, 0n, 0n),
  poured: Fd.Poured(t, tk, s, s2, o1, gp, v, k, a, p, turn, u, low2, n2, n3, w, d, e, f0, f2, h, f)) -> Evening(t, tk, s, s2, o1, gp, v, k, h, base, was, p0, had, now, G.close(G.ran(P.parts(t, s, s2), tk, G.absorb(G.capped(1n, f), G.Pour{Nil{}, G.Work{P.cells(a, p, turn, r0, w0, m0, u, low2, n2, n3), Nil{}, todo0, 0n, False{}, False{}}})), now, False{})):
  (+lv, q1) = poured
  (+ct, q2) = q1
  (+r, q3) = q2
  (+low1, q4) = q3
  (+n1, q5) = q4
  (+todo, q6) = q5
  (+f1, q7) = q6
  (its, both) = q7
  (five, (st, (rid, wet))) = both
  %Equal.sym(G.Fill, f, G.Fill{lv, ct, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}}, its) : Evening(t, tk, s, s2, o1, gp, v, k, h, base, was, p0, had, now, G.close(G.ran(P.parts(t, s, s2), tk, G.absorb(G.capped(1n, _), G.Pour{Nil{}, G.Work{P.cells(a, p, turn, r0, w0, m0, u, low2, n2, n3), Nil{}, todo0, 0n, False{}, False{}}})), now, False{}))
  after_cap(t, tk, s, s2, o1, gp, v, k, h, base, was, p0, had, now, a, p, turn, u, low2, n2, n3, left, w, d, e, eo, f0, f2, lv, r, low1, n1, todo, f1, gear, gear2, five, rid, st, wet, did, wound, same, cold, leaves, cap_at(lv))

# ---- The tick ----


# P.In the first tick the pulverizer has no power yet, but then the work isn't far behind.
def Brisk(warm: Bool, +k: Nat, +d: Nat) -> Data:
  match warm:
    case True{}:
      Unit
    case False{}:
      T.Le(d, Nat.mul(79n, k))

def brisk_day(warm: Bool, +k: Nat, +d: Nat, +x: Nat, +hx: T.Le(x, Nat.mul(1n, k)), h: Brisk(warm, k, d)) -> P.Chill(warm, 1n, k, Nat.add(d, x)):
  match warm:
    case True{}:
      Unit{}
    case False{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{80n, T.V{2n}}}, [T.Claim{T.V{0n}, T.Times{79n, T.V{2n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{2n}}}], [d, x, k], (h, (hx, Unit{})), {==})

# g: what is owed before the tick, h: after it, unless the inlet is full then. x: what the tick asks for.
law tick_ok:
  for +b: Bool
  for +clock: Nat
  for +tk0: B.Tick
  for +warm: Bool
  for +gauge: Nat
  for +t: M.Timing
  for +s: U32
  for +s2: U32
  for +o1: U32
  for +gp: U32
  for +v: Nat
  for +k: Nat
  for +g: Nat
  for +h: Nat
  for +x: Nat
  for +l: Nat
  for +base: Nat
  for +was: Nat
  for +p0: U32
  for +had: Nat
  for +a: Nat
  for +p: U32
  for +turn: Nat
  for +r: P.Ride
  for +low1: U32
  for +n1: Nat
  for +u: P.Out
  for +low2: U32
  for +n2: Nat
  for +n3: Nat
  for +sold: Nat
  for +left: Nat
  for +w: Nat
  for +d: Nat
  for +e: Nat
  for +eo: Nat
  for +y: Nat
  for +f0: Nat
  for +f1: Nat
  for +f2: Nat
  for +done: +List<Nat>
  for +gear: P.Gear(s, o1, gp, v)
  for +gear2: P.Gear(s2, o1, gp, v)
  for +hx: T.Le(x, Nat.mul(1n, k))
  for +hg: T.Le(g, Nat.mul(40n, k))
  for +owe: S.Owing(M.ones(b), k, x, g, h)
  for +brisk: Brisk(warm, k, d)
  for +good: P.Good(t, tk0, o1, v, k, g, l, base, was, p0, had, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, w, d, e, eo, y, f0, f1, f2}, Nil{}, done)
  Evening(t, B.tick_of(B.later(clock), warm), s, s2, o1, gp, v, k, h, Nat.add(base, x), Nat.add(sold, was), p, Nat.add(y, had), B.later(clock), G.tick(G.Plant{P.parts(t, s, s2), [G.Feed{Some{3n}, Game.South{}, 5n, 1n, R.Rate{M.ones(b), 0n}}], gauge}, G.State{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}}))

def idle_stock(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +e: Nat, +f0: Nat, +f1: Nat, +z0: {0n == f0 : Nat}, +z1: {0n == f1 : Nat}, st: S.Stock(k, g, l, a, w, d, n, e, f0, f1)) -> S.Stock(k, g, l, a, w, d, n, e, 0n, 0n):
  %Equal.sym(Nat, 0n, f0, z0) : S.Stock(k, g, l, a, w, d, n, e, _, 0n)
  %Equal.sym(Nat, 0n, f1, z1) : S.Stock(k, g, l, a, w, d, n, e, f0, _)
  st

def idle_out(+u: P.Out, +o1: U32, +v: Nat, +eo: Nat, +w: Nat, +f0: Nat, +f2: Nat, +z0: {0n == f0 : Nat}, +z2: {0n == f2 : Nat}, lv: P.Leaving(o1, v, u, eo, w, f0, f2)) -> P.Leaving(o1, v, u, eo, w, 0n, 0n):
  %Equal.sym(Nat, 0n, f0, z0) : P.Leaving(o1, v, u, eo, w, _, 0n)
  %Equal.sym(Nat, 0n, f2, z2) : P.Leaving(o1, v, u, eo, w, f0, _)
  lv

def none_left(+i: Nat, +done: +List<Nat>, +nap: Nat, +f: Nat, h: U.Turn(i, Nil{}, done, nap, f)) -> {0n == f : Nat}:
  (a, b) = h
  b

def none_three(+done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, h: U.Five(Nil{}, done, n1, n2, n3, f0, f1, f2)) -> M.Both({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, {0n == f2 : Nat})):
  (h0, (h1, (h2, more))) = h
  (none_left(0n, done, 0n, f0, h0), (none_left(3n, done, n1, f1, h1), none_left(4n, done, n2, f2, h2)))

def tick_ok(b, clock, tk0, warm, gauge, t, s, s2, o1, gp, v, k, g, h, x, l, base, was, p0, had, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, w, d, e, eo, y, f0, f1, f2, done, gear, gear2, hx, hg, owe, brisk, good):
  (five_, ((st, ((dn, tal), wound)), (pace, ((rid, dry), leaves)))) = good
  +five = {five_ : U.Five(Nil{}, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2)}
  +zs = {none_three(done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, five) : M.Both({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, {0n == f2 : Nat}))}
  +z0 = {T.first({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, {0n == f2 : Nat}), zs) : {0n == f0 : Nat}}
  +z12 = {T.second({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, {0n == f2 : Nat}), zs) : M.Both({0n == f1 : Nat}, {0n == f2 : Nat})}
  +d2 = {Nat.add(d, x) : Nat}
  after_feed(t, B.tick_of(B.later(clock), warm), s, s2, o1, gp, v, k, h, Nat.add(base, x), Nat.add(sold, was), p, Nat.add(y, had), B.later(clock), a, p, turn, u, low2, n2, n3, left, w, Nat.add(d, x), e, eo, L.count(List.reverse.go(&2, Nat, done, Nil{}), 0n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 4n), r, low1, n1, List.reverse.go(&2, Nat, done, Nil{}),
    G.fill.go(6n, P.parts(t, s, s2), B.tick_of(B.later(clock), warm), Some{3n}, Game.South{}, 5n, 1n, 1n, G.Fill{Nat.add(M.ones(b), l), 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}}),
    gear, gear2, (S.done_day(k, base, Nat.add(y, had), d, x, dn), tal), wound, {==}, brisk_day(warm, k, d, x, hx, brisk), idle_out(u, o1, v, eo, w, f0, f2, z0, T.second({0n == f1 : Nat}, {0n == f2 : Nat}, z12), leaves),
    Fd.fills(t, B.tick_of(B.later(clock), warm), s, s2, o1, gp, v, k, a, p, turn, u, low2, n2, n3, w, Nat.add(d, x), e, L.count(List.reverse.go(&2, Nat, done, Nil{}), 0n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 4n), h, r, low1, n1, List.reverse.go(&2, Nat, done, Nil{}), Nat.add(M.ones(b), l), L.count(List.reverse.go(&2, Nat, done, Nil{}), 3n), gear,
      U.five_again(done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, five),
      S.stock_day(b, k, g, h, x, l, a, w, d, P.len(r), e, hx, hg, owe, idle_stock(k, g, l, a, w, d, P.len(r), e, f0, f1, z0, T.first({0n == f1 : Nat}, {0n == f2 : Nat}, z12), st)), rid))
