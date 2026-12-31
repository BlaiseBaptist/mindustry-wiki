import Base
import ./AnySupply.bend as S0
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorRoom.bend as R
import ./FloorSite.bend as S
import ./FloorTouch.bend as Tc
import ./Game.bend as Game
import ./GenBest.bend as X
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./KilnSize.bend as Z
import ./Machine.bend as M
import ./Ports.bend as P
import ./PressAim.bend as Am
import ./PressLone.bend as Lo
import ./Rate.bend as Rate
import ./Timing.bend as T

# In a print of one press and one conveyor no press may ever work. Written by
# explore/graphite/proof/dear.py and pre.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}


# ---- The belts outside, for any box ----

def own(bd: B.Bounds, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +i0: Yes(Z.cell_in(bd, a, b)), +i1: Yes(Z.cell_in(bd, 1n+a, 1n+b)), +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +o: Yes(B.looks_out(bd, u, v, rot))) -> Yes(Am.off_tile(G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)})):
  match bd:
    case B.Bounds{+l, +d, +r, +t}:
      Lo.own_off(rot, a, b, u, v, l, d, r, t, i0, i1, pr, ps, B.shift_to(pt), B.shift_links(pl), qs, B.shift_to(qt), B.shift_links(ql), o)

def next(bd: B.Bounds, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +i0: Yes(Z.cell_in(bd, a, b)), +i1: Yes(Z.cell_in(bd, 1n+a, 1n+b)), +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +f: Game.Rot, +o: Yes(B.looks_out(bd, u, v, f))) -> Yes(Am.off_tile(G.outside(G.Conveyor{}, B.ahead(4n+u, 4n+v, f, 1n), B.back(f), None{}), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)})):
  match bd:
    case B.Bounds{+l, +d, +r, +t}:
      Lo.next_off(f, a, b, u, v, l, d, r, t, i0, i1, pr, ps, B.shift_to(pt), B.shift_links(pl), free, o)

def back(bd: B.Bounds, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +i0: Yes(Z.cell_in(bd, a, b)), +i1: Yes(Z.cell_in(bd, 1n+a, 1n+b)), +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +f: Game.Rot, +o: Yes(B.looks_out(bd, u, v, f))) -> Yes(Am.off_tile(G.outside(G.Conveyor{}, B.ahead(4n+u, 4n+v, f, 2n), B.back(f), None{}), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)})):
  match bd:
    case B.Bounds{+l, +d, +r, +t}:
      Lo.back_off(f, a, b, u, v, l, d, r, t, i0, i1, pr, ps, B.shift_to(pt), B.shift_links(pl), free, o)

def void_off(at: Game.Link, +dir: Game.Rot, +t: G.Tile) -> Yes(Am.off_tile(G.outside(G.Void{}, at, dir, None{}), t)):
  match at:
    case Game.Link{x, y}:
      {==}

# ---- Lists of tiles that hand t nothing ----

def clear_app(xs: +List<G.Tile>, +ys: +List<G.Tile>, +t: G.Tile, +x: Yes(Am.clear( xs, t)), +y: Yes(Am.clear( ys, t))) -> Yes(Am.clear( S.app(xs, ys), t)):
  match xs:
    case Nil{}:
      y
    case Con{+q, +r}:
      R.and_i(Am.off_tile(q, t), Am.clear(S.app(r, ys), t), R.and_l(Am.off_tile(q, t), Am.clear(r, t), x), clear_app(r, ys, t, R.and_r(Am.off_tile(q, t), Am.clear(r, t), x), y))

def keep_clear(yes: Bool, l: G.Lead, +rest: +List<G.Lead>, +one: +List<G.Lead>, +t: G.Tile, +h: Yes(Am.clear( G.backs(l <> one), t)), +y: Yes(Am.clear( G.backs(rest), t))) -> Yes(Am.clear( G.backs(G.keep(yes, l, rest)), t)):
  match yes l:
    case True{} G.Lead{item, entry, +at, +dir, rate}:
      +q = {G.outside(G.Conveyor{}, at, dir, None{}) : G.Tile}
      R.and_i(Am.off_tile(q, t), Am.clear(G.backs(rest), t), R.and_l(Am.off_tile(q, t), Am.clear(G.backs(one), t), h), y)
    case False{} l:
      y

def rest_clear(l: G.Lead, +r: +List<G.Lead>, +t: G.Tile, +h: Yes(Am.clear( G.backs(l <> r), t))) -> Yes(Am.clear( G.backs(r), t)):
  match l:
    case G.Lead{item, entry, +at, +dir, rate}:
      R.and_r(Am.off_tile(G.outside(G.Conveyor{}, at, dir, None{}), t), Am.clear(G.backs(r), t), h)

def group_clear(ls: +List<G.Lead>, +item: Nat, +want: Bool, +t: G.Tile, +h: Yes(Am.clear( G.backs(ls), t))) -> Yes(Am.clear( G.backs(G.group(ls, item, want)), t)):
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +r}:
      keep_clear(Bool.not(Bool.xor(Nat.is_eq(G.lead_item(l), item), want)), l, G.group(r, item, want), r, t, h, group_clear(r, item, want, t, rest_clear(l, r, t, h)))

def both_clear(xs: +List<G.Lead>, +ys: +List<G.Lead>, +t: G.Tile, +x: Yes(Am.clear( G.backs(xs), t)), +y: Yes(Am.clear( G.backs(ys), t))) -> Yes(Am.clear( G.backs(List.append(&2, G.Lead, xs, ys)), t)):
  match xs:
    case Nil{}:
      y
    case Con{G.Lead{item, entry, +at, +dir, rate}, +r}:
      +q = {G.outside(G.Conveyor{}, at, dir, None{}) : G.Tile}
      R.and_i(Am.off_tile(q, t), Am.clear(G.backs(List.append(&2, G.Lead, r, ys)), t), R.and_l(Am.off_tile(q, t), Am.clear(G.backs(r), t), x), both_clear(r, ys, t, R.and_r(Am.off_tile(q, t), Am.clear(G.backs(r), t), x), y))

