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
import ./LastTwo0_00.bend as R

# The designs of LastTwo0_00 as plans, with what LastPlanned.planned_fails asks of them. Written by explore/last/built/plans.py.

# B free IN | [End(true), Gate, Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 1), (4, 3, 4), (5, 1, 2)] | under [1, 3, 5]
def d0_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 5n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, Some{Game.Link{2n, 0n}}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Underflow{}, 7n, 1n, None{}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 7n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}]

def d0_a() -> P.Inlet:
  P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d0_b() -> P.Inlet:
  P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d0_ins() -> +List<P.Inlet>:
  O.two(d0_a(), d0_b())

def d0_outs() -> +List<P.Outlet>:
  [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}, P.Outlet{8n, 0n, Game.South{}}]

def d0_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d0_plan(), d0_ins(), d0_outs(), w, h, ts), Y.lit(d0_plan(), on), Y.luck())):
  +d = {R.d0(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d0_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d0_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d0_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d0_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d0_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d0_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d0_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d0_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(1n, ts))))

def d0_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d0_plan(), d0_ins(), d0_outs(), w, h, ts))):
  {==}

def d0_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d0_ins(), vs), Last.tops(Y.own(d0_ins(), vs), Y.clean(d0_plan(), ts))) == d0_ins() : +List<P.Inlet>}:
  {==}

def d0_can() -> M.Yes(V.can(d0_plan())):
  {==}

def d0_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d0_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d0_plan()), d0_marks(), Nil{}, d0_plan(), Y.copy(d0_plan(), d0_ins(), d0_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d0_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d0_plan()), d0_marks(), Nil{}, d0_plan(), Y.copy(d0_plan(), d0_ins(), d0_outs(), w, h, ts), J.opened(d0_plan(), on))):
  d0_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d0_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d0_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d0_a(), d0_b(), ins, lx, ly)), +o: BT.Outs(d0_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d0_plan(), d0_a(), d0_b(), d0_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d0_go, d0_calm, d0_full, {==}, bl, i, o, d0_marks(), d0_dims, {==}, x)

# B free IN | [End(true), Gate, Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 1), (4, 3, 4), (5, 1, 2)] | under [1, 5]
def d1_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 5n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, Some{Game.Link{2n, 0n}}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Overflow{}, 7n, 1n, None{}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 7n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}]

def d1_a() -> P.Inlet:
  P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d1_b() -> P.Inlet:
  P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d1_ins() -> +List<P.Inlet>:
  O.two(d1_a(), d1_b())

def d1_outs() -> +List<P.Outlet>:
  [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}, P.Outlet{8n, 0n, Game.South{}}]

def d1_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d1_plan(), d1_ins(), d1_outs(), w, h, ts), Y.lit(d1_plan(), on), Y.luck())):
  +d = {R.d1(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d1_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d1_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d1_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d1_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d1_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d1_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d1_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d1_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(1n, ts))))

def d1_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d1_plan(), d1_ins(), d1_outs(), w, h, ts))):
  {==}

def d1_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d1_ins(), vs), Last.tops(Y.own(d1_ins(), vs), Y.clean(d1_plan(), ts))) == d1_ins() : +List<P.Inlet>}:
  {==}

def d1_can() -> M.Yes(V.can(d1_plan())):
  {==}

def d1_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d1_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d1_plan()), d1_marks(), Nil{}, d1_plan(), Y.copy(d1_plan(), d1_ins(), d1_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d1_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d1_plan()), d1_marks(), Nil{}, d1_plan(), Y.copy(d1_plan(), d1_ins(), d1_outs(), w, h, ts), J.opened(d1_plan(), on))):
  d1_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d1_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d1_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d1_a(), d1_b(), ins, lx, ly)), +o: BT.Outs(d1_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d1_plan(), d1_a(), d1_b(), d1_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d1_go, d1_calm, d1_full, {==}, bl, i, o, d1_marks(), d1_dims, {==}, x)

