import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./NetSeam.bend as N
import ./PhaseEnd.bend as En
import ./Timing.bend as T

# The state of a print with any number of smelters, phase conveyors, unloaders,
# gates and silicon belts, as a list with one spot for each block, and what a
# change of one block or of the gates' flip bits does to it.

# A smelter. left: the full steps before the last of its craft. seen: visited in this tick,
# did: 1 if it worked then, from: its progress at the start of the tick.
type Stove is Data:
  Stove{coal: Nat, sand: Nat, made: Nat, prog: U32, turn: Nat, left: Nat, seen: Bool, did: Nat, from: U32}

def v_coal(x: Stove) -> Nat:
  match x:
    case Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      coal

def v_sand(x: Stove) -> Nat:
  match x:
    case Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      sand

def v_made(x: Stove) -> Nat:
  match x:
    case Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      made

def v_prog(x: Stove) -> U32:
  match x:
    case Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      prog

def v_turn(x: Stove) -> Nat:
  match x:
    case Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      turn

def v_left(x: Stove) -> Nat:
  match x:
    case Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      left

def v_seen(x: Stove) -> Bool:
  match x:
    case Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      seen

def v_did(x: Stove) -> Nat:
  match x:
    case Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      did

def v_from(x: Stove) -> U32:
  match x:
    case Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      from

# The end of a phase conveyor, or the one that sends to it, with n items of its ore.
type Vat is Data:
  Vat{ore: En.Ore, n: Nat, take: M.Item, turn: Nat, seen: Bool}

def k_ore(x: Vat) -> En.Ore:
  match x:
    case Vat{ore, n, take, turn, seen}:
      ore

def k_n(x: Vat) -> Nat:
  match x:
    case Vat{ore, n, take, turn, seen}:
      n

def k_take(x: Vat) -> M.Item:
  match x:
    case Vat{ore, n, take, turn, seen}:
      take

def k_turn(x: Vat) -> Nat:
  match x:
    case Vat{ore, n, take, turn, seen}:
      turn

def k_seen(x: Vat) -> Bool:
  match x:
    case Vat{ore, n, take, turn, seen}:
      seen

# A belt for silicon and the deadlines of its items.
type Slab is Data:
  Slab{load: M.Load, low: U32, nap: Nat, due: Dr.Due, seen: Bool}

def s_load(x: Slab) -> M.Load:
  match x:
    case Slab{load, low, nap, due, seen}:
      load

def s_low(x: Slab) -> U32:
  match x:
    case Slab{load, low, nap, due, seen}:
      low

def s_nap(x: Slab) -> Nat:
  match x:
    case Slab{load, low, nap, due, seen}:
      nap

def s_due(x: Slab) -> Dr.Due:
  match x:
    case Slab{load, low, nap, due, seen}:
      due

def s_seen(x: Slab) -> Bool:
  match x:
    case Slab{load, low, nap, due, seen}:
      seen

# An unloader set to an item. k: it can move at its k-th visit from now. us: how many of its moves ago
# each neighbour in ps last took part.
type Claw is Data:
  Claw{item: M.Item, time: U32, last: M.Item, ps: +List<B.Partner>, k: Nat, us: +List<Nat>, seen: Bool}

def c_item(x: Claw) -> M.Item:
  match x:
    case Claw{item, time, last, ps, k, us, seen}:
      item

def c_time(x: Claw) -> U32:
  match x:
    case Claw{item, time, last, ps, k, us, seen}:
      time

def c_last(x: Claw) -> M.Item:
  match x:
    case Claw{item, time, last, ps, k, us, seen}:
      last

def c_ps(x: Claw) -> +List<B.Partner>:
  match x:
    case Claw{item, time, last, ps, k, us, seen}:
      ps

def c_k(x: Claw) -> Nat:
  match x:
    case Claw{item, time, last, ps, k, us, seen}:
      k

def c_us(x: Claw) -> +List<Nat>:
  match x:
    case Claw{item, time, last, ps, k, us, seen}:
      us

def c_seen(x: Claw) -> Bool:
  match x:
    case Claw{item, time, last, ps, k, us, seen}:
      seen

type Spot is Data:
  OnStove{x: Stove}
  OnEnd{x: Vat}
  OnLink{x: Vat}
  OnSlab{x: Slab}
  OnClaw{x: Claw}
  # A sorter or gate and its flip bits.
  OnGate{f: B.Sides}
  # An outside belt that never carries anything.
  OnBare{nap: Nat}
  # Nodes, and what stands outside behind an outlet.
  OnStill{}

# What stays the same about a spot: the plan of a print is a list of these.
type Role is Data:
  AStove{}
  AnEnd{o: En.Ore}
  ALink{o: En.Ore}
  ASlab{}
  AClaw{i: M.Item}
  AGate{}
  ABare{}
  AStill{}