def grouped_clear(+ls: +List<G.Lead>, +t: G.Tile, +h: Yes(Am.clear( G.backs(ls), t))) -> Yes(Am.clear( G.backs(G.grouped(ls)), t)):
  both_clear(G.group(ls, G.first_item(ls), True{}), G.group(ls, G.first_item(ls), False{}), t, group_clear(ls, G.first_item(ls), True{}, t, h), group_clear(ls, G.first_item(ls), False{}, t, h))

# ---- Every port is the conveyor ----

# What an inlet or outlet at (x, y) comes to.
def Here(+x: Nat, +y: Nat, +u: Nat, +v: Nat) -> Data:
  M.Both({x == u : Nat}, {y == v : Nat})

def same_x(+x: Nat, +y: Nat, +u: Nat, +v: Nat, h: Here(x, y, u, v)) -> {x == u : Nat}:
  (e, r) = h
  e

def same_y(+x: Nat, +y: Nat, +u: Nat, +v: Nat, h: Here(x, y, u, v)) -> {y == v : Nat}:
  (e, r) = h
  r

def one_in(+x: Nat, +u: Nat, +h: Yes(M.inside(x, u, 1n))) -> {x == u : Nat}:
  A.le_antisym(x, u, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.K{1n}}}], [x, u], (A.succ_le_of_lt(x, Nat.add(u, 1n), R.and_r(Nat.is_le(u, x), Nat.is_lt(x, Nat.add(u, 1n)), h)), Unit{}), {==}), R.and_l(Nat.is_le(u, x), Nat.is_lt(x, Nat.add(u, 1n)), h))

def here(+x: Nat, +y: Nat, +u: Nat, +v: Nat, +h: Yes(M.inside(x, u, 1n) && M.inside(y, v, 1n))) -> Here(x, y, u, v):
  (one_in(x, u, R.and_l(M.inside(x, u, 1n), M.inside(y, v, 1n), h)), one_in(y, v, R.and_r(M.inside(x, u, 1n), M.inside(y, v, 1n), h)))

def placed(+x: Nat, +y: Nat, +u: Nat, +v: Nat, -F: Data, got: M.Both(Yes(M.inside(x, u, 1n) && M.inside(y, v, 1n)), F)) -> M.Both(Here(x, y, u, v), F):
  (+c, more) = got
  (here(x, y, u, v, c), more)

def self_in(+u: Nat) -> Yes(M.inside(u, u, 1n)):
  Z.both(Nat.is_le(u, u), Nat.is_lt(u, Nat.add(u, 1n)), A.le_refl(u), A.lt_of_succ_le(u, Nat.add(u, 1n), T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [u], Unit{}, {==})))


# ---- What the inlets add ----

def Leds(ld: G.Leads, +t: G.Tile) -> Data:
  match ld:
    case G.Leads{+es, +ls, gs}:
      M.Both(Yes(Am.clear( es, t)), Yes(Am.clear( G.backs(ls), t)))

def one_led(al: Bool, rest: G.Leads, +i: Nat, +k: Nat, +bd: B.Bounds, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +i0: Yes(Z.cell_in(bd, a, b)), +i1: Yes(Z.cell_in(bd, 1n+a, 1n+b)), +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +f: Game.Rot, +item: Nat, +rate: Rate.Rate, +o: Yes(B.looks_out(bd, u, v, f)), h: Leds(rest, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)})) ->
    Leds(G.join(G.led(G.belt_entry(al, G.Conveyor{}), Some{G.Spot{i, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}}}, k, 4n+u, 4n+v, f, item, rate), k, rest), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}):
  match al rest:
    case True{} G.Leads{+es, +ls, gs}:
      (h1, h2) = h
      (h1, R.and_i(Am.off_tile(G.outside(G.Conveyor{}, B.ahead(4n+u, 4n+v, f, 1n), B.back(f), None{}), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}), Am.clear(G.backs(ls), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}), next(bd, a, b, u, v, pr, ps, pt, pl, i0, i1, free, f, o), h2))
    case False{} G.Leads{+es, +ls, gs}:
      (h1, h2) = h
      (R.and_i(Am.off_tile(G.outside(G.Conveyor{}, B.ahead(4n+u, 4n+v, f, 1n), B.back(f), None{}), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}), Am.clear(es, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}), next(bd, a, b, u, v, pr, ps, pt, pl, i0, i1, free, f, o), h1),
        R.and_i(Am.off_tile(G.outside(G.Conveyor{}, B.ahead(4n+u, 4n+v, f, 2n), B.back(f), None{}), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}), Am.clear(G.backs(ls), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}), back(bd, a, b, u, v, pr, ps, pt, pl, i0, i1, free, f, o), h2))

