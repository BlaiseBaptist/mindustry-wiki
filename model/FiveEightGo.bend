import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FiveEight.bend as E8
import ./FiveGive.bend as Fg
import ./FiveLift.bend as Li
import ./FivePull.bend as Pu
import ./FiveSixGo.bend as G
import ./FiveState.bend as F
import ./FourUp.bend as U
import ./Game.bend as Game
import ./Machine.bend as M
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# What one step of the unloader 8 does with coal or sand, on numbers: one goes from
# a fullest to an emptiest of R, H and E, unless all three hold the same. With
# silicon it does nothing. Written by explore/three/gen/eight5.py.

type Three is Data:
  R{}
  H{}
  E{}

def near(x: Three) -> E8.Near:
  match x:
    case R{}:
      E8.R{}
    case H{}:
      E8.H{}
    case E{}:
      E8.E{}

def who(x: Three) -> F.Who:
  match x:
    case R{}:
      F.R{}
    case H{}:
      F.H{}
    case E{}:
      F.E{}

def have(+o: En.Ore, +x: Three, +z: F.Z) -> Nat:
  Fg.ore(o, F.pot(who(x), z))

# ---- What it sees ----

def look_is(o: En.Ore, x: Three, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +u: Nat) -> {U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(x), u)) == B.Stat{E8.at(near(x)), E8.way(near(x)), 1n+u, Nat.mul(3n, have(o, x, z)), Li.some(have(o, x, z)), Nat.is_lt(have(o, x, z), 10n)} : B.Stat}:
  match o x:
    case En.Coal{} R{}:
      %Fg.eight_coal_r_takes(t, l, b, z) : {U.look(P.parts(t, l), F.cells(b, z), 8n, M.Coal{}, E8.one(E8.R{}, u)) == B.Stat{3n, Game.South{}, 1n+u, Nat.mul(3n, have(En.Coal{}, R{}, z)), Li.some(have(En.Coal{}, R{}, z)), _} : B.Stat}
      {==}
    case En.Coal{} H{}:
      %Fg.eight_coal_h_takes(t, l, b, z) : {U.look(P.parts(t, l), F.cells(b, z), 8n, M.Coal{}, E8.one(E8.H{}, u)) == B.Stat{5n, Game.West{}, 1n+u, Nat.mul(3n, have(En.Coal{}, H{}, z)), Li.some(have(En.Coal{}, H{}, z)), _} : B.Stat}
      {==}
    case En.Coal{} E{}:
      %Fg.eight_coal_e_takes(t, l, b, z) : {U.look(P.parts(t, l), F.cells(b, z), 8n, M.Coal{}, E8.one(E8.E{}, u)) == B.Stat{9n, Game.East{}, 1n+u, Nat.mul(3n, have(En.Coal{}, E{}, z)), Li.some(have(En.Coal{}, E{}, z)), _} : B.Stat}
      {==}
    case En.Sand{} R{}:
      %Fg.eight_sand_r_takes(t, l, b, z) : {U.look(P.parts(t, l), F.cells(b, z), 8n, M.Sand{}, E8.one(E8.R{}, u)) == B.Stat{3n, Game.South{}, 1n+u, Nat.mul(3n, have(En.Sand{}, R{}, z)), Li.some(have(En.Sand{}, R{}, z)), _} : B.Stat}
      {==}
    case En.Sand{} H{}:
      %Fg.eight_sand_h_takes(t, l, b, z) : {U.look(P.parts(t, l), F.cells(b, z), 8n, M.Sand{}, E8.one(E8.H{}, u)) == B.Stat{5n, Game.West{}, 1n+u, Nat.mul(3n, have(En.Sand{}, H{}, z)), Li.some(have(En.Sand{}, H{}, z)), _} : B.Stat}
      {==}
    case En.Sand{} E{}:
      %Fg.eight_sand_e_takes(t, l, b, z) : {U.look(P.parts(t, l), F.cells(b, z), 8n, M.Sand{}, E8.one(E8.E{}, u)) == B.Stat{9n, Game.East{}, 1n+u, Nat.mul(3n, have(En.Sand{}, E{}, z)), Li.some(have(En.Sand{}, E{}, z)), _} : B.Stat}
      {==}

def shut(a: Bool, +c: B.Cell) -> M.No(B.taken(B.guard(a && False{}, c))):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def end_takes(o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +u: Nat) -> M.No(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(E8.P{}, u)))):
  match o:
    case En.Coal{}:
      shut(Nat.is_lt(Nat.add(F.k_n(F.z_p(z)), 0n), 10n), B.Stock{F.k_n(F.z_p(z)), 1n, 0n, F.k_take(F.z_p(z)), F.k_turn(F.z_p(z)), Nil{}, 0n, False{}})
    case En.Sand{}:
      shut(Nat.is_lt(Nat.add(F.k_n(F.z_p(z)), 0n), 10n), B.Stock{1n+F.k_n(F.z_p(z)), 0n, 0n, F.k_take(F.z_p(z)), F.k_turn(F.z_p(z)), Nil{}, 0n, False{}})

def end_gives(o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +u: Nat) -> M.No(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(E8.P{}, u)))):
  match o:
    case En.Coal{}:
      {==}
    case En.Sand{}:
      {==}

def key_is(+o: En.Ore, +x: Three, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +u: Nat) -> {U.key_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(x), u))) == Li.rank(have(o, x, z)) : Nat}:
  Equal.trans(Nat, U.key_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(x), u))), U.key_of(B.Stat{E8.at(near(x)), E8.way(near(x)), 1n+u, Nat.mul(3n, have(o, x, z)), Li.some(have(o, x, z)), Nat.is_lt(have(o, x, z), 10n)}), Li.rank(have(o, x, z)), Equal.cong(B.Stat, Nat, y => U.key_of(y), U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(x), u)), B.Stat{E8.at(near(x)), E8.way(near(x)), 1n+u, Nat.mul(3n, have(o, x, z)), Li.some(have(o, x, z)), Nat.is_lt(have(o, x, z), 10n)}, look_is(o, x, t, l, b, z, u)), {==})

def gives_is(+o: En.Ore, +x: Three, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +u: Nat) -> {B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(x), u))) == Li.some(have(o, x, z)) : Bool}:
  Equal.cong(B.Stat, Bool, y => B.gives_of(y), U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(x), u)), B.Stat{E8.at(near(x)), E8.way(near(x)), 1n+u, Nat.mul(3n, have(o, x, z)), Li.some(have(o, x, z)), Nat.is_lt(have(o, x, z), 10n)}, look_is(o, x, t, l, b, z, u))

def load_is(+o: En.Ore, +x: Three, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +u: Nat) -> {U.load_at(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(x), u))) == Nat.mul(3n, have(o, x, z)) : Nat}:
  Equal.cong(B.Stat, Nat, y => U.load_at(y), U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(x), u)), B.Stat{E8.at(near(x)), E8.way(near(x)), 1n+u, Nat.mul(3n, have(o, x, z)), Li.some(have(o, x, z)), Nat.is_lt(have(o, x, z), 10n)}, look_is(o, x, t, l, b, z, u))