def kind(s: Spot) -> Role:
  match s:
    case OnStove{x}:
      AStove{}
    case OnEnd{x}:
      AnEnd{k_ore(x)}
    case OnLink{x}:
      ALink{k_ore(x)}
    case OnSlab{x}:
      ASlab{}
    case OnClaw{x}:
      AClaw{c_item(x)}
    case OnGate{f}:
      AGate{}
    case OnBare{n}:
      ABare{}
    case OnStill{}:
      AStill{}

def kinds(zs: +List<Spot>) -> +List<Role>:
  match zs:
    case Nil{}:
      Nil{}
    case Con{s, r}:
      kind(s) <> kinds(r)

# ---- The cells ----

# The links' beat: before the first tick, on a tick they wait, on one they send.
def count_of(b: N.Beat) -> Nat:
  match b:
    case N.Cold{}:
      0n
    case N.Rest{}:
      0n
    case N.Go{}:
      1n

def had_of(b: N.Beat) -> Bool:
  match b:
    case N.Cold{}:
      False{}
    case N.Rest{}:
      True{}
    case N.Go{}:
      True{}

def now_of(seen: Bool, b: N.Beat) -> N.Beat:
  match seen:
    case False{}:
      b
    case True{}:
      N.next(b)

def link_at(+b: N.Beat, +k: Vat) -> B.Cell:
  En.stock(k_ore(k), k_n(k), k_take(k), k_turn(k), count_of(b), had_of(b))

def flips(+f: B.Sides) -> B.Cell:
  B.Flips{B.bit(f, Game.East{}), B.bit(f, Game.North{}), B.bit(f, Game.West{}), B.bit(f, Game.South{})}

def cell(+b: N.Beat, s: Spot) -> B.Cell:
  match s:
    case OnStove{+x}:
      B.Smelt{v_coal(x), v_sand(x), v_made(x), v_prog(x), v_turn(x)}
    case OnEnd{+x}:
      En.stock(k_ore(x), k_n(x), k_take(x), k_turn(x), 0n, False{})
    case OnLink{+x}:
      link_at(now_of(k_seen(x), b), x)
    case OnSlab{+x}:
      B.Belt{s_load(x), s_low(x), s_nap(x)}
    case OnClaw{+x}:
      B.Lift{c_time(x), c_last(x), c_ps(x)}
    case OnGate{+f}:
      flips(f)
    case OnBare{n}:
      B.Belt{M.Empty{}, M.one(), n}
    case OnStill{}:
      B.Still{}

def cells(+b: N.Beat, zs: +List<Spot>) -> +List<B.Cell>:
  match zs:
    case Nil{}:
      Nil{}
    case Con{s, r}:
      cell(b, s) <> cells(b, r)

def work(+b: N.Beat, +zs: +List<Spot>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) -> B.Work:
  B.Work{cells(b, zs), done, todo, sold, False{}, False{}}

def get(zs: +List<Spot>, i: Nat) -> Maybe<&2, Spot>:
  List.get(&2, Spot, zs, i)

def set(i: Nat, s: Spot, zs: +List<Spot>) -> +List<Spot>:
  List.set(&2, Spot, zs, i, s)

# ---- Small steps ----

def is_some(~X: Data, m: Maybe<&2, X>) -> Bool:
  match m:
    case Some{v}:
      True{}
    case None{}:
      False{}

def none_some(~X: Data, +x: X, +e: {None{} == Some{x} : Maybe<&2, X>}) -> Empty:
  A.false_true(Equal.cong(Maybe<&2, X>, Bool, m => is_some(~X, m), None{}, Some{x}, e))

def or_spot(m: Maybe<&2, Spot>) -> Spot:
  match m:
    case Some{s}:
      s
    case None{}:
      OnStill{}

def spot_eq(+a: Spot, +x: Spot, +e: {Some{a} == Some{x} : Maybe<&2, Spot>}) -> {a == x : Spot}:
  Equal.cong(Maybe<&2, Spot>, Spot, m => or_spot(m), Some{a}, Some{x}, e)

def or_kind(m: Maybe<&2, Role>) -> Role:
  match m:
    case Some{s}:
      s
    case None{}:
      AStill{}

def kind_eq(+a: Role, +x: Role, +e: {Some{a} == Some{x} : Maybe<&2, Role>}) -> {a == x : Role}:
  Equal.cong(Maybe<&2, Role>, Role, m => or_kind(m), Some{a}, Some{x}, e)

def cell_in(+b: N.Beat, m: Maybe<&2, Spot>) -> Maybe<&2, B.Cell>:
  match m:
    case Some{s}:
      Some{cell(b, s)}
    case None{}:
      None{}

