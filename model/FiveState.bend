import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./FiveBoard.bend as P
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./PhaseEnd.bend as En

# The state of the print with five smelters in the proof, as a record, and what
# the flip bits of its gates can do to it. FiveBoard.bend has the picture.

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

# The phase end or the phase conveyor outside, with n sand. seen: visited in this tick.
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

# An unloader.
type Arm is Data:
  Arm{time: U32, last: M.Item, ps: +List<B.Partner>}

def m_time(x: Arm) -> U32:
  match x:
    case Arm{time, last, ps}:
      time

def m_last(x: Arm) -> M.Item:
  match x:
    case Arm{time, last, ps}:
      last

def m_ps(x: Arm) -> +List<B.Partner>:
  match x:
    case Arm{time, last, ps}:
      ps

# The print in a tick. p: the end P, y: the phase conveyor outside. k: the coal belt; c, j, i: the
# silicon belts right of the node, below j and above i. u, v: the unloaders 6 and 8. fj, fi, fg: the flips
# of the sorters and the gate. n1, n2: the naps of the empty belts 17 and 18.
type Z is Data:
  Z{a: Pot, r: Pot, h: Pot, l: Pot, e: Pot, p: Tank, y: Tank, k: Strip, c: Strip, j: Strip, i: Strip, u: Arm, v: Arm, fj: B.Sides, fi: B.Sides, fg: B.Sides, n1: Nat, n2: Nat, done: +List<Nat>, sold: Nat}

def z_a(x: Z) -> Pot:
  match x:
    case Z{a, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}:
      a

def z_r(x: Z) -> Pot:
  match x:
    case Z{a, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}:
      r

def z_h(x: Z) -> Pot:
  match x:
    case Z{a, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}:
      h

def z_l(x: Z) -> Pot:
  match x:
    case Z{a, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}:
      l

def z_e(x: Z) -> Pot:
  match x:
    case Z{a, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}:
      e

def z_p(x: Z) -> Tank:
  match x:
    case Z{a, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}:
      p

def z_y(x: Z) -> Tank:
  match x:
    case Z{a, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}:
      y

def z_k(x: Z) -> Strip:
  match x:
    case Z{a, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}:
      k

def z_c(x: Z) -> Strip:
  match x:
    case Z{a, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}:
      c

def z_j(x: Z) -> Strip:
  match x:
    case Z{a, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}:
      j

def z_i(x: Z) -> Strip:
  match x:
    case Z{a, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}:
      i

def z_u(x: Z) -> Arm:
  match x:
    case Z{a, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}:
      u

def z_v(x: Z) -> Arm:
  match x:
    case Z{a, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}:
      v

def z_fj(x: Z) -> B.Sides:
  match x:
    case Z{a, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}:
      fj

def z_fi(x: Z) -> B.Sides:
  match x:
    case Z{a, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}:
      fi

def z_fg(x: Z) -> B.Sides:
  match x:
    case Z{a, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}:
      fg

def z_n1(x: Z) -> Nat:
  match x:
    case Z{a, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}:
      n1

def z_n2(x: Z) -> Nat:
  match x:
    case Z{a, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}:
      n2

def z_done(x: Z) -> +List<Nat>:
  match x:
    case Z{a, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}:
      done

def z_sold(x: Z) -> Nat:
  match x:
    case Z{a, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}:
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

def end_cell(+k: Tank) -> B.Cell:
  En.stock(En.Sand{}, k_n(k), k_take(k), k_turn(k), 0n, False{})

def link_at(+b: Beat, +k: Tank) -> B.Cell:
  En.stock(En.Sand{}, k_n(k), k_take(k), k_turn(k), count_of(b), had_of(b))

def link_cell(+b: Beat, +k: Tank) -> B.Cell:
  link_at(now_of(k_seen(k), b), k)

def flips(+f: B.Sides) -> B.Cell:
  B.Flips{B.bit(f, Game.East{}), B.bit(f, Game.North{}), B.bit(f, Game.West{}), B.bit(f, Game.South{})}

def belt_of(+s: Strip) -> B.Cell:
  B.Belt{s_load(s), s_low(s), s_nap(s)}

def bare(+n: Nat) -> B.Cell:
  B.Belt{M.Empty{}, M.one(), n}

def lift_of(+m: Arm) -> B.Cell:
  B.Lift{m_time(m), m_last(m), m_ps(m)}

