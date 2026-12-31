import Base
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./LastCanon.bend as K
import ./LastFast.bend as F
import ./Machine.bend as M

# LastCanon with the turn bits of gates and sorters open as well, each on its own, and a run that ends as soon as coal or sand lies on
# the belt behind an outlet. As light as LastCanon.

# ---- The turn bits of sorters and gates ----
# The rotation stored with a sorter or gate sets two of its turn bits (Blocks.flips_of). Each on its own, so that a run can leave
# those open that it never asks for.

def lo(r: Game.Rot) -> Bool:
  match r:
    case Game.East{}:
      False{}
    case Game.North{}:
      True{}
    case Game.West{}:
      False{}
    case Game.South{}:
      True{}

def hi(r: Game.Rot) -> Bool:
  match r:
    case Game.East{}:
      False{}
    case Game.North{}:
      False{}
    case Game.West{}:
      True{}
    case Game.South{}:
      True{}

type Bits is Data:
  Bits{e: Bool, n: Bool}

def bits_of(t: B.Tile) -> Bits:
  match t:
    case B.Tile{b, x, y, +r, i, to, ls}:
      Bits{lo(r), hi(r)}

def bits_all(ts: +List<B.Tile>) -> +List<Bits>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      bits_of(t) <> bits_all(r)

def turned(b: Bits) -> B.Cell:
  match b:
    case Bits{e, n}:
      B.Flips{e, n, False{}, False{}}

def turned_is(r: Game.Rot) -> {B.flips_of(r) == B.Flips{lo(r), hi(r), False{}, False{}} : B.Cell}:
  match r:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

# As Blocks.fresh, with those bits.
def new_cell(b: B.Block, +rot: Game.Rot, +ws: +List<B.Way>, +used: +List<Nat>, +q: Bits) -> B.Cell:
  match b:
    case B.Sorter{}:
      turned(q)
    case B.Inverted{}:
      turned(q)
    case B.Overflow{}:
      turned(q)
    case B.Underflow{}:
      turned(q)
    case o:
      B.fresh(o, rot, ws, used)

def new_same(b: B.Block, +rot: Game.Rot, +ws: +List<B.Way>, +used: +List<Nat>) -> {B.fresh(b, rot, ws, used) == new_cell(b, rot, ws, used, Bits{lo(rot), hi(rot)}) : B.Cell}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      turned_is(rot)
    case B.Inverted{}:
      turned_is(rot)
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      turned_is(rot)
    case B.Underflow{}:
      turned_is(rot)
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def bits_at(qs: +List<Bits>) -> Bits:
  match qs:
    case Nil{}:
      Bits{False{}, False{}}
    case Con{q, r}:
      q

def bits_on(qs: +List<Bits>) -> +List<Bits>:
  match qs:
    case Nil{}:
      Nil{}
    case Con{q, r}:
      r

def cells(ts: +List<B.Tile>, +qs: +List<Bits>, +k: Nat, +ps: +List<B.Tile>, +orders: +List<B.Row>, +used: +List<B.Row>) -> +List<B.Cell>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{+t, r}:
      new_cell(B.block_of(t), B.rot_of(t), B.permute(B.row_at(orders, k), B.near(ps, 0n, t)), B.row_at(used, k), bits_at(qs)) <> cells(r, bits_on(qs), 1n+k, ps, orders, used)

def cells_same(ts: +List<B.Tile>, +k: Nat, +ps: +List<B.Tile>, +orders: +List<B.Row>, +used: +List<B.Row>) -> {B.cells(ts, k, ps, orders, used) == cells(ts, bits_all(ts), k, ps, orders, used) : +List<B.Cell>}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, +rot, +i, +to, +ls}, +r}:
      +t = {B.Tile{b, x, y, rot, i, to, ls} : B.Tile}
      +ws = B.permute(B.row_at(orders, k), B.near(ps, 0n, t))
      %new_same(b, rot, ws, B.row_at(used, k)) : {B.cells(t <> r, k, ps, orders, used) == _ <> cells(r, bits_all(r), 1n+k, ps, orders, used) : +List<B.Cell>}
      %cells_same(r, 1n+k, ps, orders, used) : {B.cells(t <> r, k, ps, orders, used) == B.fresh(b, rot, ws, B.row_at(used, k)) <> _ : +List<B.Cell>}
      {==}

# As Blocks.start, with those bits.
def begin(s: B.Site, +qs: +List<Bits>, luck: B.Luck) -> B.State:
  match s:
    case B.Site{+places, feeds, nodes, own}:
      match luck:
        case B.Luck{orders, used}:
          B.State{cells(places, qs, 0n, places, orders, used), B.order(places, 0n), B.zeros(feeds), 0n, False{}, False{}}