def kind_in(m: Maybe<&2, Spot>) -> Role:
  match m:
    case Some{s}:
      kind(s)
    case None{}:
      AStill{}

# ---- Reading and changing one spot ----

def get_cell(+b: N.Beat, zs: +List<Spot>, i: Nat, +s: Spot, e: {get(zs, i) == Some{s} : Maybe<&2, Spot>}) -> {List.get(&2, B.Cell, cells(b, zs), i) == Some{cell(b, s)} : Maybe<&2, B.Cell>}:
  match zs i:
    case Nil{} 0n:
      Empty.absurd({None{} == Some{cell(b, s)} : Maybe<&2, B.Cell>}, none_some(~Spot, s, e))
    case Nil{} 1n+j:
      Empty.absurd({None{} == Some{cell(b, s)} : Maybe<&2, B.Cell>}, none_some(~Spot, s, e))
    case Con{+x, r} 0n:
      Equal.cong(Maybe<&2, Spot>, Maybe<&2, B.Cell>, m => cell_in(b, m), Some{x}, Some{s}, e)
    case Con{x, r} 1n+j:
      get_cell(b, r, j, s, e)

def set_cell(+b: N.Beat, zs: +List<Spot>, i: Nat, +s: Spot) -> {cells(b, set(i, s, zs)) == List.set(&2, B.Cell, cells(b, zs), i, cell(b, s)) : +List<B.Cell>}:
  match zs i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+j:
      {==}
    case Con{x, r} 0n:
      {==}
    case Con{+x, +r} 1n++j:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => cell(b, x) <> y, cells(b, set(j, s, r)), List.set(&2, B.Cell, cells(b, r), j, cell(b, s)), set_cell(b, r, j, s))

def get_set(zs: +List<Spot>, i: Nat, +s: Spot, +o: Spot, e: {get(zs, i) == Some{o} : Maybe<&2, Spot>}) -> {get(set(i, s, zs), i) == Some{s} : Maybe<&2, Spot>}:
  match zs i:
    case Nil{} 0n:
      Empty.absurd({None{} == Some{s} : Maybe<&2, Spot>}, none_some(~Spot, o, e))
    case Nil{} 1n+j:
      Empty.absurd({None{} == Some{s} : Maybe<&2, Spot>}, none_some(~Spot, o, e))
    case Con{x, r} 0n:
      {==}
    case Con{x, r} 1n+j:
      get_set(r, j, s, o, e)

def get_past(zs: +List<Spot>, i: Nat, j: Nat, +s: Spot, +ne: M.No(Nat.is_eq(i, j))) -> {get(set(i, s, zs), j) == get(zs, j) : Maybe<&2, Spot>}:
  match zs i j:
    case Nil{} 0n j:
      {==}
    case Nil{} 1n+i j:
      {==}
    case Con{x, r} 0n 0n:
      Empty.absurd({Some{s} == Some{x} : Maybe<&2, Spot>}, A.true_false(ne))
    case Con{x, r} 0n 1n+k:
      {==}
    case Con{x, r} 1n+i 0n:
      {==}
    case Con{x, r} 1n++i 1n++k:
      get_past(r, i, k, s, ne)

def kind_set(zs: +List<Spot>, i: Nat, +s: Spot, +o: Spot, e: {get(zs, i) == Some{o} : Maybe<&2, Spot>}, +k: {kind(o) == kind(s) : Role}) -> {kinds(set(i, s, zs)) == kinds(zs) : +List<Role>}:
  match zs i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+j:
      {==}
    case Con{+x, +r} 0n:
      Equal.cong(Role, +List<Role>, y => y <> kinds(r), kind(s), kind(x), Equal.trans(Role, kind(s), kind(o), kind(x), Equal.sym(Role, kind(o), kind(s), k),
        Equal.cong(Maybe<&2, Spot>, Role, m => kind_in(m), Some{o}, Some{x}, Equal.sym(Maybe<&2, Spot>, Some{x}, Some{o}, e))))
    case Con{+x, +r} 1n++j:
      Equal.cong(+List<Role>, +List<Role>, y => kind(x) <> y, kinds(set(j, s, r)), kinds(r), kind_set(r, j, s, o, e, k))

def get_kind(zs: +List<Spot>, i: Nat, +s: Spot, e: {get(zs, i) == Some{s} : Maybe<&2, Spot>}) -> {List.get(&2, Role, kinds(zs), i) == Some{kind(s)} : Maybe<&2, Role>}:
  match zs i:
    case Nil{} 0n:
      Empty.absurd({None{} == Some{kind(s)} : Maybe<&2, Role>}, none_some(~Spot, s, e))
    case Nil{} 1n+j:
      Empty.absurd({None{} == Some{kind(s)} : Maybe<&2, Role>}, none_some(~Spot, s, e))
    case Con{+x, r} 0n:
      Equal.cong(Maybe<&2, Spot>, Maybe<&2, Role>, m => Some{kind_in(m)}, Some{x}, Some{s}, e)
    case Con{x, r} 1n+j:
      get_kind(r, j, s, e)

