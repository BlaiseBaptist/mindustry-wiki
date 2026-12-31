import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Behind.bend as Be
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./PhaseEnd.bend as En
import ./PhaseLink.bend as Li
import ./Rate.bend as R
import ./Table.bend as Tb
import ./Timing.bend as T

# The 24-tile print with four smelters: what it compiles to for every neighbour
# order, timing and supply, its state as a record, and where its items can go.
#
#     N C C E E .     smelters: 0 = A, 1 = C, 2 = D, 3 = E (2x2 each)
#     < C C E E >     8, 9: the titanium belts < and >, one for A and C, one for D and E
#     A A 1 2 D D     6, 7: the underflow gates 1 and 2
#     A A P Q D D     4, 5: the ends of two phase conveyors; P gets coal, Q sand
#         X Y         11, 12: the phase conveyors outside that send to P and Q
#                     13, 14: the empty belts behind them; 15, 16: sinks

# ---- What it compiles to ----

def base_a() -> +List<B.Way>:
  [B.Way{1n, Game.North{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.East{}}, B.Way{8n, Game.North{}}]

def base_c() -> +List<B.Way>:
  [B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.South{}}, B.Way{8n, Game.West{}}, B.Way{10n, Game.West{}}]

def base_d() -> +List<B.Way>:
  [B.Way{3n, Game.North{}}, B.Way{5n, Game.West{}}, B.Way{7n, Game.West{}}, B.Way{9n, Game.North{}}]

def base_e() -> +List<B.Way>:
  [B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{7n, Game.South{}}, B.Way{9n, Game.East{}}]

def base_p() -> +List<B.Way>:
  [B.Way{0n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{6n, Game.North{}}]

def base_q() -> +List<B.Way>:
  [B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.North{}}]

def base_x() -> +List<B.Way>:
  [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}]

def base_y() -> +List<B.Way>:
  [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}]

# The neighbours of block k, in the order that luck gives.
def near(l: B.Luck, +k: Nat, +ws: +List<B.Way>) -> +List<B.Way>:
  B.permute(B.row_at(B.orders_of(l), k), ws)

def oven(+t: M.Timing, +near: +List<B.Way>) -> B.Part:
  B.Oven{True{}, Cr.gain(t), Cr.full(t), near}

def end(+near: +List<B.Way>) -> B.Part:
  B.Span{True{}, False{}, None{}, En.open3(), near}

