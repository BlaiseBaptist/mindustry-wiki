import Base
import ./AnySupply.bend as Any
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidPodClock.bend as C
import ./FluidPodTick.bend as P
import ./FluidCraft.bend as Cr
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T

# All ticks of the print of FluidPodTick: what it sold, and for the cultivator in
# floats how long it worked.
# Written by explore/fluids/proof/pre.py from podany.src.

def sold(+w: +List<Any.Haul>, +m: G.Plant, +s: G.State) -> Nat:
  GL.gained(~(x => G.report(x)), w, m, s)

def toiled(+w: +List<Any.Haul>, +m: G.Plant, +s: G.State) -> Nat:
  GL.gained(~(x => GL.work(x)), w, m, s)

def Fit(+z: C.Pod, +p: U32, +ph: P.Ph, +left: Nat, +j: Nat) -> Data:
  M.Both(C.Wound(z, left, j, p), P.Fits(ph, j))


# ---- What is sold ----

# Every span ticks an item: with one on the belt and left ticks to the next.
def Sells(+z: C.Pod, +n: Nat, +ph: P.Ph, +left: Nat, +got: Nat) -> Data:
  T.Le(Nat.add(n, Nat.mul(C.span(z), P.kept(ph))), Nat.add(Nat.mul(C.span(z), got), Nat.add(left, C.span(z))))

def some_left(t: Bool, +z: C.Pod, +m: {C.by_tick(z) == False{} : Bool}, +e: {C.by_tick(z) == t : Bool}, +left: Nat, +p: U32, h: C.Left(t, z, left, p)) -> T.Le(1n, left):
  match t:
    case False{}:
      (a, b) = h
      a
    case True{}:
      Empty.absurd(T.Le(1n, left), A.true_false(Equal.trans(Bool, True{}, C.by_tick(z), False{}, Equal.sym(Bool, C.by_tick(z), True{}, e), m)))

def one_kept(ph: P.Ph, +s: Nat) -> T.Le(Nat.mul(s, P.kept(ph)), s):
  match ph:
    case P.On{i}:
      A.le_of_eq(Nat.mul(s, 1n), s, A.mul_one(s))
    case P.Off{nap}:
      (%Equal.sym(Nat, Nat.mul(s, 0n), 0n, A.mul_zero(s)) : T.Le(_, s); A.zero_le(s))
    case P.Asleep{}:
      (%Equal.sym(Nat, Nat.mul(s, 0n), 0n, A.mul_zero(s)) : T.Le(_, s); A.zero_le(s))

def end_sells(+z: C.Pod, +ph: P.Ph, +left: Nat) -> Sells(z, 0n, ph, left, 0n):
  +s = {C.span(z) : Nat}
  (%Equal.sym(Nat, Nat.mul(s, 0n), 0n, A.mul_zero(s)) : T.Le(Nat.mul(s, P.kept(ph)), Nat.add(_, Nat.add(left, s)))
    A.le_trans(Nat.mul(s, P.kept(ph)), s, Nat.add(left, s), one_kept(ph, s), A.le_add_l(left, s)))

def pred_up(l: Nat, h: T.Le(1n, l)) -> {1n+A.pred(l) == l : Nat}:
  match l:
    case 0n:
      Empty.absurd({1n+0n == 0n : Nat}, M.clash(h))
    case 1n+k:
      {==}