# ---- The parts of a print with this plan ----

def near_of(p: B.Part) -> +List<B.Way>:
  match p:
    case B.Oven{powered, gain, full, near}:
      near
    case B.Span{phase, powered, to, open, near}:
      near
    case o:
      Nil{}

def open_of(p: B.Part) -> B.Sides:
  match p:
    case B.Span{phase, powered, to, open, near}:
      open
    case o:
      B.all_sides()

def way_of(p: B.Part) -> B.Way:
  match p:
    case B.Span{phase, powered, Some{w}, open, near}:
      w
    case o:
      B.Way{0n, Game.East{}}

def rot_of(p: B.Part) -> Game.Rot:
  match p:
    case B.Track{speed, armored, rot, front, aligned}:
      rot
    case o:
      Game.East{}

def front_of(p: B.Part) -> Maybe<&2, Nat>:
  match p:
    case B.Track{speed, armored, rot, front, aligned}:
      front
    case o:
      None{}

def valve_of(p: B.Part) -> B.Valve:
  match p:
    case B.Gate{kind, item, near}:
      kind
    case o:
      B.Sort{}

def item_of(p: B.Part) -> Maybe<&2, M.Item>:
  match p:
    case B.Gate{kind, item, near}:
      item
    case o:
      None{}

def four_of(p: B.Part) -> B.Four:
  match p:
    case B.Gate{kind, item, near}:
      near
    case o:
      B.Four{None{}, None{}, None{}, None{}}

def is_still(p: B.Part) -> Bool:
  match p:
    case B.Sink{}:
      True{}
    case B.Fixed{}:
      True{}
    case o:
      False{}

# A plain conveyor.
def slow() -> U32:
  18790482

def oven(+t: M.Timing, +near: +List<B.Way>) -> B.Part:
  B.Oven{True{}, Cr.gain(t), Cr.full(t), near}

def end_part(+open: B.Sides, +near: +List<B.Way>) -> B.Part:
  B.Span{True{}, False{}, None{}, open, near}

def link_part(+to: B.Way, +open: B.Sides, +near: +List<B.Way>) -> B.Part:
  B.Span{True{}, True{}, Some{to}, open, near}

def road(+rot: Game.Rot, +front: Maybe<&2, Nat>) -> B.Part:
  B.Track{slow(), False{}, rot, front, False{}}

def Fit(+t: M.Timing, k: Role, +p: B.Part) -> Data:
  match k:
    case AStove{}:
      {p == oven(t, near_of(p)) : B.Part}
    case AnEnd{o}:
      {p == end_part(open_of(p), near_of(p)) : B.Part}
    case ALink{o}:
      {p == link_part(way_of(p), open_of(p), near_of(p)) : B.Part}
    case ASlab{}:
      {p == road(rot_of(p), front_of(p)) : B.Part}
    case AClaw{+i}:
      {p == B.lifter_part(t, Some{i}) : B.Part}
    case AGate{}:
      {p == B.Gate{valve_of(p), item_of(p), four_of(p)} : B.Part}
    case ABare{}:
      {p == road(rot_of(p), front_of(p)) : B.Part}
    case AStill{}:
      M.Yes(is_still(p))

def Fits(+t: M.Timing, ks: +List<Role>, ps: +List<B.Part>) -> Data:
  match ks ps:
    case Nil{} Nil{}:
      Unit
    case Con{k, ks} Con{p, ps}:
      M.Both(Fit(t, k, p), Fits(t, ks, ps))
    case _ _:
      Empty

def Fitted(+t: M.Timing, +k: Role, +got: Maybe<&2, B.Part>) -> Data:
  Sigma<&2, &2, B.Part, +p => M.Both({got == Some{p} : Maybe<&2, B.Part>}, Fit(t, k, p))>

law fit_get:
  for +t: M.Timing
  for ks: +List<Role>
  for ps: +List<B.Part>
  for i: Nat
  for +k: Role
  for +f: Fits(t, ks, ps)
  for +e: {List.get(&2, Role, ks, i) == Some{k} : Maybe<&2, Role>}
  Fitted(t, k, List.get(&2, B.Part, ps, i))

