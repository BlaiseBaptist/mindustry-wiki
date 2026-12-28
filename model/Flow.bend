import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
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
def StepB(u: Bool, +p: U32, +j: Nat) -> Type:
  M.Both(M.Yes(u), {tick_of(M.within(p)) == Some{1n+j} : Maybe<&2, Nat>}) |
    M.Both({j == 39n : Nat}, M.Both(M.No(u),
      {tick_of(M.within((p - 40 : U32))) == Some{0n} : Maybe<&2, Nat>}))

def Step(+x: U32, +j: Nat) -> Type:
  StepB(U32.is_lt(M.rounded((x + 1 : U32)), 40), M.rounded((x + 1 : U32)), j)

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
      Empty
    case Some{g}:
      M.Yes(clean(g, c))

def info_at(infos: +List<Info>, i: Nat) -> Maybe<&2, Info>:
  List.get(&2, Info, infos, i)

# One info per cell, and every cell is clean.
def Clean(infos: +List<Info>, cells: +List<M.Cell>) -> Data:
  match infos cells:
    case Nil{} Nil{}:
      Unit
    case Nil{} Con{c, cs}:
      Empty
    case Con{f, fs} Nil{}:
      Empty
    case Con{f, fs} Con{c, cs}:
      M.Both(M.Yes(clean(f, c)), Clean(fs, cs))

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

def clean_get(infos: +List<Info>, cells: +List<M.Cell>, i: Nat, ok: Clean(infos, cells)) ->
    MaybeOk(info_at(infos, i), M.look(cells, i)):
  match infos cells i:
    case Nil{} Nil{} i:
      Unit{}
    case Nil{} Con{c, cs} i:
      match ok:
    case Con{f, fs} Nil{} i:
      match ok:
    case Con{f, fs} Con{c, cs} 0n:
      (x, rest) = ok
      x
    case Con{f, fs} Con{c, cs} 1n+j:
      (x, rest) = ok
      clean_get(fs, cs, j, rest)

def clean_set(infos: +List<Info>, cells: +List<M.Cell>, i: Nat, -c: M.Cell, ok: Clean(infos, cells),
  new: InfoOk(info_at(infos, i), c)) -> Clean(infos, M.put(cells, i, c)):
  match infos cells i:
    case Nil{} Nil{} i:
      Unit{}
    case Nil{} Con{h, cs} i:
      match ok:
    case Con{f, fs} Nil{} i:
      match ok:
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

# ---- Offers ----

# Cell f takes the item, and counts it for at most v. A missing cell takes nothing.
def takes(f: Maybe<&2, Info>, +item: M.Item, +v: Nat) -> Bool:
  match f:
    case None{}:
      True{}
    case Some{g}:
      match g:
        case Lane{+nc, +ns, o}:
          allowed(nc, ns, item) && Nat.is_le(worth(o, item), v)
        case Core{nc, ns, live, mine}:
          allowed(nc, ns, item)
        case Rest{}:
          True{}

def sink_fit(item: M.Item, +v: Nat) -> Bool:
  match item:
    case M.Coal{}:
      True{}
    case M.Sand{}:
      True{}
    case M.Silicon{}:
      Nat.is_le(40n, v)

# An item worth v may go through this exit.
def fits(+infos: +List<Info>, exit: M.Exit, item: M.Item, +v: Nat) -> Bool:
  match exit:
    case M.Wall{}:
      True{}
    case M.Sink{}:
      sink_fit(item, v)
    case M.Into{i, side}:
      takes(info_at(infos, i), item, v)

def Got(+f: Maybe<&2, Info>, +c: M.Cell, +v: Nat, o: Maybe<&2, M.Cell>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{+d}:
      M.Both(InfoOk(f, d), I.covers(psi_of(f, d), Nat.add(v, psi_of(f, c))))

def pushed_ok(+nc: Bool, +ns: Bool, +o: Bool, load: M.Load, +item: M.Item, +y: U32, +low: U32, +nap: Nat, +v: Nat,
  +ok: M.Yes(load_ok(nc, ns, load)), +al: M.Yes(allowed(nc, ns, item)), +le: I.covers(worth(o, item), v)) ->
    Got(Some{Lane{nc, ns, o}}, M.Belt{load, low, nap}, v, M.woken(low, M.push(load, item, y))):
  match load:
    case M.Empty{}:
      (M.joined(allowed(nc, ns, item), True{}, al, {==}),
        I.combine(worth(o, item), v, 0n, 0n, le, Unit{}))
    case M.One{+a, p}:
      (M.joined(allowed(nc, ns, a), allowed(nc, ns, item) && True{}, M.left(allowed(nc, ns, a), True{}, ok),
          M.joined(allowed(nc, ns, item), True{}, al, {==})),
        (%A.add_left_comm(worth(o, a), v, 0n) :
          I.covers(Nat.add(worth(o, a), Nat.add(worth(o, item), 0n)), _)
         I.combine(worth(o, a), worth(o, a), Nat.add(worth(o, item), 0n), Nat.add(v, 0n), Rep.le_refl(worth(o, a)),
           I.combine(worth(o, item), v, 0n, 0n, le, Unit{}))))
    case M.Two{+a, p, +b, q}:
      (M.joined(allowed(nc, ns, a), allowed(nc, ns, b) && (allowed(nc, ns, item) && True{}),
          M.left(allowed(nc, ns, a), allowed(nc, ns, b) && True{}, ok),
          M.joined(allowed(nc, ns, b), allowed(nc, ns, item) && True{},
            M.left(allowed(nc, ns, b), True{}, M.right(allowed(nc, ns, a), allowed(nc, ns, b) && True{}, ok)),
            M.joined(allowed(nc, ns, item), True{}, al, {==}))),
        (%A.add_left_comm(worth(o, a), v, Nat.add(worth(o, b), 0n)) :
          I.covers(Nat.add(worth(o, a), Nat.add(worth(o, b), Nat.add(worth(o, item), 0n))), _)
         %A.add_left_comm(worth(o, b), v, 0n) :
          I.covers(Nat.add(worth(o, a), Nat.add(worth(o, b), Nat.add(worth(o, item), 0n))), Nat.add(worth(o, a), _))
         I.combine(worth(o, a), worth(o, a), Nat.add(worth(o, b), Nat.add(worth(o, item), 0n)),
           Nat.add(worth(o, b), Nat.add(v, 0n)), Rep.le_refl(worth(o, a)),
           I.combine(worth(o, b), worth(o, b), Nat.add(worth(o, item), 0n), Nat.add(v, 0n), Rep.le_refl(worth(o, b)),
             I.combine(worth(o, item), v, 0n, 0n, le, Unit{})))))
    case M.Three{a, p, b, q, c, r}:
      Unit{}

def enter_ok(free: Bool, +nc: Bool, +ns: Bool, +o: Bool, load: M.Load, +item: M.Item, +y: U32, +low: U32, +nap: Nat,
  +v: Nat, +ok: M.Yes(load_ok(nc, ns, load)), +al: M.Yes(allowed(nc, ns, item)), +le: I.covers(worth(o, item), v)) ->
    Got(Some{Lane{nc, ns, o}}, M.Belt{load, low, nap}, v, M.enter(free, load, item, y, low)):
  match free:
    case True{}:
      pushed_ok(nc, ns, o, load, item, y, low, nap, v, ok, al, le)
    case False{}:
      Unit{}

def got_no(+f: Info, +c: M.Cell, +side: Bool, +item: M.Item, +v: Nat, e: {False{} == True{} : Bool}) ->
    Got(Some{f}, c, v, M.receive(c, side, item)):
  Empty.absurd(Got(Some{f}, c, v, M.receive(c, side, item)), M.clash(e))

def core_coal(room: Bool, nc: Bool, +ns: Bool, +live: Bool, +mine: Bool, +coal: Nat, +sand: Nat, +made: Nat,
  +progress: U32, +turn: Nat, +v: Nat,
  +ok: M.Yes(clean(Core{nc, ns, live, mine}, M.Smelt{coal, sand, made, progress, turn})),
  +al: M.Yes(Bool.not(nc))) ->
    Got(Some{Core{nc, ns, live, mine}}, M.Smelt{coal, sand, made, progress, turn}, v,
      M.add_coal(room, coal, sand, made, progress, turn)):
  match room nc:
    case False{} nc:
      Unit{}
    case True{} True{}:
      Empty.absurd(Got(Some{Core{True{}, ns, live, mine}}, M.Smelt{coal, sand, made, progress, turn}, v,
        Some{M.Smelt{1n+coal, sand, made, progress, turn}}), M.clash(al))
    case True{} False{}:
      (ok, I.prepend(stock(mine, made, progress), v, stock(mine, made, progress),
        Rep.le_refl(stock(mine, made, progress))))

def core_sand(room: Bool, +nc: Bool, ns: Bool, +live: Bool, +mine: Bool, +coal: Nat, +sand: Nat, +made: Nat,
  +progress: U32, +turn: Nat, +v: Nat,
  +ok: M.Yes(clean(Core{nc, ns, live, mine}, M.Smelt{coal, sand, made, progress, turn})),
  +al: M.Yes(Bool.not(ns))) ->
    Got(Some{Core{nc, ns, live, mine}}, M.Smelt{coal, sand, made, progress, turn}, v,
      M.add_sand(room, coal, sand, made, progress, turn)):
  match room ns:
    case False{} ns:
      Unit{}
    case True{} True{}:
      Empty.absurd(Got(Some{Core{nc, True{}, live, mine}}, M.Smelt{coal, sand, made, progress, turn}, v,
        Some{M.Smelt{coal, 1n+sand, made, progress, turn}}), M.clash(al))
    case True{} False{}:
      (ok, I.prepend(stock(mine, made, progress), v, stock(mine, made, progress),
        Rep.le_refl(stock(mine, made, progress))))

def core_ok(item: M.Item, +nc: Bool, +ns: Bool, +live: Bool, +mine: Bool, +coal: Nat, +sand: Nat, +made: Nat,
  +progress: U32, +turn: Nat, +side: Bool, +v: Nat,
  +ok: M.Yes(clean(Core{nc, ns, live, mine}, M.Smelt{coal, sand, made, progress, turn})),
  +al: M.Yes(allowed(nc, ns, item))) ->
    Got(Some{Core{nc, ns, live, mine}}, M.Smelt{coal, sand, made, progress, turn}, v,
      M.receive(M.Smelt{coal, sand, made, progress, turn}, side, item)):
  match item:
    case M.Coal{}:
      core_coal(Nat.is_lt(coal, 10n), nc, ns, live, mine, coal, sand, made, progress, turn, v, ok, al)
    case M.Sand{}:
      core_sand(Nat.is_lt(sand, 10n), nc, ns, live, mine, coal, sand, made, progress, turn, v, ok, al)
    case M.Silicon{}:
      Unit{}

def receive_info(+g: Info, c: M.Cell, +side: Bool, +item: M.Item, +v: Nat, +ok: M.Yes(clean(g, c)),
  +tk: M.Yes(takes(Some{g}, item, v))) -> Got(Some{g}, c, v, M.receive(c, side, item)):
  match g c:
    case Lane{+nc, +ns, +o} M.Belt{load, +low, +nap}:
      enter_ok(M.open(low, side), nc, ns, o, load, item, M.entry(side), low, nap, v, ok,
        M.left(allowed(nc, ns, item), Nat.is_le(worth(o, item), v), tk),
        A.covers_of_le(worth(o, item), v, M.right(allowed(nc, ns, item), Nat.is_le(worth(o, item), v), tk)))
    case Lane{+nc, +ns, +o} M.Smelt{+coal, +sand, +made, +progress, +turn}:
      got_no(Lane{nc, ns, o}, M.Smelt{coal, sand, made, progress, turn}, side, item, v, ok)
    case Lane{+nc, +ns, +o} M.Still{}:
      got_no(Lane{nc, ns, o}, M.Still{}, side, item, v, ok)
    case Core{+nc, +ns, +live, +mine} M.Belt{+load, +low, +nap}:
      got_no(Core{nc, ns, live, mine}, M.Belt{load, low, nap}, side, item, v, ok)
    case Core{+nc, +ns, +live, +mine} M.Smelt{+coal, +sand, +made, +progress, +turn}:
      core_ok(item, nc, ns, live, mine, coal, sand, made, progress, turn, side, v, ok, tk)
    case Core{+nc, +ns, +live, +mine} M.Still{}:
      got_no(Core{nc, ns, live, mine}, M.Still{}, side, item, v, ok)
    case Rest{} M.Belt{+load, +low, +nap}:
      got_no(Rest{}, M.Belt{load, low, nap}, side, item, v, ok)
    case Rest{} M.Smelt{+coal, +sand, +made, +progress, +turn}:
      got_no(Rest{}, M.Smelt{coal, sand, made, progress, turn}, side, item, v, ok)
    case Rest{} M.Still{}:
      Unit{}

def receive_ok(f: Maybe<&2, Info>, +c: M.Cell, +side: Bool, +item: M.Item, +v: Nat, +ok: InfoOk(f, c),
  +tk: M.Yes(takes(f, item, v))) -> Got(f, c, v, M.receive(c, side, item)):
  match f:
    case None{}:
      Empty.absurd(Got(None{}, c, v, M.receive(c, side, item)), ok)
    case Some{g}:
      receive_info(g, c, side, item, v, ok, tk)

# A sleeping cell is a belt, so waking it adds no counted smelter.
def asleep_info(+g: Info, c: M.Cell, +ok: M.Yes(clean(g, c))) ->
    {Nat.mul(M.ones(M.asleep(c)), kappa(g)) == 0n : Nat}:
  match g:
    case Lane{nc, ns, o}:
      A.mul_zero(M.ones(M.asleep(c)))
    case Rest{}:
      A.mul_zero(M.ones(M.asleep(c)))
    case Core{+nc, +ns, +live, +mine}:
      match c:
        case M.Belt{+load, +low, +nap}:
          Empty.absurd({Nat.mul(M.ones(M.asleep(M.Belt{load, low, nap})), kappa(Core{nc, ns, live, mine})) == 0n : Nat},
            M.clash(ok))
        case M.Smelt{coal, sand, made, progress, turn}:
          {==}
        case M.Still{}:
          {==}

def asleep_zero(f: Maybe<&2, Info>, +c: M.Cell, +ok: InfoOk(f, c)) ->
    {Nat.mul(M.ones(M.asleep(c)), kappa_of(f)) == 0n : Nat}:
  match f:
    case None{}:
      A.mul_zero(M.ones(M.asleep(c)))
    case Some{g}:
      asleep_info(g, c, ok)

def stored_hole(+infos: +List<Info>, +hole: Maybe<&2, Nat>, got: Maybe<&2, M.Cell>, +woke: Bool, +k: Nat, +v: Nat,
  +hand: Nat, +e: Nat, +b1: Nat, +b2: Nat, +cells: +List<M.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat,
  wrong: Bool, lost: Bool, +c0: M.Cell, +at: {M.look(cells, k) == Some{c0} : Maybe<&2, M.Cell>},
  +g: Got(info_at(infos, k), c0, v, got),
  +z: {Nat.mul(M.ones(woke), kappa_of(info_at(infos, k))) == 0n : Nat},
  +h: Hole(infos, hole, Nat.add(v, hand), e, b1, b2, M.Work{cells, done, todo, sold, wrong, lost})) ->
    MaybeHole(infos, hole, hand, e, b1, b2, M.stored(got, woke, k, M.Work{cells, done, todo, sold, wrong, lost})):
  match got:
    case None{}:
      Unit{}
    case Some{+c}:
      (ok, le) = g
      (cl, r) = h
      (p1, p2) = r
      (clean_set(infos, cells, k, c, cl, ok),
        ((%cnt_wake(woke, infos, k, todo, z) :
            I.covers(total(hand, pex(infos, M.put(cells, k, c), hole), sold, _), b1)
          total_pass(v, hand, pex(infos, cells, hole), pex(infos, M.put(cells, k, c), hole), sold, cnt(infos, todo),
            b1, p1, set_le(infos, cells, k, hole, c0, c, v, at, le))),
         (%cnt_wake(woke, infos, k, todo, z) : I.covers(Nat.add(e, Nat.add(cnt(infos, done), _)), b2)
          p2)))

def hand_hole(+infos: +List<Info>, +hole: Maybe<&2, Nat>, target: Maybe<&2, M.Cell>, +k: Nat, +side: Bool,
  +item: M.Item, +v: Nat, +hand: Nat, +e: Nat, +b1: Nat, +b2: Nat, +cells: +List<M.Cell>, +done: +List<Nat>,
  +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +at: {M.look(cells, k) == target : Maybe<&2, M.Cell>}, +mo: MaybeOk(info_at(infos, k), target),
  +tk: M.Yes(takes(info_at(infos, k), item, v)),
  +h: Hole(infos, hole, Nat.add(v, hand), e, b1, b2, M.Work{cells, done, todo, sold, wrong, lost})) ->
    MaybeHole(infos, hole, hand, e, b1, b2,
      M.hand(target, k, side, item, M.Work{cells, done, todo, sold, wrong, lost})):
  match target:
    case None{}:
      Unit{}
    case Some{+c}:
      stored_hole(infos, hole, M.receive(c, side, item), M.asleep(c), k, v, hand, e, b1, b2, cells, done, todo, sold,
        wrong, lost, c, at, receive_ok(info_at(infos, k), c, side, item, v, mo, tk),
        asleep_zero(info_at(infos, k), c, mo), h)

def ship_hole(+infos: +List<Info>, +hole: Maybe<&2, Nat>, item: M.Item, +v: Nat, +hand: Nat, +e: Nat, +b1: Nat,
  +b2: Nat, w: M.Work, +fit: M.Yes(sink_fit(item, v)), +h: Hole(infos, hole, Nat.add(v, hand), e, b1, b2, w)) ->
    Hole(infos, hole, hand, e, b1, b2, M.ship(item, w)):
  match item w:
    case M.Silicon{} M.Work{+cells, done, +todo, +sold, wrong, lost}:
      (cl, r) = h
      (p1, p2) = r
      (cl, (total_sell(v, hand, pex(infos, cells, hole), sold, cnt(infos, todo), b1, p1, A.covers_of_le(40n, v, fit)),
        p2))
    case M.Coal{} M.Work{+cells, done, +todo, +sold, wrong, lost}:
      (cl, r) = h
      (p1, p2) = r
      (cl, (total_drop(v, hand, pex(infos, cells, hole), sold, cnt(infos, todo), b1, p1), p2))
    case M.Sand{} M.Work{+cells, done, +todo, +sold, wrong, lost}:
      (cl, r) = h
      (p1, p2) = r
      (cl, (total_drop(v, hand, pex(infos, cells, hole), sold, cnt(infos, todo), b1, p1), p2))

def into_hole(+infos: +List<Info>, +hole: Maybe<&2, Nat>, +k: Nat, +side: Bool, +item: M.Item, +v: Nat, +hand: Nat,
  +e: Nat, +b1: Nat, +b2: Nat, w: M.Work, +tk: M.Yes(takes(info_at(infos, k), item, v)),
  +h: Hole(infos, hole, Nat.add(v, hand), e, b1, b2, w)) ->
    MaybeHole(infos, hole, hand, e, b1, b2, M.offer(M.Into{k, side}, item, w)):
  match w:
    case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (cl, r) = h
      hand_hole(infos, hole, M.look(cells, k), k, side, item, v, hand, e, b1, b2, cells, done, todo, sold, wrong, lost,
        {==}, clean_get(infos, cells, k, cl), tk, h)

# Offering an item worth v: if it is taken, the total is still within b1.
def offer_hole(+infos: +List<Info>, +hole: Maybe<&2, Nat>, exit: M.Exit, +item: M.Item, +v: Nat, +hand: Nat,
  +e: Nat, +b1: Nat, +b2: Nat, +w: M.Work, +fit: M.Yes(fits(infos, exit, item, v)),
  +h: Hole(infos, hole, Nat.add(v, hand), e, b1, b2, w)) ->
    MaybeHole(infos, hole, hand, e, b1, b2, M.offer(exit, item, w)):
  match exit:
    case M.Wall{}:
      Unit{}
    case M.Sink{}:
      ship_hole(infos, hole, item, v, hand, e, b1, b2, w, fit, h)
    case M.Into{+k, +side}:
      into_hole(infos, hole, k, side, item, v, hand, e, b1, b2, w, fit, h)

def exits_hole(end: Bool, +infos: +List<Info>, +hole: Maybe<&2, Nat>, +exit: M.Exit, +item: M.Item, +v: Nat,
  +hand: Nat, +e: Nat, +b1: Nat, +b2: Nat, +w: M.Work, +fit: M.Yes(fits(infos, exit, item, v)),
  +h: Hole(infos, hole, Nat.add(v, hand), e, b1, b2, w)) ->
    MaybeHole(infos, hole, hand, e, b1, b2, M.exits(end, exit, item, w)):
  match end:
    case True{}:
      offer_hole(infos, hole, exit, item, v, hand, e, b1, b2, w, fit, h)
    case False{}:
      Unit{}

# ---- Belts ----

def imp(a: Bool, b: Bool) -> Bool:
  match a:
    case True{}:
      b
    case False{}:
      True{}

def imp_use(a: Bool, -b: Bool, i: M.Yes(imp(a, b)), x: M.Yes(a)) -> M.Yes(b):
  match a:
    case True{}:
      i
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(x))