def takes_is(+o: En.Ore, +x: Three, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +u: Nat) -> {B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(x), u))) == Nat.is_lt(have(o, x, z), 10n) : Bool}:
  Equal.cong(B.Stat, Bool, y => B.takes_of(y), U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(x), u)), B.Stat{E8.at(near(x)), E8.way(near(x)), 1n+u, Nat.mul(3n, have(o, x, z)), Li.some(have(o, x, z)), Nat.is_lt(have(o, x, z), 10n)}, look_is(o, x, t, l, b, z, u))

# ---- Emptiest and fullest ----

def low_in(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +p: Three, +v: Nat, +x: Three, +e: {B.first_taker(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v))} : Maybe<&2, B.Stat>}, +q: M.Yes(Nat.is_lt(have(o, x, z), 10n)), s: E8.Seen(near(x), ps)) -> T.Le(have(o, p, z), have(o, x, z)):
  (+u, m) = s
  G.key_le(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v)), U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(x), u)), have(o, p, z), have(o, x, z), Pu.first_of(E8.one(near(p), v), ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o), e, E8.one(near(x), u), m, Equal.trans(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(x), u))), Nat.is_lt(have(o, x, z), 10n), True{}, takes_is(o, x, t, l, b, z, u), q)),
    key_is(o, p, t, l, b, z, v), key_is(o, x, t, l, b, z, u))

def low_or(c: Bool, +o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +p: Three, +v: Nat, +x: Three, +e: {B.first_taker(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v))} : Maybe<&2, B.Stat>}, +r: M.Yes(Nat.is_lt(have(o, p, z), 10n)), +w: M.Yes(E8.there(near(x), ps)), +q: {Nat.is_lt(have(o, x, z), 10n) == c : Bool}) -> T.Le(have(o, p, z), have(o, x, z)):
  match c:
    case True{}:
      low_in(o, t, l, b, k, z, rest, ps, p, v, x, e, q, E8.seen(near(x), ps, w))
    case False{}:
      A.le_trans(have(o, p, z), 10n, have(o, x, z), A.lt_le(have(o, p, z), 10n, r), A.le_of_lt_false(have(o, x, z), 10n, q))

def high_in(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +p: Three, +v: Nat, +x: Three, +e: {B.last_giver(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v))} : Maybe<&2, B.Stat>}, +q: M.Yes(Li.some(have(o, x, z))), s: E8.Seen(near(x), ps)) -> T.Le(have(o, x, z), have(o, p, z)):
  (+u, m) = s
  G.key_le(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(x), u)), U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v)), have(o, x, z), have(o, p, z), Pu.last_of(E8.one(near(p), v), ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o), e, E8.one(near(x), u), m, Equal.trans(Bool, B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(x), u))), Li.some(have(o, x, z)), True{}, gives_is(o, x, t, l, b, z, u), q)),
    key_is(o, x, t, l, b, z, u), key_is(o, p, t, l, b, z, v))

def high_or(c: Bool, +o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +p: Three, +v: Nat, +x: Three, +e: {B.last_giver(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v))} : Maybe<&2, B.Stat>}, +w: M.Yes(E8.there(near(x), ps)), +q: {Li.some(have(o, x, z)) == c : Bool}) -> T.Le(have(o, x, z), have(o, p, z)):
  match c:
    case True{}:
      high_in(o, t, l, b, k, z, rest, ps, p, v, x, e, q, E8.seen(near(x), ps, w))
    case False{}:
      %Equal.sym(Nat, have(o, x, z), 0n, G.none_of(have(o, x, z), q)) : T.Le(_, have(o, p, z))
      A.zero_le(have(o, p, z))

def has3_of(x: Three, +ps: +List<B.Partner>, +r: M.Yes(E8.there(E8.R{}, ps)), +h: M.Yes(E8.there(E8.H{}, ps)), +e: M.Yes(E8.there(E8.E{}, ps))) -> M.Yes(E8.there(near(x), ps)):
  match x:
    case R{}:
      r
    case H{}:
      h
    case E{}:
      e

def has3(x: Three, +ps: +List<B.Partner>, +w: E8.Ok(ps)) -> M.Yes(E8.there(near(x), ps)):
  (a, (r, (h, e))) = w
  has3_of(x, ps, r, h, e)

# p holds no more, or no less, than any of the three.
def Lowest(+o: En.Ore, +p: Three, +z: F.Z) -> Data:
  M.Both(T.Le(have(o, p, z), have(o, R{}, z)), M.Both(T.Le(have(o, p, z), have(o, H{}, z)), T.Le(have(o, p, z), have(o, E{}, z))))

def Highest(+o: En.Ore, +p: Three, +z: F.Z) -> Data:
  M.Both(T.Le(have(o, R{}, z), have(o, p, z)), M.Both(T.Le(have(o, H{}, z), have(o, p, z)), T.Le(have(o, E{}, z), have(o, p, z))))

def lowest(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +p: Three, +v: Nat, +w: E8.Ok(ps), +e: {B.first_taker(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v))} : Maybe<&2, B.Stat>}, +r: M.Yes(Nat.is_lt(have(o, p, z), 10n))) -> Lowest(o, p, z):
  (low_or(Nat.is_lt(have(o, R{}, z), 10n), o, t, l, b, k, z, rest, ps, p, v, R{}, e, r, has3(R{}, ps, w), {==}), (low_or(Nat.is_lt(have(o, H{}, z), 10n), o, t, l, b, k, z, rest, ps, p, v, H{}, e, r, has3(H{}, ps, w), {==}), (low_or(Nat.is_lt(have(o, E{}, z), 10n), o, t, l, b, k, z, rest, ps, p, v, E{}, e, r, has3(E{}, ps, w), {==}))))

def highest(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +p: Three, +v: Nat, +w: E8.Ok(ps), +e: {B.last_giver(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v))} : Maybe<&2, B.Stat>}) -> Highest(o, p, z):
  (high_or(Li.some(have(o, R{}, z)), o, t, l, b, k, z, rest, ps, p, v, R{}, e, has3(R{}, ps, w), {==}), (high_or(Li.some(have(o, H{}, z)), o, t, l, b, k, z, rest, ps, p, v, H{}, e, has3(H{}, ps, w), {==}), (high_or(Li.some(have(o, E{}, z)), o, t, l, b, k, z, rest, ps, p, v, E{}, e, has3(E{}, ps, w), {==}))))

