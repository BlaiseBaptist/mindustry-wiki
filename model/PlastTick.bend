import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./PlastClock.bend as C
import ./PressOrder.bend as O
import ./PlastSums.bend as S
import ./PlastFeed.bend as Fd
import ./PlastLoop.bend as Lo
import ./PlastOne.bend as P
import ./PlastTurns.bend as U
import ./Rate.bend as R
import ./Timing.bend as T

# A whole tick of the print of PlastOne.
# Written by explore/plast/proof/pre.py from tick.src.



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

def full_stock(r: P.Ride, +k: Nat, +h: Nat, +q: Nat, +a: Nat, +left: Nat, +d: Nat, +e: Nat, wet: Fd.Wet(r, 5n+q), st: S.Stock(k, h, 5n+q, a, left, d, P.len(r), e, 1n, 1n)) -> M.Both(S.Stock(k, 0n, 5n, a, left, d, P.len(r), e, 1n, 1n), Fd.Wet(r, 5n)):
  match r:
    case P.R0{}:
      Empty.absurd(M.Both(S.Stock(k, 0n, 5n, a, left, d, 0n, e, 1n, 1n), {5n == 0n : Nat}), A.succ_zero(4n+q, wet))
    case P.R1{x}:
      (S.stock_full(k, h, q, a, left, d, 0n, e, st), Unit{})
    case P.R2{x, y}:
      (S.stock_full(k, h, q, a, left, d, 1n, e, st), Unit{})
    case P.R3{x, y, z}:
      (S.stock_full(k, h, q, a, left, d, 2n, e, st), Unit{})

def fit_stock(+r: P.Ride, +k: Nat, +h: Nat, +lv: Nat, +lv2: Nat, +a: Nat, +left: Nat, +d: Nat, +e: Nat, wet: Fd.Wet(r, lv), st: S.Stock(k, h, lv, a, left, d, P.len(r), e, 1n, 1n),
  or: ({lv == lv2 : Nat} & {Nat.is_le(5n, lv2) == False{} : Bool}) | (&q:Nat -> {lv == 5n+q : Nat} & {lv2 == 5n : Nat})) -> M.Both(S.Stock(k, kept(Nat.is_le(5n, lv2), h), lv2, a, left, d, P.len(r), e, 1n, 1n), Fd.Wet(r, lv2)):
  match or:
    case Inl{both}:
      (+same, no) = both
      %Equal.sym(Bool, Nat.is_le(5n, lv2), False{}, no) : M.Both(S.Stock(k, kept(_, h), lv2, a, left, d, P.len(r), e, 1n, 1n), Fd.Wet(r, lv2))
      ((%same : S.Stock(k, h, _, a, left, d, P.len(r), e, 1n, 1n); st), (%same : Fd.Wet(r, _); wet))
    case Inr{more}:
      (+q, both) = more
      (+big, five) = both
      %Equal.sym(Nat, lv2, 5n, five) : M.Both(S.Stock(k, kept(Nat.is_le(5n, _), h), _, a, left, d, P.len(r), e, 1n, 1n), Fd.Wet(r, _))
      full_stock(r, k, h, q, a, left, d, e, (%big : Fd.Wet(r, _); wet), (%big : S.Stock(k, h, _, a, left, d, P.len(r), e, 1n, 1n); st))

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

def restock(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +f1: Nat, +z: {l == 0n : Nat}, st: S.Stock(k, g, l, a, left, d, 0n, e, 1n, 1n)) -> S.Stock(k, g, l, a, left, d, 0n, e, 1n, f1):
  (one, (two, (due, so))) = st
  (one, (two, (S.due_dry(a, l, k, e, left, f1, d, z), so)))

