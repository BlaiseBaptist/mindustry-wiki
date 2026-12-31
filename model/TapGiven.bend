# From a print with an unset unloader on an outlet, beside smelters with at most two other unloaders each:
# the luck and the places that TapSetup asks for. Mostly LeakSpots and LeakGiven again; the lists of LeakSeats
# leave one smelter out, and here that place is the belt o, so none is left out.
import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Flow.bend as W
import ./Game.bend as Game
import ./Handover.bend as H
import ./Law.bend as Law
import ./LeakFeeds.bend as Fe
import ./LeakGroup.bend as G
import ./LeakHollow.bend as Ho
import ./LeakLists.bend as LL
import ./LeakMate.bend as J
import ./LeakMates.bend as Q
import ./LeakMouth.bend as Mo
import ./LeakNear.bend as N
import ./LeakParts.bend as Pa
import ./LeakPick.bend as K
import ./LeakPlace.bend as L
import ./LeakSeats.bend as Z
import ./LeakRing.bend as Ri
import ./LeakSetup.bend as Se
import ./LeakGiven.bend as Gi
import ./LeakSpots.bend as X
import ./TapSetup.bend as TS
import ./LeakStill.bend as R
import ./LeakVisit.bend as V
import ./LeakWhole.bend as Wh
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Slope.bend as Sl
import ./Rate.bend as Rate
import ./SharedSize.bend as S
import ./Timing.bend as T
import ./Tight.bend as Ti


def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- The conditions ----

# No plastanium conveyor of the print stands beside tk.
def soft_by(qs: +List<B.Tile>, +tk: B.Tile) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{+q, r}:
      Bool.not(W.touched(B.touching(tk, q)) && B.stack_block(B.block_of(q))) && soft_by(r, tk)

# How many of the first n blocks are unloaders that touch smelter q.
def lifts(qs: +List<B.Tile>, +p: Nat, +n: Nat, +q: B.Tile) -> Nat:
  match qs:
    case Nil{}:
      0n
    case Con{+u, r}:
      Nat.add(PF.bit((W.is_unl(B.block_of(u)) && Nat.is_lt(p, n)) && W.touched(B.touching(u, q))), lifts(r, 1n+p, n, q))

# At most three unloaders, tk among them, stand at each smelter beside tk (us: all blocks, n of them the print's).
def few_by(qs: +List<B.Tile>, +us: +List<B.Tile>, +n: Nat, +tk: B.Tile) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{+q, r}:
      (Bool.not(PF.sm(q) && W.touched(B.touching(tk, q))) || Nat.is_le(lifts(us, 0n, n, q), 3n)) && few_by(r, us, n, tk)

# An outlet of the print starts at tk.
def Spot(+os: +List<P.Outlet>, +tk: B.Tile) -> Type:
  &x: Nat -> (&y: Nat -> (Yes(C.over_link(tk, C.port_cell(x, y))) & Yes(Nat.is_le(1n, S.outs_at(os, x, y)))))

# tk is an unloader set to nothing.
def unset(m: Maybe<&2, M.Item>) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{x}:
      False{}

def Tap(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +i: Nat, +ti: B.Tile, +k: Nat, +tk: B.Tile) -> Type:
  ((C.At(B.shift(T), i, ti) & Yes(PF.sm(ti))) & (C.At(B.shift(T), k, tk) & (Yes(W.is_unl(B.block_of(tk))) & (Yes(unset(B.set_of(tk))) & Spot(Os, tk))))) &
    (Yes(few_by(B.shift(T), C.ground(T, I, Os), B.tlen(B.shift(T)), tk)) & (Yes(soft_by(B.shift(T), tk)) & Yes(W.touched(B.touching(tk, ti)))))

# An unset unloader on an outlet touches a smelter; beside it no plastanium conveyor, and
# only smelters with at most two other unloaders.
def Taps(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>) -> Type:
  &i: Nat -> (&ti: B.Tile -> (&k: Nat -> (&tk: B.Tile -> Tap(T, I, Os, i, ti, k, tk))))

def Tapped(d: B.Design) -> Type:
  match d:
    case B.Design{B.Layout{w, h, +T}, +I, +Os, grid}:
      Taps(T, I, Os)

def imply(a: Bool, b: Bool, +h: Yes(Bool.not(a) || b), +y: Yes(a)) -> Yes(b):
  match a:
    case True{}:
      h
    case False{}:
      Empty.absurd(Yes(b), M.clash(y))

def few_get(qs: +List<B.Tile>, m: Nat, +us: +List<B.Tile>, +n: Nat, +tk: B.Tile, +q: B.Tile, +e: C.At(qs, m, q), +h: Yes(few_by(qs, us, n, tk)), +y: Yes(PF.sm(q) && W.touched(B.touching(tk, q)))) -> Yes(Nat.is_le(lifts(us, 0n, n, q), 3n)):
  match qs m:
    case Nil{} +m:
      W.get_nil(m, q, Yes(Nat.is_le(lifts(us, 0n, n, q), 3n)), e)
    case Con{+u, +r} 0n:
      imply(PF.sm(q) && W.touched(B.touching(tk, q)), Nat.is_le(lifts(us, 0n, n, q), 3n), (%W.tile_same(u, q, e) : Yes(Bool.not(PF.sm(_) && W.touched(B.touching(tk, _))) || Nat.is_le(lifts(us, 0n, n, _), 3n))
        M.left(Bool.not(PF.sm(u) && W.touched(B.touching(tk, u))) || Nat.is_le(lifts(us, 0n, n, u), 3n), few_by(r, us, n, tk), h)), y)
    case Con{+u, +r} 1n++m:
      few_get(r, m, us, n, tk, q, e, M.right(Bool.not(PF.sm(u) && W.touched(B.touching(tk, u))) || Nat.is_le(lifts(us, 0n, n, u), 3n), few_by(r, us, n, tk), h), y)

# ---- At most two others at a smelter ----

def mate_lift(+u: B.Tile, +p: Nat, +n: Nat, +k: Nat, +q: B.Tile, +h: Yes(Z.mate(u, p, n, k, q))) -> Yes((W.is_unl(B.block_of(u)) && Nat.is_lt(p, n)) && W.touched(B.touching(u, q))):
  +a = {W.is_unl(B.block_of(u)) && Nat.is_lt(p, n) : Bool}
  +c = {W.touched(B.touching(u, q)) : Bool}
  Pl.and_i(a, c, M.left(a, c && Bool.not(Nat.is_eq(p, k)), h), M.left(c, Bool.not(Nat.is_eq(p, k)), M.right(a, c && Bool.not(Nat.is_eq(p, k)), h)))

