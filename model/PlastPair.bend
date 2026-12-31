import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PlastClock.bend as C
import ./PlastOne.bend as P
import ./PlastRow.bend as R
import ./Timing.bend as T

# The print of 4 by 3 for two plastanium compressors, and what its blocks hand over.
# Written by explore/plast/proof/pair.py and pre.py.
#
# Blocks 0 and 1 are the compressors A (left) and B (above on the right). 2 is the
# underflow gate between them, 3 the sorter right of it, set to titanium. Belt 5 brings the
# titanium from below into the gate: A gets it while it has fewer than ten, else B. Both
# give plastanium to the gate; it goes on to the sorter and down onto belt 6. 4 is the
# power node. 7 is the belt outside that would bring the titanium (always empty; a feed
# holds the titanium itself), 8 takes the plastanium. Any order of updates, any order of
# a compressor's neighbours, both timings.


def ways_a(+o: Fo.Three) -> +List<B.Way>:
  Fo.three(o, B.Way{1n, Game.East{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}})

def ways_b(+o: Fo.Three) -> +List<B.Way>:
  Fo.three(o, B.Way{0n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{3n, Game.South{}})

def by_gate() -> B.Four:
  B.Four{Some{3n}, Some{1n}, Some{0n}, Some{5n}}

def by_sorter() -> B.Four:
  B.Four{None{}, Some{1n}, Some{2n}, Some{6n}}

def parts(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool) -> +List<G.Part>:
  [G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_a(oa)}, G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_b(ob)},
    G.Gate{B.Under{}, None{}, by_gate()}, G.Gate{B.Sort{}, Some{0n}, by_sorter()}, G.Fixed{},
    G.Track{s5, False{}, Game.North{}, Some{2n}, False{}}, G.Track{s6, False{}, Game.South{}, Some{8n}, False{}}, G.Track{s6, False{}, Game.North{}, f7, al}, G.Sink{1n}]

# a: titanium. m: plastanium it holds.
def oven(+a: Nat, +m: Nat, +p: U32, +turn: Nat) -> G.Cell:
  G.Craft{P.press(), [a, m], p, turn}

# The gates' bits never change: two sides never take the same item.
def cells(+a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat) -> +List<G.Cell>:
  [oven(a0, m0, p0, t0), oven(a1, m1, p1, t1), G.Flips{False{}, False{}, False{}, False{}}, G.Flips{False{}, False{}, False{}, False{}}, G.Still{}, R.belt(0n, r, low5, n5), R.belt(1n, u, low6, n6), G.Belt{G.Empty{}, M.one(), n7}, G.Still{}]

# ---- Gates ----