def led_at(+x: Nat, +y: Nat, +ts: +List<G.Tile>, +tn: +List<G.Tile>, +i: Nat, +bd: B.Bounds, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +i0: Yes(Z.cell_in(bd, a, b)), +i1: Yes(Z.cell_in(bd, 1n+a, 1n+b)), +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +f: Game.Rot, +item: Nat, +rate: Rate.Rate, +k: Nat, +rest: G.Leads, +ef: {G.find(tn, 0n, 4n+u, 4n+v) == Some{G.Spot{i, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}}} : Maybe<&2, G.Spot>}, facts: M.Both(Here(x, y, u, v), Yes(B.looks_out(bd, x, y, f))), h: Leds(rest, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)})) ->
    Leds(G.join(G.led(G.entry_kind(G.find(tn, 0n, 4n+x, 4n+y), f, rate), G.find(tn, 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, f, item, rate), k, rest), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}):
  (+w, +lo) = facts
  +ex = {same_x(x, y, u, v, w) : {x == u : Nat}}
  +ey = {same_y(x, y, u, v, w) : {y == v : Nat}}
  +o = {(%ex : Yes(B.looks_out(bd, _, v, f)); (%ey : Yes(B.looks_out(bd, x, _, f)); lo)) : Yes(B.looks_out(bd, u, v, f))}
  %Equal.sym(Nat, x, u, ex) : Leds(G.join(G.led(G.entry_kind(G.find(tn, 0n, 4n+_, 4n+y), f, rate), G.find(tn, 0n, 4n+_, 4n+y), k, 4n+_, 4n+y, f, item, rate), k, rest), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)})
  %Equal.sym(Nat, y, v, ey) : Leds(G.join(G.led(G.entry_kind(G.find(tn, 0n, 4n+u, 4n+_), f, rate), G.find(tn, 0n, 4n+u, 4n+_), k, 4n+u, 4n+_, f, item, rate), k, rest), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)})
  %Equal.sym(Maybe<&2, G.Spot>, G.find(tn, 0n, 4n+u, 4n+v), Some{G.Spot{i, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}}}, ef) : Leds(G.join(G.led(G.entry_kind(_, f, rate), _, k, 4n+u, 4n+v, f, item, rate), k, rest), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)})
  one_led(P.same_rot(rot, B.back(f)), rest, i, k, bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, i0, i1, free, f, item, rate, o, h)

# ---- What the outlets add ----

def Drn(dr: G.Drains, +t: G.Tile) -> Data:
  match dr:
    case G.Drains{+es, +vs}:
      M.Both(Yes(Am.clear( es, t)), Yes(Am.clear( vs, t)))

def one_drain(s: Bool, +hs: Yes(s), +x: Nat, +y: Nat, +f: Game.Rot, rest: G.Drains, +t: G.Tile, h: Drn(rest, t)) -> Drn(G.drain(s, x, y, f, rest), t):
  match s rest:
    case True{} G.Drains{+es, +vs}:
      (h1, h2) = h
      (h1, R.and_i(Am.off_tile(G.outside(G.Void{}, B.ahead(x, y, f, 1n), f, None{}), t), Am.clear(vs, t), void_off(B.ahead(x, y, f, 1n), f, t), h2))
    case False{} rest:
      Empty.absurd(Drn(G.drain(False{}, x, y, f, rest), t), M.clash(hs))

def drain_at(+x: Nat, +y: Nat, +ts: +List<G.Tile>, +tn: +List<G.Tile>, +i: Nat, +bd: B.Bounds, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +i0: Yes(Z.cell_in(bd, a, b)), +i1: Yes(Z.cell_in(bd, 1n+a, 1n+b)), +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +f: Game.Rot, +rest: G.Drains, +ef: {G.find(tn, 0n, 4n+u, 4n+v) == Some{G.Spot{i, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}}} : Maybe<&2, G.Spot>}, facts: M.Both(Here(x, y, u, v), M.Both(Yes(B.looks_out(bd, x, y, f)), Yes(P.same_rot(rot, f)))), h: Drn(rest, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)})) ->
    Drn(G.drain(G.faces_out(G.find(tn, 0n, 4n+x, 4n+y), f), 4n+x, 4n+y, f, rest), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}):
  (+w, +more) = facts
  +lo = {T.first(Yes(B.looks_out(bd, x, y, f)), Yes(P.same_rot(rot, f)), more) : Yes(B.looks_out(bd, x, y, f))}
  +sr = {T.second(Yes(B.looks_out(bd, x, y, f)), Yes(P.same_rot(rot, f)), more) : Yes(P.same_rot(rot, f))}
  +ex = {same_x(x, y, u, v, w) : {x == u : Nat}}
  +ey = {same_y(x, y, u, v, w) : {y == v : Nat}}
  one_drain(G.faces_out(G.find(tn, 0n, 4n+x, 4n+y), f),
    (%Equal.sym(Nat, x, u, ex) : Yes(G.faces_out(G.find(tn, 0n, 4n+_, 4n+y), f));
      %Equal.sym(Nat, y, v, ey) : Yes(G.faces_out(G.find(tn, 0n, 4n+u, 4n+_), f))
      %Equal.sym(Maybe<&2, G.Spot>, G.find(tn, 0n, 4n+u, 4n+v), Some{G.Spot{i, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}}}, ef) : Yes(G.faces_out(_, f))
      sr), 4n+x, 4n+y, f, rest, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, h)