def k_lift(+ts: +List<B.Tile>, +u: B.Tile, +p: Nat, +n: Nat, +k: Nat, +tk: B.Tile, +q: B.Tile, +eu: C.At(ts, p, u), +ek: C.At(ts, k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +kn: Yes(Nat.is_lt(k, n)), +t: Yes(W.touched(B.touching(tk, q))), +y: Yes(Nat.is_eq(p, k))) -> Yes((W.is_unl(B.block_of(u)) && Nat.is_lt(p, n)) && W.touched(B.touching(u, q))):
  +e = {M.nat_sound(p, k, y) : {p == k : Nat}}
  %Equal.sym(B.Tile, u, tk, L.same_at(ts, p, k, u, tk, e, eu, ek)) : Yes((W.is_unl(B.block_of(_)) && Nat.is_lt(p, n)) && W.touched(B.touching(_, q)))
  %Equal.sym(Nat, p, k, e) : Yes((W.is_unl(B.block_of(tk)) && Nat.is_lt(_, n)) && W.touched(B.touching(tk, q)))
  Pl.and_i(W.is_unl(B.block_of(tk)) && Nat.is_lt(k, n), W.touched(B.touching(tk, q)), Pl.and_i(W.is_unl(B.block_of(tk)), Nat.is_lt(k, n), uk, kn), t)

def count_all(qs: +List<B.Tile>, +ts: +List<B.Tile>, +n: Nat, +k: Nat, +tk: B.Tile, +ek: C.At(ts, k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +kn: Yes(Nat.is_lt(k, n)), +q: B.Tile, +t: Yes(W.touched(B.touching(tk, q))), +p: Nat, +e: {H.skip(p, ts) == qs : +List<B.Tile>}) ->
    Yes(Nat.is_le(Nat.add(List.length(&2, Nat, Z.us_of(qs, p, n, k, q)), Ri.seen(qs, p, k)), lifts(qs, p, n, q))):
  match qs:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      Ri.count_step(Z.mate(u, p, n, k, q), Nat.is_eq(p, k), (W.is_unl(B.block_of(u)) && Nat.is_lt(p, n)) && W.touched(B.touching(u, q)), p, Z.us_of(r, 1n+p, n, k, q), Ri.seen(r, 1n+p, k), lifts(r, 1n+p, n, q),
        Ri.imp(Z.mate(u, p, n, k, q), (W.is_unl(B.block_of(u)) && Nat.is_lt(p, n)) && W.touched(B.touching(u, q)), +h => mate_lift(u, p, n, k, q, h)),
        Ri.imp(Nat.is_eq(p, k), (W.is_unl(B.block_of(u)) && Nat.is_lt(p, n)) && W.touched(B.touching(u, q)), +y => k_lift(ts, u, p, n, k, tk, q, W.head_tile(p, u, r, ts, e), ek, uk, kn, t, y)),
        Ri.not_both(W.is_unl(B.block_of(u)) && Nat.is_lt(p, n), W.touched(B.touching(u, q)), Nat.is_eq(p, k)),
        count_all(r, ts, n, k, tk, ek, uk, kn, q, t, 1n+p, W.tail_tiles(p, u, r, ts, e)))

def two_most(+ts: +List<B.Tile>, +n: Nat, +k: Nat, +tk: B.Tile, +ek: C.At(ts, k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +kn: Yes(Nat.is_lt(k, n)), +q: B.Tile, +t: Yes(W.touched(B.touching(tk, q))), +w: Yes(Nat.is_le(lifts(ts, 0n, n, q), 3n))) -> T.Le(List.length(&2, Nat, Z.us_of(ts, 0n, n, k, q)), 2n):
  +x = {List.length(&2, Nat, Z.us_of(ts, 0n, n, k, q)) : Nat}
  +a = {A.le_trans(Nat.add(x, 1n), Nat.add(x, Ri.seen(ts, 0n, k)), 3n, A.add_le_add_l(x, 1n, Ri.seen(ts, 0n, k), Ri.seen_one(ts, k, 0n, k, tk, ek, A.add_zero(k))), A.le_trans(Nat.add(x, Ri.seen(ts, 0n, k)), lifts(ts, 0n, n, q), 3n, count_all(ts, ts, n, k, tk, ek, uk, kn, q, t, 0n, {==}), w)) : Yes(Nat.is_le(Nat.add(x, 1n), 3n))}
  (%A.add_comm(x, 1n) : Yes(Nat.is_le(_, 3n))
    a)

def pinned(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +on: +List<Bool>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +i: Nat, +le: Yes(few_by(B.shift(T), C.ground(T, I, Os), B.tlen(B.shift(T)), tk)), +j: Nat, +q: B.Tile, +eq: C.At(C.ground(T, I, Os), j, q), +h: Yes(Z.server(q, j, i, tk))) -> G.Pinned(j, Z.us_of(C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), k, q), k, C.site_parts(C.ground(T, I, Os), on)):
  +s = {Ri.server_at(T, j, i, q, tk, h) : Yes(PF.sm(q))}
  +t = {M.left(W.touched(B.touching(tk, q)), PF.sm(q) && Bool.not(Nat.is_eq(j, i)), h) : Yes(W.touched(B.touching(tk, q)))}
  +ow = {Z.at_in(C.At(B.shift(T), j, q), Yes(Nat.is_lt(j, B.tlen(B.shift(T)))), Z.sm_own(T, j, q, s, Z.seat(T, I, Os, w, j, q, eq))) : C.At(B.shift(T), j, q)}
  +gk = {C.in_site(T, I, Os, k, tk, ek) : C.At(C.ground(T, I, Os), k, tk)}
  +lw = {few_get(B.shift(T), j, C.ground(T, I, Os), B.tlen(B.shift(T)), tk, q, ow, le, Pl.and_i(PF.sm(q), W.touched(B.touching(tk, q)), s, t)) : Yes(Nat.is_le(lifts(C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), q), 3n))}
  ((Ri.fit_all(C.ground(T, I, Os), C.ground(T, I, Os), on, B.tlen(B.shift(T)), k, j, q, eq, s, 0n, {==}), two_most(C.ground(T, I, Os), B.tlen(B.shift(T)), k, tk, gk, uk, C.at_short(B.shift(T), k, tk, ek), q, t, lw)),
    (Z.oven_at(C.ground(T, I, Os), on, j, q, eq, s), Pl.refute(Nat.is_eq(k, j), +y => Z.sm_no_unl(B.block_of(q), s, (%L.same_at(C.ground(T, I, Os), k, j, tk, q, M.nat_sound(k, j, y), gk, eq) : Yes(W.is_unl(B.block_of(_)))
      uk)))))

def pins(qs: +List<B.Tile>, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +on: +List<Bool>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +i: Nat, +le: Yes(few_by(B.shift(T), C.ground(T, I, Os), B.tlen(B.shift(T)), tk)), +j: Nat, +e: {H.skip(j, C.ground(T, I, Os)) == qs : +List<B.Tile>}) -> G.Pins(Z.js_of(qs, j, C.ground(T, I, Os), B.tlen(B.shift(T)), i, k, tk), k, C.site_parts(C.ground(T, I, Os), on)):
  match qs:
    case Nil{}:
      Unit{}
    case Con{+q, +r}:
      Ri.pins_put(Z.server(q, j, i, tk), j, Z.us_of(C.ground(T, I, Os), 0n, B.tlen(B.shift(T)), k, q), Z.js_of(r, 1n+j, C.ground(T, I, Os), B.tlen(B.shift(T)), i, k, tk), k, C.site_parts(C.ground(T, I, Os), on), +h => pinned(T, I, Os, w, on, k, tk, ek, uk, i, le, j, q, W.head_tile(j, q, r, C.ground(T, I, Os), e), h),
        pins(r, T, I, Os, w, on, k, tk, ek, uk, i, le, 1n+j, W.tail_tiles(j, q, r, C.ground(T, I, Os), e)))

def soft_if(a: Bool, b: Bool, +h: Yes(Bool.not(a && b)), +t: Yes(a)) -> No(b):
  match a b:
    case True{} True{}:
      Empty.absurd(No(True{}), M.clash(h))
    case True{} False{}:
      {==}
    case False{} b:
      Empty.absurd(No(b), M.clash(t))

def soft_get(qs: +List<B.Tile>, m: Nat, +tk: B.Tile, +q: B.Tile, +e: C.At(qs, m, q), +h: Yes(soft_by(qs, tk)), +t: Yes(W.touched(B.touching(tk, q)))) -> No(B.stack_block(B.block_of(q))):
  match qs m:
    case Nil{} +m:
      W.get_nil(m, q, No(B.stack_block(B.block_of(q))), e)
    case Con{+u, +r} 0n:
      soft_if(W.touched(B.touching(tk, q)), B.stack_block(B.block_of(q)), (%W.tile_same(u, q, e) : Yes(Bool.not(W.touched(B.touching(tk, _)) && B.stack_block(B.block_of(_))))
        M.left(Bool.not(W.touched(B.touching(tk, u)) && B.stack_block(B.block_of(u))), soft_by(r, tk), h)), t)
    case Con{+u, +r} 1n++m:
      soft_get(r, m, tk, q, e, M.right(Bool.not(W.touched(B.touching(tk, u)) && B.stack_block(B.block_of(u))), soft_by(r, tk), h), t)

def soft(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +j: Nat, +q: B.Tile, +tk: B.Tile, +hu: Yes(soft_by(B.shift(T), tk)), +t: Yes(W.touched(B.touching(tk, q))), s: Z.Seat(T, j, q)) -> No(B.stack_block(B.block_of(q))):
  match s:
    case Inl{z}:
      soft_get(B.shift(T), j, tk, q, Z.at_in(C.At(B.shift(T), j, q), Yes(Nat.is_lt(j, B.tlen(B.shift(T)))), z), hu, t)
    case Inr{h}:
      Z.dull_stack(B.block_of(q), h)

# ---- Each neighbour has its place ----

def known_sm(b: Bool, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +on: +List<Bool>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +i: Nat, +hu: Yes(soft_by(B.shift(T), tk)), +o: Nat, +j: Nat, +q: B.Tile, +eq: C.At(C.ground(T, I, Os), j, q), +nj: No(Nat.is_eq(j, o)), +ni: No(Nat.is_eq(j, i)), +t: Yes(W.touched(B.touching(tk, q))), +e: {PF.sm(q) == b : Bool}) -> Yes(R.mated(Z.js_of(C.ground(T, I, Os), 0n, C.ground(T, I, Os), B.tlen(B.shift(T)), i, k, tk), j) || (J.member(Z.xs_of(C.ground(T, I, Os), 0n, o, tk), j) && R.unstacked(List.get(&2, B.Part, C.site_parts(C.ground(T, I, Os), on), j)))):
  match b:
    case True{}:
      PF.or_l(R.mated(Z.js_of(C.ground(T, I, Os), 0n, C.ground(T, I, Os), B.tlen(B.shift(T)), i, k, tk), j), J.member(Z.xs_of(C.ground(T, I, Os), 0n, o, tk), j) && R.unstacked(List.get(&2, B.Part, C.site_parts(C.ground(T, I, Os), on), j)), (%A.add_zero(j) : Yes(R.mated(Z.js_of(C.ground(T, I, Os), 0n, C.ground(T, I, Os), B.tlen(B.shift(T)), i, k, tk), _))
        Z.js_has(C.ground(T, I, Os), j, 0n, C.ground(T, I, Os), B.tlen(B.shift(T)), i, k, tk, q, eq, (%Equal.sym(Nat, Nat.add(j, 0n), j, A.add_zero(j)) : Yes(Z.server(q, _, i, tk))
          Pl.and_i(W.touched(B.touching(tk, q)), PF.sm(q) && Bool.not(Nat.is_eq(j, i)), t, Pl.and_i(PF.sm(q), Bool.not(Nat.is_eq(j, i)), e, N.not_no(Nat.is_eq(j, i), ni)))))))
    case False{}:
      PF.or_r(R.mated(Z.js_of(C.ground(T, I, Os), 0n, C.ground(T, I, Os), B.tlen(B.shift(T)), i, k, tk), j), J.member(Z.xs_of(C.ground(T, I, Os), 0n, o, tk), j) && R.unstacked(List.get(&2, B.Part, C.site_parts(C.ground(T, I, Os), on), j)), Pl.and_i(J.member(Z.xs_of(C.ground(T, I, Os), 0n, o, tk), j), R.unstacked(List.get(&2, B.Part, C.site_parts(C.ground(T, I, Os), on), j)), (%A.add_zero(j) : Yes(J.member(Z.xs_of(C.ground(T, I, Os), 0n, o, tk), _))
        Z.xs_has(C.ground(T, I, Os), j, 0n, o, tk, q, eq, (%Equal.sym(Nat, Nat.add(j, 0n), j, A.add_zero(j)) : Yes(Z.other(q, _, o, tk))
          Pl.and_i(W.touched(B.touching(tk, q)), Bool.not(PF.sm(q)) && Bool.not(Nat.is_eq(j, o)), t, Pl.and_i(Bool.not(PF.sm(q)), Bool.not(Nat.is_eq(j, o)), N.not_no(PF.sm(q), e), N.not_no(Nat.is_eq(j, o), nj)))))),
        Z.loose_at(C.ground(T, I, Os), on, j, q, eq, soft(T, I, Os, j, q, tk, hu, t, Z.seat(T, I, Os, w, j, q, eq)))))

def roles_all(qs: +List<B.Tile>, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +on: +List<Bool>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +i: Nat, +hu: Yes(soft_by(B.shift(T), tk)), +o: Nat, +j: Nat, +lt: Yes(Nat.is_lt(o, j)), +e: {H.skip(j, C.ground(T, I, Os)) == qs : +List<B.Tile>}) -> Yes(R.roles(B.ranks.go(X.raws(qs, j, o, tk), X.raws(C.ground(T, I, Os), 0n, o, tk)), i, Z.js_of(C.ground(T, I, Os), 0n, C.ground(T, I, Os), B.tlen(B.shift(T)), o, k, tk), Z.xs_of(C.ground(T, I, Os), 0n, o, tk), C.site_parts(C.ground(T, I, Os), on))):
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      +nj = {N.lt_no(o, j, lt, Nat.is_eq(j, o), {==}) : No(Nat.is_eq(j, o))}
      X.roles_put(B.touching(tk, q), Nat.is_eq(j, o), j, B.near(r, 1n+j, tk), X.marks(r, 1n+j, o, tk), X.raws(C.ground(T, I, Os), 0n, o, tk), i, Z.js_of(C.ground(T, I, Os), 0n, C.ground(T, I, Os), B.tlen(B.shift(T)), o, k, tk), Z.xs_of(C.ground(T, I, Os), 0n, o, tk), C.site_parts(C.ground(T, I, Os), on), nj, +t => PF.or_r(Nat.is_eq(j, i), R.mated(Z.js_of(C.ground(T, I, Os), 0n, C.ground(T, I, Os), B.tlen(B.shift(T)), o, k, tk), j) || (J.member(Z.xs_of(C.ground(T, I, Os), 0n, o, tk), j) && R.unstacked(List.get(&2, B.Part, C.site_parts(C.ground(T, I, Os), on), j))), known_sm(PF.sm(q), T, I, Os, w, on, k, tk, ek, uk, o, hu, o, j, q, W.head_tile(j, q, r, C.ground(T, I, Os), e), nj, nj, t, {==})),
        roles_all(r, T, I, Os, w, on, k, tk, ek, uk, i, hu, o, 1n+j, A.lt_le_trans(o, j, 1n+j, lt, A.le_succ(j)), W.tail_tiles(j, q, r, C.ground(T, I, Os), e)))

def places_all(qs: +List<B.Tile>, m: Nat, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +on: +List<Bool>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +i: Nat, +hu: Yes(soft_by(B.shift(T), tk)), +o: Nat, +ot: B.Tile, +S: Game.Rot, +tt: {B.touching(tk, ot) == Some{S} : Maybe<&2, Game.Rot>}, +pa: Yes(Nat.is_lt(0n, B.below(X.raws(C.ground(T, I, Os), 0n, o, tk), 1n))), +j: Nat, +e: {H.skip(j, C.ground(T, I, Os)) == qs : +List<B.Tile>}, +em: C.At(qs, m, ot), +ej: {Nat.add(m, j) == o : Nat}) ->
    R.Places(B.ranks.go(X.raws(qs, j, o, tk), X.raws(C.ground(T, I, Os), 0n, o, tk)), i, o, S, A.pred(B.below(X.raws(C.ground(T, I, Os), 0n, o, tk), 1n)), Z.js_of(C.ground(T, I, Os), 0n, C.ground(T, I, Os), B.tlen(B.shift(T)), o, k, tk), Z.xs_of(C.ground(T, I, Os), 0n, o, tk), C.site_parts(C.ground(T, I, Os), on)):
  match qs m:
    case Nil{} +m:
      W.get_nil(m, ot, Empty, em)
    case Con{+q, +r} 0n:
      X.places_o(B.touching(tk, q), Nat.is_eq(j, o), j, B.near(r, 1n+j, tk), X.marks(r, 1n+j, o, tk), X.raws(C.ground(T, I, Os), 0n, o, tk), i, o, S, Z.js_of(C.ground(T, I, Os), 0n, C.ground(T, I, Os), B.tlen(B.shift(T)), o, k, tk), Z.xs_of(C.ground(T, I, Os), 0n, o, tk), C.site_parts(C.ground(T, I, Os), on), (%ej : Yes(Nat.is_eq(j, _))
        M.nat_same(j)), ej, (%Equal.sym(B.Tile, q, ot, W.tile_same(q, ot, em)) : {B.touching(tk, _) == Some{S} : Maybe<&2, Game.Rot>}
        tt), pa, roles_all(r, T, I, Os, w, on, k, tk, ek, uk, i, hu, o, 1n+j, (%ej : Yes(Nat.is_lt(_, 1n+j))
        A.lt_succ(j)), W.tail_tiles(j, q, r, C.ground(T, I, Os), e)))
    case Con{+q, +r} 1n++m:
      +nj = {N.lt_no2(j, o, (%ej : Yes(Nat.is_lt(j, _))
        A.lt_le_trans(j, 1n+j, 1n+Nat.add(m, j), A.lt_succ(j), A.le_add_l(m, j))), Nat.is_eq(j, o), {==}) : No(Nat.is_eq(j, o))}
      X.places_put(B.touching(tk, q), Nat.is_eq(j, o), j, B.near(r, 1n+j, tk), X.marks(r, 1n+j, o, tk), X.raws(C.ground(T, I, Os), 0n, o, tk), i, o, S, A.pred(B.below(X.raws(C.ground(T, I, Os), 0n, o, tk), 1n)), Z.js_of(C.ground(T, I, Os), 0n, C.ground(T, I, Os), B.tlen(B.shift(T)), o, k, tk), Z.xs_of(C.ground(T, I, Os), 0n, o, tk), C.site_parts(C.ground(T, I, Os), on), nj, +t => PF.or_r(Nat.is_eq(j, i), R.mated(Z.js_of(C.ground(T, I, Os), 0n, C.ground(T, I, Os), B.tlen(B.shift(T)), o, k, tk), j) || (J.member(Z.xs_of(C.ground(T, I, Os), 0n, o, tk), j) && R.unstacked(List.get(&2, B.Part, C.site_parts(C.ground(T, I, Os), on), j))), known_sm(PF.sm(q), T, I, Os, w, on, k, tk, ek, uk, o, hu, o, j, q, W.head_tile(j, q, r, C.ground(T, I, Os), e), nj, nj, t, {==})),
        places_all(r, m, T, I, Os, w, on, k, tk, ek, uk, i, hu, o, ot, S, tt, pa, 1n+j, W.tail_tiles(j, q, r, C.ground(T, I, Os), e), em, (%Equal.sym(Nat, Nat.add(m, 1n+j), 1n+Nat.add(m, j), A.add_succ(m, j)) : {_ == o : Nat}
          ej)))

# ---- The parts of Setup ----

def fed(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +on: +List<Bool>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +le: Yes(few_by(B.shift(T), C.ground(T, I, Os), B.tlen(B.shift(T)), tk)), +hu: Yes(soft_by(B.shift(T), tk)), +ht: Yes(W.touched(B.touching(tk, ti))), +sn: {B.set_of(tk) == None{} : Maybe<&2, M.Item>}, +X: Nat, +Y: Nat, +S0: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S0)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S0})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S0}, C.G2{}))) -> TS.Fed(o, S0, v, C.site_parts(C.ground(T, I, Os), on), C.feeds_here(T, I, Os)):
  ((Wh.hidden(C.ground(T, I, Os), on, o, X.safes_o(C.ground(T, I, Os), T, I, Os, w, on, k, tk, ek, uk, X, Y, S0, ck, lo, o, eo, no, v, ev, C.site_parts(C.ground(T, I, Os), on), 0n, {==})), Fe.unfed_o(C.back_leads(T, I), T, I, Os, w, k, tk, ek, X, Y, S0, ck, o, eo, no, 0n, C.low(T, I, Os), {==})),
   (Mo.mouth(T, I, Os, w, on, X, Y, S0, o, eo, v, ev), Mo.sink(C.ground(T, I, Os), on, C.spot_out(X, Y, S0, C.G2{}), S0, v, ev)))