# B free IN | [End(true), Gate, Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 1), (4, 3, 4), (5, 1, 2)] | under [3, 5]
def d2_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 5n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, Some{Game.Link{2n, 0n}}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, None{}}, Y.Slot{B.Overflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Underflow{}, 7n, 1n, None{}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 7n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}]

def d2_a() -> P.Inlet:
  P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d2_b() -> P.Inlet:
  P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d2_ins() -> +List<P.Inlet>:
  O.two(d2_a(), d2_b())

def d2_outs() -> +List<P.Outlet>:
  [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}, P.Outlet{8n, 0n, Game.South{}}]

def d2_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d2_plan(), d2_ins(), d2_outs(), w, h, ts), Y.lit(d2_plan(), on), Y.luck())):
  +d = {R.d2(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d2_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d2_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d2_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d2_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d2_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d2_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d2_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d2_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(1n, ts))))

def d2_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d2_plan(), d2_ins(), d2_outs(), w, h, ts))):
  {==}

def d2_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d2_ins(), vs), Last.tops(Y.own(d2_ins(), vs), Y.clean(d2_plan(), ts))) == d2_ins() : +List<P.Inlet>}:
  {==}

def d2_can() -> M.Yes(V.can(d2_plan())):
  {==}

def d2_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d2_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d2_plan()), d2_marks(), Nil{}, d2_plan(), Y.copy(d2_plan(), d2_ins(), d2_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d2_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d2_plan()), d2_marks(), Nil{}, d2_plan(), Y.copy(d2_plan(), d2_ins(), d2_outs(), w, h, ts), J.opened(d2_plan(), on))):
  d2_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d2_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d2_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d2_a(), d2_b(), ins, lx, ly)), +o: BT.Outs(d2_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d2_plan(), d2_a(), d2_b(), d2_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d2_go, d2_calm, d2_full, {==}, bl, i, o, d2_marks(), d2_dims, {==}, x)

# B free IN | [End(true), Gate, Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 1), (4, 3, 4), (5, 1, 2)] | under [5]
def d3_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 5n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, Some{Game.Link{2n, 0n}}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, None{}}, Y.Slot{B.Overflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Overflow{}, 7n, 1n, None{}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 7n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}]

def d3_a() -> P.Inlet:
  P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d3_b() -> P.Inlet:
  P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d3_ins() -> +List<P.Inlet>:
  O.two(d3_a(), d3_b())

def d3_outs() -> +List<P.Outlet>:
  [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}, P.Outlet{8n, 0n, Game.South{}}]

def d3_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d3_plan(), d3_ins(), d3_outs(), w, h, ts), Y.lit(d3_plan(), on), Y.luck())):
  +d = {R.d3(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d3_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d3_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d3_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d3_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d3_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d3_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d3_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d3_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(1n, ts))))

def d3_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d3_plan(), d3_ins(), d3_outs(), w, h, ts))):
  {==}

def d3_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d3_ins(), vs), Last.tops(Y.own(d3_ins(), vs), Y.clean(d3_plan(), ts))) == d3_ins() : +List<P.Inlet>}:
  {==}

def d3_can() -> M.Yes(V.can(d3_plan())):
  {==}

def d3_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d3_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d3_plan()), d3_marks(), Nil{}, d3_plan(), Y.copy(d3_plan(), d3_ins(), d3_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d3_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d3_plan()), d3_marks(), Nil{}, d3_plan(), Y.copy(d3_plan(), d3_ins(), d3_outs(), w, h, ts), J.opened(d3_plan(), on))):
  d3_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d3_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d3_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d3_a(), d3_b(), ins, lx, ly)), +o: BT.Outs(d3_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d3_plan(), d3_a(), d3_b(), d3_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d3_go, d3_calm, d3_full, {==}, bl, i, o, d3_marks(), d3_dims, {==}, x)

