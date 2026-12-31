import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M

# A print in two parts: which block belongs to which, and what a part may touch of the other.
# own says for each place whether it belongs to the first part. A part on its own is the same
# print in which the places of the other part stand empty and still (Still).

# ---- Sides ----

def same(a: Bool, b: Bool) -> Bool:
  match a b:
    case True{} b:
      b
    case False{} b:
      Bool.not(b)

# Whether place i is on side s. What own doesn't name is on the second side (False).
def on(s: Bool, own: +List<Bool>, i: Nat) -> Bool:
  match own i:
    case Nil{} _:
      Bool.not(s)
    case Con{b, r} 0n:
      same(s, b)
    case Con{b, r} 1n+k:
      on(s, r, k)

def rest(own: +List<Bool>) -> +List<Bool>:
  match own:
    case Nil{}:
      Nil{}
    case Con{b, r}:
      r

def pick(yes: Bool, a: G.Cell, b: G.Cell) -> G.Cell:
  match yes:
    case True{}:
      a
    case False{}:
      b

def first(xs: +List<G.Cell>) -> G.Cell:
  match xs:
    case Nil{}:
      G.Still{}
    case Con{x, r}:
      x

def after(xs: +List<G.Cell>) -> +List<G.Cell>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      r

# The cells cs on side s, and those of xs on the other.
def glue(+s: Bool, cs: +List<G.Cell>, +own: +List<Bool>, +xs: +List<G.Cell>) -> +List<G.Cell>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{c, r}:
      pick(on(s, own, 0n), c, first(xs)) <> glue(s, r, rest(own), after(xs))

# The part on side s on its own.
def mask(s: Bool, own: +List<Bool>, cs: +List<G.Cell>) -> +List<G.Cell>:
  glue(s, cs, own, Nil{})

def on_next(s: Bool, own: +List<Bool>, i: Nat) -> {on(s, rest(own), i) == on(s, own, 1n+i) : Bool}:
  match own:
    case Nil{}:
      {==}
    case Con{b, r}:
      {==}

def on_not(s: Bool, own: +List<Bool>, i: Nat) -> {on(Bool.not(s), own, i) == Bool.not(on(s, own, i)) : Bool}:
  match s own i:
    case True{} Nil{} _:
      {==}
    case False{} Nil{} _:
      {==}
    case True{} Con{True{}, r} 0n:
      {==}
    case True{} Con{False{}, r} 0n:
      {==}
    case False{} Con{True{}, r} 0n:
      {==}
    case False{} Con{False{}, r} 0n:
      {==}
    case True{} Con{b, r} 1n+k:
      on_not(True{}, r, k)
    case False{} Con{b, r} 1n+k:
      on_not(False{}, r, k)

def Cell2() -> Data:
  Maybe<&2, G.Cell>

def get(cs: +List<G.Cell>, i: Nat) -> Maybe<&2, G.Cell>:
  List.get(&2, G.Cell, cs, i)

def set(cs: +List<G.Cell>, i: Nat, c: G.Cell) -> +List<G.Cell>:
  List.set(&2, G.Cell, cs, i, c)

def get_on(+s: Bool, cs: +List<G.Cell>, +own: +List<Bool>, +xs: +List<G.Cell>, i: Nat, h: M.Yes(on(s, own, i))) ->
    {get(glue(s, cs, own, xs), i) == get(cs, i) : Cell2()}:
  match cs i:
    case Nil{} _:
      {==}
    case Con{+c, +r} 0n:
      %Equal.sym(Bool, on(s, own, 0n), True{}, h) : {Some{pick(_, c, first(xs))} == Some{c} : Cell2()}
      {==}
    case Con{+c, +r} 1n++k:
      get_on(s, r, rest(own), after(xs), k, (%Equal.sym(Bool, on(s, rest(own), k), on(s, own, 1n+k), on_next(s, own, k)) : M.Yes(_); h))

def set_on(+s: Bool, cs: +List<G.Cell>, +own: +List<Bool>, +xs: +List<G.Cell>, i: Nat, +c: G.Cell, h: M.Yes(on(s, own, i))) ->
    {set(glue(s, cs, own, xs), i, c) == glue(s, set(cs, i, c), own, xs) : +List<G.Cell>}:
  match cs i:
    case Nil{} _:
      {==}
    case Con{+d, +r} 0n:
      %Equal.sym(Bool, on(s, own, 0n), True{}, h) : {c <> glue(s, r, rest(own), after(xs)) == pick(_, c, first(xs)) <> glue(s, r, rest(own), after(xs)) : +List<G.Cell>}
      {==}
    case Con{+d, +r} 1n++k:
      %set_on(s, r, rest(own), after(xs), k, c, (%Equal.sym(Bool, on(s, rest(own), k), on(s, own, 1n+k), on_next(s, own, k)) : M.Yes(_); h)) :
        {pick(on(s, own, 0n), d, first(xs)) <> set(glue(s, r, rest(own), after(xs)), k, c) == pick(on(s, own, 0n), d, first(xs)) <> _ : +List<G.Cell>}
      {==}

