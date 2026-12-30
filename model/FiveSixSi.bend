import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FiveMoves.bend as Fm
import ./FivePull.bend as Pu
import ./FiveSix.bend as S
import ./FiveSixGo.bend as G
import ./FiveState.bend as F
import ./FourUp.bend as U
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as V
import ./Stock.bend as St
import ./Timing.bend as T

# What one step of the unloader 6 of the print with five smelters does with
# silicon: one item goes from R or H through the sorter j onto the belt below it.

type From is Data:
  R{}
  H{}

def side(f: From) -> F.Who:
  match f:
    case R{}:
      F.R{}
    case H{}:
      F.H{}

def nth(f: From) -> Nat:
  match f:
    case R{}:
      3n
    case H{}:
      5n

def made(f: From, +z: F.Z) -> Nat:
  F.p_made(F.pot(side(f), z))

# One silicon less in it.
def sold(+p: F.Pot) -> F.Pot:
  F.Pot{F.p_coal(p), F.p_sand(p), Nat.sub(F.p_made(p), 1n), F.p_prog(p), F.p_turn(p), F.p_left(p), F.p_seen(p), F.p_did(p), F.p_from(p)}

def taken(f: From, +z: F.Z) -> F.Z:
  match f:
    case R{}:
      F.set_pot(F.R{}, sold(F.pot(F.R{}, z)), z)
    case H{}:
      F.set_pot(F.H{}, sold(F.pot(F.H{}, z)), z)

# The belt below j with the item on it.
def laid(+z: F.Z, +next: M.Load, +g: Fm.Trio) -> F.Z:
  F.set_lane(F.Jay{}, Fm.fuller(Fm.X{}, F.z_j(z), next), Fm.flip(g, z))

def Sells(+b: F.Beat, +z: F.Z, +rest: +List<Nat>, +now: U32, +full: U32, +out: B.Moved) -> Type:
  &f:From -> &q:S.Order -> &qa:Nat -> &qr:Nat -> &qh:Nat -> &next:M.Load -> &g:Fm.Trio -> ({Nat.is_eq(made(f, z), 0n) == False{} : Bool} & (Fm.Pushed(Fm.X{}, F.z_j(z), next) &
    {out == B.Moved{B.Lift{(now - full : U32), M.Silicon{}, S.trio(q, qa, qr, qh)}, F.work_at(b, taken(f, laid(z, next, g)), M.wake(Fm.wakes(F.z_j(z)), 15n, rest))} : B.Moved}))

def is_there(m: Maybe<&2, B.Work>) -> Data:
  match m:
    case Some{w}:
      Unit
    case None{}:
      Empty

def or_work(+w: B.Work, m: Maybe<&2, B.Work>) -> B.Work:
  match m:
    case Some{v}:
      v
    case None{}:
      w

def some_eq(+w: B.Work, +v: B.Work, e: {Some{w} == Some{v} : Maybe<&2, B.Work>}) -> {v == w : B.Work}:
  Equal.sym(B.Work, w, v, Equal.cong(Maybe<&2, B.Work>, B.Work, x => or_work(w, x), Some{w}, Some{v}, e))

def none_some(+w: B.Work, e: {Some{w} == None{} : Maybe<&2, B.Work>}) -> Empty:
  (%e : is_there(_)
    Unit{})

def same_work(+b: F.Beat, +z: F.Z, +rest: +List<Nat>, +v: B.Work, +w: B.Work, e: {Some{w} == Some{v} : Maybe<&2, B.Work>}, d: Fm.SiliconIn(Fm.X{}, b, z, rest, v)) -> Fm.SiliconIn(Fm.X{}, b, z, rest, w):
  %some_eq(w, v, e) : Fm.SiliconIn(Fm.X{}, b, z, rest, _)
  d