def link(+to: Nat, +near: +List<B.Way>) -> B.Part:
  B.Span{True{}, True{}, Some{B.Way{to, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, near}

def gate(+e: Nat, +n: Nat, +w: Nat, +s: Nat) -> B.Part:
  B.Gate{B.Under{}, None{}, B.Four{Some{e}, Some{n}, Some{w}, Some{s}}}

def belt(+speed: U32, +rot: Game.Rot, +to: Nat) -> B.Part:
  B.Track{speed, False{}, rot, Some{to}, False{}}

def fast() -> U32:
  43003360

def slow() -> U32:
  18790482

def parts(+t: M.Timing, +l: B.Luck) -> +List<B.Part>:
  [oven(t, near(l, 0n, base_a())), oven(t, near(l, 1n, base_c())), oven(t, near(l, 2n, base_d())), oven(t, near(l, 3n, base_e())),
   end(near(l, 4n, base_p())), end(near(l, 5n, base_q())), gate(7n, 1n, 0n, 4n), gate(2n, 3n, 6n, 5n),
   belt(fast(), Game.West{}, 15n), belt(fast(), Game.East{}, 16n), B.Fixed{},
   link(4n, near(l, 11n, base_x())), link(5n, near(l, 12n, base_y())), belt(slow(), Game.North{}, 11n), belt(slow(), Game.North{}, 12n), B.Sink{}, B.Sink{}]

def plant_of(+ps: +List<B.Part>, +coal: R.Rate, +sand: R.Rate) -> B.Plant:
  Be.fed_plant(ps, Some{11n}, Game.North{}, 13n, coal, Some{12n}, Game.North{}, 14n, sand)

def plant(+t: M.Timing, +l: B.Luck, +coal: R.Rate, +sand: R.Rate) -> B.Plant:
  plant_of(parts(t, l), coal, sand)

def new_smelt() -> B.Cell:
  B.Smelt{0n, 0n, 0n, 0, 0n}

def new_flips() -> B.Cell:
  B.Flips{False{}, False{}, False{}, False{}}

def new_belt() -> B.Cell:
  B.Belt{M.Empty{}, M.one(), 0n}

def new_span() -> B.Cell:
  B.Stock{0n, 0n, 0n, M.Sand{}, 0n, Nil{}, 0n, False{}}

def new_state() -> B.State:
  B.State{[new_smelt(), new_smelt(), new_smelt(), new_smelt(), new_span(), new_span(), new_flips(), new_flips(), new_belt(), new_belt(), B.Still{},
     new_span(), new_span(), new_belt(), new_belt(), B.Still{}, B.Still{}],
    [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 11n, 12n, 13n, 14n, 15n, 16n], [0n, 0n], 0n, False{}, False{}}

# The site: the print, 4 up and 4 right of the layout's origin, and what stands outside.
def site() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 5n, 6n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 8n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 7n, 6n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Phase{}, 6n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 7n, 4n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Underflow{}, 6n, 5n, Game.East{}, None{}, None{}, []}, B.Tile{B.Underflow{}, 7n, 5n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Titanium{}, 4n, 6n, Game.West{}, None{}, None{}, []}, B.Tile{B.Titanium{}, 9n, 6n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Node{}, 4n, 7n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{8n, 4n}, Game.Link{7n, 6n}]},
   B.Tile{B.Phase{}, 6n, 2n, Game.North{}, None{}, Some{Game.Link{6n, 4n}}, []}, B.Tile{B.Phase{}, 7n, 2n, Game.North{}, None{}, Some{Game.Link{7n, 4n}}, []},
   B.Tile{B.Conveyor{}, 6n, 1n, Game.North{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 7n, 1n, Game.North{}, None{}, None{}, []},
   B.Tile{B.Void{}, 3n, 6n, Game.West{}, None{}, None{}, []}, B.Tile{B.Void{}, 10n, 6n, Game.East{}, None{}, None{}, []}]

def road(+s: U32, +d: Game.Rot, +x: B.Four) -> B.Part:
  B.track(s, False{}, d, B.pick4(x, d), site())

# ---- The state in the proof ----

# A smelter. left: the full steps before the last of its craft. seen: visited in
# this tick, did: 1 if it worked then, from: its progress at the start of the tick.
type Pot is Data:
  Pot{coal: Nat, sand: Nat, made: Nat, prog: U32, turn: Nat, left: Nat, seen: Bool, did: Nat, from: U32}

def p_coal(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did, from}:
      coal

def p_sand(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did, from}:
      sand

def p_made(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did, from}:
      made

def p_prog(x: Pot) -> U32:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did, from}:
      prog

def p_turn(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did, from}:
      turn

def p_left(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did, from}:
      left

def p_seen(x: Pot) -> Bool:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did, from}:
      seen

def p_did(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did, from}:
      did

def p_from(x: Pot) -> U32:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did, from}:
      from

# An end or a link with n of its ore. seen: visited in this tick.
type Tank is Data:
  Tank{n: Nat, take: M.Item, turn: Nat, seen: Bool}

def k_n(x: Tank) -> Nat:
  match x:
    case Tank{n, take, turn, seen}:
      n

def k_take(x: Tank) -> M.Item:
  match x:
    case Tank{n, take, turn, seen}:
      take

def k_turn(x: Tank) -> Nat:
  match x:
    case Tank{n, take, turn, seen}:
      turn

def k_seen(x: Tank) -> Bool:
  match x:
    case Tank{n, take, turn, seen}:
      seen

# A belt and the deadlines of its items.
type Strip is Data:
  Strip{load: M.Load, low: U32, nap: Nat, due: Dr.Due}

def s_load(x: Strip) -> M.Load:
  match x:
    case Strip{load, low, nap, due}:
      load

def s_low(x: Strip) -> U32:
  match x:
    case Strip{load, low, nap, due}:
      low

