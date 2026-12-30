import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorKind.bend as K
import ./FloorRoom.bend as R
import ./FloorStill.bend as F
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# Only machines that something hands to can work (FloorStill). Here the places of
# a plant are marked by whether they may work, and a tick keeps what the marks say.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def LeNat(a: Nat, b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# ---- Which places may work ----

# None: no machine there. Lone: one that nothing hands to. May: any other.
type Mark is Data:
  Bare{}
  Lone{}
  May{}

def pick_mark(none: Bool, lone: Bool) -> Mark:
  match none lone:
    case True{} lone:
      Bare{}
    case False{} True{}:
      Lone{}
    case False{} False{}:
      May{}

# g: an item the machines don't need (what they make).
def lonely(+m: G.Plant, +cs: +List<G.Cell>, +k: Nat, +g: Nat) -> Bool:
  Bool.and(F.alone(m, k), F.good(cs, k, g))

def mark(+m: G.Plant, +cs: +List<G.Cell>, +k: Nat, +g: Nat) -> Mark:
  pick_mark(K.clean(cs, k), lonely(m, cs, k, g))

# The marks of n places from k on.
def marks(n: Nat, +m: G.Plant, +cs: +List<G.Cell>, +k: Nat, +g: Nat) -> +List<Mark>:
  match n:
    case 0n:
      Nil{}
    case 1n+p:
      mark(m, cs, k, g) <> marks(p, m, cs, 1n+k, g)

def one(a: Mark) -> Nat:
  match a:
    case May{}:
      1n
    case o:
      0n

def mays(ms: +List<Mark>) -> Nat:
  match ms:
    case Nil{}:
      0n
    case Con{a, r}:
      Nat.add(one(a), mays(r))

# What a mark says of its place.
def says(a: Mark, +m: G.Plant, +cs: +List<G.Cell>, +k: Nat, +g: Nat) -> Bool:
  match a:
    case Bare{}:
      K.clean(cs, k)
    case Lone{}:
      lonely(m, cs, k, g)
    case May{}:
      True{}

def all_say(ms: +List<Mark>, +m: G.Plant, +cs: +List<G.Cell>, +k: Nat, +g: Nat) -> Bool:
  match ms:
    case Nil{}:
      True{}
    case Con{a, r}:
      Bool.and(says(a, m, cs, k, g), all_say(r, m, cs, 1n+k, g))

def picked(none: Bool, lone: Bool, +m: G.Plant, +cs: +List<G.Cell>, +k: Nat, +g: Nat, a: {K.clean(cs, k) == none : Bool}, b: {lonely(m, cs, k, g) == lone : Bool}) -> Yes(says(pick_mark(none, lone), m, cs, k, g)):
  match none lone:
    case True{} lone:
      a
    case False{} True{}:
      b
    case False{} False{}:
      {==}

def marks_say(n: Nat, +m: G.Plant, +cs: +List<G.Cell>, +k: Nat, +g: Nat) -> Yes(all_say(marks(n, m, cs, k, g), m, cs, k, g)):
  match n:
    case 0n:
      {==}
    case 1n++p:
      R.and_i(says(mark(m, cs, k, g), m, cs, k, g), all_say(marks(p, m, cs, 1n+k, g), m, cs, 1n+k, g),
        picked(K.clean(cs, k), lonely(m, cs, k, g), m, cs, k, g, {==}, {==}), marks_say(p, m, cs, 1n+k, g))

# ---- A tick keeps them ----

def cells_of(s: G.State) -> +List<G.Cell>:
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      cells

def to_still(s: G.State, +k: Nat, +g: Nat, y: Yes(F.good(cells_of(s), k, g))) -> Yes(F.good(F.state_cells(s), k, g)):
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      y

def of_still(s: G.State, +k: Nat, +g: Nat, y: Yes(F.good(F.state_cells(s), k, g))) -> Yes(F.good(cells_of(s), k, g)):
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      y

def to_kind(s: G.State, +k: Nat, y: Yes(K.clean(cells_of(s), k))) -> Yes(K.clean(K.state_cells(s), k)):
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      y

def of_kind(s: G.State, +k: Nat, y: Yes(K.clean(K.state_cells(s), k))) -> Yes(K.clean(cells_of(s), k)):
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      y