# B free IN | [End(true), Gate, Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 1), (5, 1, 2)] | under [1, 3, 5]
def d4_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 5n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, Some{Game.Link{2n, 0n}}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Underflow{}, 7n, 1n, None{}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 7n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}]

def d4_a() -> P.Inlet:
  P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d4_b() -> P.Inlet:
  P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d4_ins() -> +List<P.Inlet>:
  O.two(d4_a(), d4_b())

def d4_outs() -> +List<P.Outlet>:
  [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}]

def d4_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d4_plan(), d4_ins(), d4_outs(), w, h, ts), Y.lit(d4_plan(), on), Y.luck())):
  +d = {R.d4(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d4_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d4_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d4_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d4_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d4_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d4_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d4_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d4_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(1n, ts))))

def d4_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d4_plan(), d4_ins(), d4_outs(), w, h, ts))):
  {==}

def d4_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d4_ins(), vs), Last.tops(Y.own(d4_ins(), vs), Y.clean(d4_plan(), ts))) == d4_ins() : +List<P.Inlet>}:
  {==}

def d4_can() -> M.Yes(V.can(d4_plan())):
  {==}

def d4_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d4_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d4_plan()), d4_marks(), Nil{}, d4_plan(), Y.copy(d4_plan(), d4_ins(), d4_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d4_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d4_plan()), d4_marks(), Nil{}, d4_plan(), Y.copy(d4_plan(), d4_ins(), d4_outs(), w, h, ts), J.opened(d4_plan(), on))):
  d4_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d4_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d4_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d4_a(), d4_b(), ins, lx, ly)), +o: BT.Outs(d4_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d4_plan(), d4_a(), d4_b(), d4_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d4_go, d4_calm, d4_full, {==}, bl, i, o, d4_marks(), d4_dims, {==}, x)

# B free IN | [End(true), Gate, Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 1), (5, 1, 2)] | under [1, 5]
def d5_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 5n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, Some{Game.Link{2n, 0n}}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Overflow{}, 7n, 1n, None{}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 7n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}]

def d5_a() -> P.Inlet:
  P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d5_b() -> P.Inlet:
  P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d5_ins() -> +List<P.Inlet>:
  O.two(d5_a(), d5_b())

def d5_outs() -> +List<P.Outlet>:
  [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}]

def d5_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d5_plan(), d5_ins(), d5_outs(), w, h, ts), Y.lit(d5_plan(), on), Y.luck())):
  +d = {R.d5(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d5_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d5_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d5_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d5_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d5_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d5_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d5_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d5_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(1n, ts))))

def d5_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d5_plan(), d5_ins(), d5_outs(), w, h, ts))):
  {==}

def d5_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d5_ins(), vs), Last.tops(Y.own(d5_ins(), vs), Y.clean(d5_plan(), ts))) == d5_ins() : +List<P.Inlet>}:
  {==}

def d5_can() -> M.Yes(V.can(d5_plan())):
  {==}

def d5_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d5_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d5_plan()), d5_marks(), Nil{}, d5_plan(), Y.copy(d5_plan(), d5_ins(), d5_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d5_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d5_plan()), d5_marks(), Nil{}, d5_plan(), Y.copy(d5_plan(), d5_ins(), d5_outs(), w, h, ts), J.opened(d5_plan(), on))):
  d5_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d5_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d5_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d5_a(), d5_b(), ins, lx, ly)), +o: BT.Outs(d5_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d5_plan(), d5_a(), d5_b(), d5_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d5_go, d5_calm, d5_full, {==}, bl, i, o, d5_marks(), d5_dims, {==}, x)

# B free IN | [End(true), Gate, Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 1), (5, 1, 2)] | under [3, 5]
def d6_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 5n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, Some{Game.Link{2n, 0n}}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, None{}}, Y.Slot{B.Overflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Underflow{}, 7n, 1n, None{}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 7n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}]