def s_nap(x: Strip) -> Nat:
  match x:
    case Strip{load, low, nap, due}:
      nap

def s_due(x: Strip) -> Dr.Due:
  match x:
    case Strip{load, low, nap, due}:
      due

# The print in a tick. p, q: the ends of coal and sand; x, y: the links. h1, h2: belts
# 8 and 9. n3, n4: the naps of 13 and 14.
type Z is Data:
  Z{a: Pot, c: Pot, d: Pot, e: Pot, p: Tank, q: Tank, x: Tank, y: Tank, f1: B.Sides, f2: B.Sides, h1: Strip, h2: Strip, n3: Nat, n4: Nat, done: +List<Nat>, sold: Nat}

def z_a(x: Z) -> Pot:
  match x:
    case Z{a, c, d, e, p, q, x, y, f1, f2, h1, h2, n3, n4, done, sold}:
      a

def z_c(x: Z) -> Pot:
  match x:
    case Z{a, c, d, e, p, q, x, y, f1, f2, h1, h2, n3, n4, done, sold}:
      c

def z_d(x: Z) -> Pot:
  match x:
    case Z{a, c, d, e, p, q, x, y, f1, f2, h1, h2, n3, n4, done, sold}:
      d

def z_e(x: Z) -> Pot:
  match x:
    case Z{a, c, d, e, p, q, x, y, f1, f2, h1, h2, n3, n4, done, sold}:
      e

def z_p(x: Z) -> Tank:
  match x:
    case Z{a, c, d, e, p, q, x, y, f1, f2, h1, h2, n3, n4, done, sold}:
      p

def z_q(x: Z) -> Tank:
  match x:
    case Z{a, c, d, e, p, q, x, y, f1, f2, h1, h2, n3, n4, done, sold}:
      q

def z_x(x: Z) -> Tank:
  match x:
    case Z{a, c, d, e, p, q, x, y, f1, f2, h1, h2, n3, n4, done, sold}:
      x

def z_y(x: Z) -> Tank:
  match x:
    case Z{a, c, d, e, p, q, x, y, f1, f2, h1, h2, n3, n4, done, sold}:
      y

def z_f1(x: Z) -> B.Sides:
  match x:
    case Z{a, c, d, e, p, q, x, y, f1, f2, h1, h2, n3, n4, done, sold}:
      f1

def z_f2(x: Z) -> B.Sides:
  match x:
    case Z{a, c, d, e, p, q, x, y, f1, f2, h1, h2, n3, n4, done, sold}:
      f2

def z_h1(x: Z) -> Strip:
  match x:
    case Z{a, c, d, e, p, q, x, y, f1, f2, h1, h2, n3, n4, done, sold}:
      h1

def z_h2(x: Z) -> Strip:
  match x:
    case Z{a, c, d, e, p, q, x, y, f1, f2, h1, h2, n3, n4, done, sold}:
      h2

def z_n3(x: Z) -> Nat:
  match x:
    case Z{a, c, d, e, p, q, x, y, f1, f2, h1, h2, n3, n4, done, sold}:
      n3

def z_n4(x: Z) -> Nat:
  match x:
    case Z{a, c, d, e, p, q, x, y, f1, f2, h1, h2, n3, n4, done, sold}:
      n4

def z_done(x: Z) -> +List<Nat>:
  match x:
    case Z{a, c, d, e, p, q, x, y, f1, f2, h1, h2, n3, n4, done, sold}:
      done

def z_sold(x: Z) -> Nat:
  match x:
    case Z{a, c, d, e, p, q, x, y, f1, f2, h1, h2, n3, n4, done, sold}:
      sold

# The links' two-tick beat: before the first tick, on a tick they wait, on one they send.
type Beat is Data:
  Cold{}
  Rest{}
  Go{}

def after(b: Beat) -> Beat:
  match b:
    case Cold{}:
      Rest{}
    case Rest{}:
      Go{}
    case Go{}:
      Rest{}

def count_of(b: Beat) -> Nat:
  match b:
    case Cold{}:
      0n
    case Rest{}:
      0n
    case Go{}:
      1n

def had_of(b: Beat) -> Bool:
  match b:
    case Cold{}:
      False{}
    case Rest{}:
      True{}
    case Go{}:
      True{}