def low_of(+o: En.Ore, +p: Three, +z: F.Z, x: Three, +a: Lowest(o, p, z)) -> T.Le(have(o, p, z), have(o, x, z)):
  match x:
    case R{}:
      M.fst(T.Le(have(o, p, z), have(o, R{}, z)), M.Both(T.Le(have(o, p, z), have(o, H{}, z)), T.Le(have(o, p, z), have(o, E{}, z))), a)
    case H{}:
      M.fst(T.Le(have(o, p, z), have(o, H{}, z)), T.Le(have(o, p, z), have(o, E{}, z)), M.snd(T.Le(have(o, p, z), have(o, R{}, z)), M.Both(T.Le(have(o, p, z), have(o, H{}, z)), T.Le(have(o, p, z), have(o, E{}, z))), a))
    case E{}:
      M.snd(T.Le(have(o, p, z), have(o, H{}, z)), T.Le(have(o, p, z), have(o, E{}, z)), M.snd(T.Le(have(o, p, z), have(o, R{}, z)), M.Both(T.Le(have(o, p, z), have(o, H{}, z)), T.Le(have(o, p, z), have(o, E{}, z))), a))

# ---- The step ----

type Way8 is Data:
  Stay{}
  Go{to: Three, from: Three}

def moved8(+o: En.Ore, x: Way8, +z: F.Z) -> F.Z:
  match x:
    case Stay{}:
      z
    case Go{+p, +q}:
      G.shift(o, who(p), who(q), z)

def clock(x: Way8, +now: U32, +full: U32) -> U32:
  match x:
    case Stay{}:
      M.lower(now, full)
    case Go{p, q}:
      (now - full : U32)

# When: the three are equal, with some and with room; or q holds more than p.
def Why(+o: En.Ore, x: Way8, +z: F.Z) -> Data:
  match x:
    case Stay{}:
      M.Both({have(o, R{}, z) == have(o, H{}, z) : Nat}, M.Both({have(o, R{}, z) == have(o, E{}, z) : Nat}, M.Both(T.Le(1n, have(o, R{}, z)), T.Le(1n+have(o, R{}, z), 10n))))
    case Go{+p, +q}:
      M.Both(T.Le(1n+have(o, p, z), have(o, q, z)), M.Both(T.Le(1n+have(o, p, z), 10n), M.Both(Lowest(o, p, z), Highest(o, q, z))))

def Did(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +now: U32, +full: U32, +out: B.Moved) -> Data:
  Sigma<&2, &2, Way8, +x => Sigma<&2, &2, +List<B.Partner>, +qs =>
    M.Both(E8.Ok(qs), M.Both({out == B.Moved{B.Lift{clock(x, now, full), En.item(o), qs}, F.work_at(b, moved8(o, x, z), rest)} : B.Moved}, Why(o, x, z)))>>