def says_step(a: Mark, +m: G.Plant, +h: S.Haul, +s: G.State, +k: Nat, +g: Nat, +y: Yes(says(a, m, cells_of(s), k, g))) -> Yes(says(a, m, cells_of(L.after(m, h, s)), k, g)):
  match a:
    case Bare{}:
      of_kind(L.after(m, h, s), k, K.step_clean(m, h, s, k, to_kind(s, k, y)))
    case Lone{}:
      +lo = {R.and_l(F.alone(m, k), F.good(cells_of(s), k, g), y) : Yes(F.alone(m, k))}
      R.and_i(F.alone(m, k), F.good(cells_of(L.after(m, h, s)), k, g), lo,
        of_still(L.after(m, h, s), k, g, F.step_good(m, h, s, k, g, lo, to_still(s, k, g, R.and_r(F.alone(m, k), F.good(cells_of(s), k, g), y)))))
    case May{}:
      {==}

def say_step(ms: +List<Mark>, +m: G.Plant, +h: S.Haul, +s: G.State, +k: Nat, +g: Nat, +y: Yes(all_say(ms, m, cells_of(s), k, g))) -> Yes(all_say(ms, m, cells_of(L.after(m, h, s)), k, g)):
  match ms:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      +b = {says(a, m, cells_of(s), k, g) : Bool}
      +c = {all_say(r, m, cells_of(s), 1n+k, g) : Bool}
      R.and_i(says(a, m, cells_of(L.after(m, h, s)), k, g), all_say(r, m, cells_of(L.after(m, h, s)), 1n+k, g),
        says_step(a, m, h, s, k, g, R.and_l(b, c, y)), say_step(r, m, h, s, 1n+k, g, R.and_r(b, c, y)))

# ---- What a tick's work comes to ----

def drop(k: Nat, cs: +List<G.Cell>) -> +List<G.Cell>:
  match k cs:
    case 0n cs:
      cs
    case 1n+p Nil{}:
      Nil{}
    case 1n+p Con{c, r}:
      drop(p, r)

def drop_get(k: Nat, cs: +List<G.Cell>, +c: G.Cell, +r: +List<G.Cell>, e: {drop(k, cs) == c <> r : +List<G.Cell>}) -> {List.get(&2, G.Cell, cs, k) == Some{c} : Maybe<&2, G.Cell>}:
  match k cs:
    case 0n Nil{}:
      Equal.cong(+List<G.Cell>, Maybe<&2, G.Cell>, z => List.get(&2, G.Cell, z, 0n), Nil{}, c <> r, e)
    case 0n Con{d, q}:
      Equal.cong(+List<G.Cell>, Maybe<&2, G.Cell>, z => List.get(&2, G.Cell, z, 0n), d <> q, c <> r, e)
    case 1n+p Nil{}:
      Equal.cong(+List<G.Cell>, Maybe<&2, G.Cell>, z => List.get(&2, G.Cell, z, 0n), Nil{}, c <> r, e)
    case 1n+p Con{d, q}:
      drop_get(p, q, c, r, e)

def tail(cs: +List<G.Cell>) -> +List<G.Cell>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{c, r}:
      r

def drop_tail(k: Nat, cs: +List<G.Cell>) -> {drop(1n+k, cs) == tail(drop(k, cs)) : +List<G.Cell>}:
  match k cs:
    case 0n Nil{}:
      {==}
    case 0n Con{c, r}:
      {==}
    case 1n+p Nil{}:
      {==}
    case 1n+p Con{c, r}:
      drop_tail(p, r)

def drop_next(+k: Nat, +cs: +List<G.Cell>, +c: G.Cell, +r: +List<G.Cell>, e: {drop(k, cs) == c <> r : +List<G.Cell>}) -> {drop(1n+k, cs) == r : +List<G.Cell>}:
  Equal.trans(+List<G.Cell>, drop(1n+k, cs), tail(drop(k, cs)), r, drop_tail(k, cs), Equal.cong(+List<G.Cell>, +List<G.Cell>, z => tail(z), drop(k, cs), c <> r, e))

# What a mark says of a cell itself.
def tells(a: Mark, c: G.Cell, +g: Nat) -> Bool:
  match a:
    case Bare{}:
      K.bare(c)
    case Lone{}:
      F.waits(c, g)
    case May{}:
      True{}

def says_tells(a: Mark, +m: G.Plant, +cs: +List<G.Cell>, +k: Nat, +g: Nat, +c: G.Cell, e: {List.get(&2, G.Cell, cs, k) == Some{c} : Maybe<&2, G.Cell>}, y: Yes(says(a, m, cs, k, g))) -> Yes(tells(a, c, g)):
  match a:
    case Bare{}:
      %e : Yes(K.bare_at(_))
      y
    case Lone{}:
      %e : Yes(F.waits_at(_, g))
      R.and_r(F.all_fine(cs, k, g), F.waits_at(List.get(&2, G.Cell, cs, k), g), R.and_r(F.alone(m, k), F.good(cs, k, g), y))
    case May{}:
      {==}

