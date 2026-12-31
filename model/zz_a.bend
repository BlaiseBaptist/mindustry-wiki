import Base
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./LastCanon.bend as K
import ./LastFast.bend as F
import ./LastSoak.bend as W
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# Designs of drawing B with two ways, each run until coal or sand lies on the belt behind an outlet. Written by explore/last/built/runs.py.

# B free IN | [End(true), Gate, Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 1), (4, 3, 4), (5, 1, 2)] | under [3, 5]
def d2(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +i4: Maybe<&2, M.Item>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> B.Design:
  B.Design{B.Layout{w, h, [B.Tile{B.Smelter{}, 5n, 0n, r0, i0, t0, l0},
    B.Tile{B.Underflow{}, 8n, 1n, r1, i1, t1, l1},
    B.Tile{B.Phase{}, 8n, 0n, r2, i2, Some{Game.Link{2n, 0n}}, l2},
    B.Tile{B.Phase{}, 2n, 0n, r3, i3, None{}, l3},
    B.Tile{B.Overflow{}, 2n, 1n, r4, i4, t4, l4},
    B.Tile{B.Underflow{}, 7n, 1n, r5, i5, t5, l5},
    B.Tile{B.Smelter{}, 0n, 0n, r6, i6, t6, l6},
    B.Tile{B.Smelter{}, 3n, 0n, r7, i7, t7, l7},
    B.Tile{B.Node{}, 7n, 0n, r8, i8, t8, l8},
    B.Tile{B.Smelter{}, 9n, 0n, r9, i9, t9, l9}]},
    [P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}, P.Outlet{8n, 0n, Game.South{}}], gr}

def d2_lit(+o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>) -> +List<Bool>:
  True{} <> o1 <> True{} <> o3 <> o4 <> o5 <> True{} <> True{} <> o8 <> True{} <> os

