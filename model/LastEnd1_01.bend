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
import ./LastTwo1_01.bend as R

# The designs of LastTwo1_01 as plans, with what LastPlanned.planned_fails asks of them. Written by explore/last/built/plans.py.

# B free IN | [End(true), Gate, Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 2), (4, 3, 4), (5, 1, 1)] | under [1, 3, 5]
def d8_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 4n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, Some{Game.Link{8n, 0n}}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Underflow{}, 3n, 1n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 6n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}]

def d8_a() -> P.Inlet:
  P.Inlet{3n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d8_b() -> P.Inlet:
  P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d8_ins() -> +List<P.Inlet>:
  O.two(d8_a(), d8_b())

def d8_outs() -> +List<P.Outlet>:
  [P.Outlet{8n, 0n, Game.South{}}, P.Outlet{8n, 1n, Game.North{}}, P.Outlet{2n, 0n, Game.South{}}]

def d8_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d8_plan(), d8_ins(), d8_outs(), w, h, ts), Y.lit(d8_plan(), on), Y.luck())):
  +d = {R.d8(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d8_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d8_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d8_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d8_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d8_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d8_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d8_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d8_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(1n, ts))))

def d8_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d8_plan(), d8_ins(), d8_outs(), w, h, ts))):
  {==}

def d8_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d8_ins(), vs), Last.tops(Y.own(d8_ins(), vs), Y.clean(d8_plan(), ts))) == d8_ins() : +List<P.Inlet>}:
  {==}

def d8_can() -> M.Yes(V.can(d8_plan())):
  {==}

def d8_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d8_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d8_plan()), d8_marks(), Nil{}, d8_plan(), Y.copy(d8_plan(), d8_ins(), d8_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d8_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d8_plan()), d8_marks(), Nil{}, d8_plan(), Y.copy(d8_plan(), d8_ins(), d8_outs(), w, h, ts), J.opened(d8_plan(), on))):
  d8_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d8_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d8_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d8_a(), d8_b(), ins, lx, ly)), +o: BT.Outs(d8_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d8_plan(), d8_a(), d8_b(), d8_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d8_go, d8_calm, d8_full, {==}, bl, i, o, d8_marks(), d8_dims, {==}, x)

# B free IN | [End(true), Gate, Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 2), (4, 3, 4), (5, 1, 1)] | under [1, 5]
def d9_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 4n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, Some{Game.Link{8n, 0n}}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Overflow{}, 3n, 1n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 6n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}]

def d9_a() -> P.Inlet:
  P.Inlet{3n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d9_b() -> P.Inlet:
  P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d9_ins() -> +List<P.Inlet>:
  O.two(d9_a(), d9_b())

def d9_outs() -> +List<P.Outlet>:
  [P.Outlet{8n, 0n, Game.South{}}, P.Outlet{8n, 1n, Game.North{}}, P.Outlet{2n, 0n, Game.South{}}]

def d9_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d9_plan(), d9_ins(), d9_outs(), w, h, ts), Y.lit(d9_plan(), on), Y.luck())):
  +d = {R.d9(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d9_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d9_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d9_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d9_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d9_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d9_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d9_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d9_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(1n, ts))))

def d9_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d9_plan(), d9_ins(), d9_outs(), w, h, ts))):
  {==}

def d9_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d9_ins(), vs), Last.tops(Y.own(d9_ins(), vs), Y.clean(d9_plan(), ts))) == d9_ins() : +List<P.Inlet>}:
  {==}

def d9_can() -> M.Yes(V.can(d9_plan())):
  {==}

def d9_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d9_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d9_plan()), d9_marks(), Nil{}, d9_plan(), Y.copy(d9_plan(), d9_ins(), d9_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d9_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d9_plan()), d9_marks(), Nil{}, d9_plan(), Y.copy(d9_plan(), d9_ins(), d9_outs(), w, h, ts), J.opened(d9_plan(), on))):
  d9_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d9_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d9_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d9_a(), d9_b(), ins, lx, ly)), +o: BT.Outs(d9_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d9_plan(), d9_a(), d9_b(), d9_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d9_go, d9_calm, d9_full, {==}, bl, i, o, d9_marks(), d9_dims, {==}, x)