# What a gate gets goes on to the side it picked.
def hands_on(+p: Nat, +parts0: +List<G.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, +kind: B.Valve, +set: Maybe<&2, Nat>, +near: B.Four, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +turn: Game.Rot, +e: {B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts0, G.cells_of(w), B.pick4(near, dir), G.part_at(parts0, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts0, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts0, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts0, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts0, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{False{}, False{}, False{}, False{}}) == B.Go{turn, None{}} : B.Pick}) ->
    {G.hand(1n+p, parts0, t, me, Some{G.Gate{kind, set, near}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, dir, f, item, w) ==
      G.hand(p, parts0, t, B.pick4(near, turn), G.part_at(parts0, B.pick4(near, turn)), G.cell_at(G.cells_of(w), B.pick4(near, turn)), turn, B.onward(me, kind, f), item, w) : G.Work}:
  %Equal.sym(B.Pick, B.plan(kind, G.straight(kind, set, item), dir, G.accepts(p, parts0, G.cells_of(w), B.pick4(near, dir), G.part_at(parts0, B.pick4(near, dir)), G.cell_at(G.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), G.accepts(p, parts0, G.cells_of(w), B.pick4(near, B.right(dir)), G.part_at(parts0, B.pick4(near, B.right(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), G.accepts(p, parts0, G.cells_of(w), B.pick4(near, B.left(dir)), G.part_at(parts0, B.pick4(near, B.left(dir))), G.cell_at(G.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{False{}, False{}, False{}, False{}}), B.Go{turn, None{}}, e) : {G.hand(p, parts0, t, B.target(near, _), G.part_at(parts0, B.target(near, _)), G.cell_at(G.cells_of(G.flip(me, _, B.Sides{False{}, False{}, False{}, False{}}, w)), B.target(near, _)), B.heading( _, dir), B.onward(me, kind, f), item, G.flip(me, _, B.Sides{False{}, False{}, False{}, False{}}, w)) ==
      G.hand(p, parts0, t, B.pick4(near, turn), G.part_at(parts0, B.pick4(near, turn)), G.cell_at(G.cells_of(w), B.pick4(near, turn)), turn, B.onward(me, kind, f), item, w) : G.Work}
  {==}

# ---- Plastanium onto the belt out ----

# Whether the belt takes one at its start.
def lets_in(r: P.Ride, +c: Bool) -> Bool:
  match r:
    case P.R0{}:
      True{}
    case P.R1{p}:
      c
    case P.R2{p, q}:
      c
    case P.R3{p, q, z}:
      False{}


def belt_asked(c: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +from: B.From, +ec: {U32.is_le(M.gap(), low6) == c : Bool}) -> {G.accepts(1n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{6n}, Some{G.Track{s6, False{}, Game.South{}, Some{8n}, False{}}}, Some{R.belt(1n, u, low6, n6)}, Game.South{}, from, 1n) == lets_in(u, c) : Bool}:
  match c u:
    case True{} P.R0{}:
      {==}
    case True{} P.R1{+x1}:
      %Equal.sym(Bool, U32.is_le(M.gap(), low6), True{}, ec) : {G.taken(G.belt_in(_ && True{}, R.load_of(1n, P.R1{x1}), 1n, 0, low6)) == lets_in(P.R1{x1}, True{}) : Bool}
      {==}
    case True{} P.R2{+x1, +x2}:
      %Equal.sym(Bool, U32.is_le(M.gap(), low6), True{}, ec) : {G.taken(G.belt_in(_ && True{}, R.load_of(1n, P.R2{x1, x2}), 1n, 0, low6)) == lets_in(P.R2{x1, x2}, True{}) : Bool}
      {==}
    case True{} P.R3{+x1, +x2, +x3}:
      %Equal.sym(Bool, U32.is_le(M.gap(), low6), True{}, ec) : {G.taken(G.belt_in(_ && True{}, R.load_of(1n, P.R3{x1, x2, x3}), 1n, 0, low6)) == lets_in(P.R3{x1, x2, x3}, True{}) : Bool}
      {==}
    case False{} P.R0{}:
      {==}
    case False{} P.R1{+x1}:
      %Equal.sym(Bool, U32.is_le(M.gap(), low6), False{}, ec) : {G.taken(G.belt_in(_ && True{}, R.load_of(1n, P.R1{x1}), 1n, 0, low6)) == lets_in(P.R1{x1}, False{}) : Bool}
      {==}
    case False{} P.R2{+x1, +x2}:
      %Equal.sym(Bool, U32.is_le(M.gap(), low6), False{}, ec) : {G.taken(G.belt_in(_ && True{}, R.load_of(1n, P.R2{x1, x2}), 1n, 0, low6)) == lets_in(P.R2{x1, x2}, False{}) : Bool}
      {==}
    case False{} P.R3{+x1, +x2, +x3}:
      %Equal.sym(Bool, U32.is_le(M.gap(), low6), False{}, ec) : {G.taken(G.belt_in(_ && True{}, R.load_of(1n, P.R3{x1, x2, x3}), 1n, 0, low6)) == lets_in(P.R3{x1, x2, x3}, False{}) : Bool}
      {==}

def belt_laid(c: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +from: B.From, +ec: {U32.is_le(M.gap(), low6) == c : Bool}, +in: {lets_in(u, c) == True{} : Bool}) -> {G.hand(1n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{6n}, Some{G.Track{s6, False{}, Game.South{}, Some{8n}, False{}}}, Some{R.belt(1n, u, low6, n6)}, Game.South{}, from, 1n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}) == G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, R.more(u, 0), R.low_of(u, low6), 0n, n7), done, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), sold, False{}, False{}} : G.Work}:
  match c u:
    case True{} P.R0{}:
      {==}
    case True{} P.R1{+x1}:
      %Equal.sym(Bool, U32.is_le(M.gap(), low6), True{}, ec) : {G.stored(G.belt_in(_ && True{}, R.load_of(1n, P.R1{x1}), 1n, 0, low6), False{}, Some{6n}, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, P.R1{x1}, low6, n6, n7), done, rest, sold, False{}, False{}}) == G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, R.more(P.R1{x1}, 0), R.low_of(P.R1{x1}, low6), 0n, n7), done, rest, sold, False{}, False{}} : G.Work}
      {==}
    case True{} P.R2{+x1, +x2}:
      %Equal.sym(Bool, U32.is_le(M.gap(), low6), True{}, ec) : {G.stored(G.belt_in(_ && True{}, R.load_of(1n, P.R2{x1, x2}), 1n, 0, low6), False{}, Some{6n}, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, P.R2{x1, x2}, low6, n6, n7), done, rest, sold, False{}, False{}}) == G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, R.more(P.R2{x1, x2}, 0), R.low_of(P.R2{x1, x2}, low6), 0n, n7), done, rest, sold, False{}, False{}} : G.Work}
      {==}
    case True{} P.R3{+x1, +x2, +x3}:
      Empty.absurd({G.hand(1n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{6n}, Some{G.Track{s6, False{}, Game.South{}, Some{8n}, False{}}}, Some{R.belt(1n, P.R3{x1, x2, x3}, low6, n6)}, Game.South{}, from, 1n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, P.R3{x1, x2, x3}, low6, n6, n7), done, rest, sold, False{}, False{}}) == G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, R.more(P.R3{x1, x2, x3}, 0), R.low_of(P.R3{x1, x2, x3}, low6), 0n, n7), done, rest, sold, False{}, False{}} : G.Work}, A.false_true(in))
    case False{} P.R0{}:
      {==}
    case False{} P.R1{+x1}:
      Empty.absurd({G.hand(1n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{6n}, Some{G.Track{s6, False{}, Game.South{}, Some{8n}, False{}}}, Some{R.belt(1n, P.R1{x1}, low6, n6)}, Game.South{}, from, 1n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, P.R1{x1}, low6, n6, n7), done, rest, sold, False{}, False{}}) == G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, R.more(P.R1{x1}, 0), R.low_of(P.R1{x1}, low6), 0n, n7), done, rest, sold, False{}, False{}} : G.Work}, A.false_true(in))
    case False{} P.R2{+x1, +x2}:
      Empty.absurd({G.hand(1n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{6n}, Some{G.Track{s6, False{}, Game.South{}, Some{8n}, False{}}}, Some{R.belt(1n, P.R2{x1, x2}, low6, n6)}, Game.South{}, from, 1n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, P.R2{x1, x2}, low6, n6, n7), done, rest, sold, False{}, False{}}) == G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, R.more(P.R2{x1, x2}, 0), R.low_of(P.R2{x1, x2}, low6), 0n, n7), done, rest, sold, False{}, False{}} : G.Work}, A.false_true(in))
    case False{} P.R3{+x1, +x2, +x3}:
      Empty.absurd({G.hand(1n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{6n}, Some{G.Track{s6, False{}, Game.South{}, Some{8n}, False{}}}, Some{R.belt(1n, P.R3{x1, x2, x3}, low6, n6)}, Game.South{}, from, 1n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, P.R3{x1, x2, x3}, low6, n6, n7), done, rest, sold, False{}, False{}}) == G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, R.more(P.R3{x1, x2, x3}, 0), R.low_of(P.R3{x1, x2, x3}, low6), 0n, n7), done, rest, sold, False{}, False{}} : G.Work}, A.false_true(in))

# from is a compressor: B.plain(0n) or B.plain(1n).
def who(b: Bool) -> Nat:
  match b:
    case False{}:
      0n
    case True{}:
      1n