def belt_flag(r: P.Ride, +k: Nat, +g: Nat, +l: Nat, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +n1: Nat, +todo: +List<Nat>, +f1: Nat, turn: U.Turn(1n, todo, Nil{}, P.nap1(r, n1), f1),
  +wet: Fd.Wet(r, l), st: S.Stock(k, g, l, a, left, d, P.len(r), e, 1n, 1n)) -> M.Both(S.Stock(k, g, l, a, left, d, P.len(r), e, 1n, f1), P.Dry(r, f1, l)):
  match r:
    case P.R0{}:
      (restock(k, g, l, a, left, d, e, f1, wet, st), dry_any(f1, l, wet))
    case P.R1{x}:
      ((%Equal.sym(Nat, f1, 1n, awake_one(1n, todo, f1, turn)) : S.Stock(k, g, l, a, left, d, 1n, e, 1n, _); st), Unit{})
    case P.R2{x, y}:
      ((%Equal.sym(Nat, f1, 1n, awake_one(1n, todo, f1, turn)) : S.Stock(k, g, l, a, left, d, 2n, e, 1n, _); st), Unit{})
    case P.R3{x, y, z}:
      ((%Equal.sym(Nat, f1, 1n, awake_one(1n, todo, f1, turn)) : S.Stock(k, g, l, a, left, d, 3n, e, 1n, _); st), Unit{})

def belt_flags(r: P.Ride, +k: Nat, +g: Nat, +l: Nat, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +n1: Nat, +todo: +List<Nat>, +f0: Nat, +f1: Nat, +is0: {f0 == 1n : Nat}, turn: U.Turn(1n, todo, Nil{}, P.nap1(r, n1), f1),
  +wet: Fd.Wet(r, l), st: S.Stock(k, g, l, a, left, d, P.len(r), e, 1n, 1n)) -> M.Both(S.Stock(k, g, l, a, left, d, P.len(r), e, f0, f1), P.Dry(r, f1, l)):
  %Equal.sym(Nat, f0, 1n, is0) : M.Both(S.Stock(k, g, l, a, left, d, P.len(r), e, _, f1), P.Dry(r, f1, l))
  belt_flag(r, k, g, l, a, left, d, e, n1, todo, f1, turn, wet, st)

def out_flags(u: P.Out, +o1: U32, +v: Nat, +eo: Nat, +wait: Nat, +n2: Nat, +todo: +List<Nat>, +f0: Nat, +f2: Nat, +is0: {f0 == 1n : Nat}, turn: U.Turn(2n, todo, Nil{}, P.nap2(u, n2), f2), lv: P.Leaving(o1, v, u, eo, wait, 0n, 0n)) -> P.Leaving(o1, v, u, eo, wait, f0, f2):
  match u:
    case P.O0{}:
      Unit{}
    case P.O1{+x}:
      (a, (b, c)) = lv
      (a, (b, (%Equal.sym(Nat, f0, 1n, is0) : T.Le(Nat.add(eo, _), Nat.add(wait, f2))
        (%Equal.sym(Nat, f2, 1n, awake_one(2n, todo, f2, turn)) : T.Le(Nat.add(eo, 1n), Nat.add(wait, _))
        T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.K{0n}}}], [eo, wait], (c, Unit{}), {==})))))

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
def Evening(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +h: Nat, +base: Nat, +was: Nat, +now: Nat, +r: G.After) -> Type:
  &lv:Nat -> &x:P.St -> &y:P.Gh -> &done:+List<Nat> -> {r == G.After{state_of(x, done, lv, now), sold_of(x)} : G.After} & P.Good(t, o1, v, k, B.warm_of(tk), wb, p0, kept(Nat.is_le(5n, lv), h), lv, base, was, x, y, Nil{}, done)

def closed(x: P.St, y: P.Gh, +done: +List<Nat>, +lv: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +h: Nat, +base: Nat, +was: Nat, +now: Nat, good: P.Good(t, o1, v, k, B.warm_of(tk), wb, p0, kept(Nat.is_le(5n, lv), h), lv, base, was, x, y, Nil{}, done)) ->
    Evening(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, h, base, was, now, G.close(G.Pour{[lv], P.work(x, Nil{}, done)}, now, False{})):
  match x y:
    case P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2}:
      (lv, (P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, (P.Gh{left, wait, d, e, eo, f0, f1, f2}, (done, ({==}, good)))))

def after_turns(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +h: Nat, +lv: Nat, +base: Nat, +was: Nat, +now: Nat, +w: G.Work, ended: Lo.Ended(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, kept(Nat.is_le(5n, lv), h), lv, base, was, w)) -> Evening(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, h, base, was, now, G.close(G.Pour{[lv], w}, now, False{})):
  (+x, more1) = ended
  (+y, more2) = more1
  (+done, more3) = more2
  (its, good) = more3
  %Equal.sym(G.Work, w, P.work(x, Nil{}, done), its) : Evening(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, h, base, was, now, G.close(G.Pour{[lv], _}, now, False{}))
  closed(x, y, done, lv, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, h, base, was, now, good)