def ringed(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +on: +List<Bool>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +le: Yes(few_by(B.shift(T), C.ground(T, I, Os), B.tlen(B.shift(T)), tk)), +hu: Yes(soft_by(B.shift(T), tk)), +ht: Yes(W.touched(B.touching(tk, ti))), +sn: {B.set_of(tk) == None{} : Maybe<&2, M.Item>}, +X: Nat, +Y: Nat, +S0: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S0)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S0})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S0}, C.G2{}))) -> TS.Ringed(i, o, S0, A.pred(B.below(X.raws(C.ground(T, I, Os), 0n, o, tk), 1n)), k, B.ranks(X.raws(C.ground(T, I, Os), 0n, o, tk)), Z.js_of(C.ground(T, I, Os), 0n, C.ground(T, I, Os), B.tlen(B.shift(T)), o, k, tk), Z.xs_of(C.ground(T, I, Os), 0n, o, tk), C.site_parts(C.ground(T, I, Os), on)):
  +gk = {C.in_site(T, I, Os, k, tk, ek) : C.At(C.ground(T, I, Os), k, tk)}
  +gi = {C.in_site(T, I, Os, i, ti, ei) : C.At(C.ground(T, I, Os), i, ti)}
  +tt = {Gi.out_dir(T, I, Os, w, k, tk, ek, uk, X, Y, S0, ck, lo) : {B.touching(tk, C.out_tile(P.Outlet{X, Y, S0})) == Some{S0} : Maybe<&2, Game.Rot>}}
  +pa = {X.one_low(C.ground(T, I, Os), i, 0n, o, tk, ti, gi, (%Equal.sym(Nat, Nat.add(i, 0n), i, A.add_zero(i)) : No(Nat.is_eq(_, o))
    N.lt_no2(i, o, A.lt_le_trans(i, B.tlen(B.shift(T)), o, C.at_short(B.shift(T), i, ti, ei), no), Nat.is_eq(i, o), {==})), ht) : Yes(Nat.is_lt(0n, B.below(X.raws(C.ground(T, I, Os), 0n, o, tk), 1n)))}
  +lg = {X.long(C.ground(T, I, Os), o, 0n, o, tk, C.out_tile(P.Outlet{X, Y, S0}), X.raws(C.ground(T, I, Os), 0n, o, tk), eo, (%Equal.sym(Nat, Nat.add(o, 0n), o, A.add_zero(o)) : Yes(Nat.is_eq(_, o))
    M.nat_same(o)), (%Equal.sym(Maybe<&2, Game.Rot>, B.touching(tk, C.out_tile(P.Outlet{X, Y, S0})), Some{S0}, tt) : Yes(W.touched(_))
    {==})) : Yes(Nat.is_le(1n+B.below(X.raws(C.ground(T, I, Os), 0n, o, tk), 1n), X.plen(B.ranks(X.raws(C.ground(T, I, Os), 0n, o, tk)))))}
  ((Gi.lift_none(C.site_parts(C.ground(T, I, Os), on), k, B.set_of(tk), sn, Z.lift_at(C.ground(T, I, Os), on, k, tk, gk, uk)), (pins(C.ground(T, I, Os), T, I, Os, w, on, k, tk, ek, uk, o, le, 0n, {==}), places_all(C.ground(T, I, Os), o, T, I, Os, w, on, k, tk, ek, uk, i, hu, o, C.out_tile(P.Outlet{X, Y, S0}), S0, tt, pa, 0n, {==}, eo, A.add_zero(o)))),
   ((X.all_in(C.ground(T, I, Os), C.ground(T, I, Os), B.tlen(B.shift(T)), o, k, tk, o, 0n, {==}), X.two_up(B.below(X.raws(C.ground(T, I, Os), 0n, o, tk), 1n), X.plen(B.ranks(X.raws(C.ground(T, I, Os), 0n, o, tk))), pa, lg)),
    ((%A.add_zero(i) : Yes(R.mated(Z.js_of(C.ground(T, I, Os), 0n, C.ground(T, I, Os), B.tlen(B.shift(T)), o, k, tk), _))
        Z.js_has(C.ground(T, I, Os), i, 0n, C.ground(T, I, Os), B.tlen(B.shift(T)), o, k, tk, ti, gi, (%Equal.sym(Nat, Nat.add(i, 0n), i, A.add_zero(i)) : Yes(Z.server(ti, _, o, tk))
          Pl.and_i(W.touched(B.touching(tk, ti)), PF.sm(ti) && Bool.not(Nat.is_eq(i, o)), ht, Pl.and_i(PF.sm(ti), Bool.not(Nat.is_eq(i, o)), si, N.not_no(Nat.is_eq(i, o), N.lt_no2(i, o, A.lt_le_trans(i, B.tlen(B.shift(T)), o, C.at_short(B.shift(T), i, ti, ei), no), Nat.is_eq(i, o), {==}))))))),
     N.lt_no2(k, o, A.lt_le_trans(k, B.tlen(B.shift(T)), o, C.at_short(B.shift(T), k, tk, ek), no), Nat.is_eq(k, o), {==}))))