def sorter_asked(+b: Bool, c: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +ei: {G.accepts(1n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{6n}, Some{G.Track{s6, False{}, Game.South{}, Some{8n}, False{}}}, Some{R.belt(1n, u, low6, n6)}, Game.South{}, B.onward(Some{3n}, B.Sort{}, B.onward(Some{2n}, B.Under{}, B.plain(who(b)))), 1n) == c : Bool}) -> {G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{3n}, Some{G.Gate{B.Sort{}, Some{0n}, by_sorter()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.onward(Some{2n}, B.Under{}, B.plain(who(b))), 1n) == c : Bool}:
  match c:
    case True{}:
      %Equal.sym(Bool, G.accepts(1n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{6n}, Some{G.Track{s6, False{}, Game.South{}, Some{8n}, False{}}}, Some{R.belt(1n, u, low6, n6)}, Game.South{}, B.onward(Some{3n}, B.Sort{}, B.onward(Some{2n}, B.Under{}, B.plain(who(b)))), 1n), True{}, ei) : {B.going(B.plan(B.Sort{}, False{}, Game.East{}, False{}, _, False{}, B.Sides{False{}, False{}, False{}, False{}})) == True{} : Bool}
      {==}
    case False{}:
      %Equal.sym(Bool, G.accepts(1n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{6n}, Some{G.Track{s6, False{}, Game.South{}, Some{8n}, False{}}}, Some{R.belt(1n, u, low6, n6)}, Game.South{}, B.onward(Some{3n}, B.Sort{}, B.onward(Some{2n}, B.Under{}, B.plain(who(b)))), 1n), False{}, ei) : {B.going(B.plan(B.Sort{}, False{}, Game.East{}, False{}, _, False{}, B.Sides{False{}, False{}, False{}, False{}})) == False{} : Bool}
      {==}

def heads(b: Bool) -> Game.Rot:
  match b:
    case False{}:
      Game.East{}
    case True{}:
      Game.South{}

def gate_asked(b: Bool, c: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +es: {G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{3n}, Some{G.Gate{B.Sort{}, Some{0n}, by_sorter()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.onward(Some{2n}, B.Under{}, B.plain(who(b))), 1n) == c : Bool}) -> {G.accepts(3n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, heads(b), B.plain(who(b)), 1n) == c : Bool}:
  match b c:
    case False{} True{}:
      %Equal.sym(Bool, G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{3n}, Some{G.Gate{B.Sort{}, Some{0n}, by_sorter()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.onward(Some{2n}, B.Under{}, B.plain( 0n)), 1n), True{}, es) : {B.going(B.plan(B.Under{}, False{}, Game.East{}, _, False{}, False{}, B.Sides{False{}, False{}, False{}, False{}})) == True{} : Bool}
      {==}
    case False{} False{}:
      %Equal.sym(Bool, G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{3n}, Some{G.Gate{B.Sort{}, Some{0n}, by_sorter()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.onward(Some{2n}, B.Under{}, B.plain( 0n)), 1n), False{}, es) : {B.going(B.plan(B.Under{}, False{}, Game.East{}, _, False{}, False{}, B.Sides{False{}, False{}, False{}, False{}})) == False{} : Bool}
      {==}
    case True{} True{}:
      %Equal.sym(Bool, G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{3n}, Some{G.Gate{B.Sort{}, Some{0n}, by_sorter()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.onward(Some{2n}, B.Under{}, B.plain( 1n)), 1n), True{}, es) : {B.going(B.plan(B.Under{}, False{}, Game.South{}, False{}, False{}, _, B.Sides{False{}, False{}, False{}, False{}})) == True{} : Bool}
      {==}
    case True{} False{}:
      %Equal.sym(Bool, G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{3n}, Some{G.Gate{B.Sort{}, Some{0n}, by_sorter()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.onward(Some{2n}, B.Under{}, B.plain( 1n)), 1n), False{}, es) : {B.going(B.plan(B.Under{}, False{}, Game.South{}, False{}, False{}, _, B.Sides{False{}, False{}, False{}, False{}})) == False{} : Bool}
      {==}

def asked(+b: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat) -> {G.accepts(3n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, heads(b), B.plain(who(b)), 1n) == lets_in(u, U32.is_le(M.gap(), low6)) : Bool}:
  +c = {U32.is_le(M.gap(), low6) : Bool}
  gate_asked(b, lets_in(u, c), t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sorter_asked(b, lets_in(u, c), t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, belt_asked(c, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, B.onward(Some{3n}, B.Sort{}, B.onward(Some{2n}, B.Under{}, B.plain(who(b)))), {==})))

def sorter_hands(+b: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +in: {lets_in(u, U32.is_le(M.gap(), low6)) == True{} : Bool}) -> {G.hand(2n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{3n}, Some{G.Gate{B.Sort{}, Some{0n}, by_sorter()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.onward(Some{2n}, B.Under{}, B.plain(who(b))), 1n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}) == G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, R.more(u, 0), R.low_of(u, low6), 0n, n7), done, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), sold, False{}, False{}} : G.Work}:
  +f3 = {B.onward(Some{3n}, B.Sort{}, B.onward(Some{2n}, B.Under{}, B.plain(who(b)))) : B.From}
  +ei = {Equal.trans(Bool, G.accepts(1n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{6n}, Some{G.Track{s6, False{}, Game.South{}, Some{8n}, False{}}}, Some{R.belt(1n, u, low6, n6)}, Game.South{}, B.onward(Some{3n}, B.Sort{}, B.onward(Some{2n}, B.Under{}, B.plain(who(b)))), 1n), lets_in(u, U32.is_le(M.gap(), low6)), True{}, belt_asked(U32.is_le(M.gap(), low6), t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, f3, {==}), in) : {G.accepts(1n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{6n}, Some{G.Track{s6, False{}, Game.South{}, Some{8n}, False{}}}, Some{R.belt(1n, u, low6, n6)}, Game.South{}, B.onward(Some{3n}, B.Sort{}, B.onward(Some{2n}, B.Under{}, B.plain(who(b)))), 1n) == True{} : Bool}}
  Equal.trans(G.Work, G.hand(2n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{3n}, Some{G.Gate{B.Sort{}, Some{0n}, by_sorter()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.onward(Some{2n}, B.Under{}, B.plain(who(b))), 1n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}), G.hand(1n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{6n}, Some{G.Track{s6, False{}, Game.South{}, Some{8n}, False{}}}, Some{R.belt(1n, u, low6, n6)}, Game.South{}, f3, 1n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}), G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, R.more(u, 0), R.low_of(u, low6), 0n, n7), done, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), sold, False{}, False{}},
    hands_on(1n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{3n}, B.Sort{}, Some{0n}, by_sorter(), Game.East{}, B.onward(Some{2n}, B.Under{}, B.plain(who(b))), 1n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}, Game.South{},
      (%Equal.sym(Bool, G.accepts(1n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{6n}, Some{G.Track{s6, False{}, Game.South{}, Some{8n}, False{}}}, Some{R.belt(1n, u, low6, n6)}, Game.South{}, B.onward(Some{3n}, B.Sort{}, B.onward(Some{2n}, B.Under{}, B.plain(who(b)))), 1n), True{}, ei) : {B.plan(B.Sort{}, False{}, Game.East{}, False{}, _, False{}, B.Sides{False{}, False{}, False{}, False{}}) == B.Go{Game.South{}, None{}} : B.Pick}
        {==})),
    belt_laid(U32.is_le(M.gap(), low6), t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, rest, done, sold, f3, {==}, in))