def fuel_sum(+x: Nat, +f: Nat, +h: T.Le(x, 5n), +its: {f == 1n : Nat}) -> T.Le(Nat.add(x, f), 24n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{24n}}, [T.Claim{T.V{0n}, T.K{5n}}, T.Claim{T.V{1n}, T.K{1n}}], [x, f], (h, (A.le_of_eq(f, 1n, its), Unit{})), {==})


def after_fit(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +h: Nat, +base: Nat, +was: Nat, +now: Nat, +a: Nat, +p: U32, +turn: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f2: Nat,
  +lv: Nat, +lv2: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +todo: +List<Nat>, +f1: Nat, +gear: P.Gear(s, o1, gp, v), +five: U.Five(todo, Nil{}, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2), +rid: P.Riding(o1, v, r, e), +stw: M.Both(S.Stock(k, kept(Nat.is_le(5n, lv2), h), lv2, a, left, d, P.len(r), e, 1n, 1n), Fd.Wet(r, lv2)),
  paid: S.Pay(t, B.warm_of(tk), k, base, left, d, Nat.add(P.out(u), was), wb, p0, p, 1n), wound: C.Wound(t, left, wait, p), leaves: P.Leaving(o1, v, u, eo, wait, 0n, 0n)) ->
    Evening(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, h, base, was, now, G.close(G.Pour{[lv2], G.run(24n, P.parts(t, o, s, f3, al), tk, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}})}, now, False{})):
  +is0 = {awake_one(0n, todo, f0, T.first(U.Turn(0n, todo, Nil{}, 0n, f0), M.Both(U.Turn(1n, todo, Nil{}, P.nap1(r, n1), f1), M.Both(U.Turn(2n, todo, Nil{}, P.nap2(u, n2), f2), M.Both(O.Once(4n, todo, Nil{}, n3), M.Both(O.Once(5n, todo, Nil{}, 0n), M.Both(Or.All(~(x => U.small(x)), todo), Or.All(~(x => U.small(x)), Nil{})))))), five)) : {f0 == 1n : Nat}}
  +tl1 = {T.second(U.Turn(0n, todo, Nil{}, 0n, f0), M.Both(U.Turn(1n, todo, Nil{}, P.nap1(r, n1), f1), M.Both(U.Turn(2n, todo, Nil{}, P.nap2(u, n2), f2), M.Both(O.Once(4n, todo, Nil{}, n3), M.Both(O.Once(5n, todo, Nil{}, 0n), M.Both(Or.All(~(x => U.small(x)), todo), Or.All(~(x => U.small(x)), Nil{})))))), five) : M.Both(U.Turn(1n, todo, Nil{}, P.nap1(r, n1), f1), M.Both(U.Turn(2n, todo, Nil{}, P.nap2(u, n2), f2), M.Both(O.Once(4n, todo, Nil{}, n3), M.Both(O.Once(5n, todo, Nil{}, 0n), M.Both(Or.All(~(x => U.small(x)), todo), Or.All(~(x => U.small(x)), Nil{}))))))}
  +tl2 = {T.second(U.Turn(1n, todo, Nil{}, P.nap1(r, n1), f1), M.Both(U.Turn(2n, todo, Nil{}, P.nap2(u, n2), f2), M.Both(O.Once(4n, todo, Nil{}, n3), M.Both(O.Once(5n, todo, Nil{}, 0n), M.Both(Or.All(~(x => U.small(x)), todo), Or.All(~(x => U.small(x)), Nil{}))))), tl1) : M.Both(U.Turn(2n, todo, Nil{}, P.nap2(u, n2), f2), M.Both(O.Once(4n, todo, Nil{}, n3), M.Both(O.Once(5n, todo, Nil{}, 0n), M.Both(Or.All(~(x => U.small(x)), todo), Or.All(~(x => U.small(x)), Nil{})))))}
  +g2 = {kept(Nat.is_le(5n, lv2), h) : Nat}
  +sd = {belt_flags(r, k, g2, lv2, a, left, d, e, n1, todo, f0, f1, is0, T.first(U.Turn(1n, todo, Nil{}, P.nap1(r, n1), f1), M.Both(U.Turn(2n, todo, Nil{}, P.nap2(u, n2), f2), M.Both(O.Once(4n, todo, Nil{}, n3), M.Both(O.Once(5n, todo, Nil{}, 0n), M.Both(Or.All(~(x => U.small(x)), todo), Or.All(~(x => U.small(x)), Nil{}))))), tl1),
    T.second(S.Stock(k, g2, lv2, a, left, d, P.len(r), e, 1n, 1n), Fd.Wet(r, lv2), stw), T.first(S.Stock(k, g2, lv2, a, left, d, P.len(r), e, 1n, 1n), Fd.Wet(r, lv2), stw)) : M.Both(S.Stock(k, g2, lv2, a, left, d, P.len(r), e, f0, f1), P.Dry(r, f1, lv2))}
  after_turns(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, h, lv2, base, was, now, G.run(24n, P.parts(t, o, s, f3, al), tk, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}),
    Lo.loop(24n, todo, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, 0n}, P.Gh{left, wait, d, e, eo, f0, f1, f2}, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g2, lv2, base, was, Nil{}, gear,
      (five, ((T.first(S.Stock(k, g2, lv2, a, left, d, P.len(r), e, f0, f1), P.Dry(r, f1, lv2), sd), ((%Equal.sym(Nat, f0, 1n, is0) : S.Pay(t, B.warm_of(tk), k, base, left, d, Nat.add(P.out(u), was), wb, p0, p, _); paid), wound)), ((rid, T.second(S.Stock(k, g2, lv2, a, left, d, P.len(r), e, f0, f1), P.Dry(r, f1, lv2), sd)),
        out_flags(u, o1, v, eo, wait, n2, todo, f0, f2, is0, T.first(U.Turn(2n, todo, Nil{}, P.nap2(u, n2), f2), M.Both(O.Once(4n, todo, Nil{}, n3), M.Both(O.Once(5n, todo, Nil{}, 0n), M.Both(Or.All(~(x => U.small(x)), todo), Or.All(~(x => U.small(x)), Nil{})))), tl2), leaves)))),
      fuel_sum(M.len(todo), f0, U.five_len(todo, Nil{}, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, five), is0)))