def rot_is(a: Game.Rot, b: Game.Rot, h: Yes(P.same_rot(a, b))) -> {a == b : Game.Rot}:
  match a b:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      Empty.absurd({Game.East{} == Game.North{} : Game.Rot}, M.clash(h))
    case Game.East{} Game.West{}:
      Empty.absurd({Game.East{} == Game.West{} : Game.Rot}, M.clash(h))
    case Game.East{} Game.South{}:
      Empty.absurd({Game.East{} == Game.South{} : Game.Rot}, M.clash(h))
    case Game.North{} Game.East{}:
      Empty.absurd({Game.North{} == Game.East{} : Game.Rot}, M.clash(h))
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      Empty.absurd({Game.North{} == Game.West{} : Game.Rot}, M.clash(h))
    case Game.North{} Game.South{}:
      Empty.absurd({Game.North{} == Game.South{} : Game.Rot}, M.clash(h))
    case Game.West{} Game.East{}:
      Empty.absurd({Game.West{} == Game.East{} : Game.Rot}, M.clash(h))
    case Game.West{} Game.North{}:
      Empty.absurd({Game.West{} == Game.North{} : Game.Rot}, M.clash(h))
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      Empty.absurd({Game.West{} == Game.South{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.East{}:
      Empty.absurd({Game.South{} == Game.East{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.North{}:
      Empty.absurd({Game.South{} == Game.North{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.West{}:
      Empty.absurd({Game.South{} == Game.West{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.South{}:
      {==}

def points_at(+bd: B.Bounds, +u: Nat, +v: Nat, +rot: Game.Rot, +x: Nat, +y: Nat, +f: Game.Rot, facts: M.Both(Here(x, y, u, v), M.Both(Yes(B.looks_out(bd, x, y, f)), Yes(P.same_rot(rot, f))))) -> Yes(B.looks_out(bd, u, v, rot)):
  (+w, +more) = facts
  +lo = {T.first(Yes(B.looks_out(bd, x, y, f)), Yes(P.same_rot(rot, f)), more) : Yes(B.looks_out(bd, x, y, f))}
  +sr = {T.second(Yes(B.looks_out(bd, x, y, f)), Yes(P.same_rot(rot, f)), more) : Yes(P.same_rot(rot, f))}
  +ex = {same_x(x, y, u, v, w) : {x == u : Nat}}
  +ey = {same_y(x, y, u, v, w) : {y == v : Nat}}
  %Equal.sym(Game.Rot, rot, f, rot_is(rot, f, sr)) : Yes(B.looks_out(bd, u, v, _))
  %ex : Yes(B.looks_out(bd, _, v, f))
  %ey : Yes(B.looks_out(bd, x, _, f))
  lo

def led_extra(ld: G.Leads, +t: G.Tile, h: Leds(ld, t)) -> Yes(Am.clear( G.extra_of(ld), t)):
  match ld:
    case G.Leads{+es, +ls, gs}:
      (h1, h2) = h
      h1

def led_backs(ld: G.Leads, +t: G.Tile, h: Leds(ld, t)) -> Yes(Am.clear( G.backs(G.leads_of(ld)), t)):
  match ld:
    case G.Leads{+es, +ls, gs}:
      (h1, h2) = h
      h2

def drn_extra(dr: G.Drains, +t: G.Tile, h: Drn(dr, t)) -> Yes(Am.clear( G.drain_extra(dr), t)):
  match dr:
    case G.Drains{+es, +vs}:
      (h1, h2) = h
      h1

def drn_voids(dr: G.Drains, +t: G.Tile, h: Drn(dr, t)) -> Yes(Am.clear( G.voids_of(dr), t)):
  match dr:
    case G.Drains{+es, +vs}:
      (h1, h2) = h
      h2

# ---- The two orders ----


def in_pick0(p: Bool, c: Bool, +bd: B.Bounds, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +x: Nat, +y: Nat, +f: Game.Rot, +item: Nat, +rate: Rate.Rate, +h: Yes(L.inlet_at(G.hit(p, 0n, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, z => G.hit(c, 1n, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, zz => None{})), Rs.graphite(), bd, x, y, f, item, rate))) -> M.Both(Yes(c), Yes(B.looks_out(bd, x, y, f))):
  match p c:
    case True{} True{}:
      Empty.absurd(M.Both(Yes(True{}), Yes(B.looks_out(bd, x, y, f))), M.clash(h))
    case True{} False{}:
      Empty.absurd(M.Both(Yes(False{}), Yes(B.looks_out(bd, x, y, f))), M.clash(h))
    case False{} True{}:
      ({==}, R.and_l(B.looks_out(bd, x, y, f), L.is_input(Rs.graphite(), item) && Rate.is_le(rate, L.carries(G.Conveyor{})), h))
    case False{} False{}:
      Empty.absurd(M.Both(Yes(False{}), Yes(B.looks_out(bd, x, y, f))), M.clash(h))

def in_here0(+bd: B.Bounds, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +x: Nat, +y: Nat, +f: Game.Rot, +item: Nat, +rate: Rate.Rate, +h: Yes(L.inlet_at(G.find([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], 0n, x, y), Rs.graphite(), bd, x, y, f, item, rate))) -> M.Both(Here(x, y, u, v), Yes(B.looks_out(bd, x, y, f))):
  placed(x, y, u, v, Yes(B.looks_out(bd, x, y, f)), in_pick0(M.inside(x, a, 2n) && M.inside(y, b, 2n), M.inside(x, u, 1n) && M.inside(y, v, 1n), bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, x, y, f, item, rate, h))

def out_pick0(p: Bool, c: Bool, +bd: B.Bounds, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +x: Nat, +y: Nat, +f: Game.Rot, +h: Yes(L.outlet_at(G.hit(p, 0n, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, z => G.hit(c, 1n, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, zz => None{})), bd, x, y, f))) -> M.Both(Yes(c), M.Both(Yes(B.looks_out(bd, x, y, f)), Yes(P.same_rot(rot, f)))):
  match p c:
    case True{} True{}:
      Empty.absurd(M.Both(Yes(True{}), M.Both(Yes(B.looks_out(bd, x, y, f)), Yes(P.same_rot(rot, f)))), M.clash(h))
    case True{} False{}:
      Empty.absurd(M.Both(Yes(False{}), M.Both(Yes(B.looks_out(bd, x, y, f)), Yes(P.same_rot(rot, f)))), M.clash(h))
    case False{} True{}:
      ({==}, (R.and_l(B.looks_out(bd, x, y, f), P.same_rot(rot, f), h), R.and_r(B.looks_out(bd, x, y, f), P.same_rot(rot, f), h)))
    case False{} False{}:
      Empty.absurd(M.Both(Yes(False{}), M.Both(Yes(B.looks_out(bd, x, y, f)), Yes(P.same_rot(rot, f)))), M.clash(h))

def out_here0(+bd: B.Bounds, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +x: Nat, +y: Nat, +f: Game.Rot, +h: Yes(L.outlet_at(G.find([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], 0n, x, y), bd, x, y, f))) -> M.Both(Here(x, y, u, v), M.Both(Yes(B.looks_out(bd, x, y, f)), Yes(P.same_rot(rot, f)))):
  placed(x, y, u, v, M.Both(Yes(B.looks_out(bd, x, y, f)), Yes(P.same_rot(rot, f))), out_pick0(M.inside(x, a, 2n) && M.inside(y, b, 2n), M.inside(x, u, 1n) && M.inside(y, v, 1n), bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, x, y, f, h))

def found0(+a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n))) -> {G.find([G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}], 0n, 4n+u, 4n+v) == Some{G.Spot{1n, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}}} : Maybe<&2, G.Spot>}:
  %Equal.sym(Bool, M.inside(u, a, 2n) && M.inside(v, b, 2n), False{}, free) : {G.hit(_, 0n, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, z => G.find([G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}], 1n, 4n+u, 4n+v)) == Some{G.Spot{1n, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}}} : Maybe<&2, G.Spot>}
  %Equal.sym(Bool, M.inside(u, u, 1n) && M.inside(v, v, 1n), True{}, Z.both(M.inside(u, u, 1n), M.inside(v, v, 1n), self_in(u), self_in(v))) : {G.hit(_, 1n, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, z => None{}) == Some{G.Spot{1n, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}}} : Maybe<&2, G.Spot>}
  {==}

def leads_clear0(ins: +List<G.Inlet>, +k: Nat, +bd: B.Bounds, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +i0: Yes(Z.cell_in(bd, a, b)), +i1: Yes(Z.cell_in(bd, 1n+a, 1n+b)), +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +ef: {G.find([G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}], 0n, 4n+u, 4n+v) == Some{G.Spot{1n, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}}} : Maybe<&2, G.Spot>}, +ok: Yes(L.inlets_ok(ins, Rs.graphite(), [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], bd))) -> Leds(G.leads(ins, [G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}], k), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}):
  match ins:
    case Nil{}:
      ({==}, {==})
    case Con{G.Inlet{+x, +y, +f, +item, +rate}, +r}:
      +one = {L.inlet_at(G.find([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], 0n, x, y), Rs.graphite(), bd, x, y, f, item, rate) : Bool}
      +more = {L.inlets_ok(r, Rs.graphite(), [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], bd) : Bool}
      +l = {G.led(G.entry_kind(G.find([G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}], 0n, 4n+x, 4n+y), f, rate), G.find([G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}], 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, f, item, rate) : G.Led}
      led_at(x, y, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], [G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}], 1n, bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, i0, i1, free, f, item, rate, k, G.leads(r, [G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}], G.next(l, k)), ef, in_here0(bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, x, y, f, item, rate, R.and_l(one, more, ok)),
        leads_clear0(r, G.next(l, k), bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, i0, i1, free, ef, R.and_r(one, more, ok)))

