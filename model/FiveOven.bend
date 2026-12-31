import Base
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./FiveBoard.bend as P
import ./FiveCook.bend as Co
import ./FiveLanes.bend as Fl
import ./FiveMoves.bend as Fm
import ./FiveState.bend as F
import ./Machine.bend as M
import ./Order.bend as Or
import ./Oven.bend as Ov
import ./Timing.bend as T

# The machine's visit of a smelter in the print with five smelters, as one step
# of the state: what the smelter used and made, and what its belt got.

def src(w: F.Who) -> Fm.Src:
  match w:
    case F.A{}:
      Fm.A{}
    case F.R{}:
      Fm.R{}
    case F.H{}:
      Fm.H{}
    case F.L{}:
      Fm.L{}
    case F.E{}:
      Fm.E{}

# What a visit leaves: coal, sand and silicon in it, its progress, the partner it
# offers to next, the steps left of its craft, 1 if it worked, how many silicon
# went out, its belt after them, whether the belt is on the list again, the flips.
type Out is Data:
  Out{a: Nat, s: Nat, m: Nat, q: U32, turn: Nat, l: Nat, d: Nat, n: Nat, strip: F.Strip, woke: Bool, g: Fm.Trio}

def o_a(o: Out) -> Nat:
  match o:
    case Out{a, s, m, q, turn, l, d, n, strip, woke, g}:
      a

def o_s(o: Out) -> Nat:
  match o:
    case Out{a, s, m, q, turn, l, d, n, strip, woke, g}:
      s

def o_m(o: Out) -> Nat:
  match o:
    case Out{a, s, m, q, turn, l, d, n, strip, woke, g}:
      m

def o_q(o: Out) -> U32:
  match o:
    case Out{a, s, m, q, turn, l, d, n, strip, woke, g}:
      q

def o_turn(o: Out) -> Nat:
  match o:
    case Out{a, s, m, q, turn, l, d, n, strip, woke, g}:
      turn

def o_l(o: Out) -> Nat:
  match o:
    case Out{a, s, m, q, turn, l, d, n, strip, woke, g}:
      l

def o_d(o: Out) -> Nat:
  match o:
    case Out{a, s, m, q, turn, l, d, n, strip, woke, g}:
      d

def o_n(o: Out) -> Nat:
  match o:
    case Out{a, s, m, q, turn, l, d, n, strip, woke, g}:
      n

def o_strip(o: Out) -> F.Strip:
  match o:
    case Out{a, s, m, q, turn, l, d, n, strip, woke, g}:
      strip

def o_woke(o: Out) -> Bool:
  match o:
    case Out{a, s, m, q, turn, l, d, n, strip, woke, g}:
      woke

def o_g(o: Out) -> Fm.Trio:
  match o:
    case Out{a, s, m, q, turn, l, d, n, strip, woke, g}:
      g

def pot_of(+from: U32, o: Out) -> F.Pot:
  match o:
    case Out{a, s, m, q, turn, l, d, n, strip, woke, g}:
      F.Pot{a, s, m, q, turn, l, True{}, d, from}

def after(+w: F.Who, +z: F.Z, +o: Out) -> F.Z:
  F.set_done(Con{Fm.src_at(src(w)), F.z_done(z)}, F.set_pot(w, pot_of(F.p_from(F.pot(w, z)), o), Fl.put_on(src(w), o_strip(o), o_g(o), z)))

def still(+w: F.Who, +rest: +List<Nat>, +o: Out) -> +List<Nat>:
  M.wake(o_woke(o), Fm.lane_no(src(w)), rest)

# It has power, runs at full heat and isn't full.
def ready(+k: B.Tick, +w: F.Who, +z: F.Z) -> Bool:
  True{} && (B.warm_of(k) && Nat.is_lt(F.p_made(F.pot(w, z)), 10n))

def hand(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +w: F.Who, +z: F.Z, +rest: +List<Nat>, +q: Fl.Gear) -> Fl.Hand:
  Fl.Hand{t, l, b, k, src(w), z, rest, q}

def Fact(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +w: F.Who, +z: F.Z, +rest: +List<Nat>, +q: Fl.Gear, o: Out) -> Data:
  match o:
    case Out{+a, +s, +m, +qq, turn, +left, +d, +n, +strip, +woke, g}:
      M.Both(Co.Did(t, ready(k, w, z), F.p_coal(F.pot(w, z)), F.p_sand(F.pot(w, z)), F.p_made(F.pot(w, z)), F.p_left(F.pot(w, z)), F.p_prog(F.pot(w, z)), a, s, Nat.add(m, n), left, qq, d),
        M.Both(Cr.Craft(t, left, qq), M.Both(Co.Fired(B.fire_of(k), m, n, hand(t, l, b, k, w, z, rest, q)), M.Both(Co.Handed(hand(t, l, b, k, w, z, rest, q), F.p_made(F.pot(w, z)), Nat.add(m, n), n),
          Fl.Filled(q, src(w), n, Fm.my_lane(src(w), z), strip, woke)))))