def after_cap(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +h: Nat, +base: Nat, +was: Nat, +now: Nat, +a: Nat, +p: U32, +turn: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f2: Nat,
  +lv: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +todo: +List<Nat>, +f1: Nat, +gear: P.Gear(s, o1, gp, v), +five: U.Five(todo, Nil{}, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2), +rid: P.Riding(o1, v, r, e),
  st: S.Stock(k, h, lv, a, left, d, P.len(r), e, 1n, 1n), wet: Fd.Wet(r, lv), paid: S.Pay(t, B.warm_of(tk), k, base, left, d, Nat.add(P.out(u), was), wb, p0, p, 1n), wound: C.Wound(t, left, wait, p), leaves: P.Leaving(o1, v, u, eo, wait, 0n, 0n), fit: Capped(lv)) ->
    Evening(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, h, base, was, now, G.close(G.Pour{[Nat.min(lv, 5n)], G.run(24n, P.parts(t, o, s, f3, al), tk, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}})}, now, False{})):
  (+lv2, both) = fit
  (its, or) = both
  %Equal.sym(Nat, Nat.min(lv, 5n), lv2, its) : Evening(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, h, base, was, now, G.close(G.Pour{[_], G.run(24n, P.parts(t, o, s, f3, al), tk, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}})}, now, False{}))
  after_fit(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, h, base, was, now, a, p, turn, u, low2, n2, n3, left, wait, d, e, eo, f0, f2, lv, lv2, r, low1, n1, todo, f1, gear, five, rid, fit_stock(r, k, h, lv, lv2, a, left, d, e, wet, st, or), paid, wound, leaves)

