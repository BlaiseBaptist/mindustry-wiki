import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Final.bend as F
import ./Game.bend as Game
import ./Handover.bend as H
import ./LargeNode.bend as N
import ./LargeRoom.bend as R
import ./Law.bend as L
import ./Machine.bend as M
import ./Place.bend as Pl
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Rule.bend as Rule
import ./RuleTop.bend as Top
import ./Service.bend as Service
import ./SharedSize.bend as S2
import ./Timing.bend as T
import ./Yield.bend as Y

# From LargeRoom to the law of LargeNode: a Wide with a large block that does the
# share of K smelters has at least room(K) tiles (`big_size`), so if a plan beats
# lowest(room, K) and all designs of the old law, it beats all Wides (`floor_all`).

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- A design that meets the law delivers ----

def no_luck() -> B.Luck:
  B.Luck{Nil{}, Nil{}}

def silicon_part(+bs: +List<N.Big>, +q: Rate.Request, +n: Nat, +d: B.Design, +gs: +List<Rate.Rate>, +l: B.Luck, h: N.holds(bs, q, n, d, gs, l)) ->
    S.sure_from(~B.silicon, Rate.per_tick(T.wanted_of(q)), n, gs, N.init(bs, d, M.Nominal{}, l)):
  (a, b) = h
  a

# The rates the design itself names are allowed and guaranteed.
def own_rates(+bs: +List<N.Big>, +q: Rate.Request, +d: B.Design, +n: Nat, k: N.keeps_any(bs, q, d, n)) ->
    S.sure_from(~B.silicon, Rate.per_tick(T.wanted_of(q)), n, S.asked(d), N.init(bs, d, M.Nominal{}, no_luck())):
  %S.none_supplied(d) : S.sure_from(~B.silicon, Rate.per_tick(T.wanted_of(q)), n, S.asked(_), N.init(bs, _, M.Nominal{}, no_luck()))
  silicon_part(bs, q, n, L.supplied(d, Nil{}), S.asked(L.supplied(d, Nil{})), no_luck(),
    k(Nil{}, Nil{}, S.none_offered(d, M.split(q, Nat.sub(n, 1n))), S.none_offered(d, M.split(q, Nat.sub(n, 1n))), S.suits_self(L.inlets(L.supplied(d, Nil{}))), no_luck()))

# The power list of the site.
def lit_list(+bs: +List<N.Big>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>) -> +List<Bool>:
  +us = B.shift(tiles)
  N.power_of(bs, C.ground(tiles, ins, os), B.grid_nodes(grid, us), B.grid_of(B.leads(ins, us, B.tlen(us))))

def makers_of(+bs: +List<N.Big>, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>) -> Nat:
  R.makers(tiles, ins, os, lit_list(bs, tiles, ins, os, grid))

def enough_makers(+bs: +List<N.Big>, +q: Rate.Request, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +n: Nat,
    +lg: M.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, M.split(q, Nat.sub(n, 1n)))), k: N.keeps_any(bs, q, B.Design{B.Layout{w, h, tiles}, ins, os, grid}, n)) ->
    Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, makers_of(bs, tiles, ins, os, grid))):
  +d = {B.Design{B.Layout{w, h, tiles}, ins, os, grid} : B.Design}
  +ts = C.ground(tiles, ins, os)
  +fs = C.feeds_here(tiles, ins, os)
  +on = lit_list(bs, tiles, ins, os, grid)
  +fault = {Bool.not(B.placed(d)) || B.dock_short(B.site(d), no_luck()) : Bool}
  +r = Rate.per_tick(T.wanted_of(q))
  +q1 = M.split(q, Nat.sub(n, 1n))
  R.ample_on(tiles, ins, os, on, fault, r, n, C.legal_feeds(d, q1, lg),
    S.sure_delivers(~B.silicon, ~(+x => +y => e => S.silicon_same(x, y, e)), r, n, C.site_parts(ts, on), fs, B.State{B.cells(ts, 0n, ts, Nil{}, Nil{}), B.order(ts, 0n), B.zeros(fs), 0n, False{}, fault},
      {==}, S.modest_site(d, S.legal_modest(d, q1, lg)), own_rates(bs, q, d, n, k)))

# ---- The least area for a share ----

def turned(+x: Nat, +n: Nat, +u: Nat, +y: Nat, +h: Yes(Nat.is_le(x, Nat.mul(Nat.mul(y, n), u)))) -> Yes(Nat.is_le(x, Nat.mul(Nat.mul(n, u), y))):
  %A.mul_comm(y, Nat.mul(n, u)) : Yes(Nat.is_le(x, _))
  %A.mul_assoc(y, n, u) : Yes(Nat.is_le(x, _))
  h