def site_bits(s: B.Site) -> +List<Bits>:
  match s:
    case B.Site{places, feeds, nodes, own}:
      bits_all(places)

def begin_is(s: B.Site, l: B.Luck) -> {B.start(s, l, False{}) == begin(s, site_bits(s), l) : B.State}:
  match s l:
    case B.Site{+places, +feeds, +nodes, +own} B.Luck{+orders, +used}:
      Equal.cong(+List<B.Cell>, B.State, z => B.State{z, B.order(places, 0n), B.zeros(feeds), 0n, False{}, False{}}, B.cells(places, 0n, places, orders, used), cells(places, bits_all(places), 0n, places, orders, used), cells_same(places, 0n, places, orders, used))

# The print at the start, with that power and those turn bits.
def poised(+d: B.Design, +on: +List<Bool>, +qs: +List<Bits>, +l: B.Luck) -> B.Live:
  B.Live{K.wired(B.site(d), on, l), begin(B.site(d), qs, l)}

law poised_is:
  for +d: B.Design
  for +on: +List<Bool>
  for +l: B.Luck
  for +ok: M.Yes(K.stands(d, l))
  for +lit: {K.lights(B.site(d)) == on : +List<Bool>}
  {B.init(B.Job{d, M.Nominal{}, l}) == poised(d, on, site_bits(B.site(d)), l) : B.Live}

def poised_is(d, on, l, ok, lit):
  +a = B.all_modelled(B.tiles_of(d)) && B.apart(B.places_of(B.site(d)))
  +c = Bool.not(B.dock_short(B.site(d), l))
  +s = B.site(d)
  K.begun_on(d, l, s, on, K.wired(s, on, l), begin(s, site_bits(s), l), {==}, M.left(a, c, ok), K.no_true(B.dock_short(s, l), M.right(a, c, ok)), lit, {==}, begin_is(s, l))

# ---- A run that ends with coal or sand on a belt that faces the outside's sink ----

# The first item is coal or sand and has gone one step: every item an outlet gets from behind is seen so at the end of its first tick.
def raw_here(a: M.Item, p: U32) -> Bool:
  B.is_input(a) && U32.is_eq(p, 18790482)

def raw_first(l: M.Load) -> Bool:
  match l:
    case M.Empty{}:
      False{}
    case M.One{a, p}:
      raw_here(a, p)
    case M.Two{a, p, b, q}:
      raw_here(a, p)
    case M.Three{a, p, b, q, c, r}:
      raw_here(a, p)

def raw_cell(c: Maybe<&2, B.Cell>) -> Bool:
  match c:
    case Some{B.Belt{load, low, nap}}:
      Nat.is_eq(nap, 0n) && raw_first(load)
    case o:
      False{}

def sink_at(p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case Some{B.Sink{}}:
      True{}
    case o:
      False{}

# The outside's belt behind an outlet.
def last_belt(p: Maybe<&2, B.Part>, +parts: +List<B.Part>) -> Bool:
  match p:
    case Some{B.Track{speed, armored, rot, front, aligned}}:
      U32.is_eq(speed, 18790482) && (Bool.not(aligned) && sink_at(B.part_at(parts, front)))
    case o:
      False{}

def soaked(+o: Nat, x: B.Live) -> Bool:
  match x:
    case B.Live{B.Plant{+parts, feeds}, B.State{+cells, order, levels, clock, warm, fault}}:
      last_belt(List.get(&2, B.Part, parts, o), parts) && (raw_cell(List.get(&2, B.Cell, cells, o)) && B.has_nat(order, o))

# After n ticks from x the belt o has it.
def Soaks(+x: B.Live) -> Type:
  &n:Nat -> &o:Nat -> M.Yes(soaked(o, C.run(~B.Live, ~B.step, n, x)))

# Seen with the run that stays quick when some of the state is open (LastFast).
law soaks_fast:
  for +n: Nat
  for +o: Nat
  for +parts: +List<B.Part>
  for +feeds: +List<B.Feed>
  for +s: B.State
  for h: M.Yes(soaked(o, B.Live{B.Plant{parts, feeds}, F.fast(n, parts, feeds, s)}))
  Soaks(B.Live{B.Plant{parts, feeds}, s})

def soaks_fast(n, o, parts, feeds, s, h):
  +x = {B.Live{B.Plant{parts, feeds}, s} : B.Live}
  (n, (o, (%Equal.sym(B.Live, C.run(~B.Live, ~B.step, n, x), B.Live{B.Plant{parts, feeds}, F.fast(n, parts, feeds, s)}, F.fast_is(n, parts, feeds, s)) : M.Yes(soaked(o, _))
    h)))