def more_sells(+z: C.Pod, +n: Nat, +ph: P.Ph, +left: Nat, +got: Nat, +one: T.Le(1n, left), +ih: Sells(z, n, P.next(ph), A.pred(left), got)) -> Sells(z, 1n+n, ph, left, Nat.add(P.sells(ph), got)):
  T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{5n}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{4n}}}}, T.Claim{T.V{1n}, T.Plus{T.V{8n}, T.V{5n}}}, T.Claim{T.Plus{T.V{8n}, T.V{6n}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{7n}}, T.V{3n}}], [n, Nat.mul(C.span(z), P.kept(ph)), Nat.mul(C.span(z), Nat.add(P.sells(ph), got)), left, C.span(z), Nat.mul(C.span(z), P.kept(P.next(ph))), Nat.mul(C.span(z), got), A.pred(left), Nat.mul(C.span(z), P.sells(ph))], (ih, (A.le_of_eq(Nat.mul(C.span(z), P.kept(ph)), Nat.add(Nat.mul(C.span(z), P.sells(ph)), Nat.mul(C.span(z), P.kept(P.next(ph)))), (%Equal.sym(Nat, P.kept(ph), Nat.add(P.sells(ph), P.kept(P.next(ph))), P.kept_next(ph)) : {Nat.mul(C.span(z), _) == Nat.add(Nat.mul(C.span(z), P.sells(ph)), Nat.mul(C.span(z), P.kept(P.next(ph)))) : Nat}; A.mul_add(C.span(z), P.sells(ph), P.kept(P.next(ph))))), (A.le_of_eq(Nat.add(Nat.mul(C.span(z), P.sells(ph)), Nat.mul(C.span(z), got)), Nat.mul(C.span(z), Nat.add(P.sells(ph), got)), Equal.sym(Nat, Nat.mul(C.span(z), Nat.add(P.sells(ph), got)), Nat.add(Nat.mul(C.span(z), P.sells(ph)), Nat.mul(C.span(z), got)), A.mul_add(C.span(z), P.sells(ph), got))), (A.le_of_eq(1n+A.pred(left), left, pred_up(left, one)), Unit{})))), {==})

def new_sells(+z: C.Pod, +n: Nat, +ph: P.Ph, +left: Nat, +got: Nat, +one: T.Le(1n, left), +none: {P.kept(ph) == 0n : Nat}, +ih: Sells(z, n, P.On{0n}, C.span(z), got)) -> Sells(z, 1n+n, ph, left, got):
  %Equal.sym(Nat, P.kept(ph), 0n, none) : T.Le(Nat.add(1n+n, Nat.mul(C.span(z), _)), Nat.add(Nat.mul(C.span(z), got), Nat.add(left, C.span(z))))
  %Equal.sym(Nat, Nat.mul(C.span(z), 0n), 0n, A.mul_zero(C.span(z))) : T.Le(Nat.add(1n+n, _), Nat.add(Nat.mul(C.span(z), got), Nat.add(left, C.span(z))))
  T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.Plus{T.V{1n}, T.Plus{T.V{3n}, T.V{3n}}}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.K{1n}, T.V{2n}}], [n, Nat.mul(C.span(z), got), left, C.span(z), Nat.mul(C.span(z), 1n)], (ih, (A.le_of_eq(C.span(z), Nat.mul(C.span(z), 1n), Equal.sym(Nat, Nat.mul(C.span(z), 1n), C.span(z), A.mul_one(C.span(z)))), (one, Unit{}))), {==})