def after_feed(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +h: Nat, +base: Nat, +was: Nat, +now: Nat, +a: Nat, +p: U32, +turn: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f2: Nat,
  +r0: P.Ride, +w0: U32, +m0: Nat, +todo0: +List<Nat>, +f: G.Fill, +gear: P.Gear(s, o1, gp, v), paid: S.Pay(t, B.warm_of(tk), k, base, left, d, Nat.add(P.out(u), was), wb, p0, p, 1n), wound: C.Wound(t, left, wait, p), leaves: P.Leaving(o1, v, u, eo, wait, 0n, 0n),
  poured: Fd.Poured(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, a, p, turn, u, low2, n2, n3, left, d, e, f0, f2, h, f)) -> Evening(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, h, base, was, now, G.close(G.ran(P.parts(t, o, s, f3, al), tk, G.absorb(G.capped(1n, f), G.Pour{Nil{}, G.Work{P.cells(a, p, turn, r0, w0, m0, u, low2, n2, n3), Nil{}, todo0, 0n, False{}, False{}}})), now, False{})):
  (+lv, q1) = poured
  (+ct, q2) = q1
  (+r, q3) = q2
  (+low1, q4) = q3
  (+n1, q5) = q4
  (+todo, q6) = q5
  (+f1, q7) = q6
  (its, both) = q7
  (five, (st, (rid, wet))) = both
  %Equal.sym(G.Fill, f, G.Fill{lv, ct, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, todo, 0n, False{}, False{}}}, its) : Evening(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, h, base, was, now, G.close(G.ran(P.parts(t, o, s, f3, al), tk, G.absorb(G.capped(1n, _), G.Pour{Nil{}, G.Work{P.cells(a, p, turn, r0, w0, m0, u, low2, n2, n3), Nil{}, todo0, 0n, False{}, False{}}})), now, False{}))
  after_cap(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, h, base, was, now, a, p, turn, u, low2, n2, n3, left, wait, d, e, eo, f0, f2, lv, r, low1, n1, todo, f1, gear, five, rid, st, wet, paid, wound, leaves, cap_at(lv))

# ---- The tick ----


# g: what is owed before the tick, h: after it, unless the inlet is full then. x: what the tick asks for.
law tick_ok:
  for +b: Bool
  for +clock: Nat
  for +warm: Bool
  for +gauge: Nat
  for +t: M.Timing
  for +o: Fo.Three
  for +s: U32
  for +f3: Maybe<&2, Nat>
  for +al: Bool
  for +o1: U32
  for +gp: U32
  for +v: Nat
  for +k: Nat
  for +wb: Nat
  for +p0: U32
  for +wm: Bool
  for +g: Nat
  for +h: Nat
  for +x: Nat
  for +l: Nat
  for +base: Nat
  for +was: Nat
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
  for +wait: Nat
  for +d: Nat
  for +e: Nat
  for +eo: Nat
  for +f0: Nat
  for +f1: Nat
  for +f2: Nat
  for +done: +List<Nat>
  for +gear: P.Gear(s, o1, gp, v)
  for +hx: T.Le(x, Nat.mul(1n, k))
  for +hg: T.Le(g, Nat.mul(30n, k))
  for +owe: S.Owing(M.ones(b), k, x, g, h)
  for +ice: S.Chill(warm, k, Nat.add(d, x))
  for +good: P.Good(t, o1, v, k, wm, wb, p0, g, l, base, was, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, wait, d, e, eo, f0, f1, f2}, Nil{}, done)
  Evening(t, o, B.tick_of(B.later(clock), warm), s, f3, al, o1, gp, v, k, Nat.add(C.worked(p0, p), wb), p, h, Nat.add(base, x), Nat.add(sold, was), B.later(clock), G.tick(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.Rate{M.ones(b), 0n}}], gauge}, G.State{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}}))

def idle_stock(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +left: Nat, +d: Nat, +n: Nat, +e: Nat, +f0: Nat, +f1: Nat, +z0: {0n == f0 : Nat}, +z1: {0n == f1 : Nat}, st: S.Stock(k, g, l, a, left, d, n, e, f0, f1)) -> S.Stock(k, g, l, a, left, d, n, e, 0n, 0n):
  %Equal.sym(Nat, 0n, f0, z0) : S.Stock(k, g, l, a, left, d, n, e, _, 0n)
  %Equal.sym(Nat, 0n, f1, z1) : S.Stock(k, g, l, a, left, d, n, e, f0, _)
  st