def Goes(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +w: F.Who, +z: F.Z, +rest: +List<Nat>, +q: Fl.Gear, +r: B.Work) -> Data:
  Sigma<&2, &2, Out, +o => M.Both({r == F.work_at(b, after(w, z, o), still(w, rest, o)) : B.Work}, Fact(t, l, b, k, w, z, rest, q, o))>

# The machine's visit of w.
def seen(w: F.Who, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>) -> {Or.next(P.parts(t, l), k, F.work_at(b, z, Con{Fm.src_at(src(w)), rest})) ==
    B.settle(Fm.src_at(src(w)), B.dump(B.fire_of(k), P.parts(t, l), k, Fm.src_at(src(w)), P.near(l, Fm.src_at(src(w)), Fm.src_base(src(w))),
      B.cook(ready(k, w, z), F.p_coal(F.pot(w, z)), F.p_sand(F.pot(w, z)), F.p_made(F.pot(w, z)), F.p_prog(F.pot(w, z)), F.p_turn(F.pot(w, z)), Cr.gain(t), Cr.full(t), P.parts(t, l), k, Fm.src_at(src(w)),
        P.near(l, Fm.src_at(src(w)), Fm.src_base(src(w))), F.work_at(b, z, rest)))) : B.Work}:
  match w:
    case F.A{}:
      {==}
    case F.R{}:
      {==}
    case F.H{}:
      {==}
    case F.L{}:
      {==}
    case F.E{}:
      {==}

def set(w: F.Who, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +l: Nat, +d: Nat, +n: Nat, +strip: F.Strip, +woke: Bool, +g: Fm.Trio) ->
    {B.settle(Fm.src_at(src(w)), B.Moved{B.Smelt{a, s, m, q, turn}, F.work_at(b, Fl.put_on(src(w), strip, g, z), todo)}) == F.work_at(b, after(w, z, Out{a, s, m, q, turn, l, d, n, strip, woke, g}), todo) : B.Work}:
  match w:
    case F.A{}:
      {==}
    case F.R{}:
      {==}
    case F.H{}:
      {==}
    case F.L{}:
      {==}
    case F.E{}:
      {==}

def ends(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +w: F.Who, +z: F.Z, +rest: +List<Nat>, +q: Fl.Gear, +a: Nat, +s: Nat, +m: Nat, +qq: U32, +turn: Nat, +v: B.Work, +left: Nat, +d: Nat, +n: Nat,
  +did: Co.Did(t, ready(k, w, z), F.p_coal(F.pot(w, z)), F.p_sand(F.pot(w, z)), F.p_made(F.pot(w, z)), F.p_left(F.pot(w, z)), F.p_prog(F.pot(w, z)), a, s, Nat.add(m, n), left, qq, d), +cr: Cr.Craft(t, left, qq),
  +fi: Co.Fired(B.fire_of(k), m, n, hand(t, l, b, k, w, z, rest, q)), +ha: Co.Handed(hand(t, l, b, k, w, z, rest, q), F.p_made(F.pot(w, z)), Nat.add(m, n), n), x: Fl.GaveAt(b, src(w), z, rest, q, n, v)) ->
    Goes(t, l, b, k, w, z, rest, q, B.settle(Fm.src_at(src(w)), B.Moved{B.Smelt{a, s, m, qq, turn}, v})):
  (wl, (+strip, (+woke, (+g, (+e, f))))) = x
  %Equal.sym(B.Work, v, F.work_at(b, Fl.put_on(src(w), strip, g, z), M.wake(woke, Fm.lane_no(src(w)), rest)), e) : Goes(t, l, b, k, w, z, rest, q, B.settle(Fm.src_at(src(w)), B.Moved{B.Smelt{a, s, m, qq, turn}, _}))
  (Out{a, s, m, qq, turn, left, d, n, strip, woke, g}, (set(w, b, z, M.wake(woke, Fm.lane_no(src(w)), rest), a, s, m, qq, turn, left, d, n, strip, woke, g), (did, (cr, (fi, (ha, f))))))