def board(+b: Beat, +z: Z, +g1: B.Cell, +g2: B.Cell, +g3: B.Cell) -> +List<B.Cell>:
  [smelt(z_a(z)), g1, lift_of(z_u(z)), smelt(z_r(z)), B.Still{}, smelt(z_h(z)), belt_of(z_c(z)), smelt(z_l(z)), lift_of(z_v(z)), smelt(z_e(z)), g2, g3,
   end_cell(z_p(z)), belt_of(z_k(z)), link_cell(b, z_y(z)), belt_of(z_j(z)), belt_of(z_i(z)), bare(z_n1(z)), bare(z_n2(z)), B.Still{}, B.Still{}, B.Still{}]

def cells(+b: Beat, +z: Z) -> +List<B.Cell>:
  board(b, z, flips(z_fj(z)), flips(z_fi(z)), flips(z_fg(z)))

def work_at(+b: Beat, +z: Z, +todo: +List<Nat>) -> B.Work:
  B.Work{cells(b, z), z_done(z), todo, z_sold(z), False{}, False{}}

# ---- The parts of the state by name ----

type Who is Data:
  A{}
  R{}
  H{}
  L{}
  E{}

# The belts: Kay brings coal, the others take silicon out: Cee from R and E, Jay from A and the unloader 6, Eye from L and H.
type Lane is Data:
  Kay{}
  Cee{}
  Jay{}
  Eye{}

type Hoist is Data:
  Six{}
  Eight{}

def who_at(w: Who) -> Nat:
  match w:
    case A{}:
      0n
    case R{}:
      3n
    case H{}:
      5n
    case L{}:
      7n
    case E{}:
      9n

def base_of(w: Who) -> +List<B.Way>:
  match w:
    case A{}:
      P.base_a()
    case R{}:
      P.base_r()
    case H{}:
      P.base_h()
    case L{}:
      P.base_l()
    case E{}:
      P.base_e()

def lane_at(w: Lane) -> Nat:
  match w:
    case Kay{}:
      13n
    case Cee{}:
      6n
    case Jay{}:
      15n
    case Eye{}:
      16n

def hoist_at(w: Hoist) -> Nat:
  match w:
    case Six{}:
      2n
    case Eight{}:
      8n

def hoist_base(w: Hoist) -> +List<B.Way>:
  match w:
    case Six{}:
      P.base_six()
    case Eight{}:
      P.base_eight()

def pot(w: Who, +z: Z) -> Pot:
  match w:
    case A{}:
      z_a(z)
    case R{}:
      z_r(z)
    case H{}:
      z_h(z)
    case L{}:
      z_l(z)
    case E{}:
      z_e(z)

def set_pot(w: Who, +x: Pot, +z: Z) -> Z:
  match w:
    case A{}:
      Z{x, z_r(z), z_h(z), z_l(z), z_e(z), z_p(z), z_y(z), z_k(z), z_c(z), z_j(z), z_i(z), z_u(z), z_v(z), z_fj(z), z_fi(z), z_fg(z), z_n1(z), z_n2(z), z_done(z), z_sold(z)}
    case R{}:
      Z{z_a(z), x, z_h(z), z_l(z), z_e(z), z_p(z), z_y(z), z_k(z), z_c(z), z_j(z), z_i(z), z_u(z), z_v(z), z_fj(z), z_fi(z), z_fg(z), z_n1(z), z_n2(z), z_done(z), z_sold(z)}
    case H{}:
      Z{z_a(z), z_r(z), x, z_l(z), z_e(z), z_p(z), z_y(z), z_k(z), z_c(z), z_j(z), z_i(z), z_u(z), z_v(z), z_fj(z), z_fi(z), z_fg(z), z_n1(z), z_n2(z), z_done(z), z_sold(z)}
    case L{}:
      Z{z_a(z), z_r(z), z_h(z), x, z_e(z), z_p(z), z_y(z), z_k(z), z_c(z), z_j(z), z_i(z), z_u(z), z_v(z), z_fj(z), z_fi(z), z_fg(z), z_n1(z), z_n2(z), z_done(z), z_sold(z)}
    case E{}:
      Z{z_a(z), z_r(z), z_h(z), z_l(z), x, z_p(z), z_y(z), z_k(z), z_c(z), z_j(z), z_i(z), z_u(z), z_v(z), z_fj(z), z_fi(z), z_fg(z), z_n1(z), z_n2(z), z_done(z), z_sold(z)}

def lane(w: Lane, +z: Z) -> Strip:
  match w:
    case Kay{}:
      z_k(z)
    case Cee{}:
      z_c(z)
    case Jay{}:
      z_j(z)
    case Eye{}:
      z_i(z)