def idle_out(+u: P.Out, +o1: U32, +v: Nat, +eo: Nat, +wait: Nat, +f0: Nat, +f2: Nat, +z0: {0n == f0 : Nat}, +z2: {0n == f2 : Nat}, lv: P.Leaving(o1, v, u, eo, wait, f0, f2)) -> P.Leaving(o1, v, u, eo, wait, 0n, 0n):
  %Equal.sym(Nat, 0n, f0, z0) : P.Leaving(o1, v, u, eo, wait, _, 0n)
  %Equal.sym(Nat, 0n, f2, z2) : P.Leaving(o1, v, u, eo, wait, f0, _)
  lv

def none_left(+i: Nat, +done: +List<Nat>, +nap: Nat, +f: Nat, h: U.Turn(i, Nil{}, done, nap, f)) -> {0n == f : Nat}:
  (a, b) = h
  b

def none_three(+done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +f0: Nat, +f1: Nat, +f2: Nat, h: U.Five(Nil{}, done, n1, n2, n3, f0, f1, f2)) -> M.Both({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, {0n == f2 : Nat})):
  (h0, (h1, (h2, more))) = h
  (none_left(0n, done, 0n, f0, h0), (none_left(1n, done, n1, f1, h1), none_left(2n, done, n2, f2, h2)))

def tick_ok(b, clock, warm, gauge, t, o, s, f3, al, o1, gp, v, k, wb, p0, wm, g, h, x, l, base, was, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, wait, d, e, eo, f0, f1, f2, done, gear, hx, hg, owe, ice, good):
  (five_, ((st, (paid, wound)), ((rid, dry), leaves))) = good
  +five = {five_ : U.Five(Nil{}, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2)}
  +zs = {none_three(done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, five) : M.Both({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, {0n == f2 : Nat}))}
  +z0 = {T.first({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, {0n == f2 : Nat}), zs) : {0n == f0 : Nat}}
  +z12 = {T.second({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, {0n == f2 : Nat}), zs) : M.Both({0n == f1 : Nat}, {0n == f2 : Nat})}
  +d2 = {Nat.add(d, x) : Nat}
  after_feed(t, o, B.tick_of(B.later(clock), warm), s, f3, al, o1, gp, v, k, Nat.add(C.worked(p0, p), wb), p, h, Nat.add(base, x), Nat.add(sold, was), B.later(clock), a, p, turn, u, low2, n2, n3, left, wait, Nat.add(d, x), e, eo, L.count(List.reverse.go(&2, Nat, done, Nil{}), 0n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 2n), r, low1, n1, List.reverse.go(&2, Nat, done, Nil{}),
    G.fill.go(6n, P.parts(t, o, s, f3, al), B.tick_of(B.later(clock), warm), Some{1n}, Game.North{}, 4n, 1n, 0n, G.Fill{Nat.add(M.ones(b), l), 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}}),
    gear, S.pay_day(t, wm, warm, k, base, left, d, x, Nat.add(P.out(u), Nat.add(sold, was)), wb, p0, p, ice, (%Equal.sym(Nat, 0n, f0, z0) : S.Pay(t, wm, k, base, left, d, Nat.add(P.out(u), Nat.add(sold, was)), wb, p0, p, _); paid)), wound, idle_out(u, o1, v, eo, wait, f0, f2, z0, T.second({0n == f1 : Nat}, {0n == f2 : Nat}, z12), leaves),
    Fd.fills(t, o, B.tick_of(B.later(clock), warm), s, f3, al, o1, gp, v, k, Nat.add(C.worked(p0, p), wb), p, a, p, turn, u, low2, n2, n3, left, Nat.add(d, x), e, L.count(List.reverse.go(&2, Nat, done, Nil{}), 0n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 2n), h, r, low1, n1, List.reverse.go(&2, Nat, done, Nil{}), Nat.add(M.ones(b), l), L.count(List.reverse.go(&2, Nat, done, Nil{}), 1n), gear,
      U.five_again(done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, five),
      S.stock_day(b, k, g, h, x, l, a, left, d, P.len(r), e, hx, hg, owe, idle_stock(k, g, l, a, left, d, P.len(r), e, f0, f1, z0, T.first({0n == f1 : Nat}, {0n == f2 : Nat}, z12), st)), rid))