def fit_get(t, ks, ps, i, k, f, e):
  match ks ps i:
    case Nil{} ps 0n:
      Empty.absurd(Fitted(t, k, List.get(&2, B.Part, ps, 0n)), none_some(~Role, k, e))
    case Nil{} ps 1n+j:
      Empty.absurd(Fitted(t, k, List.get(&2, B.Part, ps, 1n+j)), none_some(~Role, k, e))
    case Con{x, r} Nil{} i:
      Empty.absurd(Fitted(t, k, List.get(&2, B.Part, Nil{}, i)), f)
    case Con{+x, +r} Con{+p, +q} 0n:
      (p, ({==}, (%kind_eq(x, k, e) : Fit(t, _, p)
        M.fst(Fit(t, x, p), Fits(t, r, q), f))))
    case Con{+x, +r} Con{+p, +q} 1n++j:
      fit_get(t, r, q, j, k, M.snd(Fit(t, x, p), Fits(t, r, q), f), e)

def sound_claw(t: M.Timing, +i: M.Item, +p: B.Part, +c: B.Cell, +f: {p == B.lifter_part(t, Some{i}) : B.Part}) -> Mo.Sound(Some{p}, Some{c}):
  match t:
    case M.Nominal{}:
      %Equal.sym(B.Part, p, B.lifter_part(M.Nominal{}, Some{i}), f) : Mo.Sound(Some{_}, Some{c})
      Unit{}
    case M.Float{}:
      %Equal.sym(B.Part, p, B.lifter_part(M.Float{}, Some{i}), f) : Mo.Sound(Some{_}, Some{c})
      Unit{}

def claw_same(t: M.Timing, +i: M.Item, +p: B.Part, +c: B.Cell, +d: B.Cell, +f: {p == B.lifter_part(t, Some{i}) : B.Part}, +a: Mo.Alike(p, c, d)) -> {c == d : B.Cell}:
  match t:
    case M.Nominal{}:
      %f : Mo.Alike(_, c, d)
      a
    case M.Float{}:
      %f : Mo.Alike(_, c, d)
      a

def gate_sound(+k: B.Valve, +i: Maybe<&2, M.Item>, +n: B.Four, d: B.Cell, +h: Mo.Sound(Some{B.Gate{k, i, n}}, Some{d})) -> Mo.Sound(Some{B.Gate{B.Sort{}, None{}, B.Four{None{}, None{}, None{}, None{}}}}, Some{d}):
  match d:
    case B.Flips{y0, y1, y2, y3}:
      h
    case B.Belt{y0, y1, y2}:
      h
    case B.Smelt{y0, y1, y2, y3, y4}:
      h
    case B.Held{y0, y1, y2, y3, y4, y5, y6}:
      h
    case B.Lanes{y0, y1, y2, y3, y4}:
      h
    case B.Stock{y0, y1, y2, y3, y4, y5, y6, y7}:
      h
    case B.Lift{y0, y1, y2}:
      h
    case B.Tray{y0, y1, y2, y3, y4, y5}:
      h
    case B.Still{}:
      h

def sound_still(p: B.Part, +f: M.Yes(is_still(p))) -> Mo.Sound(Some{p}, Some{B.Still{}}):
  match p:
    case B.Track{+y0, +y1, +y2, +y3, +y4}:
      Unit{}
    case B.Oven{+y0, +y1, +y2, +y3}:
      Unit{}
    case B.Hub{+y0}:
      Unit{}
    case B.Cross{+y0}:
      Unit{}
    case B.Span{+y0, +y1, +y2, +y3, +y4}:
      Unit{}
    case B.Gate{+y0, +y1, +y2}:
      Empty.absurd(Mo.Sound(Some{B.Gate{y0, y1, y2}}, Some{B.Still{}}), A.false_true(f))
    case B.Lifter{+y0, +y1, +y2}:
      Unit{}
    case B.Stack{+y0, +y1, +y2}:
      Unit{}
    case B.Sink{}:
      Unit{}
    case B.Fixed{}:
      Unit{}

def still_same(p: B.Part, +c: B.Cell, +d: B.Cell, +f: M.Yes(is_still(p)), +a: Mo.Alike(p, c, d)) -> {c == d : B.Cell}:
  match p:
    case B.Track{y0, y1, y2, y3, y4}:
      a
    case B.Oven{y0, y1, y2, y3}:
      a
    case B.Hub{y0}:
      a
    case B.Cross{y0}:
      a
    case B.Span{y0, y1, y2, y3, y4}:
      a
    case B.Gate{y0, y1, y2}:
      Empty.absurd({c == d : B.Cell}, A.false_true(f))
    case B.Lifter{y0, y1, y2}:
      a
    case B.Stack{y0, y1, y2}:
      a
    case B.Sink{}:
      a
    case B.Fixed{}:
      a

# ---- Gates hold flip bits ----