def set_lane(w: Lane, +x: Strip, +z: Z) -> Z:
  match w:
    case Kay{}:
      Z{z_a(z), z_r(z), z_h(z), z_l(z), z_e(z), z_p(z), z_y(z), x, z_c(z), z_j(z), z_i(z), z_u(z), z_v(z), z_fj(z), z_fi(z), z_fg(z), z_n1(z), z_n2(z), z_done(z), z_sold(z)}
    case Cee{}:
      Z{z_a(z), z_r(z), z_h(z), z_l(z), z_e(z), z_p(z), z_y(z), z_k(z), x, z_j(z), z_i(z), z_u(z), z_v(z), z_fj(z), z_fi(z), z_fg(z), z_n1(z), z_n2(z), z_done(z), z_sold(z)}
    case Jay{}:
      Z{z_a(z), z_r(z), z_h(z), z_l(z), z_e(z), z_p(z), z_y(z), z_k(z), z_c(z), x, z_i(z), z_u(z), z_v(z), z_fj(z), z_fi(z), z_fg(z), z_n1(z), z_n2(z), z_done(z), z_sold(z)}
    case Eye{}:
      Z{z_a(z), z_r(z), z_h(z), z_l(z), z_e(z), z_p(z), z_y(z), z_k(z), z_c(z), z_j(z), x, z_u(z), z_v(z), z_fj(z), z_fi(z), z_fg(z), z_n1(z), z_n2(z), z_done(z), z_sold(z)}

def hoist(w: Hoist, +z: Z) -> Arm:
  match w:
    case Six{}:
      z_u(z)
    case Eight{}:
      z_v(z)

def set_hoist(w: Hoist, +x: Arm, +z: Z) -> Z:
  match w:
    case Six{}:
      Z{z_a(z), z_r(z), z_h(z), z_l(z), z_e(z), z_p(z), z_y(z), z_k(z), z_c(z), z_j(z), z_i(z), x, z_v(z), z_fj(z), z_fi(z), z_fg(z), z_n1(z), z_n2(z), z_done(z), z_sold(z)}
    case Eight{}:
      Z{z_a(z), z_r(z), z_h(z), z_l(z), z_e(z), z_p(z), z_y(z), z_k(z), z_c(z), z_j(z), z_i(z), z_u(z), x, z_fj(z), z_fi(z), z_fg(z), z_n1(z), z_n2(z), z_done(z), z_sold(z)}

def set_end(+x: Tank, +z: Z) -> Z:
  Z{z_a(z), z_r(z), z_h(z), z_l(z), z_e(z), x, z_y(z), z_k(z), z_c(z), z_j(z), z_i(z), z_u(z), z_v(z), z_fj(z), z_fi(z), z_fg(z), z_n1(z), z_n2(z), z_done(z), z_sold(z)}

def set_link(+x: Tank, +z: Z) -> Z:
  Z{z_a(z), z_r(z), z_h(z), z_l(z), z_e(z), z_p(z), x, z_k(z), z_c(z), z_j(z), z_i(z), z_u(z), z_v(z), z_fj(z), z_fi(z), z_fg(z), z_n1(z), z_n2(z), z_done(z), z_sold(z)}

def set_done(+x: +List<Nat>, +z: Z) -> Z:
  Z{z_a(z), z_r(z), z_h(z), z_l(z), z_e(z), z_p(z), z_y(z), z_k(z), z_c(z), z_j(z), z_i(z), z_u(z), z_v(z), z_fj(z), z_fi(z), z_fg(z), z_n1(z), z_n2(z), x, z_sold(z)}

def set_sold(+x: Nat, +z: Z) -> Z:
  Z{z_a(z), z_r(z), z_h(z), z_l(z), z_e(z), z_p(z), z_y(z), z_k(z), z_c(z), z_j(z), z_i(z), z_u(z), z_v(z), z_fj(z), z_fi(z), z_fg(z), z_n1(z), z_n2(z), z_done(z), x}

def set_n1(+x: Nat, +z: Z) -> Z:
  Z{z_a(z), z_r(z), z_h(z), z_l(z), z_e(z), z_p(z), z_y(z), z_k(z), z_c(z), z_j(z), z_i(z), z_u(z), z_v(z), z_fj(z), z_fi(z), z_fg(z), x, z_n2(z), z_done(z), z_sold(z)}