# A belt's exit suits every item the belt may hold.
def track_ok(+infos: +List<Info>, +nc: Bool, +ns: Bool, +o: Bool, +exit: M.Exit) -> Bool:
  imp(allowed(nc, ns, M.Coal{}), fits(infos, exit, M.Coal{}, worth(o, M.Coal{}))) &&
    (imp(allowed(nc, ns, M.Sand{}), fits(infos, exit, M.Sand{}, worth(o, M.Sand{}))) &&
      fits(infos, exit, M.Silicon{}, worth(o, M.Silicon{})))

def track_fit(+infos: +List<Info>, +nc: Bool, +ns: Bool, +o: Bool, +exit: M.Exit, item: M.Item,
  +tk: M.Yes(track_ok(infos, nc, ns, o, exit)), +al: M.Yes(allowed(nc, ns, item))) ->
    M.Yes(fits(infos, exit, item, worth(o, item))):
  match item:
    case M.Coal{}:
      imp_use(allowed(nc, ns, M.Coal{}), fits(infos, exit, M.Coal{}, worth(o, M.Coal{})),
        M.left(imp(allowed(nc, ns, M.Coal{}), fits(infos, exit, M.Coal{}, worth(o, M.Coal{}))),
          imp(allowed(nc, ns, M.Sand{}), fits(infos, exit, M.Sand{}, worth(o, M.Sand{}))) &&
            fits(infos, exit, M.Silicon{}, worth(o, M.Silicon{})), tk), al)
    case M.Sand{}:
      imp_use(allowed(nc, ns, M.Sand{}), fits(infos, exit, M.Sand{}, worth(o, M.Sand{})),
        M.left(imp(allowed(nc, ns, M.Sand{}), fits(infos, exit, M.Sand{}, worth(o, M.Sand{}))),
          fits(infos, exit, M.Silicon{}, worth(o, M.Silicon{})),
          M.right(imp(allowed(nc, ns, M.Coal{}), fits(infos, exit, M.Coal{}, worth(o, M.Coal{}))),
            imp(allowed(nc, ns, M.Sand{}), fits(infos, exit, M.Sand{}, worth(o, M.Sand{}))) &&
              fits(infos, exit, M.Silicon{}, worth(o, M.Silicon{})), tk)), al)
    case M.Silicon{}:
      M.right(imp(allowed(nc, ns, M.Sand{}), fits(infos, exit, M.Sand{}, worth(o, M.Sand{}))),
        fits(infos, exit, M.Silicon{}, worth(o, M.Silicon{})),
        M.right(imp(allowed(nc, ns, M.Coal{}), fits(infos, exit, M.Coal{}, worth(o, M.Coal{}))),
          imp(allowed(nc, ns, M.Sand{}), fits(infos, exit, M.Sand{}, worth(o, M.Sand{}))) &&
            fits(infos, exit, M.Silicon{}, worth(o, M.Silicon{})), tk))

# An updated cell, about to be stored at i: it is clean and its worth is in hand.
def Mid(+infos: +List<Info>, +f: Maybe<&2, Info>, +i: Nat, +e: Nat, +b1: Nat, +b2: Nat, r: M.Moved) -> Data:
  match r:
    case M.Moved{+c, w}:
      M.Both(InfoOk(f, c), Hole(infos, Some{i}, psi_of(f, c), e, b1, b2, w))

def mid_no(+infos: +List<Info>, +f: Maybe<&2, Info>, +i: Nat, +e: Nat, +b1: Nat, +b2: Nat, +r: M.Moved, x: Empty) ->
    Mid(infos, f, i, e, b1, b2, r):
  Empty.absurd(Mid(infos, f, i, e, b1, b2, r), x)

def one_ok(left: Maybe<&2, M.Work>, +infos: +List<Info>, +i: Nat, +nc: Bool, +ns: Bool, +o: Bool, +a: M.Item,
  +p: U32, +w: M.Work, +e: Nat, +b1: Nat, +b2: Nat, +mh: MaybeHole(infos, Some{i}, 0n, e, b1, b2, left),
  +oa: M.Yes(allowed(nc, ns, a)), +h: Hole(infos, Some{i}, Nat.add(worth(o, a), 0n), e, b1, b2, w)) ->
    Mid(infos, Some{Lane{nc, ns, o}}, i, e, b1, b2, M.one.go(left, a, p, w)):
  match left:
    case Some{v}:
      ({==}, mh)
    case None{}:
      (M.joined(allowed(nc, ns, a), True{}, oa, {==}), h)

def move1_ok(+infos: +List<Info>, +i: Nat, +nc: Bool, +ns: Bool, +o: Bool, +a: M.Item, +p: U32, +exit: M.Exit,
  +w: M.Work, +e: Nat, +b1: Nat, +b2: Nat, +tk: M.Yes(track_ok(infos, nc, ns, o, exit)),
  +oa: M.Yes(allowed(nc, ns, a)), +h: Hole(infos, Some{i}, Nat.add(worth(o, a), 0n), e, b1, b2, w)) ->
    Mid(infos, Some{Lane{nc, ns, o}}, i, e, b1, b2, M.move1(a, p, exit, w)):
  one_ok(M.leave(p, exit, a, w), infos, i, nc, ns, o, a, p, w, e, b1, b2,
    exits_hole(U32.is_le(M.one(), p), infos, Some{i}, exit, a, worth(o, a), 0n, e, b1, b2, w,
      track_fit(infos, nc, ns, o, exit, a, tk, oa), h), oa, h)

def two_ok(left: Maybe<&2, M.Work>, +infos: +List<Info>, +i: Nat, +nc: Bool, +ns: Bool, +o: Bool, +a: M.Item,
  +p: U32, +b: M.Item, +q: U32, +speed: U32, +limit: U32, +exit: M.Exit, +w: M.Work, +e: Nat, +b1: Nat, +b2: Nat,
  +tk: M.Yes(track_ok(infos, nc, ns, o, exit)),
  +mh: MaybeHole(infos, Some{i}, Nat.add(worth(o, b), 0n), e, b1, b2, left),
  +oa: M.Yes(allowed(nc, ns, a)), +ob: M.Yes(allowed(nc, ns, b)),
  +h: Hole(infos, Some{i}, Nat.add(worth(o, a), Nat.add(worth(o, b), 0n)), e, b1, b2, w)) ->
    Mid(infos, Some{Lane{nc, ns, o}}, i, e, b1, b2, M.two.go(left, a, p, b, q, speed, limit, exit, w)):
  match left:
    case Some{+v}:
      move1_ok(infos, i, nc, ns, o, b, M.lead(q, speed, limit), exit, v, e, b1, b2, tk, ob, mh)
    case None{}:
      (M.joined(allowed(nc, ns, a), allowed(nc, ns, b) && True{}, oa,
        M.joined(allowed(nc, ns, b), True{}, ob, {==})), h)