def began(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +on: +List<Bool>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +le: Yes(few_by(B.shift(T), C.ground(T, I, Os), B.tlen(B.shift(T)), tk)), +hu: Yes(soft_by(B.shift(T), tk)), +ht: Yes(W.touched(B.touching(tk, ti))), +sn: {B.set_of(tk) == None{} : Maybe<&2, M.Item>}, +X: Nat, +Y: Nat, +S0: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S0)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S0})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S0}, C.G2{}))) -> TS.Began(o, k, B.ranks(X.raws(C.ground(T, I, Os), 0n, o, tk)), Z.js_of(C.ground(T, I, Os), 0n, C.ground(T, I, Os), B.tlen(B.shift(T)), o, k, tk), Z.xs_of(C.ground(T, I, Os), 0n, o, tk), C.site_parts(C.ground(T, I, Os), on), B.cells(C.ground(T, I, Os), 0n, C.ground(T, I, Os), Nil{}, X.rows(k, X.marks(C.ground(T, I, Os), 0n, o, tk))), B.order(C.ground(T, I, Os), 0n)):
  +n = {List.length(&2, B.Part, C.site_parts(C.ground(T, I, Os), on)) : Nat}
  (((%X.rows_at(k, X.marks(C.ground(T, I, Os), 0n, o, tk)) : Se.First(k, B.Lift{0, M.Silicon{}, B.ranks(B.partners(B.near(C.ground(T, I, Os), 0n, tk), _))}, B.cells(C.ground(T, I, Os), 0n, C.ground(T, I, Os), Nil{}, X.rows(k, X.marks(C.ground(T, I, Os), 0n, o, tk))), B.order(C.ground(T, I, Os), 0n))
      Ri.lift_first(C.ground(T, I, Os), X.rows(k, X.marks(C.ground(T, I, Os), 0n, o, tk)), k, tk, C.in_site(T, I, Os, k, tk, ek), uk)),
     Gi.belt_cell(C.spot_out(X, Y, S0, C.G1{}), S0, C.ground(T, I, Os), X.rows(k, X.marks(C.ground(T, I, Os), 0n, o, tk)), o, eo)),
   (Wh.avoids(n, C.ground(T, I, Os), on, X.rows(k, X.marks(C.ground(T, I, Os), 0n, o, tk)), [k], o, X.shy_o(C.ground(T, I, Os), T, I, Os, w, k, tk, ek, X, Y, S0, ck, lo, o, eo, no, v, ev, 0n, {==})),
    (Ri.ovens(C.ground(T, I, Os), T, I, Os, w, on, k, tk, ek, uk, X.rows(k, X.marks(C.ground(T, I, Os), 0n, o, tk)), o, 0n, {==}), Ri.hollows(C.ground(T, I, Os), C.ground(T, I, Os), X.rows(k, X.marks(C.ground(T, I, Os), 0n, o, tk)), o, tk, 0n, {==}))))

