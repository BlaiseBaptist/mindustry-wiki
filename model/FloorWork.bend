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

# Only machines that something hands to can work (FloorStill), so a print that
# keeps a request holds enough of those (many).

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

# Two cells that wait: no step of the craft between them.
def still_go(+t: Nat, +p: U32, +p2: U32, +k: G.Maker, +name: Nat, a: {p == 0 : U32}, b: {p2 == 0 : U32}, c: Yes(Bool.not(U32.is_eq(0, L.paced(G.gain_of(k), G.whole_of(k), 0))))) ->
    Yes(Bool.not(U32.is_eq(p2, L.paced(G.gain_of(k), G.whole_of(k), p)))):
  %Equal.sym(U32, p, 0, a) : Yes(Bool.not(U32.is_eq(p2, L.paced(G.gain_of(k), G.whole_of(k), _))))
  %Equal.sym(U32, p2, 0, b) : Yes(Bool.not(U32.is_eq(_, L.paced(G.gain_of(k), G.whole_of(k), 0))))
  c

def none_ones(a: Bool, b: Bool, y: Yes(Bool.not(b))) -> {M.ones(Bool.and(a, b)) == 0n : Nat}:
  match a b:
    case True{} True{}:
      Empty.absurd({1n == 0n : Nat}, M.clash(y))
    case True{} False{}:
      {==}
    case False{} b:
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

def turned_le(a: Mark, +k: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, y: G.Cell, +g: Nat, +name: Nat, +u: Yes(tells(a, G.Craft{k, held, p, turn}, g)), v: Yes(tells(a, y, g))) -> LeNat(L.turned(k, name, p, y), one(a)):
  match a:
    case Bare{}:
      Empty.absurd(LeNat(L.turned(k, name, p, y), 0n), M.clash(u))
    case Lone{}:
      match y:
        case G.Craft{+old, +held2, +p2, +turn2}:
          +w = {waits_progress(k, held, p, turn, g, u) : Yes(F.unmoved(k, p))}
          +z = {still_go(0n, p, p2, k, name, progress(k, p, w), progress(old, p2, waits_progress(old, held2, p2, turn2, g, v)),
            R.and_r(U32.is_eq(p, 0), Bool.not(U32.is_eq(0, L.paced(G.gain_of(k), G.whole_of(k), 0))), w)) : Yes(Bool.not(U32.is_eq(p2, L.paced(G.gain_of(k), G.whole_of(k), p))))}
          %Equal.sym(Nat, M.ones(Bool.and(Nat.is_eq(G.name_of(k), name), U32.is_eq(p2, L.paced(G.gain_of(k), G.whole_of(k), p)))), 0n,
            none_ones(Nat.is_eq(G.name_of(k), name), U32.is_eq(p2, L.paced(G.gain_of(k), G.whole_of(k), p)), z)) : LeNat(_, 0n)
          {==}
        case G.Belt{+load, +low, +nap}:
          {==}
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          {==}
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          {==}
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          {==}
        case G.Flips{+e1, +n1, +w1, +s1}:
          {==}
        case G.Lift{+tm, +ls, +pp}:
          {==}
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          {==}
        case G.Still{}:
          {==}
    case May{}:
      match y:
        case G.Craft{+old, +held2, +p2, +turn2}:
          ones_one(Bool.and(Nat.is_eq(G.name_of(k), name), U32.is_eq(p2, L.paced(G.gain_of(k), G.whole_of(k), p))))
        case G.Belt{+load, +low, +nap}:
          {==}
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          {==}
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          {==}
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          {==}
        case G.Flips{+e1, +n1, +w1, +s1}:
          {==}
        case G.Lift{+tm, +ls, +pp}:
          {==}
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          {==}
        case G.Still{}:
          {==}

def more(+a: Nat, +b: Nat, +c: Nat, e: LeNat(b, c)) -> LeNat(b, Nat.add(a, c)):
  A.le_trans(b, c, Nat.add(a, c), e, A.le_add_l(a, c))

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