def move2_ok(+infos: +List<Info>, +i: Nat, +nc: Bool, +ns: Bool, +o: Bool, +a: M.Item, +p: U32, +b: M.Item, +q: U32,
  +speed: U32, +limit: U32, +exit: M.Exit, +w: M.Work, +e: Nat, +b1: Nat, +b2: Nat,
  +tk: M.Yes(track_ok(infos, nc, ns, o, exit)), +oa: M.Yes(allowed(nc, ns, a)), +ob: M.Yes(allowed(nc, ns, b)),
  +h: Hole(infos, Some{i}, Nat.add(worth(o, a), Nat.add(worth(o, b), 0n)), e, b1, b2, w)) ->
    Mid(infos, Some{Lane{nc, ns, o}}, i, e, b1, b2, M.move2(a, p, b, q, speed, limit, exit, w)):
  two_ok(M.leave(p, exit, a, w), infos, i, nc, ns, o, a, p, b, q, speed, limit, exit, w, e, b1, b2, tk,
    exits_hole(U32.is_le(M.one(), p), infos, Some{i}, exit, a, worth(o, a), Nat.add(worth(o, b), 0n), e, b1, b2, w,
      track_fit(infos, nc, ns, o, exit, a, tk, oa), h), oa, ob, h)

def three_ok(left: Maybe<&2, M.Work>, +infos: +List<Info>, +i: Nat, +nc: Bool, +ns: Bool, +o: Bool, +a: M.Item,
  +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +limit: U32, +exit: M.Exit, +w: M.Work, +e: Nat,
  +b1: Nat, +b2: Nat, +tk: M.Yes(track_ok(infos, nc, ns, o, exit)),
  +mh: MaybeHole(infos, Some{i}, Nat.add(worth(o, b), Nat.add(worth(o, c), 0n)), e, b1, b2, left),
  +oa: M.Yes(allowed(nc, ns, a)), +ob: M.Yes(allowed(nc, ns, b)), +oc: M.Yes(allowed(nc, ns, c)),
  +h: Hole(infos, Some{i}, Nat.add(worth(o, a), Nat.add(worth(o, b), Nat.add(worth(o, c), 0n))), e, b1, b2, w)) ->
    Mid(infos, Some{Lane{nc, ns, o}}, i, e, b1, b2, M.three.go(left, a, p, b, q, c, r, speed, limit, exit, w)):
  match left:
    case Some{+v}:
      move2_ok(infos, i, nc, ns, o, b, M.lead(q, speed, limit), c, r, speed, limit, exit, v, e, b1, b2, tk, ob, oc, mh)
    case None{}:
      (M.joined(allowed(nc, ns, a), allowed(nc, ns, b) && (allowed(nc, ns, c) && True{}), oa,
        M.joined(allowed(nc, ns, b), allowed(nc, ns, c) && True{}, ob,
          M.joined(allowed(nc, ns, c), True{}, oc, {==}))), h)

def move3_ok(+infos: +List<Info>, +i: Nat, +nc: Bool, +ns: Bool, +o: Bool, +a: M.Item, +p: U32, +b: M.Item, +q: U32,
  +c: M.Item, +r: U32, +speed: U32, +limit: U32, +exit: M.Exit, +w: M.Work, +e: Nat, +b1: Nat, +b2: Nat,
  +tk: M.Yes(track_ok(infos, nc, ns, o, exit)), +oa: M.Yes(allowed(nc, ns, a)), +ob: M.Yes(allowed(nc, ns, b)),
  +oc: M.Yes(allowed(nc, ns, c)),
  +h: Hole(infos, Some{i}, Nat.add(worth(o, a), Nat.add(worth(o, b), Nat.add(worth(o, c), 0n))), e, b1, b2, w)) ->
    Mid(infos, Some{Lane{nc, ns, o}}, i, e, b1, b2, M.move3(a, p, b, q, c, r, speed, limit, exit, w)):
  three_ok(M.leave(p, exit, a, w), infos, i, nc, ns, o, a, p, b, q, c, r, speed, limit, exit, w, e, b1, b2, tk,
    exits_hole(U32.is_le(M.one(), p), infos, Some{i}, exit, a, worth(o, a),
      Nat.add(worth(o, b), Nat.add(worth(o, c), 0n)), e, b1, b2, w, track_fit(infos, nc, ns, o, exit, a, tk, oa), h),
    oa, ob, oc, h)

# A belt's update: what it hands on is taken at no more than its worth here.
def roll_ok(load: M.Load, +infos: +List<Info>, +i: Nat, +nc: Bool, +ns: Bool, +o: Bool, +nap: Nat, +speed: U32,
  +exit: M.Exit, +limit: U32, +w: M.Work, +e: Nat, +b1: Nat, +b2: Nat,
  +tk: M.Yes(track_ok(infos, nc, ns, o, exit)), +ok: M.Yes(load_ok(nc, ns, load)),
  +h: Hole(infos, Some{i}, load_worth(o, load), e, b1, b2, w)) ->
    Mid(infos, Some{Lane{nc, ns, o}}, i, e, b1, b2, M.roll(load, nap, speed, exit, limit, w)):
  match load:
    case M.Empty{}:
      ({==}, h)
    case M.One{+a, +p}:
      move1_ok(infos, i, nc, ns, o, a, M.lead(p, speed, limit), exit, w, e, b1, b2, tk,
        M.left(allowed(nc, ns, a), True{}, ok), h)
    case M.Two{+a, +p, +b, +q}:
      move2_ok(infos, i, nc, ns, o, a, M.lead(p, speed, limit), b, q, speed, limit, exit, w, e, b1, b2, tk,
        M.left(allowed(nc, ns, a), allowed(nc, ns, b) && True{}, ok),
        M.left(allowed(nc, ns, b), True{}, M.right(allowed(nc, ns, a), allowed(nc, ns, b) && True{}, ok)), h)
    case M.Three{+a, +p, +b, +q, +c, +r}:
      move3_ok(infos, i, nc, ns, o, a, M.lead(p, speed, limit), b, q, c, r, speed, limit, exit, w, e, b1, b2, tk,
        M.left(allowed(nc, ns, a), allowed(nc, ns, b) && (allowed(nc, ns, c) && True{}), ok),
        M.left(allowed(nc, ns, b), allowed(nc, ns, c) && True{},
          M.right(allowed(nc, ns, a), allowed(nc, ns, b) && (allowed(nc, ns, c) && True{}), ok)),
        M.left(allowed(nc, ns, c), True{}, M.right(allowed(nc, ns, b), allowed(nc, ns, c) && True{},
          M.right(allowed(nc, ns, a), allowed(nc, ns, b) && (allowed(nc, ns, c) && True{}), ok))), h)

# ---- Smelters ----

def all_fit(+infos: +List<Info>, outs: +List<M.Exit>, +v: Nat) -> Bool:
  match outs:
    case Nil{}:
      True{}
    case Con{x, rest}:
      fits(infos, x, M.Silicon{}, v) && all_fit(infos, rest, v)

def MaybeSent(+infos: +List<Info>, +hole: Maybe<&2, Nat>, +hand: Nat, +e: Nat, +b1: Nat, +b2: Nat,
  o: Maybe<&2, M.Sent>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{s}:
      match s:
        case M.Sent{t, v}:
          Hole(infos, hole, hand, e, b1, b2, v)

def due_hole(now: Bool, +infos: +List<Info>, +hole: Maybe<&2, Nat>, +exit: M.Exit, +v: Nat, +hand: Nat, +e: Nat,
  +b1: Nat, +b2: Nat, +w: M.Work, +fit: M.Yes(fits(infos, exit, M.Silicon{}, v)),
  +h: Hole(infos, hole, Nat.add(v, hand), e, b1, b2, w)) ->
    MaybeHole(infos, hole, hand, e, b1, b2, M.due(now, exit, w)):
  match now:
    case True{}:
      offer_hole(infos, hole, exit, M.Silicon{}, v, hand, e, b1, b2, w, fit, h)
    case False{}:
      Unit{}

def try_hole(sent: Maybe<&2, M.Work>, +k: Nat, -rest: Unit -> Maybe<&2, M.Sent>, +infos: +List<Info>,
  +hole: Maybe<&2, Nat>, +hand: Nat, +e: Nat, +b1: Nat, +b2: Nat,
  +mh: MaybeHole(infos, hole, hand, e, b1, b2, sent), +mr: MaybeSent(infos, hole, hand, e, b1, b2, rest(Unit{}))) ->
    MaybeSent(infos, hole, hand, e, b1, b2, M.try(sent, k, rest)):
  match sent:
    case Some{v}:
      mh
    case None{}:
      mr

def seek_hole(outs: +List<M.Exit>, +k: Nat, +turn: Nat, +late: Bool, +w: M.Work, +infos: +List<Info>,
  +hole: Maybe<&2, Nat>, +v: Nat, +hand: Nat, +e: Nat, +b1: Nat, +b2: Nat, +af: M.Yes(all_fit(infos, outs, v)),
  +h: Hole(infos, hole, Nat.add(v, hand), e, b1, b2, w)) ->
    MaybeSent(infos, hole, hand, e, b1, b2, M.seek(outs, k, turn, late, w)):
  match outs:
    case Nil{}:
      Unit{}
    case Con{+x, +rest}:
      try_hole(M.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), x, w), k,
        u => M.seek(rest, 1n+k, turn, late, w), infos, hole, hand, e, b1, b2,
        due_hole(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), infos, hole, x, v, hand, e, b1, b2, w,
          M.left(fits(infos, x, M.Silicon{}, v), all_fit(infos, rest, v), af), h),
        seek_hole(rest, 1n+k, turn, late, w, infos, hole, v, hand, e, b1, b2,
          M.right(fits(infos, x, M.Silicon{}, v), all_fit(infos, rest, v), af), h))

def or_early_hole(found: Maybe<&2, M.Sent>, +outs: +List<M.Exit>, +turn: Nat, +w: M.Work, +infos: +List<Info>,
  +hole: Maybe<&2, Nat>, +hand: Nat, +e: Nat, +b1: Nat, +b2: Nat,
  +mf: MaybeSent(infos, hole, hand, e, b1, b2, found),
  +ms: MaybeSent(infos, hole, hand, e, b1, b2, M.seek(outs, 0n, turn, False{}, w))) ->
    MaybeSent(infos, hole, hand, e, b1, b2, M.or_early(found, outs, turn, w)):
  match found:
    case Some{f}:
      mf
    case None{}:
      ms

# A smelter's unloading: its silicon, worth v, goes only where v is enough.
def unload_hole(+outs: +List<M.Exit>, +turn: Nat, +w: M.Work, +infos: +List<Info>, +hole: Maybe<&2, Nat>, +v: Nat,
  +hand: Nat, +e: Nat, +b1: Nat, +b2: Nat, +af: M.Yes(all_fit(infos, outs, v)),
  +h: Hole(infos, hole, Nat.add(v, hand), e, b1, b2, w)) ->
    MaybeSent(infos, hole, hand, e, b1, b2, M.unload(outs, turn, w)):
  or_early_hole(M.seek(outs, 0n, turn, True{}, w), outs, turn, w, infos, hole, hand, e, b1, b2,
    seek_hole(outs, 0n, turn, True{}, w, infos, hole, v, hand, e, b1, b2, af, h),
    seek_hole(outs, 0n, turn, False{}, w, infos, hole, v, hand, e, b1, b2, af, h))

def hole_cast(+infos: +List<Info>, +hole: Maybe<&2, Nat>, -a: Nat, -b: Nat, +e: Nat, +b1: Nat, +b2: Nat, +w: M.Work,
  eq: {a == b : Nat}, h: Hole(infos, hole, a, e, b1, b2, w)) -> Hole(infos, hole, b, e, b1, b2, w):
  %eq : Hole(infos, hole, _, e, b1, b2, w)
  h

def hole_drop(+infos: +List<Info>, +hole: Maybe<&2, Nat>, +v: Nat, +hand: Nat, +e: Nat, +b1: Nat, +b2: Nat,
  w: M.Work, +h: Hole(infos, hole, Nat.add(v, hand), e, b1, b2, w)) -> Hole(infos, hole, hand, e, b1, b2, w):
  match w:
    case M.Work{+cells, done, +todo, +sold, wrong, lost}:
      (cl, r) = h
      (p1, p2) = r
      (cl, (total_drop(v, hand, pex(infos, cells, hole), sold, cnt(infos, todo), b1, p1), p2))

def stock_succ(mine: Bool, -made: Nat, -progress: U32) ->
    {stock(mine, 1n+made, progress) == Nat.add(worth(mine, M.Silicon{}), stock(mine, made, progress)) : Nat}:
  match mine:
    case False{}:
      {==}
    case True{}:
      {==}

# A silicon in the buffer is unloaded or stays.
def sent_ok(out: Maybe<&2, M.Sent>, +infos: +List<Info>, +i: Nat, +nc: Bool, +ns: Bool, +mine: Bool, +coal: Nat,
  +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: M.Work, +e: Nat, +b1: Nat, +b2: Nat,
  +ms: MaybeSent(infos, Some{i}, stock(mine, made, progress), e, b1, b2, out),
  +ok: M.Yes(clean(Core{nc, ns, True{}, mine}, M.Smelt{coal, sand, made, progress, turn})),
  +h: Hole(infos, Some{i}, stock(mine, 1n+made, progress), e, b1, b2, w)) ->
    Mid(infos, Some{Core{nc, ns, True{}, mine}}, i, e, b1, b2, M.crafted(out, coal, sand, made, progress, turn, w)):
  match out:
    case Some{s}:
      match s:
        case M.Sent{t, v}:
          (ok, ms)
    case None{}:
      (ok, h)

def dumped_ok(out: Maybe<&2, M.Sent>, +infos: +List<Info>, +i: Nat, +nc: Bool, +ns: Bool, +mine: Bool, +coal: Nat,
  +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: M.Work, +e: Nat, +b1: Nat, +b2: Nat,
  +ms: MaybeSent(infos, Some{i}, stock(mine, made, progress), e, b1, b2, out),
  +ok: M.Yes(clean(Core{nc, ns, True{}, mine}, M.Smelt{coal, sand, made, progress, turn})),
  +h: Hole(infos, Some{i}, stock(mine, 1n+made, progress), e, b1, b2, w)) ->
    Mid(infos, Some{Core{nc, ns, True{}, mine}}, i, e, b1, b2, M.dumped(out, coal, sand, made, progress, turn, w)):
  match out:
    case Some{s}:
      match s:
        case M.Sent{t, v}:
          (ok, ms)
    case None{}:
      (ok, h)