def now_of(seen: Bool, b: Beat) -> Beat:
  match seen:
    case False{}:
      b
    case True{}:
      after(b)

def smelt(+p: Pot) -> B.Cell:
  B.Smelt{p_coal(p), p_sand(p), p_made(p), p_prog(p), p_turn(p)}

def end_cell(+o: En.Ore, +k: Tank) -> B.Cell:
  En.stock(o, k_n(k), k_take(k), k_turn(k), 0n, False{})

def link_at(+o: En.Ore, +b: Beat, +k: Tank) -> B.Cell:
  En.stock(o, k_n(k), k_take(k), k_turn(k), count_of(b), had_of(b))

def link_cell(+o: En.Ore, +b: Beat, +k: Tank) -> B.Cell:
  link_at(o, now_of(k_seen(k), b), k)

def flips(+f: B.Sides) -> B.Cell:
  B.Flips{B.bit(f, Game.East{}), B.bit(f, Game.North{}), B.bit(f, Game.West{}), B.bit(f, Game.South{})}

def belt_of(+s: Strip) -> B.Cell:
  B.Belt{s_load(s), s_low(s), s_nap(s)}

def bare(+n: Nat) -> B.Cell:
  B.Belt{M.Empty{}, M.one(), n}

def board(+b: Beat, +z: Z, +g1: B.Cell, +g2: B.Cell) -> +List<B.Cell>:
  [smelt(z_a(z)), smelt(z_c(z)), smelt(z_d(z)), smelt(z_e(z)), end_cell(En.Coal{}, z_p(z)), end_cell(En.Sand{}, z_q(z)), g1, g2, belt_of(z_h1(z)), belt_of(z_h2(z)),
   B.Still{}, link_cell(En.Coal{}, b, z_x(z)), link_cell(En.Sand{}, b, z_y(z)), bare(z_n3(z)), bare(z_n4(z)), B.Still{}, B.Still{}]

def cells(+b: Beat, +z: Z) -> +List<B.Cell>:
  board(b, z, flips(z_f1(z)), flips(z_f2(z)))

def work_at(+b: Beat, +z: Z, +todo: +List<Nat>) -> B.Work:
  B.Work{cells(b, z), z_done(z), todo, z_sold(z), False{}, False{}}

# ---- The parts of the state by name ----

type Who is Data:
  A{}
  C{}
  D{}
  E{}

# The two halves, each with a belt.
type Half is Data:
  West{}
  East{}

def who_at(w: Who) -> Nat:
  match w:
    case A{}:
      0n
    case C{}:
      1n
    case D{}:
      2n
    case E{}:
      3n

def half_of(w: Who) -> Half:
  match w:
    case A{}:
      West{}
    case C{}:
      West{}
    case D{}:
      East{}
    case E{}:
      East{}

# A and D stand beside their belt, C and E behind it.
def side_of(w: Who) -> Bool:
  match w:
    case A{}:
      True{}
    case C{}:
      False{}
    case D{}:
      True{}
    case E{}:
      False{}

def half_at(h: Half) -> Nat:
  match h:
    case West{}:
      8n
    case East{}:
      9n

def end_at(o: En.Ore) -> Nat:
  match o:
    case En.Coal{}:
      4n
    case En.Sand{}:
      5n

def link_no(o: En.Ore) -> Nat:
  match o:
    case En.Coal{}:
      11n
    case En.Sand{}:
      12n

def base_of(w: Who) -> +List<B.Way>:
  match w:
    case A{}:
      base_a()
    case C{}:
      base_c()
    case D{}:
      base_d()
    case E{}:
      base_e()

def end_base(o: En.Ore) -> +List<B.Way>:
  match o:
    case En.Coal{}:
      base_p()
    case En.Sand{}:
      base_q()

def pot(w: Who, +z: Z) -> Pot:
  match w:
    case A{}:
      z_a(z)
    case C{}:
      z_c(z)
    case D{}:
      z_d(z)
    case E{}:
      z_e(z)