# cs, ds: the cells before and after a tick, xs and ys their ends from k on.
def worked_le(xs: +List<G.Cell>, ys: +List<G.Cell>, ms: +List<Mark>, +m: G.Plant, +cs: +List<G.Cell>, +ds: +List<G.Cell>, +k: Nat, +g: Nat, +name: Nat,
  +ex: {drop(k, cs) == xs : +List<G.Cell>}, +ey: {drop(k, ds) == ys : +List<G.Cell>}, +u: Yes(all_say(ms, m, cs, k, g)), +v: Yes(all_say(ms, m, ds, k, g)), +l: LeNat(size(xs), count(ms))) ->
    LeNat(L.worked(xs, ys, name), mays(ms)):
  match xs ys ms:
    case Nil{} ys ms:
      A.zero_le(mays(ms))
    case Con{c, r} ys Nil{}:
      Empty.absurd(LeNat(L.worked(c <> r, ys, name), 0n), M.clash(l))
    case Con{G.Craft{+mk, +hd, +pg, +tn}, +r} Nil{} Con{+a, +t}:
      A.zero_le(Nat.add(one(a), mays(t)))
    case Con{G.Belt{+load, +low, +nap} , +r} Nil{} Con{+a, +t}:
      A.zero_le(Nat.add(one(a), mays(t)))
    case Con{G.Held{+it, +fr, +gt, +ag, +ts} , +r} Nil{} Con{+a, +t}:
      A.zero_le(Nat.add(one(a), mays(t)))
    case Con{G.Lanes{+sn, +e1, +n1, +w1, +s1} , +r} Nil{} Con{+a, +t}:
      A.zero_le(Nat.add(one(a), mays(t)))
    case Con{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} , +r} Nil{} Con{+a, +t}:
      A.zero_le(Nat.add(one(a), mays(t)))
    case Con{G.Flips{+e1, +n1, +w1, +s1} , +r} Nil{} Con{+a, +t}:
      A.zero_le(Nat.add(one(a), mays(t)))
    case Con{G.Lift{+tm, +ls, +pp} , +r} Nil{} Con{+a, +t}:
      A.zero_le(Nat.add(one(a), mays(t)))
    case Con{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} , +r} Nil{} Con{+a, +t}:
      A.zero_le(Nat.add(one(a), mays(t)))
    case Con{G.Still{} , +r} Nil{} Con{+a, +t}:
      A.zero_le(Nat.add(one(a), mays(t)))
    case Con{G.Craft{+mk, +hd, +pg, +tn}, +r} Con{+y, +s} Con{+a, +t}:
      +c = {G.Craft{mk, hd, pg, tn} : G.Cell}
      A.add_le_add(L.turned(mk, name, pg, y), one(a), L.worked(r, s, name), mays(t),
        turned_le(a, mk, hd, pg, tn, y, g, name,
          says_tells(a, m, cs, k, g, c, drop_get(k, cs, c, r, ex), R.and_l(says(a, m, cs, k, g), all_say(t, m, cs, 1n+k, g), u)),
          says_tells(a, m, ds, k, g, y, drop_get(k, ds, y, s, ey), R.and_l(says(a, m, ds, k, g), all_say(t, m, ds, 1n+k, g), v))),
        worked_le(r, s, t, m, cs, ds, 1n+k, g, name, drop_next(k, cs, c, r, ex), drop_next(k, ds, y, s, ey),
          R.and_r(says(a, m, cs, k, g), all_say(t, m, cs, 1n+k, g), u), R.and_r(says(a, m, ds, k, g), all_say(t, m, ds, 1n+k, g), v), l))
    case Con{G.Belt{+load, +low, +nap} , +r} Con{+y, +s} Con{+a, +t}:
      more(one(a), L.worked(r, s, name), mays(t),
        worked_le(r, s, t, m, cs, ds, 1n+k, g, name, drop_next(k, cs, G.Belt{load, low, nap}, r, ex), drop_next(k, ds, y, s, ey),
          R.and_r(says(a, m, cs, k, g), all_say(t, m, cs, 1n+k, g), u), R.and_r(says(a, m, ds, k, g), all_say(t, m, ds, 1n+k, g), v), l))
    case Con{G.Held{+it, +fr, +gt, +ag, +ts} , +r} Con{+y, +s} Con{+a, +t}:
      more(one(a), L.worked(r, s, name), mays(t),
        worked_le(r, s, t, m, cs, ds, 1n+k, g, name, drop_next(k, cs, G.Held{it, fr, gt, ag, ts}, r, ex), drop_next(k, ds, y, s, ey),
          R.and_r(says(a, m, cs, k, g), all_say(t, m, cs, 1n+k, g), u), R.and_r(says(a, m, ds, k, g), all_say(t, m, ds, 1n+k, g), v), l))
    case Con{G.Lanes{+sn, +e1, +n1, +w1, +s1} , +r} Con{+y, +s} Con{+a, +t}:
      more(one(a), L.worked(r, s, name), mays(t),
        worked_le(r, s, t, m, cs, ds, 1n+k, g, name, drop_next(k, cs, G.Lanes{sn, e1, n1, w1, s1}, r, ex), drop_next(k, ds, y, s, ey),
          R.and_r(says(a, m, cs, k, g), all_say(t, m, cs, 1n+k, g), u), R.and_r(says(a, m, ds, k, g), all_say(t, m, ds, 1n+k, g), v), l))
    case Con{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} , +r} Con{+y, +s} Con{+a, +t}:
      more(one(a), L.worked(r, s, name), mays(t),
        worked_le(r, s, t, m, cs, ds, 1n+k, g, name, drop_next(k, cs, G.Stock{hd, tk, tn, bf, ct, hh}, r, ex), drop_next(k, ds, y, s, ey),
          R.and_r(says(a, m, cs, k, g), all_say(t, m, cs, 1n+k, g), u), R.and_r(says(a, m, ds, k, g), all_say(t, m, ds, 1n+k, g), v), l))
    case Con{G.Flips{+e1, +n1, +w1, +s1} , +r} Con{+y, +s} Con{+a, +t}:
      more(one(a), L.worked(r, s, name), mays(t),
        worked_le(r, s, t, m, cs, ds, 1n+k, g, name, drop_next(k, cs, G.Flips{e1, n1, w1, s1}, r, ex), drop_next(k, ds, y, s, ey),
          R.and_r(says(a, m, cs, k, g), all_say(t, m, cs, 1n+k, g), u), R.and_r(says(a, m, ds, k, g), all_say(t, m, ds, 1n+k, g), v), l))
    case Con{G.Lift{+tm, +ls, +pp} , +r} Con{+y, +s} Con{+a, +t}:
      more(one(a), L.worked(r, s, name), mays(t),
        worked_le(r, s, t, m, cs, ds, 1n+k, g, name, drop_next(k, cs, G.Lift{tm, ls, pp}, r, ex), drop_next(k, ds, y, s, ey),
          R.and_r(says(a, m, cs, k, g), all_say(t, m, cs, 1n+k, g), u), R.and_r(says(a, m, ds, k, g), all_say(t, m, ds, 1n+k, g), v), l))
    case Con{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} , +r} Con{+y, +s} Con{+a, +t}:
      more(one(a), L.worked(r, s, name), mays(t),
        worked_le(r, s, t, m, cs, ds, 1n+k, g, name, drop_next(k, cs, G.Tray{ls, ct, fl, cl, wm, tn}, r, ex), drop_next(k, ds, y, s, ey),
          R.and_r(says(a, m, cs, k, g), all_say(t, m, cs, 1n+k, g), u), R.and_r(says(a, m, ds, k, g), all_say(t, m, ds, 1n+k, g), v), l))
    case Con{G.Still{} , +r} Con{+y, +s} Con{+a, +t}:
      more(one(a), L.worked(r, s, name), mays(t),
        worked_le(r, s, t, m, cs, ds, 1n+k, g, name, drop_next(k, cs, G.Still{}, r, ex), drop_next(k, ds, y, s, ey),
          R.and_r(says(a, m, cs, k, g), all_say(t, m, cs, 1n+k, g), u), R.and_r(says(a, m, ds, k, g), all_say(t, m, ds, 1n+k, g), v), l))