def given(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +on: +List<Bool>, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +le: Yes(few_by(B.shift(T), C.ground(T, I, Os), B.tlen(B.shift(T)), tk)), +hu: Yes(soft_by(B.shift(T), tk)), +ht: Yes(W.touched(B.touching(tk, ti))), +sn: {B.set_of(tk) == None{} : Maybe<&2, M.Item>}, +X: Nat, +Y: Nat, +S0: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S0)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S0})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S0}, C.G2{})), +levels: +List<Nat>, +clock: Nat, +warm: Bool, +fault: Bool) -> TS.Given(A.pred(B.smelters(T)), Se.Spots{i, o, S0, A.pred(B.below(X.raws(C.ground(T, I, Os), 0n, o, tk), 1n)), v, k, B.ranks(X.raws(C.ground(T, I, Os), 0n, o, tk)), Z.js_of(C.ground(T, I, Os), 0n, C.ground(T, I, Os), B.tlen(B.shift(T)), o, k, tk), Z.xs_of(C.ground(T, I, Os), 0n, o, tk)}, B.Live{B.Plant{C.site_parts(C.ground(T, I, Os), on), C.feeds_here(T, I, Os)}, B.State{B.cells(C.ground(T, I, Os), 0n, C.ground(T, I, Os), Nil{}, X.rows(k, X.marks(C.ground(T, I, Os), 0n, o, tk))), B.order(C.ground(T, I, Os), 0n), levels, clock, warm, fault}}):
  ((fed(T, I, Os, w, on, k, tk, ek, uk, i, ti, ei, si, le, hu, ht, sn, X, Y, S0, ck, lo, o, eo, no, v, ev), ringed(T, I, Os, w, on, k, tk, ek, uk, i, ti, ei, si, le, hu, ht, sn, X, Y, S0, ck, lo, o, eo, no, v, ev)), (Fe.spare(T, I, Os, on, i, ti, ei, si), began(T, I, Os, w, on, k, tk, ek, uk, i, ti, ei, si, le, hu, ht, sn, X, Y, S0, ck, lo, o, eo, no, v, ev)))

