import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./LastCanon.bend as K
import ./LastSoak.bend as W
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Last.bend as Last
import ./Handover.bend as H
import ./LastAnyBuild.bend as X
import ./LastBuiltTo.bend as BT
import ./LastLamps.bend as J
import ./LastMixed.bend as O
import ./LastPowered.bend as Q
import ./LastPlan.bend as Y
import ./LastPlanned.bend as V
import ./LastSet.bend as S
import ./Law.bend as L
import ./LastTwo0_02.bend as R

# The designs of LastTwo0_02 as plans, with what LastPlanned.planned_fails asks of them. Written by explore/last/built/plans.py.

# B free IN | [End(true), Gate, Inert, Sort(5), Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 2), (4, 3, 4), (5, 1, 1)] | under [1, 5]
def d16_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 5n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, Some{Game.Link{2n, 0n}}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Inverted{}, 7n, 1n, Some{Some{M.Sand{}}}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 7n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}]

def d16_a() -> P.Inlet:
  P.Inlet{7n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d16_b() -> P.Inlet:
  P.Inlet{8n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d16_ins() -> +List<P.Inlet>:
  O.two(d16_a(), d16_b())

def d16_outs() -> +List<P.Outlet>:
  [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}, P.Outlet{8n, 0n, Game.South{}}]

def d16_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d16_plan(), d16_ins(), d16_outs(), w, h, ts), Y.lit(d16_plan(), on), Y.luck())):
  +d = {R.d16(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d16_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d16_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d16_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d16_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d16_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d16_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d16_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d16_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(1n, ts))))

def d16_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d16_plan(), d16_ins(), d16_outs(), w, h, ts))):
  {==}

def d16_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d16_ins(), vs), Last.tops(Y.own(d16_ins(), vs), Y.clean(d16_plan(), ts))) == d16_ins() : +List<P.Inlet>}:
  {==}

def d16_can() -> M.Yes(V.can(d16_plan())):
  {==}

def d16_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d16_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d16_plan()), d16_marks(), Nil{}, d16_plan(), Y.copy(d16_plan(), d16_ins(), d16_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d16_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d16_plan()), d16_marks(), Nil{}, d16_plan(), Y.copy(d16_plan(), d16_ins(), d16_outs(), w, h, ts), J.opened(d16_plan(), on))):
  d16_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d16_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d16_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d16_a(), d16_b(), ins, lx, ly)), +o: BT.Outs(d16_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d16_plan(), d16_a(), d16_b(), d16_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d16_go, d16_calm, d16_full, {==}, bl, i, o, d16_marks(), d16_dims, {==}, x)

# B free IN | [End(true), Gate, Inert, Sort(5), Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 2), (4, 3, 4), (5, 1, 1)] | under [5]
def d17_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 5n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, Some{Game.Link{2n, 0n}}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, None{}}, Y.Slot{B.Overflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Inverted{}, 7n, 1n, Some{Some{M.Sand{}}}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 7n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}]

def d17_a() -> P.Inlet:
  P.Inlet{7n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d17_b() -> P.Inlet:
  P.Inlet{8n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d17_ins() -> +List<P.Inlet>:
  O.two(d17_a(), d17_b())

def d17_outs() -> +List<P.Outlet>:
  [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}, P.Outlet{8n, 0n, Game.South{}}]

def d17_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d17_plan(), d17_ins(), d17_outs(), w, h, ts), Y.lit(d17_plan(), on), Y.luck())):
  +d = {R.d17(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d17_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d17_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d17_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d17_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d17_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d17_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d17_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d17_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(1n, ts))))

def d17_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d17_plan(), d17_ins(), d17_outs(), w, h, ts))):
  {==}

def d17_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d17_ins(), vs), Last.tops(Y.own(d17_ins(), vs), Y.clean(d17_plan(), ts))) == d17_ins() : +List<P.Inlet>}:
  {==}

def d17_can() -> M.Yes(V.can(d17_plan())):
  {==}