def progress(m: G.Maker, p: U32, y: Yes(F.unmoved(m, p))) -> {p == 0 : U32}:
  match m p:
    case +m +p:
      M.u32_sound(p, 0, R.and_l(U32.is_eq(p, 0), Bool.not(U32.is_eq(0, L.paced(G.gain_of(m), G.whole_of(m), 0))), y))

def waits_progress(+k: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +g: Nat, y: Yes(F.waits(G.Craft{k, held, p, turn}, g))) -> Yes(F.unmoved(k, p)):
  R.and_r(Bool.and(Bool.not(G.needed(G.nth0(G.needs_of(k), g))), Bool.not(G.affords(held, G.needs_of(k)))), F.unmoved(k, p), y)

def ones_one(b: Bool) -> LeNat(M.ones(b), 1n):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def size(cs: +List<G.Cell>) -> Nat:
  match cs:
    case Nil{}:
      0n
    case Con{c, r}:
      1n+size(r)

def count(ms: +List<Mark>) -> Nat:
  match ms:
    case Nil{}:
      0n
    case Con{a, r}:
      1n+count(r)

# ---- All arrivals ----

# At least the most cells there are at any time.
def longest(w: +List<S.Haul>, +m: G.Plant, +s: G.State) -> Nat:
  match w:
    case Nil{}:
      0n
    case Con{+h, r}:
      Nat.add(size(cells_of(s)), longest(r, m, L.after(m, h, s)))

# The machines that may work, of the cells cs' end from k on.
def busy(xs: +List<G.Cell>, +m: G.Plant, +cs: +List<G.Cell>, +k: Nat, +g: Nat) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{c, r}:
      Nat.add(one(mark(m, cs, k, g)), busy(r, m, cs, 1n+k, g))

def get_past(k: Nat, cs: +List<G.Cell>, e: {drop(k, cs) == Nil{} : +List<G.Cell>}) -> {List.get(&2, G.Cell, cs, k) == None{} : Maybe<&2, G.Cell>}:
  match k cs:
    case 0n Nil{}:
      {==}
    case 0n Con{d, q}:
      Equal.cong(+List<G.Cell>, Maybe<&2, G.Cell>, z => List.get(&2, G.Cell, z, 0n), d <> q, Nil{}, e)
    case 1n+p Nil{}:
      {==}
    case 1n+p Con{d, q}:
      get_past(p, q, e)

def bare_mark(none: Bool, lone: Bool, y: Yes(none)) -> {one(pick_mark(none, lone)) == 0n : Nat}:
  match none:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({one(pick_mark(False{}, lone)) == 0n : Nat}, M.clash(y))

def past_bare(+k: Nat, +cs: +List<G.Cell>, e: {drop(k, cs) == Nil{} : +List<G.Cell>}) -> Yes(K.clean(cs, k)):
  %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cs, k), None{}, get_past(k, cs, e)) : Yes(K.bare_at(_))
  {==}

# However many places are marked, no more may work than cs has.
def mays_busy(n: Nat, xs: +List<G.Cell>, +m: G.Plant, +cs: +List<G.Cell>, +k: Nat, +g: Nat, +e: {drop(k, cs) == xs : +List<G.Cell>}) -> LeNat(mays(marks(n, m, cs, k, g)), busy(xs, m, cs, k, g)):
  match n xs:
    case 0n xs:
      A.zero_le(busy(xs, m, cs, k, g))
    case 1n++p Nil{}:
      %Equal.sym(Nat, one(mark(m, cs, k, g)), 0n, bare_mark(K.clean(cs, k), lonely(m, cs, k, g), past_bare(k, cs, e))) : LeNat(Nat.add(_, mays(marks(p, m, cs, 1n+k, g))), 0n)
      mays_busy(p, Nil{}, m, cs, 1n+k, g, Equal.trans(+List<G.Cell>, drop(1n+k, cs), tail(drop(k, cs)), Nil{}, drop_tail(k, cs), Equal.cong(+List<G.Cell>, +List<G.Cell>, z => tail(z), drop(k, cs), Nil{}, e)))
    case 1n++p Con{+c, +r}:
      A.add_le_add(one(mark(m, cs, k, g)), one(mark(m, cs, k, g)), mays(marks(p, m, cs, 1n+k, g)), busy(r, m, cs, 1n+k, g),
        A.le_refl(one(mark(m, cs, k, g))), mays_busy(p, r, m, cs, 1n+k, g, drop_next(k, cs, c, r, e)))

def count_marks(n: Nat, +m: G.Plant, +cs: +List<G.Cell>, +k: Nat, +g: Nat) -> LeNat(n, count(marks(n, m, cs, k, g))):
  match n:
    case 0n:
      {==}
    case 1n+p:
      count_marks(p, m, cs, 1n+k, g)