# ---- Finding them ----

def Ready(+d: B.Design) -> Type:
  &l: B.Luck -> (&s: Se.Spots -> TS.Setup(d, l, s))

def ready(+w0: Nat, +h0: Nat, +grid: +List<Game.Link>, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +le: Yes(few_by(B.shift(T), C.ground(T, I, Os), B.tlen(B.shift(T)), tk)), +hu: Yes(soft_by(B.shift(T), tk)), +ht: Yes(W.touched(B.touching(tk, ti))), +sn: {B.set_of(tk) == None{} : Maybe<&2, M.Item>}, +X: Nat, +Y: Nat, +S0: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S0)), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S0})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +v: Nat, +ev: C.At(C.ground(T, I, Os), v, C.void_tile(P.Outlet{X, Y, S0}, C.G2{}))) -> Ready(B.Design{B.Layout{w0, h0, T}, I, Os, grid}):
  +l = {B.Luck{Nil{}, X.rows(k, X.marks(C.ground(T, I, Os), 0n, o, tk))} : B.Luck}
  (l, (Se.Spots{i, o, S0, A.pred(B.below(X.raws(C.ground(T, I, Os), 0n, o, tk), 1n)), v, k, B.ranks(X.raws(C.ground(T, I, Os), 0n, o, tk)), Z.js_of(C.ground(T, I, Os), 0n, C.ground(T, I, Os), B.tlen(B.shift(T)), o, k, tk), Z.xs_of(C.ground(T, I, Os), 0n, o, tk)}, given(T, I, Os, w, Gi.power_here(T, I, Os, grid), k, tk, ek, uk, i, ti, ei, si, le, hu, ht, sn, X, Y, S0, ck, lo, o, eo, no, v, ev, B.zeros(C.feeds_here(T, I, Os)), 0n, False{},
    Bool.not(B.placed(B.Design{B.Layout{w0, h0, T}, I, Os, grid})) || B.dock_short(B.site(B.Design{B.Layout{w0, h0, T}, I, Os, grid}), l))))

def put_2(+w0: Nat, +h0: Nat, +grid: +List<Game.Link>, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +le: Yes(few_by(B.shift(T), C.ground(T, I, Os), B.tlen(B.shift(T)), tk)), +hu: Yes(soft_by(B.shift(T), tk)), +ht: Yes(W.touched(B.touching(tk, ti))), +sn: {B.set_of(tk) == None{} : Maybe<&2, M.Item>}, +X: Nat, +Y: Nat, +S0: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S0)), h: Mo.Put(B.drains(Os, B.shift(T)), X, Y, S0)) -> Ready(B.Design{B.Layout{w0, h0, T}, I, Os, grid}):
  (p, q) = h
  (+a, ea0) = p
  (+b, eb0) = q
  +ea = {ea0 : C.At(C.drawn_out(T, Os), a, C.out_tile(P.Outlet{X, Y, S0}))}
  +eb = {eb0 : C.At(C.sinks(T, Os), b, C.void_tile(P.Outlet{X, Y, S0}, C.G2{}))}
  +xs = {C.extras(T, I) : +List<B.Tile>}
  +ds = {C.drawn_out(T, Os) : +List<B.Tile>}
  +bs = {B.backs(C.back_leads(T, I)) : +List<B.Tile>}
  +ks = {C.sinks(T, Os) : +List<B.Tile>}
  +r3 = {List.append(&2, B.Tile, bs, ks) : +List<B.Tile>}
  +r2 = {List.append(&2, B.Tile, ds, r3) : +List<B.Tile>}
  +r1 = {List.append(&2, B.Tile, xs, r2) : +List<B.Tile>}
  ready(w0, h0, grid, T, I, Os, w, k, tk, ek, uk, i, ti, ei, si, le, hu, ht, sn, X, Y, S0, ck, lo, Nat.add(B.tlen(B.shift(T)), Nat.add(B.tlen(xs), a)),
    C.at_right(B.shift(T), r1, Nat.add(B.tlen(xs), a), C.out_tile(P.Outlet{X, Y, S0}), C.at_right(xs, r2, a, C.out_tile(P.Outlet{X, Y, S0}), C.at_left(ds, a, r3, C.out_tile(P.Outlet{X, Y, S0}), ea))), A.le_add_r(B.tlen(B.shift(T)), Nat.add(B.tlen(xs), a)),
    Nat.add(B.tlen(B.shift(T)), Nat.add(B.tlen(xs), Nat.add(B.tlen(ds), Nat.add(B.tlen(bs), b)))),
    C.at_right(B.shift(T), r1, Nat.add(B.tlen(xs), Nat.add(B.tlen(ds), Nat.add(B.tlen(bs), b))), C.void_tile(P.Outlet{X, Y, S0}, C.G2{}), C.at_right(xs, r2, Nat.add(B.tlen(ds), Nat.add(B.tlen(bs), b)), C.void_tile(P.Outlet{X, Y, S0}, C.G2{}), C.at_right(ds, r3, Nat.add(B.tlen(bs), b), C.void_tile(P.Outlet{X, Y, S0}, C.G2{}), C.at_right(bs, ks, b, C.void_tile(P.Outlet{X, Y, S0}, C.G2{}), eb)))))