def d2_parts(+i1: Maybe<&2, M.Item>, +i4: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool) -> +List<B.Part>:
  [B.Oven{True{}, 1, 40, [B.Way{5n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Gate{B.Under{}, i1, B.Four{Some{9n}, Some{11n}, Some{5n}, Some{2n}}}, B.Span{True{}, True{}, Some{B.Way{3n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.East{}}, B.Way{14n, Game.South{}}]}, B.Span{True{}, o3, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{12n, Game.South{}}]}, B.Gate{B.Over{}, i4, B.Four{Some{7n}, Some{13n}, Some{6n}, Some{3n}}}, B.Gate{B.Under{}, i5, B.Four{Some{1n}, Some{10n}, Some{0n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{4n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{2n, Game.West{}}]}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{1n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{18n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{19n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}, B.Sink{}]

def d2_feeds() -> +List<B.Feed>:
  [B.Feed{Some{10n}, Game.South{}, 15n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 16n, M.Sand{}, Rate.Rate{11n, 59n}}]

def d2_plant(+i1: Maybe<&2, M.Item>, +i4: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool) -> B.Plant:
  B.Plant{d2_parts(i1, i4, i5, o3), d2_feeds()}

def d2_start(+e1: Bool, +n1: Bool, +w1: Bool, +e4: Bool, +n4: Bool, +w4: Bool, +e5: Bool, +n5: Bool, +w5: Bool) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{e1, n1, w1, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Flips{e4, n4, w4, False{}}, B.Flips{e5, n5, w5, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n, 18n, 19n], [0n, 0n], 0n, False{}, False{}}

def d2_stands(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +i4: Maybe<&2, M.Item>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> M.Yes(K.stands(d2(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, i4, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), B.Luck{Nil{}, Nil{}})):
  {==}

def d2_wired(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +i4: Maybe<&2, M.Item>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>, +o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>) -> {K.wired(B.site(d2(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, i4, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), d2_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}) == d2_plant(i1, i4, i5, o3) : B.Plant}:
  {==}

def d2_begins(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +i4: Maybe<&2, M.Item>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> {W.begin(B.site(d2(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, i4, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d2(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, i4, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}) == d2_start(W.lo(r1), W.hi(r1), False{}, W.lo(r4), W.hi(r4), False{}, W.lo(r5), W.hi(r5), False{}) : B.State}:
  {==}

def d2_run0(+i1: Maybe<&2, M.Item>, +i4: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +n4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(13n, B.Live{B.Plant{d2_parts(i1, i4, i5, o3), d2_feeds()}, F.fast(19n, d2_parts(i1, i4, i5, o3), d2_feeds(), d2_start(e1, False{}, w1, e4, n4, w4, e5, False{}, w5))})):
  {==}

def d2_run1(+i1: Maybe<&2, M.Item>, +i4: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +n4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(13n, B.Live{B.Plant{d2_parts(i1, i4, i5, o3), d2_feeds()}, F.fast(25n, d2_parts(i1, i4, i5, o3), d2_feeds(), d2_start(e1, False{}, w1, e4, n4, w4, e5, True{}, w5))})):
  {==}

def d2_run2(+i1: Maybe<&2, M.Item>, +i4: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +n4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(13n, B.Live{B.Plant{d2_parts(i1, i4, i5, o3), d2_feeds()}, F.fast(19n, d2_parts(i1, i4, i5, o3), d2_feeds(), d2_start(e1, True{}, w1, e4, n4, w4, e5, False{}, w5))})):
  {==}

def d2_run3(+i1: Maybe<&2, M.Item>, +i4: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +n4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(13n, B.Live{B.Plant{d2_parts(i1, i4, i5, o3), d2_feeds()}, F.fast(25n, d2_parts(i1, i4, i5, o3), d2_feeds(), d2_start(e1, True{}, w1, e4, n4, w4, e5, True{}, w5))})):
  {==}

def d2_runs(+i1: Maybe<&2, M.Item>, +i4: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +n4: Bool, +w4: Bool, +e5: Bool, +w5: Bool, n5: Bool, n1: Bool) -> W.Soaks(B.Live{d2_plant(i1, i4, i5, o3), d2_start(e1, n1, w1, e4, n4, w4, e5, n5, w5)}):
  match n5 n1:
    case False{} False{}:
      W.soaks_fast(19n, 13n, d2_parts(i1, i4, i5, o3), d2_feeds(), d2_start(e1, False{}, w1, e4, n4, w4, e5, False{}, w5), d2_run0(i1, i4, i5, o3, e1, w1, e4, n4, w4, e5, w5))
    case True{} False{}:
      W.soaks_fast(25n, 13n, d2_parts(i1, i4, i5, o3), d2_feeds(), d2_start(e1, False{}, w1, e4, n4, w4, e5, True{}, w5), d2_run1(i1, i4, i5, o3, e1, w1, e4, n4, w4, e5, w5))
    case False{} True{}:
      W.soaks_fast(19n, 13n, d2_parts(i1, i4, i5, o3), d2_feeds(), d2_start(e1, True{}, w1, e4, n4, w4, e5, False{}, w5), d2_run2(i1, i4, i5, o3, e1, w1, e4, n4, w4, e5, w5))
    case True{} True{}:
      W.soaks_fast(25n, 13n, d2_parts(i1, i4, i5, o3), d2_feeds(), d2_start(e1, True{}, w1, e4, n4, w4, e5, True{}, w5), d2_run3(i1, i4, i5, o3, e1, w1, e4, n4, w4, e5, w5))

def d2_soaks(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +i4: Maybe<&2, M.Item>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>, +o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>, +on: {K.lights(B.site(d2(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, i4, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))) == d2_lit(o1, o3, o4, o5, o8, os) : +List<Bool>}) -> W.Soaks(B.init(B.Job{d2(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, i4, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), M.Nominal{}, B.Luck{Nil{}, Nil{}}})):
  %Equal.sym(B.Live, B.init(B.Job{d2(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, i4, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), M.Nominal{}, B.Luck{Nil{}, Nil{}}}), W.poised(d2(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, i4, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), d2_lit(o1, o3, o4, o5, o8, os), W.site_bits(B.site(d2(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, i4, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}), W.poised_is(d2(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, i4, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), d2_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}, d2_stands(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, i4, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), on)) : W.Soaks(_)
  %Equal.sym(B.Plant, K.wired(B.site(d2(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, i4, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), d2_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}), d2_plant(i1, i4, i5, o3), d2_wired(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, i4, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr, o1, o3, o4, o5, o8, os)) : W.Soaks(B.Live{_, W.begin(B.site(d2(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, i4, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d2(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, i4, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}})})
  %Equal.sym(B.State, W.begin(B.site(d2(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, i4, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d2(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, i4, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}), d2_start(W.lo(r1), W.hi(r1), False{}, W.lo(r4), W.hi(r4), False{}, W.lo(r5), W.hi(r5), False{}), d2_begins(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, i4, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)) : W.Soaks(B.Live{d2_plant(i1, i4, i5, o3), _})
  d2_runs(i1, i4, i5, o3, W.lo(r1), False{}, W.lo(r4), W.hi(r4), False{}, W.lo(r5), False{}, W.hi(r5), W.hi(r1))