def dump_live(live: Bool, +infos: +List<Info>, +i: Nat, +nc: Bool, +ns: Bool, +mine: Bool, +coal: Nat, +sand: Nat,
  +made: Nat, +progress: U32, +turn: Nat, +outs: +List<M.Exit>, +w: M.Work, +e: Nat, +b1: Nat, +b2: Nat,
  +fit: M.Yes(imp(live, all_fit(infos, outs, worth(mine, M.Silicon{})))),
  +ok: M.Yes(clean(Core{nc, ns, live, mine}, M.Smelt{coal, sand, 1n+made, progress, turn})),
  +h: Hole(infos, Some{i}, stock(mine, 1n+made, progress), e, b1, b2, w)) ->
    Mid(infos, Some{Core{nc, ns, live, mine}}, i, e, b1, b2,
      M.dumped(M.unload(outs, turn, w), coal, sand, made, progress, turn, w)):
  match live:
    case False{}:
      mid_no(infos, Some{Core{nc, ns, False{}, mine}}, i, e, b1, b2,
        M.dumped(M.unload(outs, turn, w), coal, sand, made, progress, turn, w),
        M.clash(M.right(none_if(ns, sand), Nat.is_eq(1n+made, 0n) && Maybe.is_some(&2, Nat, tick_of(progress)),
          M.right(none_if(nc, coal), none_if(ns, sand) &&
            (Nat.is_eq(1n+made, 0n) && Maybe.is_some(&2, Nat, tick_of(progress))), ok))))
    case True{}:
      dumped_ok(M.unload(outs, turn, w), infos, i, nc, ns, mine, coal, sand, made, progress, turn, w, e, b1, b2,
        unload_hole(outs, turn, w, infos, Some{i}, worth(mine, M.Silicon{}), stock(mine, made, progress), e, b1, b2,
          fit, hole_cast(infos, Some{i}, stock(mine, 1n+made, progress),
            Nat.add(worth(mine, M.Silicon{}), stock(mine, made, progress)), e, b1, b2, w,
            stock_succ(mine, made, progress), h)), ok, h)

def dump_made(made: Nat, +live: Bool, +infos: +List<Info>, +i: Nat, +nc: Bool, +ns: Bool, +mine: Bool, +coal: Nat,
  +sand: Nat, +progress: U32, +turn: Nat, +outs: +List<M.Exit>, +w: M.Work, +e: Nat, +b1: Nat, +b2: Nat,
  +fit: M.Yes(imp(live, all_fit(infos, outs, worth(mine, M.Silicon{})))),
  +m: Mid(infos, Some{Core{nc, ns, live, mine}}, i, e, b1, b2, M.Moved{M.Smelt{coal, sand, made, progress, turn}, w})) ->
    Mid(infos, Some{Core{nc, ns, live, mine}}, i, e, b1, b2,
      M.dump(True{}, outs, M.Moved{M.Smelt{coal, sand, made, progress, turn}, w})):
  match made:
    case 0n:
      m
    case 1n++k:
      (ok, h) = m
      dump_live(live, infos, i, nc, ns, mine, coal, sand, k, progress, turn, outs, w, e, b1, b2, fit, ok, h)

# The unloading tick.
def dump_ok(fire: Bool, r: M.Moved, +live: Bool, +infos: +List<Info>, +i: Nat, +nc: Bool, +ns: Bool, +mine: Bool,
  +outs: +List<M.Exit>, +e: Nat, +b1: Nat, +b2: Nat,
  +fit: M.Yes(imp(live, all_fit(infos, outs, worth(mine, M.Silicon{})))),
  +m: Mid(infos, Some{Core{nc, ns, live, mine}}, i, e, b1, b2, r)) ->
    Mid(infos, Some{Core{nc, ns, live, mine}}, i, e, b1, b2, M.dump(fire, outs, r)):
  match fire:
    case False{}:
      m
    case True{}:
      match r:
        case M.Moved{c, +w}:
          match c:
            case M.Belt{load, low, nap}:
              m
            case M.Still{}:
              m
            case M.Smelt{+coal, +sand, made, +progress, +turn}:
              dump_made(made, live, infos, i, nc, ns, mine, coal, sand, progress, turn, outs, w, e, b1, b2, fit, m)

def stock_step(mine: Bool, +made: Nat, +x: U32, +y: U32, +j: Nat,
  et: {tick_of(x) == Some{j} : Maybe<&2, Nat>}, e1: {tick_of(y) == Some{1n+j} : Maybe<&2, Nat>}) ->
    {Nat.add(M.ones(mine), stock(mine, made, x)) == stock(mine, made, y) : Nat}:
  match mine:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Maybe<&2, Nat>, tick_of(x), Some{j}, et) :
        {1n+Nat.add(Nat.mul(made, 40n), unwrap(_)) == Nat.add(Nat.mul(made, 40n), unwrap(tick_of(y))) : Nat}
      %Equal.sym(Maybe<&2, Nat>, tick_of(y), Some{1n+j}, e1) :
        {1n+Nat.add(Nat.mul(made, 40n), j) == Nat.add(Nat.mul(made, 40n), unwrap(_)) : Nat}
      Equal.sym(Nat, Nat.add(Nat.mul(made, 40n), 1n+j), 1n+Nat.add(Nat.mul(made, 40n), j),
        A.add_succ(Nat.mul(made, 40n), j))

def stock_done(mine: Bool, +made: Nat, +x: U32, +y: U32, +j: Nat,
  et: {tick_of(x) == Some{j} : Maybe<&2, Nat>}, e39: {j == 39n : Nat},
  e0: {tick_of(y) == Some{0n} : Maybe<&2, Nat>}) ->
    {Nat.add(M.ones(mine), stock(mine, made, x)) == stock(mine, 1n+made, y) : Nat}:
  match mine:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Maybe<&2, Nat>, tick_of(x), Some{j}, et) :
        {1n+Nat.add(Nat.mul(made, 40n), unwrap(_)) == Nat.add(Nat.mul(1n+made, 40n), unwrap(tick_of(y))) : Nat}
      %Equal.sym(Maybe<&2, Nat>, tick_of(y), Some{0n}, e0) :
        {1n+Nat.add(Nat.mul(made, 40n), j) == Nat.add(Nat.mul(1n+made, 40n), unwrap(_)) : Nat}
      %Equal.sym(Nat, j, 39n, e39) :
        {1n+Nat.add(Nat.mul(made, 40n), _) == Nat.add(Nat.mul(1n+made, 40n), 0n) : Nat}
      %Equal.sym(Nat, Nat.add(Nat.mul(made, 40n), 39n), Nat.add(39n, Nat.mul(made, 40n)),
          A.add_comm(Nat.mul(made, 40n), 39n)) :
        {1n+_ == Nat.add(Nat.mul(1n+made, 40n), 0n) : Nat}
      %Equal.sym(Nat, Nat.add(Nat.mul(made, 40n), 0n), Nat.mul(made, 40n), A.add_zero(Nat.mul(made, 40n))) :
        {40n+Nat.mul(made, 40n) == 40n+_ : Nat}
      {==}

def heat_more(+p: U32, +j: Nat, +e1: {tick_of(M.within(p)) == Some{1n+j} : Maybe<&2, Nat>}, +mine: Bool, +c: Nat,
  +s: Nat, +made: Nat, +progress: U32, +turn: Nat, +outs: +List<M.Exit>, +w: M.Work, +infos: +List<Info>, +i: Nat,
  +e: Nat, +b1: Nat, +b2: Nat, +et: {tick_of(progress) == Some{j} : Maybe<&2, Nat>},
  +h: Hole(infos, Some{i}, Nat.add(M.ones(mine), stock(mine, made, progress)), e, b1, b2, w)) ->
    Mid(infos, Some{Core{False{}, False{}, True{}, mine}}, i, e, b1, b2,
      M.heat(True{}, c, s, made, p, 40, turn, outs, w)):
  ((%Equal.sym(Maybe<&2, Nat>, tick_of(M.within(p)), Some{1n+j}, e1) : M.Yes(Maybe.is_some(&2, Nat, _)); {==}),
    hole_cast(infos, Some{i}, Nat.add(M.ones(mine), stock(mine, made, progress)),
      stock(mine, made, M.within(p)), e, b1, b2, w, stock_step(mine, made, progress, M.within(p), j, et, e1), h))

def heat_done(+p: U32, +j: Nat, +e39: {j == 39n : Nat},
  +e0: {tick_of(M.within((p - 40 : U32))) == Some{0n} : Maybe<&2, Nat>}, +mine: Bool, +c: Nat,
  +s: Nat, +made: Nat, +progress: U32, +turn: Nat, +outs: +List<M.Exit>, +w: M.Work, +infos: +List<Info>, +i: Nat,
  +e: Nat, +b1: Nat, +b2: Nat, +et: {tick_of(progress) == Some{j} : Maybe<&2, Nat>},
  +fit: M.Yes(all_fit(infos, outs, worth(mine, M.Silicon{}))),
  +h: Hole(infos, Some{i}, Nat.add(M.ones(mine), stock(mine, made, progress)), e, b1, b2, w)) ->
    Mid(infos, Some{Core{False{}, False{}, True{}, mine}}, i, e, b1, b2,
      M.heat(False{}, c, s, made, p, 40, turn, outs, w)):
  sent_ok(M.unload(outs, turn, w), infos, i, False{}, False{}, mine, c, s, made, M.within((p - 40 : U32)), turn,
    w, e, b1, b2,
    unload_hole(outs, turn, w, infos, Some{i}, worth(mine, M.Silicon{}),
      stock(mine, made, M.within((p - 40 : U32))), e, b1, b2, fit,
      hole_cast(infos, Some{i}, stock(mine, 1n+made, M.within((p - 40 : U32))),
        Nat.add(worth(mine, M.Silicon{}), stock(mine, made, M.within((p - 40 : U32)))), e, b1, b2, w,
        stock_succ(mine, made, M.within((p - 40 : U32))),
        hole_cast(infos, Some{i}, Nat.add(M.ones(mine), stock(mine, made, progress)),
          stock(mine, 1n+made, M.within((p - 40 : U32))), e, b1, b2, w,
          stock_done(mine, made, progress, M.within((p - 40 : U32)), j, et, e39, e0), h))),
    (%Equal.sym(Maybe<&2, Nat>, tick_of(M.within((p - 40 : U32))), Some{0n}, e0) :
      M.Yes(Maybe.is_some(&2, Nat, _)); {==}),
    hole_cast(infos, Some{i}, Nat.add(M.ones(mine), stock(mine, made, progress)),
      stock(mine, 1n+made, M.within((p - 40 : U32))), e, b1, b2, w,
      stock_done(mine, made, progress, M.within((p - 40 : U32)), j, et, e39, e0), h))

# One powered update with both inputs: a tick of progress, or a finished craft.
def heat_ok(unfinished: Bool, +p: U32, +j: Nat, st: StepB(unfinished, p, j), +mine: Bool, +c: Nat, +s: Nat,
  +made: Nat, +progress: U32, +turn: Nat, +outs: +List<M.Exit>, +w: M.Work, +infos: +List<Info>, +i: Nat, +e: Nat,
  +b1: Nat, +b2: Nat, +et: {tick_of(progress) == Some{j} : Maybe<&2, Nat>},
  +fit: M.Yes(all_fit(infos, outs, worth(mine, M.Silicon{}))),
  +h: Hole(infos, Some{i}, Nat.add(M.ones(mine), stock(mine, made, progress)), e, b1, b2, w)) ->
    Mid(infos, Some{Core{False{}, False{}, True{}, mine}}, i, e, b1, b2,
      M.heat(unfinished, c, s, made, p, 40, turn, outs, w)):
  match unfinished st:
    case True{} Inl{x}:
      (yes, e1) = x
      heat_more(p, j, e1, mine, c, s, made, progress, turn, outs, w, infos, i, e, b1, b2, et, h)
    case True{} Inr{x}:
      (e39, r) = x
      (no, e0) = r
      mid_no(infos, Some{Core{False{}, False{}, True{}, mine}}, i, e, b1, b2,
        M.heat(True{}, c, s, made, p, 40, turn, outs, w), A.true_false(no))
    case False{} Inl{x}:
      (yes, e1) = x
      mid_no(infos, Some{Core{False{}, False{}, True{}, mine}}, i, e, b1, b2,
        M.heat(False{}, c, s, made, p, 40, turn, outs, w), M.clash(yes))
    case False{} Inr{x}:
      (e39, r) = x
      (no, e0) = r
      heat_done(p, j, e39, e0, mine, c, s, made, progress, turn, outs, w, infos, i, e, b1, b2, et, fit, h)

def craft_t(+progress: U32, +j: Nat, tk: Ticked(progress, j, 40n), +mine: Bool, +c: Nat, +s: Nat, +made: Nat,
  +turn: Nat, +outs: +List<M.Exit>, +w: M.Work, +infos: +List<Info>, +i: Nat, +e: Nat, +b1: Nat, +b2: Nat,
  +et: {tick_of(progress) == Some{j} : Maybe<&2, Nat>},
  +fit: M.Yes(all_fit(infos, outs, worth(mine, M.Silicon{}))),
  +h: Hole(infos, Some{i}, Nat.add(M.ones(mine), stock(mine, made, progress)), e, b1, b2, w)) ->
    Mid(infos, Some{Core{False{}, False{}, True{}, mine}}, i, e, b1, b2,
      M.heat(U32.is_lt(M.rounded((progress + 1 : U32)), 40), c, s, made, M.rounded((progress + 1 : U32)), 40, turn,
        outs, w)):
  (px, lj) = tk
  heat_ok(U32.is_lt(M.rounded((progress + 1 : U32)), 40), M.rounded((progress + 1 : U32)), j,
    (%Equal.sym(U32, progress, U32.from_nat(j), px) : Step(_, j); table(j, lj)),
    mine, c, s, made, progress, turn, outs, w, infos, i, e, b1, b2, et, fit, h)

def craft_at(+progress: U32, t: Maybe<&2, Nat>, +et: {tick_of(progress) == t : Maybe<&2, Nat>},
  y: M.Yes(Maybe.is_some(&2, Nat, t)), +mine: Bool, +c: Nat, +s: Nat, +made: Nat,
  +turn: Nat, +outs: +List<M.Exit>, +w: M.Work, +infos: +List<Info>, +i: Nat, +e: Nat, +b1: Nat, +b2: Nat,
  +fit: M.Yes(all_fit(infos, outs, worth(mine, M.Silicon{}))),
  +h: Hole(infos, Some{i}, Nat.add(M.ones(mine), stock(mine, made, progress)), e, b1, b2, w)) ->
    Mid(infos, Some{Core{False{}, False{}, True{}, mine}}, i, e, b1, b2,
      M.heat(U32.is_lt(M.rounded((progress + 1 : U32)), 40), c, s, made, M.rounded((progress + 1 : U32)), 40, turn,
        outs, w)):
  match t:
    case None{}:
      mid_no(infos, Some{Core{False{}, False{}, True{}, mine}}, i, e, b1, b2,
        M.heat(U32.is_lt(M.rounded((progress + 1 : U32)), 40), c, s, made, M.rounded((progress + 1 : U32)), 40, turn,
          outs, w), M.clash(y))
    case Some{+j}:
      craft_t(progress, j, tick_sound(progress, j, et), mine, c, s, made, turn, outs, w, infos, i, e, b1, b2, et,
        fit, h)