def gate_picks(b: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +es: {G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{3n}, Some{G.Gate{B.Sort{}, Some{0n}, by_sorter()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.onward(Some{2n}, B.Under{}, B.plain(who(b))), 1n) == True{} : Bool}) -> {G.hand(3n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, heads(b), B.plain(who(b)), 1n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}) == G.hand(2n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{3n}, Some{G.Gate{B.Sort{}, Some{0n}, by_sorter()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.onward(Some{2n}, B.Under{}, B.plain(who(b))), 1n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}) : G.Work}:
  match b:
    case False{}:
      hands_on(2n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{2n}, B.Under{}, None{}, by_gate(), Game.East{}, B.plain(0n), 1n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}, Game.East{},
        (%Equal.sym(Bool, G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{3n}, Some{G.Gate{B.Sort{}, Some{0n}, by_sorter()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.onward(Some{2n}, B.Under{}, B.plain( 0n)), 1n), True{}, es) : {B.plan(B.Under{}, False{}, Game.East{}, _, False{}, False{}, B.Sides{False{}, False{}, False{}, False{}}) == B.Go{Game.East{}, None{}} : B.Pick}
          {==}))
    case True{}:
      hands_on(2n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{2n}, B.Under{}, None{}, by_gate(), Game.South{}, B.plain(1n), 1n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}, Game.East{},
        (%Equal.sym(Bool, G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{3n}, Some{G.Gate{B.Sort{}, Some{0n}, by_sorter()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.onward(Some{2n}, B.Under{}, B.plain( 1n)), 1n), True{}, es) : {B.plan(B.Under{}, False{}, Game.South{}, False{}, False{}, _, B.Sides{False{}, False{}, False{}, False{}}) == B.Go{Game.East{}, None{}} : B.Pick}
          {==}))

def gate_hands(+b: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +in: {lets_in(u, U32.is_le(M.gap(), low6)) == True{} : Bool}) -> {G.hand(3n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, heads(b), B.plain(who(b)), 1n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}) == G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, R.more(u, 0), R.low_of(u, low6), 0n, n7), done, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), sold, False{}, False{}} : G.Work}:
  +f3 = {B.onward(Some{3n}, B.Sort{}, B.onward(Some{2n}, B.Under{}, B.plain(who(b)))) : B.From}
  +ei = {Equal.trans(Bool, G.accepts(1n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{6n}, Some{G.Track{s6, False{}, Game.South{}, Some{8n}, False{}}}, Some{R.belt(1n, u, low6, n6)}, Game.South{}, B.onward(Some{3n}, B.Sort{}, B.onward(Some{2n}, B.Under{}, B.plain(who(b)))), 1n), lets_in(u, U32.is_le(M.gap(), low6)), True{}, belt_asked(U32.is_le(M.gap(), low6), t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, f3, {==}), in) : {G.accepts(1n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{6n}, Some{G.Track{s6, False{}, Game.South{}, Some{8n}, False{}}}, Some{R.belt(1n, u, low6, n6)}, Game.South{}, B.onward(Some{3n}, B.Sort{}, B.onward(Some{2n}, B.Under{}, B.plain(who(b)))), 1n) == True{} : Bool}}
  Equal.trans(G.Work, G.hand(3n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, heads(b), B.plain(who(b)), 1n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}), G.hand(2n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{3n}, Some{G.Gate{B.Sort{}, Some{0n}, by_sorter()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.onward(Some{2n}, B.Under{}, B.plain(who(b))), 1n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}), G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, R.more(u, 0), R.low_of(u, low6), 0n, n7), done, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), sold, False{}, False{}}, gate_picks(b, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, rest, done, sold, sorter_asked(b, True{}, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, ei)), sorter_hands(b, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, rest, done, sold, in))

# ---- What a compressor hands out ----

def next_turn(o: Fo.Three) -> Nat:
  match o:
    case Fo.H1{Fo.T12{}}:
      2n
    case Fo.H1{Fo.T21{}}:
      3n
    case Fo.H2{Fo.T12{}}:
      1n
    case Fo.H2{Fo.T21{}}:
      1n
    case Fo.H3{Fo.T12{}}:
      3n
    case Fo.H3{Fo.T21{}}:
      2n

def seen(c: Bool, +o: Fo.Three, +dir: Game.Rot) -> Maybe<&2, G.Found>:
  match c:
    case True{}:
      Some{G.Found{A.pred(next_turn(o)), 2n, dir, 1n}}
    case False{}:
      None{}

def sent_if(c: Bool, +o: Fo.Three, +w: G.Work) -> Maybe<&2, G.Sent>:
  match c:
    case True{}:
      Some{G.Sent{next_turn(o), 1n, w}}
    case False{}:
      None{}


