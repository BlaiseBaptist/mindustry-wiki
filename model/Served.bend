import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Final.bend as F
import ./Flow.bend as Fl
import ./Handover.bend as H
import ./Law.bend as L
import ./Machine.bend as M
import ./PortFacts.bend as PF
import ./Rate.bend as Rate
import ./ReachPrint.bend as RP
import ./Reach.bend as Re
import ./SharedSize.bend as S
import ./Timing.bend as T
import ./Yield.bend as Y

# What a print that works and needs all its smelters gives each of them: a list of blocks that brings it coal, one for
# sand and one for its silicon, in the sense of ChainLoad (a plastanium conveyor takes only if it loads), and a power
# node of the print that touches it or has it in its laser. Flow.all_makers says the same of Chain's lists.

def Yes(b: Bool) -> Data:
  M.Yes(b)

def maker_sm(+d: B.Design, +i: Nat, +h: Yes(CL.maker(d, i))) -> Yes(Fl.sm_at(C.places(d), i)):
  match d:
    case B.Design{B.Layout{+w, +hi, +tiles}, +ins, +outs, +grid}:
      +us = B.shift(tiles)
      +ts = {PF.ground(tiles, ins, outs) : +List<B.Tile>}
      +on = B.power(ts, B.grid_nodes(grid, us), B.grid_of(B.leads(ins, us, B.tlen(us))))
      +e = {B.Design{B.Layout{w, hi, tiles}, ins, outs, grid} : B.Design}
      Fl.lit_tile(List.get(&2, B.Tile, ts, i), ts, on, i, {==}, M.left(C.lit(List.get(&2, B.Part, C.parts(e), i)), C.has(CL.reach(False{}, C.feeds(e), C.places(e), M.Coal{}), C.body(i)) &&
        (C.has(CL.reach(False{}, C.feeds(e), C.places(e), M.Sand{}), C.body(i)) && C.has(CL.reach(True{}, Nil{}, C.places(e), M.Silicon{}), C.body(i))), h))

def count_sms(+d: B.Design, n: Nat) -> T.Le(CL.count(d, n), Fl.sms(C.places(d), n)):
  match n:
    case 0n:
      {==}
    case 1n++i:
      A.add_le_add(M.ones(CL.maker(d, i)), M.ones(Fl.sm_at(C.places(d), i)), CL.count(d, i), Fl.sms(C.places(d), i), Fl.ones_le(CL.maker(d, i), Fl.sm_at(C.places(d), i), +h => maker_sm(d, i, h)), count_sms(d, i))

def each_step(+d: B.Design, +m: Nat, +i: Nat, t: (Yes(Fl.sm_at(C.places(d), m)) -> Yes(CL.maker(d, m))) & T.Le(Fl.sms(C.places(d), m), CL.count(d, m)), +s: Yes(Fl.sm_at(C.places(d), i)),
    l: {i == m : Nat} | Yes(Nat.is_lt(i, m)), more: T.Le(Fl.sms(C.places(d), m), CL.count(d, m)) -> Yes(Nat.is_lt(i, m)) -> Yes(CL.maker(d, i))) -> Yes(CL.maker(d, i)):
  match t l:
    case (f, g) Inl{+e}:
      %Equal.sym(Nat, i, m, e) : Yes(CL.maker(d, _))
      f((%e : Yes(Fl.sm_at(C.places(d), _)) s))
    case (f, g) Inr{y}:
      more(g, y)

def each_maker(+d: B.Design, n: Nat, +i: Nat, +h: T.Le(Fl.sms(C.places(d), n), CL.count(d, n)), +l: Yes(Nat.is_lt(i, n)), +s: Yes(Fl.sm_at(C.places(d), i))) -> Yes(CL.maker(d, i)):
  match n:
    case 0n:
      Empty.absurd(Yes(CL.maker(d, i)), A.not_lt_zero(i, l))
    case 1n++m:
      each_step(d, m, i, Fl.tight(CL.maker(d, m), Fl.sm_at(C.places(d), m), CL.count(d, m), Fl.sms(C.places(d), m), +z => maker_sm(d, m, z), count_sms(d, m), h), s, Fl.lt_split(i, m, l), +x => +y => each_maker(d, m, i, x, y, s))