def set_pot(w: Who, +p: Pot, +z: Z) -> Z:
  match w:
    case A{}:
      Z{p, z_c(z), z_d(z), z_e(z), z_p(z), z_q(z), z_x(z), z_y(z), z_f1(z), z_f2(z), z_h1(z), z_h2(z), z_n3(z), z_n4(z), z_done(z), z_sold(z)}
    case C{}:
      Z{z_a(z), p, z_d(z), z_e(z), z_p(z), z_q(z), z_x(z), z_y(z), z_f1(z), z_f2(z), z_h1(z), z_h2(z), z_n3(z), z_n4(z), z_done(z), z_sold(z)}
    case D{}:
      Z{z_a(z), z_c(z), p, z_e(z), z_p(z), z_q(z), z_x(z), z_y(z), z_f1(z), z_f2(z), z_h1(z), z_h2(z), z_n3(z), z_n4(z), z_done(z), z_sold(z)}
    case E{}:
      Z{z_a(z), z_c(z), z_d(z), p, z_p(z), z_q(z), z_x(z), z_y(z), z_f1(z), z_f2(z), z_h1(z), z_h2(z), z_n3(z), z_n4(z), z_done(z), z_sold(z)}

def tail(o: En.Ore, +z: Z) -> Tank:
  match o:
    case En.Coal{}:
      z_p(z)
    case En.Sand{}:
      z_q(z)

def set_tail(o: En.Ore, +k: Tank, +z: Z) -> Z:
  match o:
    case En.Coal{}:
      Z{z_a(z), z_c(z), z_d(z), z_e(z), k, z_q(z), z_x(z), z_y(z), z_f1(z), z_f2(z), z_h1(z), z_h2(z), z_n3(z), z_n4(z), z_done(z), z_sold(z)}
    case En.Sand{}:
      Z{z_a(z), z_c(z), z_d(z), z_e(z), z_p(z), k, z_x(z), z_y(z), z_f1(z), z_f2(z), z_h1(z), z_h2(z), z_n3(z), z_n4(z), z_done(z), z_sold(z)}

def head(o: En.Ore, +z: Z) -> Tank:
  match o:
    case En.Coal{}:
      z_x(z)
    case En.Sand{}:
      z_y(z)

def set_head(o: En.Ore, +k: Tank, +z: Z) -> Z:
  match o:
    case En.Coal{}:
      Z{z_a(z), z_c(z), z_d(z), z_e(z), z_p(z), z_q(z), k, z_y(z), z_f1(z), z_f2(z), z_h1(z), z_h2(z), z_n3(z), z_n4(z), z_done(z), z_sold(z)}
    case En.Sand{}:
      Z{z_a(z), z_c(z), z_d(z), z_e(z), z_p(z), z_q(z), z_x(z), k, z_f1(z), z_f2(z), z_h1(z), z_h2(z), z_n3(z), z_n4(z), z_done(z), z_sold(z)}

def lane(h: Half, +z: Z) -> Strip:
  match h:
    case West{}:
      z_h1(z)
    case East{}:
      z_h2(z)

def set_lane(h: Half, +s: Strip, +z: Z) -> Z:
  match h:
    case West{}:
      Z{z_a(z), z_c(z), z_d(z), z_e(z), z_p(z), z_q(z), z_x(z), z_y(z), z_f1(z), z_f2(z), s, z_h2(z), z_n3(z), z_n4(z), z_done(z), z_sold(z)}
    case East{}:
      Z{z_a(z), z_c(z), z_d(z), z_e(z), z_p(z), z_q(z), z_x(z), z_y(z), z_f1(z), z_f2(z), z_h1(z), s, z_n3(z), z_n4(z), z_done(z), z_sold(z)}

def with_flips(+g1: B.Sides, +g2: B.Sides, +z: Z) -> Z:
  Z{z_a(z), z_c(z), z_d(z), z_e(z), z_p(z), z_q(z), z_x(z), z_y(z), g1, g2, z_h1(z), z_h2(z), z_n3(z), z_n4(z), z_done(z), z_sold(z)}

def with_done(+done: +List<Nat>, +z: Z) -> Z:
  Z{z_a(z), z_c(z), z_d(z), z_e(z), z_p(z), z_q(z), z_x(z), z_y(z), z_f1(z), z_f2(z), z_h1(z), z_h2(z), z_n3(z), z_n4(z), done, z_sold(z)}

