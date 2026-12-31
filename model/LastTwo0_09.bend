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

# B free IN | [End(true), Sort(0), Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 1), (4, 3, 4), (5, 1, 2)] | under [3, 5]
def d72(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> B.Design:
  B.Design{B.Layout{w, h, [B.Tile{B.Smelter{}, 5n, 0n, r0, i0, t0, l0},
    B.Tile{B.Underflow{}, 8n, 1n, r1, i1, t1, l1},
    B.Tile{B.Phase{}, 8n, 0n, r2, i2, Some{Game.Link{2n, 0n}}, l2},
    B.Tile{B.Phase{}, 2n, 0n, r3, i3, None{}, l3},
    B.Tile{B.Sorter{}, 2n, 1n, r4, None{}, t4, l4},
    B.Tile{B.Underflow{}, 7n, 1n, r5, i5, t5, l5},
    B.Tile{B.Smelter{}, 0n, 0n, r6, i6, t6, l6},
    B.Tile{B.Smelter{}, 3n, 0n, r7, i7, t7, l7},
    B.Tile{B.Node{}, 7n, 0n, r8, i8, t8, l8},
    B.Tile{B.Smelter{}, 9n, 0n, r9, i9, t9, l9}]},
    [P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}, P.Outlet{8n, 0n, Game.South{}}], gr}

def d72_lit(+o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>) -> +List<Bool>:
  True{} <> o1 <> True{} <> o3 <> o4 <> o5 <> True{} <> True{} <> o8 <> True{} <> os

def d72_parts(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool) -> +List<B.Part>:
  [B.Oven{True{}, 1, 40, [B.Way{5n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Gate{B.Under{}, i1, B.Four{Some{9n}, Some{11n}, Some{5n}, Some{2n}}}, B.Span{True{}, True{}, Some{B.Way{3n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.East{}}, B.Way{14n, Game.South{}}]}, B.Span{True{}, o3, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{12n, Game.South{}}]}, B.Gate{B.Sort{}, None{}, B.Four{Some{7n}, Some{13n}, Some{6n}, Some{3n}}}, B.Gate{B.Under{}, i5, B.Four{Some{1n}, Some{10n}, Some{0n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{4n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{2n, Game.West{}}]}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{1n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{18n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{19n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}, B.Sink{}]

def d72_feeds() -> +List<B.Feed>:
  [B.Feed{Some{10n}, Game.South{}, 15n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 16n, M.Sand{}, Rate.Rate{11n, 59n}}]

def d72_plant(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool) -> B.Plant:
  B.Plant{d72_parts(i1, i5, o3), d72_feeds()}

def d72_start(+e1: Bool, +n1: Bool, +w1: Bool, +e4: Bool, +n4: Bool, +w4: Bool, +e5: Bool, +n5: Bool, +w5: Bool) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{e1, n1, w1, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Flips{e4, n4, w4, False{}}, B.Flips{e5, n5, w5, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n, 18n, 19n], [0n, 0n], 0n, False{}, False{}}

def d72_stands(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> M.Yes(K.stands(d72(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), B.Luck{Nil{}, Nil{}})):
  {==}

def d72_wired(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>, +o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>) -> {K.wired(B.site(d72(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), d72_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}) == d72_plant(i1, i5, o3) : B.Plant}:
  {==}

def d72_begins(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> {W.begin(B.site(d72(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d72(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}) == d72_start(W.lo(r1), W.hi(r1), False{}, W.lo(r4), W.hi(r4), False{}, W.lo(r5), W.hi(r5), False{}) : B.State}:
  {==}

def d72_run0(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d72_parts(i1, i5, o3), d72_feeds()}, F.fast(41n, d72_parts(i1, i5, o3), d72_feeds(), d72_start(e1, False{}, w1, e4, False{}, w4, e5, False{}, w5))})):
  {==}

def d72_run1(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d72_parts(i1, i5, o3), d72_feeds()}, F.fast(41n, d72_parts(i1, i5, o3), d72_feeds(), d72_start(e1, False{}, w1, e4, True{}, w4, e5, False{}, w5))})):
  {==}

def d72_run2(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d72_parts(i1, i5, o3), d72_feeds()}, F.fast(47n, d72_parts(i1, i5, o3), d72_feeds(), d72_start(e1, False{}, w1, e4, False{}, w4, e5, True{}, w5))})):
  {==}

def d72_run3(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d72_parts(i1, i5, o3), d72_feeds()}, F.fast(47n, d72_parts(i1, i5, o3), d72_feeds(), d72_start(e1, False{}, w1, e4, True{}, w4, e5, True{}, w5))})):
  {==}

def d72_run4(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d72_parts(i1, i5, o3), d72_feeds()}, F.fast(41n, d72_parts(i1, i5, o3), d72_feeds(), d72_start(e1, True{}, w1, e4, False{}, w4, e5, False{}, w5))})):
  {==}

def d72_run5(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d72_parts(i1, i5, o3), d72_feeds()}, F.fast(41n, d72_parts(i1, i5, o3), d72_feeds(), d72_start(e1, True{}, w1, e4, True{}, w4, e5, False{}, w5))})):
  {==}

def d72_run6(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d72_parts(i1, i5, o3), d72_feeds()}, F.fast(47n, d72_parts(i1, i5, o3), d72_feeds(), d72_start(e1, True{}, w1, e4, False{}, w4, e5, True{}, w5))})):
  {==}

def d72_run7(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d72_parts(i1, i5, o3), d72_feeds()}, F.fast(47n, d72_parts(i1, i5, o3), d72_feeds(), d72_start(e1, True{}, w1, e4, True{}, w4, e5, True{}, w5))})):
  {==}