def scansA(c: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, turn: Nat, +ec: {G.accepts(3n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n) == c : Bool}) -> {G.scan(ways_a(oa), turn, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(c, oa, Game.East{}) : Maybe<&2, G.Found>}:
  match c oa turn:
    case True{} Fo.H1{Fo.T12{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H1{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 1n, w => None{}), ways_a(Fo.H1{Fo.T12{}}), 0n, parts(t, Fo.H1{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(True{}, Fo.H1{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H1{Fo.T12{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H1{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 1n, w => None{}), ways_a(Fo.H1{Fo.T12{}}), 1n, parts(t, Fo.H1{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(True{}, Fo.H1{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H1{Fo.T12{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H1{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 1n, w => None{}) == seen(True{}, Fo.H1{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H1{Fo.T12{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H1{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 1n, w => None{}) == seen(True{}, Fo.H1{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H1{Fo.T21{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H1{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 2n, w => None{}), ways_a(Fo.H1{Fo.T21{}}), 0n, parts(t, Fo.H1{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(True{}, Fo.H1{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H1{Fo.T21{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H1{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 2n, w => None{}), ways_a(Fo.H1{Fo.T21{}}), 1n, parts(t, Fo.H1{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(True{}, Fo.H1{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H1{Fo.T21{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H1{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 2n, w => None{}), ways_a(Fo.H1{Fo.T21{}}), 2n, parts(t, Fo.H1{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(True{}, Fo.H1{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H1{Fo.T21{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H1{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 2n, w => None{}) == seen(True{}, Fo.H1{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H2{Fo.T12{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H2{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 0n, w => None{}), ways_a(Fo.H2{Fo.T12{}}), 0n, parts(t, Fo.H2{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(True{}, Fo.H2{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H2{Fo.T12{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H2{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 0n, w => None{}) == seen(True{}, Fo.H2{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H2{Fo.T12{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H2{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 0n, w => None{}) == seen(True{}, Fo.H2{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H2{Fo.T12{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H2{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 0n, w => None{}) == seen(True{}, Fo.H2{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H2{Fo.T21{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H2{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 0n, w => None{}), ways_a(Fo.H2{Fo.T21{}}), 0n, parts(t, Fo.H2{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(True{}, Fo.H2{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H2{Fo.T21{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H2{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 0n, w => None{}) == seen(True{}, Fo.H2{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H2{Fo.T21{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H2{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 0n, w => None{}) == seen(True{}, Fo.H2{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H2{Fo.T21{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H2{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 0n, w => None{}) == seen(True{}, Fo.H2{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H3{Fo.T12{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H3{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 2n, w => None{}), ways_a(Fo.H3{Fo.T12{}}), 0n, parts(t, Fo.H3{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(True{}, Fo.H3{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H3{Fo.T12{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H3{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 2n, w => None{}), ways_a(Fo.H3{Fo.T12{}}), 1n, parts(t, Fo.H3{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(True{}, Fo.H3{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H3{Fo.T12{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H3{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 2n, w => None{}), ways_a(Fo.H3{Fo.T12{}}), 2n, parts(t, Fo.H3{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(True{}, Fo.H3{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H3{Fo.T12{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H3{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 2n, w => None{}) == seen(True{}, Fo.H3{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H3{Fo.T21{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H3{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 1n, w => None{}), ways_a(Fo.H3{Fo.T21{}}), 0n, parts(t, Fo.H3{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(True{}, Fo.H3{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H3{Fo.T21{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H3{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 1n, w => None{}), ways_a(Fo.H3{Fo.T21{}}), 1n, parts(t, Fo.H3{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(True{}, Fo.H3{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H3{Fo.T21{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H3{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 1n, w => None{}) == seen(True{}, Fo.H3{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H3{Fo.T21{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H3{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 1n, w => None{}) == seen(True{}, Fo.H3{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H1{Fo.T12{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H1{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 1n, w => None{}), ways_a(Fo.H1{Fo.T12{}}), 0n, parts(t, Fo.H1{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(False{}, Fo.H1{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H1{Fo.T12{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H1{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 1n, w => None{}), ways_a(Fo.H1{Fo.T12{}}), 1n, parts(t, Fo.H1{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(False{}, Fo.H1{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H1{Fo.T12{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H1{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 1n, w => None{}) == seen(False{}, Fo.H1{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H1{Fo.T12{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H1{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 1n, w => None{}) == seen(False{}, Fo.H1{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H1{Fo.T21{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H1{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 2n, w => None{}), ways_a(Fo.H1{Fo.T21{}}), 0n, parts(t, Fo.H1{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(False{}, Fo.H1{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H1{Fo.T21{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H1{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 2n, w => None{}), ways_a(Fo.H1{Fo.T21{}}), 1n, parts(t, Fo.H1{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(False{}, Fo.H1{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H1{Fo.T21{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H1{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 2n, w => None{}), ways_a(Fo.H1{Fo.T21{}}), 2n, parts(t, Fo.H1{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(False{}, Fo.H1{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H1{Fo.T21{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H1{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 2n, w => None{}) == seen(False{}, Fo.H1{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H2{Fo.T12{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H2{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 0n, w => None{}), ways_a(Fo.H2{Fo.T12{}}), 0n, parts(t, Fo.H2{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(False{}, Fo.H2{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H2{Fo.T12{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H2{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 0n, w => None{}) == seen(False{}, Fo.H2{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H2{Fo.T12{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H2{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 0n, w => None{}) == seen(False{}, Fo.H2{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H2{Fo.T12{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H2{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 0n, w => None{}) == seen(False{}, Fo.H2{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H2{Fo.T21{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H2{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 0n, w => None{}), ways_a(Fo.H2{Fo.T21{}}), 0n, parts(t, Fo.H2{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(False{}, Fo.H2{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H2{Fo.T21{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H2{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 0n, w => None{}) == seen(False{}, Fo.H2{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H2{Fo.T21{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H2{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 0n, w => None{}) == seen(False{}, Fo.H2{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H2{Fo.T21{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H2{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 0n, w => None{}) == seen(False{}, Fo.H2{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H3{Fo.T12{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H3{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 2n, w => None{}), ways_a(Fo.H3{Fo.T12{}}), 0n, parts(t, Fo.H3{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(False{}, Fo.H3{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H3{Fo.T12{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H3{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 2n, w => None{}), ways_a(Fo.H3{Fo.T12{}}), 1n, parts(t, Fo.H3{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(False{}, Fo.H3{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H3{Fo.T12{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H3{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 2n, w => None{}), ways_a(Fo.H3{Fo.T12{}}), 2n, parts(t, Fo.H3{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(False{}, Fo.H3{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H3{Fo.T12{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H3{Fo.T12{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 2n, w => None{}) == seen(False{}, Fo.H3{Fo.T12{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H3{Fo.T21{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H3{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 1n, w => None{}), ways_a(Fo.H3{Fo.T21{}}), 0n, parts(t, Fo.H3{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(False{}, Fo.H3{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H3{Fo.T21{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H3{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 1n, w => None{}), ways_a(Fo.H3{Fo.T21{}}), 1n, parts(t, Fo.H3{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})) == seen(False{}, Fo.H3{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H3{Fo.T21{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H3{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 1n, w => None{}) == seen(False{}, Fo.H3{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H3{Fo.T21{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, Fo.H3{Fo.T21{}}, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.East{}, B.plain(0n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.East{}}, 1n, w => None{}) == seen(False{}, Fo.H3{Fo.T21{}}, Game.East{}) : Maybe<&2, G.Found>}
      {==}

def scansB(c: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, turn: Nat, +ec: {G.accepts(3n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n) == c : Bool}) -> {G.scan(ways_b(ob), turn, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(c, ob, Game.South{}) : Maybe<&2, G.Found>}:
  match c ob turn:
    case True{} Fo.H1{Fo.T12{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H1{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 1n, w => None{}), ways_b(Fo.H1{Fo.T12{}}), 0n, parts(t, oa, Fo.H1{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(True{}, Fo.H1{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H1{Fo.T12{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H1{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 1n, w => None{}), ways_b(Fo.H1{Fo.T12{}}), 1n, parts(t, oa, Fo.H1{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(True{}, Fo.H1{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H1{Fo.T12{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H1{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 1n, w => None{}) == seen(True{}, Fo.H1{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H1{Fo.T12{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H1{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 1n, w => None{}) == seen(True{}, Fo.H1{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H1{Fo.T21{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H1{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 2n, w => None{}), ways_b(Fo.H1{Fo.T21{}}), 0n, parts(t, oa, Fo.H1{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(True{}, Fo.H1{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H1{Fo.T21{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H1{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 2n, w => None{}), ways_b(Fo.H1{Fo.T21{}}), 1n, parts(t, oa, Fo.H1{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(True{}, Fo.H1{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H1{Fo.T21{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H1{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 2n, w => None{}), ways_b(Fo.H1{Fo.T21{}}), 2n, parts(t, oa, Fo.H1{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(True{}, Fo.H1{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H1{Fo.T21{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H1{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 2n, w => None{}) == seen(True{}, Fo.H1{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H2{Fo.T12{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H2{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 0n, w => None{}), ways_b(Fo.H2{Fo.T12{}}), 0n, parts(t, oa, Fo.H2{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(True{}, Fo.H2{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H2{Fo.T12{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H2{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 0n, w => None{}) == seen(True{}, Fo.H2{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H2{Fo.T12{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H2{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 0n, w => None{}) == seen(True{}, Fo.H2{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H2{Fo.T12{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H2{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 0n, w => None{}) == seen(True{}, Fo.H2{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H2{Fo.T21{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H2{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 0n, w => None{}), ways_b(Fo.H2{Fo.T21{}}), 0n, parts(t, oa, Fo.H2{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(True{}, Fo.H2{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H2{Fo.T21{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H2{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 0n, w => None{}) == seen(True{}, Fo.H2{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H2{Fo.T21{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H2{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 0n, w => None{}) == seen(True{}, Fo.H2{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H2{Fo.T21{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H2{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 0n, w => None{}) == seen(True{}, Fo.H2{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H3{Fo.T12{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H3{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 2n, w => None{}), ways_b(Fo.H3{Fo.T12{}}), 0n, parts(t, oa, Fo.H3{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(True{}, Fo.H3{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H3{Fo.T12{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H3{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 2n, w => None{}), ways_b(Fo.H3{Fo.T12{}}), 1n, parts(t, oa, Fo.H3{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(True{}, Fo.H3{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H3{Fo.T12{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H3{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 2n, w => None{}), ways_b(Fo.H3{Fo.T12{}}), 2n, parts(t, oa, Fo.H3{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(True{}, Fo.H3{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H3{Fo.T12{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H3{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 2n, w => None{}) == seen(True{}, Fo.H3{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H3{Fo.T21{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H3{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 1n, w => None{}), ways_b(Fo.H3{Fo.T21{}}), 0n, parts(t, oa, Fo.H3{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(True{}, Fo.H3{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H3{Fo.T21{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H3{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 1n, w => None{}), ways_b(Fo.H3{Fo.T21{}}), 1n, parts(t, oa, Fo.H3{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(True{}, Fo.H3{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H3{Fo.T21{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H3{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 1n, w => None{}) == seen(True{}, Fo.H3{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case True{} Fo.H3{Fo.T21{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H3{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), True{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 1n, w => None{}) == seen(True{}, Fo.H3{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H1{Fo.T12{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H1{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 1n, w => None{}), ways_b(Fo.H1{Fo.T12{}}), 0n, parts(t, oa, Fo.H1{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(False{}, Fo.H1{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H1{Fo.T12{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H1{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 1n, w => None{}), ways_b(Fo.H1{Fo.T12{}}), 1n, parts(t, oa, Fo.H1{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(False{}, Fo.H1{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H1{Fo.T12{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H1{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 1n, w => None{}) == seen(False{}, Fo.H1{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H1{Fo.T12{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H1{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 1n, w => None{}) == seen(False{}, Fo.H1{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H1{Fo.T21{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H1{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 2n, w => None{}), ways_b(Fo.H1{Fo.T21{}}), 0n, parts(t, oa, Fo.H1{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(False{}, Fo.H1{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H1{Fo.T21{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H1{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 2n, w => None{}), ways_b(Fo.H1{Fo.T21{}}), 1n, parts(t, oa, Fo.H1{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(False{}, Fo.H1{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H1{Fo.T21{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H1{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 2n, w => None{}), ways_b(Fo.H1{Fo.T21{}}), 2n, parts(t, oa, Fo.H1{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(False{}, Fo.H1{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H1{Fo.T21{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H1{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 2n, w => None{}) == seen(False{}, Fo.H1{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H2{Fo.T12{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H2{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 0n, w => None{}), ways_b(Fo.H2{Fo.T12{}}), 0n, parts(t, oa, Fo.H2{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(False{}, Fo.H2{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H2{Fo.T12{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H2{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 0n, w => None{}) == seen(False{}, Fo.H2{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H2{Fo.T12{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H2{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 0n, w => None{}) == seen(False{}, Fo.H2{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H2{Fo.T12{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H2{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 0n, w => None{}) == seen(False{}, Fo.H2{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H2{Fo.T21{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H2{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 0n, w => None{}), ways_b(Fo.H2{Fo.T21{}}), 0n, parts(t, oa, Fo.H2{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(False{}, Fo.H2{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H2{Fo.T21{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H2{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 0n, w => None{}) == seen(False{}, Fo.H2{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H2{Fo.T21{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H2{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 0n, w => None{}) == seen(False{}, Fo.H2{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H2{Fo.T21{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H2{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 0n, w => None{}) == seen(False{}, Fo.H2{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H3{Fo.T12{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H3{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 2n, w => None{}), ways_b(Fo.H3{Fo.T12{}}), 0n, parts(t, oa, Fo.H3{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(False{}, Fo.H3{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H3{Fo.T12{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H3{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 2n, w => None{}), ways_b(Fo.H3{Fo.T12{}}), 1n, parts(t, oa, Fo.H3{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(False{}, Fo.H3{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H3{Fo.T12{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H3{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 2n, w => None{}), ways_b(Fo.H3{Fo.T12{}}), 2n, parts(t, oa, Fo.H3{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(False{}, Fo.H3{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H3{Fo.T12{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H3{Fo.T12{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 2n, w => None{}) == seen(False{}, Fo.H3{Fo.T12{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H3{Fo.T21{}} 0n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H3{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 1n, w => None{}), ways_b(Fo.H3{Fo.T21{}}), 0n, parts(t, oa, Fo.H3{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(False{}, Fo.H3{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H3{Fo.T21{}} 1n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H3{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.or_early(G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 1n, w => None{}), ways_b(Fo.H3{Fo.T21{}}), 1n, parts(t, oa, Fo.H3{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})) == seen(False{}, Fo.H3{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H3{Fo.T21{}} 2n:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H3{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 1n, w => None{}) == seen(False{}, Fo.H3{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}
    case False{} Fo.H3{Fo.T21{}} 3n++x:
      %Equal.sym(Bool, G.accepts(3n, parts(t, oa, Fo.H3{Fo.T21{}}, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.South{}, B.plain(1n), 1n), False{}, ec) : {G.found(G.first_taken(_, 1n, w => None{}), B.Way{2n, Game.South{}}, 1n, w => None{}) == seen(False{}, Fo.H3{Fo.T21{}}, Game.South{}) : Maybe<&2, G.Found>}
      {==}

def turn_up(o: Fo.Three) -> {1n+A.pred(next_turn(o)) == next_turn(o) : Nat}:
  match o:
    case Fo.H1{Fo.T12{}}:
      {==}
    case Fo.H1{Fo.T21{}}:
      {==}
    case Fo.H2{Fo.T12{}}:
      {==}
    case Fo.H2{Fo.T21{}}:
      {==}
    case Fo.H3{Fo.T12{}}:
      {==}
    case Fo.H3{Fo.T21{}}:
      {==}

def emits(c: Bool, +b: Bool, +o: Fo.Three, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +ec: {lets_in(u, U32.is_le(M.gap(), low6)) == c : Bool}) ->
    {G.emit(seen(c, o, heads(b)), parts(t, oa, ob, s5, s6, f7, al), tk, B.plain(who(b)), G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}) == sent_if(c, o, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, R.more(u, 0), R.low_of(u, low6), 0n, n7), done, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), sold, False{}, False{}}) : Maybe<&2, G.Sent>}:
  match c:
    case True{}:
      %Equal.sym(G.Work, G.hand(3n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, heads(b), B.plain(who(b)), 1n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}), G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, R.more(u, 0), R.low_of(u, low6), 0n, n7), done, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), sold, False{}, False{}}, gate_hands(b, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, rest, done, sold, ec)) : {Some{G.Sent{1n+A.pred(next_turn(o)), 1n, _}} == Some{G.Sent{next_turn(o), 1n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, R.more(u, 0), R.low_of(u, low6), 0n, n7), done, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), sold, False{}, False{}}}} : Maybe<&2, G.Sent>}
      %Equal.sym(Nat, 1n+A.pred(next_turn(o)), next_turn(o), turn_up(o)) : {Some{G.Sent{_, 1n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, R.more(u, 0), R.low_of(u, low6), 0n, n7), done, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), sold, False{}, False{}}}} == Some{G.Sent{next_turn(o), 1n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, R.more(u, 0), R.low_of(u, low6), 0n, n7), done, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), sold, False{}, False{}}}} : Maybe<&2, G.Sent>}
      {==}
    case False{}:
      {==}

# ---- Titanium from the belt in ----

def room(+a: Nat) -> Bool:
  Nat.is_lt(a, 10n)

def a_asked(c: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +ec: {room(a0) == c : Bool}) -> {G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{0n}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_a(oa)}}, Some{oven(a0, m0, p0, t0)}, Game.West{}, B.onward(Some{2n}, B.Under{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}), 0n) == c : Bool}:
  match c:
    case True{}:
      %Equal.sym(Bool, room(a0), True{}, ec) : {G.taken(G.guard(True{} && _, oven(1n+a0, m0, p0, t0))) == True{} : Bool}
      {==}
    case False{}:
      %Equal.sym(Bool, room(a0), False{}, ec) : {G.taken(G.guard(True{} && _, oven(1n+a0, m0, p0, t0))) == False{} : Bool}
      {==}

def b_asked(c: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +ec: {room(a1) == c : Bool}) -> {G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{1n}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_b(ob)}}, Some{oven(a1, m1, p1, t1)}, Game.North{}, B.onward(Some{2n}, B.Under{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}), 0n) == c : Bool}:
  match c:
    case True{}:
      %Equal.sym(Bool, room(a1), True{}, ec) : {G.taken(G.guard(True{} && _, oven(1n+a1, m1, p1, t1))) == True{} : Bool}
      {==}
    case False{}:
      %Equal.sym(Bool, room(a1), False{}, ec) : {G.taken(G.guard(True{} && _, oven(1n+a1, m1, p1, t1))) == False{} : Bool}
      {==}

def gift(ca: Bool, cb: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat) -> Maybe<&2, G.Work>:
  match ca cb:
    case True{} cb:
      Some{G.Work{cells(1n+a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}}
    case False{} True{}:
      Some{G.Work{cells(a0, m0, p0, t0, 1n+a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}}
    case False{} False{}:
      None{}

def picks_a(cb: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +ea: {G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{0n}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_a(oa)}}, Some{oven(a0, m0, p0, t0)}, Game.West{}, B.onward(Some{2n}, B.Under{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}), 0n) == True{} : Bool}) -> {B.plan(B.Under{}, False{}, Game.North{}, cb, False{}, G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{0n}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_a(oa)}}, Some{oven(a0, m0, p0, t0)}, Game.West{}, B.onward(Some{2n}, B.Under{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}), 0n), B.Sides{False{}, False{}, False{}, False{}}) == B.Go{Game.West{}, None{}} : B.Pick}:
  %Equal.sym(Bool, G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{0n}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_a(oa)}}, Some{oven(a0, m0, p0, t0)}, Game.West{}, B.onward(Some{2n}, B.Under{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}), 0n), True{}, ea) : {B.plan(B.Under{}, False{}, Game.North{}, cb, False{}, _, B.Sides{False{}, False{}, False{}, False{}}) == B.Go{Game.West{}, None{}} : B.Pick}
  {==}

def to_a(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +ea: {room(a0) == True{} : Bool}) -> {G.hand(3n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.North{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}, 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}) == G.Work{cells(1n+a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}} : G.Work}:
  Equal.trans(G.Work, G.hand(3n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.North{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}, 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}), G.hand(2n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{0n}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_a(oa)}}, Some{oven(a0, m0, p0, t0)}, Game.West{}, B.onward(Some{2n}, B.Under{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}), 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}), G.Work{cells(1n+a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}},
    hands_on(2n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{2n}, B.Under{}, None{}, by_gate(), Game.North{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}, 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}, Game.West{}, picks_a(G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{1n}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_b(ob)}}, Some{oven(a1, m1, p1, t1)}, Game.North{}, B.onward(Some{2n}, B.Under{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}), 0n), t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, a_asked(True{}, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, ea))),
    (%Equal.sym(Bool, room(a0), True{}, ea) : {G.stored(G.guard(True{} && _, oven(1n+a0, m0, p0, t0)), False{}, Some{0n}, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}) == G.Work{cells(1n+a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}} : G.Work}
      {==}))

def picks_b(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +ea: {G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{0n}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_a(oa)}}, Some{oven(a0, m0, p0, t0)}, Game.West{}, B.onward(Some{2n}, B.Under{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}), 0n) == False{} : Bool}, +eb: {G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{1n}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_b(ob)}}, Some{oven(a1, m1, p1, t1)}, Game.North{}, B.onward(Some{2n}, B.Under{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}), 0n) == True{} : Bool}) -> {B.plan(B.Under{}, False{}, Game.North{}, G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{1n}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_b(ob)}}, Some{oven(a1, m1, p1, t1)}, Game.North{}, B.onward(Some{2n}, B.Under{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}), 0n), False{}, G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{0n}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_a(oa)}}, Some{oven(a0, m0, p0, t0)}, Game.West{}, B.onward(Some{2n}, B.Under{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}), 0n), B.Sides{False{}, False{}, False{}, False{}}) == B.Go{Game.North{}, None{}} : B.Pick}:
  %Equal.sym(Bool, G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{0n}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_a(oa)}}, Some{oven(a0, m0, p0, t0)}, Game.West{}, B.onward(Some{2n}, B.Under{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}), 0n), False{}, ea) : {B.plan(B.Under{}, False{}, Game.North{}, G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{1n}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_b(ob)}}, Some{oven(a1, m1, p1, t1)}, Game.North{}, B.onward(Some{2n}, B.Under{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}), 0n), False{}, _, B.Sides{False{}, False{}, False{}, False{}}) == B.Go{Game.North{}, None{}} : B.Pick}
  %Equal.sym(Bool, G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{1n}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_b(ob)}}, Some{oven(a1, m1, p1, t1)}, Game.North{}, B.onward(Some{2n}, B.Under{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}), 0n), True{}, eb) : {B.plan(B.Under{}, False{}, Game.North{}, _, False{}, False{}, B.Sides{False{}, False{}, False{}, False{}}) == B.Go{Game.North{}, None{}} : B.Pick}
  {==}

def to_b(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +ea: {room(a0) == False{} : Bool}, +eb: {room(a1) == True{} : Bool}) -> {G.hand(3n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.North{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}, 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}) == G.Work{cells(a0, m0, p0, t0, 1n+a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}} : G.Work}:
  Equal.trans(G.Work, G.hand(3n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.North{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}, 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}), G.hand(2n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{1n}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_b(ob)}}, Some{oven(a1, m1, p1, t1)}, Game.North{}, B.onward(Some{2n}, B.Under{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}), 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}), G.Work{cells(a0, m0, p0, t0, 1n+a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}},
    hands_on(2n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{2n}, B.Under{}, None{}, by_gate(), Game.North{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}, 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}, Game.North{}, picks_b(t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, a_asked(False{}, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, ea), b_asked(True{}, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, eb))),
    (%Equal.sym(Bool, room(a1), True{}, eb) : {G.stored(G.guard(True{} && _, oven(1n+a1, m1, p1, t1)), False{}, Some{1n}, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}) == G.Work{cells(a0, m0, p0, t0, 1n+a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}} : G.Work}
      {==}))

# A gets it while it has room, else B, else nobody.
def gives(ca: Bool, cb: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +ea: {room(a0) == ca : Bool}, +eb: {room(a1) == cb : Bool}) -> {G.exits(True{}, parts(t, oa, ob, s5, s6, f7, al), tk, B.Lane{5n, Some{2n}, Game.North{}}, 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}) == gift(ca, cb, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, rest, done, sold) : Maybe<&2, G.Work>}:
  match ca cb:
    case True{} +cb:
      %Equal.sym(B.Pick, B.plan(B.Under{}, False{}, Game.North{}, G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{1n}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_b(ob)}}, Some{oven(a1, m1, p1, t1)}, Game.North{}, B.onward(Some{2n}, B.Under{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}), 0n), False{}, G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{0n}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_a(oa)}}, Some{oven(a0, m0, p0, t0)}, Game.West{}, B.onward(Some{2n}, B.Under{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}), 0n), B.Sides{False{}, False{}, False{}, False{}}), B.Go{Game.West{}, None{}}, picks_a(G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{1n}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_b(ob)}}, Some{oven(a1, m1, p1, t1)}, Game.North{}, B.onward(Some{2n}, B.Under{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}), 0n), t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, a_asked(True{}, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, ea))) : {G.sent(B.going( _), parts(t, oa, ob, s5, s6, f7, al), tk, Some{2n}, Game.North{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}, 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}) == Some{G.Work{cells(1n+a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}} : Maybe<&2, G.Work>}
      %Equal.sym(G.Work, G.hand(3n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.North{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}, 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}), G.Work{cells(1n+a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}, to_a(t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, rest, done, sold, ea)) : {Some{_} == Some{G.Work{cells(1n+a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}} : Maybe<&2, G.Work>}
      {==}
    case False{} True{}:
      %Equal.sym(B.Pick, B.plan(B.Under{}, False{}, Game.North{}, G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{1n}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_b(ob)}}, Some{oven(a1, m1, p1, t1)}, Game.North{}, B.onward(Some{2n}, B.Under{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}), 0n), False{}, G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{0n}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_a(oa)}}, Some{oven(a0, m0, p0, t0)}, Game.West{}, B.onward(Some{2n}, B.Under{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}), 0n), B.Sides{False{}, False{}, False{}, False{}}), B.Go{Game.North{}, None{}}, picks_b(t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, a_asked(False{}, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, ea), b_asked(True{}, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, eb))) : {G.sent(B.going( _), parts(t, oa, ob, s5, s6, f7, al), tk, Some{2n}, Game.North{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}, 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}) == Some{G.Work{cells(a0, m0, p0, t0, 1n+a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}} : Maybe<&2, G.Work>}
      %Equal.sym(G.Work, G.hand(3n, parts(t, oa, ob, s5, s6, f7, al), tk, Some{2n}, Some{G.Gate{B.Under{}, None{}, by_gate()}}, Some{G.Flips{False{}, False{}, False{}, False{}}}, Game.North{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}, 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}), G.Work{cells(a0, m0, p0, t0, 1n+a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}, to_b(t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, rest, done, sold, ea, eb)) : {Some{_} == Some{G.Work{cells(a0, m0, p0, t0, 1n+a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}} : Maybe<&2, G.Work>}
      {==}
    case False{} False{}:
      %Equal.sym(Bool, G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{0n}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_a(oa)}}, Some{oven(a0, m0, p0, t0)}, Game.West{}, B.onward(Some{2n}, B.Under{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}), 0n), False{}, a_asked(False{}, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, ea)) : {G.sent(B.going( B.plan(B.Under{}, False{}, Game.North{}, G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{1n}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_b(ob)}}, Some{oven(a1, m1, p1, t1)}, Game.North{}, B.onward(Some{2n}, B.Under{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}), 0n), False{}, _, B.Sides{False{}, False{}, False{}, False{}})), parts(t, oa, ob, s5, s6, f7, al), tk, Some{2n}, Game.North{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}, 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}) == None{} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, G.accepts(2n, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), Some{1n}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_b(ob)}}, Some{oven(a1, m1, p1, t1)}, Game.North{}, B.onward(Some{2n}, B.Under{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}), 0n), False{}, b_asked(False{}, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, eb)) : {G.sent(B.going( B.plan(B.Under{}, False{}, Game.North{}, _, False{}, False{}, B.Sides{False{}, False{}, False{}, False{}})), parts(t, oa, ob, s5, s6, f7, al), tk, Some{2n}, Game.North{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}, 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}) == None{} : Maybe<&2, G.Work>}
      {==}


# Whoever's turn it is, and whatever the order of its neighbours.
def laysA(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +turn: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat) -> {G.unload(parts(t, oa, ob, s5, s6, f7, al), tk, 0n, ways_a(oa), turn, G.only(1n, None{}), G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}) == sent_if(lets_in(u, U32.is_le(M.gap(), low6)), oa, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, R.more(u, 0), R.low_of(u, low6), 0n, n7), done, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), sold, False{}, False{}}) : Maybe<&2, G.Sent>}:
  %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_a(oa), turn, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(0n), G.only(1n, None{})), seen(lets_in(u, U32.is_le(M.gap(), low6)), oa, Game.East{}), scansA(lets_in(u, U32.is_le(M.gap(), low6)), t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, turn, asked(False{}, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7))) : {G.emit(_, parts(t, oa, ob, s5, s6, f7, al), tk, B.plain(0n), G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}) == sent_if(lets_in(u, U32.is_le(M.gap(), low6)), oa, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, R.more(u, 0), R.low_of(u, low6), 0n, n7), done, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), sold, False{}, False{}}) : Maybe<&2, G.Sent>}
  emits(lets_in(u, U32.is_le(M.gap(), low6)), False{}, oa, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, rest, done, sold, {==})

# Whoever's turn it is, and whatever the order of its neighbours.
def laysB(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +turn: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat) -> {G.unload(parts(t, oa, ob, s5, s6, f7, al), tk, 1n, ways_b(ob), turn, G.only(1n, None{}), G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}) == sent_if(lets_in(u, U32.is_le(M.gap(), low6)), ob, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, R.more(u, 0), R.low_of(u, low6), 0n, n7), done, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), sold, False{}, False{}}) : Maybe<&2, G.Sent>}:
  %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_b(ob), turn, parts(t, oa, ob, s5, s6, f7, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), B.plain(1n), G.only(1n, None{})), seen(lets_in(u, U32.is_le(M.gap(), low6)), ob, Game.South{}), scansB(lets_in(u, U32.is_le(M.gap(), low6)), t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, turn, asked(True{}, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7))) : {G.emit(_, parts(t, oa, ob, s5, s6, f7, al), tk, B.plain(1n), G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}) == sent_if(lets_in(u, U32.is_le(M.gap(), low6)), ob, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, R.more(u, 0), R.low_of(u, low6), 0n, n7), done, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), sold, False{}, False{}}) : Maybe<&2, G.Sent>}
  emits(lets_in(u, U32.is_le(M.gap(), low6)), True{}, ob, t, oa, ob, tk, s5, s6, f7, al, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, rest, done, sold, {==})