def craft_ok(nc: Bool, ns: Bool, live: Bool, +mine: Bool, +c: Nat, +s: Nat, +made: Nat, +progress: U32, +turn: Nat,
  +outs: +List<M.Exit>, +w: M.Work, +infos: +List<Info>, +i: Nat, +e: Nat, +b1: Nat, +b2: Nat,
  +ok: M.Yes(clean(Core{nc, ns, live, mine}, M.Smelt{1n+c, 2n+s, made, progress, turn})),
  dead: M.Yes(live || (nc || ns)),
  +fit: M.Yes(imp(live, all_fit(infos, outs, worth(mine, M.Silicon{})))),
  +h: Hole(infos, Some{i}, Nat.add(M.ones(mine), stock(mine, made, progress)), e, b1, b2, w)) ->
    Mid(infos, Some{Core{nc, ns, live, mine}}, i, e, b1, b2,
      M.heat(U32.is_lt(M.rounded((progress + 1 : U32)), 40), c, s, made, M.rounded((progress + 1 : U32)), 40, turn,
        outs, w)):
  match nc ns live:
    case True{} ns live:
      mid_no(infos, Some{Core{True{}, ns, live, mine}}, i, e, b1, b2,
        M.heat(U32.is_lt(M.rounded((progress + 1 : U32)), 40), c, s, made, M.rounded((progress + 1 : U32)), 40, turn,
          outs, w), M.clash(ok))
    case False{} True{} live:
      mid_no(infos, Some{Core{False{}, True{}, live, mine}}, i, e, b1, b2,
        M.heat(U32.is_lt(M.rounded((progress + 1 : U32)), 40), c, s, made, M.rounded((progress + 1 : U32)), 40, turn,
          outs, w), M.clash(ok))
    case False{} False{} False{}:
      mid_no(infos, Some{Core{False{}, False{}, False{}, mine}}, i, e, b1, b2,
        M.heat(U32.is_lt(M.rounded((progress + 1 : U32)), 40), c, s, made, M.rounded((progress + 1 : U32)), 40, turn,
          outs, w), M.clash(dead))
    case False{} False{} True{}:
      craft_at(progress, tick_of(progress), {==}, ok, mine, c, s, made, turn, outs, w, infos, i, e, b1, b2, fit, h)

# A smelter crafts only if it is live; a counted one gains one tick of worth.
def cook_ok(powered: Bool, lt: Bool, coal: Nat, sand: Nat, +nc: Bool, +ns: Bool, +live: Bool, +mine: Bool,
  +made: Nat, +progress: U32, +turn: Nat, +outs: +List<M.Exit>, +w: M.Work, +infos: +List<Info>, +i: Nat, +e: Nat,
  +b1: Nat, +b2: Nat, +ok: M.Yes(clean(Core{nc, ns, live, mine}, M.Smelt{coal, sand, made, progress, turn})),
  dead: M.Yes(live || (Bool.not(powered) || (nc || ns))),
  +fit: M.Yes(imp(live, all_fit(infos, outs, worth(mine, M.Silicon{})))),
  +h: Hole(infos, Some{i}, Nat.add(M.ones(mine), stock(mine, made, progress)), e, b1, b2, w)) ->
    Mid(infos, Some{Core{nc, ns, live, mine}}, i, e, b1, b2,
      M.cook(powered && lt, coal, sand, made, progress, turn, 1, 40, outs, w)):
  match powered lt coal sand:
    case False{} lt c s:
      (ok, hole_drop(infos, Some{i}, M.ones(mine), stock(mine, made, progress), e, b1, b2, w, h))
    case True{} False{} c s:
      (ok, hole_drop(infos, Some{i}, M.ones(mine), stock(mine, made, progress), e, b1, b2, w, h))
    case True{} True{} 0n s:
      (ok, hole_drop(infos, Some{i}, M.ones(mine), stock(mine, made, progress), e, b1, b2, w, h))
    case True{} True{} 1n+c 0n:
      (ok, hole_drop(infos, Some{i}, M.ones(mine), stock(mine, made, progress), e, b1, b2, w, h))
    case True{} True{} 1n+c 1n:
      (ok, hole_drop(infos, Some{i}, M.ones(mine), stock(mine, made, progress), e, b1, b2, w, h))
    case True{} True{} 1n++c 2n++s:
      craft_ok(nc, ns, live, mine, c, s, made, progress, turn, outs, w, infos, i, e, b1, b2, ok, dead, fit, h)

# ---- Sound infos ----

def and1(a: Bool, -b: Bool, -c: Bool, -d: Bool, e: M.Yes(a && (b && (c && d)))) -> M.Yes(a):
  M.left(a, b && (c && d), e)

def and2(a: Bool, b: Bool, -c: Bool, -d: Bool, e: M.Yes(a && (b && (c && d)))) -> M.Yes(b):
  M.left(b, c && d, M.right(a, b && (c && d), e))

def and3(a: Bool, b: Bool, c: Bool, -d: Bool, e: M.Yes(a && (b && (c && d)))) -> M.Yes(c):
  M.left(c, d, M.right(b, c && d, M.right(a, b && (c && d), e)))

def and4(a: Bool, b: Bool, c: Bool, -d: Bool, e: M.Yes(a && (b && (c && d)))) -> M.Yes(d):
  M.right(c, d, M.right(b, c && d, M.right(a, b && (c && d), e)))

# A smelter under Nominal timing. One that is not live lacks power or an input;
# a live one unloads only where its silicon is worth no more than it is here.
def oven_ok(+infos: +List<Info>, +nc: Bool, +ns: Bool, +live: Bool, +mine: Bool, powered: Bool, gain: U32, full: U32,
  outs: +List<M.Exit>) -> Bool:
  U32.is_eq(gain, 1) && (U32.is_eq(full, 40) && ((live || (Bool.not(powered) || (nc || ns))) &&
    imp(live, all_fit(infos, outs, worth(mine, M.Silicon{})))))

def part_ok(+infos: +List<Info>, g: Info, q: M.Part) -> Bool:
  match g q:
    case Lane{+nc, +ns, +o} M.Track{speed, +exit, aligned}:
      track_ok(infos, nc, ns, o, exit)
    case Core{+nc, +ns, +live, +mine} M.Oven{powered, gain, full, outs}:
      oven_ok(infos, nc, ns, live, mine, powered, gain, full, outs)
    case Rest{} M.Fixed{}:
      True{}
    case _ _:
      False{}

def site_ok(+infos: +List<Info>, f: Maybe<&2, Info>, p: Maybe<&2, M.Part>) -> Bool:
  match f p:
    case None{} None{}:
      True{}
    case None{} Some{q}:
      False{}
    case Some{g} None{}:
      False{}
    case Some{g} Some{q}:
      part_ok(infos, g, q)

# ---- One update ----

def oven_upd(+infos: +List<Info>, +i: Nat, +nc: Bool, +ns: Bool, +live: Bool, +mine: Bool, +powered: Bool, +gain: U32,
  +full: U32, +outs: +List<M.Exit>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +fire: Bool,
  +w: M.Work, +e: Nat, +b1: Nat, +b2: Nat,
  +st: M.Yes(oven_ok(infos, nc, ns, live, mine, powered, gain, full, outs)),
  +ok: M.Yes(clean(Core{nc, ns, live, mine}, M.Smelt{coal, sand, made, progress, turn})),
  +h: Hole(infos, Some{i}, Nat.add(M.ones(mine), stock(mine, made, progress)), e, b1, b2, w)) ->
    Mid(infos, Some{Core{nc, ns, live, mine}}, i, e, b1, b2,
      M.dump(fire, outs, M.cook(powered && Nat.is_lt(made, 10n), coal, sand, made, progress, turn, gain, full, outs, w))):
  %Equal.sym(U32, gain, 1, M.u32_sound(gain, 1, and1(U32.is_eq(gain, 1), U32.is_eq(full, 40),
      live || (Bool.not(powered) || (nc || ns)), imp(live, all_fit(infos, outs, worth(mine, M.Silicon{}))), st))) :
    Mid(infos, Some{Core{nc, ns, live, mine}}, i, e, b1, b2,
      M.dump(fire, outs, M.cook(powered && Nat.is_lt(made, 10n), coal, sand, made, progress, turn, _, full, outs, w)))
  %Equal.sym(U32, full, 40, M.u32_sound(full, 40, and2(U32.is_eq(gain, 1), U32.is_eq(full, 40),
      live || (Bool.not(powered) || (nc || ns)), imp(live, all_fit(infos, outs, worth(mine, M.Silicon{}))), st))) :
    Mid(infos, Some{Core{nc, ns, live, mine}}, i, e, b1, b2,
      M.dump(fire, outs, M.cook(powered && Nat.is_lt(made, 10n), coal, sand, made, progress, turn, 1, _, outs, w)))
  dump_ok(fire, M.cook(powered && Nat.is_lt(made, 10n), coal, sand, made, progress, turn, 1, 40, outs, w), live, infos,
    i, nc, ns, mine, outs, e, b1, b2,
    and4(U32.is_eq(gain, 1), U32.is_eq(full, 40), live || (Bool.not(powered) || (nc || ns)),
      imp(live, all_fit(infos, outs, worth(mine, M.Silicon{}))), st),
    cook_ok(powered, Nat.is_lt(made, 10n), coal, sand, nc, ns, live, mine, made, progress, turn, outs, w, infos, i, e,
      b1, b2, ok,
      and3(U32.is_eq(gain, 1), U32.is_eq(full, 40), live || (Bool.not(powered) || (nc || ns)),
        imp(live, all_fit(infos, outs, worth(mine, M.Silicon{}))), st),
      and4(U32.is_eq(gain, 1), U32.is_eq(full, 40), live || (Bool.not(powered) || (nc || ns)),
        imp(live, all_fit(infos, outs, worth(mine, M.Silicon{}))), st), h))

def core_upd(c: M.Cell, +infos: +List<Info>, +i: Nat, +nc: Bool, +ns: Bool, +live: Bool, +mine: Bool, +powered: Bool,
  +gain: U32, +full: U32, +outs: +List<M.Exit>, +fire: Bool, +w: M.Work, +e: Nat, +b1: Nat, +b2: Nat,
  +st: M.Yes(oven_ok(infos, nc, ns, live, mine, powered, gain, full, outs)),
  +ok: M.Yes(clean(Core{nc, ns, live, mine}, c)),
  +h: Hole(infos, Some{i}, Nat.add(M.ones(mine), psi(Core{nc, ns, live, mine}, c)), e, b1, b2, w)) ->
    Mid(infos, Some{Core{nc, ns, live, mine}}, i, e, b1, b2,
      M.update(Some{M.Oven{powered, gain, full, outs}}, c, fire, w)):
  match c:
    case M.Belt{+load, +low, +nap}:
      mid_no(infos, Some{Core{nc, ns, live, mine}}, i, e, b1, b2, M.Moved{M.Belt{load, low, nap}, w}, M.clash(ok))
    case M.Smelt{+coal, +sand, +made, +progress, +turn}:
      oven_upd(infos, i, nc, ns, live, mine, powered, gain, full, outs, coal, sand, made, progress, turn, fire, w, e,
        b1, b2, st, ok, h)
    case M.Still{}:
      mid_no(infos, Some{Core{nc, ns, live, mine}}, i, e, b1, b2, M.Moved{M.Still{}, w}, M.clash(ok))

def belt_upd(c: M.Cell, +infos: +List<Info>, +i: Nat, +nc: Bool, +ns: Bool, +o: Bool, +speed: U32, +exit: M.Exit,
  +aligned: Bool, +fire: Bool, w: M.Work, +e: Nat, +b1: Nat, +b2: Nat,
  +tk: M.Yes(track_ok(infos, nc, ns, o, exit)), +ok: M.Yes(clean(Lane{nc, ns, o}, c)),
  +h: Hole(infos, Some{i}, psi(Lane{nc, ns, o}, c), e, b1, b2, w)) ->
    Mid(infos, Some{Lane{nc, ns, o}}, i, e, b1, b2, M.update(Some{M.Track{speed, exit, aligned}}, c, fire, w)):
  match c:
    case M.Belt{load, low, +nap}:
      match w:
        case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
          roll_ok(load, infos, i, nc, ns, o, nap, speed, exit, M.limit(aligned, exit, cells),
            M.Work{cells, done, todo, sold, wrong, lost}, e, b1, b2, tk, ok, h)
    case M.Smelt{coal, sand, made, progress, turn}:
      (ok, h)
    case M.Still{}:
      (ok, h)