def sell_day(b: Bool, +i: Any.Haul, +rest: +List<Any.Haul>, +z: C.Pod, +gauge: Nat, +m: {C.by_tick(z) == False{} : Bool}, +p: U32, +turn: Bool, +ph: P.Ph, +woke: Bool, +clock: Nat, +left: Nat, +j: Nat, +fit: Fit(z, p, ph, left, j),
  +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == b : Bool},
  go: @+p2:U32 -> @+turn2:Bool -> @+ph2:P.Ph -> @+woke2:Bool -> @+clock2:Nat -> @+left2:Nat -> @+j2:Nat -> @+fit2:Fit(z, p2, ph2, left2, j2) -> Sells(z, Any.ticks(rest), ph2, left2, sold(rest, P.plant(z, gauge), P.state(z, p2, turn2, ph2, woke2, clock2, True{}))))
    -> Sells(z, 1n+Any.ticks(rest), ph, left, sold(i <> rest, P.plant(z, gauge), P.state(z, p, turn, ph, woke, clock, True{}))):
  match b:
    case True{}:
      ((+low, (+calm, +lf)), +fits) = fit
      %Equal.sym(G.After, G.tick(P.plant(z, gauge), P.state(z, p, turn, ph, woke, clock, True{})), G.After{P.state(z, C.cut(C.stepped(z, p)), turn, P.next(ph), woke, B.later(clock), True{}), P.sells(ph)}, P.on_tick(z, gauge, p, turn, ph, woke, clock, j, fits, e)) : Sells(z, 1n+Any.ticks(rest), ph, left, Nat.add(G.report_of(_), GL.gained(~(x => G.report(x)), rest, P.plant(z, gauge), GL.live_state(G.after(P.plant(z, gauge), _)))))
      more_sells(z, Any.ticks(rest), ph, left, sold(rest, P.plant(z, gauge), P.state(z, C.cut(C.stepped(z, p)), turn, P.next(ph), woke, B.later(clock), True{})), some_left(C.by_tick(z), z, m, {==}, left, p, lf),
        go(C.cut(C.stepped(z, p)), turn, P.next(ph), woke, B.later(clock), A.pred(left), A.pred(j), (C.wound_on(z, left, j, p, (low, (calm, lf)), e), P.fits_next(ph, j, fits))))
    case False{}:
      ((+low, (+calm, +lf)), +fits) = fit
      +both = {C.wound_over(z, left, j, p, (low, (calm, lf)), e) : M.Both({j == 0n : Nat}, C.Wound(z, C.span(z), C.soon(), C.cut((C.stepped(z, p) - C.full(z) : U32))))}
      +zero = {M.fst({j == 0n : Nat}, C.Wound(z, C.span(z), C.soon(), C.cut((C.stepped(z, p) - C.full(z) : U32))), both) : {j == 0n : Nat}}
      +fresh = {M.snd({j == 0n : Nat}, C.Wound(z, C.span(z), C.soon(), C.cut((C.stepped(z, p) - C.full(z) : U32))), both) : C.Wound(z, C.span(z), C.soon(), C.cut((C.stepped(z, p) - C.full(z) : U32)))}
      +bare = {P.bare_of(ph, j, zero, fits) : P.Bare(ph)}
      %Equal.sym(G.After, G.tick(P.plant(z, gauge), P.state(z, p, turn, ph, woke, clock, True{})), G.After{P.state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, P.On{0n}, P.woken(ph, woke), B.later(clock), True{}), 0n}, P.over_tick(z, gauge, p, turn, ph, woke, clock, bare, e)) : Sells(z, 1n+Any.ticks(rest), ph, left, Nat.add(G.report_of(_), GL.gained(~(x => G.report(x)), rest, P.plant(z, gauge), GL.live_state(G.after(P.plant(z, gauge), _)))))
      new_sells(z, Any.ticks(rest), ph, left, sold(rest, P.plant(z, gauge), P.state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, P.On{0n}, P.woken(ph, woke), B.later(clock), True{})), some_left(C.by_tick(z), z, m, {==}, left, p, lf), P.kept_bare(ph, bare),
        go(C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, P.On{0n}, P.woken(ph, woke), B.later(clock), C.span(z), C.soon(), (fresh, ({==}, {==}))))

def sell_all(w: +List<Any.Haul>, +z: C.Pod, +gauge: Nat, +m: {C.by_tick(z) == False{} : Bool}, +p: U32, +turn: Bool, +ph: P.Ph, +woke: Bool, +clock: Nat, +left: Nat, +j: Nat, +fit: Fit(z, p, ph, left, j)) ->
    Sells(z, Any.ticks(w), ph, left, sold(w, P.plant(z, gauge), P.state(z, p, turn, ph, woke, clock, True{}))):
  match w:
    case Nil{}:
      end_sells(z, ph, left)
    case Con{+i, +rest}:
      sell_day(U32.is_lt(C.stepped(z, p), C.full(z)), i, rest, z, gauge, m, p, turn, ph, woke, clock, left, j, fit, {==},
        +p2 => +turn2 => +ph2 => +woke2 => +clock2 => +left2 => +j2 => +fit2 => sell_all(rest, z, gauge, m, p2, turn2, ph2, woke2, clock2, left2, j2, fit2))

# From the start: 2 spans and a tick behind at most.
def first_sum(+s: Nat, +n: Nat, +got: Nat, +ih: T.Le(Nat.add(n, Nat.mul(s, 0n)), Nat.add(Nat.mul(s, got), Nat.add(s, s)))) -> T.Le(1n+n, Nat.add(Nat.mul(s, got), 1n+Nat.add(s, s))):
  %Equal.sym(Nat, Nat.add(Nat.mul(s, got), 1n+Nat.add(s, s)), 1n+Nat.add(Nat.mul(s, got), Nat.add(s, s)), A.add_succ(Nat.mul(s, got), Nat.add(s, s))) : T.Le(1n+n, _)
  A.le_trans(n, Nat.add(n, Nat.mul(s, 0n)), Nat.add(Nat.mul(s, got), Nat.add(s, s)), A.le_add_r(n, Nat.mul(s, 0n)), ih)

def dawn(+z: C.Pod) -> G.State:
  P.state(z, 0, False{}, P.Off{0n}, False{}, 0n, False{})