# B free IN | [End(true), Gate, Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 2), (4, 3, 4), (5, 1, 1)] | under [3, 5]
def d10_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 4n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, Some{Game.Link{8n, 0n}}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, None{}}, Y.Slot{B.Overflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Underflow{}, 3n, 1n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 6n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}]

def d10_a() -> P.Inlet:
  P.Inlet{3n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d10_b() -> P.Inlet:
  P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d10_ins() -> +List<P.Inlet>:
  O.two(d10_a(), d10_b())

def d10_outs() -> +List<P.Outlet>:
  [P.Outlet{8n, 0n, Game.South{}}, P.Outlet{8n, 1n, Game.North{}}, P.Outlet{2n, 0n, Game.South{}}]

def d10_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d10_plan(), d10_ins(), d10_outs(), w, h, ts), Y.lit(d10_plan(), on), Y.luck())):
  +d = {R.d10(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d10_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d10_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d10_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d10_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d10_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d10_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d10_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d10_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(1n, ts))))

def d10_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d10_plan(), d10_ins(), d10_outs(), w, h, ts))):
  {==}

def d10_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d10_ins(), vs), Last.tops(Y.own(d10_ins(), vs), Y.clean(d10_plan(), ts))) == d10_ins() : +List<P.Inlet>}:
  {==}

def d10_can() -> M.Yes(V.can(d10_plan())):
  {==}

def d10_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d10_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d10_plan()), d10_marks(), Nil{}, d10_plan(), Y.copy(d10_plan(), d10_ins(), d10_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d10_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d10_plan()), d10_marks(), Nil{}, d10_plan(), Y.copy(d10_plan(), d10_ins(), d10_outs(), w, h, ts), J.opened(d10_plan(), on))):
  d10_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d10_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d10_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d10_a(), d10_b(), ins, lx, ly)), +o: BT.Outs(d10_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d10_plan(), d10_a(), d10_b(), d10_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d10_go, d10_calm, d10_full, {==}, bl, i, o, d10_marks(), d10_dims, {==}, x)

# B free IN | [End(true), Gate, Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 2), (4, 3, 4), (5, 1, 1)] | under [5]
def d11_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 4n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, Some{Game.Link{8n, 0n}}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, None{}}, Y.Slot{B.Overflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Overflow{}, 3n, 1n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 6n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}]

def d11_a() -> P.Inlet:
  P.Inlet{3n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d11_b() -> P.Inlet:
  P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d11_ins() -> +List<P.Inlet>:
  O.two(d11_a(), d11_b())

def d11_outs() -> +List<P.Outlet>:
  [P.Outlet{8n, 0n, Game.South{}}, P.Outlet{8n, 1n, Game.North{}}, P.Outlet{2n, 0n, Game.South{}}]

def d11_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d11_plan(), d11_ins(), d11_outs(), w, h, ts), Y.lit(d11_plan(), on), Y.luck())):
  +d = {R.d11(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d11_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d11_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d11_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d11_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d11_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d11_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d11_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d11_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(1n, ts))))

def d11_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d11_plan(), d11_ins(), d11_outs(), w, h, ts))):
  {==}

def d11_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d11_ins(), vs), Last.tops(Y.own(d11_ins(), vs), Y.clean(d11_plan(), ts))) == d11_ins() : +List<P.Inlet>}:
  {==}

def d11_can() -> M.Yes(V.can(d11_plan())):
  {==}

def d11_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d11_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d11_plan()), d11_marks(), Nil{}, d11_plan(), Y.copy(d11_plan(), d11_ins(), d11_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d11_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d11_plan()), d11_marks(), Nil{}, d11_plan(), Y.copy(d11_plan(), d11_ins(), d11_outs(), w, h, ts), J.opened(d11_plan(), on))):
  d11_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d11_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d11_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d11_a(), d11_b(), ins, lx, ly)), +o: BT.Outs(d11_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d11_plan(), d11_a(), d11_b(), d11_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d11_go, d11_calm, d11_full, {==}, bl, i, o, d11_marks(), d11_dims, {==}, x)