def drains_clear0(outs: +List<P.Outlet>, +bd: B.Bounds, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +i0: Yes(Z.cell_in(bd, a, b)), +i1: Yes(Z.cell_in(bd, 1n+a, 1n+b)), +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +ef: {G.find([G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}], 0n, 4n+u, 4n+v) == Some{G.Spot{1n, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}}} : Maybe<&2, G.Spot>}, +ok: Yes(L.outlets_ok(outs, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], bd))) -> Drn(G.drains(outs, [G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}]), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}):
  match outs:
    case Nil{}:
      ({==}, {==})
    case Con{P.Outlet{+x, +y, +f}, +r}:
      +one = {L.outlet_at(G.find([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], 0n, x, y), bd, x, y, f) : Bool}
      +more = {L.outlets_ok(r, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], bd) : Bool}
      drain_at(x, y, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], [G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}], 1n, bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, i0, i1, free, f, G.drains(r, [G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}]), ef, out_here0(bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, x, y, f, R.and_l(one, more, ok)), drains_clear0(r, bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, i0, i1, free, ef, R.and_r(one, more, ok)))

# The conveyor is an outlet, so it points out.
def points_out0(outs: +List<P.Outlet>, +bd: B.Bounds, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +i0: Yes(Z.cell_in(bd, a, b)), +i1: Yes(Z.cell_in(bd, 1n+a, 1n+b)), +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +some: Yes(B.some_outlet(outs)), +ok: Yes(L.outlets_ok(outs, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], bd))) -> Yes(B.looks_out(bd, u, v, rot)):
  match outs:
    case Nil{}:
      Empty.absurd(Yes(B.looks_out(bd, u, v, rot)), M.clash(some))
    case Con{P.Outlet{+x, +y, +f}, +r}:
      points_at(bd, u, v, rot, x, y, f, out_here0(bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, x, y, f, R.and_l(L.outlet_at(G.find([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], 0n, x, y), bd, x, y, f), L.outlets_ok(r, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], bd), ok)))

