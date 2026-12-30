# A print with an unloader that lets coal and sand pass between a smelter that has nothing else
# and an outlet can't serve a request that needs all its smelters.
import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Cycle.bend as Cy
import ./Flow.bend as Fl
import ./Handover.bend as H
import ../Inventory.bend as I
import ./Law.bend as L
import ./LeakAges.bend as G
import ./LeakDay.bend as D
import ./LeakSetup.bend as X
import ./LeakStart.bend as St
import ./LeakStop.bend as Sp
import ./Machine.bend as M
import ./Rate.bend as Rate
import ./Service.bend as Service
import ./SharedSize.bend as S
import ./Supply.bend as Supply
import ./Timing.bend as T
import ./Yield.bend as Y
import ./LeakQuiet.bend as U

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# Either way: a fault ends the run, and without one at most z silicon come per 40 ticks.
def rate_go(b: Bool, +z: Nat, +x: B.Live, +r: Rate.Rate, +n: Nat, +c: Nat, +want: Yes(Nat.is_lt(0n, Rate.num(r))), +start: T.Le(Y.held(U.sil(), x), 0n),
  all: @t:Nat -> I.covers(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(Nat.mul(Rate.den(r), n), Cy.made(~B.Live, ~B.step, ~B.silicon, t, x)), c)), h: G.Ages1(b, 1n+Nat.mul(c, 40n), z, x)) -> Yes(H.ample(r, n, z)):
  match b:
    case True{}:
      (+j, e) = h
      Empty.absurd(Yes(H.ample(r, n, z)), Sp.fault_stops(x, r, n, j, want, e, (c, all)))
    case False{}:
      +s = {1n+Nat.mul(c, 40n) : Nat}
      +m = {Y.made_s(s, x) : Nat}
      +dn = {Nat.mul(Rate.den(r), n) : Nat}
      Supply.slope(Nat.mul(Rate.num(r), 40n), Nat.mul(dn, z), Nat.mul(c, 40n), s, A.le_refl(s),
        Y.keeps_up(Rate.num(r), dn, m, c, s, z, 40n, A.le_of_covers(Nat.mul(Rate.num(r), s), Nat.add(Nat.mul(dn, m), c), all(s)),
          T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.V{2n}, T.K{0n}}], [Nat.mul(m, 40n), Nat.mul(s, z), Y.held(U.sil(), x)], (h, (start, Unit{})), {==})))

def rate_in(+z: Nat, +x: B.Live, +r: Rate.Rate, +n: Nat, +c: Nat, +want: Yes(Nat.is_lt(0n, Rate.num(r))), +start: T.Le(Y.held(U.sil(), x), 0n),
  all: @t:Nat -> I.covers(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(Nat.mul(Rate.den(r), n), Cy.made(~B.Live, ~B.step, ~B.silicon, t, x)), c)), h: G.Ages(1n+Nat.mul(c, 40n), z, x)) -> Yes(H.ample(r, n, z)):
  (b, k) = h
  rate_go(b, z, x, r, n, c, want, start, all, k)

# A print that starts so and delivers r has z smelters to spare for it.
def rate_leak(+z: Nat, +p: Nat, +s: X.Spots, +x: B.Live, +r: Rate.Rate, +n: Nat, +want: Yes(Nat.is_lt(0n, Rate.num(r))), +start: T.Le(Y.held(U.sil(), x), 0n), +g: Y.Good(M.Nominal{}, p, x), h: D.Rest(0n, z, p, s, x),
  claim: Cy.sustained(~B.Live, ~B.step, ~B.silicon, Rate.num(r), Nat.mul(Rate.den(r), n), x)) -> Yes(H.ample(r, n, z)):
  (+c, all) = claim
  rate_in(z, x, r, n, c, want, start, all, G.ages(1n+Nat.mul(c, 40n), 0n, z, p, s, x, g, h))

def wants_tick(q: Rate.Request, h: Y.Wants(q)) -> Yes(Nat.is_lt(0n, Rate.num(Rate.per_tick(T.wanted_of(q))))):
  match q:
    case Rate.Request{w, c, s}:
      H.wanted_tick(w, h)