def on_belt(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, g: V.Given(P.parts(t, l), k, M.Silicon{}, V.outs(3n, P.parts(t, l), Some{1n}, B.part_at(P.parts(t, l), Some{1n}), Game.West{}, B.plain(2n), M.Silicon{}), F.work_at(b, z, rest), Some{Pu.handed(P.parts(t, l), k, 2n, M.Silicon{}, F.work_at(b, z, rest), 1n, Game.West{})})) ->
    Fm.SiliconIn(Fm.X{}, b, z, rest, Pu.handed(P.parts(t, l), k, 2n, M.Silicon{}, F.work_at(b, z, rest), 1n, Game.West{})):
  match g:
    case Inl{(e, n)}:
      Empty.absurd(Fm.SiliconIn(Fm.X{}, b, z, rest, Pu.handed(P.parts(t, l), k, 2n, M.Silicon{}, F.work_at(b, z, rest), 1n, Game.West{})), none_some(Pu.handed(P.parts(t, l), k, 2n, M.Silicon{}, F.work_at(b, z, rest), 1n, Game.West{}), e))
    case Inr{y}:
      (+v, y1) = y
      (e, d) = y1
      same_work(b, z, rest, v, Pu.handed(P.parts(t, l), k, 2n, M.Silicon{}, F.work_at(b, z, rest), 1n, Game.West{}), e, Fm.silicon_lands(Fm.X{}, t, l, b, z, rest, k, B.Way{1n, Game.West{}}, v, Fm.in_ways(l, 2n, P.base_six(), B.Way{1n, Game.West{}}, Inl{{==}}), d))

def pushes(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, M.Silicon{}, S.pa(ua))))) -> Fm.SiliconIn(Fm.X{}, b, z, rest, Pu.handed(P.parts(t, l), k, 2n, M.Silicon{}, F.work_at(b, z, rest), 1n, Game.West{})):
  on_belt(t, l, b, k, z, rest, (%{tk : {B.accepts(3n, P.parts(t, l), F.cells(b, z), Some{1n}, B.part_at(P.parts(t, l), Some{1n}), B.cell_at(F.cells(b, z), Some{1n}), Game.West{}, B.plain(2n), M.Silicon{}) == True{} : Bool}} : V.Given(P.parts(t, l), k, M.Silicon{}, V.outs(3n, P.parts(t, l), Some{1n}, B.part_at(P.parts(t, l), Some{1n}), Game.West{}, B.plain(2n), M.Silicon{}), F.work_at(b, z, rest), B.sent(_, P.parts(t, l), k, Some{1n}, Game.West{}, B.plain(2n), M.Silicon{}, F.work_at(b, z, rest)))
    V.give_is(P.parts(t, l), k, Some{1n}, Game.West{}, B.plain(2n), M.Silicon{}, F.work_at(b, z, rest), F.valves(t, l, b, z))))

law six_silicon:
  for +g: S.Order
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +k: B.Tick
  for +z: F.Z
  for +rest: +List<Nat>
  for +ua: Nat
  for +ur: Nat
  for +uh: Nat
  for +now: U32
  for +full: U32
  for +out: B.Moved
  for x: Pu.Pulled(S.trio(g, ua, ur, uh), P.parts(t, l), k, 2n, M.Silicon{}, F.work_at(b, z, rest), now, full, out)
  Sells(b, z, rest, now, full, out)

def not_true(b: Bool, +e: M.Yes(Bool.not(b))) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(e))
    case False{}:
      {==}

def gone_r(+g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, M.Silicon{}, S.pr(ur)))), +oe: {out == U.gone(3n, M.Silicon{}, now, full, qs, Pu.handed(P.parts(t, l), k, 2n, M.Silicon{}, F.work_at(b, z, rest), 1n, Game.West{})) : B.Moved},
  a: S.After(Some{3n}, Some{1n}, ua, ur, uh, qs), i: Fm.SiliconIn(Fm.X{}, b, z, rest, Pu.handed(P.parts(t, l), k, 2n, M.Silicon{}, F.work_at(b, z, rest), 1n, Game.West{}))) -> Sells(b, z, rest, now, full, out):
  (+q, +ae) = a
  (+next, i1) = i
  (+gg, i2) = i1
  (pu, e) = i2
  +e1 = {e : {Pu.handed(P.parts(t, l), k, 2n, M.Silicon{}, F.work_at(b, z, rest), 1n, Game.West{}) == F.work_at(b, laid(z, next, gg), M.wake(Fm.wakes(F.z_j(z)), 15n, rest)) : B.Work}}
  (R{}, (q, (B.below(S.trio(q, 0n, 0n, 1n+uh), 0n), (B.below(S.trio(q, 0n, 0n, 1n+uh), 0n), (B.below(S.trio(q, 0n, 0n, 1n+uh), 1n+uh), (next, (gg, (not_true(Nat.is_eq(made(R{}, z), 0n), gv), (pu,
    (%ae : {out == B.Moved{B.Lift{(now - full : U32), M.Silicon{}, _}, F.work_at(b, taken(R{}, laid(z, next, gg)), M.wake(Fm.wakes(F.z_j(z)), 15n, rest))} : B.Moved}
      (%e1 : {out == U.gone(3n, M.Silicon{}, now, full, qs, _) : B.Moved}
        oe)))))))))))