def part_upd(g: Info, q: M.Part, +c: M.Cell, +fire: Bool, +w: M.Work, +infos: +List<Info>, +i: Nat, +e: Nat, +b1: Nat,
  +b2: Nat, +st: M.Yes(part_ok(infos, g, q)), +ok: M.Yes(clean(g, c)),
  +h: Hole(infos, Some{i}, Nat.add(kappa(g), psi(g, c)), e, b1, b2, w)) ->
    Mid(infos, Some{g}, i, e, b1, b2, M.update(Some{q}, c, fire, w)):
  match g q:
    case Lane{+nc, +ns, +o} M.Track{+speed, +exit, +aligned}:
      belt_upd(c, infos, i, nc, ns, o, speed, exit, aligned, fire, w, e, b1, b2, st, ok, h)
    case Lane{+nc, +ns, +o} M.Oven{+powered, +gain, +full, +outs}:
      mid_no(infos, Some{Lane{nc, ns, o}}, i, e, b1, b2, M.update(Some{M.Oven{powered, gain, full, outs}}, c, fire, w),
        M.clash(st))
    case Lane{+nc, +ns, +o} M.Fixed{}:
      mid_no(infos, Some{Lane{nc, ns, o}}, i, e, b1, b2, M.update(Some{M.Fixed{}}, c, fire, w), M.clash(st))
    case Core{+nc, +ns, +live, +mine} M.Track{+speed, +exit, +aligned}:
      mid_no(infos, Some{Core{nc, ns, live, mine}}, i, e, b1, b2,
        M.update(Some{M.Track{speed, exit, aligned}}, c, fire, w), M.clash(st))
    case Core{+nc, +ns, +live, +mine} M.Oven{+powered, +gain, +full, +outs}:
      core_upd(c, infos, i, nc, ns, live, mine, powered, gain, full, outs, fire, w, e, b1, b2, st, ok, h)
    case Core{+nc, +ns, +live, +mine} M.Fixed{}:
      mid_no(infos, Some{Core{nc, ns, live, mine}}, i, e, b1, b2, M.update(Some{M.Fixed{}}, c, fire, w), M.clash(st))
    case Rest{} M.Track{+speed, +exit, +aligned}:
      mid_no(infos, Some{Rest{}}, i, e, b1, b2, M.update(Some{M.Track{speed, exit, aligned}}, c, fire, w), M.clash(st))
    case Rest{} M.Oven{+powered, +gain, +full, +outs}:
      mid_no(infos, Some{Rest{}}, i, e, b1, b2, M.update(Some{M.Oven{powered, gain, full, outs}}, c, fire, w),
        M.clash(st))
    case Rest{} M.Fixed{}:
      (ok, h)

# Updating a cell whose info fits its part.
def update_ok(part: Maybe<&2, M.Part>, f: Maybe<&2, Info>, +c: M.Cell, +fire: Bool, +w: M.Work, +infos: +List<Info>,
  +i: Nat, +e: Nat, +b1: Nat, +b2: Nat, +st: M.Yes(site_ok(infos, f, part)), +ok: InfoOk(f, c),
  +h: Hole(infos, Some{i}, Nat.add(kappa_of(f), psi_of(f, c)), e, b1, b2, w)) ->
    Mid(infos, f, i, e, b1, b2, M.update(part, c, fire, w)):
  match part f:
    case None{} None{}:
      mid_no(infos, None{}, i, e, b1, b2, M.Moved{c, w}, ok)
    case None{} Some{+g}:
      mid_no(infos, Some{g}, i, e, b1, b2, M.Moved{c, w}, M.clash(st))
    case Some{+q} None{}:
      mid_no(infos, None{}, i, e, b1, b2, M.update(Some{q}, c, fire, w), M.clash(st))
    case Some{q} Some{g}:
      part_upd(g, q, c, fire, w, infos, i, e, b1, b2, st, ok, h)

# ---- The update loop ----

def total_close(+ps: Nat, +pxs: Nat, +pxn: Nat, +sold: Nat, +c: Nat, +b: Nat,
  p1: I.covers(total(ps, pxs, sold, c), b), cl: I.covers(pxn, Nat.add(ps, pxs))) ->
    I.covers(total(0n, pxn, sold, c), b):
  Rep.le_trans(total(0n, pxn, sold, c), total(ps, pxs, sold, c), b,
    (%A.add_assoc(ps, pxs, rest(sold, c)) : I.covers(total(0n, pxn, sold, c), _)
     I.combine(pxn, Nat.add(ps, pxs), rest(sold, c), rest(sold, c), cl, Rep.le_refl(rest(sold, c)))), p1)

def total_open(+kap: Nat, +ps: Nat, +pxs: Nat, +pxn: Nat, +sold: Nat, +cr: Nat, +b: Nat,
  p1: I.covers(total(0n, pxn, sold, Nat.add(kap, cr)), b), op: I.covers(Nat.add(ps, pxs), pxn)) ->
    I.covers(total(Nat.add(kap, ps), pxs, sold, cr), b):
  Rep.le_trans(total(Nat.add(kap, ps), pxs, sold, cr), total(0n, pxn, sold, Nat.add(kap, cr)), b,
    (%assoc_r(kap, ps, Nat.add(pxs, rest(sold, cr))) : I.covers(_, total(0n, pxn, sold, Nat.add(kap, cr)))
     %A.add_assoc(ps, pxs, rest(sold, cr)) : I.covers(Nat.add(kap, _), total(0n, pxn, sold, Nat.add(kap, cr)))
     %A.add_left_comm(Nat.add(ps, pxs), kap, rest(sold, cr)) : I.covers(_, total(0n, pxn, sold, Nat.add(kap, cr)))
     %A.add_left_comm(Nat.mul(sold, 40n), kap, cr) :
       I.covers(Nat.add(Nat.add(ps, pxs), _), total(0n, pxn, sold, Nat.add(kap, cr)))
     I.combine(Nat.add(ps, pxs), pxn, rest(sold, Nat.add(kap, cr)), rest(sold, Nat.add(kap, cr)), op,
       Rep.le_refl(rest(sold, Nat.add(kap, cr))))), p1)

def total_less(+px: Nat, +sold: Nat, +kap: Nat, +cr: Nat, +b: Nat,
  p1: I.covers(total(0n, px, sold, Nat.add(kap, cr)), b)) -> I.covers(total(0n, px, sold, cr), b):
  Rep.le_trans(total(0n, px, sold, cr), total(0n, px, sold, Nat.add(kap, cr)), b,
    I.combine(px, px, rest(sold, cr), rest(sold, Nat.add(kap, cr)), Rep.le_refl(px),
      I.combine(Nat.mul(sold, 40n), Nat.mul(sold, 40n), cr, Nat.add(kap, cr), Rep.le_refl(Nat.mul(sold, 40n)),
        I.prepend(cr, kap, cr, Rep.le_refl(cr)))), p1)

# Storing the updated cell and filing it under done (or dropping a sleeper).
def requeue_ok(gone: Bool, +c: M.Cell, +i: Nat, w: M.Work, +infos: +List<Info>, +b1: Nat, +b2: Nat,
  +ok: InfoOk(info_at(infos, i), c),
  +h: Hole(infos, Some{i}, psi_of(info_at(infos, i), c), kappa_of(info_at(infos, i)), b1, b2, w)) ->
    Hole(infos, None{}, 0n, 0n, b1, b2, M.requeue(gone, c, i, w)):
  match gone w:
    case True{} M.Work{+cells, +done, +todo, +sold, wrong, lost}:
      (cl, r) = h
      (p1, p2) = r
      (clean_set(infos, cells, i, c, cl, ok),
        ((%Equal.sym(Nat, cnt(infos, M.swap(todo)), cnt(infos, todo), cnt_swap(infos, todo)) :
            I.covers(total(0n, pex(infos, M.put(cells, i, c), None{}), sold, _), b1)
          total_close(psi_of(info_at(infos, i), c), pex(infos, cells, Some{i}), pex(infos, M.put(cells, i, c), None{}),
            sold, cnt(infos, todo), b1, p1, close_hole(infos, cells, i, c))),
         (%Equal.sym(Nat, cnt(infos, M.swap(todo)), cnt(infos, todo), cnt_swap(infos, todo)) :
            I.covers(Nat.add(cnt(infos, done), _), b2)
          Rep.le_trans(Nat.add(cnt(infos, done), cnt(infos, todo)),
            Nat.add(kappa_of(info_at(infos, i)), Nat.add(cnt(infos, done), cnt(infos, todo))), b2,
            I.prepend(Nat.add(cnt(infos, done), cnt(infos, todo)), kappa_of(info_at(infos, i)),
              Nat.add(cnt(infos, done), cnt(infos, todo)), Rep.le_refl(Nat.add(cnt(infos, done), cnt(infos, todo)))),
            p2))))
    case False{} M.Work{+cells, +done, +todo, +sold, wrong, lost}:
      (cl, r) = h
      (p1, p2) = r
      (clean_set(infos, cells, i, c, cl, ok),
        (total_close(psi_of(info_at(infos, i), c), pex(infos, cells, Some{i}), pex(infos, M.put(cells, i, c), None{}),
            sold, cnt(infos, todo), b1, p1, close_hole(infos, cells, i, c)),
         (%assoc_r(kappa_of(info_at(infos, i)), cnt(infos, done), cnt(infos, todo)) : I.covers(_, b2)
          p2)))

def settle_ok(+i: Nat, r: M.Moved, +infos: +List<Info>, +b1: Nat, +b2: Nat,
  m: Mid(infos, info_at(infos, i), i, kappa_of(info_at(infos, i)), b1, b2, r)) ->
    Hole(infos, None{}, 0n, 0n, b1, b2, M.settle(i, r)):
  match r:
    case M.Moved{+c, +w}:
      (ok, h) = m
      requeue_ok(M.asleep(c), c, i, w, infos, b1, b2, ok, h)

def visit_ok(cell: Maybe<&2, M.Cell>, +part: Maybe<&2, M.Part>, +i: Nat, +fire: Bool, +cells: +List<M.Cell>,
  +done: +List<Nat>, +more: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +infos: +List<Info>, +b1: Nat, +b2: Nat,
  at: {M.look(cells, i) == cell : Maybe<&2, M.Cell>}, +mo: MaybeOk(info_at(infos, i), cell),
  +st: M.Yes(site_ok(infos, info_at(infos, i), part)),
  +h: Hole(infos, None{}, 0n, 0n, b1, b2, M.Work{cells, done, i <> more, sold, wrong, lost})) ->
    Hole(infos, None{}, 0n, 0n, b1, b2,
      M.visit(cell, part, i, fire, M.Work{cells, done, more, sold, wrong, lost})):
  match cell:
    case None{}:
      (cl, r) = h
      (p1, p2) = r
      (cl, (total_less(pex(infos, cells, None{}), sold, kappa_of(info_at(infos, i)), cnt(infos, more), b1, p1),
        (%assoc_r(kappa_of(info_at(infos, i)), cnt(infos, done), cnt(infos, more)) : I.covers(_, b2)
         %A.add_left_comm(cnt(infos, done), kappa_of(info_at(infos, i)), cnt(infos, more)) : I.covers(_, b2)
         p2)))
    case Some{+c}:
      (cl, r) = h
      (p1, p2) = r
      settle_ok(i, M.update(part, c, fire, M.Work{cells, done, more, sold, wrong, lost}), infos, b1, b2,
        update_ok(part, info_at(infos, i), c, fire, M.Work{cells, done, more, sold, wrong, lost}, infos, i,
          kappa_of(info_at(infos, i)), b1, b2, st, mo,
          (cl, (total_open(kappa_of(info_at(infos, i)), psi_of(info_at(infos, i), c), pex(infos, cells, Some{i}),
              pex(infos, cells, None{}), sold, cnt(infos, more), b1, p1, open_hole(infos, cells, i, c, at)),
            (%A.add_left_comm(cnt(infos, done), kappa_of(info_at(infos, i)), cnt(infos, more)) : I.covers(_, b2)
             p2)))))

def sites_ok(+all: +List<Info>, infos: +List<Info>, parts: +List<M.Part>) -> Bool:
  match infos parts:
    case Nil{} Nil{}:
      True{}
    case Con{g, gs} Con{q, qs}:
      part_ok(all, g, q) && sites_ok(all, gs, qs)
    case _ _:
      False{}

def site_at(+all: +List<Info>, infos: +List<Info>, parts: +List<M.Part>, i: Nat,
  s: M.Yes(sites_ok(all, infos, parts))) ->
    M.Yes(site_ok(all, List.get(&2, Info, infos, i), List.get(&2, M.Part, parts, i))):
  match infos parts i:
    case Nil{} Nil{} i:
      {==}
    case Nil{} Con{+q, +qs} i:
      Empty.absurd(M.Yes(site_ok(all, None{}, List.get(&2, M.Part, q <> qs, i))), M.clash(s))
    case Con{+g, +gs} Nil{} i:
      Empty.absurd(M.Yes(site_ok(all, List.get(&2, Info, g <> gs, i), None{})), M.clash(s))
    case Con{g, gs} Con{q, qs} 0n:
      M.left(part_ok(all, g, q), sites_ok(all, gs, qs), s)
    case Con{g, gs} Con{q, qs} 1n+j:
      site_at(all, gs, qs, j, M.right(part_ok(all, g, q), sites_ok(all, gs, qs), s))

# The whole update loop keeps the bounds.
def run_ok(fuel: Nat, +parts: +List<M.Part>, +fire: Bool, w: M.Work, +infos: +List<Info>, +b1: Nat, +b2: Nat,
  +snd: M.Yes(sites_ok(infos, infos, parts)), +h: Hole(infos, None{}, 0n, 0n, b1, b2, w)) ->
    Hole(infos, None{}, 0n, 0n, b1, b2, M.run(fuel, parts, fire, w)):
  match fuel:
    case 0n:
      match w:
        case M.Work{cells, done, todo, sold, wrong, lost}:
          match todo:
            case Nil{}:
              h
            case Con{i, more}:
              h
    case 1n+f:
      match w:
        case M.Work{+cells, +done, todo, +sold, +wrong, +lost}:
          match todo:
            case Nil{}:
              h
            case Con{+i, +more}:
              (cl, r) = h
              run_ok(f, parts, fire, M.visit(M.look(cells, i), List.get(&2, M.Part, parts, i), i, fire,
                  M.Work{cells, done, more, sold, wrong, lost}), infos, b1, b2, snd,
                visit_ok(M.look(cells, i), List.get(&2, M.Part, parts, i), i, fire, cells, done, more, sold, wrong,
                  lost, infos, b1, b2, {==}, clean_get(infos, cells, i, cl), site_at(infos, infos, parts, i, snd), h))

# ---- Feeds ----

# A feed's belt takes its item, which counts for nothing there.
def feed_ok(+infos: +List<Info>, f: P.Feed) -> Bool:
  match f:
    case P.Feed{port, side, item, rate}:
      match port:
        case None{}:
          True{}
        case Some{i}:
          takes(info_at(infos, i), item, 0n)

def feeds_ok(+infos: +List<Info>, fs: +List<P.Feed>) -> Bool:
  match fs:
    case Nil{}:
      True{}
    case Con{f, rest}:
      feed_ok(infos, f) && feeds_ok(infos, rest)

def FillOk(+infos: +List<Info>, +b1: Nat, +b2: Nat, f: M.Fill) -> Data:
  match f:
    case M.Fill{level, count, w}:
      Hole(infos, None{}, 0n, 0n, b1, b2, w)

def PourOk(+infos: +List<Info>, +b1: Nat, +b2: Nat, p: P.Pour) -> Data:
  match p:
    case P.Pour{levels, coal, sand, w}:
      Hole(infos, None{}, 0n, 0n, b1, b2, w)

