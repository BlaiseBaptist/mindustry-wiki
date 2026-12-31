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


# ---- What comes in ----

def from(i: Nat) -> B.From:
  B.From{i, True{}, False{}, False{}, False{}, False{}}

def pick(room: Bool) -> B.Pick:
  match room:
    case True{}:
      B.Go{Game.South{}, None{}}
    case False{}:
      B.Stay{}

def go_sand(+late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick, +w: G.Work) -> G.Work:
  Ga.pass(parts(late, gain, full, near), t, 3n, B.Sort{}, round3(), On.flat(), Game.South{}, from(4n), 0n, w, B.Go{Game.South{}, None{}})

def pick_sand(room: Bool, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +Sb: Li.Pos, +Sl: U32, +Sn: Nat, +Cb: Li.Pos, +Cl: U32, +Cn: Nat, +Yb: Li.Pos, +Yl: U32, +Yn: Nat, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +e: {Nat.is_lt(s, 30n) == room : Bool}) ->
    {Ga.picked(parts(late, gain, full, near), work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold), 3n, B.Sort{}, Some{0n}, round3(), On.flat(), Game.South{}, from(4n), 0n) == pick(room) : B.Pick}:
  match room:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(s, 30n), True{}, e) : {B.plan(B.Sort{}, True{}, Game.South{}, G.taken(G.guard(_, G.Craft{Rs.silicon_crucible(), [1n+s, c, k, y], p, tn})), Ga.acc(parts(late, gain, full, near), work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold), 3n, B.Sort{}, round3(), from(4n), 0n, Game.West{}), Ga.acc(parts(late, gain, full, near), work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold), 3n, B.Sort{}, round3(), from(4n), 0n, Game.East{}), On.flat()) == B.Go{Game.South{}, None{}} : B.Pick}
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(s, 30n), False{}, e) : {B.plan(B.Sort{}, True{}, Game.South{}, G.taken(G.guard(_, G.Craft{Rs.silicon_crucible(), [1n+s, c, k, y], p, tn})), Ga.acc(parts(late, gain, full, near), work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold), 3n, B.Sort{}, round3(), from(4n), 0n, Game.West{}), Ga.acc(parts(late, gain, full, near), work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold), 3n, B.Sort{}, round3(), from(4n), 0n, Game.East{}), On.flat()) == B.Stay{} : B.Pick}
      {==}