def around_clear0(+ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +bd: B.Bounds, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +i0: Yes(Z.cell_in(bd, a, b)), +i1: Yes(Z.cell_in(bd, 1n+a, 1n+b)), +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +ef: {G.find([G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}], 0n, 4n+u, 4n+v) == Some{G.Spot{1n, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}}} : Maybe<&2, G.Spot>}, +oi: Yes(L.inlets_ok(ins, Rs.graphite(), [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], bd)), +oo: Yes(L.outlets_ok(outs, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], bd))) -> Yes(Am.clear( S.around(ins, outs, [G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}]), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)})):
  +ld = {G.leads(ins, [G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}], G.tlen([G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}])) : G.Leads}
  +dr = {G.drains(outs, [G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}]) : G.Drains}
  +la = {leads_clear0(ins, G.tlen([G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}]), bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, i0, i1, free, ef, oi) : Leds(ld, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)})}
  +dc = {drains_clear0(outs, bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, i0, i1, free, ef, oo) : Drn(dr, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)})}
  clear_app(G.extra_of(ld), S.app(G.drain_extra(dr), S.app(G.backs(G.grouped(G.leads_of(ld))), G.voids_of(dr))), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, led_extra(ld, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, la),
    clear_app(G.drain_extra(dr), S.app(G.backs(G.grouped(G.leads_of(ld))), G.voids_of(dr)), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, drn_extra(dr, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, dc),
      clear_app(G.backs(G.grouped(G.leads_of(ld))), G.voids_of(dr), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, grouped_clear(G.leads_of(ld), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, led_backs(ld, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, la)), drn_voids(dr, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, dc))))


def stands0(+a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>) -> Yes(Z.stands([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], a, b)):
  Z.or_a(Nat.is_eq(a, a) && Nat.is_eq(b, b), False{}, Z.both(Nat.is_eq(a, a), Nat.is_eq(b, b), A.is_eq_refl(a), A.is_eq_refl(b)))

def port0(+a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>) -> Yes(Z.has(2n, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], u, v)):
  Z.or_a(M.inside(u, u, 1n) && M.inside(v, v, 1n), False{}, Z.both(M.inside(u, u, 1n), M.inside(v, v, 1n), self_in(u), self_in(v)))

# No press works in the print press + conveyor.
def idle0(+wide: Nat, +high: Nat, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +ap: Yes(G.apart([G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}])), +some: Yes(B.some_outlet(outs)),
  +oi: Yes(L.inlets_ok(ins, Rs.graphite(), [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]))), +oo: Yes(L.outlets_ok(outs, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}])))) -> {Am.handed(G.Design{G.Layout{wide, high, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]}, ins, outs, grid}) == 0n : Nat}:
  +bd = {L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]) : B.Bounds}
  +k = {stands0(a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql) : Yes(Z.stands([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], a, b))}
  +i0 = {Z.in_box(0n, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], a, b, Z.under([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], a, b, a, b, k, Z.both(M.inside(a, a, 2n), M.inside(b, b, 2n), Z.first_in(a), Z.first_in(b)))) : Yes(Z.cell_in(bd, a, b))}
  +i1 = {Z.in_box(0n, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], 1n+a, 1n+b, Z.under([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], a, b, 1n+a, 1n+b, k, Z.both(M.inside(1n+a, a, 2n), M.inside(1n+b, b, 2n), Z.corner_in(a), Z.corner_in(b)))) : Yes(Z.cell_in(bd, 1n+a, 1n+b))}
  +free = {M.snd(Yes(Z.cell_in(bd, u, v)), M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), Z.site_at(2n, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], a, b, u, v, ap, {==}, {==}, k, port0(a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql))) : M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n))}
  +ef = {found0(a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, free) : {G.find([G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}], 0n, 4n+u, 4n+v) == Some{G.Spot{1n, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}}} : Maybe<&2, G.Spot>}}
  +ow = {own(bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, i0, i1, free, points_out0(outs, bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, i0, i1, free, some, oo)) : Yes(Am.off_tile(G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}))}
  +ar = {around_clear0(ins, outs, bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, i0, i1, free, ef, oi, oo) : Yes(Am.clear( S.around(ins, outs, [G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}]), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}))}
  %Equal.sym(Bool, Am.clear(S.app([G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}], S.around(ins, outs, [G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}])), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}), True{}, R.and_i(Am.off_tile(G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}), Am.clear(S.around(ins, outs, [G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}]), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}), ow, ar)) : {Nat.add(R.bit(Bool.and(True{}, Bool.not(_))), 0n) == 0n : Nat}
  {==}

def in_pick1(p: Bool, c: Bool, +bd: B.Bounds, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +x: Nat, +y: Nat, +f: Game.Rot, +item: Nat, +rate: Rate.Rate, +h: Yes(L.inlet_at(G.hit(c, 0n, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, z => G.hit(p, 1n, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, zz => None{})), Rs.graphite(), bd, x, y, f, item, rate))) -> M.Both(Yes(c), Yes(B.looks_out(bd, x, y, f))):
  match p c:
    case True{} True{}:
      ({==}, R.and_l(B.looks_out(bd, x, y, f), L.is_input(Rs.graphite(), item) && Rate.is_le(rate, L.carries(G.Conveyor{})), h))
    case True{} False{}:
      Empty.absurd(M.Both(Yes(False{}), Yes(B.looks_out(bd, x, y, f))), M.clash(h))
    case False{} True{}:
      ({==}, R.and_l(B.looks_out(bd, x, y, f), L.is_input(Rs.graphite(), item) && Rate.is_le(rate, L.carries(G.Conveyor{})), h))
    case False{} False{}:
      Empty.absurd(M.Both(Yes(False{}), Yes(B.looks_out(bd, x, y, f))), M.clash(h))