def d17_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d17_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d17_plan()), d17_marks(), Nil{}, d17_plan(), Y.copy(d17_plan(), d17_ins(), d17_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d17_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d17_plan()), d17_marks(), Nil{}, d17_plan(), Y.copy(d17_plan(), d17_ins(), d17_outs(), w, h, ts), J.opened(d17_plan(), on))):
  d17_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d17_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d17_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d17_a(), d17_b(), ins, lx, ly)), +o: BT.Outs(d17_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d17_plan(), d17_a(), d17_b(), d17_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d17_go, d17_calm, d17_full, {==}, bl, i, o, d17_marks(), d17_dims, {==}, x)

# B free IN | [End(true), Gate, Inert, Sort(5), Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 2), (5, 1, 1)] | under [1, 5]
def d18_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 5n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, Some{Game.Link{2n, 0n}}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Inverted{}, 7n, 1n, Some{Some{M.Sand{}}}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 7n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}]

def d18_a() -> P.Inlet:
  P.Inlet{7n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d18_b() -> P.Inlet:
  P.Inlet{8n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d18_ins() -> +List<P.Inlet>:
  O.two(d18_a(), d18_b())

def d18_outs() -> +List<P.Outlet>:
  [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}]

def d18_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d18_plan(), d18_ins(), d18_outs(), w, h, ts), Y.lit(d18_plan(), on), Y.luck())):
  +d = {R.d18(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d18_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d18_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d18_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d18_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d18_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d18_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d18_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d18_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(1n, ts))))

def d18_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d18_plan(), d18_ins(), d18_outs(), w, h, ts))):
  {==}

def d18_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d18_ins(), vs), Last.tops(Y.own(d18_ins(), vs), Y.clean(d18_plan(), ts))) == d18_ins() : +List<P.Inlet>}:
  {==}

def d18_can() -> M.Yes(V.can(d18_plan())):
  {==}

def d18_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d18_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d18_plan()), d18_marks(), Nil{}, d18_plan(), Y.copy(d18_plan(), d18_ins(), d18_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d18_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d18_plan()), d18_marks(), Nil{}, d18_plan(), Y.copy(d18_plan(), d18_ins(), d18_outs(), w, h, ts), J.opened(d18_plan(), on))):
  d18_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d18_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d18_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d18_a(), d18_b(), ins, lx, ly)), +o: BT.Outs(d18_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d18_plan(), d18_a(), d18_b(), d18_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d18_go, d18_calm, d18_full, {==}, bl, i, o, d18_marks(), d18_dims, {==}, x)

# B free IN | [End(true), Gate, Inert, Sort(5), Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 2), (5, 1, 1)] | under [5]
def d19_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 5n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, Some{Game.Link{2n, 0n}}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, None{}}, Y.Slot{B.Overflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Inverted{}, 7n, 1n, Some{Some{M.Sand{}}}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 7n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}]

def d19_a() -> P.Inlet:
  P.Inlet{7n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d19_b() -> P.Inlet:
  P.Inlet{8n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d19_ins() -> +List<P.Inlet>:
  O.two(d19_a(), d19_b())

def d19_outs() -> +List<P.Outlet>:
  [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}]

def d19_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d19_plan(), d19_ins(), d19_outs(), w, h, ts), Y.lit(d19_plan(), on), Y.luck())):
  +d = {R.d19(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d19_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d19_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d19_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d19_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d19_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d19_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d19_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d19_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(1n, ts))))

def d19_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d19_plan(), d19_ins(), d19_outs(), w, h, ts))):
  {==}

def d19_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d19_ins(), vs), Last.tops(Y.own(d19_ins(), vs), Y.clean(d19_plan(), ts))) == d19_ins() : +List<P.Inlet>}:
  {==}

def d19_can() -> M.Yes(V.can(d19_plan())):
  {==}