def gone_h(+g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, M.Silicon{}, S.ph(uh)))), +oe: {out == U.gone(5n, M.Silicon{}, now, full, qs, Pu.handed(P.parts(t, l), k, 2n, M.Silicon{}, F.work_at(b, z, rest), 1n, Game.West{})) : B.Moved},
  a: S.After(Some{5n}, Some{1n}, ua, ur, uh, qs), i: Fm.SiliconIn(Fm.X{}, b, z, rest, Pu.handed(P.parts(t, l), k, 2n, M.Silicon{}, F.work_at(b, z, rest), 1n, Game.West{}))) -> Sells(b, z, rest, now, full, out):
  (+q, +ae) = a
  (+next, i1) = i
  (+gg, i2) = i1
  (pu, e) = i2
  +e1 = {e : {Pu.handed(P.parts(t, l), k, 2n, M.Silicon{}, F.work_at(b, z, rest), 1n, Game.West{}) == F.work_at(b, laid(z, next, gg), M.wake(Fm.wakes(F.z_j(z)), 15n, rest)) : B.Work}}
  (H{}, (q, (B.below(S.trio(q, 0n, 1n+ur, 0n), 0n), (B.below(S.trio(q, 0n, 1n+ur, 0n), 1n+ur), (B.below(S.trio(q, 0n, 1n+ur, 0n), 0n), (next, (gg, (not_true(Nat.is_eq(made(H{}, z), 0n), gv), (pu,
    (%ae : {out == B.Moved{B.Lift{(now - full : U32), M.Silicon{}, _}, F.work_at(b, taken(H{}, laid(z, next, gg)), M.wake(Fm.wakes(F.z_j(z)), 15n, rest))} : B.Moved}
      (%e1 : {out == U.gone(5n, M.Silicon{}, now, full, qs, _) : B.Moved}
        oe)))))))))))

def case_r(+g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, M.Silicon{}, S.pa(ua)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, M.Silicon{}, S.pr(ur)))), how: ({qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, M.Silicon{}, None{}, None{}) : +List<B.Partner>} & U.Kept(S.pa(ua), S.pr(ur), P.parts(t, l), 2n, M.Silicon{}, F.work_at(b, z, rest), now, full, qs, out)) |
    ({qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, M.Silicon{}, Some{U.partner_to(S.pr(ur))}, Some{U.partner_to(S.pa(ua))}) : +List<B.Partner>} & (Pu.Moving(S.pa(ua), S.pr(ur), P.parts(t, l), F.cells(b, z), 2n, M.Silicon{}) & Pu.Went(S.pa(ua), S.pr(ur), P.parts(t, l), k, 2n, M.Silicon{}, F.work_at(b, z, rest), now, full, qs, out)))) -> Sells(b, z, rest, now, full, out):
  match how:
    case Inl{(e, (ev, (tq, oe)))}:
      Empty.absurd(Sells(b, z, rest, now, full, out), A.false_true(tq))
    case Inr{(+qe, (c, oe))}:
      gone_r(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, gv, oe, (%Equal.sym(+List<B.Partner>, qs, U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, M.Silicon{}, Some{3n}, Some{1n}), qe) : S.After(Some{3n}, Some{1n}, ua, ur, uh, _)
        S.after_is(g, t, l, F.cells(b, z), M.Silicon{}, Some{3n}, Some{1n}, ua, ur, uh)), pushes(t, l, b, k, z, rest, ua, tk))

def case_h(+g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, M.Silicon{}, S.pa(ua)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, M.Silicon{}, S.ph(uh)))), how: ({qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, M.Silicon{}, None{}, None{}) : +List<B.Partner>} & U.Kept(S.pa(ua), S.ph(uh), P.parts(t, l), 2n, M.Silicon{}, F.work_at(b, z, rest), now, full, qs, out)) |
    ({qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, M.Silicon{}, Some{U.partner_to(S.ph(uh))}, Some{U.partner_to(S.pa(ua))}) : +List<B.Partner>} & (Pu.Moving(S.pa(ua), S.ph(uh), P.parts(t, l), F.cells(b, z), 2n, M.Silicon{}) & Pu.Went(S.pa(ua), S.ph(uh), P.parts(t, l), k, 2n, M.Silicon{}, F.work_at(b, z, rest), now, full, qs, out)))) -> Sells(b, z, rest, now, full, out):
  match how:
    case Inl{(e, (ev, (tq, oe)))}:
      Empty.absurd(Sells(b, z, rest, now, full, out), A.false_true(tq))
    case Inr{(+qe, (c, oe))}:
      gone_h(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, gv, oe, (%Equal.sym(+List<B.Partner>, qs, U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, M.Silicon{}, Some{5n}, Some{1n}), qe) : S.After(Some{5n}, Some{1n}, ua, ur, uh, _)
        S.after_is(g, t, l, F.cells(b, z), M.Silicon{}, Some{5n}, Some{1n}, ua, ur, uh)), pushes(t, l, b, k, z, rest, ua, tk))