def with_sold(+n: Nat, +z: Z) -> Z:
  Z{z_a(z), z_c(z), z_d(z), z_e(z), z_p(z), z_q(z), z_x(z), z_y(z), z_f1(z), z_f2(z), z_h1(z), z_h2(z), z_n3(z), z_n4(z), z_done(z), n}

# ---- Flip bits ----

def first(ds: +List<B.Cell>, c: B.Cell) -> B.Cell:
  match ds:
    case Nil{}:
      c
    case Con{d, r}:
      d

def rest(ds: +List<B.Cell>) -> +List<B.Cell>:
  match ds:
    case Nil{}:
      Nil{}
    case Con{d, r}:
      r

def is_gate(p: B.Part) -> Bool:
  match p:
    case B.Gate{k, s, n}:
      True{}
    case o:
      False{}

def choose(gate: Bool, c: B.Cell, d: B.Cell) -> B.Cell:
  match gate:
    case True{}:
      d
    case False{}:
      c

# cs, with the gates' cells from ds.
def merge(ps: +List<B.Part>, cs: +List<B.Cell>, +ds: +List<B.Cell>) -> +List<B.Cell>:
  match ps cs:
    case Con{p, r} Con{+c, s}:
      choose(is_gate(p), c, first(ds, c)) <> merge(r, s, rest(ds))
    case _ cs:
      cs

def alike_is(p: B.Part, +c: B.Cell, +d: B.Cell, +a: Mo.Alike(p, c, d)) -> {d == choose(is_gate(p), c, d) : B.Cell}:
  match p:
    case B.Gate{k, s, n}:
      {==}
    case B.Track{y0, y1, y2, y3, y4}:
      Equal.sym(B.Cell, c, d, a)
    case B.Oven{y0, y1, y2, y3}:
      Equal.sym(B.Cell, c, d, a)
    case B.Hub{y0}:
      Equal.sym(B.Cell, c, d, a)
    case B.Cross{y0}:
      Equal.sym(B.Cell, c, d, a)
    case B.Span{y0, y1, y2, y3, y4}:
      Equal.sym(B.Cell, c, d, a)
    case B.Lifter{y0, y1, y2}:
      Equal.sym(B.Cell, c, d, a)
    case B.Stack{y0, y1, y2}:
      Equal.sym(B.Cell, c, d, a)
    case B.Sink{}:
      Equal.sym(B.Cell, c, d, a)
    case B.Fixed{}:
      Equal.sym(B.Cell, c, d, a)

def merged(ps: +List<B.Part>, cs: +List<B.Cell>, ds: +List<B.Cell>, +f: Mo.Flipped(ps, cs, ds)) -> {ds == merge(ps, cs, ds) : +List<B.Cell>}:
  match ps cs ds:
    case Nil{} +cs +ds:
      Equal.sym(+List<B.Cell>, cs, ds, f)
    case Con{p, r} Nil{} Nil{}:
      {==}
    case Con{+p, +r} Con{+c, +s} Con{+d, +e}:
      %alike_is(p, c, d, M.fst(Mo.Alike(p, c, d), Mo.Flipped(r, s, e), f)) : {Con{d, e} == Con{_, merge(r, s, e)} : +List<B.Cell>}
      %merged(r, s, e, M.snd(Mo.Alike(p, c, d), Mo.Flipped(r, s, e), f)) : {Con{d, e} == Con{d, _} : +List<B.Cell>}
      {==}
    case Con{+p, +r} Nil{} Con{+d, +e}:
      Empty.absurd({Con{d, e} == merge(Con{p, r}, Nil{}, Con{d, e}) : +List<B.Cell>}, f)
    case Con{+p, +r} Con{+c, +s} Nil{}:
      Empty.absurd({Nil{} == merge(Con{p, r}, Con{c, s}, Nil{}) : +List<B.Cell>}, f)

def Bits(+d: B.Cell) -> Data:
  Sigma<&2, &2, B.Sides, +f => {flips(f) == d : B.Cell}>