def d19_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d19_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d19_plan()), d19_marks(), Nil{}, d19_plan(), Y.copy(d19_plan(), d19_ins(), d19_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d19_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d19_plan()), d19_marks(), Nil{}, d19_plan(), Y.copy(d19_plan(), d19_ins(), d19_outs(), w, h, ts), J.opened(d19_plan(), on))):
  d19_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d19_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d19_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d19_a(), d19_b(), ins, lx, ly)), +o: BT.Outs(d19_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d19_plan(), d19_a(), d19_b(), d19_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d19_go, d19_calm, d19_full, {==}, bl, i, o, d19_marks(), d19_dims, {==}, x)

# B free IN | [End(true), Gate, Inert, Sort(6), Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 1), (4, 3, 4), (5, 1, 2)] | under [1, 5]
def d20_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 5n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, Some{Game.Link{2n, 0n}}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Inverted{}, 7n, 1n, Some{Some{M.Coal{}}}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 7n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}]

def d20_a() -> P.Inlet:
  P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d20_b() -> P.Inlet:
  P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d20_ins() -> +List<P.Inlet>:
  O.two(d20_a(), d20_b())

def d20_outs() -> +List<P.Outlet>:
  [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}, P.Outlet{8n, 0n, Game.South{}}]

def d20_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d20_plan(), d20_ins(), d20_outs(), w, h, ts), Y.lit(d20_plan(), on), Y.luck())):
  +d = {R.d20(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d20_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d20_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d20_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d20_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d20_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d20_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d20_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d20_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(1n, ts))))

def d20_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d20_plan(), d20_ins(), d20_outs(), w, h, ts))):
  {==}

def d20_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d20_ins(), vs), Last.tops(Y.own(d20_ins(), vs), Y.clean(d20_plan(), ts))) == d20_ins() : +List<P.Inlet>}:
  {==}

def d20_can() -> M.Yes(V.can(d20_plan())):
  {==}

def d20_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d20_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d20_plan()), d20_marks(), Nil{}, d20_plan(), Y.copy(d20_plan(), d20_ins(), d20_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d20_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d20_plan()), d20_marks(), Nil{}, d20_plan(), Y.copy(d20_plan(), d20_ins(), d20_outs(), w, h, ts), J.opened(d20_plan(), on))):
  d20_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d20_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d20_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d20_a(), d20_b(), ins, lx, ly)), +o: BT.Outs(d20_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d20_plan(), d20_a(), d20_b(), d20_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d20_go, d20_calm, d20_full, {==}, bl, i, o, d20_marks(), d20_dims, {==}, x)

# B free IN | [End(true), Gate, Inert, Sort(6), Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 1), (4, 3, 4), (5, 1, 2)] | under [5]
def d21_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 5n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, Some{Game.Link{2n, 0n}}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, None{}}, Y.Slot{B.Overflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Inverted{}, 7n, 1n, Some{Some{M.Coal{}}}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 7n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}]

def d21_a() -> P.Inlet:
  P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d21_b() -> P.Inlet:
  P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d21_ins() -> +List<P.Inlet>:
  O.two(d21_a(), d21_b())

def d21_outs() -> +List<P.Outlet>:
  [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}, P.Outlet{8n, 0n, Game.South{}}]

def d21_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d21_plan(), d21_ins(), d21_outs(), w, h, ts), Y.lit(d21_plan(), on), Y.luck())):
  +d = {R.d21(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d21_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d21_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d21_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d21_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d21_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d21_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d21_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d21_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(1n, ts))))

def d21_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d21_plan(), d21_ins(), d21_outs(), w, h, ts))):
  {==}

def d21_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d21_ins(), vs), Last.tops(Y.own(d21_ins(), vs), Y.clean(d21_plan(), ts))) == d21_ins() : +List<P.Inlet>}:
  {==}

def d21_can() -> M.Yes(V.can(d21_plan())):
  {==}

def d21_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d21_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d21_plan()), d21_marks(), Nil{}, d21_plan(), Y.copy(d21_plan(), d21_ins(), d21_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d21_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d21_plan()), d21_marks(), Nil{}, d21_plan(), Y.copy(d21_plan(), d21_ins(), d21_outs(), w, h, ts), J.opened(d21_plan(), on))):
  d21_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d21_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d21_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d21_a(), d21_b(), ins, lx, ly)), +o: BT.Outs(d21_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d21_plan(), d21_a(), d21_b(), d21_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d21_go, d21_calm, d21_full, {==}, bl, i, o, d21_marks(), d21_dims, {==}, x)