def d72_runs(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool, n4: Bool, n5: Bool, n1: Bool) -> W.Soaks(B.Live{d72_plant(i1, i5, o3), d72_start(e1, n1, w1, e4, n4, w4, e5, n5, w5)}):
  match n4 n5 n1:
    case False{} False{} False{}:
      W.soaks_fast(41n, 12n, d72_parts(i1, i5, o3), d72_feeds(), d72_start(e1, False{}, w1, e4, False{}, w4, e5, False{}, w5), d72_run0(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} False{} False{}:
      W.soaks_fast(41n, 12n, d72_parts(i1, i5, o3), d72_feeds(), d72_start(e1, False{}, w1, e4, True{}, w4, e5, False{}, w5), d72_run1(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} True{} False{}:
      W.soaks_fast(47n, 12n, d72_parts(i1, i5, o3), d72_feeds(), d72_start(e1, False{}, w1, e4, False{}, w4, e5, True{}, w5), d72_run2(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} True{} False{}:
      W.soaks_fast(47n, 12n, d72_parts(i1, i5, o3), d72_feeds(), d72_start(e1, False{}, w1, e4, True{}, w4, e5, True{}, w5), d72_run3(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} False{} True{}:
      W.soaks_fast(41n, 12n, d72_parts(i1, i5, o3), d72_feeds(), d72_start(e1, True{}, w1, e4, False{}, w4, e5, False{}, w5), d72_run4(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} False{} True{}:
      W.soaks_fast(41n, 12n, d72_parts(i1, i5, o3), d72_feeds(), d72_start(e1, True{}, w1, e4, True{}, w4, e5, False{}, w5), d72_run5(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} True{} True{}:
      W.soaks_fast(47n, 12n, d72_parts(i1, i5, o3), d72_feeds(), d72_start(e1, True{}, w1, e4, False{}, w4, e5, True{}, w5), d72_run6(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} True{} True{}:
      W.soaks_fast(47n, 12n, d72_parts(i1, i5, o3), d72_feeds(), d72_start(e1, True{}, w1, e4, True{}, w4, e5, True{}, w5), d72_run7(i1, i5, o3, e1, w1, e4, w4, e5, w5))

def d72_soaks(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>, +o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>, +on: {K.lights(B.site(d72(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))) == d72_lit(o1, o3, o4, o5, o8, os) : +List<Bool>}) -> W.Soaks(B.init(B.Job{d72(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), M.Nominal{}, B.Luck{Nil{}, Nil{}}})):
  %Equal.sym(B.Live, B.init(B.Job{d72(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), M.Nominal{}, B.Luck{Nil{}, Nil{}}}), W.poised(d72(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), d72_lit(o1, o3, o4, o5, o8, os), W.site_bits(B.site(d72(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}), W.poised_is(d72(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), d72_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}, d72_stands(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), on)) : W.Soaks(_)
  %Equal.sym(B.Plant, K.wired(B.site(d72(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), d72_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}), d72_plant(i1, i5, o3), d72_wired(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr, o1, o3, o4, o5, o8, os)) : W.Soaks(B.Live{_, W.begin(B.site(d72(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d72(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}})})
  %Equal.sym(B.State, W.begin(B.site(d72(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d72(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}), d72_start(W.lo(r1), W.hi(r1), False{}, W.lo(r4), W.hi(r4), False{}, W.lo(r5), W.hi(r5), False{}), d72_begins(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)) : W.Soaks(B.Live{d72_plant(i1, i5, o3), _})
  d72_runs(i1, i5, o3, W.lo(r1), False{}, W.lo(r4), False{}, W.lo(r5), False{}, W.hi(r4), W.hi(r5), W.hi(r1))

# B free IN | [End(true), Sort(0), Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 1), (4, 3, 4), (5, 1, 2)] | under [5]
def d73(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> B.Design:
  B.Design{B.Layout{w, h, [B.Tile{B.Smelter{}, 5n, 0n, r0, i0, t0, l0},
    B.Tile{B.Underflow{}, 8n, 1n, r1, i1, t1, l1},
    B.Tile{B.Phase{}, 8n, 0n, r2, i2, Some{Game.Link{2n, 0n}}, l2},
    B.Tile{B.Phase{}, 2n, 0n, r3, i3, None{}, l3},
    B.Tile{B.Sorter{}, 2n, 1n, r4, None{}, t4, l4},
    B.Tile{B.Overflow{}, 7n, 1n, r5, i5, t5, l5},
    B.Tile{B.Smelter{}, 0n, 0n, r6, i6, t6, l6},
    B.Tile{B.Smelter{}, 3n, 0n, r7, i7, t7, l7},
    B.Tile{B.Node{}, 7n, 0n, r8, i8, t8, l8},
    B.Tile{B.Smelter{}, 9n, 0n, r9, i9, t9, l9}]},
    [P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}, P.Outlet{8n, 0n, Game.South{}}], gr}

def d73_lit(+o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>) -> +List<Bool>:
  True{} <> o1 <> True{} <> o3 <> o4 <> o5 <> True{} <> True{} <> o8 <> True{} <> os

def d73_parts(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool) -> +List<B.Part>:
  [B.Oven{True{}, 1, 40, [B.Way{5n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Gate{B.Under{}, i1, B.Four{Some{9n}, Some{11n}, Some{5n}, Some{2n}}}, B.Span{True{}, True{}, Some{B.Way{3n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.East{}}, B.Way{14n, Game.South{}}]}, B.Span{True{}, o3, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{12n, Game.South{}}]}, B.Gate{B.Sort{}, None{}, B.Four{Some{7n}, Some{13n}, Some{6n}, Some{3n}}}, B.Gate{B.Over{}, i5, B.Four{Some{1n}, Some{10n}, Some{0n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{4n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{2n, Game.West{}}]}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{1n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{18n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{19n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}, B.Sink{}]

def d73_feeds() -> +List<B.Feed>:
  [B.Feed{Some{10n}, Game.South{}, 15n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 16n, M.Sand{}, Rate.Rate{11n, 59n}}]

def d73_plant(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool) -> B.Plant:
  B.Plant{d73_parts(i1, i5, o3), d73_feeds()}

def d73_start(+e1: Bool, +n1: Bool, +w1: Bool, +e4: Bool, +n4: Bool, +w4: Bool, +e5: Bool, +n5: Bool, +w5: Bool) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{e1, n1, w1, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Flips{e4, n4, w4, False{}}, B.Flips{e5, n5, w5, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n, 18n, 19n], [0n, 0n], 0n, False{}, False{}}

def d73_stands(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> M.Yes(K.stands(d73(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), B.Luck{Nil{}, Nil{}})):
  {==}

def d73_wired(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>, +o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>) -> {K.wired(B.site(d73(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), d73_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}) == d73_plant(i1, i5, o3) : B.Plant}:
  {==}

def d73_begins(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> {W.begin(B.site(d73(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d73(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}) == d73_start(W.lo(r1), W.hi(r1), False{}, W.lo(r4), W.hi(r4), False{}, W.lo(r5), W.hi(r5), False{}) : B.State}:
  {==}

def d73_run0(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d73_parts(i1, i5, o3), d73_feeds()}, F.fast(41n, d73_parts(i1, i5, o3), d73_feeds(), d73_start(e1, False{}, w1, e4, False{}, w4, e5, False{}, w5))})):
  {==}

def d73_run1(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d73_parts(i1, i5, o3), d73_feeds()}, F.fast(41n, d73_parts(i1, i5, o3), d73_feeds(), d73_start(e1, False{}, w1, e4, True{}, w4, e5, False{}, w5))})):
  {==}

def d73_run2(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d73_parts(i1, i5, o3), d73_feeds()}, F.fast(47n, d73_parts(i1, i5, o3), d73_feeds(), d73_start(e1, False{}, w1, e4, False{}, w4, e5, True{}, w5))})):
  {==}

def d73_run3(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d73_parts(i1, i5, o3), d73_feeds()}, F.fast(47n, d73_parts(i1, i5, o3), d73_feeds(), d73_start(e1, False{}, w1, e4, True{}, w4, e5, True{}, w5))})):
  {==}

def d73_run4(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d73_parts(i1, i5, o3), d73_feeds()}, F.fast(41n, d73_parts(i1, i5, o3), d73_feeds(), d73_start(e1, True{}, w1, e4, False{}, w4, e5, False{}, w5))})):
  {==}

def d73_run5(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d73_parts(i1, i5, o3), d73_feeds()}, F.fast(41n, d73_parts(i1, i5, o3), d73_feeds(), d73_start(e1, True{}, w1, e4, True{}, w4, e5, False{}, w5))})):
  {==}

def d73_run6(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d73_parts(i1, i5, o3), d73_feeds()}, F.fast(47n, d73_parts(i1, i5, o3), d73_feeds(), d73_start(e1, True{}, w1, e4, False{}, w4, e5, True{}, w5))})):
  {==}

def d73_run7(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d73_parts(i1, i5, o3), d73_feeds()}, F.fast(47n, d73_parts(i1, i5, o3), d73_feeds(), d73_start(e1, True{}, w1, e4, True{}, w4, e5, True{}, w5))})):
  {==}