def in_here1(+bd: B.Bounds, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +x: Nat, +y: Nat, +f: Game.Rot, +item: Nat, +rate: Rate.Rate, +h: Yes(L.inlet_at(G.find([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], 0n, x, y), Rs.graphite(), bd, x, y, f, item, rate))) -> M.Both(Here(x, y, u, v), Yes(B.looks_out(bd, x, y, f))):
  placed(x, y, u, v, Yes(B.looks_out(bd, x, y, f)), in_pick1(M.inside(x, a, 2n) && M.inside(y, b, 2n), M.inside(x, u, 1n) && M.inside(y, v, 1n), bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, x, y, f, item, rate, h))

def out_pick1(p: Bool, c: Bool, +bd: B.Bounds, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +x: Nat, +y: Nat, +f: Game.Rot, +h: Yes(L.outlet_at(G.hit(c, 0n, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, z => G.hit(p, 1n, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, zz => None{})), bd, x, y, f))) -> M.Both(Yes(c), M.Both(Yes(B.looks_out(bd, x, y, f)), Yes(P.same_rot(rot, f)))):
  match p c:
    case True{} True{}:
      ({==}, (R.and_l(B.looks_out(bd, x, y, f), P.same_rot(rot, f), h), R.and_r(B.looks_out(bd, x, y, f), P.same_rot(rot, f), h)))
    case True{} False{}:
      Empty.absurd(M.Both(Yes(False{}), M.Both(Yes(B.looks_out(bd, x, y, f)), Yes(P.same_rot(rot, f)))), M.clash(h))
    case False{} True{}:
      ({==}, (R.and_l(B.looks_out(bd, x, y, f), P.same_rot(rot, f), h), R.and_r(B.looks_out(bd, x, y, f), P.same_rot(rot, f), h)))
    case False{} False{}:
      Empty.absurd(M.Both(Yes(False{}), M.Both(Yes(B.looks_out(bd, x, y, f)), Yes(P.same_rot(rot, f)))), M.clash(h))

def out_here1(+bd: B.Bounds, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +x: Nat, +y: Nat, +f: Game.Rot, +h: Yes(L.outlet_at(G.find([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], 0n, x, y), bd, x, y, f))) -> M.Both(Here(x, y, u, v), M.Both(Yes(B.looks_out(bd, x, y, f)), Yes(P.same_rot(rot, f)))):
  placed(x, y, u, v, M.Both(Yes(B.looks_out(bd, x, y, f)), Yes(P.same_rot(rot, f))), out_pick1(M.inside(x, a, 2n) && M.inside(y, b, 2n), M.inside(x, u, 1n) && M.inside(y, v, 1n), bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, x, y, f, h))

def found1(+a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n))) -> {G.find([G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}], 0n, 4n+u, 4n+v) == Some{G.Spot{0n, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}}} : Maybe<&2, G.Spot>}:
  %Equal.sym(Bool, M.inside(u, u, 1n) && M.inside(v, v, 1n), True{}, Z.both(M.inside(u, u, 1n), M.inside(v, v, 1n), self_in(u), self_in(v))) : {G.hit(_, 0n, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, z => G.find([G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}], 1n, 4n+u, 4n+v)) == Some{G.Spot{0n, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}}} : Maybe<&2, G.Spot>}
  {==}

def leads_clear1(ins: +List<G.Inlet>, +k: Nat, +bd: B.Bounds, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +i0: Yes(Z.cell_in(bd, a, b)), +i1: Yes(Z.cell_in(bd, 1n+a, 1n+b)), +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +ef: {G.find([G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}], 0n, 4n+u, 4n+v) == Some{G.Spot{0n, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}}} : Maybe<&2, G.Spot>}, +ok: Yes(L.inlets_ok(ins, Rs.graphite(), [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], bd))) -> Leds(G.leads(ins, [G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}], k), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}):
  match ins:
    case Nil{}:
      ({==}, {==})
    case Con{G.Inlet{+x, +y, +f, +item, +rate}, +r}:
      +one = {L.inlet_at(G.find([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], 0n, x, y), Rs.graphite(), bd, x, y, f, item, rate) : Bool}
      +more = {L.inlets_ok(r, Rs.graphite(), [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], bd) : Bool}
      +l = {G.led(G.entry_kind(G.find([G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}], 0n, 4n+x, 4n+y), f, rate), G.find([G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}], 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, f, item, rate) : G.Led}
      led_at(x, y, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], [G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}], 0n, bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, i0, i1, free, f, item, rate, k, G.leads(r, [G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}], G.next(l, k)), ef, in_here1(bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, x, y, f, item, rate, R.and_l(one, more, ok)),
        leads_clear1(r, G.next(l, k), bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, i0, i1, free, ef, R.and_r(one, more, ok)))

def drains_clear1(outs: +List<P.Outlet>, +bd: B.Bounds, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +i0: Yes(Z.cell_in(bd, a, b)), +i1: Yes(Z.cell_in(bd, 1n+a, 1n+b)), +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +ef: {G.find([G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}], 0n, 4n+u, 4n+v) == Some{G.Spot{0n, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}}} : Maybe<&2, G.Spot>}, +ok: Yes(L.outlets_ok(outs, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], bd))) -> Drn(G.drains(outs, [G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}]), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}):
  match outs:
    case Nil{}:
      ({==}, {==})
    case Con{P.Outlet{+x, +y, +f}, +r}:
      +one = {L.outlet_at(G.find([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], 0n, x, y), bd, x, y, f) : Bool}
      +more = {L.outlets_ok(r, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], bd) : Bool}
      drain_at(x, y, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], [G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}], 0n, bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, i0, i1, free, f, G.drains(r, [G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}]), ef, out_here1(bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, x, y, f, R.and_l(one, more, ok)), drains_clear1(r, bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, i0, i1, free, ef, R.and_r(one, more, ok)))

