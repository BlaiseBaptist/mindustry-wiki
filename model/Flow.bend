import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Repeat.bend as Rep

# Item flow under the port rules, from the tick model in Ports.bend.
#
# Every part of a plant gets an Info. `sound` is a decidable check that the
# infos agree with the plant. For sound infos each tick keeps every cell
# `clean` and pays for all delivered silicon out of a potential that grows by
# at most one per counted smelter and tick (`tick_keeps`, `pays`).

# ---- The craft counter ----

# Under Nominal timing a smelter's progress is a whole number of ticks, 0 to 39.
def choose(hit: Bool, j: Nat, rest: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match hit:
    case True{}:
      Some{j}
    case False{}:
      rest

def tick_from(fuel: Nat, +j: Nat, +x: U32) -> Maybe<&2, Nat>:
  match fuel:
    case 0n:
      None{}
    case 1n+f:
      choose(U32.is_eq(x, U32.from_nat(j)), j, tick_from(f, 1n+j, x))

def tick_of(+x: U32) -> Maybe<&2, Nat>:
  tick_from(40n, 0n, x)

def unwrap(m: Maybe<&2, Nat>) -> Nat:
  match m:
    case Some{j}:
      j
    case None{}:
      0n

def ticks(+x: U32) -> Nat:
  unwrap(tick_of(x))

def is_some(m: Maybe<&2, Nat>) -> Type:
  match m:
    case None{}:
      Empty
    case Some{j}:
      Unit

def none_some(-j: Nat, e: {None{} == Some{j} : Maybe<&2, Nat>}) -> Empty:
  %Equal.sym(Maybe<&2, Nat>, None{}, Some{j}, e) : is_some(_)
  Unit{}

def some_inj(-a: Nat, -b: Nat, e: {Some{a} == Some{b} : Maybe<&2, Nat>}) -> {a == b : Nat}:
  Equal.cong(Maybe<&2, Nat>, Nat, m => unwrap(m), Some{a}, Some{b}, e)

def Ticked(+x: U32, +j: Nat, +n: Nat) -> Data:
  M.Both({x == U32.from_nat(j) : U32}, I.covers(1n+j, n))

def ticked_shift(+x: U32, -j: Nat, +f: Nat, +j0: Nat, t: Ticked(x, j, Nat.add(f, 1n+j0))) ->
    Ticked(x, j, Nat.add(1n+f, j0)):
  (a, b) = t
  (a, (%A.add_succ(f, j0) : I.covers(1n+j, _); b))

def choose_sound(hit: Bool, +j0: Nat, +x: U32, -j: Nat, -rest: Maybe<&2, Nat>, +f: Nat,
  eh: {U32.is_eq(x, U32.from_nat(j0)) == hit : Bool},
  e: {choose(hit, j0, rest) == Some{j} : Maybe<&2, Nat>},
  ih: {rest == Some{j} : Maybe<&2, Nat>} -> Ticked(x, j, Nat.add(f, 1n+j0))) ->
    Ticked(x, j, Nat.add(1n+f, j0)):
  match hit:
    case True{}:
      %some_inj(j0, j, e) : Ticked(x, _, Nat.add(1n+f, j0))
      (M.u32_sound(x, U32.from_nat(j0), eh), I.prepend(j0, f, j0, Rep.le_refl(j0)))
    case False{}:
      ticked_shift(x, j, f, j0, ih(e))

def from_sound(fuel: Nat, +j0: Nat, +x: U32, -j: Nat,
  e: {tick_from(fuel, j0, x) == Some{j} : Maybe<&2, Nat>}) -> Ticked(x, j, Nat.add(fuel, j0)):
  match fuel:
    case 0n:
      Empty.absurd(Ticked(x, j, j0), none_some(j, e))
    case 1n++f:
      choose_sound(U32.is_eq(x, U32.from_nat(j0)), j0, x, j, tick_from(f, 1n+j0, x), f, {==}, e,
        r => from_sound(f, 1n+j0, x, j, r))

# A progress that tick_of reads as j is j, and j is at most 39.
def tick_sound(+x: U32, -j: Nat, e: {tick_of(x) == Some{j} : Maybe<&2, Nat>}) -> Ticked(x, j, 40n):
  from_sound(40n, 0n, x, j, e)

# One update at progress x = j: either it is still unfinished and reads j + 1,
# or j is 39, the craft ends and the progress is 0 again.
def Step(+x: U32, +j: Nat) -> Type:
  M.Both(M.Yes(U32.is_lt(M.rounded((x + 1 : U32)), 40)),
      {tick_of(M.within(M.rounded((x + 1 : U32)))) == Some{1n+j} : Maybe<&2, Nat>}) |
    M.Both({j == 39n : Nat}, M.Both(M.No(U32.is_lt(M.rounded((x + 1 : U32)), 40)),
      {tick_of(M.within((M.rounded((x + 1 : U32)) - 40 : U32))) == Some{0n} : Maybe<&2, Nat>}))

def table(j: Nat, le: I.covers(j, 39n)) -> Step(U32.from_nat(j), j):
  match j:
    case 0n:
      Inl{({==}, {==})}
    case 1n:
      Inl{({==}, {==})}
    case 2n:
      Inl{({==}, {==})}
    case 3n:
      Inl{({==}, {==})}
    case 4n:
      Inl{({==}, {==})}
    case 5n:
      Inl{({==}, {==})}
    case 6n:
      Inl{({==}, {==})}
    case 7n:
      Inl{({==}, {==})}
    case 8n:
      Inl{({==}, {==})}
    case 9n:
      Inl{({==}, {==})}
    case 10n:
      Inl{({==}, {==})}
    case 11n:
      Inl{({==}, {==})}
    case 12n:
      Inl{({==}, {==})}
    case 13n:
      Inl{({==}, {==})}
    case 14n:
      Inl{({==}, {==})}
    case 15n:
      Inl{({==}, {==})}
    case 16n:
      Inl{({==}, {==})}
    case 17n:
      Inl{({==}, {==})}
    case 18n:
      Inl{({==}, {==})}
    case 19n:
      Inl{({==}, {==})}
    case 20n:
      Inl{({==}, {==})}
    case 21n:
      Inl{({==}, {==})}
    case 22n:
      Inl{({==}, {==})}
    case 23n:
      Inl{({==}, {==})}
    case 24n:
      Inl{({==}, {==})}
    case 25n:
      Inl{({==}, {==})}
    case 26n:
      Inl{({==}, {==})}
    case 27n:
      Inl{({==}, {==})}
    case 28n:
      Inl{({==}, {==})}
    case 29n:
      Inl{({==}, {==})}
    case 30n:
      Inl{({==}, {==})}
    case 31n:
      Inl{({==}, {==})}
    case 32n:
      Inl{({==}, {==})}
    case 33n:
      Inl{({==}, {==})}
    case 34n:
      Inl{({==}, {==})}
    case 35n:
      Inl{({==}, {==})}
    case 36n:
      Inl{({==}, {==})}
    case 37n:
      Inl{({==}, {==})}
    case 38n:
      Inl{({==}, {==})}
    case 39n:
      Inr{({==}, ({==}, {==}))}
    case 40n+k:
      match le:

# ---- Infos ----

# What a part may hold and what its silicon is worth.
# Lane: a belt. nocoal, nosand: it never holds that item. open: its silicon
#   counts (40 each); a belt that is not open never gives silicon to an open one.
# Core: a smelter. nocoal, nosand: its buffer of that item stays empty.
#   live: it may craft; otherwise it never holds silicon. mine: it is counted:
#   its silicon and progress are part of the potential.
# Rest: a node, or anything that never updates and takes nothing.
type Info is Data:
  Lane{nocoal: Bool, nosand: Bool, open: Bool}
  Core{nocoal: Bool, nosand: Bool, live: Bool, mine: Bool}
  Rest{}

def allowed(nc: Bool, ns: Bool, item: M.Item) -> Bool:
  match item:
    case M.Coal{}:
      Bool.not(nc)
    case M.Sand{}:
      Bool.not(ns)
    case M.Silicon{}:
      True{}

def worth(o: Bool, item: M.Item) -> Nat:
  match o:
    case False{}:
      0n
    case True{}:
      match item:
        case M.Silicon{}:
          40n
        case x:
          0n

def load_ok(+nc: Bool, +ns: Bool, l: M.Load) -> Bool:
  match l:
    case M.Empty{}:
      True{}
    case M.One{a, p}:
      allowed(nc, ns, a) && True{}
    case M.Two{a, p, b, q}:
      allowed(nc, ns, a) && (allowed(nc, ns, b) && True{})
    case M.Three{a, p, b, q, c, r}:
      allowed(nc, ns, a) && (allowed(nc, ns, b) && (allowed(nc, ns, c) && True{}))

def load_worth(+o: Bool, l: M.Load) -> Nat:
  match l:
    case M.Empty{}:
      0n
    case M.One{a, p}:
      Nat.add(worth(o, a), 0n)
    case M.Two{a, p, b, q}:
      Nat.add(worth(o, a), Nat.add(worth(o, b), 0n))
    case M.Three{a, p, b, q, c, r}:
      Nat.add(worth(o, a), Nat.add(worth(o, b), Nat.add(worth(o, c), 0n)))

def none_if(b: Bool, n: Nat) -> Bool:
  match b:
    case True{}:
      Nat.is_eq(n, 0n)
    case False{}:
      True{}

def clean(f: Info, c: M.Cell) -> Bool:
  match f c:
    case Lane{nc, ns, o} M.Belt{load, low, nap}:
      load_ok(nc, ns, load)
    case Core{nc, ns, live, mine} M.Smelt{coal, sand, made, progress, turn}:
      none_if(nc, coal) && (none_if(ns, sand) && (none_if(Bool.not(live), made) &&
        Maybe.is_some(&2, Nat, tick_of(progress))))
    case Rest{} M.Still{}:
      True{}
    case _ _:
      False{}

def stock(mine: Bool, made: Nat, +progress: U32) -> Nat:
  match mine:
    case False{}:
      0n
    case True{}:
      Nat.add(Nat.mul(made, 40n), ticks(progress))

# The potential of one cell.
def psi(f: Info, c: M.Cell) -> Nat:
  match f c:
    case Lane{nc, ns, o} M.Belt{load, low, nap}:
      load_worth(o, load)
    case Core{nc, ns, live, mine} M.Smelt{coal, sand, made, progress, turn}:
      stock(mine, made, progress)
    case _ _:
      0n

# 1 for a counted smelter.
def kappa(f: Info) -> Nat:
  match f:
    case Core{nc, ns, live, mine}:
      M.ones(mine)
    case o:
      0n

def psi_of(f: Maybe<&2, Info>, c: M.Cell) -> Nat:
  match f:
    case None{}:
      0n
    case Some{g}:
      psi(g, c)

def kappa_of(f: Maybe<&2, Info>) -> Nat:
  match f:
    case None{}:
      0n
    case Some{g}:
      kappa(g)

def InfoOk(f: Maybe<&2, Info>, c: M.Cell) -> Data:
  match f:
    case None{}:
      Unit
    case Some{g}:
      M.Yes(clean(g, c))

def info_at(infos: +List<Info>, i: Nat) -> Maybe<&2, Info>:
  List.get(&2, Info, infos, i)

# Every cell that has an info is clean.
def Clean(infos: +List<Info>, cells: +List<M.Cell>) -> Data:
  match infos cells:
    case Con{f, fs} Con{c, cs}:
      M.Both(M.Yes(clean(f, c)), Clean(fs, cs))
    case _ _:
      Unit

# The potential of all cells but the one at hole.
def pex(infos: +List<Info>, cells: +List<M.Cell>, hole: Maybe<&2, Nat>) -> Nat:
  match infos cells hole:
    case Con{f, fs} Con{c, cs} None{}:
      Nat.add(psi(f, c), pex(fs, cs, None{}))
    case Con{f, fs} Con{c, cs} Some{0n}:
      pex(fs, cs, None{})
    case Con{f, fs} Con{c, cs} Some{1n+j}:
      Nat.add(psi(f, c), pex(fs, cs, Some{j}))
    case _ _ _:
      0n

# Counted smelters among the entries of an update order.
def cnt(+infos: +List<Info>, xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{i, t}:
      Nat.add(kappa_of(info_at(infos, i)), cnt(infos, t))

# hand: worth taken off a cell and not yet put down. px: the cells.
def total(hand: Nat, px: Nat, sold: Nat, c: Nat) -> Nat:
  Nat.add(hand, Nat.add(px, Nat.add(Nat.mul(sold, 40n), c)))

# A tick in progress. b1 bounds the potential, the silicon sold this tick and
# the counted smelters still to update; b2 bounds the counted smelters in the
# order, with e for the one being updated.
def Hole(+infos: +List<Info>, hole: Maybe<&2, Nat>, hand: Nat, e: Nat, b1: Nat, b2: Nat, w: M.Work) -> Data:
  match w:
    case M.Work{+cells, done, +todo, sold, wrong, lost}:
      M.Both(Clean(infos, cells),
        M.Both(I.covers(total(hand, pex(infos, cells, hole), sold, cnt(infos, todo)), b1),
          I.covers(Nat.add(e, Nat.add(cnt(infos, done), cnt(infos, todo))), b2)))

def MaybeHole(+infos: +List<Info>, hole: Maybe<&2, Nat>, hand: Nat, e: Nat, b1: Nat, b2: Nat,
  o: Maybe<&2, M.Work>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{w}:
      Hole(infos, hole, hand, e, b1, b2, w)

# ---- Lists ----

def MaybeOk(f: Maybe<&2, Info>, o: Maybe<&2, M.Cell>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{c}:
      InfoOk(f, c)

def none_ok(o: Maybe<&2, M.Cell>) -> MaybeOk(None{}, o):
  match o:
    case None{}:
      Unit{}
    case Some{c}:
      Unit{}

def clean_get(infos: +List<Info>, cells: +List<M.Cell>, i: Nat, ok: Clean(infos, cells)) ->
    MaybeOk(info_at(infos, i), M.look(cells, i)):
  match infos cells i:
    case Nil{} cs i:
      none_ok(M.look(cs, i))
    case Con{f, fs} Nil{} i:
      Unit{}
    case Con{f, fs} Con{c, cs} 0n:
      (x, rest) = ok
      x
    case Con{f, fs} Con{c, cs} 1n+j:
      (x, rest) = ok
      clean_get(fs, cs, j, rest)

def clean_set(infos: +List<Info>, cells: +List<M.Cell>, i: Nat, -c: M.Cell, ok: Clean(infos, cells),
  new: InfoOk(info_at(infos, i), c)) -> Clean(infos, M.put(cells, i, c)):
  match infos cells i:
    case Nil{} cs i:
      Unit{}
    case Con{f, fs} Nil{} i:
      Unit{}
    case Con{f, fs} Con{h, cs} 0n:
      (x, rest) = ok
      (new, rest)
    case Con{f, fs} Con{h, cs} 1n+j:
      (x, rest) = ok
      (x, clean_set(fs, cs, j, c, rest, new))

def cell_or(m: Maybe<&2, M.Cell>) -> M.Cell:
  match m:
    case None{}:
      M.Still{}
    case Some{c}:
      c

def some_cell(-a: M.Cell, -b: M.Cell, e: {Some{a} == Some{b} : Maybe<&2, M.Cell>}) -> {b == a : M.Cell}:
  Equal.sym(M.Cell, a, b, Equal.cong(Maybe<&2, M.Cell>, M.Cell, m => cell_or(m), Some{a}, Some{b}, e))

# Replacing a cell by one worth at most d more adds at most d.
def set_le(infos: +List<Info>, cells: +List<M.Cell>, k: Nat, hole: Maybe<&2, Nat>, -c0: M.Cell, +c: M.Cell, +d: Nat,
  at: {M.look(cells, k) == Some{c0} : Maybe<&2, M.Cell>},
  le: I.covers(psi_of(info_at(infos, k), c), Nat.add(d, psi_of(info_at(infos, k), c0)))) ->
    I.covers(pex(infos, M.put(cells, k, c), hole), Nat.add(d, pex(infos, cells, hole))):
  match infos cells k hole:
    case Nil{} cs k hole:
      Unit{}
    case Con{f, fs} Nil{} k hole:
      Unit{}
    case Con{+f, +fs} Con{+h, +cs} 0n None{}:
      %A.add_assoc(d, psi(f, h), pex(fs, cs, None{})) : I.covers(Nat.add(psi(f, c), pex(fs, cs, None{})), _)
      I.combine(psi(f, c), Nat.add(d, psi(f, h)), pex(fs, cs, None{}), pex(fs, cs, None{}),
        (%some_cell(h, c0, at) : I.covers(psi(f, c), Nat.add(d, psi(f, _))); le), Rep.le_refl(pex(fs, cs, None{})))
    case Con{f, +fs} Con{h, +cs} 0n Some{0n}:
      I.prepend(pex(fs, cs, None{}), d, pex(fs, cs, None{}), Rep.le_refl(pex(fs, cs, None{})))
    case Con{+f, +fs} Con{+h, +cs} 0n Some{1n++j}:
      %A.add_assoc(d, psi(f, h), pex(fs, cs, Some{j})) : I.covers(Nat.add(psi(f, c), pex(fs, cs, Some{j})), _)
      I.combine(psi(f, c), Nat.add(d, psi(f, h)), pex(fs, cs, Some{j}), pex(fs, cs, Some{j}),
        (%some_cell(h, c0, at) : I.covers(psi(f, c), Nat.add(d, psi(f, _))); le), Rep.le_refl(pex(fs, cs, Some{j})))
    case Con{+f, +fs} Con{+h, +cs} 1n++m None{}:
      %A.add_left_comm(psi(f, h), d, pex(fs, cs, None{})) :
        I.covers(Nat.add(psi(f, h), pex(fs, M.put(cs, m, c), None{})), _)
      I.combine(psi(f, h), psi(f, h), pex(fs, M.put(cs, m, c), None{}), Nat.add(d, pex(fs, cs, None{})),
        Rep.le_refl(psi(f, h)), set_le(fs, cs, m, None{}, c0, c, d, at, le))
    case Con{f, +fs} Con{h, +cs} 1n++m Some{0n}:
      set_le(fs, cs, m, None{}, c0, c, d, at, le)
    case Con{+f, +fs} Con{+h, +cs} 1n++m Some{1n++j}:
      %A.add_left_comm(psi(f, h), d, pex(fs, cs, Some{j})) :
        I.covers(Nat.add(psi(f, h), pex(fs, M.put(cs, m, c), Some{j})), _)
      I.combine(psi(f, h), psi(f, h), pex(fs, M.put(cs, m, c), Some{j}), Nat.add(d, pex(fs, cs, Some{j})),
        Rep.le_refl(psi(f, h)), set_le(fs, cs, m, Some{j}, c0, c, d, at, le))

# The whole potential covers a cell and the rest.
def open_hole(infos: +List<Info>, cells: +List<M.Cell>, i: Nat, +c0: M.Cell,
  at: {M.look(cells, i) == Some{c0} : Maybe<&2, M.Cell>}) ->
    I.covers(Nat.add(psi_of(info_at(infos, i), c0), pex(infos, cells, Some{i})), pex(infos, cells, None{})):
  match infos cells i:
    case Nil{} cs i:
      Unit{}
    case Con{f, fs} Nil{} i:
      Empty.absurd(I.covers(Nat.add(psi_of(info_at(f <> fs, i), c0), 0n), 0n), M.not_none(c0, at))
    case Con{+f, +fs} Con{+h, +cs} 0n:
      %some_cell(h, c0, at) : I.covers(Nat.add(psi(f, c0), pex(fs, cs, None{})), Nat.add(psi(f, _), pex(fs, cs, None{})))
      Rep.le_refl(Nat.add(psi(f, c0), pex(fs, cs, None{})))
    case Con{+f, +fs} Con{+h, +cs} 1n++j:
      %A.add_left_comm(psi(f, h), psi_of(info_at(fs, j), c0), pex(fs, cs, Some{j})) :
        I.covers(_, Nat.add(psi(f, h), pex(fs, cs, None{})))
      I.combine(psi(f, h), psi(f, h), Nat.add(psi_of(info_at(fs, j), c0), pex(fs, cs, Some{j})), pex(fs, cs, None{}),
        Rep.le_refl(psi(f, h)), open_hole(fs, cs, j, c0, at))

# Putting a cell back.
def close_hole(infos: +List<Info>, cells: +List<M.Cell>, i: Nat, +c: M.Cell) ->
    I.covers(pex(infos, M.put(cells, i, c), None{}), Nat.add(psi_of(info_at(infos, i), c), pex(infos, cells, Some{i}))):
  match infos cells i:
    case Nil{} cs i:
      Unit{}
    case Con{f, fs} Nil{} i:
      Unit{}
    case Con{+f, +fs} Con{h, +cs} 0n:
      Rep.le_refl(Nat.add(psi(f, c), pex(fs, cs, None{})))
    case Con{+f, +fs} Con{+h, +cs} 1n++j:
      %A.add_left_comm(psi(f, h), psi_of(info_at(fs, j), c), pex(fs, cs, Some{j})) :
        I.covers(Nat.add(psi(f, h), pex(fs, M.put(cs, j, c), None{})), _)
      I.combine(psi(f, h), psi(f, h), pex(fs, M.put(cs, j, c), None{}),
        Nat.add(psi_of(info_at(fs, j), c), pex(fs, cs, Some{j})), Rep.le_refl(psi(f, h)), close_hole(fs, cs, j, c))

def assoc_r(+a: Nat, -b: Nat, -c: Nat) -> {Nat.add(a, Nat.add(b, c)) == Nat.add(Nat.add(a, b), c) : Nat}:
  Equal.sym(Nat, Nat.add(Nat.add(a, b), c), Nat.add(a, Nat.add(b, c)), A.add_assoc(a, b, c))

def cnt_rev(+infos: +List<Info>, xs: +List<Nat>, +acc: +List<Nat>) ->
    {cnt(infos, List.reverse.go(&2, Nat, xs, acc)) == Nat.add(cnt(infos, xs), cnt(infos, acc)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +t}:
      %assoc_r(kappa_of(info_at(infos, x)), cnt(infos, t), cnt(infos, acc)) :
        {cnt(infos, List.reverse.go(&2, Nat, t, x <> acc)) == _ : Nat}
      %A.add_left_comm(cnt(infos, t), kappa_of(info_at(infos, x)), cnt(infos, acc)) :
        {cnt(infos, List.reverse.go(&2, Nat, t, x <> acc)) == _ : Nat}
      cnt_rev(infos, t, x <> acc)

def cnt_snoc(+infos: +List<Info>, xs: +List<Nat>, +k: Nat) ->
    {cnt(infos, List.append(&2, Nat, xs, [k])) == Nat.add(cnt(infos, xs), Nat.add(kappa_of(info_at(infos, k)), 0n)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +t}:
      %assoc_r(kappa_of(info_at(infos, x)), cnt(infos, t), Nat.add(kappa_of(info_at(infos, k)), 0n)) :
        {Nat.add(kappa_of(info_at(infos, x)), cnt(infos, List.append(&2, Nat, t, [k]))) == _ : Nat}
      Equal.cong(Nat, Nat, n => Nat.add(kappa_of(info_at(infos, x)), n), cnt(infos, List.append(&2, Nat, t, [k])),
        Nat.add(cnt(infos, t), Nat.add(kappa_of(info_at(infos, k)), 0n)), cnt_snoc(infos, t, k))

# Waking a belt adds no counted smelter to the order.
def cnt_wake(woke: Bool, +infos: +List<Info>, +k: Nat, +todo: +List<Nat>,
  z: {Nat.mul(M.ones(woke), kappa_of(info_at(infos, k))) == 0n : Nat}) ->
    {cnt(infos, todo) == cnt(infos, M.wake(woke, k, todo)) : Nat}:
  match woke:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Nat, cnt(infos, List.append(&2, Nat, todo, [k])),
          Nat.add(cnt(infos, todo), Nat.add(kappa_of(info_at(infos, k)), 0n)), cnt_snoc(infos, todo, k)) :
        {cnt(infos, todo) == _ : Nat}
      %Equal.sym(Nat, Nat.add(kappa_of(info_at(infos, k)), 0n), 0n, z) :
        {cnt(infos, todo) == Nat.add(cnt(infos, todo), _) : Nat}
      Equal.sym(Nat, Nat.add(cnt(infos, todo), 0n), cnt(infos, todo), A.add_zero(cnt(infos, todo)))

def cnt_swap_go(+infos: +List<Info>, t: +List<Nat>, +h: Nat, +acc: +List<Nat>) ->
    {cnt(infos, M.swap.go(t, h, acc)) ==
      Nat.add(cnt(infos, acc), Nat.add(kappa_of(info_at(infos, h)), cnt(infos, t))) : Nat}:
  match t:
    case Nil{}:
      %A.add_left_comm(kappa_of(info_at(infos, h)), cnt(infos, acc), 0n) :
        {Nat.add(kappa_of(info_at(infos, h)), cnt(infos, List.reverse.go(&2, Nat, acc, Nil{}))) == _ : Nat}
      Equal.cong(Nat, Nat, n => Nat.add(kappa_of(info_at(infos, h)), n),
        cnt(infos, List.reverse.go(&2, Nat, acc, Nil{})), Nat.add(cnt(infos, acc), 0n), cnt_rev(infos, acc, Nil{}))
    case Con{+x, +r}:
      %A.add_left_comm(kappa_of(info_at(infos, h)), cnt(infos, acc),
          Nat.add(kappa_of(info_at(infos, x)), cnt(infos, r))) :
        {cnt(infos, M.swap.go(r, x, h <> acc)) == _ : Nat}
      %A.add_assoc(kappa_of(info_at(infos, h)), cnt(infos, acc),
          Nat.add(kappa_of(info_at(infos, x)), cnt(infos, r))) :
        {cnt(infos, M.swap.go(r, x, h <> acc)) == _ : Nat}
      cnt_swap_go(infos, r, x, h <> acc)

def cnt_swap(+infos: +List<Info>, todo: +List<Nat>) -> {cnt(infos, M.swap(todo)) == cnt(infos, todo) : Nat}:
  match todo:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      cnt_swap_go(infos, t, h, Nil{})

# ---- Sums ----

def rest(sold: Nat, c: Nat) -> Nat:
  Nat.add(Nat.mul(sold, 40n), c)

# Worth v leaves the hand; the cells gain at most v.
def total_pass(+v: Nat, +hand: Nat, +px: Nat, +py: Nat, +sold: Nat, +c: Nat, +b: Nat,
  h: I.covers(total(Nat.add(v, hand), px, sold, c), b), le: I.covers(py, Nat.add(v, px))) ->
    I.covers(total(hand, py, sold, c), b):
  Rep.le_trans(total(hand, py, sold, c), total(Nat.add(v, hand), px, sold, c), b,
    (%assoc_r(v, hand, Nat.add(px, rest(sold, c))) : I.covers(total(hand, py, sold, c), _)
     %A.add_left_comm(hand, v, Nat.add(px, rest(sold, c))) : I.covers(total(hand, py, sold, c), _)
     %A.add_assoc(v, px, rest(sold, c)) : I.covers(total(hand, py, sold, c), Nat.add(hand, _))
     I.combine(hand, hand, Nat.add(py, rest(sold, c)), Nat.add(Nat.add(v, px), rest(sold, c)), Rep.le_refl(hand),
       I.combine(py, Nat.add(v, px), rest(sold, c), rest(sold, c), le, Rep.le_refl(rest(sold, c))))), h)

# Worth v >= 40 leaves the hand; one silicon is sold.
def total_sell(+v: Nat, +hand: Nat, +px: Nat, +sold: Nat, +c: Nat, +b: Nat,
  h: I.covers(total(Nat.add(v, hand), px, sold, c), b), le: I.covers(40n, v)) ->
    I.covers(total(hand, px, 1n+sold, c), b):
  Rep.le_trans(total(hand, px, 1n+sold, c), total(Nat.add(v, hand), px, sold, c), b,
    (%assoc_r(v, hand, Nat.add(px, rest(sold, c))) : I.covers(total(hand, px, 1n+sold, c), _)
     %A.add_left_comm(40n, px, rest(sold, c)) : I.covers(Nat.add(hand, _), Nat.add(v, Nat.add(hand, Nat.add(px, rest(sold, c)))))
     %A.add_left_comm(40n, hand, Nat.add(px, rest(sold, c))) : I.covers(_, Nat.add(v, Nat.add(hand, Nat.add(px, rest(sold, c)))))
     I.combine(40n, v, Nat.add(hand, Nat.add(px, rest(sold, c))), Nat.add(hand, Nat.add(px, rest(sold, c))), le,
       Rep.le_refl(Nat.add(hand, Nat.add(px, rest(sold, c)))))), h)

# Worth v leaves the hand and is gone.
def total_drop(+v: Nat, +hand: Nat, +px: Nat, +sold: Nat, +c: Nat, +b: Nat,
  h: I.covers(total(Nat.add(v, hand), px, sold, c), b)) -> I.covers(total(hand, px, sold, c), b):
  Rep.le_trans(total(hand, px, sold, c), total(Nat.add(v, hand), px, sold, c), b,
    I.combine(hand, Nat.add(v, hand), Nat.add(px, rest(sold, c)), Nat.add(px, rest(sold, c)),
      I.prepend(hand, v, hand, Rep.le_refl(hand)), Rep.le_refl(Nat.add(px, rest(sold, c)))), h)