def goes(o: En.Ore, p: Three, q: Three, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +now: U32, +full: U32, +qs: +List<B.Partner>, +r: {Fg.room(o, who(p), z) == True{} : Bool}, +d: T.Le(1n+have(o, p, z), have(o, q, z))) ->
    {U.gone(E8.at(near(q)), En.item(o), now, full, qs, Pu.handed(P.parts(t, l), k, 8n, En.item(o), F.work_at(b, z, rest), E8.at(near(p)), E8.way(near(p)))) == B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, F.work_at(b, moved8(o, Go{p, q}, z), rest)} : B.Moved}:
  match o p q:
    case En.Coal{} R{} R{}:
      Empty.absurd({U.gone(3n, M.Coal{}, now, full, qs, Pu.handed(P.parts(t, l), k, 8n, M.Coal{}, F.work_at(b, z, rest), 3n, Game.South{})) == B.Moved{B.Lift{(now - full : U32), M.Coal{}, qs}, F.work_at(b, moved8(En.Coal{}, Go{R{}, R{}}, z), rest)} : B.Moved}, A.lt_not_le(have(En.Coal{}, R{}, z), have(En.Coal{}, R{}, z), A.lt_of_succ_le(have(En.Coal{}, R{}, z), have(En.Coal{}, R{}, z), d), A.le_refl(have(En.Coal{}, R{}, z))))
    case En.Coal{} R{} H{}:
      %Equal.sym(B.Work, Pu.handed(P.parts(t, l), k, 8n, M.Coal{}, F.work_at(b, z, rest), 3n, Game.South{}), F.work_at(b, Fg.fed(En.Coal{}, F.R{}, z), rest), Fg.eight_coal_r_hands(t, l, b, k, rest, z, r)) :
        {U.gone(5n, M.Coal{}, now, full, qs, _) == B.Moved{B.Lift{(now - full : U32), M.Coal{}, qs}, F.work_at(b, moved8(En.Coal{}, Go{R{}, H{}}, z), rest)} : B.Moved}
      {==}
    case En.Coal{} R{} E{}:
      %Equal.sym(B.Work, Pu.handed(P.parts(t, l), k, 8n, M.Coal{}, F.work_at(b, z, rest), 3n, Game.South{}), F.work_at(b, Fg.fed(En.Coal{}, F.R{}, z), rest), Fg.eight_coal_r_hands(t, l, b, k, rest, z, r)) :
        {U.gone(9n, M.Coal{}, now, full, qs, _) == B.Moved{B.Lift{(now - full : U32), M.Coal{}, qs}, F.work_at(b, moved8(En.Coal{}, Go{R{}, E{}}, z), rest)} : B.Moved}
      {==}
    case En.Coal{} H{} R{}:
      %Equal.sym(B.Work, Pu.handed(P.parts(t, l), k, 8n, M.Coal{}, F.work_at(b, z, rest), 5n, Game.West{}), F.work_at(b, Fg.fed(En.Coal{}, F.H{}, z), rest), Fg.eight_coal_h_hands(t, l, b, k, rest, z, r)) :
        {U.gone(3n, M.Coal{}, now, full, qs, _) == B.Moved{B.Lift{(now - full : U32), M.Coal{}, qs}, F.work_at(b, moved8(En.Coal{}, Go{H{}, R{}}, z), rest)} : B.Moved}
      {==}
    case En.Coal{} H{} H{}:
      Empty.absurd({U.gone(5n, M.Coal{}, now, full, qs, Pu.handed(P.parts(t, l), k, 8n, M.Coal{}, F.work_at(b, z, rest), 5n, Game.West{})) == B.Moved{B.Lift{(now - full : U32), M.Coal{}, qs}, F.work_at(b, moved8(En.Coal{}, Go{H{}, H{}}, z), rest)} : B.Moved}, A.lt_not_le(have(En.Coal{}, H{}, z), have(En.Coal{}, H{}, z), A.lt_of_succ_le(have(En.Coal{}, H{}, z), have(En.Coal{}, H{}, z), d), A.le_refl(have(En.Coal{}, H{}, z))))
    case En.Coal{} H{} E{}:
      %Equal.sym(B.Work, Pu.handed(P.parts(t, l), k, 8n, M.Coal{}, F.work_at(b, z, rest), 5n, Game.West{}), F.work_at(b, Fg.fed(En.Coal{}, F.H{}, z), rest), Fg.eight_coal_h_hands(t, l, b, k, rest, z, r)) :
        {U.gone(9n, M.Coal{}, now, full, qs, _) == B.Moved{B.Lift{(now - full : U32), M.Coal{}, qs}, F.work_at(b, moved8(En.Coal{}, Go{H{}, E{}}, z), rest)} : B.Moved}
      {==}
    case En.Coal{} E{} R{}:
      %Equal.sym(B.Work, Pu.handed(P.parts(t, l), k, 8n, M.Coal{}, F.work_at(b, z, rest), 9n, Game.East{}), F.work_at(b, Fg.fed(En.Coal{}, F.E{}, z), rest), Fg.eight_coal_e_hands(t, l, b, k, rest, z, r)) :
        {U.gone(3n, M.Coal{}, now, full, qs, _) == B.Moved{B.Lift{(now - full : U32), M.Coal{}, qs}, F.work_at(b, moved8(En.Coal{}, Go{E{}, R{}}, z), rest)} : B.Moved}
      {==}
    case En.Coal{} E{} H{}:
      %Equal.sym(B.Work, Pu.handed(P.parts(t, l), k, 8n, M.Coal{}, F.work_at(b, z, rest), 9n, Game.East{}), F.work_at(b, Fg.fed(En.Coal{}, F.E{}, z), rest), Fg.eight_coal_e_hands(t, l, b, k, rest, z, r)) :
        {U.gone(5n, M.Coal{}, now, full, qs, _) == B.Moved{B.Lift{(now - full : U32), M.Coal{}, qs}, F.work_at(b, moved8(En.Coal{}, Go{E{}, H{}}, z), rest)} : B.Moved}
      {==}
    case En.Coal{} E{} E{}:
      Empty.absurd({U.gone(9n, M.Coal{}, now, full, qs, Pu.handed(P.parts(t, l), k, 8n, M.Coal{}, F.work_at(b, z, rest), 9n, Game.East{})) == B.Moved{B.Lift{(now - full : U32), M.Coal{}, qs}, F.work_at(b, moved8(En.Coal{}, Go{E{}, E{}}, z), rest)} : B.Moved}, A.lt_not_le(have(En.Coal{}, E{}, z), have(En.Coal{}, E{}, z), A.lt_of_succ_le(have(En.Coal{}, E{}, z), have(En.Coal{}, E{}, z), d), A.le_refl(have(En.Coal{}, E{}, z))))
    case En.Sand{} R{} R{}:
      Empty.absurd({U.gone(3n, M.Sand{}, now, full, qs, Pu.handed(P.parts(t, l), k, 8n, M.Sand{}, F.work_at(b, z, rest), 3n, Game.South{})) == B.Moved{B.Lift{(now - full : U32), M.Sand{}, qs}, F.work_at(b, moved8(En.Sand{}, Go{R{}, R{}}, z), rest)} : B.Moved}, A.lt_not_le(have(En.Sand{}, R{}, z), have(En.Sand{}, R{}, z), A.lt_of_succ_le(have(En.Sand{}, R{}, z), have(En.Sand{}, R{}, z), d), A.le_refl(have(En.Sand{}, R{}, z))))
    case En.Sand{} R{} H{}:
      %Equal.sym(B.Work, Pu.handed(P.parts(t, l), k, 8n, M.Sand{}, F.work_at(b, z, rest), 3n, Game.South{}), F.work_at(b, Fg.fed(En.Sand{}, F.R{}, z), rest), Fg.eight_sand_r_hands(t, l, b, k, rest, z, r)) :
        {U.gone(5n, M.Sand{}, now, full, qs, _) == B.Moved{B.Lift{(now - full : U32), M.Sand{}, qs}, F.work_at(b, moved8(En.Sand{}, Go{R{}, H{}}, z), rest)} : B.Moved}
      {==}
    case En.Sand{} R{} E{}:
      %Equal.sym(B.Work, Pu.handed(P.parts(t, l), k, 8n, M.Sand{}, F.work_at(b, z, rest), 3n, Game.South{}), F.work_at(b, Fg.fed(En.Sand{}, F.R{}, z), rest), Fg.eight_sand_r_hands(t, l, b, k, rest, z, r)) :
        {U.gone(9n, M.Sand{}, now, full, qs, _) == B.Moved{B.Lift{(now - full : U32), M.Sand{}, qs}, F.work_at(b, moved8(En.Sand{}, Go{R{}, E{}}, z), rest)} : B.Moved}
      {==}
    case En.Sand{} H{} R{}:
      %Equal.sym(B.Work, Pu.handed(P.parts(t, l), k, 8n, M.Sand{}, F.work_at(b, z, rest), 5n, Game.West{}), F.work_at(b, Fg.fed(En.Sand{}, F.H{}, z), rest), Fg.eight_sand_h_hands(t, l, b, k, rest, z, r)) :
        {U.gone(3n, M.Sand{}, now, full, qs, _) == B.Moved{B.Lift{(now - full : U32), M.Sand{}, qs}, F.work_at(b, moved8(En.Sand{}, Go{H{}, R{}}, z), rest)} : B.Moved}
      {==}
    case En.Sand{} H{} H{}:
      Empty.absurd({U.gone(5n, M.Sand{}, now, full, qs, Pu.handed(P.parts(t, l), k, 8n, M.Sand{}, F.work_at(b, z, rest), 5n, Game.West{})) == B.Moved{B.Lift{(now - full : U32), M.Sand{}, qs}, F.work_at(b, moved8(En.Sand{}, Go{H{}, H{}}, z), rest)} : B.Moved}, A.lt_not_le(have(En.Sand{}, H{}, z), have(En.Sand{}, H{}, z), A.lt_of_succ_le(have(En.Sand{}, H{}, z), have(En.Sand{}, H{}, z), d), A.le_refl(have(En.Sand{}, H{}, z))))
    case En.Sand{} H{} E{}:
      %Equal.sym(B.Work, Pu.handed(P.parts(t, l), k, 8n, M.Sand{}, F.work_at(b, z, rest), 5n, Game.West{}), F.work_at(b, Fg.fed(En.Sand{}, F.H{}, z), rest), Fg.eight_sand_h_hands(t, l, b, k, rest, z, r)) :
        {U.gone(9n, M.Sand{}, now, full, qs, _) == B.Moved{B.Lift{(now - full : U32), M.Sand{}, qs}, F.work_at(b, moved8(En.Sand{}, Go{H{}, E{}}, z), rest)} : B.Moved}
      {==}
    case En.Sand{} E{} R{}:
      %Equal.sym(B.Work, Pu.handed(P.parts(t, l), k, 8n, M.Sand{}, F.work_at(b, z, rest), 9n, Game.East{}), F.work_at(b, Fg.fed(En.Sand{}, F.E{}, z), rest), Fg.eight_sand_e_hands(t, l, b, k, rest, z, r)) :
        {U.gone(3n, M.Sand{}, now, full, qs, _) == B.Moved{B.Lift{(now - full : U32), M.Sand{}, qs}, F.work_at(b, moved8(En.Sand{}, Go{E{}, R{}}, z), rest)} : B.Moved}
      {==}
    case En.Sand{} E{} H{}:
      %Equal.sym(B.Work, Pu.handed(P.parts(t, l), k, 8n, M.Sand{}, F.work_at(b, z, rest), 9n, Game.East{}), F.work_at(b, Fg.fed(En.Sand{}, F.E{}, z), rest), Fg.eight_sand_e_hands(t, l, b, k, rest, z, r)) :
        {U.gone(5n, M.Sand{}, now, full, qs, _) == B.Moved{B.Lift{(now - full : U32), M.Sand{}, qs}, F.work_at(b, moved8(En.Sand{}, Go{E{}, H{}}, z), rest)} : B.Moved}
      {==}
    case En.Sand{} E{} E{}:
      Empty.absurd({U.gone(9n, M.Sand{}, now, full, qs, Pu.handed(P.parts(t, l), k, 8n, M.Sand{}, F.work_at(b, z, rest), 9n, Game.East{})) == B.Moved{B.Lift{(now - full : U32), M.Sand{}, qs}, F.work_at(b, moved8(En.Sand{}, Go{E{}, E{}}, z), rest)} : B.Moved}, A.lt_not_le(have(En.Sand{}, E{}, z), have(En.Sand{}, E{}, z), A.lt_of_succ_le(have(En.Sand{}, E{}, z), have(En.Sand{}, E{}, z), d), A.le_refl(have(En.Sand{}, E{}, z))))

