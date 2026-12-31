import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./MultiOne.bend as On
import ./PyraGate.bend as Ga
import ./PyraLine.bend as Li

# The 3x4 for one silicon crucible (tests/fixtures/banks/multi/crucible-k1-3x4.json)
# on the tick model of GenBlocks.bend, in short form, and what its sorters do with
# what comes in. Written by explore/multi/fill.py from explore/multi/src.
#
#     C N S      C  sorter for coal: coal comes in from the north, silicon leaves to the west
#     M M M      S  sorter for sand: sand comes in from the north, pyratite from the east
#                N  node
#
# Blocks: 0 crucible, 1 sorter C, 2 node, 3 sorter S, 4 to 6 the titanium belts
# outside that bring sand, coal and pyratite, 7 the conveyor outside that takes
# silicon, 8 to 10 the belts the supply stands on, 11 the sink.
# Items: 0 sand, 1 coal, 2 silicon, 3 pyratite.

# The crucible: sand, coal, silicon and pyratite in it, the craft's progress, the turn.
type Kt is Data:
  Kt{s: Nat, c: Nat, k: Nat, y: Nat, p: U32, tn: Nat}

def pot(x: Kt) -> G.Cell:
  match x:
    case Kt{s, c, k, y, p, tn}:
      G.Craft{Rs.silicon_crucible(), [s, c, k, y], p, tn}

def bare(z: Nat) -> G.Cell:
  G.Belt{G.Empty{}, M.one(), z}

def cells(m: Kt, S: On.Bt, C: On.Bt, Y: On.Bt, O: On.Bt, z0: Nat, z1: Nat, z3: Nat) -> +List<G.Cell>:
  [pot(m), G.Flips{False{}, False{}, False{}, False{}}, G.Still{}, G.Flips{False{}, False{}, False{}, False{}}, On.belt(0n, S), On.belt(1n, C), On.belt(3n, Y), On.belt(2n, O),
   bare(z0), bare(z1), bare(z3), G.Still{}]

def work(m: Kt, S: On.Bt, C: On.Bt, Y: On.Bt, O: On.Bt, z0: Nat, z1: Nat, z3: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat) -> G.Work:
  G.Work{cells(m, S, C, Y, O, z0, z1, z3), done, todo, sold, False{}, False{}}

def round1() -> B.Four:
  On.four(Some{2n}, Some{5n}, Some{7n}, Some{0n})

def round3() -> B.Four:
  On.four(Some{6n}, Some{4n}, Some{2n}, Some{0n})

# late, gain, full: the timing's craft clock. near: the crucible's neighbours in the order of the luck.
def parts(late: Bool, gain: U32, full: U32, near: +List<B.Way>) -> +List<G.Part>:
  [G.Oven{True{}, late, gain, full, near}, G.Gate{B.Sort{}, Some{1n}, round1()}, G.Fixed{}, G.Gate{B.Sort{}, Some{0n}, round3()},
   G.Track{On.quick(), False{}, Game.South{}, Some{3n}, False{}}, G.Track{On.quick(), False{}, Game.South{}, Some{1n}, False{}}, G.Track{On.quick(), False{}, Game.West{}, Some{3n}, False{}},
   G.Track{On.slow(), False{}, Game.West{}, Some{11n}, False{}},
   G.Track{On.slow(), False{}, Game.South{}, Some{4n}, True{}}, G.Track{On.slow(), False{}, Game.South{}, Some{5n}, True{}}, G.Track{On.slow(), False{}, Game.West{}, Some{6n}, True{}}, G.Sink{2n}]

@def L = +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>
@def LA = late, gain, full, near
@def X = +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +Sb: Li.Pos, +Sl: U32, +Sn: Nat, +Cb: Li.Pos, +Cl: U32, +Cn: Nat, +Yb: Li.Pos, +Yl: U32, +Yn: Nat, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat
@def XA = s, c, k, y, p, tn, Sb, Sl, Sn, Cb, Cl, Cn, Yb, Yl, Yn, O, z0, z1, z3, done, todo, sold
@def REST = On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3
@def W = work(Kt{s, c, k, y, p, tn}, @REST, done, todo, sold)

# ---- What comes in ----

def from(i: Nat) -> B.From:
  B.From{i, True{}, False{}, False{}, False{}, False{}}

def pick(room: Bool) -> B.Pick:
  match room:
    case True{}:
      B.Go{Game.South{}, None{}}
    case False{}:
      B.Stay{}