# B free IN | [End(true), Gate, Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 2), (5, 1, 1)] | under [1, 3, 5]
def d12_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 4n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, Some{Game.Link{8n, 0n}}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Underflow{}, 3n, 1n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 6n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}]

def d12_a() -> P.Inlet:
  P.Inlet{3n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d12_b() -> P.Inlet:
  P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d12_ins() -> +List<P.Inlet>:
  O.two(d12_a(), d12_b())

def d12_outs() -> +List<P.Outlet>:
  [P.Outlet{8n, 0n, Game.South{}}, P.Outlet{8n, 1n, Game.North{}}]

def d12_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d12_plan(), d12_ins(), d12_outs(), w, h, ts), Y.lit(d12_plan(), on), Y.luck())):
  +d = {R.d12(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d12_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d12_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d12_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d12_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d12_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d12_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d12_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d12_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(1n, ts))))

def d12_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d12_plan(), d12_ins(), d12_outs(), w, h, ts))):
  {==}

def d12_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d12_ins(), vs), Last.tops(Y.own(d12_ins(), vs), Y.clean(d12_plan(), ts))) == d12_ins() : +List<P.Inlet>}:
  {==}

def d12_can() -> M.Yes(V.can(d12_plan())):
  {==}

def d12_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d12_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d12_plan()), d12_marks(), Nil{}, d12_plan(), Y.copy(d12_plan(), d12_ins(), d12_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d12_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d12_plan()), d12_marks(), Nil{}, d12_plan(), Y.copy(d12_plan(), d12_ins(), d12_outs(), w, h, ts), J.opened(d12_plan(), on))):
  d12_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d12_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d12_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d12_a(), d12_b(), ins, lx, ly)), +o: BT.Outs(d12_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d12_plan(), d12_a(), d12_b(), d12_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d12_go, d12_calm, d12_full, {==}, bl, i, o, d12_marks(), d12_dims, {==}, x)

# B free IN | [End(true), Gate, Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 2), (5, 1, 1)] | under [1, 5]
def d13_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 4n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, Some{Game.Link{8n, 0n}}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Overflow{}, 3n, 1n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 6n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}]

def d13_a() -> P.Inlet:
  P.Inlet{3n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d13_b() -> P.Inlet:
  P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d13_ins() -> +List<P.Inlet>:
  O.two(d13_a(), d13_b())

def d13_outs() -> +List<P.Outlet>:
  [P.Outlet{8n, 0n, Game.South{}}, P.Outlet{8n, 1n, Game.North{}}]

def d13_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d13_plan(), d13_ins(), d13_outs(), w, h, ts), Y.lit(d13_plan(), on), Y.luck())):
  +d = {R.d13(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d13_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d13_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d13_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d13_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d13_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d13_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d13_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d13_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(1n, ts))))

def d13_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d13_plan(), d13_ins(), d13_outs(), w, h, ts))):
  {==}

def d13_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d13_ins(), vs), Last.tops(Y.own(d13_ins(), vs), Y.clean(d13_plan(), ts))) == d13_ins() : +List<P.Inlet>}:
  {==}

def d13_can() -> M.Yes(V.can(d13_plan())):
  {==}

def d13_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d13_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d13_plan()), d13_marks(), Nil{}, d13_plan(), Y.copy(d13_plan(), d13_ins(), d13_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d13_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d13_plan()), d13_marks(), Nil{}, d13_plan(), Y.copy(d13_plan(), d13_ins(), d13_outs(), w, h, ts), J.opened(d13_plan(), on))):
  d13_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d13_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d13_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d13_a(), d13_b(), ins, lx, ly)), +o: BT.Outs(d13_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d13_plan(), d13_a(), d13_b(), d13_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d13_go, d13_calm, d13_full, {==}, bl, i, o, d13_marks(), d13_dims, {==}, x)