def in_sand(room: Bool, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +Sb: Li.Pos, +Sl: U32, +Sn: Nat, +Cb: Li.Pos, +Cl: U32, +Cn: Nat, +Yb: Li.Pos, +Yl: U32, +Yn: Nat, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick, +e: {Nat.is_lt(s, 30n) == room : Bool}) ->
    {Li.offer(0n, parts(late, gain, full, near), t, B.Lane{4n, Some{3n}, Game.South{}}, work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold)) == On.gave(room, work(Kt{1n+s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold)) : Maybe<&2, G.Work>}:
  match room:
    case True{}:
      %Equal.sym(Maybe<&2, G.Work>, Li.offer(0n, parts(late, gain, full, near), t, B.Lane{4n, Some{3n}, Game.South{}}, work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold)), Some{go_sand(late, gain, full, near, t, work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold))},
        Ga.gate_gives(On.flat(), B.Go{Game.South{}, None{}}, parts(late, gain, full, near), t, 3n, B.Sort{}, Some{0n}, round3(), Game.South{}, from(4n), 0n, work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold), pick_sand(True{}, s, c, k, y, p, tn, Sb, Sl, Sn, Cb, Cl, Cn, Yb, Yl, Yn, O, z0, z1, z3, done, todo, sold, late, gain, full, near, e), {==}, {==}, {==})) :
        {_ == Some{work(Kt{1n+s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s, 30n), True{}, e) :
        {Some{G.stored(G.guard(_, G.Craft{Rs.silicon_crucible(), [1n+s, c, k, y], p, tn}), False{}, Some{0n}, work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold))} == Some{work(Kt{1n+s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      Ga.gate_gives(On.flat(), B.Stay{}, parts(late, gain, full, near), t, 3n, B.Sort{}, Some{0n}, round3(), Game.South{}, from(4n), 0n, work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold), pick_sand(False{}, s, c, k, y, p, tn, Sb, Sl, Sn, Cb, Cl, Cn, Yb, Yl, Yn, O, z0, z1, z3, done, todo, sold, late, gain, full, near, e), {==}, {==}, {==})

def go_coal(+late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick, +w: G.Work) -> G.Work:
  Ga.pass(parts(late, gain, full, near), t, 1n, B.Sort{}, round1(), On.flat(), Game.South{}, from(5n), 1n, w, B.Go{Game.South{}, None{}})

def pick_coal(room: Bool, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +Sb: Li.Pos, +Sl: U32, +Sn: Nat, +Cb: Li.Pos, +Cl: U32, +Cn: Nat, +Yb: Li.Pos, +Yl: U32, +Yn: Nat, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +e: {Nat.is_lt(c, 30n) == room : Bool}) ->
    {Ga.picked(parts(late, gain, full, near), work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold), 1n, B.Sort{}, Some{1n}, round1(), On.flat(), Game.South{}, from(5n), 1n) == pick(room) : B.Pick}:
  match room:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(c, 30n), True{}, e) : {B.plan(B.Sort{}, True{}, Game.South{}, G.taken(G.guard(_, G.Craft{Rs.silicon_crucible(), [s, 1n+c, k, y], p, tn})), Ga.acc(parts(late, gain, full, near), work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold), 1n, B.Sort{}, round1(), from(5n), 1n, Game.West{}), Ga.acc(parts(late, gain, full, near), work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold), 1n, B.Sort{}, round1(), from(5n), 1n, Game.East{}), On.flat()) == B.Go{Game.South{}, None{}} : B.Pick}
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(c, 30n), False{}, e) : {B.plan(B.Sort{}, True{}, Game.South{}, G.taken(G.guard(_, G.Craft{Rs.silicon_crucible(), [s, 1n+c, k, y], p, tn})), Ga.acc(parts(late, gain, full, near), work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold), 1n, B.Sort{}, round1(), from(5n), 1n, Game.West{}), Ga.acc(parts(late, gain, full, near), work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold), 1n, B.Sort{}, round1(), from(5n), 1n, Game.East{}), On.flat()) == B.Stay{} : B.Pick}
      {==}

def in_coal(room: Bool, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +Sb: Li.Pos, +Sl: U32, +Sn: Nat, +Cb: Li.Pos, +Cl: U32, +Cn: Nat, +Yb: Li.Pos, +Yl: U32, +Yn: Nat, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick, +e: {Nat.is_lt(c, 30n) == room : Bool}) ->
    {Li.offer(1n, parts(late, gain, full, near), t, B.Lane{5n, Some{1n}, Game.South{}}, work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold)) == On.gave(room, work(Kt{s, 1n+c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold)) : Maybe<&2, G.Work>}:
  match room:
    case True{}:
      %Equal.sym(Maybe<&2, G.Work>, Li.offer(1n, parts(late, gain, full, near), t, B.Lane{5n, Some{1n}, Game.South{}}, work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold)), Some{go_coal(late, gain, full, near, t, work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold))},
        Ga.gate_gives(On.flat(), B.Go{Game.South{}, None{}}, parts(late, gain, full, near), t, 1n, B.Sort{}, Some{1n}, round1(), Game.South{}, from(5n), 1n, work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold), pick_coal(True{}, s, c, k, y, p, tn, Sb, Sl, Sn, Cb, Cl, Cn, Yb, Yl, Yn, O, z0, z1, z3, done, todo, sold, late, gain, full, near, e), {==}, {==}, {==})) :
        {_ == Some{work(Kt{s, 1n+c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(c, 30n), True{}, e) :
        {Some{G.stored(G.guard(_, G.Craft{Rs.silicon_crucible(), [s, 1n+c, k, y], p, tn}), False{}, Some{0n}, work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold))} == Some{work(Kt{s, 1n+c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      Ga.gate_gives(On.flat(), B.Stay{}, parts(late, gain, full, near), t, 1n, B.Sort{}, Some{1n}, round1(), Game.South{}, from(5n), 1n, work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold), pick_coal(False{}, s, c, k, y, p, tn, Sb, Sl, Sn, Cb, Cl, Cn, Yb, Yl, Yn, O, z0, z1, z3, done, todo, sold, late, gain, full, near, e), {==}, {==}, {==})

def go_pyra(+late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick, +w: G.Work) -> G.Work:
  Ga.pass(parts(late, gain, full, near), t, 3n, B.Sort{}, round3(), On.flat(), Game.West{}, from(6n), 3n, w, B.Go{Game.South{}, None{}})

def pick_pyra(room: Bool, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +Sb: Li.Pos, +Sl: U32, +Sn: Nat, +Cb: Li.Pos, +Cl: U32, +Cn: Nat, +Yb: Li.Pos, +Yl: U32, +Yn: Nat, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +e: {Nat.is_lt(y, 30n) == room : Bool}) ->
    {Ga.picked(parts(late, gain, full, near), work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold), 3n, B.Sort{}, Some{0n}, round3(), On.flat(), Game.West{}, from(6n), 3n) == pick(room) : B.Pick}:
  match room:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(y, 30n), True{}, e) : {B.plan(B.Sort{}, False{}, Game.West{}, Ga.acc(parts(late, gain, full, near), work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold), 3n, B.Sort{}, round3(), from(6n), 3n, Game.West{}), Ga.acc(parts(late, gain, full, near), work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold), 3n, B.Sort{}, round3(), from(6n), 3n, Game.North{}), G.taken(G.guard(_, G.Craft{Rs.silicon_crucible(), [s, c, k, 1n+y], p, tn})), On.flat()) == B.Go{Game.South{}, None{}} : B.Pick}
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(y, 30n), False{}, e) : {B.plan(B.Sort{}, False{}, Game.West{}, Ga.acc(parts(late, gain, full, near), work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold), 3n, B.Sort{}, round3(), from(6n), 3n, Game.West{}), Ga.acc(parts(late, gain, full, near), work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold), 3n, B.Sort{}, round3(), from(6n), 3n, Game.North{}), G.taken(G.guard(_, G.Craft{Rs.silicon_crucible(), [s, c, k, 1n+y], p, tn})), On.flat()) == B.Stay{} : B.Pick}
      {==}