def sound_at(+t: M.Timing, +b: N.Beat, s: Spot, +p: B.Part, +f: Fit(t, kind(s), p)) -> Mo.Sound(Some{p}, Some{cell(b, s)}):
  match s:
    case OnStove{+x}:
      %Equal.sym(B.Part, p, oven(t, near_of(p)), f) : Mo.Sound(Some{_}, Some{cell(b, OnStove{x})})
      Unit{}
    case OnEnd{+x}:
      %Equal.sym(B.Part, p, end_part(open_of(p), near_of(p)), f) : Mo.Sound(Some{_}, Some{cell(b, OnEnd{x})})
      Unit{}
    case OnLink{+x}:
      %Equal.sym(B.Part, p, link_part(way_of(p), open_of(p), near_of(p)), f) : Mo.Sound(Some{_}, Some{cell(b, OnLink{x})})
      Unit{}
    case OnSlab{+x}:
      %Equal.sym(B.Part, p, road(rot_of(p), front_of(p)), f) : Mo.Sound(Some{_}, Some{cell(b, OnSlab{x})})
      Unit{}
    case OnClaw{+x}:
      sound_claw(t, c_item(x), p, cell(b, OnClaw{x}), f)
    case OnGate{+f1}:
      %Equal.sym(B.Part, p, B.Gate{valve_of(p), item_of(p), four_of(p)}, f) : Mo.Sound(Some{_}, Some{cell(b, OnGate{f1})})
      Unit{}
    case OnBare{+n}:
      %Equal.sym(B.Part, p, road(rot_of(p), front_of(p)), f) : Mo.Sound(Some{_}, Some{cell(b, OnBare{n})})
      Unit{}
    case OnStill{}:
      sound_still(p, f)

def valves_at(+t: M.Timing, +b: N.Beat, zs: +List<Spot>, ps: +List<B.Part>, +f: Fits(t, kinds(zs), ps)) -> Mo.Valves(ps, cells(b, zs)):
  match zs ps:
    case Nil{} Nil{}:
      Unit{}
    case Con{+s, +r} Con{+p, +q}:
      (sound_at(t, b, s, p, M.fst(Fit(t, kind(s), p), Fits(t, kinds(r), q), f)), valves_at(t, b, r, q, M.snd(Fit(t, kind(s), p), Fits(t, kinds(r), q), f)))
    case Nil{} Con{+p, +q}:
      Empty.absurd(Mo.Valves(Con{p, q}, Nil{}), f)
    case Con{+s, +r} Nil{}:
      Unit{}

# ---- Flips ----

# The same but for the gates' flip bits.
def Same(x: Spot, y: Spot) -> Data:
  match x:
    case OnGate{f}:
      {AGate{} == kind(y) : Role}
    case +o:
      {o == y : Spot}

def Flat(xs: +List<Spot>, ys: +List<Spot>) -> Data:
  match xs ys:
    case Nil{} Nil{}:
      Unit
    case Con{x, xs} Con{y, ys}:
      M.Both(Same(x, y), Flat(xs, ys))
    case _ _:
      Empty

def is_gate(s: Spot) -> Bool:
  match s:
    case OnGate{f}:
      True{}
    case o:
      False{}

def same_refl(x: Spot) -> Same(x, x):
  match x:
    case OnStove{x}:
      {==}
    case OnEnd{x}:
      {==}
    case OnLink{x}:
      {==}
    case OnSlab{x}:
      {==}
    case OnClaw{x}:
      {==}
    case OnGate{f1}:
      {==}
    case OnBare{n}:
      {==}
    case OnStill{}:
      {==}

def flat_refl(xs: +List<Spot>) -> Flat(xs, xs):
  match xs:
    case Nil{}:
      Unit{}
    case Con{x, r}:
      (same_refl(x), flat_refl(r))

def same_eq(x: Spot, +y: Spot, +h: Same(x, y), +n: M.No(is_gate(x))) -> {x == y : Spot}:
  match x:
    case OnStove{+x}:
      h
    case OnEnd{+x}:
      h
    case OnLink{+x}:
      h
    case OnSlab{+x}:
      h
    case OnClaw{+x}:
      h
    case OnGate{+f1}:
      Empty.absurd({OnGate{f1} == y : Spot}, A.true_false(n))
    case OnBare{+n}:
      h
    case OnStill{}:
      h

def same_kind(x: Spot, +y: Spot, +h: Same(x, y)) -> {kind(x) == kind(y) : Role}:
  match x:
    case OnStove{+x}:
      Equal.cong(Spot, Role, z => kind(z), OnStove{x}, y, h)
    case OnEnd{+x}:
      Equal.cong(Spot, Role, z => kind(z), OnEnd{x}, y, h)
    case OnLink{+x}:
      Equal.cong(Spot, Role, z => kind(z), OnLink{x}, y, h)
    case OnSlab{+x}:
      Equal.cong(Spot, Role, z => kind(z), OnSlab{x}, y, h)
    case OnClaw{+x}:
      Equal.cong(Spot, Role, z => kind(z), OnClaw{x}, y, h)
    case OnGate{+f1}:
      h
    case OnBare{+n}:
      Equal.cong(Spot, Role, z => kind(z), OnBare{n}, y, h)
    case OnStill{}:
      Equal.cong(Spot, Role, z => kind(z), OnStill{}, y, h)