# ---- The cases ----

def room_of(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +p: Three, +v: Nat, +q: Three, +w: Nat, +ok: E8.Ok(ps), +fd: {B.first_taker(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(q), w))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(q), w))))) -> M.Yes(Nat.is_lt(have(o, p, z), 10n)):
  Equal.trans(Bool, Nat.is_lt(have(o, p, z), 10n), B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v))), True{}, Equal.sym(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v))), Nat.is_lt(have(o, p, z), 10n), takes_is(o, p, t, l, b, z, v)), tk)

def some_of(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +p: Three, +v: Nat, +q: Three, +w: Nat, +ok: E8.Ok(ps), +fd: {B.first_taker(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(q), w))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(q), w))))) -> M.Yes(Li.some(have(o, q, z))):
  Equal.trans(Bool, Li.some(have(o, q, z)), B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(q), w))), True{}, Equal.sym(Bool, B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(q), w))), Li.some(have(o, q, z)), gives_is(o, q, t, l, b, z, w)), gv)

def moving(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +p: Three, +v: Nat, +q: Three, +w: Nat, +ok: E8.Ok(ps), +fd: {B.first_taker(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(q), w))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(q), w)))), +c: Pu.Moving(E8.one(near(p), v), E8.one(near(q), w), P.parts(t, l), F.cells(b, z), 8n, En.item(o))) -> M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, have(o, q, z)), Nat.mul(3n, have(o, p, z)))) || Bool.not(Nat.is_lt(have(o, q, z), 10n))):
  %load_is(o, p, t, l, b, z, v) : M.Yes(Bool.not(Nat.is_eq(Nat.mul(3n, have(o, q, z)), _)) || Bool.not(Nat.is_lt(have(o, q, z), 10n)))
  %load_is(o, q, t, l, b, z, w) : M.Yes(Bool.not(Nat.is_eq(_, U.load_at(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v))))) || Bool.not(Nat.is_lt(have(o, q, z), 10n)))
  %takes_is(o, q, t, l, b, z, w) : M.Yes(Bool.not(Nat.is_eq(U.load_at(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(q), w))), U.load_at(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v))))) || Bool.not(_))
  c

def why_go(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +p: Three, +v: Nat, +q: Three, +w: Nat, +ok: E8.Ok(ps), +fd: {B.first_taker(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(q), w))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(q), w)))), +c: Pu.Moving(E8.one(near(p), v), E8.one(near(q), w), P.parts(t, l), F.cells(b, z), 8n, En.item(o))) -> Why(o, Go{p, q}, z):
  +r = {room_of(o, t, l, b, k, z, rest, ps, p, v, q, w, ok, fd, ld, tk, gv) : M.Yes(Nat.is_lt(have(o, p, z), 10n))}
  +a = {lowest(o, t, l, b, k, z, rest, ps, p, v, ok, fd, r) : Lowest(o, p, z)}
  (G.more_of(have(o, p, z), have(o, q, z), low_of(o, p, z, q, a), r, moving(o, t, l, b, k, z, rest, ps, p, v, q, w, ok, fd, ld, tk, gv, c)), (A.succ_le_of_lt(have(o, p, z), 10n, r), (a, highest(o, t, l, b, k, z, rest, ps, q, w, ok, ld))))

def even(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +p: Three, +v: Nat, +q: Three, +w: Nat, +ok: E8.Ok(ps), +fd: {B.first_taker(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(q), w))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(q), w)))), +ev: M.Yes(Nat.is_eq(U.load_at(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(q), w))), U.load_at(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v)))))) -> {have(o, q, z) == have(o, p, z) : Nat}:
  G.same_three(have(o, q, z), have(o, p, z), (%load_is(o, q, t, l, b, z, w) : M.Yes(Nat.is_eq(_, Nat.mul(3n, have(o, p, z))))
    (%load_is(o, p, t, l, b, z, v) : M.Yes(Nat.is_eq(U.load_at(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(q), w))), _))
      ev)))

# All between the least and the most, and these are equal.
def level(+o: En.Ore, +p: Three, +q: Three, +z: F.Z, +x: Three, +e: {have(o, q, z) == have(o, p, z) : Nat}, +a: T.Le(have(o, p, z), have(o, x, z)), +c: T.Le(have(o, x, z), have(o, q, z))) -> {have(o, p, z) == have(o, x, z) : Nat}:
  A.le_antisym(have(o, p, z), have(o, x, z), a, (%e : T.Le(have(o, x, z), _)
    c))

def why_stay_in(+o: En.Ore, +p: Three, +q: Three, +z: F.Z, +r: T.Le(1n+have(o, p, z), 10n), +s: T.Le(1n, have(o, q, z)), +e: {have(o, q, z) == have(o, p, z) : Nat}, +a: Lowest(o, p, z), +c: Highest(o, q, z)) -> Why(o, Stay{}, z):
  (+a1, +a2) = a
  (+a3, +a4) = a2
  (+c1, +c2) = c
  (+c3, +c4) = c2
  +er = {level(o, p, q, z, R{}, e, a1, c1) : {have(o, p, z) == have(o, R{}, z) : Nat}}
  +eh = {level(o, p, q, z, H{}, e, a3, c3) : {have(o, p, z) == have(o, H{}, z) : Nat}}
  +ee = {level(o, p, q, z, E{}, e, a4, c4) : {have(o, p, z) == have(o, E{}, z) : Nat}}
  (Equal.trans(Nat, have(o, R{}, z), have(o, p, z), have(o, H{}, z), Equal.sym(Nat, have(o, p, z), have(o, R{}, z), er), eh), (Equal.trans(Nat, have(o, R{}, z), have(o, p, z), have(o, E{}, z), Equal.sym(Nat, have(o, p, z), have(o, R{}, z), er), ee),
    ((%er : T.Le(1n, _)
      (%e : T.Le(1n, _)
        s)), (%er : T.Le(1n+_, 10n)
      r))))