def fit_start(+z: C.Pod) -> Fit(z, 0, P.Off{1n}, C.span(z), C.soon()):
  (C.wound_start(z), {==})

def sells_all(w: +List<Any.Haul>, +z: C.Pod, +gauge: Nat, +m: {C.by_tick(z) == False{} : Bool}) -> T.Le(Any.ticks(w), Nat.add(Nat.mul(C.span(z), sold(w, P.plant(z, gauge), dawn(z))), 1n+Nat.add(C.span(z), C.span(z)))):
  match w:
    case Nil{}:
      A.zero_le(Nat.add(Nat.mul(C.span(z), 0n), 1n+Nat.add(C.span(z), C.span(z))))
    case Con{+i, +rest}:
      %Equal.sym(G.After, G.tick(P.plant(z, gauge), dawn(z)), G.After{P.state(z, 0, False{}, P.Off{1n}, False{}, 1n, True{}), 0n}, P.first_tick(z, gauge)) : T.Le(1n+Any.ticks(rest), Nat.add(Nat.mul(C.span(z), Nat.add(G.report_of(_), GL.gained(~(x => G.report(x)), rest, P.plant(z, gauge), GL.live_state(G.after(P.plant(z, gauge), _))))), 1n+Nat.add(C.span(z), C.span(z))))
      first_sum(C.span(z), Any.ticks(rest), sold(rest, P.plant(z, gauge), P.state(z, 0, False{}, P.Off{1n}, False{}, 1n, True{})), sell_all(rest, z, gauge, m, 0, False{}, P.Off{1n}, False{}, 1n, C.span(z), C.soon(), fit_start(z)))

# ---- The work of the cultivator in floats ----

def full_step(+x: U32) -> {U32.is_eq(x, x) == True{} : Bool}:
  Cr.eq_same(x)

def pace_on(b: Bool, +p: U32, +e: {U32.is_lt(C.stepped(C.SporeF{}, p), C.full(C.SporeF{})) == b : Bool}) -> {GL.paced(5368709, 536870912, p) == C.cut(M.pick(b, C.stepped(C.SporeF{}, p), (C.stepped(C.SporeF{}, p) - C.full(C.SporeF{}) : U32))) : U32}:
  %e : {GL.paced(5368709, 536870912, p) == C.cut(M.pick(_, C.stepped(C.SporeF{}, p), (C.stepped(C.SporeF{}, p) - C.full(C.SporeF{}) : U32))) : U32}
  {==}

def same_work(+p: U32, +x: U32, +e: {GL.paced(5368709, 536870912, p) == x : U32}) -> {Nat.add(M.ones(True{} && U32.is_eq(x, GL.paced(5368709, 536870912, p))), 0n) == 1n : Nat}:
  %Equal.sym(U32, GL.paced(5368709, 536870912, p), x, e) : {Nat.add(M.ones(True{} && U32.is_eq(x, _)), 0n) == 1n : Nat}
  %Equal.sym(Bool, U32.is_eq(x, x), True{}, full_step(x)) : {Nat.add(M.ones(True{} && _), 0n) == 1n : Nat}
  {==}

def turns_in(ph: P.Ph, +z: C.Pod, +p: U32, +turn: Bool) -> {GL.turns(P.cells(z, p, turn, ph)) == [GL.Turn{P.maker(z), p}] : +List<GL.Turn>}:
  match ph:
    case P.On{i}:
      {==}
    case P.Off{nap}:
      {==}
    case P.Asleep{}:
      {==}

def work_of(+p: U32, +turn: Bool, +ph: P.Ph, +woke: Bool, +clock: Nat, +x: U32, +turn2: Bool, +ph2: P.Ph, +woke2: Bool, +clock2: Nat, +e: {GL.paced(5368709, 536870912, p) == x : U32}) ->
    {GL.between(P.state(C.SporeF{}, p, turn, ph, woke, clock, True{}), P.state(C.SporeF{}, x, turn2, ph2, woke2, clock2, True{}), 18n) == 1n : Nat}:
  %Equal.sym(+List<GL.Turn>, GL.turns(P.cells(C.SporeF{}, p, turn, ph)), [GL.Turn{P.maker(C.SporeF{}), p}], turns_in(ph, C.SporeF{}, p, turn)) : {GL.worked(_, GL.turns(P.cells(C.SporeF{}, x, turn2, ph2)), 18n) == 1n : Nat}
  %Equal.sym(+List<GL.Turn>, GL.turns(P.cells(C.SporeF{}, x, turn2, ph2)), [GL.Turn{P.maker(C.SporeF{}), x}], turns_in(ph2, C.SporeF{}, x, turn2)) : {GL.worked([GL.Turn{P.maker(C.SporeF{}), p}], _, 18n) == 1n : Nat}
  same_work(p, x, e)