def d6_a() -> P.Inlet:
  P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d6_b() -> P.Inlet:
  P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d6_ins() -> +List<P.Inlet>:
  O.two(d6_a(), d6_b())

def d6_outs() -> +List<P.Outlet>:
  [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}]

def d6_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d6_plan(), d6_ins(), d6_outs(), w, h, ts), Y.lit(d6_plan(), on), Y.luck())):
  +d = {R.d6(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d6_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d6_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d6_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d6_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d6_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d6_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d6_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d6_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(1n, ts))))

def d6_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d6_plan(), d6_ins(), d6_outs(), w, h, ts))):
  {==}

def d6_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d6_ins(), vs), Last.tops(Y.own(d6_ins(), vs), Y.clean(d6_plan(), ts))) == d6_ins() : +List<P.Inlet>}:
  {==}

def d6_can() -> M.Yes(V.can(d6_plan())):
  {==}

def d6_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d6_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d6_plan()), d6_marks(), Nil{}, d6_plan(), Y.copy(d6_plan(), d6_ins(), d6_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d6_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d6_plan()), d6_marks(), Nil{}, d6_plan(), Y.copy(d6_plan(), d6_ins(), d6_outs(), w, h, ts), J.opened(d6_plan(), on))):
  d6_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d6_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d6_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d6_a(), d6_b(), ins, lx, ly)), +o: BT.Outs(d6_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d6_plan(), d6_a(), d6_b(), d6_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d6_go, d6_calm, d6_full, {==}, bl, i, o, d6_marks(), d6_dims, {==}, x)

# B free IN | [End(true), Gate, Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 1), (5, 1, 2)] | under [5]
def d7_plan() -> +List<Y.Slot>:
  [Y.Slot{B.Smelter{}, 5n, 0n, None{}, None{}}, Y.Slot{B.Underflow{}, 8n, 1n, None{}, None{}}, Y.Slot{B.Phase{}, 8n, 0n, None{}, Some{Game.Link{2n, 0n}}}, Y.Slot{B.Phase{}, 2n, 0n, None{}, None{}}, Y.Slot{B.Overflow{}, 2n, 1n, None{}, None{}}, Y.Slot{B.Overflow{}, 7n, 1n, None{}, None{}}, Y.Slot{B.Smelter{}, 0n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 3n, 0n, None{}, None{}}, Y.Slot{B.Node{}, 7n, 0n, None{}, None{}}, Y.Slot{B.Smelter{}, 9n, 0n, None{}, None{}}]

def d7_a() -> P.Inlet:
  P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}

def d7_b() -> P.Inlet:
  P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}

def d7_ins() -> +List<P.Inlet>:
  O.two(d7_a(), d7_b())

def d7_outs() -> +List<P.Outlet>:
  [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}]