def why_stay(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +p: Three, +v: Nat, +q: Three, +w: Nat, +ok: E8.Ok(ps), +fd: {B.first_taker(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(q), w))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(q), w)))), +ev: M.Yes(Nat.is_eq(U.load_at(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(q), w))), U.load_at(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v)))))) -> Why(o, Stay{}, z):
  +r = {room_of(o, t, l, b, k, z, rest, ps, p, v, q, w, ok, fd, ld, tk, gv) : M.Yes(Nat.is_lt(have(o, p, z), 10n))}
  why_stay_in(o, p, q, z, A.succ_le_of_lt(have(o, p, z), 10n, r), G.one_or(have(o, q, z), some_of(o, t, l, b, k, z, rest, ps, p, v, q, w, ok, fd, ld, tk, gv)), even(o, t, l, b, k, z, rest, ps, p, v, q, w, ok, fd, ld, tk, gv, ev), lowest(o, t, l, b, k, z, rest, ps, p, v, ok, fd, r), highest(o, t, l, b, k, z, rest, ps, q, w, ok, ld))

def case_of(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +now: U32, +full: U32, +out: B.Moved, +p: Three, +v: Nat, +q: Three, +w: Nat, +ok: E8.Ok(ps), +fd: {B.first_taker(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v))} : Maybe<&2, B.Stat>}, +ld: {B.last_giver(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(q), w))} : Maybe<&2, B.Stat>}, +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v)))), +gv: M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(q), w)))), +qs: +List<B.Partner>, how: ({qs == U.after(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o), None{}, None{}) : +List<B.Partner>} & U.Kept(E8.one(near(p), v), E8.one(near(q), w), P.parts(t, l), 8n, En.item(o), F.work_at(b, z, rest), now, full, qs, out)) |
    ({qs == U.after(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o), Some{U.partner_to(E8.one(near(q), w))}, Some{U.partner_to(E8.one(near(p), v))}) : +List<B.Partner>} & (Pu.Moving(E8.one(near(p), v), E8.one(near(q), w), P.parts(t, l), F.cells(b, z), 8n, En.item(o)) & Pu.Went(E8.one(near(p), v), E8.one(near(q), w), P.parts(t, l), k, 8n, En.item(o), F.work_at(b, z, rest), now, full, qs, out)))) -> Did(o, t, l, b, k, z, rest, ps, now, full, out):
  match how:
    case Inl{(+qe, (+ev, (tq, oe)))}:
      (Stay{}, (qs, ((%Equal.sym(+List<B.Partner>, qs, U.after(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o), None{}, None{}), qe) : E8.Ok(_)
        E8.ok_after(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o), None{}, None{}, ok)), (oe, why_stay(o, t, l, b, k, z, rest, ps, p, v, q, w, ok, fd, ld, tk, gv, ev)))))
    case Inr{(+qe, (+c, oe))}:
      (Go{p, q}, (qs, ((%Equal.sym(+List<B.Partner>, qs, U.after(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o), Some{E8.at(near(q))}, Some{E8.at(near(p))}), qe) : E8.Ok(_)
        E8.ok_after(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o), Some{E8.at(near(q))}, Some{E8.at(near(p))}, ok)), (Equal.trans(B.Moved, out, U.gone(E8.at(near(q)), En.item(o), now, full, qs, Pu.handed(P.parts(t, l), k, 8n, En.item(o), F.work_at(b, z, rest), E8.at(near(p)), E8.way(near(p)))), B.Moved{B.Lift{(now - full : U32), En.item(o), qs}, F.work_at(b, moved8(o, Go{p, q}, z), rest)}, oe, goes(o, p, q, t, l, b, k, z, rest, now, full, qs, room_of(o, t, l, b, k, z, rest, ps, p, v, q, w, ok, fd, ld, tk, gv), M.fst(T.Le(1n+have(o, p, z), have(o, q, z)), M.Both(T.Le(1n+have(o, p, z), 10n), M.Both(Lowest(o, p, z), Highest(o, q, z))), why_go(o, t, l, b, k, z, rest, ps, p, v, q, w, ok, fd, ld, tk, gv, c)))),
        why_go(o, t, l, b, k, z, rest, ps, p, v, q, w, ok, fd, ld, tk, gv, c)))))

# ---- Who it is ----

def Ends(+p: B.Partner, +q: B.Partner, +o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>) -> Type:
  (Pu.Found(p, q, ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o)) & (M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), p))) & M.Yes(B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), q))))) & (({qs == U.after(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o), None{}, None{}) : +List<B.Partner>} & U.Kept(p, q, P.parts(t, l), 8n, En.item(o), F.work_at(b, z, rest), now, full, qs, out)) |
    ({qs == U.after(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o), Some{U.partner_to(q)}, Some{U.partner_to(p)}) : +List<B.Partner>} & (Pu.Moving(p, q, P.parts(t, l), F.cells(b, z), 8n, En.item(o)) & Pu.Went(p, q, P.parts(t, l), k, 8n, En.item(o), F.work_at(b, z, rest), now, full, qs, out))))

def open(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +p: Three, +v: Nat, +q: Three, +w: Nat, +ok: E8.Ok(ps), x: Ends(E8.one(near(p), v), E8.one(near(q), w), o, t, l, b, k, z, rest, ps, now, full, out, qs)) -> Did(o, t, l, b, k, z, rest, ps, now, full, out):
  (x1, how) = x
  (+fo, x2) = x1
  (tk, gv) = x2
  case_of(o, t, l, b, k, z, rest, ps, now, full, out, p, v, q, w, ok, M.fst({B.first_taker(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v))} : Maybe<&2, B.Stat>}, {B.last_giver(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(q), w))} : Maybe<&2, B.Stat>}, fo), M.snd({B.first_taker(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(p), v))} : Maybe<&2, B.Stat>}, {B.last_giver(U.sorted(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))) == Some{U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(q), w))} : Maybe<&2, B.Stat>}, fo), tk, gv, qs, how)

def no_taker(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +v: Nat, +q: B.Partner, x: Ends(E8.one(E8.P{}, v), q, o, t, l, b, k, z, rest, ps, now, full, out, qs)) -> Empty:
  (x1, how) = x
  (fo, x2) = x1
  (tk, gv) = x2
  A.true_false(Equal.trans(Bool, True{}, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(E8.P{}, v))), False{}, Equal.sym(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(E8.P{}, v))), True{}, tk), end_takes(o, t, l, b, z, v)))