def all_makers(+d: B.Design, +h: Yes(Nat.is_le(S.smelters_of(d), CL.makers(d))), +i: Nat, +l: Yes(Nat.is_lt(i, C.own(d))), +s: Yes(Fl.sm_at(C.places(d), i))) -> Yes(CL.maker(d, i)):
  each_maker(d, C.own(d), i, (%Equal.sym(Nat, Fl.sms(C.places(d), C.own(d)), S.smelters_of(d), Fl.sms_own(d)) : T.Le(_, CL.count(d, C.own(d))) h), l, s)

# ---- As many as are needed ----

def pred_up(s: Nat, m: Nat, h: Yes(Nat.is_le(1n+A.pred(s), m))) -> Yes(Nat.is_le(s, m)):
  match s:
    case 0n:
      A.zero_le(m)
    case 1n+k:
      h

def enough(+q: Rate.Request, +d: B.Design, +n: Nat, +m: Nat, +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), am: Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, m))) -> Yes(Nat.is_le(S.smelters_of(d), m)):
  pred_up(S.smelters_of(d), m, Fl.makers_need(q, n, m, A.pred(S.smelters_of(d)), want, pn, al, am))

# The smelter i of the print, the tile ti: its three lists, and its node.
def Served(-d: B.Design, -i: Nat, -ti: B.Tile) -> Type:
  CL.Chained(d, i) & Yes(Re.some_node(RP.tiles_in(d), ti))

def own_at(d: B.Design, +i: Nat, +ti: B.Tile, +ei: Fl.TileAt(RP.tiles_in(d), i, ti), +si: Yes(PF.sm(ti))) -> Yes(Nat.is_lt(i, C.own(d))) & Yes(Fl.sm_at(C.places(d), i)):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +os, +grid}:
      ((%C.shift_len(tiles) : Yes(Nat.is_lt(i, _)) Fl.get_lt(B.shift(tiles), i, ti, ei)),
        (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, PF.ground(tiles, ins, os), i), Some{ti}, Fl.up_tile(tiles, ins, os, i, ti, ei)) : Yes(PF.sm_of(_)) si))

def both_of(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +i: Nat, +ti: B.Tile, +ei: Fl.TileAt(RP.tiles_in(d), i, ti), +si: Yes(PF.sm(ti)), at: Yes(Nat.is_lt(i, C.own(d))) & Yes(Fl.sm_at(C.places(d), i)), c: CL.Chains(q, d, n)) -> Served(d, i, ti):
  (l, s) = at
  (am, f) = c
  +m = {all_makers(d, enough(q, d, n, CL.makers(d), want, pn, al, am), i, l, s) : Yes(CL.maker(d, i))}
  (f(i, m), RP.powered_node(d, i, ti, ei, si, CL.maker_lit(d, i, m)))

# The same from what a print that works has (legal, enough makers). That is data, so it can be used once for each smelter.
def served_open(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +nc: Yes(Bool.not(C.crossed(d))), +wd: CL.Worked(q, d, n), +i: Nat, +ti: B.Tile, +ei: Fl.TileAt(RP.tiles_in(d), i, ti), +si: Yes(PF.sm(ti))) -> Served(d, i, ti):
  both_of(q, d, n, want, pn, al, i, ti, ei, si, own_at(d, i, ti, ei, si), CL.chains_open(q, d, n, nc, wd))

law served:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +want: Y.Wants(q)
  for +pn: Yes(Nat.is_lt(0n, n))
  for +al: Fl.All_needed(q, d, n)
  for +nc: Yes(Bool.not(C.crossed(d)))
  for w: L.works(q, d, n)
  for +i: Nat
  for +ti: B.Tile
  for +ei: Fl.TileAt(RP.tiles_in(d), i, ti)
  for +si: Yes(PF.sm(ti))
  Served(d, i, ti)

def served(q, d, n, want, pn, al, nc, w, i, ti, ei, si):
  both_of(q, d, n, want, pn, al, i, ti, ei, si, own_at(d, i, ti, ei, si), CL.chains_uncrossed(q, d, n, nc, w))