# The conveyor is an outlet, so it points out.
def points_out1(outs: +List<P.Outlet>, +bd: B.Bounds, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +i0: Yes(Z.cell_in(bd, a, b)), +i1: Yes(Z.cell_in(bd, 1n+a, 1n+b)), +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +some: Yes(B.some_outlet(outs)), +ok: Yes(L.outlets_ok(outs, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], bd))) -> Yes(B.looks_out(bd, u, v, rot)):
  match outs:
    case Nil{}:
      Empty.absurd(Yes(B.looks_out(bd, u, v, rot)), M.clash(some))
    case Con{P.Outlet{+x, +y, +f}, +r}:
      points_at(bd, u, v, rot, x, y, f, out_here1(bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, x, y, f, R.and_l(L.outlet_at(G.find([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], 0n, x, y), bd, x, y, f), L.outlets_ok(r, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], bd), ok)))

def around_clear1(+ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +bd: B.Bounds, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +i0: Yes(Z.cell_in(bd, a, b)), +i1: Yes(Z.cell_in(bd, 1n+a, 1n+b)), +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +ef: {G.find([G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}], 0n, 4n+u, 4n+v) == Some{G.Spot{0n, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}}} : Maybe<&2, G.Spot>}, +oi: Yes(L.inlets_ok(ins, Rs.graphite(), [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], bd)), +oo: Yes(L.outlets_ok(outs, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], bd))) -> Yes(Am.clear( S.around(ins, outs, [G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}]), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)})):
  +ld = {G.leads(ins, [G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}], G.tlen([G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}])) : G.Leads}
  +dr = {G.drains(outs, [G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}]) : G.Drains}
  +la = {leads_clear1(ins, G.tlen([G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}]), bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, i0, i1, free, ef, oi) : Leds(ld, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)})}
  +dc = {drains_clear1(outs, bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, i0, i1, free, ef, oo) : Drn(dr, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)})}
  clear_app(G.extra_of(ld), S.app(G.drain_extra(dr), S.app(G.backs(G.grouped(G.leads_of(ld))), G.voids_of(dr))), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, led_extra(ld, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, la),
    clear_app(G.drain_extra(dr), S.app(G.backs(G.grouped(G.leads_of(ld))), G.voids_of(dr)), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, drn_extra(dr, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, dc),
      clear_app(G.backs(G.grouped(G.leads_of(ld))), G.voids_of(dr), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, grouped_clear(G.leads_of(ld), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, led_backs(ld, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, la)), drn_voids(dr, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}, dc))))


def stands1(+a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>) -> Yes(Z.stands([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], a, b)):
  Z.or_a(Nat.is_eq(a, a) && Nat.is_eq(b, b), False{}, Z.both(Nat.is_eq(a, a), Nat.is_eq(b, b), A.is_eq_refl(a), A.is_eq_refl(b)))

def port1(+a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>) -> Yes(Z.has(2n, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], u, v)):
  Z.or_a(M.inside(u, u, 1n) && M.inside(v, v, 1n), False{}, Z.both(M.inside(u, u, 1n), M.inside(v, v, 1n), self_in(u), self_in(v)))

# No press works in the print conveyor + press.
def idle1(+wide: Nat, +high: Nat, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +ap: Yes(G.apart([G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}])), +some: Yes(B.some_outlet(outs)),
  +oi: Yes(L.inlets_ok(ins, Rs.graphite(), [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]))), +oo: Yes(L.outlets_ok(outs, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}])))) -> {Am.handed(G.Design{G.Layout{wide, high, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]}, ins, outs, grid}) == 0n : Nat}:
  +bd = {L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]) : B.Bounds}
  +k = {stands1(a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql) : Yes(Z.stands([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], a, b))}
  +i0 = {Z.in_box(0n, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], a, b, Z.under([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], a, b, a, b, k, Z.both(M.inside(a, a, 2n), M.inside(b, b, 2n), Z.first_in(a), Z.first_in(b)))) : Yes(Z.cell_in(bd, a, b))}
  +i1 = {Z.in_box(0n, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], 1n+a, 1n+b, Z.under([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], a, b, 1n+a, 1n+b, k, Z.both(M.inside(1n+a, a, 2n), M.inside(1n+b, b, 2n), Z.corner_in(a), Z.corner_in(b)))) : Yes(Z.cell_in(bd, 1n+a, 1n+b))}
  +free = {M.snd(Yes(Z.cell_in(bd, u, v)), M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), Z.site_at(2n, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], a, b, u, v, ap, {==}, {==}, k, port1(a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql))) : M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n))}
  +ef = {found1(a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, free) : {G.find([G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}], 0n, 4n+u, 4n+v) == Some{G.Spot{0n, G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}}} : Maybe<&2, G.Spot>}}
  +ow = {own(bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, i0, i1, free, points_out1(outs, bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, i0, i1, free, some, oo)) : Yes(Am.off_tile(G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}))}
  +ar = {around_clear1(ins, outs, bd, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, i0, i1, free, ef, oi, oo) : Yes(Am.clear( S.around(ins, outs, [G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}]), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}))}
  %Equal.sym(Bool, Am.clear(S.app([G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}], S.around(ins, outs, [G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}])), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}), True{}, R.and_i(Am.off_tile(G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}), Am.clear(S.around(ins, outs, [G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, B.shift_to(qt), B.shift_links(ql)}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}]), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, B.shift_to(pt), B.shift_links(pl)}), ow, ar)) : {Nat.add(R.bit(Bool.and(True{}, Bool.not(_))), 0n) == 0n : Nat}
  {==}