def no_giver(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +p: B.Partner, +w: Nat, x: Ends(p, E8.one(E8.P{}, w), o, t, l, b, k, z, rest, ps, now, full, out, qs)) -> Empty:
  (x1, how) = x
  (fo, x2) = x1
  (tk, gv) = x2
  A.true_false(Equal.trans(Bool, True{}, B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(E8.P{}, w))), False{}, Equal.sym(Bool, B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(E8.P{}, w))), True{}, gv), end_gives(o, t, l, b, z, w)))

def kinds(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, m: E8.Near, n: E8.Near, +v: Nat, +w: Nat, +ok: E8.Ok(ps), x: Ends(E8.one(m, v), E8.one(n, w), o, t, l, b, k, z, rest, ps, now, full, out, qs)) -> Did(o, t, l, b, k, z, rest, ps, now, full, out):
  match m n:
    case E8.R{} E8.R{}:
      open(o, t, l, b, k, z, rest, ps, now, full, out, qs, R{}, v, R{}, w, ok, x)
    case E8.R{} E8.H{}:
      open(o, t, l, b, k, z, rest, ps, now, full, out, qs, R{}, v, H{}, w, ok, x)
    case E8.R{} E8.E{}:
      open(o, t, l, b, k, z, rest, ps, now, full, out, qs, R{}, v, E{}, w, ok, x)
    case E8.R{} E8.P{}:
      Empty.absurd(Did(o, t, l, b, k, z, rest, ps, now, full, out), no_giver(o, t, l, b, k, z, rest, ps, now, full, out, qs, E8.one(E8.R{}, v), w, x))
    case E8.H{} E8.R{}:
      open(o, t, l, b, k, z, rest, ps, now, full, out, qs, H{}, v, R{}, w, ok, x)
    case E8.H{} E8.H{}:
      open(o, t, l, b, k, z, rest, ps, now, full, out, qs, H{}, v, H{}, w, ok, x)
    case E8.H{} E8.E{}:
      open(o, t, l, b, k, z, rest, ps, now, full, out, qs, H{}, v, E{}, w, ok, x)
    case E8.H{} E8.P{}:
      Empty.absurd(Did(o, t, l, b, k, z, rest, ps, now, full, out), no_giver(o, t, l, b, k, z, rest, ps, now, full, out, qs, E8.one(E8.H{}, v), w, x))
    case E8.E{} E8.R{}:
      open(o, t, l, b, k, z, rest, ps, now, full, out, qs, E{}, v, R{}, w, ok, x)
    case E8.E{} E8.H{}:
      open(o, t, l, b, k, z, rest, ps, now, full, out, qs, E{}, v, H{}, w, ok, x)
    case E8.E{} E8.E{}:
      open(o, t, l, b, k, z, rest, ps, now, full, out, qs, E{}, v, E{}, w, ok, x)
    case E8.E{} E8.P{}:
      Empty.absurd(Did(o, t, l, b, k, z, rest, ps, now, full, out), no_giver(o, t, l, b, k, z, rest, ps, now, full, out, qs, E8.one(E8.E{}, v), w, x))
    case E8.P{} E8.R{}:
      Empty.absurd(Did(o, t, l, b, k, z, rest, ps, now, full, out), no_taker(o, t, l, b, k, z, rest, ps, now, full, out, qs, v, E8.one(E8.R{}, w), x))
    case E8.P{} E8.H{}:
      Empty.absurd(Did(o, t, l, b, k, z, rest, ps, now, full, out), no_taker(o, t, l, b, k, z, rest, ps, now, full, out, qs, v, E8.one(E8.H{}, w), x))
    case E8.P{} E8.E{}:
      Empty.absurd(Did(o, t, l, b, k, z, rest, ps, now, full, out), no_taker(o, t, l, b, k, z, rest, ps, now, full, out, qs, v, E8.one(E8.E{}, w), x))
    case E8.P{} E8.P{}:
      Empty.absurd(Did(o, t, l, b, k, z, rest, ps, now, full, out), no_taker(o, t, l, b, k, z, rest, ps, now, full, out, qs, v, E8.one(E8.P{}, w), x))

def whoever(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +now: U32, +full: U32, +out: B.Moved, +qs: +List<B.Partner>, +p: B.Partner, +q: B.Partner, +ok: E8.Ok(ps), n: E8.Named(p), m: E8.Named(q), x: Ends(p, q, o, t, l, b, k, z, rest, ps, now, full, out, qs)) -> Did(o, t, l, b, k, z, rest, ps, now, full, out):
  (+i, n1) = n
  (+v, n2) = n1
  (+j, m1) = m
  (+w, m2) = m1
  kinds(o, t, l, b, k, z, rest, ps, now, full, out, qs, i, j, v, w, ok, (%n2 : Ends(_, E8.one(j, w), o, t, l, b, k, z, rest, ps, now, full, out, qs)
    (%m2 : Ends(p, _, o, t, l, b, k, z, rest, ps, now, full, out, qs)
      x)))

law eight_ore:
  for +o: En.Ore
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +k: B.Tick
  for +z: F.Z
  for +rest: +List<Nat>
  for +ps: +List<B.Partner>
  for +now: U32
  for +full: U32
  for +out: B.Moved
  for +ok: E8.Ok(ps)
  for x: Pu.Pulled(ps, P.parts(t, l), k, 8n, En.item(o), F.work_at(b, z, rest), now, full, out)
  Did(o, t, l, b, k, z, rest, ps, now, full, out)

def eight_ore(o, t, l, b, k, z, rest, ps, now, full, out, ok, x):
  (+p, x1) = x
  (+q, x2) = x1
  (+qs, x3) = x2
  (of, x4) = x3
  (op, oq) = of
  (ta, x5) = x4
  (fo, how) = x5
  +al = {M.fst(M.Yes(E8.all(ps)), M.Both(M.Yes(E8.there(E8.R{}, ps)), M.Both(M.Yes(E8.there(E8.H{}, ps)), M.Yes(E8.there(E8.E{}, ps)))), ok) : M.Yes(E8.all(ps))}
  whoever(o, t, l, b, k, z, rest, ps, now, full, out, qs, p, q, ok, E8.named(p, ps, al, op), E8.named(q, ps, al, oq), ((fo, ta), how))

# ---- Nothing with silicon ----

def no_silicon(m: E8.Near, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +u: Nat) -> M.No(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 8n, M.Silicon{}, E8.one(m, u)))):
  match m:
    case E8.R{}:
      {==}
    case E8.H{}:
      {==}
    case E8.E{}:
      {==}
    case E8.P{}:
      shut(Nat.is_lt(Nat.add(F.k_n(F.z_p(z)), 0n), 10n), B.Stock{F.k_n(F.z_p(z)), 0n, 1n, F.k_take(F.z_p(z)), F.k_turn(F.z_p(z)), Nil{}, 0n, False{}})