def d73_runs(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool, n4: Bool, n5: Bool, n1: Bool) -> W.Soaks(B.Live{d73_plant(i1, i5, o3), d73_start(e1, n1, w1, e4, n4, w4, e5, n5, w5)}):
  match n4 n5 n1:
    case False{} False{} False{}:
      W.soaks_fast(41n, 12n, d73_parts(i1, i5, o3), d73_feeds(), d73_start(e1, False{}, w1, e4, False{}, w4, e5, False{}, w5), d73_run0(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} False{} False{}:
      W.soaks_fast(41n, 12n, d73_parts(i1, i5, o3), d73_feeds(), d73_start(e1, False{}, w1, e4, True{}, w4, e5, False{}, w5), d73_run1(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} True{} False{}:
      W.soaks_fast(47n, 12n, d73_parts(i1, i5, o3), d73_feeds(), d73_start(e1, False{}, w1, e4, False{}, w4, e5, True{}, w5), d73_run2(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} True{} False{}:
      W.soaks_fast(47n, 12n, d73_parts(i1, i5, o3), d73_feeds(), d73_start(e1, False{}, w1, e4, True{}, w4, e5, True{}, w5), d73_run3(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} False{} True{}:
      W.soaks_fast(41n, 12n, d73_parts(i1, i5, o3), d73_feeds(), d73_start(e1, True{}, w1, e4, False{}, w4, e5, False{}, w5), d73_run4(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} False{} True{}:
      W.soaks_fast(41n, 12n, d73_parts(i1, i5, o3), d73_feeds(), d73_start(e1, True{}, w1, e4, True{}, w4, e5, False{}, w5), d73_run5(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} True{} True{}:
      W.soaks_fast(47n, 12n, d73_parts(i1, i5, o3), d73_feeds(), d73_start(e1, True{}, w1, e4, False{}, w4, e5, True{}, w5), d73_run6(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} True{} True{}:
      W.soaks_fast(47n, 12n, d73_parts(i1, i5, o3), d73_feeds(), d73_start(e1, True{}, w1, e4, True{}, w4, e5, True{}, w5), d73_run7(i1, i5, o3, e1, w1, e4, w4, e5, w5))

def d73_soaks(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>, +o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>, +on: {K.lights(B.site(d73(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))) == d73_lit(o1, o3, o4, o5, o8, os) : +List<Bool>}) -> W.Soaks(B.init(B.Job{d73(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), M.Nominal{}, B.Luck{Nil{}, Nil{}}})):
  %Equal.sym(B.Live, B.init(B.Job{d73(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), M.Nominal{}, B.Luck{Nil{}, Nil{}}}), W.poised(d73(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), d73_lit(o1, o3, o4, o5, o8, os), W.site_bits(B.site(d73(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}), W.poised_is(d73(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), d73_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}, d73_stands(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), on)) : W.Soaks(_)
  %Equal.sym(B.Plant, K.wired(B.site(d73(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), d73_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}), d73_plant(i1, i5, o3), d73_wired(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr, o1, o3, o4, o5, o8, os)) : W.Soaks(B.Live{_, W.begin(B.site(d73(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d73(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}})})
  %Equal.sym(B.State, W.begin(B.site(d73(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d73(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}), d73_start(W.lo(r1), W.hi(r1), False{}, W.lo(r4), W.hi(r4), False{}, W.lo(r5), W.hi(r5), False{}), d73_begins(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)) : W.Soaks(B.Live{d73_plant(i1, i5, o3), _})
  d73_runs(i1, i5, o3, W.lo(r1), False{}, W.lo(r4), False{}, W.lo(r5), False{}, W.hi(r4), W.hi(r5), W.hi(r1))

# B free IN | [End(true), Sort(0), Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 1), (5, 1, 2)] | under [3, 5]
def d74(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> B.Design:
  B.Design{B.Layout{w, h, [B.Tile{B.Smelter{}, 5n, 0n, r0, i0, t0, l0},
    B.Tile{B.Underflow{}, 8n, 1n, r1, i1, t1, l1},
    B.Tile{B.Phase{}, 8n, 0n, r2, i2, Some{Game.Link{2n, 0n}}, l2},
    B.Tile{B.Phase{}, 2n, 0n, r3, i3, None{}, l3},
    B.Tile{B.Sorter{}, 2n, 1n, r4, None{}, t4, l4},
    B.Tile{B.Underflow{}, 7n, 1n, r5, i5, t5, l5},
    B.Tile{B.Smelter{}, 0n, 0n, r6, i6, t6, l6},
    B.Tile{B.Smelter{}, 3n, 0n, r7, i7, t7, l7},
    B.Tile{B.Node{}, 7n, 0n, r8, i8, t8, l8},
    B.Tile{B.Smelter{}, 9n, 0n, r9, i9, t9, l9}]},
    [P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}], gr}

def d74_lit(+o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>) -> +List<Bool>:
  True{} <> o1 <> True{} <> o3 <> o4 <> o5 <> True{} <> True{} <> o8 <> True{} <> os

def d74_parts(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool) -> +List<B.Part>:
  [B.Oven{True{}, 1, 40, [B.Way{5n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Gate{B.Under{}, i1, B.Four{Some{9n}, Some{11n}, Some{5n}, Some{2n}}}, B.Span{True{}, True{}, Some{B.Way{3n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Span{True{}, o3, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{12n, Game.South{}}]}, B.Gate{B.Sort{}, None{}, B.Four{Some{7n}, Some{13n}, Some{6n}, Some{3n}}}, B.Gate{B.Under{}, i5, B.Four{Some{1n}, Some{10n}, Some{0n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{4n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{2n, Game.West{}}]}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{1n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}]

def d74_feeds() -> +List<B.Feed>:
  [B.Feed{Some{10n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}]

def d74_plant(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool) -> B.Plant:
  B.Plant{d74_parts(i1, i5, o3), d74_feeds()}

def d74_start(+e1: Bool, +n1: Bool, +w1: Bool, +e4: Bool, +n4: Bool, +w4: Bool, +e5: Bool, +n5: Bool, +w5: Bool) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{e1, n1, w1, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Flips{e4, n4, w4, False{}}, B.Flips{e5, n5, w5, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def d74_stands(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> M.Yes(K.stands(d74(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), B.Luck{Nil{}, Nil{}})):
  {==}

def d74_wired(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>, +o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>) -> {K.wired(B.site(d74(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), d74_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}) == d74_plant(i1, i5, o3) : B.Plant}:
  {==}

def d74_begins(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> {W.begin(B.site(d74(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d74(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}) == d74_start(W.lo(r1), W.hi(r1), False{}, W.lo(r4), W.hi(r4), False{}, W.lo(r5), W.hi(r5), False{}) : B.State}:
  {==}

def d74_run0(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d74_parts(i1, i5, o3), d74_feeds()}, F.fast(41n, d74_parts(i1, i5, o3), d74_feeds(), d74_start(e1, False{}, w1, e4, False{}, w4, e5, False{}, w5))})):
  {==}

def d74_run1(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d74_parts(i1, i5, o3), d74_feeds()}, F.fast(41n, d74_parts(i1, i5, o3), d74_feeds(), d74_start(e1, False{}, w1, e4, True{}, w4, e5, False{}, w5))})):
  {==}

def d74_run2(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d74_parts(i1, i5, o3), d74_feeds()}, F.fast(47n, d74_parts(i1, i5, o3), d74_feeds(), d74_start(e1, False{}, w1, e4, False{}, w4, e5, True{}, w5))})):
  {==}

def d74_run3(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d74_parts(i1, i5, o3), d74_feeds()}, F.fast(47n, d74_parts(i1, i5, o3), d74_feeds(), d74_start(e1, False{}, w1, e4, True{}, w4, e5, True{}, w5))})):
  {==}

def d74_run4(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d74_parts(i1, i5, o3), d74_feeds()}, F.fast(41n, d74_parts(i1, i5, o3), d74_feeds(), d74_start(e1, True{}, w1, e4, False{}, w4, e5, False{}, w5))})):
  {==}

def d74_run5(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d74_parts(i1, i5, o3), d74_feeds()}, F.fast(41n, d74_parts(i1, i5, o3), d74_feeds(), d74_start(e1, True{}, w1, e4, True{}, w4, e5, False{}, w5))})):
  {==}

def d74_run6(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d74_parts(i1, i5, o3), d74_feeds()}, F.fast(47n, d74_parts(i1, i5, o3), d74_feeds(), d74_start(e1, True{}, w1, e4, False{}, w4, e5, True{}, w5))})):
  {==}

def d74_run7(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d74_parts(i1, i5, o3), d74_feeds()}, F.fast(47n, d74_parts(i1, i5, o3), d74_feeds(), d74_start(e1, True{}, w1, e4, True{}, w4, e5, True{}, w5))})):
  {==}

def d74_runs(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool, n4: Bool, n5: Bool, n1: Bool) -> W.Soaks(B.Live{d74_plant(i1, i5, o3), d74_start(e1, n1, w1, e4, n4, w4, e5, n5, w5)}):
  match n4 n5 n1:
    case False{} False{} False{}:
      W.soaks_fast(41n, 12n, d74_parts(i1, i5, o3), d74_feeds(), d74_start(e1, False{}, w1, e4, False{}, w4, e5, False{}, w5), d74_run0(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} False{} False{}:
      W.soaks_fast(41n, 12n, d74_parts(i1, i5, o3), d74_feeds(), d74_start(e1, False{}, w1, e4, True{}, w4, e5, False{}, w5), d74_run1(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} True{} False{}:
      W.soaks_fast(47n, 12n, d74_parts(i1, i5, o3), d74_feeds(), d74_start(e1, False{}, w1, e4, False{}, w4, e5, True{}, w5), d74_run2(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} True{} False{}:
      W.soaks_fast(47n, 12n, d74_parts(i1, i5, o3), d74_feeds(), d74_start(e1, False{}, w1, e4, True{}, w4, e5, True{}, w5), d74_run3(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} False{} True{}:
      W.soaks_fast(41n, 12n, d74_parts(i1, i5, o3), d74_feeds(), d74_start(e1, True{}, w1, e4, False{}, w4, e5, False{}, w5), d74_run4(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} False{} True{}:
      W.soaks_fast(41n, 12n, d74_parts(i1, i5, o3), d74_feeds(), d74_start(e1, True{}, w1, e4, True{}, w4, e5, False{}, w5), d74_run5(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} True{} True{}:
      W.soaks_fast(47n, 12n, d74_parts(i1, i5, o3), d74_feeds(), d74_start(e1, True{}, w1, e4, False{}, w4, e5, True{}, w5), d74_run6(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} True{} True{}:
      W.soaks_fast(47n, 12n, d74_parts(i1, i5, o3), d74_feeds(), d74_start(e1, True{}, w1, e4, True{}, w4, e5, True{}, w5), d74_run7(i1, i5, o3, e1, w1, e4, w4, e5, w5))

def d74_soaks(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>, +o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>, +on: {K.lights(B.site(d74(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))) == d74_lit(o1, o3, o4, o5, o8, os) : +List<Bool>}) -> W.Soaks(B.init(B.Job{d74(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), M.Nominal{}, B.Luck{Nil{}, Nil{}}})):
  %Equal.sym(B.Live, B.init(B.Job{d74(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), M.Nominal{}, B.Luck{Nil{}, Nil{}}}), W.poised(d74(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), d74_lit(o1, o3, o4, o5, o8, os), W.site_bits(B.site(d74(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}), W.poised_is(d74(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), d74_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}, d74_stands(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), on)) : W.Soaks(_)
  %Equal.sym(B.Plant, K.wired(B.site(d74(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), d74_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}), d74_plant(i1, i5, o3), d74_wired(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr, o1, o3, o4, o5, o8, os)) : W.Soaks(B.Live{_, W.begin(B.site(d74(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d74(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}})})
  %Equal.sym(B.State, W.begin(B.site(d74(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d74(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}), d74_start(W.lo(r1), W.hi(r1), False{}, W.lo(r4), W.hi(r4), False{}, W.lo(r5), W.hi(r5), False{}), d74_begins(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)) : W.Soaks(B.Live{d74_plant(i1, i5, o3), _})
  d74_runs(i1, i5, o3, W.lo(r1), False{}, W.lo(r4), False{}, W.lo(r5), False{}, W.hi(r4), W.hi(r5), W.hi(r1))

# B free IN | [End(true), Sort(0), Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 1), (5, 1, 2)] | under [5]
def d75(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> B.Design:
  B.Design{B.Layout{w, h, [B.Tile{B.Smelter{}, 5n, 0n, r0, i0, t0, l0},
    B.Tile{B.Underflow{}, 8n, 1n, r1, i1, t1, l1},
    B.Tile{B.Phase{}, 8n, 0n, r2, i2, Some{Game.Link{2n, 0n}}, l2},
    B.Tile{B.Phase{}, 2n, 0n, r3, i3, None{}, l3},
    B.Tile{B.Sorter{}, 2n, 1n, r4, None{}, t4, l4},
    B.Tile{B.Overflow{}, 7n, 1n, r5, i5, t5, l5},
    B.Tile{B.Smelter{}, 0n, 0n, r6, i6, t6, l6},
    B.Tile{B.Smelter{}, 3n, 0n, r7, i7, t7, l7},
    B.Tile{B.Node{}, 7n, 0n, r8, i8, t8, l8},
    B.Tile{B.Smelter{}, 9n, 0n, r9, i9, t9, l9}]},
    [P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}], gr}

def d75_lit(+o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>) -> +List<Bool>:
  True{} <> o1 <> True{} <> o3 <> o4 <> o5 <> True{} <> True{} <> o8 <> True{} <> os

def d75_parts(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool) -> +List<B.Part>:
  [B.Oven{True{}, 1, 40, [B.Way{5n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Gate{B.Under{}, i1, B.Four{Some{9n}, Some{11n}, Some{5n}, Some{2n}}}, B.Span{True{}, True{}, Some{B.Way{3n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Span{True{}, o3, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{12n, Game.South{}}]}, B.Gate{B.Sort{}, None{}, B.Four{Some{7n}, Some{13n}, Some{6n}, Some{3n}}}, B.Gate{B.Over{}, i5, B.Four{Some{1n}, Some{10n}, Some{0n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{4n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{2n, Game.West{}}]}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{1n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}]

def d75_feeds() -> +List<B.Feed>:
  [B.Feed{Some{10n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}]

def d75_plant(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool) -> B.Plant:
  B.Plant{d75_parts(i1, i5, o3), d75_feeds()}

def d75_start(+e1: Bool, +n1: Bool, +w1: Bool, +e4: Bool, +n4: Bool, +w4: Bool, +e5: Bool, +n5: Bool, +w5: Bool) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{e1, n1, w1, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Flips{e4, n4, w4, False{}}, B.Flips{e5, n5, w5, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def d75_stands(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> M.Yes(K.stands(d75(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), B.Luck{Nil{}, Nil{}})):
  {==}

def d75_wired(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>, +o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>) -> {K.wired(B.site(d75(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), d75_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}) == d75_plant(i1, i5, o3) : B.Plant}:
  {==}

def d75_begins(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> {W.begin(B.site(d75(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d75(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}) == d75_start(W.lo(r1), W.hi(r1), False{}, W.lo(r4), W.hi(r4), False{}, W.lo(r5), W.hi(r5), False{}) : B.State}:
  {==}

def d75_run0(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d75_parts(i1, i5, o3), d75_feeds()}, F.fast(41n, d75_parts(i1, i5, o3), d75_feeds(), d75_start(e1, False{}, w1, e4, False{}, w4, e5, False{}, w5))})):
  {==}

def d75_run1(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d75_parts(i1, i5, o3), d75_feeds()}, F.fast(41n, d75_parts(i1, i5, o3), d75_feeds(), d75_start(e1, False{}, w1, e4, True{}, w4, e5, False{}, w5))})):
  {==}

def d75_run2(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d75_parts(i1, i5, o3), d75_feeds()}, F.fast(47n, d75_parts(i1, i5, o3), d75_feeds(), d75_start(e1, False{}, w1, e4, False{}, w4, e5, True{}, w5))})):
  {==}

def d75_run3(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d75_parts(i1, i5, o3), d75_feeds()}, F.fast(47n, d75_parts(i1, i5, o3), d75_feeds(), d75_start(e1, False{}, w1, e4, True{}, w4, e5, True{}, w5))})):
  {==}

def d75_run4(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d75_parts(i1, i5, o3), d75_feeds()}, F.fast(41n, d75_parts(i1, i5, o3), d75_feeds(), d75_start(e1, True{}, w1, e4, False{}, w4, e5, False{}, w5))})):
  {==}

def d75_run5(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d75_parts(i1, i5, o3), d75_feeds()}, F.fast(41n, d75_parts(i1, i5, o3), d75_feeds(), d75_start(e1, True{}, w1, e4, True{}, w4, e5, False{}, w5))})):
  {==}

def d75_run6(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d75_parts(i1, i5, o3), d75_feeds()}, F.fast(47n, d75_parts(i1, i5, o3), d75_feeds(), d75_start(e1, True{}, w1, e4, False{}, w4, e5, True{}, w5))})):
  {==}

def d75_run7(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d75_parts(i1, i5, o3), d75_feeds()}, F.fast(47n, d75_parts(i1, i5, o3), d75_feeds(), d75_start(e1, True{}, w1, e4, True{}, w4, e5, True{}, w5))})):
  {==}

def d75_runs(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool, n4: Bool, n5: Bool, n1: Bool) -> W.Soaks(B.Live{d75_plant(i1, i5, o3), d75_start(e1, n1, w1, e4, n4, w4, e5, n5, w5)}):
  match n4 n5 n1:
    case False{} False{} False{}:
      W.soaks_fast(41n, 12n, d75_parts(i1, i5, o3), d75_feeds(), d75_start(e1, False{}, w1, e4, False{}, w4, e5, False{}, w5), d75_run0(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} False{} False{}:
      W.soaks_fast(41n, 12n, d75_parts(i1, i5, o3), d75_feeds(), d75_start(e1, False{}, w1, e4, True{}, w4, e5, False{}, w5), d75_run1(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} True{} False{}:
      W.soaks_fast(47n, 12n, d75_parts(i1, i5, o3), d75_feeds(), d75_start(e1, False{}, w1, e4, False{}, w4, e5, True{}, w5), d75_run2(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} True{} False{}:
      W.soaks_fast(47n, 12n, d75_parts(i1, i5, o3), d75_feeds(), d75_start(e1, False{}, w1, e4, True{}, w4, e5, True{}, w5), d75_run3(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} False{} True{}:
      W.soaks_fast(41n, 12n, d75_parts(i1, i5, o3), d75_feeds(), d75_start(e1, True{}, w1, e4, False{}, w4, e5, False{}, w5), d75_run4(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} False{} True{}:
      W.soaks_fast(41n, 12n, d75_parts(i1, i5, o3), d75_feeds(), d75_start(e1, True{}, w1, e4, True{}, w4, e5, False{}, w5), d75_run5(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} True{} True{}:
      W.soaks_fast(47n, 12n, d75_parts(i1, i5, o3), d75_feeds(), d75_start(e1, True{}, w1, e4, False{}, w4, e5, True{}, w5), d75_run6(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} True{} True{}:
      W.soaks_fast(47n, 12n, d75_parts(i1, i5, o3), d75_feeds(), d75_start(e1, True{}, w1, e4, True{}, w4, e5, True{}, w5), d75_run7(i1, i5, o3, e1, w1, e4, w4, e5, w5))

def d75_soaks(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>, +o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>, +on: {K.lights(B.site(d75(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))) == d75_lit(o1, o3, o4, o5, o8, os) : +List<Bool>}) -> W.Soaks(B.init(B.Job{d75(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), M.Nominal{}, B.Luck{Nil{}, Nil{}}})):
  %Equal.sym(B.Live, B.init(B.Job{d75(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), M.Nominal{}, B.Luck{Nil{}, Nil{}}}), W.poised(d75(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), d75_lit(o1, o3, o4, o5, o8, os), W.site_bits(B.site(d75(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}), W.poised_is(d75(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), d75_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}, d75_stands(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), on)) : W.Soaks(_)
  %Equal.sym(B.Plant, K.wired(B.site(d75(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), d75_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}), d75_plant(i1, i5, o3), d75_wired(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr, o1, o3, o4, o5, o8, os)) : W.Soaks(B.Live{_, W.begin(B.site(d75(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d75(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}})})
  %Equal.sym(B.State, W.begin(B.site(d75(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d75(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}), d75_start(W.lo(r1), W.hi(r1), False{}, W.lo(r4), W.hi(r4), False{}, W.lo(r5), W.hi(r5), False{}), d75_begins(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)) : W.Soaks(B.Live{d75_plant(i1, i5, o3), _})
  d75_runs(i1, i5, o3, W.lo(r1), False{}, W.lo(r4), False{}, W.lo(r5), False{}, W.hi(r4), W.hi(r5), W.hi(r1))

# B free IN | [End(true), Sort(0), Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 2), (4, 3, 4), (5, 1, 1)] | under [3, 5]
def d76(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> B.Design:
  B.Design{B.Layout{w, h, [B.Tile{B.Smelter{}, 5n, 0n, r0, i0, t0, l0},
    B.Tile{B.Underflow{}, 8n, 1n, r1, i1, t1, l1},
    B.Tile{B.Phase{}, 8n, 0n, r2, i2, Some{Game.Link{2n, 0n}}, l2},
    B.Tile{B.Phase{}, 2n, 0n, r3, i3, None{}, l3},
    B.Tile{B.Sorter{}, 2n, 1n, r4, None{}, t4, l4},
    B.Tile{B.Underflow{}, 7n, 1n, r5, i5, t5, l5},
    B.Tile{B.Smelter{}, 0n, 0n, r6, i6, t6, l6},
    B.Tile{B.Smelter{}, 3n, 0n, r7, i7, t7, l7},
    B.Tile{B.Node{}, 7n, 0n, r8, i8, t8, l8},
    B.Tile{B.Smelter{}, 9n, 0n, r9, i9, t9, l9}]},
    [P.Inlet{7n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}, P.Outlet{8n, 0n, Game.South{}}], gr}

def d76_lit(+o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>) -> +List<Bool>:
  True{} <> o1 <> True{} <> o3 <> o4 <> o5 <> True{} <> True{} <> o8 <> True{} <> os

def d76_parts(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool) -> +List<B.Part>:
  [B.Oven{True{}, 1, 40, [B.Way{5n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Gate{B.Under{}, i1, B.Four{Some{9n}, Some{11n}, Some{5n}, Some{2n}}}, B.Span{True{}, True{}, Some{B.Way{3n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.East{}}, B.Way{14n, Game.South{}}]}, B.Span{True{}, o3, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{12n, Game.South{}}]}, B.Gate{B.Sort{}, None{}, B.Four{Some{7n}, Some{13n}, Some{6n}, Some{3n}}}, B.Gate{B.Under{}, i5, B.Four{Some{1n}, Some{10n}, Some{0n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{4n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{2n, Game.West{}}]}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{1n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{18n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{19n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}, B.Sink{}]

def d76_feeds() -> +List<B.Feed>:
  [B.Feed{Some{10n}, Game.South{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 16n, M.Coal{}, Rate.Rate{11n, 59n}}]

def d76_plant(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool) -> B.Plant:
  B.Plant{d76_parts(i1, i5, o3), d76_feeds()}

def d76_start(+e1: Bool, +n1: Bool, +w1: Bool, +e4: Bool, +n4: Bool, +w4: Bool, +e5: Bool, +n5: Bool, +w5: Bool) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{e1, n1, w1, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Flips{e4, n4, w4, False{}}, B.Flips{e5, n5, w5, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n, 18n, 19n], [0n, 0n], 0n, False{}, False{}}

def d76_stands(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> M.Yes(K.stands(d76(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), B.Luck{Nil{}, Nil{}})):
  {==}

def d76_wired(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>, +o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>) -> {K.wired(B.site(d76(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), d76_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}) == d76_plant(i1, i5, o3) : B.Plant}:
  {==}

def d76_begins(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> {W.begin(B.site(d76(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d76(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}) == d76_start(W.lo(r1), W.hi(r1), False{}, W.lo(r4), W.hi(r4), False{}, W.lo(r5), W.hi(r5), False{}) : B.State}:
  {==}

def d76_run0(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d76_parts(i1, i5, o3), d76_feeds()}, F.fast(41n, d76_parts(i1, i5, o3), d76_feeds(), d76_start(e1, False{}, w1, e4, False{}, w4, e5, False{}, w5))})):
  {==}

def d76_run1(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d76_parts(i1, i5, o3), d76_feeds()}, F.fast(41n, d76_parts(i1, i5, o3), d76_feeds(), d76_start(e1, False{}, w1, e4, True{}, w4, e5, False{}, w5))})):
  {==}

def d76_run2(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d76_parts(i1, i5, o3), d76_feeds()}, F.fast(47n, d76_parts(i1, i5, o3), d76_feeds(), d76_start(e1, False{}, w1, e4, False{}, w4, e5, True{}, w5))})):
  {==}

def d76_run3(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d76_parts(i1, i5, o3), d76_feeds()}, F.fast(47n, d76_parts(i1, i5, o3), d76_feeds(), d76_start(e1, False{}, w1, e4, True{}, w4, e5, True{}, w5))})):
  {==}

def d76_run4(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d76_parts(i1, i5, o3), d76_feeds()}, F.fast(41n, d76_parts(i1, i5, o3), d76_feeds(), d76_start(e1, True{}, w1, e4, False{}, w4, e5, False{}, w5))})):
  {==}

def d76_run5(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d76_parts(i1, i5, o3), d76_feeds()}, F.fast(41n, d76_parts(i1, i5, o3), d76_feeds(), d76_start(e1, True{}, w1, e4, True{}, w4, e5, False{}, w5))})):
  {==}

def d76_run6(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d76_parts(i1, i5, o3), d76_feeds()}, F.fast(47n, d76_parts(i1, i5, o3), d76_feeds(), d76_start(e1, True{}, w1, e4, False{}, w4, e5, True{}, w5))})):
  {==}

def d76_run7(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d76_parts(i1, i5, o3), d76_feeds()}, F.fast(47n, d76_parts(i1, i5, o3), d76_feeds(), d76_start(e1, True{}, w1, e4, True{}, w4, e5, True{}, w5))})):
  {==}

def d76_runs(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool, n4: Bool, n5: Bool, n1: Bool) -> W.Soaks(B.Live{d76_plant(i1, i5, o3), d76_start(e1, n1, w1, e4, n4, w4, e5, n5, w5)}):
  match n4 n5 n1:
    case False{} False{} False{}:
      W.soaks_fast(41n, 12n, d76_parts(i1, i5, o3), d76_feeds(), d76_start(e1, False{}, w1, e4, False{}, w4, e5, False{}, w5), d76_run0(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} False{} False{}:
      W.soaks_fast(41n, 12n, d76_parts(i1, i5, o3), d76_feeds(), d76_start(e1, False{}, w1, e4, True{}, w4, e5, False{}, w5), d76_run1(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} True{} False{}:
      W.soaks_fast(47n, 12n, d76_parts(i1, i5, o3), d76_feeds(), d76_start(e1, False{}, w1, e4, False{}, w4, e5, True{}, w5), d76_run2(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} True{} False{}:
      W.soaks_fast(47n, 12n, d76_parts(i1, i5, o3), d76_feeds(), d76_start(e1, False{}, w1, e4, True{}, w4, e5, True{}, w5), d76_run3(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} False{} True{}:
      W.soaks_fast(41n, 12n, d76_parts(i1, i5, o3), d76_feeds(), d76_start(e1, True{}, w1, e4, False{}, w4, e5, False{}, w5), d76_run4(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} False{} True{}:
      W.soaks_fast(41n, 12n, d76_parts(i1, i5, o3), d76_feeds(), d76_start(e1, True{}, w1, e4, True{}, w4, e5, False{}, w5), d76_run5(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} True{} True{}:
      W.soaks_fast(47n, 12n, d76_parts(i1, i5, o3), d76_feeds(), d76_start(e1, True{}, w1, e4, False{}, w4, e5, True{}, w5), d76_run6(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} True{} True{}:
      W.soaks_fast(47n, 12n, d76_parts(i1, i5, o3), d76_feeds(), d76_start(e1, True{}, w1, e4, True{}, w4, e5, True{}, w5), d76_run7(i1, i5, o3, e1, w1, e4, w4, e5, w5))

def d76_soaks(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>, +o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>, +on: {K.lights(B.site(d76(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))) == d76_lit(o1, o3, o4, o5, o8, os) : +List<Bool>}) -> W.Soaks(B.init(B.Job{d76(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), M.Nominal{}, B.Luck{Nil{}, Nil{}}})):
  %Equal.sym(B.Live, B.init(B.Job{d76(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), M.Nominal{}, B.Luck{Nil{}, Nil{}}}), W.poised(d76(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), d76_lit(o1, o3, o4, o5, o8, os), W.site_bits(B.site(d76(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}), W.poised_is(d76(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), d76_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}, d76_stands(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), on)) : W.Soaks(_)
  %Equal.sym(B.Plant, K.wired(B.site(d76(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), d76_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}), d76_plant(i1, i5, o3), d76_wired(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr, o1, o3, o4, o5, o8, os)) : W.Soaks(B.Live{_, W.begin(B.site(d76(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d76(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}})})
  %Equal.sym(B.State, W.begin(B.site(d76(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d76(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}), d76_start(W.lo(r1), W.hi(r1), False{}, W.lo(r4), W.hi(r4), False{}, W.lo(r5), W.hi(r5), False{}), d76_begins(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)) : W.Soaks(B.Live{d76_plant(i1, i5, o3), _})
  d76_runs(i1, i5, o3, W.lo(r1), False{}, W.lo(r4), False{}, W.lo(r5), False{}, W.hi(r4), W.hi(r5), W.hi(r1))

# B free IN | [End(true), Sort(0), Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 2), (4, 3, 4), (5, 1, 1)] | under [5]
def d77(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> B.Design:
  B.Design{B.Layout{w, h, [B.Tile{B.Smelter{}, 5n, 0n, r0, i0, t0, l0},
    B.Tile{B.Underflow{}, 8n, 1n, r1, i1, t1, l1},
    B.Tile{B.Phase{}, 8n, 0n, r2, i2, Some{Game.Link{2n, 0n}}, l2},
    B.Tile{B.Phase{}, 2n, 0n, r3, i3, None{}, l3},
    B.Tile{B.Sorter{}, 2n, 1n, r4, None{}, t4, l4},
    B.Tile{B.Overflow{}, 7n, 1n, r5, i5, t5, l5},
    B.Tile{B.Smelter{}, 0n, 0n, r6, i6, t6, l6},
    B.Tile{B.Smelter{}, 3n, 0n, r7, i7, t7, l7},
    B.Tile{B.Node{}, 7n, 0n, r8, i8, t8, l8},
    B.Tile{B.Smelter{}, 9n, 0n, r9, i9, t9, l9}]},
    [P.Inlet{7n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}, P.Outlet{8n, 0n, Game.South{}}], gr}

def d77_lit(+o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>) -> +List<Bool>:
  True{} <> o1 <> True{} <> o3 <> o4 <> o5 <> True{} <> True{} <> o8 <> True{} <> os

def d77_parts(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool) -> +List<B.Part>:
  [B.Oven{True{}, 1, 40, [B.Way{5n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Gate{B.Under{}, i1, B.Four{Some{9n}, Some{11n}, Some{5n}, Some{2n}}}, B.Span{True{}, True{}, Some{B.Way{3n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.East{}}, B.Way{14n, Game.South{}}]}, B.Span{True{}, o3, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{12n, Game.South{}}]}, B.Gate{B.Sort{}, None{}, B.Four{Some{7n}, Some{13n}, Some{6n}, Some{3n}}}, B.Gate{B.Over{}, i5, B.Four{Some{1n}, Some{10n}, Some{0n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{4n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{2n, Game.West{}}]}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{1n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{18n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{19n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}, B.Sink{}]

def d77_feeds() -> +List<B.Feed>:
  [B.Feed{Some{10n}, Game.South{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 16n, M.Coal{}, Rate.Rate{11n, 59n}}]

def d77_plant(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool) -> B.Plant:
  B.Plant{d77_parts(i1, i5, o3), d77_feeds()}

def d77_start(+e1: Bool, +n1: Bool, +w1: Bool, +e4: Bool, +n4: Bool, +w4: Bool, +e5: Bool, +n5: Bool, +w5: Bool) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{e1, n1, w1, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Flips{e4, n4, w4, False{}}, B.Flips{e5, n5, w5, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n, 18n, 19n], [0n, 0n], 0n, False{}, False{}}

def d77_stands(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> M.Yes(K.stands(d77(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), B.Luck{Nil{}, Nil{}})):
  {==}

def d77_wired(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>, +o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>) -> {K.wired(B.site(d77(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), d77_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}) == d77_plant(i1, i5, o3) : B.Plant}:
  {==}

def d77_begins(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> {W.begin(B.site(d77(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d77(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}) == d77_start(W.lo(r1), W.hi(r1), False{}, W.lo(r4), W.hi(r4), False{}, W.lo(r5), W.hi(r5), False{}) : B.State}:
  {==}

def d77_run0(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d77_parts(i1, i5, o3), d77_feeds()}, F.fast(41n, d77_parts(i1, i5, o3), d77_feeds(), d77_start(e1, False{}, w1, e4, False{}, w4, e5, False{}, w5))})):
  {==}

def d77_run1(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d77_parts(i1, i5, o3), d77_feeds()}, F.fast(41n, d77_parts(i1, i5, o3), d77_feeds(), d77_start(e1, False{}, w1, e4, True{}, w4, e5, False{}, w5))})):
  {==}

def d77_run2(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d77_parts(i1, i5, o3), d77_feeds()}, F.fast(47n, d77_parts(i1, i5, o3), d77_feeds(), d77_start(e1, False{}, w1, e4, False{}, w4, e5, True{}, w5))})):
  {==}

def d77_run3(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d77_parts(i1, i5, o3), d77_feeds()}, F.fast(47n, d77_parts(i1, i5, o3), d77_feeds(), d77_start(e1, False{}, w1, e4, True{}, w4, e5, True{}, w5))})):
  {==}

def d77_run4(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d77_parts(i1, i5, o3), d77_feeds()}, F.fast(41n, d77_parts(i1, i5, o3), d77_feeds(), d77_start(e1, True{}, w1, e4, False{}, w4, e5, False{}, w5))})):
  {==}

def d77_run5(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d77_parts(i1, i5, o3), d77_feeds()}, F.fast(41n, d77_parts(i1, i5, o3), d77_feeds(), d77_start(e1, True{}, w1, e4, True{}, w4, e5, False{}, w5))})):
  {==}

def d77_run6(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d77_parts(i1, i5, o3), d77_feeds()}, F.fast(47n, d77_parts(i1, i5, o3), d77_feeds(), d77_start(e1, True{}, w1, e4, False{}, w4, e5, True{}, w5))})):
  {==}

def d77_run7(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d77_parts(i1, i5, o3), d77_feeds()}, F.fast(47n, d77_parts(i1, i5, o3), d77_feeds(), d77_start(e1, True{}, w1, e4, True{}, w4, e5, True{}, w5))})):
  {==}