# How much is left says nothing there.
def loose(+p: U32, +left: Nat, +j: Nat, h: C.Wound(C.SporeF{}, left, j, p)) -> C.Wound(C.SporeF{}, 1n, j, p):
  h

def toil_day(b: Bool, +i: Any.Haul, +rest: +List<Any.Haul>, +p: U32, +turn: Bool, +ph: P.Ph, +woke: Bool, +clock: Nat, +j: Nat, +fit: Fit(C.SporeF{}, p, ph, 1n, j), +e: {U32.is_lt(C.stepped(C.SporeF{}, p), C.full(C.SporeF{})) == b : Bool},
  go: @+p2:U32 -> @+turn2:Bool -> @+ph2:P.Ph -> @+woke2:Bool -> @+clock2:Nat -> @+j2:Nat -> @+fit2:Fit(C.SporeF{}, p2, ph2, 1n, j2) -> T.Le(Any.ticks(rest), toiled(rest, P.plant(C.SporeF{}, 18n), P.state(C.SporeF{}, p2, turn2, ph2, woke2, clock2, True{}))))
    -> T.Le(1n+Any.ticks(rest), toiled(i <> rest, P.plant(C.SporeF{}, 18n), P.state(C.SporeF{}, p, turn, ph, woke, clock, True{}))):
  match b:
    case True{}:
      ((+low, (+calm, +lf)), +fits) = fit
      %Equal.sym(G.After, G.tick(P.plant(C.SporeF{}, 18n), P.state(C.SporeF{}, p, turn, ph, woke, clock, True{})), G.After{P.state(C.SporeF{}, C.cut(C.stepped(C.SporeF{}, p)), turn, P.next(ph), woke, B.later(clock), True{}), P.sells(ph)}, P.on_tick(C.SporeF{}, 18n, p, turn, ph, woke, clock, j, fits, e)) : T.Le(1n+Any.ticks(rest), Nat.add(GL.between(P.state(C.SporeF{}, p, turn, ph, woke, clock, True{}), GL.live_state(G.after(P.plant(C.SporeF{}, 18n), _)), 18n), GL.gained(~(x => GL.work(x)), rest, P.plant(C.SporeF{}, 18n), GL.live_state(G.after(P.plant(C.SporeF{}, 18n), _)))))
      %Equal.sym(Nat, GL.between(P.state(C.SporeF{}, p, turn, ph, woke, clock, True{}), P.state(C.SporeF{}, C.cut(C.stepped(C.SporeF{}, p)), turn, P.next(ph), woke, B.later(clock), True{}), 18n), 1n, work_of(p, turn, ph, woke, clock, C.cut(C.stepped(C.SporeF{}, p)), turn, P.next(ph), woke, B.later(clock), pace_on(True{}, p, e))) : T.Le(1n+Any.ticks(rest), Nat.add(_, toiled(rest, P.plant(C.SporeF{}, 18n), P.state(C.SporeF{}, C.cut(C.stepped(C.SporeF{}, p)), turn, P.next(ph), woke, B.later(clock), True{}))))
      go(C.cut(C.stepped(C.SporeF{}, p)), turn, P.next(ph), woke, B.later(clock), A.pred(j), (loose(C.cut(C.stepped(C.SporeF{}, p)), 0n, A.pred(j), C.wound_on(C.SporeF{}, 1n, j, p, (low, (calm, lf)), e)), P.fits_next(ph, j, fits)))
    case False{}:
      ((+low, (+calm, +lf)), +fits) = fit
      +both = {C.wound_over(C.SporeF{}, 1n, j, p, (low, (calm, lf)), e) : M.Both({j == 0n : Nat}, C.Wound(C.SporeF{}, C.span(C.SporeF{}), C.soon(), C.cut((C.stepped(C.SporeF{}, p) - C.full(C.SporeF{}) : U32))))}
      +zero = {M.fst({j == 0n : Nat}, C.Wound(C.SporeF{}, C.span(C.SporeF{}), C.soon(), C.cut((C.stepped(C.SporeF{}, p) - C.full(C.SporeF{}) : U32))), both) : {j == 0n : Nat}}
      +fresh = {M.snd({j == 0n : Nat}, C.Wound(C.SporeF{}, C.span(C.SporeF{}), C.soon(), C.cut((C.stepped(C.SporeF{}, p) - C.full(C.SporeF{}) : U32))), both) : C.Wound(C.SporeF{}, C.span(C.SporeF{}), C.soon(), C.cut((C.stepped(C.SporeF{}, p) - C.full(C.SporeF{}) : U32)))}
      %Equal.sym(G.After, G.tick(P.plant(C.SporeF{}, 18n), P.state(C.SporeF{}, p, turn, ph, woke, clock, True{})), G.After{P.state(C.SporeF{}, C.cut((C.stepped(C.SporeF{}, p) - C.full(C.SporeF{}) : U32)), True{}, P.On{0n}, P.woken(ph, woke), B.later(clock), True{}), 0n}, P.over_tick(C.SporeF{}, 18n, p, turn, ph, woke, clock, P.bare_of(ph, j, zero, fits), e)) : T.Le(1n+Any.ticks(rest), Nat.add(GL.between(P.state(C.SporeF{}, p, turn, ph, woke, clock, True{}), GL.live_state(G.after(P.plant(C.SporeF{}, 18n), _)), 18n), GL.gained(~(x => GL.work(x)), rest, P.plant(C.SporeF{}, 18n), GL.live_state(G.after(P.plant(C.SporeF{}, 18n), _)))))
      %Equal.sym(Nat, GL.between(P.state(C.SporeF{}, p, turn, ph, woke, clock, True{}), P.state(C.SporeF{}, C.cut((C.stepped(C.SporeF{}, p) - C.full(C.SporeF{}) : U32)), True{}, P.On{0n}, P.woken(ph, woke), B.later(clock), True{}), 18n), 1n, work_of(p, turn, ph, woke, clock, C.cut((C.stepped(C.SporeF{}, p) - C.full(C.SporeF{}) : U32)), True{}, P.On{0n}, P.woken(ph, woke), B.later(clock), pace_on(False{}, p, e))) : T.Le(1n+Any.ticks(rest), Nat.add(_, toiled(rest, P.plant(C.SporeF{}, 18n), P.state(C.SporeF{}, C.cut((C.stepped(C.SporeF{}, p) - C.full(C.SporeF{}) : U32)), True{}, P.On{0n}, P.woken(ph, woke), B.later(clock), True{}))))
      go(C.cut((C.stepped(C.SporeF{}, p) - C.full(C.SporeF{}) : U32)), True{}, P.On{0n}, P.woken(ph, woke), B.later(clock), C.soon(), (loose(C.cut((C.stepped(C.SporeF{}, p) - C.full(C.SporeF{}) : U32)), 100n, C.soon(), fresh), ({==}, {==})))