def flat_kinds(xs: +List<Spot>, ys: +List<Spot>, +h: Flat(xs, ys)) -> {kinds(xs) == kinds(ys) : +List<Role>}:
  match xs ys:
    case Nil{} Nil{}:
      {==}
    case Con{+x, +r} Con{+y, +s}:
      %same_kind(x, y, M.fst(Same(x, y), Flat(r, s), h)) : {kind(x) <> kinds(r) == _ <> kinds(s) : +List<Role>}
      Equal.cong(+List<Role>, +List<Role>, z => kind(x) <> z, kinds(r), kinds(s), flat_kinds(r, s, M.snd(Same(x, y), Flat(r, s), h)))
    case Nil{} Con{+y, +s}:
      Empty.absurd({kinds(Nil{}) == kinds(Con{y, s}) : +List<Role>}, h)
    case Con{+x, +r} Nil{}:
      Empty.absurd({kinds(Con{x, r}) == kinds(Nil{}) : +List<Role>}, h)

# No other block changes.
law flat_get:
  for xs: +List<Spot>
  for ys: +List<Spot>
  for i: Nat
  for +x: Spot
  for +h: Flat(xs, ys)
  for +e: {get(xs, i) == Some{x} : Maybe<&2, Spot>}
  for +n: M.No(is_gate(x))
  {get(ys, i) == Some{x} : Maybe<&2, Spot>}

def flat_get(xs, ys, i, x, h, e, n):
  match xs ys i:
    case Nil{} +ys 0n:
      Empty.absurd({get(ys, 0n) == Some{x} : Maybe<&2, Spot>}, none_some(~Spot, x, e))
    case Nil{} +ys 1n++j:
      Empty.absurd({get(ys, 1n+j) == Some{x} : Maybe<&2, Spot>}, none_some(~Spot, x, e))
    case Con{x1, r} Nil{} +i:
      Empty.absurd({get(Nil{}, i) == Some{x} : Maybe<&2, Spot>}, h)
    case Con{+a, +r} Con{+y, +s} 0n:
      +q = {spot_eq(a, x, e) : {a == x : Spot}}
      %Equal.sym(Spot, y, x, Equal.sym(Spot, x, y, same_eq(x, y, (%q : Same(_, y)
        M.fst(Same(a, y), Flat(r, s), h)), n))) : {Some{_} == Some{x} : Maybe<&2, Spot>}
      {==}
    case Con{+a, +r} Con{+y, +s} 1n++j:
      flat_get(r, s, j, x, M.snd(Same(a, y), Flat(r, s), h), e, n)

def flat_set(xs: +List<Spot>, ys: +List<Spot>, i: Nat, +s: Spot, +h: Flat(xs, ys)) -> Flat(set(i, s, xs), set(i, s, ys)):
  match xs ys i:
    case Nil{} Nil{} 0n:
      Unit{}
    case Nil{} Nil{} 1n+j:
      Unit{}
    case Con{+x, +r} Con{+y, +q} 0n:
      (same_refl(s), M.snd(Same(x, y), Flat(r, q), h))
    case Con{+x, +r} Con{+y, +q} 1n++j:
      (M.fst(Same(x, y), Flat(r, q), h), flat_set(r, q, j, s, M.snd(Same(x, y), Flat(r, q), h)))
    case Nil{} Con{+y, +q} +i:
      Empty.absurd(Flat(set(i, s, Nil{}), set(i, s, Con{y, q})), h)
    case Con{+x, +r} Nil{} +i:
      Empty.absurd(Flat(set(i, s, Con{x, r}), set(i, s, Nil{})), h)

# ---- What flips leave ----

def Bits(+d: B.Cell) -> Data:
  Sigma<&2, &2, B.Sides, +f => {flips(f) == d : B.Cell}>

def bits(d: B.Cell, +h: Mo.Sound(Some{B.Gate{B.Sort{}, None{}, B.Four{None{}, None{}, None{}, None{}}}}, Some{d})) -> Bits(d):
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

def Turned1(+b: N.Beat, +s: Spot, +d: B.Cell) -> Data:
  Sigma<&2, &2, Spot, +y => M.Both(Same(s, y), {cell(b, y) == d : B.Cell})>