def silicon_named(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +p: B.Partner, n: E8.Named(p), +tk: M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 8n, M.Silicon{}, p)))) -> Empty:
  (+i, n1) = n
  (+v, n2) = n1
  A.true_false(Equal.trans(Bool, True{}, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 8n, M.Silicon{}, E8.one(i, v))), False{}, Equal.sym(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 8n, M.Silicon{}, E8.one(i, v))), True{}, (%n2 : M.Yes(B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 8n, M.Silicon{}, _)))
    tk)), no_silicon(i, t, l, b, z, v)))

law eight_silicon:
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +k: B.Tick
  for +z: F.Z
  for +rest: +List<Nat>
  for +ps: +List<B.Partner>
  for +now: U32
  for +full: U32
  for +out: B.Moved
  for +ok: E8.Ok(ps)
  for x: Pu.Pulled(ps, P.parts(t, l), k, 8n, M.Silicon{}, F.work_at(b, z, rest), now, full, out)
  Empty

def eight_silicon(t, l, b, k, z, rest, ps, now, full, out, ok, x):
  (+p, x1) = x
  (+q, x2) = x1
  (qs, x3) = x2
  (of, x4) = x3
  (op, oq) = of
  (ta, x5) = x4
  (tk, gv) = ta
  silicon_named(t, l, b, z, p, E8.named(p, ps, M.fst(M.Yes(E8.all(ps)), M.Both(M.Yes(E8.there(E8.R{}, ps)), M.Both(M.Yes(E8.there(E8.H{}, ps)), M.Yes(E8.there(E8.E{}, ps)))), ok), op), tk)

# ---- When it can't move ----

# What x holds is none, or y has no room.
def Idle(+o: En.Ore, +x: Three, +y: Three, +z: F.Z) -> Data:
  St.OneOf({have(o, x, z) == 0n : Nat}, T.Le(10n, have(o, y, z)))

def bare3(+o: En.Ore, +x: Three, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +u: Nat) -> B.Stat:
  E8.bare(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(x), u))

def bare_takes(+o: En.Ore, +x: Three, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +u: Nat, +e: M.Yes(Nat.is_lt(have(o, x, z), 10n))) -> M.Yes(B.takes_of(bare3(o, x, t, l, b, z, u))):
  Equal.trans(Bool, B.takes_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(x), u))), Nat.is_lt(have(o, x, z), 10n), True{}, takes_is(o, x, t, l, b, z, u), e)

def bare_gives(+o: En.Ore, +x: Three, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +u: Nat, +e: M.Yes(Li.some(have(o, x, z)))) -> M.Yes(B.gives_of(bare3(o, x, t, l, b, z, u))):
  Equal.trans(Bool, B.gives_of(U.look(P.parts(t, l), F.cells(b, z), 8n, En.item(o), E8.one(near(x), u))), Li.some(have(o, x, z)), True{}, gives_is(o, x, t, l, b, z, u), e)

def spot(s: B.Stat) -> Nat:
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      to

def apart(x: Three, y: Three, +n: {Nat.is_eq(E8.at(near(x)), E8.at(near(y))) == False{} : Bool}, +o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +u: Nat, +v: Nat, e: {bare3(o, y, t, l, b, z, v) == bare3(o, x, t, l, b, z, u) : B.Stat}) -> Empty:
  A.true_false(Equal.trans(Bool, True{}, Nat.is_eq(E8.at(near(x)), E8.at(near(y))), False{}, Equal.sym(Bool, Nat.is_eq(E8.at(near(x)), E8.at(near(y))), True{}, A.is_eq_of_eq(E8.at(near(x)), E8.at(near(y)),
    Equal.sym(Nat, E8.at(near(y)), E8.at(near(x)), Equal.cong(B.Stat, Nat, s => spot(s), bare3(o, y, t, l, b, z, v), bare3(o, x, t, l, b, z, u), e)))), n))

def idle_no(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +x: Three, +y: Three, +n: {Nat.is_eq(E8.at(near(x)), E8.at(near(y))) == False{} : Bool}, +c: M.No(U.can(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))), +a: M.Yes(Li.some(have(o, x, z))), +r: M.Yes(Nat.is_lt(have(o, y, z), 10n)), sx: E8.Seen(near(x), ps), sy: E8.Seen(near(y), ps)) -> Empty:
  (+u, m) = sx
  (+v, j) = sy
  A.true_false(Equal.trans(Bool, True{}, U.can(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o)), False{}, Equal.sym(Bool, U.can(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o)), True{},
    E8.could(bare3(o, y, t, l, b, z, v), bare3(o, x, t, l, b, z, u), B.stats(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o)), False{}, False{}, e => apart(x, y, n, o, t, l, b, z, u, v, e),
      E8.among(E8.one(near(y), v), ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o), j), E8.among(E8.one(near(x), u), ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o), m), bare_takes(o, y, t, l, b, z, v, r), bare_gives(o, x, t, l, b, z, u, a))), c))

def idle_or(d: Bool, f: Bool, +o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +ps: +List<B.Partner>, +x: Three, +y: Three, +n: {Nat.is_eq(E8.at(near(x)), E8.at(near(y))) == False{} : Bool}, +ok: E8.Ok(ps), +c: M.No(U.can(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o))), +a: {Li.some(have(o, x, z)) == d : Bool}, +r: {Nat.is_lt(have(o, y, z), 10n) == f : Bool}) -> Idle(o, x, y, z):
  match d f:
    case False{} _:
      Inl{G.none_of(have(o, x, z), a)}
    case True{} False{}:
      Inr{A.le_of_lt_false(have(o, y, z), 10n, r)}
    case True{} True{}:
      Empty.absurd(Idle(o, x, y, z), idle_no(o, t, l, b, k, z, rest, ps, x, y, n, c, a, r, E8.seen(near(x), ps, has3(x, ps, ok)), E8.seen(near(y), ps, has3(y, ps, ok))))

law eight_idle:
  for +o: En.Ore
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +k: B.Tick
  for +z: F.Z
  for +rest: +List<Nat>
  for +ps: +List<B.Partner>
  for +x: Three
  for +y: Three
  for +n: {Nat.is_eq(E8.at(near(x)), E8.at(near(y))) == False{} : Bool}
  for +ok: E8.Ok(ps)
  for +c: M.No(U.can(ps, P.parts(t, l), F.cells(b, z), 8n, En.item(o)))
  Idle(o, x, y, z)

def eight_idle(o, t, l, b, k, z, rest, ps, x, y, n, ok, c):
  idle_or(Li.some(have(o, x, z)), Nat.is_lt(have(o, y, z), 10n), o, t, l, b, k, z, rest, ps, x, y, n, ok, c, {==}, {==})