# What is there of side s doesn't change when the other side is filled in again.
def pick_twice(yes: Bool, a: G.Cell, b: G.Cell, c: G.Cell) -> {pick(yes, pick(yes, a, b), c) == pick(yes, a, c) : G.Cell}:
  match yes:
    case True{}:
      {==}
    case False{}:
      {==}

def glue_twice(+s: Bool, cs: +List<G.Cell>, +own: +List<Bool>, +xs: +List<G.Cell>, +ys: +List<G.Cell>) ->
    {glue(s, glue(s, cs, own, xs), own, ys) == glue(s, cs, own, ys) : +List<G.Cell>}:
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      %Equal.sym(G.Cell, pick(on(s, own, 0n), pick(on(s, own, 0n), c, first(xs)), first(ys)), pick(on(s, own, 0n), c, first(ys)),
        pick_twice(on(s, own, 0n), c, first(xs), first(ys))) :
        {_ <> glue(s, glue(s, r, rest(own), after(xs)), rest(own), after(ys)) == pick(on(s, own, 0n), c, first(ys)) <> glue(s, r, rest(own), after(ys)) : +List<G.Cell>}
      %glue_twice(s, r, rest(own), after(xs), after(ys)) : {pick(on(s, own, 0n), c, first(ys)) <> glue(s, glue(s, r, rest(own), after(xs)), rest(own), after(ys)) ==
        pick(on(s, own, 0n), c, first(ys)) <> _ : +List<G.Cell>}
      {==}

# ---- What a cell is, whatever happens in it ----

type Role is Data:
  Making{maker: G.Maker}
  Rolling{}
  Quiet{}
  # tidy: an unloader whose neighbours are all on its own side.
  Moving{tidy: Bool}
  Busy{}

def tidy(ps: +List<B.Partner>, +s: Bool, +own: +List<Bool>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{B.Partner{to, dir, used}, r}:
      on(s, own, to) && tidy(r, s, own)

def kind(c: G.Cell, s: Bool, own: +List<Bool>) -> Role:
  match c:
    case G.Belt{load, low, nap}:
      Rolling{}
    case G.Craft{k, held, progress, turn}:
      Making{k}
    case G.Lift{timer, last, ps}:
      Moving{tidy(ps, s, own)}
    case G.Still{}:
      Quiet{}
    case o:
      Busy{}

def kinds(cs: +List<G.Cell>, +s: Bool, +own: +List<Bool>) -> +List<Role>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{c, r}:
      kind(c, s, own) <> kinds(r, s, own)

def kindm(c: Maybe<&2, G.Cell>, s: Bool, own: +List<Bool>) -> Maybe<&2, Role>:
  match c:
    case None{}:
      None{}
    case Some{v}:
      Some{kind(v, s, own)}

def kind_at(ks: +List<Role>, i: Nat) -> Maybe<&2, Role>:
  List.get(&2, Role, ks, i)

def get_kind(cs: +List<G.Cell>, i: Nat, +s: Bool, +own: +List<Bool>) -> {kind_at(kinds(cs, s, own), i) == kindm(get(cs, i), s, own) : Maybe<&2, Role>}:
  match cs i:
    case Nil{} _:
      {==}
    case Con{c, r} 0n:
      {==}
    case Con{c, r} 1n+k:
      get_kind(r, k, s, own)

def kind_or(m: Maybe<&2, Role>, d: Role) -> Role:
  match m:
    case None{}:
      d
    case Some{k}:
      k

# A cell put where one of its kind was.
def set_kind(cs: +List<G.Cell>, i: Nat, +c: G.Cell, +s: Bool, +own: +List<Bool>, h: {kindm(get(cs, i), s, own) == Some{kind(c, s, own)} : Maybe<&2, Role>}) ->
    {kinds(set(cs, i, c), s, own) == kinds(cs, s, own) : +List<Role>}:
  match cs i:
    case Nil{} _:
      {==}
    case Con{+d, +r} 0n:
      %h : {kind_or(_, kind(d, s, own)) <> kinds(r, s, own) == kind(d, s, own) <> kinds(r, s, own) : +List<Role>}
      {==}
    case Con{+d, +r} 1n++k:
      %set_kind(r, k, c, s, own, h) : {kind(d, s, own) <> kinds(set(r, k, c), s, own) == kind(d, s, own) <> _ : +List<Role>}
      {==}