def silicon_of(q: Rate.Request, +x: B.Live, +n: Nat, h: L.serves(x, q, n)) -> L.delivers(x, q, n):
  match q:
    case Rate.Request{w, c, s}:
      (a, b) = h
      a

def own_silicon(+q: Rate.Request, +d: B.Design, +n: Nat, +l: B.Luck, h: L.serves(B.init(B.Job{d, M.Nominal{}, l}), q, n) & L.busy(B.init(B.Job{d, M.Float{}, l}), q, n)) -> L.delivers(B.init(B.Job{d, M.Nominal{}, l}), q, n):
  (a, b) = h
  silicon_of(q, B.init(B.Job{d, M.Nominal{}, l}), n, a)

def same_number(d: B.Design) -> {X.smelters_in(d) == S.smelters_of(d) : Nat}:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, os, grid}:
      {==}

def first_good(+d: B.Design, +q: Rate.Request, +l: B.Luck, legal: Yes(B.legal(d, q))) -> Y.Good(M.Nominal{}, Y.ovens(Y.parts_in(St.plant_in(B.init(B.Job{d, M.Nominal{}, l})))), B.init(B.Job{d, M.Nominal{}, l})):
  Y.start_good(B.site(d), M.Nominal{}, l, Bool.not(B.placed(d)) || B.dock_short(B.site(d), l), Y.site_clean(d, Y.legal_clean(d, q, legal)))

def leak_ample(+q: Rate.Request, +d: B.Design, +n: Nat, +l: B.Luck, +s: X.Spots, set: X.Setup(d, l, s), +want: Y.Wants(q), legal: Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), del: L.delivers(B.init(B.Job{d, M.Nominal{}, l}), q, n)) -> Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, A.pred(X.smelters_in(d)))):
  +x = {B.init(B.Job{d, M.Nominal{}, l}) : B.Live}
  +p = {Y.ovens(Y.parts_in(St.plant_in(x))) : Nat}
  +g = {first_good(d, M.split(q, Nat.sub(n, 1n)), l, legal) : Y.Good(M.Nominal{}, p, x)}
  rate_leak(A.pred(X.smelters_in(d)), p, s, x, Rate.per_tick(T.wanted_of(q)), n, wants_tick(q, want),
    Y.start_none(B.site(d), M.Nominal{}, Y.OfSilicon{}, l, Bool.not(B.placed(d)) || B.dock_short(B.site(d), l), {==}), g,
    St.begun(A.pred(X.smelters_in(d)), s, x, St.geared_in(x, p, g), set),
    Service.one_delivers(~B.Live, ~B.step, ~B.silicon, Rate.per_tick(T.wanted_of(q)), x, n, del))

def more_than(j: Nat, h: Yes(Nat.is_le(1n+j, j))) -> Empty:
  match j:
    case 0n:
      A.false_true(h)
    case 1n+i:
      more_than(i, h)

def leak_end(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), am: Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, A.pred(X.smelters_in(d))))) -> Empty:
  more_than(A.pred(S.smelters_of(d)), Fl.makers_need(q, n, A.pred(S.smelters_of(d)), A.pred(S.smelters_of(d)), want, pn, al,
    (%same_number(d) : Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, A.pred(_)))
      am)))

# The run's half of Tight.NoTight. With a neighbour order l and places s that meet Setup,
# a print that needs all its smelters doesn't work.
def leak_run(+q: Rate.Request, +d: B.Design, +n: Nat, +l: B.Luck, +s: X.Spots, set: X.Setup(d, l, s), +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), w: L.works(q, d, n)) -> Empty:
  (ok, more) = w
  (own, any) = more
  leak_end(q, d, n, want, pn, al, leak_ample(q, d, n, l, s, set, want,
    M.left(B.legal(d, M.split(q, Nat.sub(n, 1n))), L.enough(L.inlets(d), M.Coal{}, L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{})) && L.enough(L.inlets(d), M.Sand{}, L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{})), ok),
    own_silicon(q, d, n, l, own(l))))