@each nm,v,belt,gate,set,rnd,dir,item,new,held,plan in sand|s|4|3|0|round3()|South|0|Kt{1n+s, c, k, y, p, tn}|[1n+s, c, k, y]|B.plan(B.Sort{}, True{}, Game.South{}, G.taken(G.guard(_, G.Craft{Rs.silicon_crucible(), [1n+s, c, k, y], p, tn})), Ga.acc(parts(@LA), @W, 3n, B.Sort{}, round3(), from(4n), 0n, Game.West{}), Ga.acc(parts(@LA), @W, 3n, B.Sort{}, round3(), from(4n), 0n, Game.East{}), On.flat()) || coal|c|5|1|1|round1()|South|1|Kt{s, 1n+c, k, y, p, tn}|[s, 1n+c, k, y]|B.plan(B.Sort{}, True{}, Game.South{}, G.taken(G.guard(_, G.Craft{Rs.silicon_crucible(), [s, 1n+c, k, y], p, tn})), Ga.acc(parts(@LA), @W, 1n, B.Sort{}, round1(), from(5n), 1n, Game.West{}), Ga.acc(parts(@LA), @W, 1n, B.Sort{}, round1(), from(5n), 1n, Game.East{}), On.flat()) || pyra|y|6|3|0|round3()|West|3|Kt{s, c, k, 1n+y, p, tn}|[s, c, k, 1n+y]|B.plan(B.Sort{}, False{}, Game.West{}, Ga.acc(parts(@LA), @W, 3n, B.Sort{}, round3(), from(6n), 3n, Game.West{}), Ga.acc(parts(@LA), @W, 3n, B.Sort{}, round3(), from(6n), 3n, Game.North{}), G.taken(G.guard(_, G.Craft{Rs.silicon_crucible(), [s, c, k, 1n+y], p, tn})), On.flat())
def go_{{nm}}(@L, +t: B.Tick, +w: G.Work) -> G.Work:
  Ga.pass(parts(@LA), t, {{gate}}n, B.Sort{}, {{rnd}}, On.flat(), Game.{{dir}}{}, from({{belt}}n), {{item}}n, w, B.Go{Game.South{}, None{}})

def pick_{{nm}}(room: Bool, @X, @L, +e: {Nat.is_lt({{v}}, 30n) == room : Bool}) ->
    {Ga.picked(parts(@LA), @W, {{gate}}n, B.Sort{}, Some{{{set}}n}, {{rnd}}, On.flat(), Game.{{dir}}{}, from({{belt}}n), {{item}}n) == pick(room) : B.Pick}:
  match room:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt({{v}}, 30n), True{}, e) : {{{plan}} == B.Go{Game.South{}, None{}} : B.Pick}
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_lt({{v}}, 30n), False{}, e) : {{{plan}} == B.Stay{} : B.Pick}
      {==}

def in_{{nm}}(room: Bool, @X, @L, +t: B.Tick, +e: {Nat.is_lt({{v}}, 30n) == room : Bool}) ->
    {Li.offer({{item}}n, parts(@LA), t, B.Lane{{{belt}}n, Some{{{gate}}n}, Game.{{dir}}{}}, @W) == On.gave(room, work({{new}}, @REST, done, todo, sold)) : Maybe<&2, G.Work>}:
  match room:
    case True{}:
      %Equal.sym(Maybe<&2, G.Work>, Li.offer({{item}}n, parts(@LA), t, B.Lane{{{belt}}n, Some{{{gate}}n}, Game.{{dir}}{}}, @W), Some{go_{{nm}}(@LA, t, @W)},
        Ga.gate_gives(On.flat(), B.Go{Game.South{}, None{}}, parts(@LA), t, {{gate}}n, B.Sort{}, Some{{{set}}n}, {{rnd}}, Game.{{dir}}{}, from({{belt}}n), {{item}}n, @W, pick_{{nm}}(True{}, @XA, @LA, e), {==}, {==}, {==})) :
        {_ == Some{work({{new}}, @REST, done, todo, sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt({{v}}, 30n), True{}, e) :
        {Some{G.stored(G.guard(_, G.Craft{Rs.silicon_crucible(), {{held}}, p, tn}), False{}, Some{0n}, @W)} == Some{work({{new}}, @REST, done, todo, sold)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      Ga.gate_gives(On.flat(), B.Stay{}, parts(@LA), t, {{gate}}n, B.Sort{}, Some{{{set}}n}, {{rnd}}, Game.{{dir}}{}, from({{belt}}n), {{item}}n, @W, pick_{{nm}}(False{}, @XA, @LA, e), {==}, {==}, {==})

@end