def d7_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy(d7_plan(), d7_ins(), d7_outs(), w, h, ts), Y.lit(d7_plan(), on), Y.luck())):
  +d = {R.d7(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}) : B.Design}
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +s = {B.site(d) : B.Site}
  %Equal.sym(B.Plant, K.wired(s, R.d7_lit(Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on)), l), R.d7_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), R.d7_wired(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}, Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_drop(10n, on))) : W.Soaks(B.Live{_, B.start(s, l, False{})})
  %Equal.sym(B.State, B.start(s, l, False{}), R.d7_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), Equal.trans(B.State, B.start(s, l, False{}), W.begin(s, W.site_bits(s), l), R.d7_start(W.lo(Y.turn(Y.drop(1n, ts))), W.hi(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(5n, ts))), False{}), W.begin_is(s, l), R.d7_begins(w, h, Y.store(Y.drop(0n, ts)), None{}, Y.turn(Y.drop(0n, ts)), Nil{}, Y.store(Y.drop(1n, ts)), None{}, Y.turn(Y.drop(1n, ts)), Nil{}, Y.store(Y.drop(2n, ts)), Y.turn(Y.drop(2n, ts)), Nil{}, Y.store(Y.drop(3n, ts)), Y.turn(Y.drop(3n, ts)), Nil{}, Y.store(Y.drop(4n, ts)), None{}, Y.turn(Y.drop(4n, ts)), Nil{}, Y.store(Y.drop(5n, ts)), None{}, Y.turn(Y.drop(5n, ts)), Nil{}, Y.store(Y.drop(6n, ts)), None{}, Y.turn(Y.drop(6n, ts)), Nil{}, Y.store(Y.drop(7n, ts)), None{}, Y.turn(Y.drop(7n, ts)), Nil{}, Y.store(Y.drop(8n, ts)), None{}, Y.turn(Y.drop(8n, ts)), Nil{}, Y.store(Y.drop(9n, ts)), None{}, Y.turn(Y.drop(9n, ts)), Nil{}, Nil{}))) : W.Soaks(B.Live{R.d7_plant(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on))), _})
  R.d7_runs(Y.store(Y.drop(1n, ts)), Y.store(Y.drop(4n, ts)), Y.store(Y.drop(5n, ts)), Y.on_of(Y.on_drop(3n, on)), W.lo(Y.turn(Y.drop(1n, ts))), False{}, W.lo(Y.turn(Y.drop(4n, ts))), W.hi(Y.turn(Y.drop(4n, ts))), False{}, W.lo(Y.turn(Y.drop(5n, ts))), False{}, W.hi(Y.turn(Y.drop(5n, ts))), W.hi(Y.turn(Y.drop(1n, ts))))

def d7_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy(d7_plan(), d7_ins(), d7_outs(), w, h, ts))):
  {==}

def d7_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {L.refit(Y.own(d7_ins(), vs), Last.tops(Y.own(d7_ins(), vs), Y.clean(d7_plan(), ts))) == d7_ins() : +List<P.Inlet>}:
  {==}

def d7_can() -> M.Yes(V.can(d7_plan())):
  {==}

def d7_marks() -> Q.Marks:
  Q.Fork{Q.Leaf{Nil{}}, Q.Leaf{[H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]}}

def d7_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +o0: Bool, +o1: Bool, +o2: Bool, o3: Bool, +o4: Bool, +o5: Bool, +o6: Bool, +o7: Bool, +o8: Bool, +o9: Bool, +r: +List<Bool>) -> M.Yes(Q.each(J.links(d7_plan()), d7_marks(), Nil{}, d7_plan(), Y.copy(d7_plan(), d7_ins(), d7_outs(), w, h, ts), o0 <> o1 <> o2 <> o3 <> o4 <> o5 <> o6 <> o7 <> o8 <> o9 <> r)):
  match o3:
    case True{}:
      {==}
    case False{}:
      {==}

def d7_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> M.Yes(Q.each(J.links(d7_plan()), d7_marks(), Nil{}, d7_plan(), Y.copy(d7_plan(), d7_ins(), d7_outs(), w, h, ts), J.opened(d7_plan(), on))):
  d7_dim(w, h, ts, Y.on_of(Y.on_drop(0n, on)), Y.on_of(Y.on_drop(1n, on)), Y.on_of(Y.on_drop(2n, on)), Y.on_of(Y.on_drop(3n, on)), Y.on_of(Y.on_drop(4n, on)), Y.on_of(Y.on_drop(5n, on)), Y.on_of(Y.on_drop(6n, on)), Y.on_of(Y.on_drop(7n, on)), Y.on_of(Y.on_drop(8n, on)), Y.on_of(Y.on_drop(9n, on)), Y.on_drop(10n, on))

def d7_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks(d7_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either(d7_a(), d7_b(), ins, lx, ly)), +o: BT.Outs(d7_outs(), os, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  BT.built_fails(q, n, d7_plan(), d7_a(), d7_b(), d7_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, d7_go, d7_calm, d7_full, {==}, bl, i, o, d7_marks(), d7_dims, {==}, x)