def bits(+e: Nat, +n: Nat, +w: Nat, +s: Nat, d: B.Cell, +h: Mo.Sound(Some{gate(e, n, w, s)}, Some{d})) -> Bits(d):
  match d:
    case B.Flips{+e1, +n1, +w1, +s1}:
      (B.Sides{e1, n1, w1, s1}, {==})
    case B.Belt{+y0, +y1, +y2}:
      Empty.absurd(Bits(B.Belt{y0, y1, y2}), h)
    case B.Smelt{+y0, +y1, +y2, +y3, +y4}:
      Empty.absurd(Bits(B.Smelt{y0, y1, y2, y3, y4}), h)
    case B.Held{+y0, +y1, +y2, +y3, +y4, +y5, +y6}:
      Empty.absurd(Bits(B.Held{y0, y1, y2, y3, y4, y5, y6}), h)
    case B.Lanes{+y0, +y1, +y2, +y3, +y4}:
      Empty.absurd(Bits(B.Lanes{y0, y1, y2, y3, y4}), h)
    case B.Stock{+y0, +y1, +y2, +y3, +y4, +y5, +y6, +y7}:
      Empty.absurd(Bits(B.Stock{y0, y1, y2, y3, y4, y5, y6, y7}), h)
    case B.Lift{+y0, +y1, +y2}:
      Empty.absurd(Bits(B.Lift{y0, y1, y2}), h)
    case B.Tray{+y0, +y1, +y2, +y3, +y4, +y5}:
      Empty.absurd(Bits(B.Tray{y0, y1, y2, y3, y4, y5}), h)
    case B.Still{}:
      Empty.absurd(Bits(B.Still{}), h)

def valves(+t: M.Timing, +l: B.Luck, +b: Beat, +z: Z) -> Mo.Valves(parts(t, l), cells(b, z)):
  (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))))))))))))

# The state after some flips.
def Turned(+b: Beat, +z: Z, +ds: +List<B.Cell>) -> Data:
  Sigma<&2, &2, B.Sides, +g1 => Sigma<&2, &2, B.Sides, +g2 => {ds == cells(b, with_flips(g1, g2, z)) : +List<B.Cell>}>>

def turned_at(+b: Beat, +z: Z, +ds: +List<B.Cell>, +d1: B.Cell, +d2: B.Cell, +e: {ds == board(b, z, d1, d2) : +List<B.Cell>}, x: Bits(d1), y: Bits(d2)) -> Turned(b, z, ds):
  (+g1, +p1) = x
  (+g2, +p2) = y
  (g1, (g2,
    (%Equal.sym(B.Cell, flips(g1), d1, p1) : {ds == board(b, z, _, flips(g2)) : +List<B.Cell>}
     %Equal.sym(B.Cell, flips(g2), d2, p2) : {ds == board(b, z, d1, _) : +List<B.Cell>}
     e)))

def turned(+t: M.Timing, +l: B.Luck, +b: Beat, +z: Z, +ds: +List<B.Cell>, +f: Mo.Flipped(parts(t, l), cells(b, z), ds)) -> Turned(b, z, ds):
  +r6 = {rest(rest(rest(rest(rest(rest(ds)))))) : +List<B.Cell>}
  +d1 = {first(r6, flips(z_f1(z))) : B.Cell}
  +d2 = {first(rest(r6), flips(z_f2(z))) : B.Cell}
  +e = {merged(parts(t, l), cells(b, z), ds, f) : {ds == board(b, z, d1, d2) : +List<B.Cell>}}
  +v = {Mo.flipped_valves(parts(t, l), cells(b, z), ds, valves(t, l, b, z), f) : Mo.Valves(parts(t, l), ds)}
  +u = {(%e : Mo.Valves(parts(t, l), _)
      v) : Mo.Valves(parts(t, l), board(b, z, d1, d2))}
  turned_at(b, z, ds, d1, d2, e, bits(7n, 1n, 0n, 4n, d1, Mo.sound_get(parts(t, l), board(b, z, d1, d2), 6n, u)),
    bits(2n, 3n, 6n, 5n, d2, Mo.sound_get(parts(t, l), board(b, z, d1, d2), 7n, u)))