def toil_all(w: +List<Any.Haul>, +p: U32, +turn: Bool, +ph: P.Ph, +woke: Bool, +clock: Nat, +j: Nat, +fit: Fit(C.SporeF{}, p, ph, 1n, j)) -> T.Le(Any.ticks(w), toiled(w, P.plant(C.SporeF{}, 18n), P.state(C.SporeF{}, p, turn, ph, woke, clock, True{}))):
  match w:
    case Nil{}:
      {==}
    case Con{+i, +rest}:
      toil_day(U32.is_lt(C.stepped(C.SporeF{}, p), C.full(C.SporeF{})), i, rest, p, turn, ph, woke, clock, j, fit, {==},
        +p2 => +turn2 => +ph2 => +woke2 => +clock2 => +j2 => +fit2 => toil_all(rest, p2, turn2, ph2, woke2, clock2, j2, fit2))

# It works in every tick but the first.
def toils_all(w: +List<Any.Haul>) -> T.Le(Any.ticks(w), 1n+toiled(w, P.plant(C.SporeF{}, 18n), dawn(C.SporeF{}))):
  match w:
    case Nil{}:
      {==}
    case Con{+i, +rest}:
      toil_all(rest, 0, False{}, P.Off{1n}, False{}, 1n, C.soon(), fit_start(C.SporeF{}))