def way_2(+w0: Nat, +h0: Nat, +grid: +List<Game.Link>, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +le: Yes(few_by(B.shift(T), C.ground(T, I, Os), B.tlen(B.shift(T)), tk)), +hu: Yes(soft_by(B.shift(T), tk)), +ht: Yes(W.touched(B.touching(tk, ti))), +sn: {B.set_of(tk) == None{} : Maybe<&2, M.Item>}, +X: Nat, +Y: Nat, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), h: Mo.Way(Os, X, Y)) -> Ready(B.Design{B.Layout{w0, h0, T}, I, Os, grid}):
  (+m, h1) = h
  (+S0, e0) = h1
  +em = {e0 : C.OutAt(Os, m, P.Outlet{X, Y, S0})}
  put_2(w0, h0, grid, T, I, Os, w, k, tk, ek, uk, i, ti, ei, si, le, hu, ht, sn, X, Y, S0, ck, L.looks_of(T, X, Y, S0, C.out_port(Os, m, T, B.bounds(T), P.Outlet{X, Y, S0}, em, Gi.outs_good(T, I, Os, w))),
    Mo.put_at(Os, m, B.shift(T), X, Y, S0, em, Mo.unl_faces(B.find(B.shift(T), 0n, 4n+X, 4n+Y), Nat.add(k, 0n), tk, S0,
      C.found_is(B.shift(T), k, 0n, tk, C.port_cell(X, Y), ek, ck, PF.apart_pre(B.shift(T), PF.outer(I, Os, B.shift(T)), C.world_apart(T, I, Os, w))), uk)))

def no_set(m: Maybe<&2, M.Item>, +h: Yes(unset(m))) -> {m == None{} : Maybe<&2, M.Item>}:
  match m:
    case None{}:
      {==}
    case Some{x}:
      Empty.absurd({Some{x} == None{} : Maybe<&2, M.Item>}, M.clash(h))

def leaks_2(+w0: Nat, +h0: Nat, +grid: +List<Game.Link>, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +le: Yes(few_by(B.shift(T), C.ground(T, I, Os), B.tlen(B.shift(T)), tk)), +hu: Yes(soft_by(B.shift(T), tk)), +ht: Yes(W.touched(B.touching(tk, ti))), +uk: Yes(W.is_unl(B.block_of(tk))), +un: Yes(unset(B.set_of(tk))), h: Spot(Os, tk)) -> Ready(B.Design{B.Layout{w0, h0, T}, I, Os, grid}):
  (+X, h1) = h
  (+Y, h2) = h1
  (ck, ou) = h2
  way_2(w0, h0, grid, T, I, Os, w, k, tk, ek, uk, i, ti, ei, si, le, hu, ht, no_set(B.set_of(tk), un), X, Y, ck, Mo.way_of(Os, X, Y, ou))

def tap_2(+w0: Nat, +h0: Nat, +grid: +List<Game.Link>, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), h: Taps(T, I, Os)) -> Ready(B.Design{B.Layout{w0, h0, T}, I, Os, grid}):
  (+i, h1) = h
  (+ti, h2) = h1
  (+k, h3) = h2
  (+tk, h4) = h3
  (a, b) = h4
  (a1, a2) = a
  (ei0, si0) = a1
  (ek0, a3) = a2
  (uk0, a4) = a3
  (un0, lk) = a4
  (le0, b1) = b
  (hu0, ht0) = b1
  +ei = {ei0 : C.At(B.shift(T), i, ti)}
  +si = {si0 : Yes(PF.sm(ti))}
  +ek = {ek0 : C.At(B.shift(T), k, tk)}
  +le = {le0 : Yes(few_by(B.shift(T), C.ground(T, I, Os), B.tlen(B.shift(T)), tk))}
  +hu = {hu0 : Yes(soft_by(B.shift(T), tk))}
  +ht = {ht0 : Yes(W.touched(B.touching(tk, ti)))}
  leaks_2(w0, h0, grid, T, I, Os, w, i, ti, ei, si, k, tk, ek, le, hu, ht, uk0, un0, lk)

law set_up:
  for +d: B.Design
  for +q: Rate.Request
  for +lg: Yes(B.legal(d, q))
  for h: Tapped(d)
  Ready(d)

def set_up(d, q, lg, h):
  match d:
    case B.Design{B.Layout{+w0, +h0, +T}, +I, +Os, +grid}:
      tap_2(w0, h0, grid, T, I, Os, C.world_of(w0, h0, T, I, Os, grid, q, lg), h)

# ---- As a test ----

def on_port(os: +List<P.Outlet>, +tk: B.Tile) -> Bool:
  match os:
    case Nil{}:
      False{}
    case Con{P.Outlet{+x, +y, d}, r}:
      C.over_link(tk, C.port_cell(x, y)) || on_port(r, tk)

# tk stands at a smelter.
def warm_by(qs: +List<B.Tile>, +tk: B.Tile) -> Bool:
  match qs:
    case Nil{}:
      False{}
    case Con{+q, r}:
      (PF.sm(q) && W.touched(B.touching(tk, q))) || warm_by(r, tk)

def tap_at(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +tk: B.Tile) -> Bool:
  ((W.is_unl(B.block_of(tk)) && unset(B.set_of(tk))) && on_port(Os, tk)) && (warm_by(B.shift(T), tk) && (few_by(B.shift(T), C.ground(T, I, Os), B.tlen(B.shift(T)), tk) && soft_by(B.shift(T), tk)))