# B free IN | [End(true), Gate, Inert, Sort(6), Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 1), (5, 1, 2)] | under [1, 5]
def d22_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 5n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, Some{Game.Link{2n, 0n}}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Inverted{}, 7n, 1n, Some{Some{M.Coal{}}}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 7n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}]

def d22_a() -> P.Inlet:
  P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d22_b() -> P.Inlet:
  P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d22_ins() -> +List<P.Inlet>:
  O.two(d22_a(), d22_b())

def d22_outs() -> +List<P.Outlet>:
  [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}]

def d22_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d22_plan(), d22_ins(), d22_outs(), w, h, ts), Y.lit(d22_plan(), on), Y.luck())):
  +d = {R.d22(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d22_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d22_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d22_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d22_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d22_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d22_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d22_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d22_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(1n, ts))))

def d22_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d22_plan(), d22_ins(), d22_outs(), w, h, ts))):
  {==}

def d22_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d22_ins(), vs), Last.tops(Y.own(d22_ins(), vs), Y.clean(d22_plan(), ts))) == d22_ins() : +List<P.Inlet>}:
  {==}

def d22_can() -> M.Yes(V.can(d22_plan())):
  {==}

def d22_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d22_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d22_plan()), d22_marks(), Nil{}, d22_plan(), Y.copy(d22_plan(), d22_ins(), d22_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d22_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d22_plan()), d22_marks(), Nil{}, d22_plan(), Y.copy(d22_plan(), d22_ins(), d22_outs(), w, h, ts), J.opened(d22_plan(), on))):
  d22_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d22_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d22_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d22_a(), d22_b(), ins, lx, ly)), +o: BT.Outs(d22_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d22_plan(), d22_a(), d22_b(), d22_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d22_go, d22_calm, d22_full, {==}, bl, i, o, d22_marks(), d22_dims, {==}, x)

# B free IN | [End(true), Gate, Inert, Sort(6), Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 1), (5, 1, 2)] | under [5]
def d23_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 5n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, Some{Game.Link{2n, 0n}}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, None{}}, Y.Slot{B.Overflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Inverted{}, 7n, 1n, Some{Some{M.Coal{}}}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 7n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}]

def d23_a() -> P.Inlet:
  P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d23_b() -> P.Inlet:
  P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d23_ins() -> +List<P.Inlet>:
  O.two(d23_a(), d23_b())

def d23_outs() -> +List<P.Outlet>:
  [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}]

def d23_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d23_plan(), d23_ins(), d23_outs(), w, h, ts), Y.lit(d23_plan(), on), Y.luck())):
  +d = {R.d23(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d23_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d23_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d23_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d23_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d23_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d23_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d23_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d23_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(1n, ts))))

def d23_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d23_plan(), d23_ins(), d23_outs(), w, h, ts))):
  {==}

def d23_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d23_ins(), vs), Last.tops(Y.own(d23_ins(), vs), Y.clean(d23_plan(), ts))) == d23_ins() : +List<P.Inlet>}:
  {==}

def d23_can() -> M.Yes(V.can(d23_plan())):
  {==}

def d23_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d23_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d23_plan()), d23_marks(), Nil{}, d23_plan(), Y.copy(d23_plan(), d23_ins(), d23_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d23_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d23_plan()), d23_marks(), Nil{}, d23_plan(), Y.copy(d23_plan(), d23_ins(), d23_outs(), w, h, ts), J.opened(d23_plan(), on))):
  d23_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d23_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d23_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d23_a(), d23_b(), ins, lx, ly)), +o: BT.Outs(d23_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d23_plan(), d23_a(), d23_b(), d23_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d23_go, d23_calm, d23_full, {==}, bl, i, o, d23_marks(), d23_dims, {==}, x)