def Step(+g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +p: B.Partner, +q: B.Partner) -> Type:
  ((M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 2n, M.Silicon{}, p))) & M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 2n, M.Silicon{}, q)))) & (({qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, M.Silicon{}, None{}, None{}) : +List<B.Partner>} & U.Kept(p, q, P.parts(t, l), 2n, M.Silicon{}, F.work_at(b, z, rest), now, full, qs, out)) |
    ({qs == U.after(S.trio(g, ua, ur, uh), P.parts(t, l), F.cells(b, z), 2n, M.Silicon{}, Some{U.partner_to(q)}, Some{U.partner_to(p)}) : +List<B.Partner>} & (Pu.Moving(p, q, P.parts(t, l), F.cells(b, z), 2n, M.Silicon{}) & Pu.Went(p, q, P.parts(t, l), k, 2n, M.Silicon{}, F.work_at(b, z, rest), now, full, qs, out)))))

def no_a(+g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, x: Step(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.pa(ua), S.pa(ua))) -> Empty:
  (x1, how) = x
  (tk, gv) = x1
  A.false_true(gv)

def no_tr(+g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +q: B.Partner, x: Step(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.pr(ur), q)) -> Empty:
  (x1, how) = x
  (tk, gv) = x1
  A.false_true(tk)

def open_r(+g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, x: Step(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.pa(ua), S.pr(ur))) -> Sells(b, z, rest, now, full, out):
  (x1, how) = x
  (tk, gv) = x1
  case_r(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, tk, gv, how)

def no_th(+g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +q: B.Partner, x: Step(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.ph(uh), q)) -> Empty:
  (x1, how) = x
  (tk, gv) = x1
  A.false_true(tk)

def open_h(+g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, x: Step(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.pa(ua), S.ph(uh))) -> Sells(b, z, rest, now, full, out):
  (x1, how) = x
  (tk, gv) = x1
  case_h(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, tk, gv, how)

def giver(+g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +q: B.Partner, w: G.Who3(ua, ur, uh, q), x: Step(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.pa(ua), q)) -> Sells(b, z, rest, now, full, out):
  match w:
    case Inl{+e}:
      Empty.absurd(Sells(b, z, rest, now, full, out), no_a(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, (%e : Step(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.pa(ua), _)
        x)))
    case Inr{Inl{+e}}:
      open_r(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, (%e : Step(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.pa(ua), _)
        x))
    case Inr{Inr{+e}}:
      open_h(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, (%e : Step(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, S.pa(ua), _)
        x))

def taker(+g: S.Order, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +p: B.Partner, +q: B.Partner, v: G.Who3(ua, ur, uh, p), w: G.Who3(ua, ur, uh, q), x: Step(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, p, q)) -> Sells(b, z, rest, now, full, out):
  match v:
    case Inl{+e}:
      giver(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, q, w, (%e : Step(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, _, q)
        x))
    case Inr{Inl{+e}}:
      Empty.absurd(Sells(b, z, rest, now, full, out), no_tr(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, q, (%e : Step(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, _, q)
        x)))
    case Inr{Inr{+e}}:
      Empty.absurd(Sells(b, z, rest, now, full, out), no_th(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, q, (%e : Step(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, _, q)
        x)))

def six_silicon(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, x):
  (+p, x1) = x
  (+q, x2) = x1
  (+qs, x3) = x2
  (of, x4) = x3
  (op, oq) = of
  (ta, x5) = x4
  (fo, how) = x5
  taker(g, t, l, b, k, z, rest, ua, ur, uh, now, full, out, qs, p, q, G.who3(g, ua, ur, uh, p, op), G.who3(g, ua, ur, uh, q, oq), (ta, how))