def set_n2(+x: Nat, +z: Z) -> Z:
  Z{z_a(z), z_r(z), z_h(z), z_l(z), z_e(z), z_p(z), z_y(z), z_k(z), z_c(z), z_j(z), z_i(z), z_u(z), z_v(z), z_fj(z), z_fi(z), z_fg(z), z_n1(z), x, z_done(z), z_sold(z)}

def with_flips(+g1: B.Sides, +g2: B.Sides, +g3: B.Sides, +z: Z) -> Z:
  Z{z_a(z), z_r(z), z_h(z), z_l(z), z_e(z), z_p(z), z_y(z), z_k(z), z_c(z), z_j(z), z_i(z), z_u(z), z_v(z), g1, g2, g3, z_n1(z), z_n2(z), z_done(z), z_sold(z)}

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

def bits(+kind: B.Valve, +set: Maybe<&2, M.Item>, +nr: B.Four, d: B.Cell, +h: Mo.Sound(Some{B.Gate{kind, set, nr}}, Some{d})) -> Bits(d):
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

def valves(+t: M.Timing, +l: B.Luck, +b: Beat, +z: Z) -> Mo.Valves(P.parts(t, l), cells(b, z)):
  (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{}))))))))))))))))))))))

# The state after some flips.
def Turned(+b: Beat, +z: Z, +ds: +List<B.Cell>) -> Data:
  Sigma<&2, &2, B.Sides, +g1 => Sigma<&2, &2, B.Sides, +g2 => Sigma<&2, &2, B.Sides, +g3 => {ds == cells(b, with_flips(g1, g2, g3, z)) : +List<B.Cell>}>>>

def turned_at(+b: Beat, +z: Z, +ds: +List<B.Cell>, +d1: B.Cell, +d2: B.Cell, +d3: B.Cell, +e: {ds == board(b, z, d1, d2, d3) : +List<B.Cell>}, x: Bits(d1), y: Bits(d2), w: Bits(d3)) -> Turned(b, z, ds):
  (+g1, +p1) = x
  (+g2, +p2) = y
  (+g3, +p3) = w
  (g1, (g2, (g3,
    (%Equal.sym(B.Cell, flips(g1), d1, p1) : {ds == board(b, z, _, flips(g2), flips(g3)) : +List<B.Cell>}
     %Equal.sym(B.Cell, flips(g2), d2, p2) : {ds == board(b, z, d1, _, flips(g3)) : +List<B.Cell>}
     %Equal.sym(B.Cell, flips(g3), d3, p3) : {ds == board(b, z, d1, d2, _) : +List<B.Cell>}
     e))))

def turned(+t: M.Timing, +l: B.Luck, +b: Beat, +z: Z, +ds: +List<B.Cell>, +f: Mo.Flipped(P.parts(t, l), cells(b, z), ds)) -> Turned(b, z, ds):
  +r1 = {rest(ds) : +List<B.Cell>}
  +r10 = {rest(rest(rest(rest(rest(rest(rest(rest(rest(r1))))))))) : +List<B.Cell>}
  +d1 = {first(r1, flips(z_fj(z))) : B.Cell}
  +d2 = {first(r10, flips(z_fi(z))) : B.Cell}
  +d3 = {first(rest(r10), flips(z_fg(z))) : B.Cell}
  +e = {merged(P.parts(t, l), cells(b, z), ds, f) : {ds == board(b, z, d1, d2, d3) : +List<B.Cell>}}
  +v = {Mo.flipped_valves(P.parts(t, l), cells(b, z), ds, valves(t, l, b, z), f) : Mo.Valves(P.parts(t, l), ds)}
  +u = {(%e : Mo.Valves(P.parts(t, l), _)
      v) : Mo.Valves(P.parts(t, l), board(b, z, d1, d2, d3))}
  turned_at(b, z, ds, d1, d2, d3, e,
    bits(B.Invert{}, Some{M.Silicon{}}, B.Four{Some{2n}, Some{5n}, Some{0n}, Some{15n}}, d1, Mo.sound_get(P.parts(t, l), board(b, z, d1, d2, d3), 1n, u)),
    bits(B.Invert{}, Some{M.Silicon{}}, B.Four{Some{11n}, Some{16n}, Some{7n}, Some{5n}}, d2, Mo.sound_get(P.parts(t, l), board(b, z, d1, d2, d3), 10n, u)),
    bits(B.Under{}, None{}, B.Four{Some{12n}, Some{13n}, Some{10n}, Some{5n}}, d3, Mo.sound_get(P.parts(t, l), board(b, z, d1, d2, d3), 11n, u)))