def in_pyra(room: Bool, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, +Sb: Li.Pos, +Sl: U32, +Sn: Nat, +Cb: Li.Pos, +Cl: U32, +Cn: Nat, +Yb: Li.Pos, +Yl: U32, +Yn: Nat, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick, +e: {Nat.is_lt(y, 30n) == room : Bool}) ->
    {Li.offer(3n, parts(late, gain, full, near), t, B.Lane{6n, Some{3n}, Game.West{}}, work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold)) == On.gave(room, work(Kt{s, c, k, 1n+y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold)) : Maybe<&2, G.Work>}:
  match room:
    case True{}:
      %Equal.sym(Maybe<&2, G.Work>, Li.offer(3n, parts(late, gain, full, near), t, B.Lane{6n, Some{3n}, Game.West{}}, work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold)), Some{go_pyra(late, gain, full, near, t, work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold))},
        Ga.gate_gives(On.flat(), B.Go{Game.South{}, None{}}, parts(late, gain, full, near), t, 3n, B.Sort{}, Some{0n}, round3(), Game.West{}, from(6n), 3n, work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold), pick_pyra(True{}, s, c, k, y, p, tn, Sb, Sl, Sn, Cb, Cl, Cn, Yb, Yl, Yn, O, z0, z1, z3, done, todo, sold, late, gain, full, near, e), {==}, {==}, {==})) :
        {_ == Some{work(Kt{s, c, k, 1n+y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(y, 30n), True{}, e) :
        {Some{G.stored(G.guard(_, G.Craft{Rs.silicon_crucible(), [s, c, k, 1n+y], p, tn}), False{}, Some{0n}, work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold))} == Some{work(Kt{s, c, k, 1n+y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      Ga.gate_gives(On.flat(), B.Stay{}, parts(late, gain, full, near), t, 3n, B.Sort{}, Some{0n}, round3(), Game.West{}, from(6n), 3n, work(Kt{s, c, k, y, p, tn}, On.Bt{Sb, Sl, Sn}, On.Bt{Cb, Cl, Cn}, On.Bt{Yb, Yl, Yn}, O, z0, z1, z3, done, todo, sold), pick_pyra(False{}, s, c, k, y, p, tn, Sb, Sl, Sn, Cb, Cl, Cn, Yb, Yl, Yn, O, z0, z1, z3, done, todo, sold, late, gain, full, near, e), {==}, {==}, {==})