def cooked(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +w: F.Who, +z: F.Z, +rest: +List<Nat>, +q: Fl.Gear, r: B.Moved,
  x: Co.Cooks(hand(t, l, b, k, w, z, rest, q), t, ready(k, w, z), B.fire_of(k), F.p_coal(F.pot(w, z)), F.p_sand(F.pot(w, z)), F.p_made(F.pot(w, z)), F.p_left(F.pot(w, z)), F.p_prog(F.pot(w, z)), r)) ->
    Goes(t, l, b, k, w, z, rest, q, B.settle(Fm.src_at(src(w)), r)):
  match r:
    case B.Moved{B.Smelt{+a, +s, +m, +qq, +turn}, +v}:
      (+left, (+d, (+n, (+did, (+cr, (+fi, (+ha, gave))))))) = x
      ends(t, l, b, k, w, z, rest, q, a, s, m, qq, turn, v, left, d, n, did, cr, fi, ha, gave)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +v}:
      Empty.absurd(Goes(t, l, b, k, w, z, rest, q, B.settle(Fm.src_at(src(w)), B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, v})), x)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +v}:
      Empty.absurd(Goes(t, l, b, k, w, z, rest, q, B.settle(Fm.src_at(src(w)), B.Moved{B.Lanes{q0, q1, q2, q3, q4}, v})), x)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +v}:
      Empty.absurd(Goes(t, l, b, k, w, z, rest, q, B.settle(Fm.src_at(src(w)), B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, v})), x)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +v}:
      Empty.absurd(Goes(t, l, b, k, w, z, rest, q, B.settle(Fm.src_at(src(w)), B.Moved{B.Flips{q0, q1, q2, q3}, v})), x)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +v}:
      Empty.absurd(Goes(t, l, b, k, w, z, rest, q, B.settle(Fm.src_at(src(w)), B.Moved{B.Lift{q0, q1, q2}, v})), x)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +v}:
      Empty.absurd(Goes(t, l, b, k, w, z, rest, q, B.settle(Fm.src_at(src(w)), B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, v})), x)
    case B.Moved{B.Still{}, +v}:
      Empty.absurd(Goes(t, l, b, k, w, z, rest, q, B.settle(Fm.src_at(src(w)), B.Moved{B.Still{}, v})), x)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +v}:
      Empty.absurd(Goes(t, l, b, k, w, z, rest, q, B.settle(Fm.src_at(src(w)), B.Moved{B.Belt{q0, q1, q2}, v})), x)

# A smelter's visit.
law oven_goes:
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +k: B.Tick
  for +w: F.Who
  for +z: F.Z
  for +rest: +List<Nat>
  for +q: Fl.Gear
  for +fit: Fl.Fit(q)
  for +cr: Cr.Craft(t, F.p_left(F.pot(w, z)), F.p_prog(F.pot(w, z)))
  for +la: Fl.Lane(q, Fm.src_lane(src(w)), Fm.my_lane(src(w), z))
  Goes(t, l, b, k, w, z, rest, q, Or.next(P.parts(t, l), k, F.work_at(b, z, Con{Fm.src_at(src(w)), rest})))

def oven_goes(t, l, b, k, w, z, rest, q, fit, cr, la):
  %Equal.sym(B.Work, Or.next(P.parts(t, l), k, F.work_at(b, z, Con{Fm.src_at(src(w)), rest})), B.settle(Fm.src_at(src(w)), B.dump(B.fire_of(k), P.parts(t, l), k, Fm.src_at(src(w)), P.near(l, Fm.src_at(src(w)), Fm.src_base(src(w))), B.cook(ready(k, w, z), F.p_coal(F.pot(w, z)), F.p_sand(F.pot(w, z)), F.p_made(F.pot(w, z)), F.p_prog(F.pot(w, z)), F.p_turn(F.pot(w, z)), Cr.gain(t), Cr.full(t), P.parts(t, l), k, Fm.src_at(src(w)), P.near(l, Fm.src_at(src(w)), Fm.src_base(src(w))), F.work_at(b, z, rest)))), seen(w, t, l, b, k, z, rest)) : Goes(t, l, b, k, w, z, rest, q, _)
  cooked(t, l, b, k, w, z, rest, q, B.dump(B.fire_of(k), P.parts(t, l), k, Fm.src_at(src(w)), P.near(l, Fm.src_at(src(w)), Fm.src_base(src(w))), B.cook(ready(k, w, z), F.p_coal(F.pot(w, z)), F.p_sand(F.pot(w, z)), F.p_made(F.pot(w, z)), F.p_prog(F.pot(w, z)), F.p_turn(F.pot(w, z)), Cr.gain(t), Cr.full(t), P.parts(t, l), k, Fm.src_at(src(w)), P.near(l, Fm.src_at(src(w)), Fm.src_base(src(w))), F.work_at(b, z, rest))),
    Co.cooks_is(hand(t, l, b, k, w, z, rest, q), t, ready(k, w, z), B.fire_of(k), F.p_coal(F.pot(w, z)), F.p_sand(F.pot(w, z)), F.p_made(F.pot(w, z)), F.p_left(F.pot(w, z)), F.p_prog(F.pot(w, z)), F.p_turn(F.pot(w, z)),
      F.work_at(b, z, rest), cr, Fl.gave_none(b, src(w), z, rest, q, fit, la)))