def fed_hole(took: Maybe<&2, M.Work>, +level: Nat, +unit: Nat, +count: Nat, +w: M.Work, +infos: +List<Info>, +b1: Nat,
  +b2: Nat, +mh: MaybeHole(infos, None{}, 0n, 0n, b1, b2, took), +h: Hole(infos, None{}, 0n, 0n, b1, b2, w)) ->
    FillOk(infos, b1, b2, M.fed(took, level, unit, count, w)):
  match took:
    case Some{v}:
      mh
    case None{}:
      h

def fill_go_hole(n: Nat, +port: Nat, +side: Bool, +unit: Nat, +item: M.Item, f: M.Fill, +infos: +List<Info>, +b1: Nat,
  +b2: Nat, +tk: M.Yes(takes(info_at(infos, port), item, 0n)), +fo: FillOk(infos, b1, b2, f)) ->
    FillOk(infos, b1, b2, P.fill.go(n, port, side, unit, item, f)):
  match n:
    case 0n:
      fo
    case 1n+p:
      match f:
        case M.Fill{+level, +count, +w}:
          fill_go_hole(p, port, side, unit, item,
            M.fed(M.exits(Nat.is_le(unit, level), M.Into{port, side}, item, w), level, unit, count, w), infos, b1, b2,
            tk, fed_hole(M.exits(Nat.is_le(unit, level), M.Into{port, side}, item, w), level, unit, count, w, infos,
              b1, b2, exits_hole(Nat.is_le(unit, level), infos, None{}, M.Into{port, side}, item, 0n, 0n, 0n, b1, b2,
                w, tk, fo), fo))

def capped_hole(+unit: Nat, f: M.Fill, +infos: +List<Info>, +b1: Nat, +b2: Nat, fo: FillOk(infos, b1, b2, f)) ->
    FillOk(infos, b1, b2, M.capped(unit, f)):
  match f:
    case M.Fill{level, count, w}:
      fo

def fill_hole(f: P.Feed, +level: Nat, +w: M.Work, +infos: +List<Info>, +b1: Nat, +b2: Nat,
  +fk: M.Yes(feed_ok(infos, f)), +h: Hole(infos, None{}, 0n, 0n, b1, b2, w)) ->
    FillOk(infos, b1, b2, P.fill(f, level, w)):
  match f:
    case P.Feed{port, +side, +item, +rate}:
      match port:
        case None{}:
          h
        case Some{+i}:
          capped_hole(Rate.den(rate), P.fill.go(3n, i, side, Rate.den(rate), item,
              M.Fill{Nat.add(Rate.num(rate), level), 0n, w}), infos, b1, b2,
            fill_go_hole(3n, i, side, Rate.den(rate), item, M.Fill{Nat.add(Rate.num(rate), level), 0n, w}, infos, b1,
              b2, fk, h))

def absorb_hole(f: M.Fill, acc: P.Pour, item: M.Item, +infos: +List<Info>, +b1: Nat, +b2: Nat,
  +fo: FillOk(infos, b1, b2, f)) -> PourOk(infos, b1, b2, P.absorb(f, acc, item)):
  match f:
    case M.Fill{level, count, w}:
      match acc:
        case P.Pour{levels, coal, sand, old}:
          match item:
            case M.Coal{}:
              fo
            case M.Sand{}:
              fo
            case M.Silicon{}:
              fo

def work_hole(acc: P.Pour, +infos: +List<Info>, +b1: Nat, +b2: Nat, po: PourOk(infos, b1, b2, acc)) ->
    Hole(infos, None{}, 0n, 0n, b1, b2, P.work_of(acc)):
  match acc:
    case P.Pour{levels, coal, sand, w}:
      po

def pour_hole(feeds: +List<P.Feed>, +levels: +List<Nat>, +acc: P.Pour, +infos: +List<Info>, +b1: Nat, +b2: Nat,
  +fs: M.Yes(feeds_ok(infos, feeds)), +po: PourOk(infos, b1, b2, acc)) ->
    PourOk(infos, b1, b2, P.pour(feeds, levels, acc)):
  match feeds:
    case Nil{}:
      po
    case Con{+f, more}:
      pour_hole(more, P.tail0(levels), P.absorb(P.fill(f, P.head0(levels), P.work_of(acc)), acc, P.item_of(f)), infos,
        b1, b2, M.right(feed_ok(infos, f), feeds_ok(infos, more), fs),
        absorb_hole(P.fill(f, P.head0(levels), P.work_of(acc)), acc, P.item_of(f), infos, b1, b2,
          fill_hole(f, P.head0(levels), P.work_of(acc), infos, b1, b2,
            M.left(feed_ok(infos, f), feeds_ok(infos, more), fs), work_hole(acc, infos, b1, b2, po))))

def ran_hole(+parts: +List<M.Part>, +clock: Nat, p: P.Pour, +infos: +List<Info>, +b1: Nat, +b2: Nat,
  +snd: M.Yes(sites_ok(infos, infos, parts)), +po: PourOk(infos, b1, b2, p)) ->
    PourOk(infos, b1, b2, P.ran(parts, clock, p)):
  match p:
    case P.Pour{levels, coal, sand, +w}:
      run_ok(Nat.mul(4n, List.length(&2, M.Part, parts)), parts, Nat.is_eq(clock, 0n), w, infos, b1, b2, snd, po)

# ---- One tick ----

# The infos fit the plant.
def sound(+infos: +List<Info>, m: P.Plant) -> Bool:
  match m:
    case P.Plant{parts, feeds}:
      sites_ok(infos, infos, parts) && feeds_ok(infos, feeds)

def cells_of(s: P.State) -> +List<M.Cell>:
  match s:
    case P.State{cells, order, levels, clock, fault}:
      cells

def order_of(s: P.State) -> +List<Nat>:
  match s:
    case P.State{cells, order, levels, clock, fault}:
      order

# The potential of a state, and its counted smelters still awake in the order.
def pot(+infos: +List<Info>, s: P.State) -> Nat:
  pex(infos, cells_of(s), None{})

def awake(+infos: +List<Info>, s: P.State) -> Nat:
  cnt(infos, order_of(s))

def sold_of(r: P.After) -> Nat:
  M.silicon_in(P.report_of(r))

# After a tick: clean, the delivered silicon is paid for, no more smelters.
def Paid(+infos: +List<Info>, +p0: Nat, +a0: Nat, +r: P.After) -> Data:
  M.Both(Clean(infos, cells_of(P.state_after(r))),
    M.Both(I.covers(Nat.add(pot(infos, P.state_after(r)), Nat.mul(sold_of(r), 40n)), Nat.add(p0, a0)),
      I.covers(awake(infos, P.state_after(r)), a0)))

def deliver_le(fault: Bool, +sold: Nat) -> I.covers(Nat.mul(M.deliver(fault, sold), 40n), Nat.mul(sold, 40n)):
  match fault:
    case True{}:
      Unit{}
    case False{}:
      Rep.le_refl(Nat.mul(sold, 40n))

def close_paid(+feeds: +List<P.Feed>, p: P.Pour, +clock: Nat, +fault: Bool, +infos: +List<Info>, +p0: Nat, +a0: Nat,
  +po: PourOk(infos, Nat.add(p0, a0), a0, p)) -> Paid(infos, p0, a0, P.close(feeds, p, clock, fault)):
  match p:
    case P.Pour{levels, coal, sand, w}:
      match w:
        case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
          (cl, r) = po
          (p1, p2) = r
          (cl,
            (Rep.le_trans(
                Nat.add(pex(infos, cells, None{}),
                  Nat.mul(M.deliver(fault || (lost || (wrong || Bool.not(P.pure_all(feeds, cells)))), sold), 40n)),
                total(0n, pex(infos, cells, None{}), sold, cnt(infos, todo)), Nat.add(p0, a0),
                I.combine(pex(infos, cells, None{}), pex(infos, cells, None{}),
                  Nat.mul(M.deliver(fault || (lost || (wrong || Bool.not(P.pure_all(feeds, cells)))), sold), 40n),
                  rest(sold, cnt(infos, todo)), Rep.le_refl(pex(infos, cells, None{})),
                  Rep.le_trans(
                    Nat.mul(M.deliver(fault || (lost || (wrong || Bool.not(P.pure_all(feeds, cells)))), sold), 40n),
                    Nat.mul(sold, 40n), rest(sold, cnt(infos, todo)),
                    deliver_le(fault || (lost || (wrong || Bool.not(P.pure_all(feeds, cells)))), sold),
                    I.base(Nat.mul(sold, 40n), cnt(infos, todo)))), p1),
             (%Equal.sym(Nat, cnt(infos, List.reverse.go(&2, Nat, done, todo)),
                  Nat.add(cnt(infos, done), cnt(infos, todo)), cnt_rev(infos, done, todo)) : I.covers(_, a0)
              p2)))

# One tick of a plant with sound infos, from a clean state.
def tick_paid(+m: P.Plant, s: P.State, +infos: +List<Info>, +snd: M.Yes(sound(infos, m)),
  cl: Clean(infos, cells_of(s))) -> Paid(infos, pot(infos, s), awake(infos, s), P.tick(m, s)):
  match m:
    case P.Plant{+parts, +feeds}:
      match s:
        case P.State{+cells, +order, +levels, +clock, +fault}:
          close_paid(feeds, P.ran(parts, M.later(clock), P.pour(feeds, levels,
              P.Pour{Nil{}, 0n, 0n, M.Work{cells, Nil{}, order, 0n, False{}, False{}}})), M.later(clock), fault, infos,
            pex(infos, cells, None{}), cnt(infos, order),
            ran_hole(parts, M.later(clock), P.pour(feeds, levels,
                P.Pour{Nil{}, 0n, 0n, M.Work{cells, Nil{}, order, 0n, False{}, False{}}}), infos,
              Nat.add(pex(infos, cells, None{}), cnt(infos, order)), cnt(infos, order),
              M.left(sites_ok(infos, infos, parts), feeds_ok(infos, feeds), snd),
              pour_hole(feeds, levels, P.Pour{Nil{}, 0n, 0n, M.Work{cells, Nil{}, order, 0n, False{}, False{}}}, infos,
                Nat.add(pex(infos, cells, None{}), cnt(infos, order)), cnt(infos, order),
                M.right(sites_ok(infos, infos, parts), feeds_ok(infos, feeds), snd),
                (cl, (Rep.le_refl(Nat.add(pex(infos, cells, None{}), cnt(infos, order))),
                  Rep.le_refl(cnt(infos, order)))))))

# ---- Many ticks ----

def Inv(+infos: +List<Info>, x: P.Live) -> Data:
  match x:
    case P.Live{m, s}:
      M.Both(M.Yes(sound(infos, m)), Clean(infos, cells_of(s)))

def lpot(+infos: +List<Info>, x: P.Live) -> Nat:
  match x:
    case P.Live{m, s}:
      pot(infos, s)

def lawake(+infos: +List<Info>, x: P.Live) -> Nat:
  match x:
    case P.Live{m, s}:
      awake(infos, s)

def Stepped(+infos: +List<Info>, +p0: Nat, +a0: Nat, +y: P.Live, +o: Nat) -> Data:
  M.Both(Inv(infos, y), M.Both(I.covers(Nat.add(lpot(infos, y), Nat.mul(o, 40n)), Nat.add(p0, a0)),
    I.covers(lawake(infos, y), a0)))

def after_stepped(+m: P.Plant, r: P.After, +infos: +List<Info>, +p0: Nat, +a0: Nat, snd: M.Yes(sound(infos, m)),
  pd: Paid(infos, p0, a0, r)) -> Stepped(infos, p0, a0, P.after(m, r), sold_of(r)):
  match r:
    case P.After{s, report}:
      (cl, more) = pd
      ((snd, cl), more)

def step_live(+m: P.Plant, +s: P.State, +infos: +List<Info>, +snd: M.Yes(sound(infos, m)),
  cl: Clean(infos, cells_of(s))) ->
    Stepped(infos, pot(infos, s), awake(infos, s), P.step(P.Live{m, s}), P.silicon(P.Live{m, s})):
  after_stepped(m, P.tick(m, s), infos, pot(infos, s), awake(infos, s), snd, tick_paid(m, s, infos, snd, cl))

def step_stepped(x: P.Live, +infos: +List<Info>, inv: Inv(infos, x)) ->
    Stepped(infos, lpot(infos, x), lawake(infos, x), P.step(x), P.silicon(x)):
  match x:
    case P.Live{+m, +s}:
      (snd, cl) = inv
      step_live(m, s, infos, snd, cl)

def made_sum(+o: Nat, +m2: Nat, +p2: Nat, +a2: Nat, +p0: Nat, +a0: Nat, +k: Nat,
  c1: I.covers(Nat.add(p2, Nat.mul(o, 40n)), Nat.add(p0, a0)), +c2: I.covers(a2, a0),
  ih: I.covers(Nat.mul(m2, 40n), Nat.add(p2, Nat.mul(k, a2)))) ->
    I.covers(Nat.mul(Nat.add(o, m2), 40n), Nat.add(p0, Nat.add(a0, Nat.mul(k, a0)))):
  %Equal.sym(Nat, Nat.mul(Nat.add(o, m2), 40n), Nat.add(Nat.mul(o, 40n), Nat.mul(m2, 40n)), A.add_mul(o, m2, 40n)) :
    I.covers(_, Nat.add(p0, Nat.add(a0, Nat.mul(k, a0))))
  %A.add_assoc(p0, a0, Nat.mul(k, a0)) : I.covers(Nat.add(Nat.mul(o, 40n), Nat.mul(m2, 40n)), _)
  Rep.le_trans(Nat.add(Nat.mul(o, 40n), Nat.mul(m2, 40n)), Nat.add(Nat.add(p2, Nat.mul(o, 40n)), Nat.mul(k, a0)),
    Nat.add(Nat.add(p0, a0), Nat.mul(k, a0)),
    (%assoc_r(p2, Nat.mul(o, 40n), Nat.mul(k, a0)) : I.covers(Nat.add(Nat.mul(o, 40n), Nat.mul(m2, 40n)), _)
     %A.add_left_comm(Nat.mul(o, 40n), p2, Nat.mul(k, a0)) : I.covers(Nat.add(Nat.mul(o, 40n), Nat.mul(m2, 40n)), _)
     I.combine(Nat.mul(o, 40n), Nat.mul(o, 40n), Nat.mul(m2, 40n), Nat.add(p2, Nat.mul(k, a0)),
       Rep.le_refl(Nat.mul(o, 40n)),
       Rep.le_trans(Nat.mul(m2, 40n), Nat.add(p2, Nat.mul(k, a2)), Nat.add(p2, Nat.mul(k, a0)), ih,
         I.combine(p2, p2, Nat.mul(k, a2), Nat.mul(k, a0), Rep.le_refl(p2), C.le_scale(k, a2, a0, c2))))),
    I.combine(Nat.add(p2, Nat.mul(o, 40n)), Nat.add(p0, a0), Nat.mul(k, a0), Nat.mul(k, a0), c1,
      Rep.le_refl(Nat.mul(k, a0))))