def rises(m: Nat) -> Yes(Nat.is_le(R.room(m), R.room(1n+m))):
  match m:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n+k:
      {==}

def least(m: Nat) -> Yes(Nat.is_le(R.room(1n), R.room(1n+m))):
  match m:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n+k:
      {==}

def share_room(+a: Nat, +p: Nat, +cb: Rate.Rate, +sb: Rate.Rate, +k: Nat, +m: Nat, +t: Nat, +am: Yes(H.ample(Rate.per_tick(T.wanted_of(F.ask(a, p, cb, sb))), 1n+k, m)), +le: Yes(Nat.is_le(R.room(m), t))) ->
    Yes(Nat.is_le(R.room(F.ceil(F.needed(F.ask(a, p, cb, sb)), k)), t)):
  +q = {F.ask(a, p, cb, sb) : Rate.Request}
  +r = {Rate.per_tick(T.wanted_of(q)) : Rate.Rate}
  +K = {F.needed(q) : Nat}
  A.le_trans(R.room(F.ceil(K, k)), R.room(m), t,
    F.rises_le(~R.room, ~rises, F.ceil(K, k), m, F.ceil_least(K, k, m, F.hold_of(a, p, cb, sb, m, 1n+k, turned(Nat.mul(Rate.num(r), 40n), 1n+k, m, Rate.den(r), am)))), le)

# The four tiles of the first block.
def square_room(b: N.Big, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +on: +List<Bool>,
    +lg: Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +sq: Yes(N.square_ok(tiles, b))) -> Yes(Nat.is_le(R.room(R.makers(tiles, ins, os, on)), F.area(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))):
  match b:
    case N.Big{+x, +y, make, links}:
      +n1 = {N.node_here(tiles, x, y) : Bool}
      +n2 = {N.node_here(tiles, 1n+x, y) : Bool}
      +n3 = {N.node_here(tiles, x, 1n+y) : Bool}
      +n4 = {N.node_here(tiles, 1n+x, 1n+y) : Bool}
      +z1 = {Pl.and_l(n1 && (n2 && (n3 && n4)), N.bare_here(tiles, x, y) && (N.bare_here(tiles, 1n+x, y) && (N.bare_here(tiles, x, 1n+y) && N.bare_here(tiles, 1n+x, 1n+y))), sq) : Yes(n1 && (n2 && (n3 && n4)))}
      +z2 = {Pl.and_r(n1, n2 && (n3 && n4), z1) : Yes(n2 && (n3 && n4))}
      +z3 = {Pl.and_r(n2, n3 && n4, z2) : Yes(n3 && n4)}
      R.power_room(w, h, tiles, ins, os, grid, q, on, lg, x, y, Pl.and_l(n1, n2 && (n3 && n4), z1), Pl.and_l(n2, n3 && n4, z2), Pl.and_l(n3, n4, z3), Pl.and_r(n3, n4, z3))

def big_room(+b: N.Big, +r: +List<N.Big>, +a: Nat, +p: Nat, +cb: Rate.Rate, +sb: Rate.Rate, d: B.Design, +k: Nat,
    +sq: Yes(N.squares_ok(b <> r, N.tiles_in(d))), +lg: Yes(B.legal(d, M.split(F.ask(a, p, cb, sb), Nat.sub(1n+k, 1n)))), h: N.keeps_any(b <> r, F.ask(a, p, cb, sb), d, 1n+k)) ->
    Yes(Nat.is_le(R.room(F.ceil(F.needed(F.ask(a, p, cb, sb)), k)), F.area(d))):
  match d:
    case B.Design{B.Layout{+w, +hi, +tiles}, +ins, +os, +grid}:
      +bs = {b <> r : +List<N.Big>}
      +q = {F.ask(a, p, cb, sb) : Rate.Request}
      share_room(a, p, cb, sb, k, makers_of(bs, tiles, ins, os, grid), F.area(B.Design{B.Layout{w, hi, tiles}, ins, os, grid}), enough_makers(bs, q, w, hi, tiles, ins, os, grid, 1n+k, lg, h),
        square_room(b, w, hi, tiles, ins, os, grid, M.split(q, Nat.sub(1n+k, 1n)), lit_list(bs, tiles, ins, os, grid), lg, Pl.and_l(N.square_ok(tiles, b), N.clear_of(r, b) && N.squares_ok(r, tiles), sq)))