def deliver_le(f: Bool, +a: Nat, +b: Nat, y: LeNat(a, b)) -> LeNat(M.deliver(f, a), b):
  match f:
    case True{}:
      A.zero_le(b)
    case False{}:
      y

def between_le(s: G.State, z: G.State, +ms: +List<Mark>, +m: G.Plant, +g: Nat, +name: Nat, +u: Yes(all_say(ms, m, cells_of(s), 0n, g)), +v: Yes(all_say(ms, m, cells_of(z), 0n, g)), +l: LeNat(size(cells_of(s)), count(ms))) ->
    LeNat(L.between(s, z, name), mays(ms)):
  match s z:
    case G.State{+xs, o1, l1, c1, w1, f1} G.State{+ys, o2, l2, c2, w2, f2}:
      deliver_le(f2, L.worked(xs, ys, name), mays(ms), worked_le(xs, ys, ms, m, xs, ys, 0n, g, name, {==}, {==}, u, v, l))

def work_le(m: G.Plant, +h: S.Haul, +s: G.State, +ms: +List<Mark>, +g: Nat, +u: Yes(all_say(ms, m, cells_of(s), 0n, g)), +l: LeNat(size(cells_of(s)), count(ms))) -> LeNat(L.work(L.fed(m, h, s)), mays(ms)):
  match m:
    case G.Plant{+parts, +feeds, +gauge}:
      +m0 = {G.Plant{parts, feeds, gauge} : G.Plant}
      between_le(s, L.after(m0, h, s), ms, m0, g, gauge, u, say_step(ms, m0, h, s, 0n, g, u), l)