def made_next(+k: Nat, +x: P.Live, +infos: +List<Info>,
  sp: Stepped(infos, lpot(infos, x), lawake(infos, x), P.step(x), P.silicon(x)),
  ih: Inv(infos, P.step(x)) -> I.covers(Nat.mul(C.made(~P.Live, ~P.step, ~P.silicon, k, P.step(x)), 40n),
    Nat.add(lpot(infos, P.step(x)), Nat.mul(k, lawake(infos, P.step(x)))))) ->
    I.covers(Nat.mul(Nat.add(P.silicon(x), C.made(~P.Live, ~P.step, ~P.silicon, k, P.step(x))), 40n),
      Nat.add(lpot(infos, x), Nat.add(lawake(infos, x), Nat.mul(k, lawake(infos, x))))):
  (inv2, r) = sp
  (c1, c2) = r
  made_sum(P.silicon(x), C.made(~P.Live, ~P.step, ~P.silicon, k, P.step(x)), lpot(infos, P.step(x)),
    lawake(infos, P.step(x)), lpot(infos, x), lawake(infos, x), k, c1, c2, ih(inv2))

# (d) Over any n ticks a plant with sound infos delivers at most one silicon
# per 40 ticks and counted smelter, beyond what its potential held.
def made_le(n: Nat, +x: P.Live, +infos: +List<Info>, inv: Inv(infos, x)) ->
    I.covers(Nat.mul(C.made(~P.Live, ~P.step, ~P.silicon, n, x), 40n),
      Nat.add(lpot(infos, x), Nat.mul(n, lawake(infos, x)))):
  match n:
    case 0n:
      Unit{}
    case 1n++k:
      made_next(k, x, infos, step_stepped(x, infos, inv), iv => made_le(k, P.step(x), infos, iv))

# ---- Rates ----

def cancel(y: Nat, -t: Nat, -z: Nat, x: I.covers(Nat.add(y, t), Nat.add(y, z))) -> I.covers(t, z):
  match y:
    case 0n:
      x
    case 1n+p:
      cancel(p, t, z, x)

# If 40 num > den a, the claim fails by time t unless t <= 40 c.
def rate_one(+num: Nat, +den: Nat, +a: Nat, +c: Nat, +t: Nat, +m: Nat,
  h: I.covers(Nat.mul(num, t), Nat.add(Nat.mul(den, m), c)), g: I.covers(Nat.mul(m, 40n), Nat.mul(t, a)),
  less: I.covers(1n+Nat.mul(den, a), Nat.mul(40n, num))) -> I.covers(t, Nat.mul(40n, c)):
  cancel(Nat.mul(den, Nat.mul(t, a)), t, Nat.mul(40n, c),
    (%A.add_comm(t, Nat.mul(den, Nat.mul(t, a))) :
       I.covers(_, Nat.add(Nat.mul(den, Nat.mul(t, a)), Nat.mul(40n, c)))
     Rep.le_trans(Nat.add(t, Nat.mul(den, Nat.mul(t, a))), Nat.mul(40n, Nat.mul(num, t)),
       Nat.add(Nat.mul(den, Nat.mul(t, a)), Nat.mul(40n, c)),
       (%Rate.mul_left(t, den, a) : I.covers(Nat.add(t, _), Nat.mul(40n, Nat.mul(num, t)))
        %A.mul_succ(t, Nat.mul(den, a)) : I.covers(_, Nat.mul(40n, Nat.mul(num, t)))
        %A.mul_comm(t, num) : I.covers(Nat.mul(t, 1n+Nat.mul(den, a)), Nat.mul(40n, _))
        %Rate.mul_left(t, 40n, num) : I.covers(Nat.mul(t, 1n+Nat.mul(den, a)), _)
        C.le_scale(t, 1n+Nat.mul(den, a), Nat.mul(40n, num), less)),
       Rep.le_trans(Nat.mul(40n, Nat.mul(num, t)), Nat.mul(40n, Nat.add(Nat.mul(den, m), c)),
         Nat.add(Nat.mul(den, Nat.mul(t, a)), Nat.mul(40n, c)),
         C.le_scale(40n, Nat.mul(num, t), Nat.add(Nat.mul(den, m), c), h),
         (%Equal.sym(Nat, Nat.mul(40n, Nat.add(Nat.mul(den, m), c)),
             Nat.add(Nat.mul(40n, Nat.mul(den, m)), Nat.mul(40n, c)), A.mul_add(40n, Nat.mul(den, m), c)) :
            I.covers(_, Nat.add(Nat.mul(den, Nat.mul(t, a)), Nat.mul(40n, c)))
          I.combine(Nat.mul(40n, Nat.mul(den, m)), Nat.mul(den, Nat.mul(t, a)), Nat.mul(40n, c), Nat.mul(40n, c),
            (%Equal.sym(Nat, Nat.mul(40n, Nat.mul(den, m)), Nat.mul(den, Nat.mul(40n, m)),
                Rate.mul_left(40n, den, m)) : I.covers(_, Nat.mul(den, Nat.mul(t, a)))
             %Equal.sym(Nat, Nat.mul(40n, m), Nat.mul(m, 40n), A.mul_comm(40n, m)) :
                I.covers(Nat.mul(den, _), Nat.mul(den, Nat.mul(t, a)))
             C.le_scale(den, Nat.mul(m, 40n), Nat.mul(t, a), g)),
            Rep.le_refl(Nat.mul(40n, c))))))))

def rate_cap(+num: Nat, +den: Nat, +a: Nat, +c: Nat, +m: Nat,
  h: I.covers(Nat.mul(num, 1n+Nat.mul(40n, c)), Nat.add(Nat.mul(den, m), c)),
  g: I.covers(Nat.mul(m, 40n), Nat.mul(1n+Nat.mul(40n, c), a)),
  ord: I.covers(Nat.mul(40n, num), Nat.mul(den, a)) | I.covers(1n+Nat.mul(den, a), Nat.mul(40n, num))) ->
    I.covers(Nat.mul(40n, num), Nat.mul(den, a)):
  match ord:
    case Inl{x}:
      x
    case Inr{less}:
      Empty.absurd(I.covers(Nat.mul(40n, num), Nat.mul(den, a)),
        C.le_clash(Nat.mul(40n, c), rate_one(num, den, a, c, 1n+Nat.mul(40n, c), m, h, g, less)))

# (e) A plant that starts with no potential and sustains num / den silicon a
# tick has at least 40 num / den counted smelters awake at the start.
def cap(+x: P.Live, +infos: +List<Info>, +num: Nat, +den: Nat, inv: Inv(infos, x),
  z: {lpot(infos, x) == 0n : Nat}, s: C.sustained(~P.Live, ~P.step, ~P.silicon, num, den, x)) ->
    I.covers(Nat.mul(40n, num), Nat.mul(den, lawake(infos, x))):
  (+c, all) = s
  rate_cap(num, den, lawake(infos, x), c, C.made(~P.Live, ~P.step, ~P.silicon, 1n+Nat.mul(40n, c), x),
    all(1n+Nat.mul(40n, c)),
    (%z : I.covers(Nat.mul(C.made(~P.Live, ~P.step, ~P.silicon, 1n+Nat.mul(40n, c), x), 40n),
        Nat.add(_, Nat.mul(1n+Nat.mul(40n, c), lawake(infos, x))))
     made_le(1n+Nat.mul(40n, c), x, infos, inv)),
    C.le_order(Nat.mul(40n, num), Nat.mul(den, lawake(infos, x))))

# ---- The start ----

def none_zero(b: Bool) -> M.Yes(none_if(b, 0n)):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def FreshT(+g: Info, +q: M.Part) -> Data:
  M.Both(M.Yes(clean(g, M.fresh(q))), {psi(g, M.fresh(q)) == 0n : Nat})

def fresh_no(+g: Info, +q: M.Part, e: {False{} == True{} : Bool}) -> FreshT(g, q):
  Empty.absurd(FreshT(g, q), M.clash(e))

def core_zero(mine: Bool) -> {stock(mine, 0n, 0) == 0n : Nat}:
  match mine:
    case True{}:
      {==}
    case False{}:
      {==}

# A fresh cell is clean and holds nothing.
def fresh_one(+all: +List<Info>, g: Info, q: M.Part, s: M.Yes(part_ok(all, g, q))) -> FreshT(g, q):
  match g q:
    case Lane{+nc, +ns, +o} M.Track{+speed, +exit, +aligned}:
      ({==}, {==})
    case Lane{+nc, +ns, +o} M.Oven{+powered, +gain, +full, +outs}:
      fresh_no(Lane{nc, ns, o}, M.Oven{powered, gain, full, outs}, s)
    case Lane{+nc, +ns, +o} M.Fixed{}:
      fresh_no(Lane{nc, ns, o}, M.Fixed{}, s)
    case Core{+nc, +ns, +live, +mine} M.Track{+speed, +exit, +aligned}:
      fresh_no(Core{nc, ns, live, mine}, M.Track{speed, exit, aligned}, s)
    case Core{+nc, +ns, +live, +mine} M.Oven{+powered, +gain, +full, +outs}:
      (M.joined(none_if(nc, 0n), none_if(ns, 0n) && (none_if(Bool.not(live), 0n) && True{}), none_zero(nc),
          M.joined(none_if(ns, 0n), none_if(Bool.not(live), 0n) && True{}, none_zero(ns),
            M.joined(none_if(Bool.not(live), 0n), True{}, none_zero(Bool.not(live)), {==}))),
        core_zero(mine))
    case Core{+nc, +ns, +live, +mine} M.Fixed{}:
      fresh_no(Core{nc, ns, live, mine}, M.Fixed{}, s)
    case Rest{} M.Track{+speed, +exit, +aligned}:
      fresh_no(Rest{}, M.Track{speed, exit, aligned}, s)
    case Rest{} M.Oven{+powered, +gain, +full, +outs}:
      fresh_no(Rest{}, M.Oven{powered, gain, full, outs}, s)
    case Rest{} M.Fixed{}:
      ({==}, {==})

def FreshAll(+infos: +List<Info>, +parts: +List<M.Part>) -> Data:
  M.Both(Clean(infos, M.fresh_all(parts)), {pex(infos, M.fresh_all(parts), None{}) == 0n : Nat})

def fresh_con(+g: Info, +gs: +List<Info>, +q: M.Part, +qs: +List<M.Part>, one: FreshT(g, q), more: FreshAll(gs, qs)) ->
    FreshAll(g <> gs, q <> qs):
  (a, b) = one
  (c, d) = more
  ((a, c),
    (%Equal.sym(Nat, psi(g, M.fresh(q)), 0n, b) :
       {Nat.add(_, pex(gs, M.fresh_all(qs), None{})) == 0n : Nat}
     d))

def fresh_all(+all: +List<Info>, infos: +List<Info>, parts: +List<M.Part>,
  +s: M.Yes(sites_ok(all, infos, parts))) ->
    FreshAll(infos, parts):
  match infos parts:
    case Nil{} Nil{}:
      (Unit{}, {==})
    case Nil{} Con{+q, +qs}:
      Empty.absurd(FreshAll(Nil{}, q <> qs), M.clash(s))
    case Con{+g, +gs} Nil{}:
      Empty.absurd(FreshAll(g <> gs, Nil{}), M.clash(s))
    case Con{+g, +gs} Con{+q, +qs}:
      fresh_con(g, gs, q, qs, fresh_one(all, g, q, M.left(part_ok(all, g, q), sites_ok(all, gs, qs), s)),
        fresh_all(all, gs, qs, M.right(part_ok(all, g, q), sites_ok(all, gs, qs), s)))

def BootT(+infos: +List<Info>, +x: P.Live) -> Data:
  M.Both(Inv(infos, x), {lpot(infos, x) == 0n : Nat})

def boot_pair(+parts: +List<M.Part>, +feeds: +List<P.Feed>, +d: P.Design, +infos: +List<Info>,
  snd: M.Yes(sound(infos, P.Plant{parts, feeds})), fa: FreshAll(infos, parts)) ->
    BootT(infos, P.boot(P.Plant{parts, feeds}, d)):
  (cl, z) = fa
  ((snd, cl), z)

def boot_ok(m: P.Plant, +d: P.Design, +infos: +List<Info>, +snd: M.Yes(sound(infos, m))) ->
    BootT(infos, P.boot(m, d)):
  match m:
    case P.Plant{+parts, +feeds}:
      boot_pair(parts, feeds, d, infos, snd,
        fresh_all(infos, infos, parts, M.left(sites_ok(infos, infos, parts), feeds_ok(infos, feeds), snd)))

def enough_boot(+x: P.Live, +infos: +List<Info>, +num: Nat, +den: Nat, bt: BootT(infos, x),
  s: C.sustained(~P.Live, ~P.step, ~P.silicon, num, den, x)) ->
    I.covers(Nat.mul(40n, num), Nat.mul(den, lawake(infos, x))):
  (inv, z) = bt
  cap(x, infos, num, den, inv, z, s)

# (d, e) for a job: n copies that deliver the wanted rate have, per copy,
# 40 num <= den n a, where num / den is the wanted rate per tick and a counts
# the counted smelters in the start order.
def enough(+j: P.Job, +n: Nat, +infos: +List<Info>, +num: Nat, +den: Nat,
  +snd: M.Yes(sound(infos, P.compile(j))),
  s: C.sustained(~P.Live, ~P.step, ~P.silicon, num, den, P.init(j))) ->
    I.covers(Nat.mul(40n, num), Nat.mul(den, lawake(infos, P.init(j)))):
  enough_boot(P.init(j), infos, num, den, boot_ok(P.compile(j), P.design_of(j), infos, snd), s)