# A design with a large node or a surge tower that serves a request in 1 + k
# copies has at least room(K / (1 + k), rounded up) tiles, if the request needs K
# smelters.
law big_size:
  for +b: N.Big
  for +r: +List<N.Big>
  for +a: Nat
  for +p: Nat
  for +cb: Rate.Rate
  for +sb: Rate.Rate
  for +d: B.Design
  for +k: Nat
  for h: N.works(F.ask(a, p, cb, sb), N.Wide{b <> r, d}, 1n+k)
  Yes(Nat.is_le(R.room(F.ceil(F.needed(F.ask(a, p, cb, sb)), k)), F.area(d)))

def big_size(b, r, a, p, cb, sb, d, k, h):
  (+sq, h1) = h
  (+ok, more) = h1
  big_room(b, r, a, p, cb, sb, d, k, sq, Rule.by_blocks(F.ask(a, p, cb, sb), d, 1n+k, ok), more)

# ---- No plan with a large block scores lower ----

def big_rival(+b: N.Big, +r: +List<N.Big>, +a: Nat, +p: Nat, +cb: Rate.Rate, +sb: Rate.Rate, +d: B.Design, c: Nat, pc: Yes(Nat.is_lt(0n, c)), h: N.works(F.ask(a, p, cb, sb), N.Wide{b <> r, d}, c)) ->
    F.Beats(F.lowest(~R.room, F.needed(F.ask(a, p, cb, sb))), F.Plan{F.area(d), c}):
  match c:
    case 0n:
      Empty.absurd(F.Beats(F.lowest(~R.room, F.needed(F.ask(a, p, cb, sb))), F.Plan{F.area(d), 0n}), A.false_true(pc))
    case 1n++k:
      +K = {F.needed(F.ask(a, p, cb, sb)) : Nat}
      F.beats_trans(F.lowest(~R.room, K), F.Plan{R.room(F.ceil(K, k)), 1n+k}, F.Plan{F.area(d), 1n+k},
        F.lowest_holds(~R.room, ~least, K, k, F.ceil_pos(Nat.mul(1n+a, 40n), F.tick(p), {==})),
        F.bigger(R.room(F.ceil(K, k)), F.area(d), 1n+k, big_size(b, r, a, p, cb, sb, d, k, h)))

def lowest_at(+K: Nat, +j: Nat, e: {K == j : Nat}, +t: F.Plan, x: F.Plan, win: Yes(F.wins(t, F.lowest(~R.room, j))), h: F.Beats(F.lowest(~R.room, K), x)) -> F.Beats(t, x):
  F.beats_trans(t, F.lowest(~R.room, K), x, (%Equal.sym(Nat, K, j, e) : F.Beats(t, F.lowest(~R.room, _)) F.wins_true(t, F.lowest(~R.room, j), win)), h)

def any_wide(w: N.Wide, +a: Nat, +p: Nat, +cb: Rate.Rate, +sb: Rate.Rate, +j: Nat, +need: {F.needed(F.ask(a, p, cb, sb)) == j : Nat}, +t: F.Plan, +win: Yes(F.wins(t, F.lowest(~R.room, j))),
    old: F.Floor(Top.official, F.ask(a, p, cb, sb), t), +c: Nat, pc: Yes(Nat.is_lt(0n, c)), h: N.works(F.ask(a, p, cb, sb), w, c)) -> F.Beats(t, F.Plan{F.area(N.design_in(w)), c}):
  match w:
    case N.Wide{Nil{}, +d}:
      old(d, c, pc, N.works_none(F.ask(a, p, cb, sb), d, c, h))
    case N.Wide{Con{+b, +r}, +d}:
      lowest_at(F.needed(F.ask(a, p, cb, sb)), j, need, t, F.Plan{F.area(d), c}, win, big_rival(b, r, a, p, cb, sb, d, c, pc, h))

# If t is the floor for designs with small nodes, it is the floor for all, once it
# wins against room(j): a computation, j being the smelters the request needs.
law floor_all:
  for +a: Nat
  for +p: Nat
  for +cb: Rate.Rate
  for +sb: Rate.Rate
  for +j: Nat
  for +need: {F.needed(F.ask(a, p, cb, sb)) == j : Nat}
  for +t: F.Plan
  for +win: Yes(F.wins(t, F.lowest(~R.room, j)))
  for old: F.Floor(Top.official, F.ask(a, p, cb, sb), t)
  N.Floor(F.ask(a, p, cb, sb), t)

def floor_all(a, p, cb, sb, j, need, t, win, old):
  +w => +c => pc => h => any_wide(w, a, p, cb, sb, j, need, t, win, old, c, pc, h)