# ---- All arrivals ----

# At least the most cells there are at any time.
def longest(w: +List<S.Haul>, +m: G.Plant, +s: G.State) -> Nat:
  match w:
    case Nil{}:
      0n
    case Con{+h, r}:
      Nat.add(size(cells_of(s)), longest(r, m, L.after(m, h, s)))

def gained_le(w: +List<S.Haul>, +m: G.Plant, +s: G.State, +ms: +List<Mark>, +g: Nat, +u: Yes(all_say(ms, m, cells_of(s), 0n, g)), +l: LeNat(longest(w, m, s), count(ms))) ->
    LeNat(L.gained(~(y => L.work(y)), w, m, s), Nat.mul(S.ticks(w), mays(ms))):
  match w:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      +a = {size(cells_of(s)) : Nat}
      +b = {longest(r, m, L.after(m, h, s)) : Nat}
      A.add_le_add(L.work(L.fed(m, h, s)), mays(ms), L.gained(~(y => L.work(y)), r, m, L.after(m, h, s)), Nat.mul(S.ticks(r), mays(ms)),
        work_le(m, h, s, ms, g, u, A.le_trans(a, Nat.add(a, b), count(ms), A.le_add_r(a, b), l)),
        gained_le(r, m, L.after(m, h, s), ms, g, say_step(ms, m, h, s, 0n, g, u), A.le_trans(b, Nat.add(a, b), count(ms), A.le_add_l(a, b), l)))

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

# THE WORK IS THAT OF THE MACHINES THAT GET SOMETHING. w: any arrivals; m and s:
# any plant and state; g: an item that the machines don't need.
law only_busy:
  for +w: +List<S.Haul>
  for +m: G.Plant
  for +s: G.State
  for +g: Nat
  LeNat(L.gained(~(y => L.work(y)), w, m, s), Nat.mul(S.ticks(w), busy(cells_of(s), m, cells_of(s), 0n, g)))

def only_busy(w, m, s, g):
  +n = {longest(w, m, s) : Nat}
  +cs = {cells_of(s) : +List<G.Cell>}
  +ms = {marks(n, m, cs, 0n, g) : +List<Mark>}
  +b = {busy(cs, m, cs, 0n, g) : Nat}
  A.le_trans(L.gained(~(y => L.work(y)), w, m, s), Nat.mul(S.ticks(w), mays(ms)), Nat.mul(S.ticks(w), b),
    gained_le(w, m, s, ms, g, marks_say(n, m, cs, 0n, g), count_marks(n, m, cs, 0n, g)),
    A.mul_le_mul_l(S.ticks(w), mays(ms), b, mays_busy(n, cs, m, cs, 0n, g, {==})))