def some_tap(ts: +List<B.Tile>, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{+tk, r}:
      tap_at(T, I, Os, tk) || some_tap(r, T, I, Os)

def tapped(d: B.Design) -> Bool:
  match d:
    case B.Design{B.Layout{w, h, +T}, +I, +Os, grid}:
      some_tap(B.shift(T), T, I, Os)

def Warm(+qs: +List<B.Tile>, +tk: B.Tile) -> Type:
  &i: Nat -> (&q: B.Tile -> (C.At(qs, i, q) & Yes(PF.sm(q) && W.touched(B.touching(tk, q)))))

def warm_next(-q: B.Tile, -r: +List<B.Tile>, -tk: B.Tile, h: Warm(r, tk)) -> Warm(q <> r, tk):
  (i, x) = h
  (u, y) = x
  (1n+i, (u, y))

def warm_go(b: Bool, +q: B.Tile, +r: +List<B.Tile>, +tk: B.Tile, +e: {(PF.sm(q) && W.touched(B.touching(tk, q))) == b : Bool}, h: Yes(b || warm_by(r, tk)), next: Yes(warm_by(r, tk)) -> Warm(r, tk)) -> Warm(q <> r, tk):
  match b:
    case True{}:
      (0n, (q, ({==}, e)))
    case False{}:
      warm_next(q, r, tk, next(h))

def warm_at(qs: +List<B.Tile>, +tk: B.Tile, +h: Yes(warm_by(qs, tk))) -> Warm(qs, tk):
  match qs:
    case Nil{}:
      Empty.absurd(Warm(Nil{}, tk), M.clash(h))
    case Con{+q, +r}:
      warm_go(PF.sm(q) && W.touched(B.touching(tk, q)), q, r, tk, {==}, h, y => warm_at(r, tk, y))

def port_next(+x: Nat, +y: Nat, -d: Game.Rot, +r: +List<P.Outlet>, -tk: B.Tile, h: Spot(r, tk)) -> Spot(P.Outlet{x, y, d} <> r, tk):
  (+u, z) = h
  (+v, w) = z
  (c, o) = w
  (u, (v, (c, A.le_trans(1n, S.outs_at(r, u, v), Nat.add(PF.bit(S.at_place(x, y, u, v)), S.outs_at(r, u, v)), o, A.le_add_l(PF.bit(S.at_place(x, y, u, v)), S.outs_at(r, u, v))))))

def port_go(b: Bool, +x: Nat, +y: Nat, +d: Game.Rot, +r: +List<P.Outlet>, +tk: B.Tile, +e: {C.over_link(tk, C.port_cell(x, y)) == b : Bool}, h: Yes(b || on_port(r, tk)), next: Yes(on_port(r, tk)) -> Spot(r, tk)) -> Spot(P.Outlet{x, y, d} <> r, tk):
  match b:
    case True{}:
      (x, (y, (e, (%Equal.sym(Bool, S.at_place(x, y, x, y), True{}, Pl.and_i(Nat.is_eq(x, x), Nat.is_eq(y, y), M.nat_same(x), M.nat_same(y))) : Yes(Nat.is_le(1n, Nat.add(PF.bit(_), S.outs_at(r, x, y))))
        A.zero_le(S.outs_at(r, x, y))))))
    case False{}:
      port_next(x, y, d, r, tk, next(h))

def port_at(os: +List<P.Outlet>, +tk: B.Tile, +h: Yes(on_port(os, tk))) -> Spot(os, tk):
  match os:
    case Nil{}:
      Empty.absurd(Spot(Nil{}, tk), M.clash(h))
    case Con{P.Outlet{+x, +y, +d}, +r}:
      port_go(C.over_link(tk, C.port_cell(x, y)), x, y, d, r, tk, {==}, h, z => port_at(r, tk, z))

def tap_in(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +k: Nat, +tk: B.Tile, ek: C.At(B.shift(T), k, tk), uk: Yes(W.is_unl(B.block_of(tk))), sn: Yes(unset(B.set_of(tk))), le: Yes(few_by(B.shift(T), C.ground(T, I, Os), B.tlen(B.shift(T)), tk)), hu: Yes(soft_by(B.shift(T), tk)), p: Spot(Os, tk), a: Warm(B.shift(T), tk)) -> Taps(T, I, Os):
  (i, a1) = a
  (+q, a2) = a1
  (ei, +w) = a2
  (i, (q, (k, (tk, (((ei, M.left(PF.sm(q), W.touched(B.touching(tk, q)), w)), (ek, (uk, (sn, p)))), (le, (hu, M.right(PF.sm(q), W.touched(B.touching(tk, q)), w))))))))

def tap_is(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +k: Nat, +tk: B.Tile, ek: C.At(B.shift(T), k, tk), +h: Yes(tap_at(T, I, Os, tk))) -> Taps(T, I, Os):
  +u = {W.is_unl(B.block_of(tk)) : Bool}
  +n = {unset(B.set_of(tk)) : Bool}
  +o = {on_port(Os, tk) : Bool}
  +a = {warm_by(B.shift(T), tk) : Bool}
  +f = {few_by(B.shift(T), C.ground(T, I, Os), B.tlen(B.shift(T)), tk) : Bool}
  +g = {soft_by(B.shift(T), tk) : Bool}
  +l = {M.left((u && n) && o, a && (f && g), h) : Yes((u && n) && o)}
  +r = {M.right((u && n) && o, a && (f && g), h) : Yes(a && (f && g))}
  tap_in(T, I, Os, k, tk, ek, M.left(u, n, M.left(u && n, o, l)), M.right(u, n, M.left(u && n, o, l)), M.left(f, g, M.right(a, f && g, r)), M.right(f, g, M.right(a, f && g, r)), port_at(Os, tk, M.right(u && n, o, l)), warm_at(B.shift(T), tk, M.left(a, f && g, r)))

def tap_pick(b: Bool, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +tk: B.Tile, +c: Bool, +e: {tap_at(T, I, Os, tk) == b : Bool}, h: Yes(b || c), here: Yes(tap_at(T, I, Os, tk)) -> Taps(T, I, Os), next: Yes(c) -> Taps(T, I, Os)) -> Taps(T, I, Os):
  match b:
    case True{}:
      here(e)
    case False{}:
      next(h)

def tap_find(qs: +List<B.Tile>, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +j: Nat, +e: {H.skip(j, B.shift(T)) == qs : +List<B.Tile>}, h: Yes(some_tap(qs, T, I, Os))) -> Taps(T, I, Os):
  match qs:
    case Nil{}:
      Empty.absurd(Taps(T, I, Os), M.clash(h))
    case Con{+q, +r}:
      tap_pick(tap_at(T, I, Os, q), T, I, Os, q, some_tap(r, T, I, Os), {==}, h, y => tap_is(T, I, Os, j, q, W.head_tile(j, q, r, B.shift(T), e), y), z => tap_find(r, T, I, Os, 1n+j, W.tail_tiles(j, q, r, B.shift(T), e), z))

law tapped_is:
  for +d: B.Design
  for h: Yes(tapped(d))
  Tapped(d)

def tapped_is(d, h):
  match d:
    case B.Design{B.Layout{w, h0, +T}, +I, +Os, grid}:
      tap_find(B.shift(T), T, I, Os, 0n, {==}, h)