def gate_bits(+p: B.Part, +g: {p == B.Gate{valve_of(p), item_of(p), four_of(p)} : B.Part}, +c: B.Cell, +d: B.Cell, +a: Mo.Alike(p, c, d)) -> Bits(d):
  bits(d, gate_sound(valve_of(p), item_of(p), four_of(p), d, M.snd(Mo.Sound(Some{B.Gate{valve_of(p), item_of(p), four_of(p)}}, Some{c}), Mo.Sound(Some{B.Gate{valve_of(p), item_of(p), four_of(p)}}, Some{d}),
    (%g : Mo.Alike(_, c, d)
      a))))

def bits_turn(+b: N.Beat, +f: B.Sides, +d: B.Cell, x: Bits(d)) -> Turned1(b, OnGate{f}, d):
  (+g, +e) = x
  (OnGate{g}, ({==}, e))

def turn1(+t: M.Timing, +b: N.Beat, s: Spot, +p: B.Part, +d: B.Cell, +f: Fit(t, kind(s), p), +a: Mo.Alike(p, cell(b, s), d)) -> Turned1(b, s, d):
  match s:
    case OnStove{+x}:
      (OnStove{x}, ({==}, (%f : Mo.Alike(_, cell(b, OnStove{x}), d)
        a)))
    case OnEnd{+x}:
      (OnEnd{x}, ({==}, (%f : Mo.Alike(_, cell(b, OnEnd{x}), d)
        a)))
    case OnLink{+x}:
      (OnLink{x}, ({==}, (%f : Mo.Alike(_, cell(b, OnLink{x}), d)
        a)))
    case OnSlab{+x}:
      (OnSlab{x}, ({==}, (%f : Mo.Alike(_, cell(b, OnSlab{x}), d)
        a)))
    case OnClaw{+x}:
      (OnClaw{x}, ({==}, claw_same(t, c_item(x), p, cell(b, OnClaw{x}), d, f, a)))
    case OnGate{+f1}:
      bits_turn(b, f1, d, gate_bits(p, f, flips(f1), d, a))
    case OnBare{+n}:
      (OnBare{n}, ({==}, (%f : Mo.Alike(_, cell(b, OnBare{n}), d)
        a)))
    case OnStill{}:
      (OnStill{}, ({==}, still_same(p, B.Still{}, d, f, a)))

def Turned(+b: N.Beat, +zs: +List<Spot>, +ds: +List<B.Cell>) -> Data:
  Sigma<&2, &2, +List<Spot>, +ys => M.Both(Flat(zs, ys), {cells(b, ys) == ds : +List<B.Cell>})>

def turned_con(+b: N.Beat, +s: Spot, +r: +List<Spot>, +d: B.Cell, +q: +List<B.Cell>, x: Turned1(b, s, d), y: Turned(b, r, q)) -> Turned(b, s <> r, d <> q):
  (+s1, x1) = x
  (+h, +e) = x1
  (+r1, y1) = y
  (+g, +u) = y1
  (s1 <> r1, ((h, g),
    (%e : {cell(b, s1) <> cells(b, r1) == _ <> q : +List<B.Cell>}
     %u : {cell(b, s1) <> cells(b, r1) == cell(b, s1) <> _ : +List<B.Cell>}
     {==})))

# After flips the print is in a state that is the same but for the flips.
law turned:
  for +t: M.Timing
  for +b: N.Beat
  for zs: +List<Spot>
  for ps: +List<B.Part>
  for ds: +List<B.Cell>
  for +f: Fits(t, kinds(zs), ps)
  for +h: Mo.Flipped(ps, cells(b, zs), ds)
  Turned(b, zs, ds)

def turned(t, b, zs, ps, ds, f, h):
  match zs ps ds:
    case Nil{} Nil{} +ds:
      (Nil{}, (Unit{}, h))
    case Con{+s, +r} Con{+p, +q} Con{+d, +e}:
      turned_con(b, s, r, d, e, turn1(t, b, s, p, d, M.fst(Fit(t, kind(s), p), Fits(t, kinds(r), q), f), M.fst(Mo.Alike(p, cell(b, s), d), Mo.Flipped(q, cells(b, r), e), h)),
        turned(t, b, r, q, e, M.snd(Fit(t, kind(s), p), Fits(t, kinds(r), q), f), M.snd(Mo.Alike(p, cell(b, s), d), Mo.Flipped(q, cells(b, r), e), h)))
    case Con{+s, +r} Con{+p, +q} Nil{}:
      Empty.absurd(Turned(b, Con{s, r}, Nil{}), h)
    case Nil{} Con{+p, +q} +ds:
      Empty.absurd(Turned(b, Nil{}, ds), f)
    case Con{+s, +r} Nil{} +ds:
      Empty.absurd(Turned(b, Con{s, r}, ds), f)