def d77_runs(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool, n4: Bool, n5: Bool, n1: Bool) -> W.Soaks(B.Live{d77_plant(i1, i5, o3), d77_start(e1, n1, w1, e4, n4, w4, e5, n5, w5)}):
  match n4 n5 n1:
    case False{} False{} False{}:
      W.soaks_fast(41n, 12n, d77_parts(i1, i5, o3), d77_feeds(), d77_start(e1, False{}, w1, e4, False{}, w4, e5, False{}, w5), d77_run0(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} False{} False{}:
      W.soaks_fast(41n, 12n, d77_parts(i1, i5, o3), d77_feeds(), d77_start(e1, False{}, w1, e4, True{}, w4, e5, False{}, w5), d77_run1(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} True{} False{}:
      W.soaks_fast(47n, 12n, d77_parts(i1, i5, o3), d77_feeds(), d77_start(e1, False{}, w1, e4, False{}, w4, e5, True{}, w5), d77_run2(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} True{} False{}:
      W.soaks_fast(47n, 12n, d77_parts(i1, i5, o3), d77_feeds(), d77_start(e1, False{}, w1, e4, True{}, w4, e5, True{}, w5), d77_run3(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} False{} True{}:
      W.soaks_fast(41n, 12n, d77_parts(i1, i5, o3), d77_feeds(), d77_start(e1, True{}, w1, e4, False{}, w4, e5, False{}, w5), d77_run4(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} False{} True{}:
      W.soaks_fast(41n, 12n, d77_parts(i1, i5, o3), d77_feeds(), d77_start(e1, True{}, w1, e4, True{}, w4, e5, False{}, w5), d77_run5(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} True{} True{}:
      W.soaks_fast(47n, 12n, d77_parts(i1, i5, o3), d77_feeds(), d77_start(e1, True{}, w1, e4, False{}, w4, e5, True{}, w5), d77_run6(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} True{} True{}:
      W.soaks_fast(47n, 12n, d77_parts(i1, i5, o3), d77_feeds(), d77_start(e1, True{}, w1, e4, True{}, w4, e5, True{}, w5), d77_run7(i1, i5, o3, e1, w1, e4, w4, e5, w5))

def d77_soaks(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>, +o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>, +on: {K.lights(B.site(d77(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))) == d77_lit(o1, o3, o4, o5, o8, os) : +List<Bool>}) -> W.Soaks(B.init(B.Job{d77(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), M.Nominal{}, B.Luck{Nil{}, Nil{}}})):
  %Equal.sym(B.Live, B.init(B.Job{d77(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), M.Nominal{}, B.Luck{Nil{}, Nil{}}}), W.poised(d77(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), d77_lit(o1, o3, o4, o5, o8, os), W.site_bits(B.site(d77(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}), W.poised_is(d77(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), d77_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}, d77_stands(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), on)) : W.Soaks(_)
  %Equal.sym(B.Plant, K.wired(B.site(d77(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), d77_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}), d77_plant(i1, i5, o3), d77_wired(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr, o1, o3, o4, o5, o8, os)) : W.Soaks(B.Live{_, W.begin(B.site(d77(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d77(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}})})
  %Equal.sym(B.State, W.begin(B.site(d77(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d77(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}), d77_start(W.lo(r1), W.hi(r1), False{}, W.lo(r4), W.hi(r4), False{}, W.lo(r5), W.hi(r5), False{}), d77_begins(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)) : W.Soaks(B.Live{d77_plant(i1, i5, o3), _})
  d77_runs(i1, i5, o3, W.lo(r1), False{}, W.lo(r4), False{}, W.lo(r5), False{}, W.hi(r4), W.hi(r5), W.hi(r1))

# B free IN | [End(true), Sort(0), Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 2), (5, 1, 1)] | under [3, 5]
def d78(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> B.Design:
  B.Design{B.Layout{w, h, [B.Tile{B.Smelter{}, 5n, 0n, r0, i0, t0, l0},
    B.Tile{B.Underflow{}, 8n, 1n, r1, i1, t1, l1},
    B.Tile{B.Phase{}, 8n, 0n, r2, i2, Some{Game.Link{2n, 0n}}, l2},
    B.Tile{B.Phase{}, 2n, 0n, r3, i3, None{}, l3},
    B.Tile{B.Sorter{}, 2n, 1n, r4, None{}, t4, l4},
    B.Tile{B.Underflow{}, 7n, 1n, r5, i5, t5, l5},
    B.Tile{B.Smelter{}, 0n, 0n, r6, i6, t6, l6},
    B.Tile{B.Smelter{}, 3n, 0n, r7, i7, t7, l7},
    B.Tile{B.Node{}, 7n, 0n, r8, i8, t8, l8},
    B.Tile{B.Smelter{}, 9n, 0n, r9, i9, t9, l9}]},
    [P.Inlet{7n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}], gr}

def d78_lit(+o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>) -> +List<Bool>:
  True{} <> o1 <> True{} <> o3 <> o4 <> o5 <> True{} <> True{} <> o8 <> True{} <> os

def d78_parts(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool) -> +List<B.Part>:
  [B.Oven{True{}, 1, 40, [B.Way{5n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Gate{B.Under{}, i1, B.Four{Some{9n}, Some{11n}, Some{5n}, Some{2n}}}, B.Span{True{}, True{}, Some{B.Way{3n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Span{True{}, o3, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{12n, Game.South{}}]}, B.Gate{B.Sort{}, None{}, B.Four{Some{7n}, Some{13n}, Some{6n}, Some{3n}}}, B.Gate{B.Under{}, i5, B.Four{Some{1n}, Some{10n}, Some{0n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{4n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{2n, Game.West{}}]}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{1n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}]

def d78_feeds() -> +List<B.Feed>:
  [B.Feed{Some{10n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 15n, M.Coal{}, Rate.Rate{11n, 59n}}]

def d78_plant(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool) -> B.Plant:
  B.Plant{d78_parts(i1, i5, o3), d78_feeds()}

def d78_start(+e1: Bool, +n1: Bool, +w1: Bool, +e4: Bool, +n4: Bool, +w4: Bool, +e5: Bool, +n5: Bool, +w5: Bool) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{e1, n1, w1, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Flips{e4, n4, w4, False{}}, B.Flips{e5, n5, w5, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def d78_stands(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> M.Yes(K.stands(d78(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), B.Luck{Nil{}, Nil{}})):
  {==}

def d78_wired(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>, +o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>) -> {K.wired(B.site(d78(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), d78_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}) == d78_plant(i1, i5, o3) : B.Plant}:
  {==}

def d78_begins(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> {W.begin(B.site(d78(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d78(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}) == d78_start(W.lo(r1), W.hi(r1), False{}, W.lo(r4), W.hi(r4), False{}, W.lo(r5), W.hi(r5), False{}) : B.State}:
  {==}

def d78_run0(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d78_parts(i1, i5, o3), d78_feeds()}, F.fast(41n, d78_parts(i1, i5, o3), d78_feeds(), d78_start(e1, False{}, w1, e4, False{}, w4, e5, False{}, w5))})):
  {==}

def d78_run1(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d78_parts(i1, i5, o3), d78_feeds()}, F.fast(41n, d78_parts(i1, i5, o3), d78_feeds(), d78_start(e1, False{}, w1, e4, True{}, w4, e5, False{}, w5))})):
  {==}

def d78_run2(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d78_parts(i1, i5, o3), d78_feeds()}, F.fast(47n, d78_parts(i1, i5, o3), d78_feeds(), d78_start(e1, False{}, w1, e4, False{}, w4, e5, True{}, w5))})):
  {==}

def d78_run3(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d78_parts(i1, i5, o3), d78_feeds()}, F.fast(47n, d78_parts(i1, i5, o3), d78_feeds(), d78_start(e1, False{}, w1, e4, True{}, w4, e5, True{}, w5))})):
  {==}

def d78_run4(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d78_parts(i1, i5, o3), d78_feeds()}, F.fast(41n, d78_parts(i1, i5, o3), d78_feeds(), d78_start(e1, True{}, w1, e4, False{}, w4, e5, False{}, w5))})):
  {==}

def d78_run5(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d78_parts(i1, i5, o3), d78_feeds()}, F.fast(41n, d78_parts(i1, i5, o3), d78_feeds(), d78_start(e1, True{}, w1, e4, True{}, w4, e5, False{}, w5))})):
  {==}

def d78_run6(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d78_parts(i1, i5, o3), d78_feeds()}, F.fast(47n, d78_parts(i1, i5, o3), d78_feeds(), d78_start(e1, True{}, w1, e4, False{}, w4, e5, True{}, w5))})):
  {==}

def d78_run7(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d78_parts(i1, i5, o3), d78_feeds()}, F.fast(47n, d78_parts(i1, i5, o3), d78_feeds(), d78_start(e1, True{}, w1, e4, True{}, w4, e5, True{}, w5))})):
  {==}

def d78_runs(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool, n4: Bool, n5: Bool, n1: Bool) -> W.Soaks(B.Live{d78_plant(i1, i5, o3), d78_start(e1, n1, w1, e4, n4, w4, e5, n5, w5)}):
  match n4 n5 n1:
    case False{} False{} False{}:
      W.soaks_fast(41n, 12n, d78_parts(i1, i5, o3), d78_feeds(), d78_start(e1, False{}, w1, e4, False{}, w4, e5, False{}, w5), d78_run0(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} False{} False{}:
      W.soaks_fast(41n, 12n, d78_parts(i1, i5, o3), d78_feeds(), d78_start(e1, False{}, w1, e4, True{}, w4, e5, False{}, w5), d78_run1(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} True{} False{}:
      W.soaks_fast(47n, 12n, d78_parts(i1, i5, o3), d78_feeds(), d78_start(e1, False{}, w1, e4, False{}, w4, e5, True{}, w5), d78_run2(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} True{} False{}:
      W.soaks_fast(47n, 12n, d78_parts(i1, i5, o3), d78_feeds(), d78_start(e1, False{}, w1, e4, True{}, w4, e5, True{}, w5), d78_run3(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} False{} True{}:
      W.soaks_fast(41n, 12n, d78_parts(i1, i5, o3), d78_feeds(), d78_start(e1, True{}, w1, e4, False{}, w4, e5, False{}, w5), d78_run4(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} False{} True{}:
      W.soaks_fast(41n, 12n, d78_parts(i1, i5, o3), d78_feeds(), d78_start(e1, True{}, w1, e4, True{}, w4, e5, False{}, w5), d78_run5(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} True{} True{}:
      W.soaks_fast(47n, 12n, d78_parts(i1, i5, o3), d78_feeds(), d78_start(e1, True{}, w1, e4, False{}, w4, e5, True{}, w5), d78_run6(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} True{} True{}:
      W.soaks_fast(47n, 12n, d78_parts(i1, i5, o3), d78_feeds(), d78_start(e1, True{}, w1, e4, True{}, w4, e5, True{}, w5), d78_run7(i1, i5, o3, e1, w1, e4, w4, e5, w5))

def d78_soaks(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>, +o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>, +on: {K.lights(B.site(d78(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))) == d78_lit(o1, o3, o4, o5, o8, os) : +List<Bool>}) -> W.Soaks(B.init(B.Job{d78(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), M.Nominal{}, B.Luck{Nil{}, Nil{}}})):
  %Equal.sym(B.Live, B.init(B.Job{d78(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), M.Nominal{}, B.Luck{Nil{}, Nil{}}}), W.poised(d78(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), d78_lit(o1, o3, o4, o5, o8, os), W.site_bits(B.site(d78(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}), W.poised_is(d78(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), d78_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}, d78_stands(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), on)) : W.Soaks(_)
  %Equal.sym(B.Plant, K.wired(B.site(d78(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), d78_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}), d78_plant(i1, i5, o3), d78_wired(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr, o1, o3, o4, o5, o8, os)) : W.Soaks(B.Live{_, W.begin(B.site(d78(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d78(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}})})
  %Equal.sym(B.State, W.begin(B.site(d78(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d78(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}), d78_start(W.lo(r1), W.hi(r1), False{}, W.lo(r4), W.hi(r4), False{}, W.lo(r5), W.hi(r5), False{}), d78_begins(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)) : W.Soaks(B.Live{d78_plant(i1, i5, o3), _})
  d78_runs(i1, i5, o3, W.lo(r1), False{}, W.lo(r4), False{}, W.lo(r5), False{}, W.hi(r4), W.hi(r5), W.hi(r1))

# B free IN | [End(true), Sort(0), Inert, Gate, Link(true, 0), Gate] | [(0, 3, 4), (1, 1, 4), (3, 1, 2), (5, 1, 1)] | under [5]
def d79(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> B.Design:
  B.Design{B.Layout{w, h, [B.Tile{B.Smelter{}, 5n, 0n, r0, i0, t0, l0},
    B.Tile{B.Underflow{}, 8n, 1n, r1, i1, t1, l1},
    B.Tile{B.Phase{}, 8n, 0n, r2, i2, Some{Game.Link{2n, 0n}}, l2},
    B.Tile{B.Phase{}, 2n, 0n, r3, i3, None{}, l3},
    B.Tile{B.Sorter{}, 2n, 1n, r4, None{}, t4, l4},
    B.Tile{B.Overflow{}, 7n, 1n, r5, i5, t5, l5},
    B.Tile{B.Smelter{}, 0n, 0n, r6, i6, t6, l6},
    B.Tile{B.Smelter{}, 3n, 0n, r7, i7, t7, l7},
    B.Tile{B.Node{}, 7n, 0n, r8, i8, t8, l8},
    B.Tile{B.Smelter{}, 9n, 0n, r9, i9, t9, l9}]},
    [P.Inlet{7n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}], gr}

def d79_lit(+o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>) -> +List<Bool>:
  True{} <> o1 <> True{} <> o3 <> o4 <> o5 <> True{} <> True{} <> o8 <> True{} <> os

def d79_parts(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool) -> +List<B.Part>:
  [B.Oven{True{}, 1, 40, [B.Way{5n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Gate{B.Under{}, i1, B.Four{Some{9n}, Some{11n}, Some{5n}, Some{2n}}}, B.Span{True{}, True{}, Some{B.Way{3n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Span{True{}, o3, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{12n, Game.South{}}]}, B.Gate{B.Sort{}, None{}, B.Four{Some{7n}, Some{13n}, Some{6n}, Some{3n}}}, B.Gate{B.Over{}, i5, B.Four{Some{1n}, Some{10n}, Some{0n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{4n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{2n, Game.West{}}]}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{1n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}]

def d79_feeds() -> +List<B.Feed>:
  [B.Feed{Some{10n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 15n, M.Coal{}, Rate.Rate{11n, 59n}}]

def d79_plant(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool) -> B.Plant:
  B.Plant{d79_parts(i1, i5, o3), d79_feeds()}

def d79_start(+e1: Bool, +n1: Bool, +w1: Bool, +e4: Bool, +n4: Bool, +w4: Bool, +e5: Bool, +n5: Bool, +w5: Bool) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{e1, n1, w1, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Flips{e4, n4, w4, False{}}, B.Flips{e5, n5, w5, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def d79_stands(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> M.Yes(K.stands(d79(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), B.Luck{Nil{}, Nil{}})):
  {==}

def d79_wired(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>, +o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>) -> {K.wired(B.site(d79(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), d79_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}) == d79_plant(i1, i5, o3) : B.Plant}:
  {==}

def d79_begins(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>) -> {W.begin(B.site(d79(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d79(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}) == d79_start(W.lo(r1), W.hi(r1), False{}, W.lo(r4), W.hi(r4), False{}, W.lo(r5), W.hi(r5), False{}) : B.State}:
  {==}

def d79_run0(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d79_parts(i1, i5, o3), d79_feeds()}, F.fast(41n, d79_parts(i1, i5, o3), d79_feeds(), d79_start(e1, False{}, w1, e4, False{}, w4, e5, False{}, w5))})):
  {==}

def d79_run1(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d79_parts(i1, i5, o3), d79_feeds()}, F.fast(41n, d79_parts(i1, i5, o3), d79_feeds(), d79_start(e1, False{}, w1, e4, True{}, w4, e5, False{}, w5))})):
  {==}

def d79_run2(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d79_parts(i1, i5, o3), d79_feeds()}, F.fast(47n, d79_parts(i1, i5, o3), d79_feeds(), d79_start(e1, False{}, w1, e4, False{}, w4, e5, True{}, w5))})):
  {==}

def d79_run3(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d79_parts(i1, i5, o3), d79_feeds()}, F.fast(47n, d79_parts(i1, i5, o3), d79_feeds(), d79_start(e1, False{}, w1, e4, True{}, w4, e5, True{}, w5))})):
  {==}

def d79_run4(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d79_parts(i1, i5, o3), d79_feeds()}, F.fast(41n, d79_parts(i1, i5, o3), d79_feeds(), d79_start(e1, True{}, w1, e4, False{}, w4, e5, False{}, w5))})):
  {==}

def d79_run5(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d79_parts(i1, i5, o3), d79_feeds()}, F.fast(41n, d79_parts(i1, i5, o3), d79_feeds(), d79_start(e1, True{}, w1, e4, True{}, w4, e5, False{}, w5))})):
  {==}

def d79_run6(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d79_parts(i1, i5, o3), d79_feeds()}, F.fast(47n, d79_parts(i1, i5, o3), d79_feeds(), d79_start(e1, True{}, w1, e4, False{}, w4, e5, True{}, w5))})):
  {==}

def d79_run7(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool) -> M.Yes(W.soaked(12n, B.Live{B.Plant{d79_parts(i1, i5, o3), d79_feeds()}, F.fast(47n, d79_parts(i1, i5, o3), d79_feeds(), d79_start(e1, True{}, w1, e4, True{}, w4, e5, True{}, w5))})):
  {==}

def d79_runs(+i1: Maybe<&2, M.Item>, +i5: Maybe<&2, M.Item>, +o3: Bool, +e1: Bool, +w1: Bool, +e4: Bool, +w4: Bool, +e5: Bool, +w5: Bool, n4: Bool, n5: Bool, n1: Bool) -> W.Soaks(B.Live{d79_plant(i1, i5, o3), d79_start(e1, n1, w1, e4, n4, w4, e5, n5, w5)}):
  match n4 n5 n1:
    case False{} False{} False{}:
      W.soaks_fast(41n, 12n, d79_parts(i1, i5, o3), d79_feeds(), d79_start(e1, False{}, w1, e4, False{}, w4, e5, False{}, w5), d79_run0(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} False{} False{}:
      W.soaks_fast(41n, 12n, d79_parts(i1, i5, o3), d79_feeds(), d79_start(e1, False{}, w1, e4, True{}, w4, e5, False{}, w5), d79_run1(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} True{} False{}:
      W.soaks_fast(47n, 12n, d79_parts(i1, i5, o3), d79_feeds(), d79_start(e1, False{}, w1, e4, False{}, w4, e5, True{}, w5), d79_run2(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} True{} False{}:
      W.soaks_fast(47n, 12n, d79_parts(i1, i5, o3), d79_feeds(), d79_start(e1, False{}, w1, e4, True{}, w4, e5, True{}, w5), d79_run3(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} False{} True{}:
      W.soaks_fast(41n, 12n, d79_parts(i1, i5, o3), d79_feeds(), d79_start(e1, True{}, w1, e4, False{}, w4, e5, False{}, w5), d79_run4(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} False{} True{}:
      W.soaks_fast(41n, 12n, d79_parts(i1, i5, o3), d79_feeds(), d79_start(e1, True{}, w1, e4, True{}, w4, e5, False{}, w5), d79_run5(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case False{} True{} True{}:
      W.soaks_fast(47n, 12n, d79_parts(i1, i5, o3), d79_feeds(), d79_start(e1, True{}, w1, e4, False{}, w4, e5, True{}, w5), d79_run6(i1, i5, o3, e1, w1, e4, w4, e5, w5))
    case True{} True{} True{}:
      W.soaks_fast(47n, 12n, d79_parts(i1, i5, o3), d79_feeds(), d79_start(e1, True{}, w1, e4, True{}, w4, e5, True{}, w5), d79_run7(i1, i5, o3, e1, w1, e4, w4, e5, w5))

def d79_soaks(+w: Nat, +h: Nat, +i0: Maybe<&2, M.Item>, +t0: Maybe<&2, Game.Link>, +r0: Game.Rot, +l0: +List<Game.Link>, +i1: Maybe<&2, M.Item>, +t1: Maybe<&2, Game.Link>, +r1: Game.Rot, +l1: +List<Game.Link>, +i2: Maybe<&2, M.Item>, +r2: Game.Rot, +l2: +List<Game.Link>, +i3: Maybe<&2, M.Item>, +r3: Game.Rot, +l3: +List<Game.Link>, +t4: Maybe<&2, Game.Link>, +r4: Game.Rot, +l4: +List<Game.Link>, +i5: Maybe<&2, M.Item>, +t5: Maybe<&2, Game.Link>, +r5: Game.Rot, +l5: +List<Game.Link>, +i6: Maybe<&2, M.Item>, +t6: Maybe<&2, Game.Link>, +r6: Game.Rot, +l6: +List<Game.Link>, +i7: Maybe<&2, M.Item>, +t7: Maybe<&2, Game.Link>, +r7: Game.Rot, +l7: +List<Game.Link>, +i8: Maybe<&2, M.Item>, +t8: Maybe<&2, Game.Link>, +r8: Game.Rot, +l8: +List<Game.Link>, +i9: Maybe<&2, M.Item>, +t9: Maybe<&2, Game.Link>, +r9: Game.Rot, +l9: +List<Game.Link>, +gr: +List<Game.Link>, +o1: Bool, +o3: Bool, +o4: Bool, +o5: Bool, +o8: Bool, +os: +List<Bool>, +on: {K.lights(B.site(d79(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))) == d79_lit(o1, o3, o4, o5, o8, os) : +List<Bool>}) -> W.Soaks(B.init(B.Job{d79(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), M.Nominal{}, B.Luck{Nil{}, Nil{}}})):
  %Equal.sym(B.Live, B.init(B.Job{d79(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), M.Nominal{}, B.Luck{Nil{}, Nil{}}}), W.poised(d79(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), d79_lit(o1, o3, o4, o5, o8, os), W.site_bits(B.site(d79(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}), W.poised_is(d79(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), d79_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}, d79_stands(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr), on)) : W.Soaks(_)
  %Equal.sym(B.Plant, K.wired(B.site(d79(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), d79_lit(o1, o3, o4, o5, o8, os), B.Luck{Nil{}, Nil{}}), d79_plant(i1, i5, o3), d79_wired(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr, o1, o3, o4, o5, o8, os)) : W.Soaks(B.Live{_, W.begin(B.site(d79(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d79(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}})})
  %Equal.sym(B.State, W.begin(B.site(d79(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)), W.site_bits(B.site(d79(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr))), B.Luck{Nil{}, Nil{}}), d79_start(W.lo(r1), W.hi(r1), False{}, W.lo(r4), W.hi(r4), False{}, W.lo(r5), W.hi(r5), False{}), d79_begins(w, h, i0, t0, r0, l0, i1, t1, r1, l1, i2, r2, l2, i3, r3, l3, t4, r4, l4, i5, t5, r5, l5, i6, t6, r6, l6, i7, t7, r7, l7, i8, t8, r8, l8, i9, t9, r9, l9, gr)) : W.Soaks(B.Live{d79_plant(i1, i5, o3), _})
  d79_runs(i1, i5, o3, W.lo(r1), False{}, W.lo(r4), False{}, W.lo(r5), False{}, W.hi(r4), W.hi(r5), W.hi(r1))