# B free IN | [End(true), Gate, Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 2), (5, 1, 1)] | under [3, 5]
def d14_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 4n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, Some{Game.Link{8n, 0n}}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, None{}}, Y.Slot{B.Overflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Underflow{}, 3n, 1n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 6n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}]

def d14_a() -> P.Inlet:
  P.Inlet{3n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d14_b() -> P.Inlet:
  P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d14_ins() -> +List<P.Inlet>:
  O.two(d14_a(), d14_b())

def d14_outs() -> +List<P.Outlet>:
  [P.Outlet{8n, 0n, Game.South{}}, P.Outlet{8n, 1n, Game.North{}}]

def d14_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d14_plan(), d14_ins(), d14_outs(), w, h, ts), Y.lit(d14_plan(), on), Y.luck())):
  +d = {R.d14(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d14_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d14_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d14_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d14_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d14_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d14_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d14_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d14_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(1n, ts))))

def d14_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d14_plan(), d14_ins(), d14_outs(), w, h, ts))):
  {==}

def d14_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d14_ins(), vs), Last.tops(Y.own(d14_ins(), vs), Y.clean(d14_plan(), ts))) == d14_ins() : +List<P.Inlet>}:
  {==}

def d14_can() -> M.Yes(V.can(d14_plan())):
  {==}

def d14_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d14_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d14_plan()), d14_marks(), Nil{}, d14_plan(), Y.copy(d14_plan(), d14_ins(), d14_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d14_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d14_plan()), d14_marks(), Nil{}, d14_plan(), Y.copy(d14_plan(), d14_ins(), d14_outs(), w, h, ts), J.opened(d14_plan(), on))):
  d14_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d14_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d14_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d14_a(), d14_b(), ins, lx, ly)), +o: BT.Outs(d14_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d14_plan(), d14_a(), d14_b(), d14_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d14_go, d14_calm, d14_full, {==}, bl, i, o, d14_marks(), d14_dims, {==}, x)

# B free IN | [End(true), Gate, Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 2), (5, 1, 1)] | under [5]
def d15_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 4n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, Some{Game.Link{8n, 0n}}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, None{}}, Y.Slot{B.Overflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Overflow{}, 3n, 1n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 6n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}]

def d15_a() -> P.Inlet:
  P.Inlet{3n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d15_b() -> P.Inlet:
  P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d15_ins() -> +List<P.Inlet>:
  O.two(d15_a(), d15_b())

def d15_outs() -> +List<P.Outlet>:
  [P.Outlet{8n, 0n, Game.South{}}, P.Outlet{8n, 1n, Game.North{}}]

def d15_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d15_plan(), d15_ins(), d15_outs(), w, h, ts), Y.lit(d15_plan(), on), Y.luck())):
  +d = {R.d15(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d15_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d15_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d15_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d15_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d15_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d15_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d15_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d15_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(1n, ts))))

def d15_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d15_plan(), d15_ins(), d15_outs(), w, h, ts))):
  {==}

def d15_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d15_ins(), vs), Last.tops(Y.own(d15_ins(), vs), Y.clean(d15_plan(), ts))) == d15_ins() : +List<P.Inlet>}:
  {==}

def d15_can() -> M.Yes(V.can(d15_plan())):
  {==}

def d15_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d15_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d15_plan()), d15_marks(), Nil{}, d15_plan(), Y.copy(d15_plan(), d15_ins(), d15_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d15_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d15_plan()), d15_marks(), Nil{}, d15_plan(), Y.copy(d15_plan(), d15_ins(), d15_outs(), w, h, ts), J.opened(d15_plan(), on))):
  d15_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d15_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d15_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d15_a(), d15_b(), ins, lx, ly)), +o: BT.Outs(d15_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d15_plan(), d15_a(), d15_b(), d15_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d15_go, d15_calm, d15_full, {==}, bl, i, o, d15_marks(), d15_dims, {==}, x)

