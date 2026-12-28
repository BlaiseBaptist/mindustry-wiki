import Base
import ./Game.bend as Game
import ./Arith.bend as A
import ./Place.bend as Pl
import ./FloorTight.bend as F
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Blocks.bend as B
import ./Law.bend as L
import ./Timing.bend as T

# The size of a print that works, from the law alone: a design with m powered
# smelters covers at least 4 m tiles, the tiles of its port blocks and
# ceil((m + 1) / 14) nodes. The facts about ports and power that
# FloorTight.floor_ports takes as arguments are proved here from Blocks.legal
# and Blocks.compile, for all blocks.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- Booleans ----

def to(-a: Bool, -b: Bool, e: {a == b : Bool}, y: Yes(a)) -> Yes(b):
  Equal.trans(Bool, b, a, True{}, Equal.sym(Bool, a, b, e), y)

def fro(-a: Bool, -b: Bool, e: {a == b : Bool}, y: Yes(b)) -> Yes(a):
  Equal.trans(Bool, a, b, True{}, e, y)

def or_l(a: Bool, -b: Bool, y: Yes(a)) -> Yes(Bool.or(a, b)):
  match a:
    case False{}:
      Empty.absurd(Yes(b), A.false_true(y))
    case True{}:
      {==}

def or_r(a: Bool, -b: Bool, y: Yes(b)) -> Yes(Bool.or(a, b)):
  match a:
    case False{}:
      y
    case True{}:
      {==}

def or_e(a: Bool, -b: Bool, y: Yes(Bool.or(a, b))) -> Yes(a) | Yes(b):
  match a:
    case False{}:
      Inr{y}
    case True{}:
      Inl{{==}}

def or_no(a: Bool, -b: Bool, n: Yes(Bool.not(a)), y: Yes(Bool.or(a, b))) -> Yes(b):
  match a:
    case False{}:
      y
    case True{}:
      Empty.absurd(Yes(b), A.false_true(n))

def or_false(a: Bool, y: Yes(Bool.or(a, False{}))) -> Yes(a):
  match a:
    case False{}:
      y
    case True{}:
      {==}

def imp(a: Bool, b: Bool) -> Bool:
  Bool.or(Bool.not(a), b)

def imp_e(a: Bool, -b: Bool, y: Yes(imp(a, b)), x: Yes(a)) -> Yes(b):
  match a:
    case False{}:
      Empty.absurd(Yes(b), A.false_true(x))
    case True{}:
      y

def imp_i(a: Bool, -b: Bool, f: Yes(a) -> Yes(b)) -> Yes(imp(a, b)):
  match a:
    case False{}:
      {==}
    case True{}:
      f({==})

def no(b: Bool, y: Yes(Bool.not(b))) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(y))

def eq_sym(a: Nat, b: Nat) -> {Nat.is_eq(a, b) == Nat.is_eq(b, a) : Bool}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      {==}
    case 1n+p 0n:
      {==}
    case 1n+p 1n+q:
      eq_sym(p, q)

def same_nat(+a: Nat, +b: Nat, y: Yes(Nat.is_eq(a, b))) -> {a == b : Nat}:
  A.eq_of_is_eq(a, b, y)

# ---- Places in a list ----

def tl(xs: +List<B.Tile>) -> +List<B.Tile>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{h, t}:
      t

def hd(xs: +List<B.Tile>) -> Maybe<&2, B.Tile>:
  match xs:
    case Nil{}:
      None{}
    case Con{h, t}:
      Some{h}

# The list without its first k tiles.
def from(xs: +List<B.Tile>, k: Nat) -> +List<B.Tile>:
  match k:
    case 0n:
      xs
    case 1n+p:
      tl(from(xs, p))

def at(xs: +List<B.Tile>, k: Nat) -> Maybe<&2, B.Tile>:
  List.get(&2, B.Tile, xs, k)

def from_cons(-h: B.Tile, -t: +List<B.Tile>, k: Nat) -> {from(h <> t, 1n+k) == from(t, k) : +List<B.Tile>}:
  match k:
    case 0n:
      {==}
    case 1n++p:
      Equal.cong(+List<B.Tile>, +List<B.Tile>, x => tl(x), from(h <> t, 1n+p), from(t, p), from_cons(h, t, p))

def from_nil(k: Nat) -> {from(Nil{}, k) == Nil{} : +List<B.Tile>}:
  match k:
    case 0n:
      {==}
    case 1n++p:
      Equal.cong(+List<B.Tile>, +List<B.Tile>, x => tl(x), from(Nil{}, p), Nil{}, from_nil(p))

def at_from(xs: +List<B.Tile>, +k: Nat) -> {hd(from(xs, k)) == at(xs, k) : Maybe<&2, B.Tile>}:
  match xs k:
    case Nil{} +k:
      Equal.cong(+List<B.Tile>, Maybe<&2, B.Tile>, x => hd(x), from(Nil{}, k), Nil{}, from_nil(k))
    case Con{h, t} 0n:
      {==}
    case Con{+h, +t} 1n++p:
      Equal.trans(Maybe<&2, B.Tile>, hd(from(h <> t, 1n+p)), hd(from(t, p)), at(t, p),
        Equal.cong(+List<B.Tile>, Maybe<&2, B.Tile>, x => hd(x), from(h <> t, 1n+p), from(t, p), from_cons(h, t, p)),
        at_from(t, p))

# A walk over all with ps left at place k: the tile there, and the next step.
def here(+all: +List<B.Tile>, +k: Nat, -t: B.Tile, -ps: +List<B.Tile>,
    e: {from(all, k) == t <> ps : +List<B.Tile>}) -> {at(all, k) == Some{t} : Maybe<&2, B.Tile>}:
  Equal.trans(Maybe<&2, B.Tile>, at(all, k), hd(from(all, k)), Some{t},
    Equal.sym(Maybe<&2, B.Tile>, hd(from(all, k)), at(all, k), at_from(all, k)),
    Equal.cong(+List<B.Tile>, Maybe<&2, B.Tile>, x => hd(x), from(all, k), t <> ps, e))

def next(-all: +List<B.Tile>, -k: Nat, -t: B.Tile, -ps: +List<B.Tile>,
    e: {from(all, k) == t <> ps : +List<B.Tile>}) -> {from(all, 1n+k) == ps : +List<B.Tile>}:
  Equal.cong(+List<B.Tile>, +List<B.Tile>, x => tl(x), from(all, k), t <> ps, e)

# ---- Kinds ----

def smelts(b: B.Block) -> Bool:
  match b:
    case B.Smelter{}:
      True{}
    case o:
      False{}

def sm(t: B.Tile) -> Bool:
  smelts(B.block_of(t))

def nd(t: B.Tile) -> Bool:
  B.is_node(B.block_of(t))

def sm_of(m: Maybe<&2, B.Tile>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{t}:
      sm(t)

def nd_of(m: Maybe<&2, B.Tile>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{t}:
      nd(t)

def some(m: Maybe<&2, B.Tile>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{t}:
      True{}

def sm_at(all: +List<B.Tile>, k: Nat) -> Bool:
  sm_of(at(all, k))

def nd_at(all: +List<B.Tile>, k: Nat) -> Bool:
  nd_of(at(all, k))

# No block is both.
def sm_not_nd(b: B.Block, x: Yes(smelts(b)), y: Yes(B.is_node(b))) -> Empty:
  match b:
    case B.Smelter{}:
      A.false_true(y)
    case B.Node{}:
      A.false_true(x)
    case B.Conveyor{}:
      A.false_true(x)
    case B.Titanium{}:
      A.false_true(x)
    case B.Armored{}:
      A.false_true(x)
    case B.Plastanium{}:
      A.false_true(x)
    case B.Junction{}:
      A.false_true(x)
    case B.Bridge{}:
      A.false_true(x)
    case B.Phase{}:
      A.false_true(x)
    case B.Sorter{}:
      A.false_true(x)
    case B.Inverted{}:
      A.false_true(x)
    case B.Router{}:
      A.false_true(x)
    case B.Distributor{}:
      A.false_true(x)
    case B.Overflow{}:
      A.false_true(x)
    case B.Underflow{}:
      A.false_true(x)
    case B.Unloader{}:
      A.false_true(x)
    case B.Driver{}:
      A.false_true(x)
    case B.Void{}:
      A.false_true(x)

def not_both(m: Maybe<&2, B.Tile>, x: Yes(sm_of(m)), y: Yes(nd_of(m))) -> Empty:
  match m:
    case None{}:
      A.false_true(x)
    case Some{t}:
      sm_not_nd(B.block_of(t), x, y)

# ---- Link rows ----

def has(rs: +List<B.Row>, i: Nat, +j: Nat) -> Bool:
  B.has_nat(B.row_at(rs, i), j)

def held_row(r: Maybe<&2, B.Row>) -> Bool:
  match r:
    case None{}:
      False{}
    case Some{x}:
      True{}

def in_rows(rs: +List<B.Row>, k: Nat) -> Bool:
  held_row(List.get(&2, B.Row, rs, k))

def rows(rs: +List<B.Row>) -> Nat:
  List.length(&2, B.Row, rs)

def row_same(rs: +List<B.Row>, a: Nat, -xs: +List<Nat>, y: Yes(in_rows(rs, a))) ->
    {B.row_at(B.set_row(rs, a, xs), a) == xs : +List<Nat>}:
  match rs a:
    case Nil{} _:
      Empty.absurd({Nil{} == xs : +List<Nat>}, A.false_true(y))
    case Con{h, t} 0n:
      {==}
    case Con{h, t} 1n+p:
      row_same(t, p, xs, y)

def row_other(rs: +List<B.Row>, a: Nat, k: Nat, -xs: +List<Nat>, y: Yes(Bool.not(Nat.is_eq(k, a)))) ->
    {B.row_at(B.set_row(rs, a, xs), k) == B.row_at(rs, k) : +List<Nat>}:
  match rs a k:
    case Nil{} _ _:
      {==}
    case Con{h, t} 0n 0n:
      Empty.absurd({xs == B.row_get(Some{h}) : +List<Nat>}, A.false_true(y))
    case Con{h, t} 0n 1n+q:
      {==}
    case Con{h, t} 1n+p 0n:
      {==}
    case Con{h, t} 1n+p 1n+q:
      row_other(t, p, q, xs, y)

def row_none(rs: +List<B.Row>, a: Nat, n: Yes(Bool.not(in_rows(rs, a)))) -> {B.row_at(rs, a) == Nil{} : +List<Nat>}:
  match rs a:
    case Nil{} _:
      {==}
    case Con{h, t} 0n:
      Empty.absurd({B.row_get(Some{h}) == Nil{} : +List<Nat>}, A.false_true(n))
    case Con{h, t} 1n+p:
      row_none(t, p, n)

def set_none(rs: +List<B.Row>, a: Nat, -xs: +List<Nat>, n: Yes(Bool.not(in_rows(rs, a)))) ->
    {B.set_row(rs, a, xs) == rs : +List<B.Row>}:
  match rs a:
    case Nil{} _:
      {==}
    case Con{h, t} 0n:
      Empty.absurd({B.Row{xs} <> t == h <> t : +List<B.Row>}, A.false_true(n))
    case Con{+h, +t} 1n++p:
      Equal.cong(+List<B.Row>, +List<B.Row>, x => h <> x, B.set_row(t, p, xs), t, set_none(t, p, xs, n))

def rows_set(rs: +List<B.Row>, a: Nat, -xs: +List<Nat>) -> {rows(B.set_row(rs, a, xs)) == rows(rs) : Nat}:
  match rs a:
    case Nil{} _:
      {==}
    case Con{h, t} 0n:
      {==}
    case Con{h, +t} 1n++p:
      A.succ_cong(rows(B.set_row(t, p, xs)), rows(t), rows_set(t, p, xs))

# As many rows as tiles, so every tile has a row.
def row_for(all: +List<B.Tile>, rs: +List<B.Row>, k: Nat, e: {rows(rs) == B.tlen(all) : Nat},
    y: Yes(some(at(all, k)))) -> Yes(in_rows(rs, k)):
  match all rs k:
    case Nil{} _ _:
      Empty.absurd(Yes(in_rows(rs, k)), A.false_true(y))
    case Con{h, t} Nil{} _:
      Empty.absurd(Yes(False{}), A.zero_succ(B.tlen(t), e))
    case Con{h, t} Con{r, s} 0n:
      {==}
    case Con{h, t} Con{r, s} 1n+p:
      row_for(t, s, p, A.succ_inj(rows(s), B.tlen(t), e), y)

def drop_has(b: Bool, +x: Nat, -r: +List<Nat>, +c: Nat, y: Yes(B.has_nat(B.drop_if(b, x, r), c))) ->
    Yes(Bool.or(Nat.is_eq(x, c), B.has_nat(r, c))):
  match b:
    case True{}:
      or_r(Nat.is_eq(x, c), B.has_nat(r, c), y)
    case False{}:
      y

def or_map(a: Bool, -b: Bool, -c: Bool, f: Yes(b) -> Yes(c), y: Yes(Bool.or(a, b))) -> Yes(Bool.or(a, c)):
  match a:
    case False{}:
      f(y)
    case True{}:
      {==}

# Taking b out of a row: what is left was there, and is not b.
def without_sub(xs: +List<Nat>, +b: Nat, +c: Nat, y: Yes(B.has_nat(B.without(xs, b), c))) -> Yes(B.has_nat(xs, c)):
  match xs:
    case Nil{}:
      y
    case Con{+x, +r}:
      or_map(Nat.is_eq(x, c), B.has_nat(B.without(r, b), c), B.has_nat(r, c), z => without_sub(r, b, c, z),
        drop_has(Nat.is_eq(x, b), x, B.without(r, b), c, y))

def keep_or(e: Bool, +x: Nat, -r: +List<Nat>, +c: Nat, n: Yes(Bool.not(Bool.and(e, Nat.is_eq(x, c)))),
    y: Yes(Bool.or(Nat.is_eq(x, c), B.has_nat(r, c)))) -> Yes(B.has_nat(B.drop_if(e, x, r), c)):
  match e:
    case True{}:
      or_no(Nat.is_eq(x, c), B.has_nat(r, c), n, y)
    case False{}:
      y

def not_two(+x: Nat, +b: Nat, +c: Nat, +n: Yes(Bool.not(Nat.is_eq(b, c)))) ->
    Yes(Bool.not(Bool.and(Nat.is_eq(x, b), Nat.is_eq(x, c)))):
  Pl.not_i(Bool.and(Nat.is_eq(x, b), Nat.is_eq(x, c)), +y =>
    Pl.not_yes(Nat.is_eq(b, c), n,
      (%same_nat(x, b, Pl.and_l(Nat.is_eq(x, b), Nat.is_eq(x, c), y)) : {Nat.is_eq(_, c) == True{} : Bool}
       Pl.and_r(Nat.is_eq(x, b), Nat.is_eq(x, c), y))))

def without_keep(xs: +List<Nat>, +b: Nat, +c: Nat, +n: Yes(Bool.not(Nat.is_eq(b, c))), y: Yes(B.has_nat(xs, c))) ->
    Yes(B.has_nat(B.without(xs, b), c)):
  match xs:
    case Nil{}:
      y
    case Con{+x, +r}:
      keep_or(Nat.is_eq(x, b), x, B.without(r, b), c, not_two(x, b, c, n),
        or_map(Nat.is_eq(x, c), B.has_nat(r, c), B.has_nat(B.without(r, b), c), z => without_keep(r, b, c, n, z), y))

def gone_step(e: Bool, +x: Nat, -r: +List<Nat>, +b: Nat, i: {Nat.is_eq(x, b) == e : Bool},
    n: Yes(B.has_nat(r, b)) -> Empty, y: Yes(B.has_nat(B.drop_if(e, x, r), b))) -> Empty:
  match e:
    case True{}:
      n(y)
    case False{}:
      n((%i : {Bool.or(_, B.has_nat(r, b)) == True{} : Bool}
         y))

def without_gone(xs: +List<Nat>, +b: Nat, y: Yes(B.has_nat(B.without(xs, b), b))) -> Empty:
  match xs:
    case Nil{}:
      A.false_true(y)
    case Con{+x, +r}:
      gone_step(Nat.is_eq(x, b), x, B.without(r, b), b, {==}, z => without_gone(r, b, z), y)

def drop_len(b: Bool, -x: Nat, +r: +List<Nat>, +n: Nat, y: Yes(Nat.is_le(B.rlen(r), n))) ->
    Yes(Nat.is_le(B.rlen(B.drop_if(b, x, r)), 1n+n)):
  match b:
    case True{}:
      A.le_trans(B.rlen(r), n, 1n+n, y, A.le_succ(n))
    case False{}:
      y

def without_len(xs: +List<Nat>, +b: Nat) -> Yes(Nat.is_le(B.rlen(B.without(xs, b)), B.rlen(xs))):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      drop_len(Nat.is_eq(x, b), x, B.without(r, b), B.rlen(r), without_len(r, b))

def snoc(xs: +List<Nat>, b: Nat) -> +List<Nat>:
  List.append(&2, Nat, xs, [b])

def snoc_len(xs: +List<Nat>, -b: Nat) -> {B.rlen(snoc(xs, b)) == 1n+B.rlen(xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{x, +r}:
      A.succ_cong(B.rlen(snoc(r, b)), 1n+B.rlen(r), snoc_len(r, b))

def snoc_keep(xs: +List<Nat>, -b: Nat, +c: Nat, y: Yes(B.has_nat(xs, c))) -> Yes(B.has_nat(snoc(xs, b), c)):
  match xs:
    case Nil{}:
      Empty.absurd(Yes(B.has_nat(snoc(Nil{}, b), c)), A.false_true(y))
    case Con{+x, +r}:
      or_map(Nat.is_eq(x, c), B.has_nat(r, c), B.has_nat(snoc(r, b), c), z => snoc_keep(r, b, c, z), y)

def snoc_new(xs: +List<Nat>, +b: Nat) -> Yes(B.has_nat(snoc(xs, b), b)):
  match xs:
    case Nil{}:
      or_l(Nat.is_eq(b, b), False{}, A.is_eq_refl(b))
    case Con{+x, +r}:
      or_r(Nat.is_eq(x, b), B.has_nat(snoc(r, b), b), snoc_new(r, b))

def snoc_back(a: Bool, -b: Bool, -c: Bool, -e: Type, y: Yes(Bool.or(a, b)), f: Yes(b) -> Yes(c) | e) ->
    Yes(Bool.or(a, c)) | e:
  match a:
    case True{}:
      Inl{{==}}
    case False{}:
      f(y)

def snoc_nil(a: Bool, y: Yes(Bool.or(a, False{}))) -> Yes(False{}) | Yes(a):
  match a:
    case False{}:
      Inl{y}
    case True{}:
      Inr{{==}}

def snoc_e(xs: +List<Nat>, +b: Nat, +c: Nat, y: Yes(B.has_nat(snoc(xs, b), c))) ->
    Yes(B.has_nat(xs, c)) | Yes(Nat.is_eq(b, c)):
  match xs:
    case Nil{}:
      snoc_nil(Nat.is_eq(b, c), y)
    case Con{+x, +r}:
      snoc_back(Nat.is_eq(x, c), B.has_nat(snoc(r, b), c), B.has_nat(r, c), Yes(Nat.is_eq(b, c)), y,
        z => snoc_e(r, b, c, z))

# Adding b to a row, once.
def new_keep(h: Bool, xs: +List<Nat>, -b: Nat, +c: Nat, y: Yes(B.has_nat(xs, c))) ->
    Yes(B.has_nat(B.add_new(h, xs, b), c)):
  match h:
    case True{}:
      y
    case False{}:
      snoc_keep(xs, b, c, y)

def new_has(h: Bool, xs: +List<Nat>, +b: Nat, i: {B.has_nat(xs, b) == h : Bool}) ->
    Yes(B.has_nat(B.add_new(h, xs, b), b)):
  match h:
    case True{}:
      i
    case False{}:
      snoc_new(xs, b)

def new_e(h: Bool, xs: +List<Nat>, +b: Nat, +c: Nat, y: Yes(B.has_nat(B.add_new(h, xs, b), c))) ->
    Yes(B.has_nat(xs, c)) | Yes(Nat.is_eq(b, c)):
  match h:
    case True{}:
      Inl{y}
    case False{}:
      snoc_e(xs, b, c, y)

def new_len(h: Bool, +xs: +List<Nat>, -b: Nat, +y: Yes(Nat.is_le(B.rlen(xs), 10n)),
    z: Yes(Bool.or(Nat.is_lt(B.rlen(xs), 10n), h))) -> Yes(Nat.is_le(B.rlen(B.add_new(h, xs, b)), 10n)):
  match h:
    case True{}:
      y
    case False{}:
      %Equal.sym(Nat, B.rlen(snoc(xs, b)), 1n+B.rlen(xs), snoc_len(xs, b)) : {Nat.is_le(_, 10n) == True{} : Bool}
      A.succ_le_of_lt(B.rlen(xs), 10n, or_false(Nat.is_lt(B.rlen(xs), 10n), z))

def has_to(-xs: +List<Nat>, -ys: +List<Nat>, +j: Nat, e: {xs == ys : +List<Nat>}, y: Yes(B.has_nat(xs, j))) ->
    Yes(B.has_nat(ys, j)):
  to(B.has_nat(xs, j), B.has_nat(ys, j), Equal.cong(+List<Nat>, Bool, z => B.has_nat(z, j), xs, ys, e), y)

def has_fro(-xs: +List<Nat>, -ys: +List<Nat>, +j: Nat, e: {xs == ys : +List<Nat>}, y: Yes(B.has_nat(ys, j))) ->
    Yes(B.has_nat(xs, j)):
  has_to(ys, xs, j, Equal.sym(+List<Nat>, xs, ys, e), y)

def in_or(+rs: +List<B.Row>, +i: Nat, +j: Nat, y: Yes(has(rs, i, j)),
    d: Yes(in_rows(rs, i)) | Yes(Bool.not(in_rows(rs, i)))) -> Yes(in_rows(rs, i)):
  match d:
    case Inl{z}:
      z
    case Inr{n}:
      Empty.absurd(Yes(in_rows(rs, i)), A.false_true(has_to(B.row_at(rs, i), Nil{}, j, row_none(rs, i, n), y)))

# A tile with a link has a row.
def has_in(+rs: +List<B.Row>, +i: Nat, +j: Nat, y: Yes(has(rs, i, j))) -> Yes(in_rows(rs, i)):
  in_or(rs, i, j, y, Pl.decide(in_rows(rs, i)))

# After a change of row a to xs, a link is in xs or was there before.
def Put(-rs: +List<B.Row>, -a: Nat, -xs: +List<Nat>, -i: Nat, -j: Nat) -> Type:
  (Yes(Nat.is_eq(i, a)) & Yes(B.has_nat(xs, j))) | (Yes(Bool.not(Nat.is_eq(i, a))) & Yes(has(rs, i, j)))

def rows_sub(+rs: +List<B.Row>, +a: Nat, +xs: +List<Nat>, +i: Nat, y: Yes(in_rows(B.set_row(rs, a, xs), i))) ->
    Yes(in_rows(rs, i)):
  match rs a i:
    case Nil{} _ _:
      y
    case Con{h, t} 0n 0n:
      {==}
    case Con{h, t} 0n 1n+q:
      y
    case Con{h, t} 1n+p 0n:
      y
    case Con{+h, +t} 1n++p 1n++q:
      rows_sub(t, p, xs, q, y)

def put_same(+rs: +List<B.Row>, +a: Nat, +xs: +List<Nat>, +j: Nat, +y: Yes(has(B.set_row(rs, a, xs), a, j))) ->
    Yes(B.has_nat(xs, j)):
  has_to(B.row_at(B.set_row(rs, a, xs), a), xs, j,
    row_same(rs, a, xs, rows_sub(rs, a, xs, a, has_in(B.set_row(rs, a, xs), a, j, y))), y)

def put_go(+rs: +List<B.Row>, +a: Nat, +xs: +List<Nat>, +i: Nat, +j: Nat, y: Yes(has(B.set_row(rs, a, xs), i, j)),
    d: Yes(Nat.is_eq(i, a)) | Yes(Bool.not(Nat.is_eq(i, a)))) -> Put(rs, a, xs, i, j):
  match d:
    case Inl{+z}:
      Inl{(z, put_same(rs, a, xs, j,
        to(has(B.set_row(rs, a, xs), i, j), has(B.set_row(rs, a, xs), a, j),
          Equal.cong(Nat, Bool, n => has(B.set_row(rs, a, xs), n, j), i, a, same_nat(i, a, z)), y)))}
    case Inr{+n}:
      Inr{(n, has_to(B.row_at(B.set_row(rs, a, xs), i), B.row_at(rs, i), j, row_other(rs, a, i, xs, n), y))}

def put(+rs: +List<B.Row>, +a: Nat, +xs: +List<Nat>, +i: Nat, +j: Nat, y: Yes(has(B.set_row(rs, a, xs), i, j))) ->
    Put(rs, a, xs, i, j):
  put_go(rs, a, xs, i, j, y, Pl.decide(Nat.is_eq(i, a)))

# In the changed row, and in the others.
def put_in(+rs: +List<B.Row>, +a: Nat, +xs: +List<Nat>, +j: Nat, r: Yes(in_rows(rs, a)), y: Yes(B.has_nat(xs, j))) ->
    Yes(has(B.set_row(rs, a, xs), a, j)):
  has_fro(B.row_at(B.set_row(rs, a, xs), a), xs, j, row_same(rs, a, xs, r), y)

def put_out(+rs: +List<B.Row>, +a: Nat, +xs: +List<Nat>, +i: Nat, +j: Nat, n: Yes(Bool.not(Nat.is_eq(i, a))),
    y: Yes(has(rs, i, j))) -> Yes(has(B.set_row(rs, a, xs), i, j)):
  has_fro(B.row_at(B.set_row(rs, a, xs), i), B.row_at(rs, i), j, row_other(rs, a, i, xs, n), y)

# A change of row a that keeps what row a had about j keeps every link to j.
def put_keep_go(+rs: +List<B.Row>, +a: Nat, +xs: +List<Nat>, +i: Nat, +j: Nat,
    f: Yes(B.has_nat(B.row_at(rs, a), j)) -> Yes(B.has_nat(xs, j)), +y: Yes(has(rs, i, j)),
    d: Yes(Nat.is_eq(i, a)) | Yes(Bool.not(Nat.is_eq(i, a)))) -> Yes(has(B.set_row(rs, a, xs), i, j)):
  match d:
    case Inl{+z}:
      +e = {same_nat(i, a, z) : {i == a : Nat}}
      +w = {to(has(rs, i, j), has(rs, a, j), Equal.cong(Nat, Bool, n => has(rs, n, j), i, a, e), y) : Yes(has(rs, a, j))}
      fro(has(B.set_row(rs, a, xs), i, j), has(B.set_row(rs, a, xs), a, j),
        Equal.cong(Nat, Bool, n => has(B.set_row(rs, a, xs), n, j), i, a, e),
        put_in(rs, a, xs, j, has_in(rs, a, j, w), f(w)))
    case Inr{n}:
      put_out(rs, a, xs, i, j, n, y)

# ---- Dropping a link ----

def cut(+rs: +List<B.Row>, +a: Nat, +b: Nat) -> +List<B.Row>:
  B.unlink_one(rs, a, b)

def cut_sub_go(+rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat,
    y: Put(rs, a, B.without(B.row_at(rs, a), b), i, j)) -> Yes(has(rs, i, j)):
  match y:
    case Inl{p}:
      (z, h) = p
      fro(has(rs, i, j), has(rs, a, j), Equal.cong(Nat, Bool, n => has(rs, n, j), i, a, same_nat(i, a, z)),
        without_sub(B.row_at(rs, a), b, j, h))
    case Inr{p}:
      (n, h) = p
      h

def cut_sub(+rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat, y: Yes(has(cut(rs, a, b), i, j))) ->
    Yes(has(rs, i, j)):
  cut_sub_go(rs, a, b, i, j, put(rs, a, B.without(B.row_at(rs, a), b), i, j, y))

def cut_gone(+rs: +List<B.Row>, +a: Nat, +b: Nat, y: Yes(has(cut(rs, a, b), a, b))) -> Empty:
  without_gone(B.row_at(rs, a), b, put_same(rs, a, B.without(B.row_at(rs, a), b), b, y))

def cut_keep_go(+rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat, n: Yes(Bool.not(Bool.and(Nat.is_eq(i, a), Nat.is_eq(b, j)))),
    y: Yes(has(rs, i, j)), d: Yes(Nat.is_eq(b, j)) | Yes(Bool.not(Nat.is_eq(b, j)))) -> Yes(has(cut(rs, a, b), i, j)):
  match d:
    case Inl{+z}:
      put_out(rs, a, B.without(B.row_at(rs, a), b), i, j,
        Pl.not_i(Nat.is_eq(i, a), w => Pl.not_yes(Bool.and(Nat.is_eq(i, a), Nat.is_eq(b, j)), n,
          Pl.and_i(Nat.is_eq(i, a), Nat.is_eq(b, j), w, z))), y)
    case Inr{+m}:
      put_keep_go(rs, a, B.without(B.row_at(rs, a), b), i, j, w => without_keep(B.row_at(rs, a), b, j, m, w), y,
        Pl.decide(Nat.is_eq(i, a)))

# Every link but a to b stays.
def cut_keep(+rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat, n: Yes(Bool.not(Bool.and(Nat.is_eq(i, a), Nat.is_eq(b, j)))),
    y: Yes(has(rs, i, j))) -> Yes(has(cut(rs, a, b), i, j)):
  cut_keep_go(rs, a, b, i, j, n, y, Pl.decide(Nat.is_eq(b, j)))

def both_same(-R: Type, +i: Nat, +a: Nat, +b: Nat, +j: Nat, +y: Yes(Bool.and(Nat.is_eq(i, a), Nat.is_eq(b, j))),
    f: {i == a : Nat} -> {b == j : Nat} -> R) -> R:
  f(same_nat(i, a, Pl.and_l(Nat.is_eq(i, a), Nat.is_eq(b, j), y)),
    same_nat(b, j, Pl.and_r(Nat.is_eq(i, a), Nat.is_eq(b, j), y)))

def has_at(+rs: +List<B.Row>, -i: Nat, -a: Nat, -b: Nat, -j: Nat, y: Yes(has(rs, i, j)), e: {i == a : Nat},
    f: {b == j : Nat}) -> Yes(has(rs, a, b)):
  %e : {has(rs, _, b) == True{} : Bool}
  %Equal.sym(Nat, b, j, f) : {has(rs, i, _) == True{} : Bool}
  y

def un_sub(+rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat, y: Yes(has(B.unlink(rs, a, b), i, j))) ->
    Yes(has(rs, i, j)):
  cut_sub(rs, a, b, i, j, cut_sub(cut(rs, a, b), b, a, i, j, y))

# A dropped link is gone at both ends.
def un_back(+rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat, +y: Yes(has(B.unlink(rs, a, b), i, j)),
    z: Yes(has(rs, j, i))) -> Yes(has(B.unlink(rs, a, b), j, i)):
  cut_keep(cut(rs, a, b), b, a, j, i,
    Pl.not_i(Bool.and(Nat.is_eq(j, b), Nat.is_eq(a, i)), w => both_same(Empty, j, b, a, i, w, e => f =>
      cut_gone(rs, a, b, cut_sub(cut(rs, a, b), b, a, a, b,
        has_at(B.unlink(rs, a, b), i, a, b, j, y, Equal.sym(Nat, a, i, f), Equal.sym(Nat, j, b, e)))))),
    cut_keep(rs, a, b, j, i,
      Pl.not_i(Bool.and(Nat.is_eq(j, a), Nat.is_eq(b, i)), w => both_same(Empty, j, a, b, i, w, e => f =>
        cut_gone(cut(rs, a, b), b, a,
          has_at(B.unlink(rs, a, b), i, b, a, j, y, Equal.sym(Nat, b, i, f), Equal.sym(Nat, j, a, e))))), z))

# ---- Making a link ----

def add(+rs: +List<B.Row>, +a: Nat, +b: Nat) -> +List<B.Row>:
  B.link_one(rs, a, b)

def add_keep(+rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat, y: Yes(has(rs, i, j))) ->
    Yes(has(add(rs, a, b), i, j)):
  put_keep_go(rs, a, B.with(B.row_at(rs, a), b), i, j,
    w => new_keep(B.has_nat(B.row_at(rs, a), b), B.row_at(rs, a), b, j, w), y, Pl.decide(Nat.is_eq(i, a)))

def add_new(+rs: +List<B.Row>, +a: Nat, +b: Nat, r: Yes(in_rows(rs, a))) -> Yes(has(add(rs, a, b), a, b)):
  put_in(rs, a, B.with(B.row_at(rs, a), b), b, r, new_has(B.has_nat(B.row_at(rs, a), b), B.row_at(rs, a), b, {==}))

def Made(-rs: +List<B.Row>, -a: Nat, -b: Nat, -i: Nat, -j: Nat) -> Type:
  Yes(has(rs, i, j)) | ({i == a : Nat} & {b == j : Nat})

def add_e_in(+rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat, e: {i == a : Nat},
    y: Yes(B.has_nat(B.row_at(rs, a), j)) | Yes(Nat.is_eq(b, j))) -> Made(rs, a, b, i, j):
  match y:
    case Inl{h}:
      Inl{fro(has(rs, i, j), has(rs, a, j), Equal.cong(Nat, Bool, n => has(rs, n, j), i, a, e), h)}
    case Inr{h}:
      Inr{(e, same_nat(b, j, h))}

def add_e_go(+rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat,
    y: Put(rs, a, B.with(B.row_at(rs, a), b), i, j)) -> Made(rs, a, b, i, j):
  match y:
    case Inl{p}:
      (z, h) = p
      add_e_in(rs, a, b, i, j, same_nat(i, a, z), new_e(B.has_nat(B.row_at(rs, a), b), B.row_at(rs, a), b, j, h))
    case Inr{p}:
      (n, h) = p
      Inl{h}

def add_e(+rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat, y: Yes(has(add(rs, a, b), i, j))) ->
    Made(rs, a, b, i, j):
  add_e_go(rs, a, b, i, j, put(rs, a, B.with(B.row_at(rs, a), b), i, j, y))

# ---- What holds of the rows while the nodes are configured ----

# A link of a smelter leads to a node, which has it too.
def good(+all: +List<B.Tile>, +rs: +List<B.Row>, +i: Nat, +j: Nat) -> Bool:
  imp(Bool.and(sm_at(all, i), has(rs, i, j)), Bool.and(nd_at(all, j), has(rs, j, i)))

# A node has at most ten links.
def cap(+all: +List<B.Tile>, +rs: +List<B.Row>, +j: Nat) -> Bool:
  imp(nd_at(all, j), Nat.is_le(B.rlen(B.row_at(rs, j)), 10n))

def good_un_go(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat,
    y: Yes(has(B.unlink(rs, a, b), i, j)), +g: Yes(Bool.and(nd_at(all, j), has(rs, j, i)))) ->
    Yes(Bool.and(nd_at(all, j), has(B.unlink(rs, a, b), j, i))):
  Pl.and_i(nd_at(all, j), has(B.unlink(rs, a, b), j, i), Pl.and_l(nd_at(all, j), has(rs, j, i), g),
    un_back(rs, a, b, i, j, y, Pl.and_r(nd_at(all, j), has(rs, j, i), g)))

def good_un(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat, +g: Yes(good(all, rs, i, j))) ->
    Yes(good(all, B.unlink(rs, a, b), i, j)):
  imp_i(Bool.and(sm_at(all, i), has(B.unlink(rs, a, b), i, j)),
    Bool.and(nd_at(all, j), has(B.unlink(rs, a, b), j, i)), +w =>
    good_un_go(all, rs, a, b, i, j, Pl.and_r(sm_at(all, i), has(B.unlink(rs, a, b), i, j), w),
      imp_e(Bool.and(sm_at(all, i), has(rs, i, j)), Bool.and(nd_at(all, j), has(rs, j, i)), g,
        Pl.and_i(sm_at(all, i), has(rs, i, j), Pl.and_l(sm_at(all, i), has(B.unlink(rs, a, b), i, j), w),
          un_sub(rs, a, b, i, j, Pl.and_r(sm_at(all, i), has(B.unlink(rs, a, b), i, j), w))))))

def link_old(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat,
    +g: Yes(Bool.and(nd_at(all, j), has(rs, j, i)))) -> Yes(Bool.and(nd_at(all, j), has(B.link(rs, a, b), j, i))):
  Pl.and_i(nd_at(all, j), has(B.link(rs, a, b), j, i), Pl.and_l(nd_at(all, j), has(rs, j, i), g),
    add_keep(add(rs, a, b), b, a, j, i, add_keep(rs, a, b, j, i, Pl.and_r(nd_at(all, j), has(rs, j, i), g))))

def link_mid(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat, +s: Yes(sm_at(all, i)),
    n: Yes(nd_at(all, a)), g: Yes(good(all, rs, i, j)), m: Made(rs, a, b, i, j)) ->
    Yes(Bool.and(nd_at(all, j), has(B.link(rs, a, b), j, i))):
  match m:
    case Inl{h}:
      link_old(all, rs, a, b, i, j, imp_e(Bool.and(sm_at(all, i), has(rs, i, j)),
        Bool.and(nd_at(all, j), has(rs, j, i)), g, Pl.and_i(sm_at(all, i), has(rs, i, j), s, h)))
    case Inr{p}:
      (e, f) = p
      Empty.absurd(Yes(Bool.and(nd_at(all, j), has(B.link(rs, a, b), j, i))), not_both(at(all, a),
        to(sm_at(all, i), sm_at(all, a), Equal.cong(Nat, Bool, x => sm_at(all, x), i, a, e), s), n))

def link_top(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat, +s: Yes(sm_at(all, i)),
    +n: Yes(nd_at(all, a)), r: Yes(in_rows(rs, a)), g: Yes(good(all, rs, i, j)), m: Made(add(rs, a, b), b, a, i, j)) ->
    Yes(Bool.and(nd_at(all, j), has(B.link(rs, a, b), j, i))):
  match m:
    case Inl{h}:
      link_mid(all, rs, a, b, i, j, s, n, g, add_e(rs, a, b, i, j, h))
    case Inr{p}:
      (e, f) = p
      %f : {Bool.and(nd_at(all, _), has(B.link(rs, a, b), _, i)) == True{} : Bool}
      %Equal.sym(Nat, i, b, e) : {Bool.and(nd_at(all, a), has(B.link(rs, a, b), a, _)) == True{} : Bool}
      Pl.and_i(nd_at(all, a), has(B.link(rs, a, b), a, b), n,
        add_keep(add(rs, a, b), b, a, a, b, add_new(rs, a, b, r)))

# A link from a node a keeps it so.
def good_link(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat, +n: Yes(nd_at(all, a)),
    +r: Yes(in_rows(rs, a)), +g: Yes(good(all, rs, i, j))) -> Yes(good(all, B.link(rs, a, b), i, j)):
  imp_i(Bool.and(sm_at(all, i), has(B.link(rs, a, b), i, j)), Bool.and(nd_at(all, j), has(B.link(rs, a, b), j, i)),
    +w => link_top(all, rs, a, b, i, j, Pl.and_l(sm_at(all, i), has(B.link(rs, a, b), i, j), w), n, r, g,
      add_e(add(rs, a, b), b, a, i, j, Pl.and_r(sm_at(all, i), has(B.link(rs, a, b), i, j), w))))

def len_to(-xs: +List<Nat>, -ys: +List<Nat>, e: {xs == ys : +List<Nat>}, y: Yes(Nat.is_le(B.rlen(xs), 10n))) ->
    Yes(Nat.is_le(B.rlen(ys), 10n)):
  to(Nat.is_le(B.rlen(xs), 10n), Nat.is_le(B.rlen(ys), 10n),
    Equal.cong(+List<Nat>, Bool, z => Nat.is_le(B.rlen(z), 10n), xs, ys, e), y)

def cap_same(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +xs: +List<Nat>, +n: Yes(nd_at(all, a)),
    c: Yes(cap(all, rs, a)), f: Yes(Nat.is_le(B.rlen(B.row_at(rs, a)), 10n)) -> Yes(Nat.is_le(B.rlen(xs), 10n)),
    d: Yes(in_rows(rs, a)) | Yes(Bool.not(in_rows(rs, a)))) -> Yes(Nat.is_le(B.rlen(B.row_at(B.set_row(rs, a, xs), a)), 10n)):
  match d:
    case Inl{r}:
      len_to(xs, B.row_at(B.set_row(rs, a, xs), a), Equal.sym(+List<Nat>, B.row_at(B.set_row(rs, a, xs), a), xs,
        row_same(rs, a, xs, r)), f(imp_e(nd_at(all, a), Nat.is_le(B.rlen(B.row_at(rs, a)), 10n), c, n)))
    case Inr{r}:
      len_to(B.row_at(rs, a), B.row_at(B.set_row(rs, a, xs), a), Equal.cong(+List<B.Row>, +List<Nat>, z => B.row_at(z, a),
        rs, B.set_row(rs, a, xs), Equal.sym(+List<B.Row>, B.set_row(rs, a, xs), rs, set_none(rs, a, xs, r))),
        imp_e(nd_at(all, a), Nat.is_le(B.rlen(B.row_at(rs, a)), 10n), c, n))

def cap_go(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +xs: +List<Nat>, +j: Nat, +n: Yes(nd_at(all, j)),
    c: Yes(cap(all, rs, j)),
    f: Yes(nd_at(all, a)) -> Yes(Nat.is_le(B.rlen(B.row_at(rs, a)), 10n)) -> Yes(Nat.is_le(B.rlen(xs), 10n)),
    d: Yes(Nat.is_eq(j, a)) | Yes(Bool.not(Nat.is_eq(j, a)))) -> Yes(Nat.is_le(B.rlen(B.row_at(B.set_row(rs, a, xs), j)), 10n)):
  match d:
    case Inl{z}:
      +e = {Equal.sym(Nat, j, a, same_nat(j, a, z)) : {a == j : Nat}}
      %e : {Nat.is_le(B.rlen(B.row_at(B.set_row(rs, a, xs), _)), 10n) == True{} : Bool}
      +m = {to(nd_at(all, j), nd_at(all, a), Equal.cong(Nat, Bool, x => nd_at(all, x), j, a, Equal.sym(Nat, a, j, e)), n) :
        Yes(nd_at(all, a))}
      cap_same(all, rs, a, xs, m,
        to(cap(all, rs, j), cap(all, rs, a), Equal.cong(Nat, Bool, x => cap(all, rs, x), j, a, Equal.sym(Nat, a, j, e)), c),
        f(m), Pl.decide(in_rows(rs, a)))
    case Inr{z}:
      len_to(B.row_at(rs, j), B.row_at(B.set_row(rs, a, xs), j), Equal.sym(+List<Nat>, B.row_at(B.set_row(rs, a, xs), j),
        B.row_at(rs, j), row_other(rs, a, j, xs, z)), imp_e(nd_at(all, j), Nat.is_le(B.rlen(B.row_at(rs, j)), 10n), c, n))

# A changed row of a node must stay within ten links.
def cap_set(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +xs: +List<Nat>, +j: Nat, c: Yes(cap(all, rs, j)),
    f: Yes(nd_at(all, a)) -> Yes(Nat.is_le(B.rlen(B.row_at(rs, a)), 10n)) -> Yes(Nat.is_le(B.rlen(xs), 10n))) ->
    Yes(cap(all, B.set_row(rs, a, xs), j)):
  imp_i(nd_at(all, j), Nat.is_le(B.rlen(B.row_at(B.set_row(rs, a, xs), j)), 10n), n =>
    cap_go(all, rs, a, xs, j, n, c, f, Pl.decide(Nat.is_eq(j, a))))

def cap_cut(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +j: Nat, c: Yes(cap(all, rs, j))) ->
    Yes(cap(all, cut(rs, a, b), j)):
  cap_set(all, rs, a, B.without(B.row_at(rs, a), b), j, c, n => y =>
    A.le_trans(B.rlen(B.without(B.row_at(rs, a), b)), B.rlen(B.row_at(rs, a)), 10n, without_len(B.row_at(rs, a), b), y))

# The room a link needs at a node.
def room(+rs: +List<B.Row>, +a: Nat, +b: Nat) -> Bool:
  Bool.or(Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n), has(rs, a, b))

def cap_add(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +j: Nat, c: Yes(cap(all, rs, j)),
    f: Yes(nd_at(all, a)) -> Yes(room(rs, a, b))) -> Yes(cap(all, add(rs, a, b), j)):
  cap_set(all, rs, a, B.with(B.row_at(rs, a), b), j, c, n => y =>
    new_len(has(rs, a, b), B.row_at(rs, a), b, y, f(n)))

def room_add(+rs: +List<B.Row>, +a: Nat, +b: Nat, n: Yes(Bool.not(Nat.is_eq(b, a))), y: Yes(room(rs, b, a))) ->
    Yes(room(add(rs, a, b), b, a)):
  fro(room(add(rs, a, b), b, a), room(rs, b, a),
    Equal.cong(+List<Nat>, Bool, z => Bool.or(Nat.is_lt(B.rlen(z), 10n), B.has_nat(z, a)),
      B.row_at(add(rs, a, b), b), B.row_at(rs, b), row_other(rs, a, b, B.with(B.row_at(rs, a), b), n)), y)

def cap_link(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +j: Nat, c: Yes(cap(all, rs, j)),
    n: Yes(Bool.not(Nat.is_eq(b, a))), f: Yes(Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n)),
    g: Yes(nd_at(all, b)) -> Yes(room(rs, b, a))) -> Yes(cap(all, B.link(rs, a, b), j)):
  cap_add(all, add(rs, a, b), b, a, j,
    cap_add(all, rs, a, b, j, c, m => or_l(Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n), has(rs, a, b), f)),
    m => room_add(rs, a, b, n, g(m)))

# What find names stands there.
def spot_ok(+all: +List<B.Tile>, m: Maybe<&2, B.Spot>) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{B.Spot{+k, +t}}:
      Bool.and(some(at(all, k)), Bool.and(imp(nd_at(all, k), nd(t)), imp(nd(t), nd_at(all, k))))

def imp_refl(b: Bool) -> Yes(imp(b, b)):
  match b:
    case False{}:
      {==}
    case True{}:
      {==}

def spot_here(+all: +List<B.Tile>, +k: Nat, +t: B.Tile, e: {at(all, k) == Some{t} : Maybe<&2, B.Tile>}) ->
    Yes(spot_ok(all, Some{B.Spot{k, t}})):
  %Equal.sym(Maybe<&2, B.Tile>, at(all, k), Some{t}, e) :
    {Bool.and(some(_), Bool.and(imp(nd_of(_), nd(t)), imp(nd(t), nd_of(_)))) == True{} : Bool}
  Pl.and_i(imp(nd(t), nd(t)), imp(nd(t), nd(t)), imp_refl(nd(t)), imp_refl(nd(t)))

def hit_ok(yes: Bool, +all: +List<B.Tile>, +k: Nat, +t: B.Tile, -rest: Unit -> Maybe<&2, B.Spot>,
    e: {at(all, k) == Some{t} : Maybe<&2, B.Tile>}, r: Yes(spot_ok(all, rest(Unit{})))) ->
    Yes(spot_ok(all, B.hit(yes, k, t, rest))):
  match yes:
    case True{}:
      spot_here(all, k, t, e)
    case False{}:
      r

def find_ok(ts: +List<B.Tile>, +k: Nat, +all: +List<B.Tile>, +x: Nat, +y: Nat, +e: {from(all, k) == ts : +List<B.Tile>}) ->
    Yes(spot_ok(all, B.find(ts, k, x, y))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      hit_ok(B.covers(t, x, y), all, k, t, u => B.find(r, 1n+k, x, y), here(all, k, t, r, e),
        find_ok(r, 1n+k, all, x, y, next(all, k, t, r, e)))

def full(all: +List<B.Tile>, rs: +List<B.Row>) -> Bool:
  Nat.is_eq(rows(rs), B.tlen(all))

def inv(+all: +List<B.Tile>, +rs: +List<B.Row>, +i: Nat, +j: Nat) -> Bool:
  Bool.and(full(all, rs), Bool.and(good(all, rs, i, j), cap(all, rs, j)))

def inv_full(+all: +List<B.Tile>, +rs: +List<B.Row>, +i: Nat, +j: Nat, v: Yes(inv(all, rs, i, j))) -> Yes(full(all, rs)):
  Pl.and_l(full(all, rs), Bool.and(good(all, rs, i, j), cap(all, rs, j)), v)

def inv_good(+all: +List<B.Tile>, +rs: +List<B.Row>, +i: Nat, +j: Nat, v: Yes(inv(all, rs, i, j))) ->
    Yes(good(all, rs, i, j)):
  Pl.and_l(good(all, rs, i, j), cap(all, rs, j), Pl.and_r(full(all, rs), Bool.and(good(all, rs, i, j), cap(all, rs, j)), v))

def inv_cap(+all: +List<B.Tile>, +rs: +List<B.Row>, +i: Nat, +j: Nat, v: Yes(inv(all, rs, i, j))) -> Yes(cap(all, rs, j)):
  Pl.and_r(good(all, rs, i, j), cap(all, rs, j), Pl.and_r(full(all, rs), Bool.and(good(all, rs, i, j), cap(all, rs, j)), v))

def inv_i(+all: +List<B.Tile>, +rs: +List<B.Row>, +i: Nat, +j: Nat, f: Yes(full(all, rs)), g: Yes(good(all, rs, i, j)),
    c: Yes(cap(all, rs, j))) -> Yes(inv(all, rs, i, j)):
  Pl.and_i(full(all, rs), Bool.and(good(all, rs, i, j), cap(all, rs, j)), f,
    Pl.and_i(good(all, rs, i, j), cap(all, rs, j), g, c))

def full_set(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +xs: +List<Nat>, f: Yes(full(all, rs))) ->
    Yes(full(all, B.set_row(rs, a, xs))):
  %Equal.sym(Nat, rows(B.set_row(rs, a, xs)), rows(rs), rows_set(rs, a, xs)) :
    {Nat.is_eq(_, B.tlen(all)) == True{} : Bool}
  f

def full_two(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +xs: +List<Nat>, +b: Nat, +ys: +List<Nat>,
    f: Yes(full(all, rs))) -> Yes(full(all, B.set_row(B.set_row(rs, a, xs), b, ys))):
  full_set(all, B.set_row(rs, a, xs), b, ys, full_set(all, rs, a, xs, f))

def inv_un(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat, +v: Yes(inv(all, rs, i, j))) ->
    Yes(inv(all, B.unlink(rs, a, b), i, j)):
  inv_i(all, B.unlink(rs, a, b), i, j,
    full_two(all, rs, a, B.without(B.row_at(rs, a), b), b, B.without(B.row_at(cut(rs, a, b), b), a), inv_full(all, rs, i, j, v)),
    good_un(all, rs, a, b, i, j, inv_good(all, rs, i, j, v)),
    cap_cut(all, cut(rs, a, b), b, a, j, cap_cut(all, rs, a, b, j, inv_cap(all, rs, i, j, v))))

def inv_link(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat, +v: Yes(inv(all, rs, i, j)),
    +n: Yes(nd_at(all, a)), +o: Yes(some(at(all, a))), m: Yes(Bool.not(Nat.is_eq(b, a))),
    f: Yes(Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n)), g: Yes(nd_at(all, b)) -> Yes(room(rs, b, a))) ->
    Yes(inv(all, B.link(rs, a, b), i, j)):
  inv_i(all, B.link(rs, a, b), i, j,
    full_two(all, rs, a, B.with(B.row_at(rs, a), b), b, B.with(B.row_at(add(rs, a, b), b), a), inv_full(all, rs, i, j, v)),
    good_link(all, rs, a, b, i, j, n,
      row_for(all, rs, a, same_nat(rows(rs), B.tlen(all), inv_full(all, rs, i, j, v)), o), inv_good(all, rs, i, j, v)),
    cap_link(all, rs, a, b, j, inv_cap(all, rs, i, j, v), m, f, g))

# The test relink makes before it links.
def fits(+rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +b: Nat, +q: B.Tile) -> Bool:
  Bool.not(Nat.is_eq(a, b)) && (B.has_power(B.block_of(q)) &&
    ((B.laser(pa, q) || (B.is_node(B.block_of(q)) && B.laser(q, pa))) &&
    ((Bool.not(B.is_node(B.block_of(q))) || (Nat.is_lt(B.rlen(B.row_at(rs, b)), 10n) || B.has_nat(B.row_at(rs, b), a))) &&
    Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n))))

def Fits(-rs: +List<B.Row>, -a: Nat, -b: Nat, -q: B.Tile) -> Type:
  Yes(Bool.not(Nat.is_eq(b, a))) & (Yes(imp(nd(q), room(rs, b, a))) & Yes(Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n)))

def fits_e(+rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +b: Nat, +q: B.Tile, +y: Yes(fits(rs, a, pa, b, q))) -> Fits(rs, a, b, q):
  +l = {(B.laser(pa, q) || (B.is_node(B.block_of(q)) && B.laser(q, pa))) : Bool}
  +w = {Pl.and_r(l, imp(nd(q), room(rs, b, a)) && Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n),
    Pl.and_r(B.has_power(B.block_of(q)), l && (imp(nd(q), room(rs, b, a)) && Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n)),
      Pl.and_r(Bool.not(Nat.is_eq(a, b)), B.has_power(B.block_of(q)) && (l && (imp(nd(q), room(rs, b, a)) &&
        Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n))), y))) :
    Yes(imp(nd(q), room(rs, b, a)) && Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n))}
  ((%eq_sym(a, b) : {Bool.not(_) == True{} : Bool}
    Pl.and_l(Bool.not(Nat.is_eq(a, b)), B.has_power(B.block_of(q)) && (l && (imp(nd(q), room(rs, b, a)) &&
        Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n))), y)),
    (Pl.and_l(imp(nd(q), room(rs, b, a)), Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n), w),
     Pl.and_r(imp(nd(q), room(rs, b, a)), Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n), w)))

def inv_fits(+all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +q: B.Tile, +i: Nat, +j: Nat,
    +v: Yes(inv(all, rs, i, j)), +n: Yes(nd_at(all, a)), +o: Yes(some(at(all, a))), +s: Yes(spot_ok(all, Some{B.Spot{b, q}})),
    f: Fits(rs, a, b, q)) -> Yes(inv(all, B.link(rs, a, b), i, j)):
  (m, r, l) = f
  inv_link(all, rs, a, b, i, j, v, n, o, m, l, z => imp_e(nd(q), room(rs, b, a), r,
    imp_e(nd_at(all, b), nd(q), Pl.and_l(imp(nd_at(all, b), nd(q)), imp(nd(q), nd_at(all, b)),
      Pl.and_r(some(at(all, b)), Bool.and(imp(nd_at(all, b), nd(q)), imp(nd(q), nd_at(all, b))), s)), z)))

def inv_toggle(undo: Bool, ok: Bool, +all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat, +i: Nat, +j: Nat,
    +v: Yes(inv(all, rs, i, j)), f: Yes(ok) -> Yes(inv(all, B.link(rs, a, b), i, j))) ->
    Yes(inv(all, B.toggle_go(undo, ok, rs, a, b), i, j)):
  match undo ok:
    case True{} True{}:
      inv_un(all, rs, a, b, i, j, v)
    case True{} False{}:
      inv_un(all, rs, a, b, i, j, v)
    case False{} True{}:
      f({==})
    case False{} False{}:
      v

def inv_relink(hit: Maybe<&2, B.Spot>, +all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +tx: Nat, +ty: Nat,
    +i: Nat, +j: Nat, +v: Yes(inv(all, rs, i, j)), +n: Yes(nd_at(all, a)), +o: Yes(some(at(all, a))),
    +s: Yes(spot_ok(all, hit))) -> Yes(inv(all, B.relink(hit, rs, a, pa, tx, ty), i, j)):
  match hit:
    case None{}:
      v
    case Some{B.Spot{+b, +q}}:
      inv_toggle(B.own_tile(q, tx, ty) && B.has_nat(B.row_at(rs, a), b), fits(rs, a, pa, b, q), all, rs, a, b, i, j, v,
        y => inv_fits(all, rs, a, b, q, i, j, v, n, o, s, fits_e(rs, a, pa, b, q, y)))

def inv_clear(olds: +List<Nat>, +all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +i: Nat, +j: Nat,
    v: Yes(inv(all, rs, i, j))) -> Yes(inv(all, B.clear(olds, rs, a), i, j)):
  match olds:
    case Nil{}:
      v
    case Con{+x, r}:
      inv_clear(r, all, B.unlink(rs, a, x), a, i, j, inv_un(all, rs, a, x, i, j, v))

def inv_links(ks: +List<Game.Link>, +all: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +i: Nat, +j: Nat,
    v: Yes(inv(all, rs, i, j)), +n: Yes(nd_at(all, a)), +o: Yes(some(at(all, a)))) ->
    Yes(inv(all, B.node_links(ks, all, rs, a, pa), i, j)):
  match ks:
    case Nil{}:
      v
    case Con{Game.Link{+tx, +ty}, r}:
      inv_links(r, all, B.relink(B.find(all, 0n, tx, ty), rs, a, pa, tx, ty), a, pa, i, j,
        inv_relink(B.find(all, 0n, tx, ty), all, rs, a, pa, tx, ty, i, j, v, n, o, find_ok(all, 0n, all, tx, ty, {==})), n, o)

def is_links(m: Maybe<&2, +List<Game.Link>>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{k}:
      True{}

def node_links_nd(t: B.Tile, y: Yes(is_links(B.node_of(t)))) -> Yes(nd(t)):
  match t:
    case B.Tile{b, x, ty, r, it, to, ls}:
      match b:
        case B.Node{}:
          {==}
        case B.Smelter{}:
          y
        case B.Conveyor{}:
          y
        case B.Titanium{}:
          y
        case B.Armored{}:
          y
        case B.Plastanium{}:
          y
        case B.Junction{}:
          y
        case B.Bridge{}:
          y
        case B.Phase{}:
          y
        case B.Sorter{}:
          y
        case B.Inverted{}:
          y
        case B.Router{}:
          y
        case B.Distributor{}:
          y
        case B.Overflow{}:
          y
        case B.Underflow{}:
          y
        case B.Unloader{}:
          y
        case B.Driver{}:
          y
        case B.Void{}:
          y

def inv_one(ks: Maybe<&2, +List<Game.Link>>, +all: +List<B.Tile>, +rs: +List<B.Row>, +k: Nat, +t: B.Tile, +i: Nat, +j: Nat,
    +e: {at(all, k) == Some{t} : Maybe<&2, B.Tile>}, f: Yes(is_links(ks)) -> Yes(nd(t)), v: Yes(inv(all, rs, i, j))) ->
    Yes(inv(all, B.wire_one(ks, all, rs, k, t), i, j)):
  match ks:
    case None{}:
      v
    case Some{ls}:
      inv_links(ls, all, B.clear(B.row_at(rs, k), rs, k), k, t, i, j, inv_clear(B.row_at(rs, k), all, rs, k, i, j, v),
        fro(nd_at(all, k), nd(t), Equal.cong(Maybe<&2, B.Tile>, Bool, m => nd_of(m), at(all, k), Some{t}, e), f({==})),
        fro(some(at(all, k)), True{}, Equal.cong(Maybe<&2, B.Tile>, Bool, m => some(m), at(all, k), Some{t}, e), {==}))

def inv_wire(ps: +List<B.Tile>, +k: Nat, +all: +List<B.Tile>, +rs: +List<B.Row>, +i: Nat, +j: Nat,
    +e: {from(all, k) == ps : +List<B.Tile>}, v: Yes(inv(all, rs, i, j))) -> Yes(inv(all, B.wire(ps, k, all, rs), i, j)):
  match ps:
    case Nil{}:
      v
    case Con{+t, +r}:
      inv_wire(r, 1n+k, all, B.wire_one(B.node_of(t), all, rs, k, t), i, j, next(all, k, t, r, e),
        inv_one(B.node_of(t), all, rs, k, t, i, j, here(all, k, t, r, e), y => node_links_nd(t, y), v))

def no_rows_at(ts: +List<B.Tile>, i: Nat) -> {B.row_at(B.no_rows(ts), i) == Nil{} : +List<Nat>}:
  match ts i:
    case Nil{} _:
      {==}
    case Con{h, t} 0n:
      {==}
    case Con{h, t} 1n+p:
      no_rows_at(t, p)

def no_rows_len(ts: +List<B.Tile>) -> Yes(full(ts, B.no_rows(ts))):
  match ts:
    case Nil{}:
      {==}
    case Con{h, t}:
      no_rows_len(t)

# The links of a print's nodes, once they are all configured.
def wires(+all: +List<B.Tile>) -> +List<B.Row>:
  B.wire(all, 0n, all, B.no_rows(all))

def wired(+all: +List<B.Tile>, +i: Nat, +j: Nat) -> Yes(inv(all, wires(all), i, j)):
  inv_wire(all, 0n, all, B.no_rows(all), i, j, {==}, inv_i(all, B.no_rows(all), i, j, no_rows_len(all),
    imp_i(Bool.and(sm_at(all, i), has(B.no_rows(all), i, j)), Bool.and(nd_at(all, j), has(B.no_rows(all), j, i)), y =>
      Empty.absurd(Yes(Bool.and(nd_at(all, j), has(B.no_rows(all), j, i))), A.false_true(
        has_to(B.row_at(B.no_rows(all), i), Nil{}, j, no_rows_at(all, i), Pl.and_r(sm_at(all, i), has(B.no_rows(all), i, j), y))))),
    imp_i(nd_at(all, j), Nat.is_le(B.rlen(B.row_at(B.no_rows(all), j)), 10n), y =>
      len_to(Nil{}, B.row_at(B.no_rows(all), j), Equal.sym(+List<Nat>, B.row_at(B.no_rows(all), j), Nil{}, no_rows_at(all, j)),
        {==}))))

# ---- Footprints ----

def bit(b: Bool) -> Nat:
  Pl.bit(b)

def size_pos(b: B.Block) -> Yes(Nat.is_lt(0n, B.size(b))):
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
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

# How many tiles cover the cell x, y.
def cover(ts: +List<B.Tile>, +x: Nat, +y: Nat) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(bit(B.covers(t, x, y)), cover(r, x, y))

def inside_both(+x: Nat, +p: Nat, +s: Nat, +q: Nat, +r: Nat, +u: Yes(M.inside(x, p, s)), +v: Yes(M.inside(x, q, r))) ->
    Yes(Nat.is_lt(p, Nat.add(q, r)) && Nat.is_lt(q, Nat.add(p, s))):
  Pl.and_i(Nat.is_lt(p, Nat.add(q, r)), Nat.is_lt(q, Nat.add(p, s)),
    A.le_lt_trans(p, x, Nat.add(q, r), Pl.and_l(Nat.is_le(p, x), Nat.is_lt(x, Nat.add(p, s)), u),
      Pl.and_r(Nat.is_le(q, x), Nat.is_lt(x, Nat.add(q, r)), v)),
    A.le_lt_trans(q, x, Nat.add(p, s), Pl.and_l(Nat.is_le(q, x), Nat.is_lt(x, Nat.add(q, r)), v),
      Pl.and_r(Nat.is_le(p, x), Nat.is_lt(x, Nat.add(p, s)), u)))

def shared(p: B.Tile, q: B.Tile, +x: Nat, +y: Nat, +u: Yes(B.covers(p, x, y)), +v: Yes(B.covers(q, x, y))) ->
    Yes(B.overlap(p, q)):
  match p:
    case B.Tile{+pb, +px, +py, pr, pi, pt, pl}:
      match q:
        case B.Tile{+qb, +qx, +qy, qr, qi, qt, ql}:
          Pl.and_i(Nat.is_lt(px, Nat.add(qx, B.size(qb))) && Nat.is_lt(qx, Nat.add(px, B.size(pb))),
            Nat.is_lt(py, Nat.add(qy, B.size(qb))) && Nat.is_lt(qy, Nat.add(py, B.size(pb))),
            inside_both(x, px, B.size(pb), qx, B.size(qb),
              Pl.and_l(M.inside(x, px, B.size(pb)), M.inside(y, py, B.size(pb)), u),
              Pl.and_l(M.inside(x, qx, B.size(qb)), M.inside(y, qy, B.size(qb)), v)),
            inside_both(y, py, B.size(pb), qy, B.size(qb),
              Pl.and_r(M.inside(x, px, B.size(pb)), M.inside(y, py, B.size(pb)), u),
              Pl.and_r(M.inside(x, qx, B.size(qb)), M.inside(y, qy, B.size(qb)), v)))

def cover_none(us: +List<B.Tile>, +t: B.Tile, +x: Nat, +y: Nat, +e: Yes(B.clear_of(us, t)), +c: Yes(B.covers(t, x, y))) ->
    {cover(us, x, y) == 0n : Nat}:
  match us:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      %Equal.sym(Bool, B.covers(u, x, y), False{}, Pl.refute(B.covers(u, x, y), v =>
        Pl.not_yes(B.overlap(t, u), Pl.and_l(Bool.not(B.overlap(t, u)), B.clear_of(r, t), e), shared(t, u, x, y, c, v)))) :
        {Nat.add(bit(_), cover(r, x, y)) == 0n : Nat}
      cover_none(r, t, x, y, Pl.and_r(Bool.not(B.overlap(t, u)), B.clear_of(r, t), e), c)

# Blocks that don't overlap cover a cell at most once.
def cover_one(ts: +List<B.Tile>, +x: Nat, +y: Nat, +e: Yes(B.apart(ts))) -> Yes(Nat.is_le(cover(ts, x, y), 1n)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      Pl.cover_step(B.covers(t, x, y), cover(r, x, y),
        +c => cover_none(r, t, x, y, Pl.and_l(B.clear_of(r, t), B.apart(r), e), c),
        cover_one(r, x, y, Pl.and_r(B.clear_of(r, t), B.apart(r), e)))

def side(p: B.Tile, q: B.Tile) -> Bool:
  B.is_side(B.touching(p, q))

def Or4(-a: Bool, -b: Bool, -c: Bool, -d: Bool) -> Type:
  (Yes(a) | Yes(b)) | (Yes(c) | Yes(d))

def toward_e(a: Bool, b: Bool, c: Bool, d: Bool, y: Yes(B.is_side(M.toward(a, b, c, d)))) -> Or4(a, b, c, d):
  match a b c d:
    case True{} _ _ _:
      Inl{Inl{{==}}}
    case False{} True{} _ _:
      Inl{Inr{{==}}}
    case False{} False{} True{} _:
      Inr{Inl{{==}}}
    case False{} False{} False{} True{}:
      Inr{Inr{{==}}}
    case False{} False{} False{} False{}:
      Empty.absurd(Or4(False{}, False{}, False{}, False{}), A.false_true(y))

def toward_i(a: Bool, b: Bool, c: Bool, d: Bool, y: Or4(a, b, c, d)) -> Yes(B.is_side(M.toward(a, b, c, d))):
  match a b c d:
    case True{} True{} True{} True{}:
      {==}
    case True{} True{} True{} False{}:
      {==}
    case True{} True{} False{} True{}:
      {==}
    case True{} True{} False{} False{}:
      {==}
    case True{} False{} True{} True{}:
      {==}
    case True{} False{} True{} False{}:
      {==}
    case True{} False{} False{} True{}:
      {==}
    case True{} False{} False{} False{}:
      {==}
    case False{} True{} True{} True{}:
      {==}
    case False{} True{} True{} False{}:
      {==}
    case False{} True{} False{} True{}:
      {==}
    case False{} True{} False{} False{}:
      {==}
    case False{} False{} True{} True{}:
      {==}
    case False{} False{} True{} False{}:
      {==}
    case False{} False{} False{} True{}:
      {==}
    case False{} False{} False{} False{}:
      match y:
        case Inl{Inl{z}}:
          z
        case Inl{Inr{z}}:
          z
        case Inr{Inl{z}}:
          z
        case Inr{Inr{z}}:
          z

def swap_and(a: Bool, b: Bool, y: Yes(a && b)) -> Yes(b && a):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      y
    case False{} True{}:
      y
    case False{} False{}:
      y

# p beside q on one axis and level with it on the other, seen from q.
def turned(+o: Bool, +a: Bool, +b: Bool, +u: Nat, +v: Nat, i: {(a && b) == o : Bool}, +y: Yes(o && Nat.is_eq(u, v))) ->
    Yes((b && a) && Nat.is_eq(v, u)):
  Pl.and_i(b && a, Nat.is_eq(v, u),
    swap_and(a, b, fro(a && b, o, i, Pl.and_l(o, Nat.is_eq(u, v), y))),
    to(Nat.is_eq(u, v), Nat.is_eq(v, u), eq_sym(u, v), Pl.and_r(o, Nat.is_eq(u, v), y)))

def level(+p: Nat, +s: Nat, +q: Nat, +r: Nat) -> Bool:
  Nat.is_lt(p, Nat.add(q, r)) && Nat.is_lt(q, Nat.add(p, s))

def flip_go(+px: Nat, +py: Nat, +s: Nat, +qx: Nat, +qy: Nat, +r: Nat,
    y: Or4(level(py, s, qy, r) && Nat.is_eq(qx, Nat.add(px, s)), level(px, s, qx, r) && Nat.is_eq(qy, Nat.add(py, s)),
      level(py, s, qy, r) && Nat.is_eq(Nat.add(qx, r), px), level(px, s, qx, r) && Nat.is_eq(Nat.add(qy, r), py))) ->
    Or4(level(qy, r, py, s) && Nat.is_eq(px, Nat.add(qx, r)), level(qx, r, px, s) && Nat.is_eq(py, Nat.add(qy, r)),
      level(qy, r, py, s) && Nat.is_eq(Nat.add(px, s), qx), level(qx, r, px, s) && Nat.is_eq(Nat.add(py, s), qy)):
  match y:
    case Inl{Inl{z}}:
      Inr{Inl{turned(level(py, s, qy, r), Nat.is_lt(py, Nat.add(qy, r)), Nat.is_lt(qy, Nat.add(py, s)), qx, Nat.add(px, s), {==}, z)}}
    case Inl{Inr{z}}:
      Inr{Inr{turned(level(px, s, qx, r), Nat.is_lt(px, Nat.add(qx, r)), Nat.is_lt(qx, Nat.add(px, s)), qy, Nat.add(py, s), {==}, z)}}
    case Inr{Inl{z}}:
      Inl{Inl{turned(level(py, s, qy, r), Nat.is_lt(py, Nat.add(qy, r)), Nat.is_lt(qy, Nat.add(py, s)), Nat.add(qx, r), px, {==}, z)}}
    case Inr{Inr{z}}:
      Inl{Inr{turned(level(px, s, qx, r), Nat.is_lt(px, Nat.add(qx, r)), Nat.is_lt(qx, Nat.add(px, s)), Nat.add(qy, r), py, {==}, z)}}

# Touching goes both ways.
def side_flip(p: B.Tile, q: B.Tile, y: Yes(side(p, q))) -> Yes(side(q, p)):
  match p:
    case B.Tile{+pb, +px, +py, pr, pi, pt, pl}:
      match q:
        case B.Tile{+qb, +qx, +qy, qr, qi, qt, ql}:
          +s = B.size(pb)
          +r = B.size(qb)
          toward_i(level(qy, r, py, s) && Nat.is_eq(px, Nat.add(qx, r)), level(qx, r, px, s) && Nat.is_eq(py, Nat.add(qy, r)),
            level(qy, r, py, s) && Nat.is_eq(Nat.add(px, s), qx), level(qx, r, px, s) && Nat.is_eq(Nat.add(py, s), qy),
            flip_go(px, py, s, qx, qy, r,
              toward_e(level(py, s, qy, r) && Nat.is_eq(qx, Nat.add(px, s)), level(px, s, qx, r) && Nat.is_eq(qy, Nat.add(py, s)),
                level(py, s, qy, r) && Nat.is_eq(Nat.add(qx, r), px), level(px, s, qx, r) && Nat.is_eq(Nat.add(qy, r), py), y)))

# The cells around a tile of size 1.
def lt_succ_e(+q: Nat, +p: Nat, y: Yes(Nat.is_lt(q, 1n+p))) -> Yes(Nat.is_le(q, p)):
  match q p:
    case 0n _:
      A.zero_le(p)
    case 1n+a 0n:
      Empty.absurd(Yes(Nat.is_le(1n+a, 0n)), A.not_lt_zero(a, y))
    case 1n++a 1n++b:
      lt_succ_e(a, b, y)

def add_one(+p: Nat) -> {Nat.add(p, 1n) == 1n+p : Nat}:
  Equal.trans(Nat, Nat.add(p, 1n), 1n+Nat.add(p, 0n), 1n+p, A.add_succ(p, 0n), A.succ_cong(Nat.add(p, 0n), p, A.add_zero(p)))

def level_in(+p: Nat, +q: Nat, +r: Nat, +y: Yes(level(p, 1n, q, r))) -> Yes(M.inside(p, q, r)):
  Pl.and_i(Nat.is_le(q, p), Nat.is_lt(p, Nat.add(q, r)),
    lt_succ_e(q, p, (%add_one(p) : {Nat.is_lt(q, _) == True{} : Bool}
      Pl.and_r(Nat.is_lt(p, Nat.add(q, r)), Nat.is_lt(q, Nat.add(p, 1n)), y))),
    Pl.and_l(Nat.is_lt(p, Nat.add(q, r)), Nat.is_lt(q, Nat.add(p, 1n)), y))

def after_in(+p: Nat, +q: Nat, +r: Nat, z: Yes(Nat.is_lt(0n, r)), y: Yes(Nat.is_eq(q, Nat.add(p, 1n)))) -> Yes(M.inside(1n+p, q, r)):
  %Equal.trans(Nat, 1n+p, Nat.add(p, 1n), q, Equal.sym(Nat, Nat.add(p, 1n), 1n+p, add_one(p)),
    Equal.sym(Nat, q, Nat.add(p, 1n), same_nat(q, Nat.add(p, 1n), y))) : {M.inside(1n+p, _, r) == True{} : Bool}
  Pl.and_i(Nat.is_le(1n+p, 1n+p), Nat.is_lt(1n+p, Nat.add(1n+p, r)), A.le_refl(1n+p), Pl.add_pos(1n+p, r, z))

def before_at(q: Nat, +r: Nat, z: Yes(Nat.is_lt(0n, r))) -> Yes(M.inside(A.pred(Nat.add(q, r)), q, r)):
  match q r:
    case 0n 0n:
      Empty.absurd(Yes(M.inside(0n, 0n, 0n)), A.false_true(z))
    case 0n 1n++s:
      Pl.and_i(Nat.is_le(0n, s), Nat.is_lt(s, 1n+s), A.zero_le(s), A.lt_succ(s))
    case 1n++a +s:
      Pl.and_i(Nat.is_le(1n+a, Nat.add(a, s)), Nat.is_lt(Nat.add(a, s), 1n+Nat.add(a, s)),
        A.succ_le_of_lt(a, Nat.add(a, s), Pl.add_pos(a, s, z)), A.lt_succ(Nat.add(a, s)))

def before_in(+p: Nat, +q: Nat, +r: Nat, z: Yes(Nat.is_lt(0n, r)), y: Yes(Nat.is_eq(Nat.add(q, r), p))) ->
    Yes(M.inside(A.pred(p), q, r)):
  %same_nat(Nat.add(q, r), p, y) : {M.inside(A.pred(_), q, r) == True{} : Bool}
  before_at(q, r, z)

# What a tile of size 1 at x, y touches covers one of the four cells around it.
def around(+px: Nat, +py: Nat, +qb: B.Block, +qx: Nat, +qy: Nat,
    y: Or4(level(py, 1n, qy, B.size(qb)) && Nat.is_eq(qx, Nat.add(px, 1n)), level(px, 1n, qx, B.size(qb)) && Nat.is_eq(qy, Nat.add(py, 1n)),
      level(py, 1n, qy, B.size(qb)) && Nat.is_eq(Nat.add(qx, B.size(qb)), px),
      level(px, 1n, qx, B.size(qb)) && Nat.is_eq(Nat.add(qy, B.size(qb)), py))) ->
    Or4(M.inside(1n+px, qx, B.size(qb)) && M.inside(py, qy, B.size(qb)), M.inside(px, qx, B.size(qb)) && M.inside(1n+py, qy, B.size(qb)),
      M.inside(A.pred(px), qx, B.size(qb)) && M.inside(py, qy, B.size(qb)), M.inside(px, qx, B.size(qb)) && M.inside(A.pred(py), qy, B.size(qb))):
  match y:
    case Inl{Inl{+z}}:
      Inl{Inl{Pl.and_i(M.inside(1n+px, qx, B.size(qb)), M.inside(py, qy, B.size(qb)),
        after_in(px, qx, B.size(qb), size_pos(qb), Pl.and_r(level(py, 1n, qy, B.size(qb)), Nat.is_eq(qx, Nat.add(px, 1n)), z)),
        level_in(py, qy, B.size(qb), Pl.and_l(level(py, 1n, qy, B.size(qb)), Nat.is_eq(qx, Nat.add(px, 1n)), z)))}}
    case Inl{Inr{+z}}:
      Inl{Inr{Pl.and_i(M.inside(px, qx, B.size(qb)), M.inside(1n+py, qy, B.size(qb)),
        level_in(px, qx, B.size(qb), Pl.and_l(level(px, 1n, qx, B.size(qb)), Nat.is_eq(qy, Nat.add(py, 1n)), z)),
        after_in(py, qy, B.size(qb), size_pos(qb), Pl.and_r(level(px, 1n, qx, B.size(qb)), Nat.is_eq(qy, Nat.add(py, 1n)), z)))}}
    case Inr{Inl{+z}}:
      Inr{Inl{Pl.and_i(M.inside(A.pred(px), qx, B.size(qb)), M.inside(py, qy, B.size(qb)),
        before_in(px, qx, B.size(qb), size_pos(qb), Pl.and_r(level(py, 1n, qy, B.size(qb)), Nat.is_eq(Nat.add(qx, B.size(qb)), px), z)),
        level_in(py, qy, B.size(qb), Pl.and_l(level(py, 1n, qy, B.size(qb)), Nat.is_eq(Nat.add(qx, B.size(qb)), px), z)))}}
    case Inr{Inr{+z}}:
      Inr{Inr{Pl.and_i(M.inside(px, qx, B.size(qb)), M.inside(A.pred(py), qy, B.size(qb)),
        level_in(px, qx, B.size(qb), Pl.and_l(level(px, 1n, qx, B.size(qb)), Nat.is_eq(Nat.add(qy, B.size(qb)), py), z)),
        before_in(py, qy, B.size(qb), size_pos(qb), Pl.and_r(level(px, 1n, qx, B.size(qb)), Nat.is_eq(Nat.add(qy, B.size(qb)), py), z)))}}

def le_sum(+a: Nat, +b: Nat, +c: Nat, y: Yes(Nat.is_le(c, a)) | Yes(Nat.is_le(c, b))) -> Yes(Nat.is_le(c, Nat.add(a, b))):
  match y:
    case Inl{z}:
      A.le_trans(c, a, Nat.add(a, b), z, A.le_add_r(a, b))
    case Inr{z}:
      A.le_trans(c, b, Nat.add(a, b), z, A.le_add_l(a, b))

def bit_i(b: Bool, y: Yes(b)) -> Yes(Nat.is_le(1n, bit(b))):
  match b:
    case True{}:
      {==}
    case False{}:
      y

def two(-a: Bool, -b: Bool, y: Yes(a) | Yes(b), f: Yes(a) -> Yes(Nat.is_le(1n, bit(a))), g: Yes(b) -> Yes(Nat.is_le(1n, bit(b)))) ->
    Yes(Nat.is_le(1n, bit(a))) | Yes(Nat.is_le(1n, bit(b))):
  match y:
    case Inl{z}:
      Inl{f(z)}
    case Inr{z}:
      Inr{g(z)}

def pair_sum(+a: Bool, +b: Bool, y: Yes(a) | Yes(b)) -> Yes(Nat.is_le(1n, Nat.add(bit(a), bit(b)))):
  le_sum(bit(a), bit(b), 1n, two(a, b, y, z => bit_i(a, z), z => bit_i(b, z)))

def four_sum(+a: Bool, +b: Bool, +c: Bool, +d: Bool, y: Or4(a, b, c, d)) ->
    Yes(Nat.is_le(1n, Nat.add(Nat.add(bit(a), bit(b)), Nat.add(bit(c), bit(d))))):
  match y:
    case Inl{z}:
      le_sum(Nat.add(bit(a), bit(b)), Nat.add(bit(c), bit(d)), 1n, Inl{pair_sum(a, b, z)})
    case Inr{z}:
      le_sum(Nat.add(bit(a), bit(b)), Nat.add(bit(c), bit(d)), 1n, Inr{pair_sum(c, d, z)})

# A true test counts one.
def bit_le(b: Bool, +n: Nat, f: Yes(b) -> Yes(Nat.is_le(1n, n))) -> Yes(Nat.is_le(bit(b), n)):
  match b:
    case True{}:
      f({==})
    case False{}:
      A.zero_le(n)

# How many tiles p touches.
def sides(ts: +List<B.Tile>, +p: B.Tile) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(bit(side(p, t)), sides(r, p))

def rim_of(+t: B.Tile, +x: Nat, +y: Nat) -> Nat:
  Nat.add(Nat.add(bit(B.covers(t, 1n+x, y)), bit(B.covers(t, x, 1n+y))),
    Nat.add(bit(B.covers(t, A.pred(x), y)), bit(B.covers(t, x, A.pred(y)))))

def rim(+ts: +List<B.Tile>, +x: Nat, +y: Nat) -> Nat:
  Nat.add(Nat.add(cover(ts, 1n+x, y), cover(ts, x, 1n+y)),
    Nat.add(cover(ts, A.pred(x), y), cover(ts, x, A.pred(y))))

def eight(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +f: Nat, +g: Nat, +h: Nat) ->
    {Nat.add(Nat.add(Nat.add(a, b), Nat.add(c, d)), Nat.add(Nat.add(e, f), Nat.add(g, h))) ==
      Nat.add(Nat.add(Nat.add(a, e), Nat.add(b, f)), Nat.add(Nat.add(c, g), Nat.add(d, h))) : Nat}:
  %Pl.swap4(a, b, e, f) : {Nat.add(Nat.add(Nat.add(a, b), Nat.add(c, d)), Nat.add(Nat.add(e, f), Nat.add(g, h))) ==
    Nat.add(_, Nat.add(Nat.add(c, g), Nat.add(d, h))) : Nat}
  %Pl.swap4(c, d, g, h) : {Nat.add(Nat.add(Nat.add(a, b), Nat.add(c, d)), Nat.add(Nat.add(e, f), Nat.add(g, h))) ==
    Nat.add(Nat.add(Nat.add(a, b), Nat.add(e, f)), _) : Nat}
  Pl.swap4(Nat.add(a, b), Nat.add(c, d), Nat.add(e, f), Nat.add(g, h))

def node_tile(+x: Nat, +y: Nat, r: Game.Rot, i: Maybe<&2, M.Item>, o: Maybe<&2, Game.Link>, ls: +List<Game.Link>) -> B.Tile:
  B.Tile{B.Node{}, x, y, r, i, o, ls}

def side_rim(q: B.Tile, +x: Nat, +y: Nat, -r: Game.Rot, -i: Maybe<&2, M.Item>, -o: Maybe<&2, Game.Link>, -ls: +List<Game.Link>,
    z: Yes(side(node_tile(x, y, r, i, o, ls), q))) -> Yes(Nat.is_le(1n, rim_of(q, x, y))):
  match q:
    case B.Tile{+qb, +qx, +qy, qr, qi, qt, ql}:
      four_sum(M.inside(1n+x, qx, B.size(qb)) && M.inside(y, qy, B.size(qb)), M.inside(x, qx, B.size(qb)) && M.inside(1n+y, qy, B.size(qb)),
        M.inside(A.pred(x), qx, B.size(qb)) && M.inside(y, qy, B.size(qb)), M.inside(x, qx, B.size(qb)) && M.inside(A.pred(y), qy, B.size(qb)),
        around(x, y, qb, qx, qy, toward_e(level(y, 1n, qy, B.size(qb)) && Nat.is_eq(qx, Nat.add(x, 1n)),
          level(x, 1n, qx, B.size(qb)) && Nat.is_eq(qy, Nat.add(y, 1n)),
          level(y, 1n, qy, B.size(qb)) && Nat.is_eq(Nat.add(qx, B.size(qb)), x),
          level(x, 1n, qx, B.size(qb)) && Nat.is_eq(Nat.add(qy, B.size(qb)), y), z)))

def sides_rim(ts: +List<B.Tile>, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +o: Maybe<&2, Game.Link>, +ls: +List<Game.Link>) ->
    Yes(Nat.is_le(sides(ts, node_tile(x, y, r, i, o, ls)), rim(ts, x, y))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +us}:
      %eight(bit(B.covers(t, 1n+x, y)), bit(B.covers(t, x, 1n+y)), bit(B.covers(t, A.pred(x), y)), bit(B.covers(t, x, A.pred(y))),
        cover(us, 1n+x, y), cover(us, x, 1n+y), cover(us, A.pred(x), y), cover(us, x, A.pred(y))) :
        {Nat.is_le(sides(t <> us, node_tile(x, y, r, i, o, ls)), _) == True{} : Bool}
      A.add_le_add(bit(side(node_tile(x, y, r, i, o, ls), t)), rim_of(t, x, y), sides(us, node_tile(x, y, r, i, o, ls)), rim(us, x, y),
        bit_le(side(node_tile(x, y, r, i, o, ls), t), rim_of(t, x, y), z => side_rim(t, x, y, r, i, o, ls, z)),
        sides_rim(us, x, y, r, i, o, ls))

def rim_four(+ts: +List<B.Tile>, +x: Nat, +y: Nat, +e: Yes(B.apart(ts))) -> Yes(Nat.is_le(rim(ts, x, y), 4n)):
  A.add_le_add(Nat.add(cover(ts, 1n+x, y), cover(ts, x, 1n+y)), 2n, Nat.add(cover(ts, A.pred(x), y), cover(ts, x, A.pred(y))), 2n,
    A.add_le_add(cover(ts, 1n+x, y), 1n, cover(ts, x, 1n+y), 1n, cover_one(ts, 1n+x, y, e), cover_one(ts, x, 1n+y, e)),
    A.add_le_add(cover(ts, A.pred(x), y), 1n, cover(ts, x, A.pred(y)), 1n, cover_one(ts, A.pred(x), y, e), cover_one(ts, x, A.pred(y), e)))

# A node touches at most four blocks.
def sides_four(+ts: +List<B.Tile>, +e: Yes(B.apart(ts)), p: B.Tile, n: Yes(nd(p))) -> Yes(Nat.is_le(sides(ts, p), 4n)):
  match p:
    case B.Tile{b, +x, +y, +r, +i, +o, +ls}:
      match b:
        case B.Node{}:
          A.le_trans(sides(ts, node_tile(x, y, r, i, o, ls)), rim(ts, x, y), 4n, sides_rim(ts, x, y, r, i, o, ls), rim_four(ts, x, y, e))
        case B.Smelter{}:
          Empty.absurd(Yes(Nat.is_le(sides(ts, B.Tile{B.Smelter{}, x, y, r, i, o, ls}), 4n)), A.false_true(n))
        case B.Conveyor{}:
          Empty.absurd(Yes(Nat.is_le(sides(ts, B.Tile{B.Conveyor{}, x, y, r, i, o, ls}), 4n)), A.false_true(n))
        case B.Titanium{}:
          Empty.absurd(Yes(Nat.is_le(sides(ts, B.Tile{B.Titanium{}, x, y, r, i, o, ls}), 4n)), A.false_true(n))
        case B.Armored{}:
          Empty.absurd(Yes(Nat.is_le(sides(ts, B.Tile{B.Armored{}, x, y, r, i, o, ls}), 4n)), A.false_true(n))
        case B.Plastanium{}:
          Empty.absurd(Yes(Nat.is_le(sides(ts, B.Tile{B.Plastanium{}, x, y, r, i, o, ls}), 4n)), A.false_true(n))
        case B.Junction{}:
          Empty.absurd(Yes(Nat.is_le(sides(ts, B.Tile{B.Junction{}, x, y, r, i, o, ls}), 4n)), A.false_true(n))
        case B.Bridge{}:
          Empty.absurd(Yes(Nat.is_le(sides(ts, B.Tile{B.Bridge{}, x, y, r, i, o, ls}), 4n)), A.false_true(n))
        case B.Phase{}:
          Empty.absurd(Yes(Nat.is_le(sides(ts, B.Tile{B.Phase{}, x, y, r, i, o, ls}), 4n)), A.false_true(n))
        case B.Sorter{}:
          Empty.absurd(Yes(Nat.is_le(sides(ts, B.Tile{B.Sorter{}, x, y, r, i, o, ls}), 4n)), A.false_true(n))
        case B.Inverted{}:
          Empty.absurd(Yes(Nat.is_le(sides(ts, B.Tile{B.Inverted{}, x, y, r, i, o, ls}), 4n)), A.false_true(n))
        case B.Router{}:
          Empty.absurd(Yes(Nat.is_le(sides(ts, B.Tile{B.Router{}, x, y, r, i, o, ls}), 4n)), A.false_true(n))
        case B.Distributor{}:
          Empty.absurd(Yes(Nat.is_le(sides(ts, B.Tile{B.Distributor{}, x, y, r, i, o, ls}), 4n)), A.false_true(n))
        case B.Overflow{}:
          Empty.absurd(Yes(Nat.is_le(sides(ts, B.Tile{B.Overflow{}, x, y, r, i, o, ls}), 4n)), A.false_true(n))
        case B.Underflow{}:
          Empty.absurd(Yes(Nat.is_le(sides(ts, B.Tile{B.Underflow{}, x, y, r, i, o, ls}), 4n)), A.false_true(n))
        case B.Unloader{}:
          Empty.absurd(Yes(Nat.is_le(sides(ts, B.Tile{B.Unloader{}, x, y, r, i, o, ls}), 4n)), A.false_true(n))
        case B.Driver{}:
          Empty.absurd(Yes(Nat.is_le(sides(ts, B.Tile{B.Driver{}, x, y, r, i, o, ls}), 4n)), A.false_true(n))
        case B.Void{}:
          Empty.absurd(Yes(Nat.is_le(sides(ts, B.Tile{B.Void{}, x, y, r, i, o, ls}), 4n)), A.false_true(n))

# How many of the places from k on are in a row.
def linked(ts: +List<B.Tile>, +k: Nat, +xs: +List<Nat>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(bit(B.has_nat(xs, k)), linked(r, 1n+k, xs))

def hits(ts: +List<B.Tile>, +k: Nat, +x: Nat) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(bit(Nat.is_eq(x, k)), hits(r, 1n+k, x))

def lt_not_eq(a: Nat, b: Nat, y: Yes(Nat.is_lt(a, b))) -> {Nat.is_eq(a, b) == False{} : Bool}:
  match a b:
    case 0n 0n:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(y))
    case 0n 1n+q:
      {==}
    case 1n+p 0n:
      {==}
    case 1n+p 1n+q:
      lt_not_eq(p, q, y)

def hits_late(ts: +List<B.Tile>, +k: Nat, +x: Nat, +y: Yes(Nat.is_lt(x, k))) -> {hits(ts, k, x) == 0n : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{t, r}:
      %Equal.sym(Bool, Nat.is_eq(x, k), False{}, lt_not_eq(x, k, y)) : {Nat.add(bit(_), hits(r, 1n+k, x)) == 0n : Nat}
      hits_late(r, 1n+k, x, A.lt_trans(x, k, 1n+k, y, A.lt_succ(k)))

def hits_one(ts: +List<B.Tile>, +k: Nat, +x: Nat) -> Yes(Nat.is_le(hits(ts, k, x), 1n)):
  match ts:
    case Nil{}:
      {==}
    case Con{t, +r}:
      Pl.cover_step(Nat.is_eq(x, k), hits(r, 1n+k, x), y => hits_late(r, 1n+k, x,
        (%Equal.sym(Nat, x, k, same_nat(x, k, y)) : {Nat.is_lt(_, 1n+k) == True{} : Bool}
         A.lt_succ(k))), hits_one(r, 1n+k, x))

def bit_or(a: Bool, +b: Bool) -> Yes(Nat.is_le(bit(Bool.or(a, b)), Nat.add(bit(a), bit(b)))):
  match a:
    case False{}:
      A.le_refl(bit(b))
    case True{}:
      A.zero_le(bit(b))

def linked_nil(ts: +List<B.Tile>, +k: Nat) -> Yes(Nat.is_le(linked(ts, k, Nil{}), 0n)):
  match ts:
    case Nil{}:
      {==}
    case Con{t, r}:
      linked_nil(r, 1n+k)

def linked_cons(ts: +List<B.Tile>, +k: Nat, +x: Nat, +xs: +List<Nat>) ->
    Yes(Nat.is_le(linked(ts, k, x <> xs), Nat.add(hits(ts, k, x), linked(ts, k, xs)))):
  match ts:
    case Nil{}:
      {==}
    case Con{t, +r}:
      %Pl.swap4(bit(Nat.is_eq(x, k)), bit(B.has_nat(xs, k)), hits(r, 1n+k, x), linked(r, 1n+k, xs)) :
        {Nat.is_le(linked(t <> r, k, x <> xs), _) == True{} : Bool}
      A.add_le_add(bit(Bool.or(Nat.is_eq(x, k), B.has_nat(xs, k))), Nat.add(bit(Nat.is_eq(x, k)), bit(B.has_nat(xs, k))),
        linked(r, 1n+k, x <> xs), Nat.add(hits(r, 1n+k, x), linked(r, 1n+k, xs)),
        bit_or(Nat.is_eq(x, k), B.has_nat(xs, k)), linked_cons(r, 1n+k, x, xs))

# A row of n links names at most n places.
def linked_len(xs: +List<Nat>, +ts: +List<B.Tile>, +k: Nat) -> Yes(Nat.is_le(linked(ts, k, xs), B.rlen(xs))):
  match xs:
    case Nil{}:
      linked_nil(ts, k)
    case Con{+x, +r}:
      A.le_trans(linked(ts, k, x <> r), Nat.add(hits(ts, k, x), linked(ts, k, r)), 1n+B.rlen(r), linked_cons(ts, k, x, r),
        A.add_le_add(hits(ts, k, x), 1n, linked(ts, k, r), B.rlen(r), hits_one(ts, k, x), linked_len(r, ts, k)))

# ---- Who powers whom ----

# Node j reaches tile i: by a link or by touching it.
def reaches(+rs: +List<B.Row>, +j: Nat, +pj: B.Tile, +i: Nat, +pi: B.Tile) -> Bool:
  Bool.or(has(rs, j, i), side(pj, pi))

# The nodes that reach the smelter pi at place i.
def feed(ts: +List<B.Tile>, +k: Nat, +rs: +List<B.Row>, +i: Nat, +pi: B.Tile) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{+t, r}:
      Nat.add(bit(Bool.and(nd(t), Bool.and(sm(pi), reaches(rs, k, t, i, pi)))), feed(r, 1n+k, rs, i, pi))

# The smelters that node j reaches, and everything else it reaches.
def takes(ts: +List<B.Tile>, +k: Nat, +rs: +List<B.Row>, +j: Nat, +pj: B.Tile) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{+t, r}:
      Nat.add(bit(Bool.and(sm(t), reaches(rs, j, pj, k, t))), takes(r, 1n+k, rs, j, pj))

def other(ts: +List<B.Tile>, +k: Nat, +rs: +List<B.Row>, +j: Nat, +pj: B.Tile) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{+t, r}:
      Nat.add(bit(Bool.and(Bool.not(sm(t)), reaches(rs, j, pj, k, t))), other(r, 1n+k, rs, j, pj))

def feeds(ts: +List<B.Tile>, +k: Nat, +all: +List<B.Tile>, +rs: +List<B.Row>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{+t, r}:
      Nat.add(feed(all, 0n, rs, k, t), feeds(r, 1n+k, all, rs))

def gives(js: +List<B.Tile>, +j: Nat, +ts: +List<B.Tile>, +k: Nat, +rs: +List<B.Row>) -> Nat:
  match js:
    case Nil{}:
      0n
    case Con{+p, r}:
      Nat.add(F.gate(nd(p), takes(ts, k, rs, j, p)), gives(r, 1n+j, ts, k, rs))

# The slots of a node that no smelter has: free ones, and those of other blocks.
def idle(+all: +List<B.Tile>, +rs: +List<B.Row>, +j: Nat, +pj: B.Tile) -> Nat:
  Nat.add(Nat.sub(10n, B.rlen(B.row_at(rs, j))), other(all, 0n, rs, j, pj))

def spare(js: +List<B.Tile>, +j: Nat, +all: +List<B.Tile>, +rs: +List<B.Row>) -> Nat:
  match js:
    case Nil{}:
      0n
    case Con{+p, r}:
      Nat.add(F.gate(nd(p), idle(all, rs, j, p)), spare(r, 1n+j, all, rs))

def nodes(ts: +List<B.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(bit(nd(t)), nodes(r))

def gives_nil(js: +List<B.Tile>, +j: Nat, +k: Nat, +rs: +List<B.Row>) -> {gives(js, j, Nil{}, k, rs) == 0n : Nat}:
  match js:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      %Equal.sym(Nat, F.gate(nd(p), 0n), 0n, F.gate_zero(nd(p))) : {Nat.add(_, gives(r, 1n+j, Nil{}, k, rs)) == 0n : Nat}
      gives_nil(r, 1n+j, k, rs)

def split_gate(n: Bool, -s: Bool, -x: Nat) ->
    {F.gate(n, Nat.add(bit(s), x)) == Nat.add(bit(Bool.and(n, s)), F.gate(n, x)) : Nat}:
  match n:
    case False{}:
      {==}
    case True{}:
      {==}

def gives_cons(js: +List<B.Tile>, +j: Nat, +t: B.Tile, +ts: +List<B.Tile>, +k: Nat, +rs: +List<B.Row>) ->
    {gives(js, j, t <> ts, k, rs) == Nat.add(feed(js, j, rs, k, t), gives(js, j, ts, 1n+k, rs)) : Nat}:
  match js:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      +one = {bit(Bool.and(nd(p), Bool.and(sm(t), reaches(rs, j, p, k, t)))) : Nat}
      %Equal.sym(Nat, gives(r, 1n+j, t <> ts, k, rs), Nat.add(feed(r, 1n+j, rs, k, t), gives(r, 1n+j, ts, 1n+k, rs)),
        gives_cons(r, 1n+j, t, ts, k, rs)) :
        {Nat.add(F.gate(nd(p), takes(t <> ts, k, rs, j, p)), _) ==
          Nat.add(Nat.add(one, feed(r, 1n+j, rs, k, t)), Nat.add(F.gate(nd(p), takes(ts, 1n+k, rs, j, p)), gives(r, 1n+j, ts, 1n+k, rs))) : Nat}
      %Equal.sym(Nat, F.gate(nd(p), takes(t <> ts, k, rs, j, p)), Nat.add(one, F.gate(nd(p), takes(ts, 1n+k, rs, j, p))),
        split_gate(nd(p), Bool.and(sm(t), reaches(rs, j, p, k, t)), takes(ts, 1n+k, rs, j, p))) :
        {Nat.add(_, Nat.add(feed(r, 1n+j, rs, k, t), gives(r, 1n+j, ts, 1n+k, rs))) ==
          Nat.add(Nat.add(one, feed(r, 1n+j, rs, k, t)), Nat.add(F.gate(nd(p), takes(ts, 1n+k, rs, j, p)), gives(r, 1n+j, ts, 1n+k, rs))) : Nat}
      Pl.swap4(one, F.gate(nd(p), takes(ts, 1n+k, rs, j, p)), feed(r, 1n+j, rs, k, t), gives(r, 1n+j, ts, 1n+k, rs))

# Counted by smelter or by node, the reaches are as many.
def swap(ts: +List<B.Tile>, +k: Nat, +all: +List<B.Tile>, +rs: +List<B.Row>) ->
    {feeds(ts, k, all, rs) == gives(all, 0n, ts, k, rs) : Nat}:
  match ts:
    case Nil{}:
      Equal.sym(Nat, gives(all, 0n, Nil{}, k, rs), 0n, gives_nil(all, 0n, k, rs))
    case Con{+t, +r}:
      %Equal.sym(Nat, feeds(r, 1n+k, all, rs), gives(all, 0n, r, 1n+k, rs), swap(r, 1n+k, all, rs)) :
        {Nat.add(feed(all, 0n, rs, k, t), _) == gives(all, 0n, t <> r, k, rs) : Nat}
      Equal.sym(Nat, gives(all, 0n, t <> r, k, rs), Nat.add(feed(all, 0n, rs, k, t), gives(all, 0n, r, 1n+k, rs)),
        gives_cons(all, 0n, t, r, k, rs))

def split_one(s: Bool, x: Bool, y: Bool) ->
    Yes(Nat.is_le(Nat.add(bit(Bool.and(s, Bool.or(x, y))), bit(Bool.and(Bool.not(s), Bool.or(x, y)))), Nat.add(bit(x), bit(y)))):
  match s x y:
    case False{} False{} False{}:
      {==}
    case False{} False{} True{}:
      {==}
    case False{} True{} False{}:
      {==}
    case False{} True{} True{}:
      {==}
    case True{} False{} False{}:
      {==}
    case True{} False{} True{}:
      {==}
    case True{} True{} False{}:
      {==}
    case True{} True{} True{}:
      {==}

def reach_le(ts: +List<B.Tile>, +k: Nat, +rs: +List<B.Row>, +j: Nat, +pj: B.Tile) ->
    Yes(Nat.is_le(Nat.add(takes(ts, k, rs, j, pj), other(ts, k, rs, j, pj)), Nat.add(linked(ts, k, B.row_at(rs, j)), sides(ts, pj)))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +x = {bit(Bool.and(sm(t), reaches(rs, j, pj, k, t))) : Nat}
      +y = {bit(Bool.and(Bool.not(sm(t)), reaches(rs, j, pj, k, t))) : Nat}
      %Pl.swap4(x, y, takes(r, 1n+k, rs, j, pj), other(r, 1n+k, rs, j, pj)) :
        {Nat.is_le(_, Nat.add(linked(t <> r, k, B.row_at(rs, j)), sides(t <> r, pj))) == True{} : Bool}
      %Pl.swap4(bit(has(rs, j, k)), bit(side(pj, t)), linked(r, 1n+k, B.row_at(rs, j)), sides(r, pj)) :
        {Nat.is_le(Nat.add(Nat.add(x, y), Nat.add(takes(r, 1n+k, rs, j, pj), other(r, 1n+k, rs, j, pj))), _) == True{} : Bool}
      A.add_le_add(Nat.add(x, y), Nat.add(bit(has(rs, j, k)), bit(side(pj, t))),
        Nat.add(takes(r, 1n+k, rs, j, pj), other(r, 1n+k, rs, j, pj)), Nat.add(linked(r, 1n+k, B.row_at(rs, j)), sides(r, pj)),
        split_one(sm(t), has(rs, j, k), side(pj, t)), reach_le(r, 1n+k, rs, j, pj))

# A node has 14 slots: ten links and four sides.
def slots(+all: +List<B.Tile>, +rs: +List<B.Row>, +j: Nat, +p: B.Tile, +e: Yes(B.apart(all)), +n: Yes(nd(p)),
    +c: Yes(Nat.is_le(B.rlen(B.row_at(rs, j)), 10n))) ->
    Yes(Nat.is_le(Nat.add(takes(all, 0n, rs, j, p), idle(all, rs, j, p)), 14n)):
  +l = {B.rlen(B.row_at(rs, j)) : Nat}
  +f = {Nat.sub(10n, l) : Nat}
  %A.add_left_comm(f, takes(all, 0n, rs, j, p), other(all, 0n, rs, j, p)) : {Nat.is_le(_, 14n) == True{} : Bool}
  A.le_trans(Nat.add(f, Nat.add(takes(all, 0n, rs, j, p), other(all, 0n, rs, j, p))), Nat.add(f, Nat.add(l, 4n)), 14n,
    A.add_le_add_l(f, Nat.add(takes(all, 0n, rs, j, p), other(all, 0n, rs, j, p)), Nat.add(l, 4n),
      A.le_trans(Nat.add(takes(all, 0n, rs, j, p), other(all, 0n, rs, j, p)), Nat.add(linked(all, 0n, B.row_at(rs, j)), sides(all, p)),
        Nat.add(l, 4n), reach_le(all, 0n, rs, j, p),
        A.add_le_add(linked(all, 0n, B.row_at(rs, j)), l, sides(all, p), 4n, linked_len(B.row_at(rs, j), all, 0n), sides_four(all, e, p, n)))),
    A.le_of_eq(Nat.add(f, Nat.add(l, 4n)), 14n, Equal.trans(Nat, Nat.add(f, Nat.add(l, 4n)), Nat.add(Nat.add(f, l), 4n), 14n,
      Equal.sym(Nat, Nat.add(Nat.add(f, l), 4n), Nat.add(f, Nat.add(l, 4n)), A.add_assoc(f, l, 4n)),
      Equal.cong(Nat, Nat, x => Nat.add(x, 4n), Nat.add(f, l), 10n,
        Equal.trans(Nat, Nat.add(f, l), Nat.add(l, f), 10n, A.add_comm(f, l), A.add_sub_of_le(l, 10n, c))))))

def gate_slots(n: Bool, -x: Nat, -y: Nat, f: Yes(n) -> Yes(Nat.is_le(Nat.add(x, y), 14n))) ->
    Yes(Nat.is_le(Nat.add(F.gate(n, x), F.gate(n, y)), Nat.mul(bit(n), 14n))):
  match n:
    case False{}:
      {==}
    case True{}:
      f({==})

def cap_here(+all: +List<B.Tile>, +j: Nat, +p: B.Tile, e: {at(all, j) == Some{p} : Maybe<&2, B.Tile>}, n: Yes(nd(p))) ->
    Yes(Nat.is_le(B.rlen(B.row_at(wires(all), j)), 10n)):
  imp_e(nd_at(all, j), Nat.is_le(B.rlen(B.row_at(wires(all), j)), 10n), inv_cap(all, wires(all), 0n, j, wired(all, 0n, j)),
    fro(nd_at(all, j), nd(p), Equal.cong(Maybe<&2, B.Tile>, Bool, m => nd_of(m), at(all, j), Some{p}, e), n))

def all_slots(js: +List<B.Tile>, +j: Nat, +all: +List<B.Tile>, +a: Yes(B.apart(all)), +e: {from(all, j) == js : +List<B.Tile>}) ->
    Yes(Nat.is_le(Nat.add(gives(js, j, all, 0n, wires(all)), spare(js, j, all, wires(all))), Nat.mul(nodes(js), 14n))):
  match js:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      +rs = {wires(all) : +List<B.Row>}
      %Pl.swap4(F.gate(nd(p), takes(all, 0n, rs, j, p)), F.gate(nd(p), idle(all, rs, j, p)), gives(r, 1n+j, all, 0n, rs),
        spare(r, 1n+j, all, rs)) : {Nat.is_le(_, Nat.mul(nodes(p <> r), 14n)) == True{} : Bool}
      %Equal.sym(Nat, Nat.mul(Nat.add(bit(nd(p)), nodes(r)), 14n), Nat.add(Nat.mul(bit(nd(p)), 14n), Nat.mul(nodes(r), 14n)),
        A.add_mul(bit(nd(p)), nodes(r), 14n)) :
        {Nat.is_le(Nat.add(Nat.add(F.gate(nd(p), takes(all, 0n, rs, j, p)), F.gate(nd(p), idle(all, rs, j, p))),
          Nat.add(gives(r, 1n+j, all, 0n, rs), spare(r, 1n+j, all, rs))), _) == True{} : Bool}
      A.add_le_add(Nat.add(F.gate(nd(p), takes(all, 0n, rs, j, p)), F.gate(nd(p), idle(all, rs, j, p))), Nat.mul(bit(nd(p)), 14n),
        Nat.add(gives(r, 1n+j, all, 0n, rs), spare(r, 1n+j, all, rs)), Nat.mul(nodes(r), 14n),
        gate_slots(nd(p), takes(all, 0n, rs, j, p), idle(all, rs, j, p), +n =>
          slots(all, rs, j, p, a, n, cap_here(all, j, p, here(all, j, p, r, e), n))),
        all_slots(r, 1n+j, all, a, next(all, j, p, r, e)))

def heavy(+t: B.Tile) -> Bool:
  Bool.or(sm(t), nd(t))

# Where power is on, a smelter has a node that reaches it.
def lit(ts: +List<B.Tile>, on: +List<Bool>, +k: Nat, +all: +List<B.Tile>, +rs: +List<B.Row>) -> Bool:
  match ts on:
    case Con{+t, r} Con{o, os}:
      Bool.and(imp(Bool.and(o, sm(t)), Nat.is_le(1n, feed(all, 0n, rs, k, t))), lit(r, os, 1n+k, all, rs))
    case _ _:
      True{}

# Power is on at no smelter and no node.
def quiet(ts: +List<B.Tile>, on: +List<Bool>) -> Bool:
  match ts on:
    case Con{+t, r} Con{o, os}:
      Bool.and(Bool.not(Bool.and(o, heavy(t))), quiet(r, os))
    case _ _:
      True{}

def sm_at_i(+all: +List<B.Tile>, +k: Nat, +t: B.Tile, e: {at(all, k) == Some{t} : Maybe<&2, B.Tile>}, y: Yes(sm(t))) -> Yes(sm_at(all, k)):
  fro(sm_at(all, k), sm(t), Equal.cong(Maybe<&2, B.Tile>, Bool, m => sm_of(m), at(all, k), Some{t}, e), y)

def nd_at_i(+all: +List<B.Tile>, +k: Nat, +t: B.Tile, e: {at(all, k) == Some{t} : Maybe<&2, B.Tile>}, y: Yes(nd(t))) -> Yes(nd_at(all, k)):
  fro(nd_at(all, k), nd(t), Equal.cong(Maybe<&2, B.Tile>, Bool, m => nd_of(m), at(all, k), Some{t}, e), y)

def nd_at_e(+all: +List<B.Tile>, +k: Nat, +t: B.Tile, e: {at(all, k) == Some{t} : Maybe<&2, B.Tile>}, y: Yes(nd_at(all, k))) -> Yes(nd(t)):
  to(nd_at(all, k), nd(t), Equal.cong(Maybe<&2, B.Tile>, Bool, m => nd_of(m), at(all, k), Some{t}, e), y)

# A link of a smelter, from the other end.
def link_end(+all: +List<B.Tile>, +i: Nat, +j: Nat, s: Yes(sm_at(all, i)), y: Yes(has(wires(all), i, j))) ->
    Yes(Bool.and(nd_at(all, j), has(wires(all), j, i))):
  imp_e(Bool.and(sm_at(all, i), has(wires(all), i, j)), Bool.and(nd_at(all, j), has(wires(all), j, i)),
    inv_good(all, wires(all), i, j, wired(all, i, j)), Pl.and_i(sm_at(all, i), has(wires(all), i, j), s, y))

def near_side(+p: B.Tile, +q: B.Tile, y: Yes(B.near_power(p, q))) -> Yes(side(p, q)):
  Pl.and_l(side(p, q), B.has_power(B.block_of(p)) && (B.has_power(B.block_of(q)) && (nd(p) || nd(q))), y)

def near_node(+p: B.Tile, +q: B.Tile, y: Yes(B.near_power(p, q))) -> Yes(nd(p) || nd(q)):
  Pl.and_r(B.has_power(B.block_of(q)), nd(p) || nd(q),
    Pl.and_r(B.has_power(B.block_of(p)), B.has_power(B.block_of(q)) && (nd(p) || nd(q)),
      Pl.and_r(side(p, q), B.has_power(B.block_of(p)) && (B.has_power(B.block_of(q)) && (nd(p) || nd(q))), y)))

def near_other(+p: B.Tile, +q: B.Tile, +s: Yes(sm(p)), d: Yes(nd(p)) | Yes(nd(q))) -> Yes(nd(q)):
  match d:
    case Inl{n}:
      Empty.absurd(Yes(nd(q)), sm_not_nd(B.block_of(p), s, n))
    case Inr{n}:
      n

# What feeds the smelter pi at place i is a node that reaches it.
def source(+all: +List<B.Tile>, +i: Nat, +pi: B.Tile, +j: Nat, +pj: B.Tile, +si: Yes(sm_at(all, i)), +s: Yes(sm(pi)),
    +e: {at(all, j) == Some{pj} : Maybe<&2, B.Tile>}, d: Yes(has(wires(all), i, j)) | Yes(B.near_power(pi, pj))) ->
    Yes(Bool.and(nd(pj), Bool.and(sm(pi), reaches(wires(all), j, pj, i, pi)))):
  match d:
    case Inl{y}:
      +g = {link_end(all, i, j, si, y) : Yes(Bool.and(nd_at(all, j), has(wires(all), j, i)))}
      Pl.and_i(nd(pj), Bool.and(sm(pi), reaches(wires(all), j, pj, i, pi)),
        nd_at_e(all, j, pj, e, Pl.and_l(nd_at(all, j), has(wires(all), j, i), g)),
        Pl.and_i(sm(pi), reaches(wires(all), j, pj, i, pi), s,
          or_l(has(wires(all), j, i), side(pj, pi), Pl.and_r(nd_at(all, j), has(wires(all), j, i), g))))
    case Inr{+y}:
      Pl.and_i(nd(pj), Bool.and(sm(pi), reaches(wires(all), j, pj, i, pi)),
        near_other(pi, pj, s, or_e(nd(pi), nd(pj), near_node(pi, pj, y))),
        Pl.and_i(sm(pi), reaches(wires(all), j, pj, i, pi), s,
          or_r(has(wires(all), j, i), side(pj, pi), side_flip(pi, pj, near_side(pi, pj, y)))))

# If the round turns a smelter on, a node reaches it.
def fed_step(-a: Bool, +b: Bool, +n: Nat, y: Yes(a) | Yes(Nat.is_le(1n, n)), f: Yes(a) -> Yes(b)) -> Yes(Nat.is_le(1n, Nat.add(bit(b), n))):
  match y:
    case Inl{z}:
      le_sum(bit(b), n, 1n, Inl{bit_i(b, f(z))})
    case Inr{z}:
      le_sum(bit(b), n, 1n, Inr{z})

def or_right(a: Bool, -b: Bool, -c: Bool, y: Yes(Bool.or(a, b)), f: Yes(b) -> Yes(c)) -> Yes(a) | Yes(c):
  match a:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{f(y)}

def fed(ts: +List<B.Tile>, on: +List<Bool>, +j: Nat, +all: +List<B.Tile>, +i: Nat, +pi: B.Tile, +si: Yes(sm_at(all, i)),
    +s: Yes(sm(pi)), +e: {from(all, j) == ts : +List<B.Tile>}, y: Yes(B.any_on(ts, on, j, pi, B.row_at(wires(all), i)))) ->
    Yes(Nat.is_le(1n, feed(ts, j, wires(all), i, pi))):
  match ts on:
    case Nil{} _:
      Empty.absurd(Yes(False{}), A.false_true(y))
    case Con{t, r} Nil{}:
      Empty.absurd(Yes(Nat.is_le(1n, feed(t <> r, j, wires(all), i, pi))), A.false_true(y))
    case Con{+t, +r} Con{+o, +os}:
      fed_step(Bool.and(o, Bool.or(has(wires(all), i, j), B.near_power(pi, t))),
        Bool.and(nd(t), Bool.and(sm(pi), reaches(wires(all), j, t, i, pi))), feed(r, 1n+j, wires(all), i, pi),
        or_right(Bool.and(o, Bool.or(has(wires(all), i, j), B.near_power(pi, t))), B.any_on(r, os, 1n+j, pi, B.row_at(wires(all), i)),
          Nat.is_le(1n, feed(r, 1n+j, wires(all), i, pi)), y, z => fed(r, os, 1n+j, all, i, pi, si, s, next(all, j, t, r, e), z)),
        z => source(all, i, pi, j, t, si, s, here(all, j, t, r, e),
          or_e(has(wires(all), i, j), B.near_power(pi, t), Pl.and_r(o, Bool.or(has(wires(all), i, j), B.near_power(pi, t)), z))))

def lit_one(+o: Bool, +n: Bool, +s: Bool, +f: Bool, y: Yes(imp(Bool.and(o, s), f)), g: Yes(n) -> Yes(s) -> Yes(f)) ->
    Yes(imp(Bool.and(Bool.or(o, n), s), f)):
  match o n s:
    case True{} True{} True{}:
      y
    case True{} False{} True{}:
      y
    case True{} True{} False{}:
      {==}
    case True{} False{} False{}:
      {==}
    case False{} True{} True{}:
      g({==}, {==})
    case False{} False{} True{}:
      {==}
    case False{} True{} False{}:
      {==}
    case False{} False{} False{}:
      {==}

def lit_round(ts: +List<B.Tile>, old: +List<Bool>, +k: Nat, +all: +List<B.Tile>, +on: +List<Bool>,
    +e: {from(all, k) == ts : +List<B.Tile>}, +h: Yes(lit(ts, old, k, all, wires(all)))) ->
    Yes(lit(ts, B.round(ts, old, k, all, on, wires(all)), k, all, wires(all))):
  match ts old:
    case Nil{} _:
      {==}
    case Con{t, r} Nil{}:
      {==}
    case Con{+t, +r} Con{+o, +os}:
      Pl.and_i(imp(Bool.and(Bool.or(o, B.any_on(all, on, 0n, t, B.row_at(wires(all), k))), sm(t)), Nat.is_le(1n, feed(all, 0n, wires(all), k, t))),
        lit(r, B.round(r, os, 1n+k, all, on, wires(all)), 1n+k, all, wires(all)),
        lit_one(o, B.any_on(all, on, 0n, t, B.row_at(wires(all), k)), sm(t), Nat.is_le(1n, feed(all, 0n, wires(all), k, t)),
          Pl.and_l(imp(Bool.and(o, sm(t)), Nat.is_le(1n, feed(all, 0n, wires(all), k, t))), lit(r, os, 1n+k, all, wires(all)), h),
          y => +s => fed(all, on, 0n, all, k, t, sm_at_i(all, k, t, here(all, k, t, r, e), s), s, {==}, y)),
        lit_round(r, os, 1n+k, all, on, next(all, k, t, r, e),
          Pl.and_r(imp(Bool.and(o, sm(t)), Nat.is_le(1n, feed(all, 0n, wires(all), k, t))), lit(r, os, 1n+k, all, wires(all)), h)))

def lit_spread(fuel: Nat, +all: +List<B.Tile>, +on: +List<Bool>, h: Yes(lit(all, on, 0n, all, wires(all)))) ->
    Yes(lit(all, B.spread(fuel, all, wires(all), on), 0n, all, wires(all))):
  match fuel:
    case 0n:
      h
    case 1n+f:
      lit_spread(f, all, B.round(all, on, 0n, all, on, wires(all)), lit_round(all, on, 0n, all, on, {==}, h))

# ---- Without a slot for the supply there is no power ----

def one_zero(+n: Nat, y: Yes(Nat.is_le(1n, n)), z: {n == 0n : Nat}) -> Empty:
  A.false_true(to(Nat.is_le(1n, n), False{}, Equal.cong(Nat, Bool, x => Nat.is_le(1n, x), n, 0n, z), y))

def zero_l(a: Nat, -b: Nat, z: {Nat.add(a, b) == 0n : Nat}) -> {a == 0n : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      Empty.absurd({1n+p == 0n : Nat}, A.succ_zero(Nat.add(p, b), z))

def zero_r(a: Nat, -b: Nat, z: {Nat.add(a, b) == 0n : Nat}) -> {b == 0n : Nat}:
  match a:
    case 0n:
      z
    case 1n+p:
      Empty.absurd({b == 0n : Nat}, A.succ_zero(Nat.add(p, b), z))

def not_and_r(a: Bool, -b: Bool, y: Yes(Bool.not(Bool.and(a, b))), x: Yes(a)) -> Yes(Bool.not(b)):
  match a:
    case True{}:
      y
    case False{}:
      Empty.absurd(Yes(Bool.not(b)), A.false_true(x))

def quiet_sm_or(o: Bool, x: Bool, -r: Bool, +t: B.Tile, h: Yes(Bool.not(Bool.and(o, heavy(t)))), y: Yes(Bool.or(Bool.and(o, x), r)),
    f: Yes(x) -> Yes(heavy(t)), g: Yes(r) -> Empty) -> Empty:
  match o x:
    case True{} True{}:
      Pl.not_yes(heavy(t), h, f({==}))
    case True{} False{}:
      g(y)
    case False{} True{}:
      g(y)
    case False{} False{}:
      g(y)

def quiet_nd_or(a: Bool, -r: Bool, y: Yes(Bool.or(a, r)), f: Yes(a) -> Empty, g: Yes(r) -> Empty) -> Empty:
  match a:
    case True{}:
      f({==})
    case False{}:
      g(y)

# A quiet neighbour feeds no smelter.
def quiet_sm(ts: +List<B.Tile>, on: +List<Bool>, +j: Nat, +all: +List<B.Tile>, +i: Nat, +pi: B.Tile, +si: Yes(sm_at(all, i)),
    +s: Yes(sm(pi)), +e: {from(all, j) == ts : +List<B.Tile>}, +h: Yes(quiet(ts, on)),
    y: Yes(B.any_on(ts, on, j, pi, B.row_at(wires(all), i)))) -> Empty:
  match ts on:
    case Nil{} _:
      A.false_true(y)
    case Con{t, r} Nil{}:
      A.false_true(y)
    case Con{+t, +r} Con{+o, +os}:
      quiet_sm_or(o, Bool.or(has(wires(all), i, j), B.near_power(pi, t)), B.any_on(r, os, 1n+j, pi, B.row_at(wires(all), i)), t,
        Pl.and_l(Bool.not(Bool.and(o, heavy(t))), quiet(r, os), h), y,
        z => or_r(sm(t), nd(t), Pl.and_l(nd(t), Bool.and(sm(pi), reaches(wires(all), j, t, i, pi)),
          source(all, i, pi, j, t, si, s, here(all, j, t, r, e), or_e(has(wires(all), i, j), B.near_power(pi, t), z)))),
        z => quiet_sm(r, os, 1n+j, all, i, pi, si, s, next(all, j, t, r, e), Pl.and_r(Bool.not(Bool.and(o, heavy(t))), quiet(r, os), h), z))

def heavy_out(+t: B.Tile, y: Yes(Bool.not(heavy(t)))) -> Yes(Bool.not(sm(t))):
  Pl.not_i(sm(t), s => Pl.not_yes(heavy(t), y, or_l(sm(t), nd(t), s)))

def taken(+all: +List<B.Tile>, +i: Nat, +pi: B.Tile, +j: Nat, +t: B.Tile, d: Yes(has(wires(all), i, j)) | Yes(B.near_power(pi, t))) ->
    Yes(reaches(wires(all), i, pi, j, t)):
  match d:
    case Inl{z}:
      or_l(has(wires(all), i, j), side(pi, t), z)
    case Inr{z}:
      or_r(has(wires(all), i, j), side(pi, t), near_side(pi, t, z))

# Nor a node that has nothing but smelters.
def quiet_nd(ts: +List<B.Tile>, on: +List<Bool>, +j: Nat, +all: +List<B.Tile>, +i: Nat, +pi: B.Tile,
    +h: Yes(quiet(ts, on)), +z: {other(ts, j, wires(all), i, pi) == 0n : Nat},
    y: Yes(B.any_on(ts, on, j, pi, B.row_at(wires(all), i)))) -> Empty:
  match ts on:
    case Nil{} _:
      A.false_true(y)
    case Con{t, r} Nil{}:
      A.false_true(y)
    case Con{+t, +r} Con{+o, +os}:
      quiet_nd_or(Bool.and(o, Bool.or(has(wires(all), i, j), B.near_power(pi, t))), B.any_on(r, os, 1n+j, pi, B.row_at(wires(all), i)), y,
        +w => one_zero(bit(Bool.and(Bool.not(sm(t)), reaches(wires(all), i, pi, j, t))),
          bit_i(Bool.and(Bool.not(sm(t)), reaches(wires(all), i, pi, j, t)), Pl.and_i(Bool.not(sm(t)), reaches(wires(all), i, pi, j, t),
            heavy_out(t, not_and_r(o, heavy(t), Pl.and_l(Bool.not(Bool.and(o, heavy(t))), quiet(r, os), h),
              Pl.and_l(o, Bool.or(has(wires(all), i, j), B.near_power(pi, t)), w))),
            taken(all, i, pi, j, t, or_e(has(wires(all), i, j), B.near_power(pi, t), Pl.and_r(o, Bool.or(has(wires(all), i, j), B.near_power(pi, t)), w))))),
          zero_l(bit(Bool.and(Bool.not(sm(t)), reaches(wires(all), i, pi, j, t))), other(r, 1n+j, wires(all), i, pi), z)),
        w => quiet_nd(r, os, 1n+j, all, i, pi, Pl.and_r(Bool.not(Bool.and(o, heavy(t))), quiet(r, os), h),
          zero_r(bit(Bool.and(Bool.not(sm(t)), reaches(wires(all), i, pi, j, t))), other(r, 1n+j, wires(all), i, pi), z), w))

def gate_zero_e(n: Bool, -x: Nat, y: Yes(n), z: {F.gate(n, x) == 0n : Nat}) -> {x == 0n : Nat}:
  match n:
    case True{}:
      z
    case False{}:
      Empty.absurd({x == 0n : Nat}, A.false_true(y))

def idle_zero(+all: +List<B.Tile>, +k: Nat, +t: B.Tile, -r: +List<B.Tile>, n: Yes(nd(t)),
    z: {spare(t <> r, k, all, wires(all)) == 0n : Nat}) -> {idle(all, wires(all), k, t) == 0n : Nat}:
  gate_zero_e(nd(t), idle(all, wires(all), k, t), n,
    zero_l(F.gate(nd(t), idle(all, wires(all), k, t)), spare(r, 1n+k, all, wires(all)), z))

def quiet_any(+all: +List<B.Tile>, +on: +List<Bool>, +k: Nat, +t: B.Tile, +r: +List<B.Tile>, +e: {from(all, k) == t <> r : +List<B.Tile>},
    +q: Yes(quiet(all, on)), +z: {spare(t <> r, k, all, wires(all)) == 0n : Nat},
    y: Yes(B.any_on(all, on, 0n, t, B.row_at(wires(all), k))), d: Yes(sm(t)) | Yes(nd(t))) -> Empty:
  match d:
    case Inl{+s}:
      quiet_sm(all, on, 0n, all, k, t, sm_at_i(all, k, t, here(all, k, t, r, e), s), s, {==}, q, y)
    case Inr{+n}:
      quiet_nd(all, on, 0n, all, k, t, q,
        zero_r(Nat.sub(10n, B.rlen(B.row_at(wires(all), k))), other(all, 0n, wires(all), k, t), idle_zero(all, k, t, r, n, z)), y)

def quiet_one(+o: Bool, +a: Bool, +w: Bool, +h: Yes(Bool.not(Bool.and(o, w))), f: Yes(a) -> Yes(w) -> Empty) ->
    Yes(Bool.not(Bool.and(Bool.or(o, a), w))):
  match o w:
    case True{} True{}:
      h
    case True{} False{}:
      {==}
    case False{} True{}:
      Pl.not_i(Bool.and(a, True{}), y => f(Pl.and_l(a, True{}, y), {==}))
    case False{} False{}:
      Pl.not_i(Bool.and(a, False{}), y => A.false_true(Pl.and_r(a, False{}, y)))

def quiet_round(ts: +List<B.Tile>, old: +List<Bool>, +k: Nat, +all: +List<B.Tile>, +on: +List<Bool>,
    +e: {from(all, k) == ts : +List<B.Tile>}, +h: Yes(quiet(ts, old)), +q: Yes(quiet(all, on)),
    +z: {spare(ts, k, all, wires(all)) == 0n : Nat}) -> Yes(quiet(ts, B.round(ts, old, k, all, on, wires(all)))):
  match ts old:
    case Nil{} _:
      {==}
    case Con{t, r} Nil{}:
      {==}
    case Con{+t, +r} Con{+o, +os}:
      Pl.and_i(Bool.not(Bool.and(Bool.or(o, B.any_on(all, on, 0n, t, B.row_at(wires(all), k))), heavy(t))),
        quiet(r, B.round(r, os, 1n+k, all, on, wires(all))),
        quiet_one(o, B.any_on(all, on, 0n, t, B.row_at(wires(all), k)), heavy(t), Pl.and_l(Bool.not(Bool.and(o, heavy(t))), quiet(r, os), h),
          y => w => quiet_any(all, on, k, t, r, e, q, z, y, or_e(sm(t), nd(t), w))),
        quiet_round(r, os, 1n+k, all, on, next(all, k, t, r, e), Pl.and_r(Bool.not(Bool.and(o, heavy(t))), quiet(r, os), h), q,
          zero_r(F.gate(nd(t), idle(all, wires(all), k, t)), spare(r, 1n+k, all, wires(all)), z)))

def quiet_spread(fuel: Nat, +all: +List<B.Tile>, +on: +List<Bool>, +q: Yes(quiet(all, on)), +z: {spare(all, 0n, all, wires(all)) == 0n : Nat}) ->
    Yes(quiet(all, B.spread(fuel, all, wires(all), on))):
  match fuel:
    case 0n:
      q
    case 1n+f:
      quiet_spread(f, all, B.round(all, on, 0n, all, on, wires(all)), quiet_round(all, on, 0n, all, on, {==}, q, q, z), z)

# ---- What the supply lights ----

def heavy_of(m: Maybe<&2, B.Tile>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{t}:
      heavy(t)

# The grid connects to nodes only; the blocks with power of their own are no smelters or nodes.
def grid_ok(ns: +List<Nat>, +all: +List<B.Tile>) -> Bool:
  match ns:
    case Nil{}:
      True{}
    case Con{x, r}:
      Bool.and(nd_at(all, x), grid_ok(r, all))

def own_ok(ns: +List<Nat>, +all: +List<B.Tile>) -> Bool:
  match ns:
    case Nil{}:
      True{}
    case Con{x, r}:
      Bool.and(Bool.not(heavy_of(at(all, x))), own_ok(r, all))

def grid_or(+all: +List<B.Tile>, +x: Nat, +k: Nat, -r: +List<Nat>, d: Yes(Nat.is_eq(x, k)) | Yes(B.has_nat(r, k)), g: Yes(nd_at(all, x)),
    f: Yes(B.has_nat(r, k)) -> Yes(nd_at(all, k))) -> Yes(nd_at(all, k)):
  match d:
    case Inl{z}:
      to(nd_at(all, x), nd_at(all, k), Equal.cong(Nat, Bool, n => nd_at(all, n), x, k, same_nat(x, k, z)), g)
    case Inr{z}:
      f(z)

def own_or(+all: +List<B.Tile>, +x: Nat, +k: Nat, -r: +List<Nat>, d: Yes(Nat.is_eq(x, k)) | Yes(B.has_nat(r, k)), g: Yes(Bool.not(heavy_of(at(all, x)))),
    f: Yes(B.has_nat(r, k)) -> Yes(Bool.not(heavy_of(at(all, k))))) -> Yes(Bool.not(heavy_of(at(all, k)))):
  match d:
    case Inl{z}:
      to(Bool.not(heavy_of(at(all, x))), Bool.not(heavy_of(at(all, k))), Equal.cong(Nat, Bool, n => Bool.not(heavy_of(at(all, n))), x, k, same_nat(x, k, z)), g)
    case Inr{z}:
      f(z)

def grid_get(ns: +List<Nat>, +all: +List<B.Tile>, +k: Nat, +g: Yes(grid_ok(ns, all)), y: Yes(B.has_nat(ns, k))) -> Yes(nd_at(all, k)):
  match ns:
    case Nil{}:
      Empty.absurd(Yes(nd_at(all, k)), A.false_true(y))
    case Con{+x, +r}:
      grid_or(all, x, k, r, or_e(Nat.is_eq(x, k), B.has_nat(r, k), y), Pl.and_l(nd_at(all, x), grid_ok(r, all), g),
        w => grid_get(r, all, k, Pl.and_r(nd_at(all, x), grid_ok(r, all), g), w))

def own_get(ns: +List<Nat>, +all: +List<B.Tile>, +k: Nat, +g: Yes(own_ok(ns, all)), y: Yes(B.has_nat(ns, k))) ->
    Yes(Bool.not(heavy_of(at(all, k)))):
  match ns:
    case Nil{}:
      Empty.absurd(Yes(Bool.not(heavy_of(at(all, k)))), A.false_true(y))
    case Con{+x, +r}:
      own_or(all, x, k, r, or_e(Nat.is_eq(x, k), B.has_nat(r, k), y), Pl.and_l(Bool.not(heavy_of(at(all, x))), own_ok(r, all), g),
        w => own_get(r, all, k, Pl.and_r(Bool.not(heavy_of(at(all, x))), own_ok(r, all), g), w))

def heavy_not(+m: Bool, -b: Bool, e: {m == b : Bool}, n: Yes(Bool.not(m)), y: Yes(b)) -> Empty:
  Pl.not_yes(m, n, fro(m, b, e, y))

def heavy_at(+all: +List<B.Tile>, +k: Nat, +t: B.Tile, e: {at(all, k) == Some{t} : Maybe<&2, B.Tile>}) -> {heavy_of(at(all, k)) == heavy(t) : Bool}:
  Equal.cong(Maybe<&2, B.Tile>, Bool, m => heavy_of(m), at(all, k), Some{t}, e)

# The first lights: nodes of the grid with a slot free, and blocks with power of their own.
def first(+ns: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>, +k: Nat) -> Bool:
  Bool.or(Bool.and(B.has_nat(ns, k), Nat.is_lt(B.rlen(B.row_at(rs, k)), 10n)), B.has_nat(own, k))

def first_sm(+all: +List<B.Tile>, +ns: +List<Nat>, +own: +List<Nat>, +k: Nat, +t: B.Tile, +e: {at(all, k) == Some{t} : Maybe<&2, B.Tile>},
    +g: Yes(grid_ok(ns, all)), +o: Yes(own_ok(own, all)), +s: Yes(sm(t)),
    y: Yes(Bool.and(B.has_nat(ns, k), Nat.is_lt(B.rlen(B.row_at(wires(all), k)), 10n))) | Yes(B.has_nat(own, k))) -> Empty:
  match y:
    case Inl{z}:
      not_both(at(all, k), sm_at_i(all, k, t, e, s),
        grid_get(ns, all, k, g, Pl.and_l(B.has_nat(ns, k), Nat.is_lt(B.rlen(B.row_at(wires(all), k)), 10n), z)))
    case Inr{z}:
      heavy_not(heavy_of(at(all, k)), heavy(t), heavy_at(all, k, t, e), own_get(own, all, k, o, z), or_l(sm(t), nd(t), s))

def lit_first(ts: +List<B.Tile>, +k: Nat, +all: +List<B.Tile>, +ns: +List<Nat>, +own: +List<Nat>, +e: {from(all, k) == ts : +List<B.Tile>},
    +g: Yes(grid_ok(ns, all)), +o: Yes(own_ok(own, all))) ->
    Yes(lit(ts, B.lit_first(ts, k, ns, own, wires(all)), k, all, wires(all))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      Pl.and_i(imp(Bool.and(first(ns, own, wires(all), k), sm(t)), Nat.is_le(1n, feed(all, 0n, wires(all), k, t))),
        lit(r, B.lit_first(r, 1n+k, ns, own, wires(all)), 1n+k, all, wires(all)),
        imp_i(Bool.and(first(ns, own, wires(all), k), sm(t)), Nat.is_le(1n, feed(all, 0n, wires(all), k, t)), +y =>
          Empty.absurd(Yes(Nat.is_le(1n, feed(all, 0n, wires(all), k, t))),
            first_sm(all, ns, own, k, t, here(all, k, t, r, e), g, o, Pl.and_r(first(ns, own, wires(all), k), sm(t), y),
              or_e(Bool.and(B.has_nat(ns, k), Nat.is_lt(B.rlen(B.row_at(wires(all), k)), 10n)), B.has_nat(own, k),
                Pl.and_l(first(ns, own, wires(all), k), sm(t), y))))),
        lit_first(r, 1n+k, all, ns, own, next(all, k, t, r, e), g, o))

def first_nd(+all: +List<B.Tile>, +ns: +List<Nat>, +own: +List<Nat>, +k: Nat, +t: B.Tile, +e: {at(all, k) == Some{t} : Maybe<&2, B.Tile>},
    +o: Yes(own_ok(own, all)), +n: Yes(nd(t)), +z: {Nat.sub(10n, B.rlen(B.row_at(wires(all), k))) == 0n : Nat},
    y: Yes(Bool.and(B.has_nat(ns, k), Nat.is_lt(B.rlen(B.row_at(wires(all), k)), 10n))) | Yes(B.has_nat(own, k))) -> Empty:
  match y:
    case Inl{w}:
      one_zero(Nat.sub(10n, B.rlen(B.row_at(wires(all), k))), Pl.sub_pos(10n, B.rlen(B.row_at(wires(all), k)),
        Pl.and_r(B.has_nat(ns, k), Nat.is_lt(B.rlen(B.row_at(wires(all), k)), 10n), w)), z)
    case Inr{w}:
      heavy_not(heavy_of(at(all, k)), heavy(t), heavy_at(all, k, t, e), own_get(own, all, k, o, w), or_r(sm(t), nd(t), n))

def first_any(+all: +List<B.Tile>, +ns: +List<Nat>, +own: +List<Nat>, +k: Nat, +t: B.Tile, +r: +List<B.Tile>, +e: {from(all, k) == t <> r : +List<B.Tile>},
    +g: Yes(grid_ok(ns, all)), +o: Yes(own_ok(own, all)), +z: {spare(t <> r, k, all, wires(all)) == 0n : Nat},
    y: Yes(first(ns, own, wires(all), k)), d: Yes(sm(t)) | Yes(nd(t))) -> Empty:
  match d:
    case Inl{s}:
      first_sm(all, ns, own, k, t, here(all, k, t, r, e), g, o, s,
        or_e(Bool.and(B.has_nat(ns, k), Nat.is_lt(B.rlen(B.row_at(wires(all), k)), 10n)), B.has_nat(own, k), y))
    case Inr{+n}:
      first_nd(all, ns, own, k, t, here(all, k, t, r, e), o, n,
        zero_l(Nat.sub(10n, B.rlen(B.row_at(wires(all), k))), other(all, 0n, wires(all), k, t), idle_zero(all, k, t, r, n, z)),
        or_e(Bool.and(B.has_nat(ns, k), Nat.is_lt(B.rlen(B.row_at(wires(all), k)), 10n)), B.has_nat(own, k), y))

def quiet_first(ts: +List<B.Tile>, +k: Nat, +all: +List<B.Tile>, +ns: +List<Nat>, +own: +List<Nat>, +e: {from(all, k) == ts : +List<B.Tile>},
    +g: Yes(grid_ok(ns, all)), +o: Yes(own_ok(own, all)), +z: {spare(ts, k, all, wires(all)) == 0n : Nat}) ->
    Yes(quiet(ts, B.lit_first(ts, k, ns, own, wires(all)))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      Pl.and_i(Bool.not(Bool.and(first(ns, own, wires(all), k), heavy(t))), quiet(r, B.lit_first(r, 1n+k, ns, own, wires(all))),
        Pl.not_i(Bool.and(first(ns, own, wires(all), k), heavy(t)), +y => first_any(all, ns, own, k, t, r, e, g, o, z,
          Pl.and_l(first(ns, own, wires(all), k), heavy(t), y),
          or_e(sm(t), nd(t), Pl.and_r(first(ns, own, wires(all), k), heavy(t), y)))),
        quiet_first(r, 1n+k, all, ns, own, next(all, k, t, r, e), g, o,
          zero_r(F.gate(nd(t), idle(all, wires(all), k, t)), spare(r, 1n+k, all, wires(all)), z)))

# ---- Counting the powered smelters ----

def btl(xs: +List<Bool>) -> +List<Bool>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{h, t}:
      t

def bhd(xs: +List<Bool>) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{h, t}:
      h

def bfrom(xs: +List<Bool>, k: Nat) -> +List<Bool>:
  match k:
    case 0n:
      xs
    case 1n+p:
      btl(bfrom(xs, p))

def bfrom_cons(-h: Bool, -t: +List<Bool>, k: Nat) -> {bfrom(h <> t, 1n+k) == bfrom(t, k) : +List<Bool>}:
  match k:
    case 0n:
      {==}
    case 1n++p:
      Equal.cong(+List<Bool>, +List<Bool>, x => btl(x), bfrom(h <> t, 1n+p), bfrom(t, p), bfrom_cons(h, t, p))

def bfrom_nil(k: Nat) -> {bfrom(Nil{}, k) == Nil{} : +List<Bool>}:
  match k:
    case 0n:
      {==}
    case 1n++p:
      Equal.cong(+List<Bool>, +List<Bool>, x => btl(x), bfrom(Nil{}, p), Nil{}, bfrom_nil(p))

def bool_from(xs: +List<Bool>, +k: Nat) -> {bhd(bfrom(xs, k)) == B.bool_at(xs, k) : Bool}:
  match xs k:
    case Nil{} +k:
      Equal.cong(+List<Bool>, Bool, x => bhd(x), bfrom(Nil{}, k), Nil{}, bfrom_nil(k))
    case Con{h, t} 0n:
      {==}
    case Con{+h, +t} 1n++p:
      Equal.trans(Bool, bhd(bfrom(h <> t, 1n+p)), bhd(bfrom(t, p)), B.bool_at(t, p),
        Equal.cong(+List<Bool>, Bool, x => bhd(x), bfrom(h <> t, 1n+p), bfrom(t, p), bfrom_cons(h, t, p)), bool_from(t, p))

# The smelters with power.
def lights(ts: +List<B.Tile>, +k: Nat, +on: +List<Bool>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{+t, r}:
      Nat.add(bit(Bool.and(B.bool_at(on, k), sm(t))), lights(r, 1n+k, on))

def bool_here(+on: +List<Bool>, +k: Nat, -os: +List<Bool>, i: {bfrom(on, k) == os : +List<Bool>}) -> {B.bool_at(on, k) == bhd(os) : Bool}:
  Equal.trans(Bool, B.bool_at(on, k), bhd(bfrom(on, k)), bhd(os), Equal.sym(Bool, bhd(bfrom(on, k)), B.bool_at(on, k), bool_from(on, k)),
    Equal.cong(+List<Bool>, Bool, x => bhd(x), bfrom(on, k), os, i))

def bnext(-on: +List<Bool>, -k: Nat, -os: +List<Bool>, i: {bfrom(on, k) == os : +List<Bool>}) -> {bfrom(on, 1n+k) == btl(os) : +List<Bool>}:
  Equal.cong(+List<Bool>, +List<Bool>, x => btl(x), bfrom(on, k), os, i)

def lit_none(ts: +List<B.Tile>, -k: Nat, -all: +List<B.Tile>, -rs: +List<B.Row>) -> Yes(lit(ts, Nil{}, k, all, rs)):
  match ts:
    case Nil{}:
      {==}
    case Con{t, r}:
      {==}

def quiet_none(ts: +List<B.Tile>) -> Yes(quiet(ts, Nil{})):
  match ts:
    case Nil{}:
      {==}
    case Con{t, r}:
      {==}

# Every powered smelter has a node, so they are at most the reaches.
def lights_fed(ts: +List<B.Tile>, os: +List<Bool>, +k: Nat, +on: +List<Bool>, +all: +List<B.Tile>, +rs: +List<B.Row>,
    +i: {bfrom(on, k) == os : +List<Bool>}, +h: Yes(lit(ts, os, k, all, rs))) -> Yes(Nat.is_le(lights(ts, k, on), feeds(ts, k, all, rs))):
  match ts os:
    case Nil{} _:
      {==}
    case Con{+t, +r} Nil{}:
      %Equal.sym(Bool, B.bool_at(on, k), False{}, bool_here(on, k, Nil{}, i)) :
        {Nat.is_le(Nat.add(bit(Bool.and(_, sm(t))), lights(r, 1n+k, on)), feeds(t <> r, k, all, rs)) == True{} : Bool}
      A.le_trans(lights(r, 1n+k, on), feeds(r, 1n+k, all, rs), feeds(t <> r, k, all, rs),
        lights_fed(r, Nil{}, 1n+k, on, all, rs, bnext(on, k, Nil{}, i), lit_none(r, 1n+k, all, rs)),
        A.le_add_l(feed(all, 0n, rs, k, t), feeds(r, 1n+k, all, rs)))
    case Con{+t, +r} Con{+o, +os}:
      %Equal.sym(Bool, B.bool_at(on, k), o, bool_here(on, k, o <> os, i)) :
        {Nat.is_le(Nat.add(bit(Bool.and(_, sm(t))), lights(r, 1n+k, on)), feeds(t <> r, k, all, rs)) == True{} : Bool}
      A.add_le_add(bit(Bool.and(o, sm(t))), feed(all, 0n, rs, k, t), lights(r, 1n+k, on), feeds(r, 1n+k, all, rs),
        bit_le(Bool.and(o, sm(t)), feed(all, 0n, rs, k, t), y => imp_e(Bool.and(o, sm(t)), Nat.is_le(1n, feed(all, 0n, rs, k, t)),
          Pl.and_l(imp(Bool.and(o, sm(t)), Nat.is_le(1n, feed(all, 0n, rs, k, t))), lit(r, os, 1n+k, all, rs), h), y)),
        lights_fed(r, os, 1n+k, on, all, rs, bnext(on, k, o <> os, i),
          Pl.and_r(imp(Bool.and(o, sm(t)), Nat.is_le(1n, feed(all, 0n, rs, k, t))), lit(r, os, 1n+k, all, rs), h)))

def lights_out(ts: +List<B.Tile>, os: +List<Bool>, +k: Nat, +on: +List<Bool>,
    +i: {bfrom(on, k) == os : +List<Bool>}, +h: Yes(quiet(ts, os))) -> {lights(ts, k, on) == 0n : Nat}:
  match ts os:
    case Nil{} _:
      {==}
    case Con{+t, +r} Nil{}:
      %Equal.sym(Bool, B.bool_at(on, k), False{}, bool_here(on, k, Nil{}, i)) :
        {Nat.add(bit(Bool.and(_, sm(t))), lights(r, 1n+k, on)) == 0n : Nat}
      lights_out(r, Nil{}, 1n+k, on, bnext(on, k, Nil{}, i), quiet_none(r))
    case Con{+t, +r} Con{+o, +os}:
      %Equal.sym(Bool, B.bool_at(on, k), o, bool_here(on, k, o <> os, i)) :
        {Nat.add(bit(Bool.and(_, sm(t))), lights(r, 1n+k, on)) == 0n : Nat}
      %Equal.sym(Bool, Bool.and(o, sm(t)), False{}, Pl.refute(Bool.and(o, sm(t)), +y =>
        Pl.not_yes(Bool.and(o, heavy(t)), Pl.and_l(Bool.not(Bool.and(o, heavy(t))), quiet(r, os), h),
          Pl.and_i(o, heavy(t), Pl.and_l(o, sm(t), y), or_l(sm(t), nd(t), Pl.and_r(o, sm(t), y)))))) :
        {Nat.add(bit(_), lights(r, 1n+k, on)) == 0n : Nat}
      lights_out(r, os, 1n+k, on, bnext(on, k, o <> os, i), Pl.and_r(Bool.not(Bool.and(o, heavy(t))), quiet(r, os), h))

# ---- The nodes a print needs ----

def current(+all: +List<B.Tile>, +ns: +List<Nat>, +own: +List<Nat>) -> +List<Bool>:
  B.power(all, ns, own)

def lights_le(+all: +List<B.Tile>, +ns: +List<Nat>, +own: +List<Nat>, +g: Yes(grid_ok(ns, all)), +o: Yes(own_ok(own, all))) ->
    Yes(Nat.is_le(lights(all, 0n, current(all, ns, own)), gives(all, 0n, all, 0n, wires(all)))):
  %swap(all, 0n, all, wires(all)) : {Nat.is_le(lights(all, 0n, current(all, ns, own)), _) == True{} : Bool}
  lights_fed(all, current(all, ns, own), 0n, current(all, ns, own), all, wires(all), {==},
    lit_spread(B.members(all), all, B.lit_first(all, 0n, ns, own, wires(all)), lit_first(all, 0n, all, ns, own, {==}, g, o)))

# With power on somewhere, a node has a slot that no smelter uses.
def spare_go(+all: +List<B.Tile>, +ns: +List<Nat>, +own: +List<Nat>, +g: Yes(grid_ok(ns, all)), +o: Yes(own_ok(own, all)),
    +m: Yes(Nat.is_le(1n, lights(all, 0n, current(all, ns, own)))), n: Nat, +i: {spare(all, 0n, all, wires(all)) == n : Nat}) ->
    Yes(Nat.is_le(1n, n)):
  match n:
    case 0n:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), one_zero(lights(all, 0n, current(all, ns, own)), m,
        lights_out(all, current(all, ns, own), 0n, current(all, ns, own), {==},
          quiet_spread(B.members(all), all, B.lit_first(all, 0n, ns, own, wires(all)), quiet_first(all, 0n, all, ns, own, {==}, g, o, i), i))))
    case 1n++p:
      A.zero_le(p)

# n nodes reach at most 14 n - 1 smelters.
def reach_most(+all: +List<B.Tile>, +ns: +List<Nat>, +own: +List<Nat>, +a: Yes(B.apart(all)), +g: Yes(grid_ok(ns, all)), +o: Yes(own_ok(own, all)),
    +m: Yes(Nat.is_le(1n, lights(all, 0n, current(all, ns, own))))) ->
    Yes(Nat.is_le(1n+lights(all, 0n, current(all, ns, own)), Nat.mul(nodes(all), 14n))):
  +l = {lights(all, 0n, current(all, ns, own)) : Nat}
  +s = {spare(all, 0n, all, wires(all)) : Nat}
  +v = {gives(all, 0n, all, 0n, wires(all)) : Nat}
  A.le_trans(1n+l, Nat.add(v, s), Nat.mul(nodes(all), 14n),
    (%A.add_comm(s, v) : {Nat.is_le(1n+l, _) == True{} : Bool}
     A.add_le_add(1n, s, l, v, spare_go(all, ns, own, g, o, m, s, {==}), lights_le(all, ns, own, g, o))),
    all_slots(all, 0n, all, a, {==}))

def poles_of(+m: Nat, +n: Nat, y: Yes(Nat.is_le(1n+m, Nat.mul(n, 14n)))) -> Yes(Nat.is_le(F.poles(m), n)):
  F.groups_le(1n+m, 13n, 0n, n,
    (%Equal.sym(Nat, Nat.add(Nat.mul(n, 14n), 0n), Nat.mul(n, 14n), A.add_zero(Nat.mul(n, 14n))) : {Nat.is_le(1n+m, _) == True{} : Bool}
     y))

# ---- The powered smelters of the machine ----

def glows(p: B.Part) -> Bool:
  match p:
    case B.Oven{on, gain, whole, near}:
      on
    case o:
      False{}

def ovens(ps: +List<B.Part>) -> Nat:
  match ps:
    case Nil{}:
      0n
    case Con{p, r}:
      Nat.add(bit(glows(p)), ovens(r))

# Smelters of a design that have power, as model/Final.bend defines them.
def lit_ovens(ps: +List<B.Part>) -> Nat:
  match ps:
    case Nil{}:
      0n
    case Con{B.Oven{True{}, gain, full, near}, r}:
      1n+lit_ovens(r)
    case Con{p, r}:
      lit_ovens(r)

def lit_plant(p: B.Plant) -> Nat:
  match p:
    case B.Plant{parts, feeds}:
      lit_ovens(parts)

def powered(d: B.Design) -> Nat:
  +e = d
  lit_plant(B.compile(B.job(e)))

def lit_is(ps: +List<B.Part>) -> {ovens(ps) == lit_ovens(ps) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{p, +r}:
      match p:
        case B.Oven{on, gain, full, near}:
          match on:
            case True{}:
              Equal.cong(Nat, Nat, x => 1n+x, ovens(r), lit_ovens(r), lit_is(r))
            case False{}:
              lit_is(r)
        case B.Track{a, b, c, d, e}:
          lit_is(r)
        case B.Hub{a}:
          lit_is(r)
        case B.Cross{a}:
          lit_is(r)
        case B.Span{a, b, c, d, e}:
          lit_is(r)
        case B.Gate{a, b, c}:
          lit_is(r)
        case B.Lifter{a, b, c}:
          lit_is(r)
        case B.Stack{a, b, c}:
          lit_is(r)
        case B.Sink{}:
          lit_is(r)
        case B.Fixed{}:
          lit_is(r)

def and_false(b: Bool) -> {False{} == Bool.and(b, False{}) : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def and_true(b: Bool) -> {b == Bool.and(b, True{}) : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def glow_oven(tm: M.Timing, -on: Bool, -ws: +List<B.Way>) -> {glows(B.oven(tm, on, ws)) == on : Bool}:
  match tm:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def dull_lifter(tm: M.Timing, -i: Maybe<&2, M.Item>) -> {glows(B.lifter_part(tm, i)) == False{} : Bool}:
  match tm:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

# Only a smelter is an oven, and it has the power the site gives it.
def glow_part(b: B.Block, -r: Game.Rot, -i: Maybe<&2, M.Item>, -t: B.Tile, +tm: M.Timing, -pl: +List<B.Tile>, -k: Nat, +on: Bool, -ws: +List<B.Way>) ->
    {glows(B.part_of(b, r, i, t, tm, pl, k, on, ws)) == Bool.and(on, smelts(b)) : Bool}:
  match b:
    case B.Smelter{}:
      Equal.trans(Bool, glows(B.oven(tm, on, ws)), on, Bool.and(on, True{}), glow_oven(tm, on, ws), and_true(on))
    case B.Unloader{}:
      Equal.trans(Bool, glows(B.lifter_part(tm, i)), False{}, Bool.and(on, False{}), dull_lifter(tm, i), and_false(on))
    case B.Node{}:
      and_false(on)
    case B.Conveyor{}:
      and_false(on)
    case B.Titanium{}:
      and_false(on)
    case B.Armored{}:
      and_false(on)
    case B.Plastanium{}:
      and_false(on)
    case B.Junction{}:
      and_false(on)
    case B.Bridge{}:
      and_false(on)
    case B.Phase{}:
      and_false(on)
    case B.Sorter{}:
      and_false(on)
    case B.Inverted{}:
      and_false(on)
    case B.Router{}:
      and_false(on)
    case B.Distributor{}:
      and_false(on)
    case B.Overflow{}:
      and_false(on)
    case B.Underflow{}:
      and_false(on)
    case B.Driver{}:
      and_false(on)
    case B.Void{}:
      and_false(on)

def ovens_parts(ts: +List<B.Tile>, +k: Nat, +pl: +List<B.Tile>, +tm: M.Timing, +on: +List<Bool>, +os: +List<B.Row>) ->
    {ovens(B.parts(ts, k, pl, tm, on, os)) == lights(ts, k, on) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %Equal.sym(Nat, ovens(B.parts(r, 1n+k, pl, tm, on, os)), lights(r, 1n+k, on), ovens_parts(r, 1n+k, pl, tm, on, os)) :
        {Nat.add(bit(glows(B.part_of(B.block_of(t), B.rot_of(t), B.set_of(t), t, tm, pl, k, B.bool_at(on, k),
          B.permute(B.row_at(os, k), B.near(pl, 0n, t))))), _) == lights(t <> r, k, on) : Nat}
      %Equal.sym(Bool, glows(B.part_of(B.block_of(t), B.rot_of(t), B.set_of(t), t, tm, pl, k, B.bool_at(on, k),
          B.permute(B.row_at(os, k), B.near(pl, 0n, t)))), Bool.and(B.bool_at(on, k), sm(t)),
        glow_part(B.block_of(t), B.rot_of(t), B.set_of(t), t, tm, pl, k, B.bool_at(on, k), B.permute(B.row_at(os, k), B.near(pl, 0n, t)))) :
        {Nat.add(bit(_), lights(r, 1n+k, on)) == lights(t <> r, k, on) : Nat}
      {==}

def stack_dull(tray: Bool, -p: B.Part, -k: B.Dock, -f: Maybe<&2, Nat>, -ws: +List<B.Way>, +n: Nat, y: {bit(glows(p)) == n : Nat}) ->
    Yes(Nat.is_le(bit(glows(B.stacked(tray, p, k, f, ws))), n)):
  match tray:
    case True{}:
      A.zero_le(n)
    case False{}:
      %Equal.sym(Nat, bit(glows(p)), n, y) : {Nat.is_le(_, n) == True{} : Bool}
      A.le_refl(n)

def ovens_stacks(ps: +List<B.Part>, +k: Nat, +pl: +List<B.Tile>, +rs: +List<B.Ring>, +ds: +List<B.Dock>) ->
    Yes(Nat.is_le(ovens(B.stacks(ps, k, pl, rs, ds)), ovens(ps))):
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      A.add_le_add(bit(glows(B.stacked(B.is_tray(pl, Some{k}), p, B.dock_at(ds, Some{k}),
          B.pick4(B.four(B.ring_at(rs, k)), B.rot_at(pl, Some{k})), B.ring_at(rs, k)))), bit(glows(p)),
        ovens(B.stacks(r, 1n+k, pl, rs, ds)), ovens(r),
        stack_dull(B.is_tray(pl, Some{k}), p, B.dock_at(ds, Some{k}), B.pick4(B.four(B.ring_at(rs, k)), B.rot_at(pl, Some{k})), B.ring_at(rs, k), bit(glows(p)), {==}),
        ovens_stacks(r, 1n+k, pl, rs, ds))

def ovens_trays(any: Bool, +ps: +List<B.Part>, +pl: +List<B.Tile>, +os: +List<B.Row>) -> Yes(Nat.is_le(ovens(B.trays(any, ps, pl, os)), ovens(ps))):
  match any:
    case False{}:
      A.le_refl(ovens(ps))
    case True{}:
      ovens_stacks(ps, 0n, pl, B.rings(pl, 0n, pl, os), B.docks_of(B.docks(pl, os)))

# ---- The site: the print, and what stands outside it ----

def plus(ts: +List<B.Tile>, us: +List<B.Tile>) -> +List<B.Tile>:
  List.append(&2, B.Tile, ts, us)

# Neither smelters nor nodes.
def light(ts: +List<B.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{+t, r}:
      Bool.and(Bool.not(heavy(t)), light(r))

def light_plus(ts: +List<B.Tile>, +us: +List<B.Tile>, +a: Yes(light(ts)), +b: Yes(light(us))) -> Yes(light(plus(ts, us))):
  match ts:
    case Nil{}:
      b
    case Con{+t, +r}:
      Pl.and_i(Bool.not(heavy(t)), light(plus(r, us)), Pl.and_l(Bool.not(heavy(t)), light(r), a),
        light_plus(r, us, Pl.and_r(Bool.not(heavy(t)), light(r), a), b))

def light_get(us: +List<B.Tile>, k: Nat, +a: Yes(light(us))) -> Yes(Bool.not(heavy_of(at(us, k)))):
  match us k:
    case Nil{} _:
      {==}
    case Con{+t, r} 0n:
      Pl.and_l(Bool.not(heavy(t)), light(r), a)
    case Con{+t, r} 1n+p:
      light_get(r, p, Pl.and_r(Bool.not(heavy(t)), light(r), a))

def light_late(ts: +List<B.Tile>, k: Nat, +us: +List<B.Tile>, +a: Yes(light(us)), y: Yes(Nat.is_le(B.tlen(ts), k))) ->
    Yes(Bool.not(heavy_of(at(plus(ts, us), k)))):
  match ts k:
    case Nil{} k:
      light_get(us, k, a)
    case Con{t, r} 0n:
      Empty.absurd(Yes(Bool.not(heavy_of(at(plus(t <> r, us), 0n)))), A.false_true(y))
    case Con{t, r} 1n+p:
      light_late(r, p, us, a, y)

def nodes_light(ts: +List<B.Tile>, +a: Yes(light(ts))) -> {nodes(ts) == 0n : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %Equal.sym(Bool, nd(t), False{}, Pl.refute(nd(t), y => Pl.not_yes(heavy(t), Pl.and_l(Bool.not(heavy(t)), light(r), a), or_r(sm(t), nd(t), y)))) :
        {Nat.add(bit(_), nodes(r)) == 0n : Nat}
      nodes_light(r, Pl.and_r(Bool.not(heavy(t)), light(r), a))

def nodes_plus(ts: +List<B.Tile>, +us: +List<B.Tile>, +a: Yes(light(us))) -> {nodes(plus(ts, us)) == nodes(ts) : Nat}:
  match ts:
    case Nil{}:
      nodes_light(us, a)
    case Con{+t, +r}:
      Equal.cong(Nat, Nat, x => Nat.add(bit(nd(t)), x), nodes(plus(r, us)), nodes(r), nodes_plus(r, us, a))

def outside_light(b: B.Block, at: Game.Link, r: Game.Rot, o: Maybe<&2, Game.Link>, y: Yes(Bool.not(Bool.or(smelts(b), B.is_node(b))))) ->
    Yes(Bool.not(heavy(B.outside(b, at, r, o)))):
  match at:
    case Game.Link{x, z}:
      y

def one_light(m: Maybe<&2, B.Tile>) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{+t}:
      Bool.not(heavy(t))

def led_extra(l: B.Led) -> Maybe<&2, B.Tile>:
  match l:
    case B.Led{e, ld, own}:
      e

def led_own(l: B.Led) -> Bool:
  match l:
    case B.Led{e, ld, own}:
      own

def led_lead(l: B.Led) -> B.Lead:
  match l:
    case B.Led{e, ld, own}:
      ld

# What an inlet is fed from.
def entry_light(e: B.Entry) -> Bool:
  match e:
    case B.Direct{}:
      True{}
    case B.Pushed{+b}:
      Bool.not(Bool.or(smelts(b), B.is_node(b)))
    case B.Beamed{+b}:
      Bool.not(Bool.or(smelts(b), B.is_node(b)))

def belt_entry_light(a: Bool, +b: B.Block, y: Yes(Bool.not(Bool.or(smelts(b), B.is_node(b))))) -> Yes(entry_light(B.belt_entry(a, b))):
  match a:
    case True{}:
      {==}
    case False{}:
      y

def bridge_entry_light(a: Bool, +b: B.Block, y: Yes(Bool.not(Bool.or(smelts(b), B.is_node(b))))) -> Yes(entry_light(B.bridge_entry(a, b))):
  match a:
    case True{}:
      y
    case False{}:
      {==}

def entry_of_light(b: B.Block, a: Bool, +w: Bool, +f: Bool) -> Yes(entry_light(B.entry_of(b, a, w, f))):
  match b:
    case B.Conveyor{}:
      belt_entry_light(a, B.Conveyor{}, {==})
    case B.Titanium{}:
      belt_entry_light(a, B.Titanium{}, {==})
    case B.Armored{}:
      belt_entry_light(a, B.Armored{}, {==})
    case B.Phase{}:
      bridge_entry_light(Bool.or(w, f), B.Phase{}, {==})
    case B.Bridge{}:
      bridge_entry_light(w, B.Bridge{}, {==})
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def entry_kind_light(s: Maybe<&2, B.Spot>, d: Game.Rot, q: Rate.Rate) -> Yes(entry_light(B.entry_kind(s, d, q))):
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b, x, y, r, i, o, ls}}}:
      entry_of_light(b, P.same_rot(r, B.back(d)), B.no_link(o), B.fast(q))

def led_light(e: B.Entry, -s: Maybe<&2, B.Spot>, -k: Nat, +x: Nat, +y: Nat, +d: Game.Rot, -i: M.Item, -q: Rate.Rate, h: Yes(entry_light(e))) ->
    Yes(one_light(led_extra(B.led(e, s, k, x, y, d, i, q)))):
  match e:
    case B.Direct{}:
      {==}
    case B.Pushed{b}:
      outside_light(b, B.ahead(x, y, d, 1n), B.back(d), None{}, h)
    case B.Beamed{b}:
      outside_light(b, B.ahead(x, y, d, 2n), B.back(d), Some{Game.Link{x, y}}, h)

def join_extra(l: B.Led, -k: Nat, r: B.Leads) -> {B.extra_of(B.join(l, k, r)) == B.cons_tile(led_extra(l), B.extra_of(r)) : +List<B.Tile>}:
  match l r:
    case B.Led{e, ld, own} B.Leads{es, ls, gs}:
      {==}

def join_grid(l: B.Led, -k: Nat, r: B.Leads) -> {B.grid_of(B.join(l, k, r)) == B.cons_if(led_own(l), k, B.grid_of(r)) : +List<Nat>}:
  match l r:
    case B.Led{e, ld, own} B.Leads{es, ls, gs}:
      {==}

def join_leads(l: B.Led, -k: Nat, r: B.Leads) -> {B.leads_of(B.join(l, k, r)) == led_lead(l) <> B.leads_of(r) : +List<B.Lead>}:
  match l r:
    case B.Led{e, ld, own} B.Leads{es, ls, gs}:
      {==}

def light_cons(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, a: Yes(one_light(m)), b: Yes(light(ts))) -> Yes(light(B.cons_tile(m, ts))):
  match m:
    case None{}:
      b
    case Some{+t}:
      Pl.and_i(Bool.not(heavy(t)), light(ts), a, b)

# The leads' first inlet.
def lead1(+tiles: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat, +d: Game.Rot, i: M.Item, +q: Rate.Rate) -> B.Led:
  B.led(B.entry_kind(B.find(tiles, 0n, 4n+x, 4n+y), d, q), B.find(tiles, 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, d, i, q)

def extra_light(ins: +List<P.Inlet>, +tiles: +List<B.Tile>, +k: Nat) -> Yes(light(B.extra_of(B.leads(ins, tiles, k)))):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +d, +i, +q}, +r}:
      +l = {lead1(tiles, k, x, y, d, i, q) : B.Led}
      %Equal.sym(+List<B.Tile>, B.extra_of(B.join(l, k, B.leads(r, tiles, B.next(l, k)))), B.cons_tile(led_extra(l), B.extra_of(B.leads(r, tiles, B.next(l, k)))),
        join_extra(l, k, B.leads(r, tiles, B.next(l, k)))) : {light(_) == True{} : Bool}
      light_cons(led_extra(l), B.extra_of(B.leads(r, tiles, B.next(l, k))),
        led_light(B.entry_kind(B.find(tiles, 0n, 4n+x, 4n+y), d, q), B.find(tiles, 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, d, i, q,
          entry_kind_light(B.find(tiles, 0n, 4n+x, 4n+y), d, q)),
        extra_light(r, tiles, B.next(l, k)))

def next_le(l: B.Led, +k: Nat, +n: Nat, y: Yes(Nat.is_le(n, k))) -> Yes(Nat.is_le(n, B.next(l, k))):
  match l:
    case B.Led{None{}, ld, own}:
      y
    case B.Led{Some{t}, ld, own}:
      A.le_trans(n, k, 1n+k, y, A.le_succ(k))

def own_cons(b: Bool, +k: Nat, +ns: +List<Nat>, +all: +List<B.Tile>, a: Yes(Bool.not(heavy_of(at(all, k)))), y: Yes(own_ok(ns, all))) ->
    Yes(own_ok(B.cons_if(b, k, ns), all)):
  match b:
    case True{}:
      Pl.and_i(Bool.not(heavy_of(at(all, k))), own_ok(ns, all), a, y)
    case False{}:
      y

# The blocks with power of their own stand outside.
def own_light(ins: +List<P.Inlet>, +tiles: +List<B.Tile>, +k: Nat, +us: +List<B.Tile>, +a: Yes(light(us)), +y: Yes(Nat.is_le(B.tlen(tiles), k))) ->
    Yes(own_ok(B.grid_of(B.leads(ins, tiles, k)), plus(tiles, us))):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +z, +d, +i, +q}, +r}:
      +l = {lead1(tiles, k, x, z, d, i, q) : B.Led}
      %Equal.sym(+List<Nat>, B.grid_of(B.join(l, k, B.leads(r, tiles, B.next(l, k)))), B.cons_if(led_own(l), k, B.grid_of(B.leads(r, tiles, B.next(l, k)))),
        join_grid(l, k, B.leads(r, tiles, B.next(l, k)))) : {own_ok(_, plus(tiles, us)) == True{} : Bool}
      own_cons(led_own(l), k, B.grid_of(B.leads(r, tiles, B.next(l, k))), plus(tiles, us), light_late(tiles, k, us, a, y),
        own_light(r, tiles, B.next(l, k), us, a, next_le(l, k, B.tlen(tiles), y)))

def find_pre(ts: +List<B.Tile>, +k: Nat, +all: +List<B.Tile>, +us: +List<B.Tile>, +x: Nat, +y: Nat, +e: {from(all, k) == plus(ts, us) : +List<B.Tile>}) ->
    Yes(spot_ok(all, B.find(ts, k, x, y))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      hit_ok(B.covers(t, x, y), all, k, t, u => B.find(r, 1n+k, x, y), here(all, k, t, plus(r, us), e),
        find_pre(r, 1n+k, all, us, x, y, next(all, k, t, plus(r, us), e)))

def grid_cons(s: Maybe<&2, B.Spot>, +all: +List<B.Tile>, +ns: +List<Nat>, +h: Yes(spot_ok(all, s)), y: Yes(grid_ok(ns, all))) ->
    Yes(grid_ok(B.cons_some(B.is_node_spot(s), ns), all)):
  match s:
    case None{}:
      y
    case Some{B.Spot{+k, B.Tile{b, x, z, r, i, o, ls}}}:
      match b:
        case B.Node{}:
          Pl.and_i(nd_at(all, k), grid_ok(ns, all), Pl.and_r(imp(nd_at(all, k), True{}), nd_at(all, k),
            Pl.and_r(some(at(all, k)), Bool.and(imp(nd_at(all, k), True{}), nd_at(all, k)), h)), y)
        case B.Smelter{}:
          y
        case B.Conveyor{}:
          y
        case B.Titanium{}:
          y
        case B.Armored{}:
          y
        case B.Plastanium{}:
          y
        case B.Junction{}:
          y
        case B.Bridge{}:
          y
        case B.Phase{}:
          y
        case B.Sorter{}:
          y
        case B.Inverted{}:
          y
        case B.Router{}:
          y
        case B.Distributor{}:
          y
        case B.Overflow{}:
          y
        case B.Underflow{}:
          y
        case B.Unloader{}:
          y
        case B.Driver{}:
          y
        case B.Void{}:
          y

def grid_nodes_ok(gs: +List<Game.Link>, +ts: +List<B.Tile>, +us: +List<B.Tile>) -> Yes(grid_ok(B.grid_nodes(gs, ts), plus(ts, us))):
  match gs:
    case Nil{}:
      {==}
    case Con{Game.Link{+x, +y}, +r}:
      grid_cons(B.find(ts, 0n, 4n+x, 4n+y), plus(ts, us), B.grid_nodes(r, ts), find_pre(ts, 0n, plus(ts, us), us, 4n+x, 4n+y, {==}), grid_nodes_ok(r, ts, us))

def drain_light(b: Bool, +x: Nat, +y: Nat, +d: Game.Rot, r: B.Drains, a: Yes(light(B.drain_extra(r)))) -> Yes(light(B.drain_extra(B.drain(b, x, y, d, r)))):
  match b r:
    case True{} B.Drains{es, vs}:
      a
    case False{} B.Drains{+es, vs}:
      Pl.and_i(Bool.not(heavy(B.outside(B.Conveyor{}, B.ahead(x, y, d, 1n), d, None{}))), light(es), outside_light(B.Conveyor{}, B.ahead(x, y, d, 1n), d, None{}, {==}), a)

def void_light(b: Bool, +x: Nat, +y: Nat, +d: Game.Rot, r: B.Drains, a: Yes(light(B.voids_of(r)))) -> Yes(light(B.voids_of(B.drain(b, x, y, d, r)))):
  match b r:
    case True{} B.Drains{es, +vs}:
      Pl.and_i(Bool.not(heavy(B.outside(B.Void{}, B.ahead(x, y, d, 1n), d, None{}))), light(vs), outside_light(B.Void{}, B.ahead(x, y, d, 1n), d, None{}, {==}), a)
    case False{} B.Drains{es, +vs}:
      Pl.and_i(Bool.not(heavy(B.outside(B.Void{}, B.ahead(x, y, d, 2n), d, None{}))), light(vs), outside_light(B.Void{}, B.ahead(x, y, d, 2n), d, None{}, {==}), a)

def drains_light(os: +List<P.Outlet>, +ts: +List<B.Tile>) -> Yes(light(B.drain_extra(B.drains(os, ts)))):
  match os:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +d}, +r}:
      drain_light(B.faces_out(B.find(ts, 0n, 4n+x, 4n+y), d), 4n+x, 4n+y, d, B.drains(r, ts), drains_light(r, ts))

def voids_light(os: +List<P.Outlet>, +ts: +List<B.Tile>) -> Yes(light(B.voids_of(B.drains(os, ts)))):
  match os:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +d}, +r}:
      void_light(B.faces_out(B.find(ts, 0n, 4n+x, 4n+y), d), 4n+x, 4n+y, d, B.drains(r, ts), voids_light(r, ts))

def backs_light(ls: +List<B.Lead>) -> Yes(light(B.backs(ls))):
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{i, e, +at, +d, q}, +r}:
      Pl.and_i(Bool.not(heavy(B.outside(B.Conveyor{}, at, d, None{}))), light(B.backs(r)), outside_light(B.Conveyor{}, at, d, None{}, {==}), backs_light(r))

# Everything outside the print.
def outer(+ins: +List<P.Inlet>, +os: +List<P.Outlet>, +ts: +List<B.Tile>) -> +List<B.Tile>:
  plus(B.extra_of(B.leads(ins, ts, B.tlen(ts))), plus(B.drain_extra(B.drains(os, ts)),
    plus(B.backs(B.grouped(B.leads_of(B.leads(ins, ts, B.tlen(ts))))), B.voids_of(B.drains(os, ts)))))

def outer_light(+ins: +List<P.Inlet>, +os: +List<P.Outlet>, +ts: +List<B.Tile>) -> Yes(light(outer(ins, os, ts))):
  +bs = {B.backs(B.grouped(B.leads_of(B.leads(ins, ts, B.tlen(ts))))) : +List<B.Tile>}
  +vs = {B.voids_of(B.drains(os, ts)) : +List<B.Tile>}
  +ds = {B.drain_extra(B.drains(os, ts)) : +List<B.Tile>}
  light_plus(B.extra_of(B.leads(ins, ts, B.tlen(ts))), plus(ds, plus(bs, vs)), extra_light(ins, ts, B.tlen(ts)),
    light_plus(ds, plus(bs, vs), drains_light(os, ts),
      light_plus(bs, vs, backs_light(B.grouped(B.leads_of(B.leads(ins, ts, B.tlen(ts))))), voids_light(os, ts))))

# ---- The tiles of the box ----

# A footprint for Place's packing law: 2x2 for a smelter, a distributor and a
# mass driver (which is larger still), one tile for the rest.
def wide(b: B.Block) -> Game.Block:
  match b:
    case B.Smelter{}:
      Game.Smelter{}
    case B.Distributor{}:
      Game.Smelter{}
    case B.Driver{}:
      Game.Smelter{}
    case o:
      Game.Conveyor{}

def shapes(ts: +List<B.Tile>) -> +List<Game.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{B.Tile{b, x, y, r, i, o, ls}, rest}:
      Game.Tile{wide(b), x, y, Game.East{}, Nil{}} <> shapes(rest)

def wide_le(b: B.Block) -> Yes(Nat.is_le(Game.size(wide(b)), B.size(b))):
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
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def lt_wider(+p: Nat, +q: Nat, +s: Nat, +r: Nat, h: Yes(Nat.is_le(s, r)), y: Yes(Nat.is_lt(p, Nat.add(q, s)))) -> Yes(Nat.is_lt(p, Nat.add(q, r))):
  A.lt_le_trans(p, Nat.add(q, s), Nat.add(q, r), y, A.add_le_add_l(q, s, r, h))

def cross_wider(+p: Nat, +s: Nat, +q: Nat, +r: Nat, +s2: Nat, +r2: Nat, h: Yes(Nat.is_le(s, s2)), g: Yes(Nat.is_le(r, r2)),
    +y: Yes(Pl.crosses(p, s, q, r))) -> Yes(level(p, s2, q, r2)):
  Pl.and_i(Nat.is_lt(p, Nat.add(q, r2)), Nat.is_lt(q, Nat.add(p, s2)),
    lt_wider(p, q, r, r2, g, Pl.and_l(Nat.is_lt(p, Nat.add(q, r)), Nat.is_lt(q, Nat.add(p, s)), y)),
    lt_wider(q, p, s, s2, h, Pl.and_r(Nat.is_lt(p, Nat.add(q, r)), Nat.is_lt(q, Nat.add(p, s)), y)))

def shape_clear(us: +List<B.Tile>, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +o: Maybe<&2, Game.Link>, +ls: +List<Game.Link>,
    +e: Yes(B.clear_of(B.shift(us), B.Tile{b, 4n+x, 4n+y, r, i, o, ls}))) ->
    Yes(Pl.apart(shapes(us), Game.Tile{wide(b), x, y, Game.East{}, Nil{}})):
  match us:
    case Nil{}:
      {==}
    case Con{B.Tile{+c, +u, +v, +ur, +ui, +uo, +ul}, +rest}:
      +s = {Game.size(wide(b)) : Nat}
      +w = {Game.size(wide(c)) : Nat}
      +far = {level(x, B.size(b), u, B.size(c)) && level(y, B.size(b), v, B.size(c)) : Bool}
      Pl.and_i(Bool.not(Bool.and(Pl.crosses(x, s, u, w), Pl.crosses(y, s, v, w))), Pl.apart(shapes(rest), Game.Tile{wide(b), x, y, Game.East{}, Nil{}}),
        Pl.not_i(Bool.and(Pl.crosses(x, s, u, w), Pl.crosses(y, s, v, w)), +z =>
          Pl.not_yes(far, Pl.and_l(Bool.not(far), B.clear_of(B.shift(rest), B.Tile{b, 4n+x, 4n+y, r, i, o, ls}), e),
            Pl.and_i(level(x, B.size(b), u, B.size(c)), level(y, B.size(b), v, B.size(c)),
              cross_wider(x, s, u, w, B.size(b), B.size(c), wide_le(b), wide_le(c), Pl.and_l(Pl.crosses(x, s, u, w), Pl.crosses(y, s, v, w), z)),
              cross_wider(y, s, v, w, B.size(b), B.size(c), wide_le(b), wide_le(c), Pl.and_r(Pl.crosses(x, s, u, w), Pl.crosses(y, s, v, w), z))))),
        shape_clear(rest, b, x, y, r, i, o, ls, Pl.and_r(Bool.not(far), B.clear_of(B.shift(rest), B.Tile{b, 4n+x, 4n+y, r, i, o, ls}), e)))

def shape_apart(ts: +List<B.Tile>, +e: Yes(B.apart(B.shift(ts)))) -> Yes(Pl.separate(shapes(ts))):
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, +r, +i, +o, +ls}, +rest}:
      Pl.and_i(Pl.apart(shapes(rest), Game.Tile{wide(b), x, y, Game.East{}, Nil{}}), Pl.separate(shapes(rest)),
        shape_clear(rest, b, x, y, r, i, B.shift_to(o), B.shift_links(ls), Pl.and_l(B.clear_of(B.shift(rest), B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(o), B.shift_links(ls)}), B.apart(B.shift(rest)), e)),
        shape_apart(rest, Pl.and_r(B.clear_of(B.shift(rest), B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(o), B.shift_links(ls)}), B.apart(B.shift(rest)), e)))

# The low and high sides of the box, by axis.
def lo(a: Pl.Axis, b: B.Bounds) -> Nat:
  match b:
    case B.Bounds{l, d, r, u}:
      Pl.pick(a, l, d)

def hi(a: Pl.Axis, b: B.Bounds) -> Nat:
  match b:
    case B.Bounds{l, d, r, u}:
      Pl.pick(a, r, u)

def lo_widen(a: Pl.Axis, b: B.Bounds, -x: Nat, -y: Nat, -s: Nat) -> {lo(a, B.widen(b, x, y, s)) == Nat.min(lo(a, b), Pl.pick(a, x, y)) : Nat}:
  match a b:
    case Pl.X{} B.Bounds{l, d, r, u}:
      {==}
    case Pl.Y{} B.Bounds{l, d, r, u}:
      {==}

def hi_widen(a: Pl.Axis, b: B.Bounds, -x: Nat, -y: Nat, -s: Nat) -> {hi(a, B.widen(b, x, y, s)) == Nat.max(hi(a, b), Nat.add(Pl.pick(a, x, y), s)) : Nat}:
  match a b:
    case Pl.X{} B.Bounds{l, d, r, u}:
      {==}
    case Pl.Y{} B.Bounds{l, d, r, u}:
      {==}

def lo_one(a: Pl.Axis, +x: Nat, +y: Nat, -s: Nat, -t: Nat) -> Yes(Nat.is_le(lo(a, B.Bounds{x, y, s, t}), Pl.pick(a, x, y))):
  match a:
    case Pl.X{}:
      A.le_refl(x)
    case Pl.Y{}:
      A.le_refl(y)

def hi_one(a: Pl.Axis, +x: Nat, +y: Nat, +s: Nat, +r: Nat, h: Yes(Nat.is_le(s, r))) ->
    Yes(Nat.is_le(Nat.add(Pl.pick(a, x, y), s), hi(a, B.Bounds{x, y, Nat.add(x, r), Nat.add(y, r)}))):
  match a:
    case Pl.X{}:
      A.add_le_add_l(x, s, r, h)
    case Pl.Y{}:
      A.add_le_add_l(y, s, r, h)

def box_floor(ts: +List<B.Tile>, +a: Pl.Axis) -> Yes(Pl.floor(shapes(ts), a, lo(a, B.bounds(ts)))):
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, r, i, o, ls}, Nil{}}:
      Pl.and_i(Nat.is_le(lo(a, B.Bounds{x, y, Nat.add(x, B.size(b)), Nat.add(y, B.size(b))}), Pl.pick(a, x, y)), True{},
        lo_one(a, x, y, Nat.add(x, B.size(b)), Nat.add(y, B.size(b))), {==})
    case Con{B.Tile{+b, +x, +y, r, i, o, ls}, Con{+u, +us}}:
      +c = {B.bounds(u <> us) : B.Bounds}
      %Equal.sym(Nat, lo(a, B.widen(c, x, y, B.size(b))), Nat.min(lo(a, c), Pl.pick(a, x, y)), lo_widen(a, c, x, y, B.size(b))) :
        {Bool.and(Nat.is_le(_, Pl.pick(a, x, y)), Pl.floor(shapes(u <> us), a, _)) == True{} : Bool}
      Pl.and_i(Nat.is_le(Nat.min(lo(a, c), Pl.pick(a, x, y)), Pl.pick(a, x, y)), Pl.floor(shapes(u <> us), a, Nat.min(lo(a, c), Pl.pick(a, x, y))),
        Pl.min_le_r(lo(a, c), Pl.pick(a, x, y)),
        Pl.floor_down(shapes(u <> us), a, Nat.min(lo(a, c), Pl.pick(a, x, y)), lo(a, c), Pl.min_le_l(lo(a, c), Pl.pick(a, x, y)), box_floor(u <> us, a)))

def box_roof(ts: +List<B.Tile>, +a: Pl.Axis) -> Yes(Pl.roof(shapes(ts), a, hi(a, B.bounds(ts)))):
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, r, i, o, ls}, Nil{}}:
      Pl.and_i(Nat.is_le(Nat.add(Pl.pick(a, x, y), Game.size(wide(b))), hi(a, B.Bounds{x, y, Nat.add(x, B.size(b)), Nat.add(y, B.size(b))})), True{},
        hi_one(a, x, y, Game.size(wide(b)), B.size(b), wide_le(b)), {==})
    case Con{B.Tile{+b, +x, +y, r, i, o, ls}, Con{+u, +us}}:
      +c = {B.bounds(u <> us) : B.Bounds}
      +e = {Nat.add(Pl.pick(a, x, y), B.size(b)) : Nat}
      %Equal.sym(Nat, hi(a, B.widen(c, x, y, B.size(b))), Nat.max(hi(a, c), e), hi_widen(a, c, x, y, B.size(b))) :
        {Bool.and(Nat.is_le(Nat.add(Pl.pick(a, x, y), Game.size(wide(b))), _), Pl.roof(shapes(u <> us), a, _)) == True{} : Bool}
      Pl.and_i(Nat.is_le(Nat.add(Pl.pick(a, x, y), Game.size(wide(b))), Nat.max(hi(a, c), e)), Pl.roof(shapes(u <> us), a, Nat.max(hi(a, c), e)),
        A.le_trans(Nat.add(Pl.pick(a, x, y), Game.size(wide(b))), e, Nat.max(hi(a, c), e),
          A.add_le_add_l(Pl.pick(a, x, y), Game.size(wide(b)), B.size(b), wide_le(b)), Pl.max_ge_r(hi(a, c), e)),
        Pl.roof_up(shapes(u <> us), a, hi(a, c), Nat.max(hi(a, c), e), Pl.max_ge_l(hi(a, c), e), box_roof(u <> us, a)))

def sub_le_l(+a: Nat, +b: Nat, +c: Nat, y: Yes(Nat.is_le(a, b))) -> Yes(Nat.is_le(Nat.sub(a, c), Nat.sub(b, c))):
  match a b c:
    case 0n +b +c:
      A.zero_le(Nat.sub(b, c))
    case 1n+p 0n +c:
      Empty.absurd(Yes(Nat.is_le(Nat.sub(1n+p, c), Nat.sub(0n, c))), A.false_true(y))
    case 1n+p 1n+q 0n:
      y
    case 1n++p 1n++q 1n++r:
      sub_le_l(p, q, r, y)

def sub_le_r(+a: Nat, +b: Nat, +c: Nat, y: Yes(Nat.is_le(b, c))) -> Yes(Nat.is_le(Nat.sub(a, c), Nat.sub(a, b))):
  match a b c:
    case 0n +b +c:
      {==}
    case 1n++p 0n +c:
      Pl.sub_le(1n+p, c)
    case 1n+p 1n+q 0n:
      Empty.absurd(Yes(Nat.is_le(1n+p, Nat.sub(p, q))), A.false_true(y))
    case 1n++p 1n++q 1n++r:
      sub_le_r(p, q, r, y)

def low_ge(+gs: +List<Game.Tile>, +a: Pl.Axis, +d: Nat, +f: Yes(Pl.floor(gs, a, d)), t: Pl.LowTouch(gs, a, Pl.low(gs, a))) -> Yes(Nat.is_le(d, Pl.low(gs, a))):
  (u, m, e) = t
  %e : {Nat.is_le(d, _) == True{} : Bool}
  Pl.floor_at(gs, a, d, u, f, m)

def low_go(+gs: +List<Game.Tile>, +a: Pl.Axis, +d: Nat, +f: Yes(Pl.floor(gs, a, d)), y: Yes(Pl.filled(gs))) -> Yes(Nat.is_le(d, Pl.low(gs, a))):
  low_ge(gs, a, d, f, Pl.low_touch(gs, a, y))

def tiled(ts: +List<B.Tile>) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{t, r}:
      True{}

def low_box(ts: +List<B.Tile>, +a: Pl.Axis, +n: Yes(tiled(ts))) -> Yes(Nat.is_le(lo(a, B.bounds(ts)), Pl.low(shapes(ts), a))):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(Nat.is_le(lo(a, B.bounds(Nil{})), Pl.low(Nil{}, a))), A.false_true(n))
    case Con{B.Tile{+b, +x, +y, +r, +i, +o, +ls}, +rest}:
      low_go(shapes(B.Tile{b, x, y, r, i, o, ls} <> rest), a, lo(a, B.bounds(B.Tile{b, x, y, r, i, o, ls} <> rest)),
        box_floor(B.Tile{b, x, y, r, i, o, ls} <> rest, a), {==})

def wide_side(+a: Pl.Axis, +b: B.Bounds) -> Nat:
  Nat.sub(hi(a, b), lo(a, b))

def span_box(+ts: +List<B.Tile>, +a: Pl.Axis, +n: Yes(tiled(ts))) -> Yes(Nat.is_le(Pl.span(shapes(ts), a), wide_side(a, B.bounds(ts)))):
  A.le_trans(Pl.span(shapes(ts), a), Nat.sub(hi(a, B.bounds(ts)), Pl.low(shapes(ts), a)), wide_side(a, B.bounds(ts)),
    sub_le_l(Pl.high(shapes(ts), a), hi(a, B.bounds(ts)), Pl.low(shapes(ts), a), Pl.high_least(shapes(ts), a, hi(a, B.bounds(ts)), box_roof(ts, a))),
    sub_le_r(hi(a, B.bounds(ts)), lo(a, B.bounds(ts)), Pl.low(shapes(ts), a), low_box(ts, a, n)))

# The area of a tight box.
def area_of(b: B.Bounds) -> Nat:
  match b:
    case B.Bounds{left, bottom, right, top}:
      Nat.mul(Nat.sub(right, left), Nat.sub(top, bottom))

def area_sides(b: B.Bounds) -> {Nat.mul(wide_side(Pl.X{}, b), wide_side(Pl.Y{}, b)) == area_of(b) : Nat}:
  match b:
    case B.Bounds{l, d, r, u}:
      {==}

def packed_box(+ts: +List<B.Tile>, +n: Yes(tiled(ts)), +e: Yes(B.apart(B.shift(ts)))) -> Yes(Nat.is_le(Pl.area_sum(shapes(ts)), area_of(B.bounds(ts)))):
  %area_sides(B.bounds(ts)) : {Nat.is_le(Pl.area_sum(shapes(ts)), _) == True{} : Bool}
  A.le_trans(Pl.area_sum(shapes(ts)), Nat.mul(Pl.span(shapes(ts), Pl.X{}), Pl.span(shapes(ts), Pl.Y{})),
    Nat.mul(wide_side(Pl.X{}, B.bounds(ts)), wide_side(Pl.Y{}, B.bounds(ts))),
    Pl.packed(shapes(ts), shape_apart(ts, e)),
    A.mul_le_mul(Pl.span(shapes(ts), Pl.X{}), wide_side(Pl.X{}, B.bounds(ts)), Pl.span(shapes(ts), Pl.Y{}), wide_side(Pl.Y{}, B.bounds(ts)),
      span_box(ts, Pl.X{}, n), span_box(ts, Pl.Y{}, n)))

# ---- Smelters, ports and nodes share the box ----

# The tiles a port block takes: four for a distributor (or a mass driver), one otherwise.
def tiles4(t: B.Tile) -> Nat:
  match t:
    case B.Tile{+b, x, y, r, i, o, ls}:
      Nat.mul(Game.size(wide(b)), Game.size(wide(b)))

def goes_in(ins: +List<P.Inlet>, +t: B.Tile) -> Bool:
  match ins:
    case Nil{}:
      False{}
    case Con{P.Inlet{x, y, d, i, q}, r}:
      Bool.or(B.covers(t, x, y), goes_in(r, t))

def goes_out(os: +List<P.Outlet>, +t: B.Tile) -> Bool:
  match os:
    case Nil{}:
      False{}
    case Con{P.Outlet{x, y, d}, r}:
      Bool.or(B.covers(t, x, y), goes_out(r, t))

# A block that is neither smelter nor node, under an inlet or an outlet.
def is_used(+ins: +List<P.Inlet>, +os: +List<P.Outlet>, +t: B.Tile) -> Bool:
  Bool.and(B.is_port(B.block_of(t)), Bool.or(goes_in(ins, t), goes_out(os, t)))

def held_in(ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{+t, r}:
      Nat.add(F.gate(is_used(ins, os, t), tiles4(t)), held_in(r, ins, os))

# The tiles that the ports of a design take.
def held(d: B.Design) -> Nat:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, os, grid}:
      held_in(tiles, ins, os)

def ovens4(ts: +List<B.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(Nat.mul(4n, bit(sm(t))), ovens4(r))

def gate_le(b: Bool, +n: Nat) -> Yes(Nat.is_le(F.gate(b, n), n)):
  match b:
    case True{}:
      A.le_refl(n)
    case False{}:
      A.zero_le(n)

def share_one(b: B.Block, -x: Nat, -y: Nat, -r: Game.Rot, -i: Maybe<&2, M.Item>, -o: Maybe<&2, Game.Link>, -ls: +List<Game.Link>, u: Bool) ->
    Yes(Nat.is_le(Nat.add(Nat.mul(4n, bit(smelts(b))), Nat.add(F.gate(Bool.and(B.is_port(b), u), tiles4(B.Tile{b, x, y, r, i, o, ls})), bit(B.is_node(b)))),
      Nat.mul(Pl.extent(Game.Tile{wide(b), x, y, Game.East{}, Nil{}}), Pl.extent(Game.Tile{wide(b), x, y, Game.East{}, Nil{}})))):
  match b u:
    case B.Smelter{} True{}:
      {==}
    case B.Smelter{} False{}:
      {==}
    case B.Node{} True{}:
      {==}
    case B.Node{} False{}:
      {==}
    case B.Conveyor{} True{}:
      {==}
    case B.Conveyor{} False{}:
      {==}
    case B.Titanium{} True{}:
      {==}
    case B.Titanium{} False{}:
      {==}
    case B.Armored{} True{}:
      {==}
    case B.Armored{} False{}:
      {==}
    case B.Plastanium{} True{}:
      {==}
    case B.Plastanium{} False{}:
      {==}
    case B.Junction{} True{}:
      {==}
    case B.Junction{} False{}:
      {==}
    case B.Bridge{} True{}:
      {==}
    case B.Bridge{} False{}:
      {==}
    case B.Phase{} True{}:
      {==}
    case B.Phase{} False{}:
      {==}
    case B.Sorter{} True{}:
      {==}
    case B.Sorter{} False{}:
      {==}
    case B.Inverted{} True{}:
      {==}
    case B.Inverted{} False{}:
      {==}
    case B.Router{} True{}:
      {==}
    case B.Router{} False{}:
      {==}
    case B.Distributor{} True{}:
      {==}
    case B.Distributor{} False{}:
      {==}
    case B.Overflow{} True{}:
      {==}
    case B.Overflow{} False{}:
      {==}
    case B.Underflow{} True{}:
      {==}
    case B.Underflow{} False{}:
      {==}
    case B.Unloader{} True{}:
      {==}
    case B.Unloader{} False{}:
      {==}
    case B.Driver{} True{}:
      {==}
    case B.Driver{} False{}:
      {==}
    case B.Void{} True{}:
      {==}
    case B.Void{} False{}:
      {==}

def three_swap(+a: Nat, +b: Nat, +c: Nat, +x: Nat, +y: Nat, +z: Nat) ->
    {Nat.add(Nat.add(a, Nat.add(b, c)), Nat.add(x, Nat.add(y, z))) == Nat.add(Nat.add(a, x), Nat.add(Nat.add(b, y), Nat.add(c, z))) : Nat}:
  %Pl.swap4(b, c, y, z) : {Nat.add(Nat.add(a, Nat.add(b, c)), Nat.add(x, Nat.add(y, z))) == Nat.add(Nat.add(a, x), _) : Nat}
  Pl.swap4(a, Nat.add(b, c), x, Nat.add(y, z))

def shares(ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>) ->
    Yes(Nat.is_le(Nat.add(ovens4(ts), Nat.add(held_in(ts, ins, os), nodes(ts))), Pl.area_sum(shapes(ts)))):
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, +r, +i, +o, +ls}, +rest}:
      +t = {B.Tile{b, x, y, r, i, o, ls} : B.Tile}
      +g = {Game.Tile{wide(b), x, y, Game.East{}, Nil{}} : Game.Tile}
      %three_swap(Nat.mul(4n, bit(sm(t))), F.gate(is_used(ins, os, t), tiles4(t)), bit(nd(t)), ovens4(rest), held_in(rest, ins, os), nodes(rest)) :
        {Nat.is_le(_, Nat.add(Nat.mul(Pl.extent(g), Pl.extent(g)), Pl.area_sum(shapes(rest)))) == True{} : Bool}
      A.add_le_add(Nat.add(Nat.mul(4n, bit(sm(t))), Nat.add(F.gate(is_used(ins, os, t), tiles4(t)), bit(nd(t)))), Nat.mul(Pl.extent(g), Pl.extent(g)),
        Nat.add(ovens4(rest), Nat.add(held_in(rest, ins, os), nodes(rest))), Pl.area_sum(shapes(rest)),
        share_one(b, x, y, r, i, o, ls, Bool.or(goes_in(ins, t), goes_out(os, t))), shares(rest, ins, os))

# ---- From the site back to the print ----

def lights_dark(us: +List<B.Tile>, +k: Nat, +on: +List<Bool>, +a: Yes(light(us))) -> {lights(us, k, on) == 0n : Nat}:
  match us:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %Equal.sym(Bool, Bool.and(B.bool_at(on, k), sm(t)), False{}, Pl.refute(Bool.and(B.bool_at(on, k), sm(t)), y =>
        Pl.not_yes(heavy(t), Pl.and_l(Bool.not(heavy(t)), light(r), a), or_l(sm(t), nd(t), Pl.and_r(B.bool_at(on, k), sm(t), y))))) :
        {Nat.add(bit(_), lights(r, 1n+k, on)) == 0n : Nat}
      lights_dark(r, 1n+k, on, Pl.and_r(Bool.not(heavy(t)), light(r), a))

def bit_and(a: Bool, +b: Bool) -> Yes(Nat.is_le(bit(Bool.and(a, b)), bit(b))):
  match a:
    case True{}:
      A.le_refl(bit(b))
    case False{}:
      A.zero_le(bit(b))

def lights4(ts: +List<B.Tile>, +us: +List<B.Tile>, +k: Nat, +on: +List<Bool>, +a: Yes(light(us))) ->
    Yes(Nat.is_le(Nat.mul(4n, lights(plus(ts, us), k, on)), ovens4(ts))):
  match ts:
    case Nil{}:
      %Equal.sym(Nat, lights(us, k, on), 0n, lights_dark(us, k, on, a)) : {Nat.is_le(Nat.mul(4n, _), 0n) == True{} : Bool}
      {==}
    case Con{+t, +r}:
      +l = {bit(Bool.and(B.bool_at(on, k), sm(t))) : Nat}
      %Equal.sym(Nat, Nat.mul(4n, Nat.add(l, lights(plus(r, us), 1n+k, on))), Nat.add(Nat.mul(4n, l), Nat.mul(4n, lights(plus(r, us), 1n+k, on))),
        A.mul_add(4n, l, lights(plus(r, us), 1n+k, on))) : {Nat.is_le(_, Nat.add(Nat.mul(4n, bit(sm(t))), ovens4(r))) == True{} : Bool}
      A.add_le_add(Nat.mul(4n, l), Nat.mul(4n, bit(sm(t))), Nat.mul(4n, lights(plus(r, us), 1n+k, on)), ovens4(r),
        A.mul_le_mul_l(4n, l, bit(sm(t)), bit_and(B.bool_at(on, k), sm(t))), lights4(r, us, 1n+k, on, a))

def clear_pre(ts: +List<B.Tile>, +us: +List<B.Tile>, +p: B.Tile, +e: Yes(B.clear_of(plus(ts, us), p))) -> Yes(B.clear_of(ts, p)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      Pl.and_i(Bool.not(B.overlap(p, t)), B.clear_of(r, p), Pl.and_l(Bool.not(B.overlap(p, t)), B.clear_of(plus(r, us), p), e),
        clear_pre(r, us, p, Pl.and_r(Bool.not(B.overlap(p, t)), B.clear_of(plus(r, us), p), e)))

def apart_pre(ts: +List<B.Tile>, +us: +List<B.Tile>, +e: Yes(B.apart(plus(ts, us)))) -> Yes(B.apart(ts)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      Pl.and_i(B.clear_of(r, t), B.apart(r), clear_pre(r, us, t, Pl.and_l(B.clear_of(plus(r, us), t), B.apart(plus(r, us)), e)),
        apart_pre(r, us, Pl.and_r(B.clear_of(plus(r, us), t), B.apart(plus(r, us)), e)))

def nodes_shift(ts: +List<B.Tile>) -> {nodes(B.shift(ts)) == nodes(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, x, y, r, i, o, ls}, +rest}:
      Equal.cong(Nat, Nat, z => Nat.add(bit(B.is_node(b)), z), nodes(B.shift(rest)), nodes(rest), nodes_shift(rest))

def ovens_shift(ts: +List<B.Tile>) -> {ovens4(B.shift(ts)) == ovens4(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, x, y, r, i, o, ls}, +rest}:
      Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(4n, bit(smelts(b))), z), ovens4(B.shift(rest)), ovens4(rest), ovens_shift(rest))

# The places of a site: the print's own first.
def ground(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>) -> +List<B.Tile>:
  plus(B.shift(tiles), outer(ins, os, B.shift(tiles)))

def lit_up(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>) -> Nat:
  lights(ground(tiles, ins, os), 0n, current(ground(tiles, ins, os), B.grid_nodes(grid, B.shift(tiles)),
    B.grid_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles))))))

def powered_lit(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>) ->
    Yes(Nat.is_le(powered(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), lit_up(tiles, ins, os, grid))):
  +pl = {ground(tiles, ins, os) : +List<B.Tile>}
  +on = {current(pl, B.grid_nodes(grid, B.shift(tiles)), B.grid_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles))))) : +List<Bool>}
  %ovens_parts(pl, 0n, pl, M.Nominal{}, on, Nil{}) :
    {Nat.is_le(powered(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), _) == True{} : Bool}
  %lit_is(B.trays(B.has_tray(pl), B.parts(pl, 0n, pl, M.Nominal{}, on, Nil{}), pl, Nil{})) :
    {Nat.is_le(_, ovens(B.parts(pl, 0n, pl, M.Nominal{}, on, Nil{}))) == True{} : Bool}
  ovens_trays(B.has_tray(pl), B.parts(pl, 0n, pl, M.Nominal{}, on, Nil{}), pl, Nil{})

def poles_up(+m: Nat, +l: Nat, +n: Nat, h: Yes(Nat.is_le(m, l)), y: Yes(Nat.is_le(1n+l, Nat.mul(n, 14n)))) -> Yes(Nat.is_le(F.poles(m), n)):
  poles_of(m, n, A.le_trans(1n+m, 1n+l, Nat.mul(n, 14n), h, y))

def smelt_some(ts: +List<B.Tile>, y: Yes(Nat.is_lt(0n, B.smelters(ts)))) -> Yes(tiled(ts)):
  match ts:
    case Nil{}:
      y
    case Con{t, r}:
      {==}

def one_le(n: Nat, y: Yes(Nat.is_lt(0n, n))) -> Yes(Nat.is_le(1n, n)):
  match n:
    case 0n:
      y
    case 1n++p:
      A.zero_le(p)

# The tiles of the smelters, of the ports, and of the nodes they need.
def box_room(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>,
    +a: Yes(B.apart(ground(tiles, ins, os))), +t: Yes(tiled(tiles)),
    +m: Yes(Nat.is_lt(0n, powered(B.Design{B.Layout{w, h, tiles}, ins, os, grid})))) ->
    Yes(Nat.is_le(F.ports_with(powered(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), held_in(tiles, ins, os)), area_of(B.bounds(tiles)))):
  +ts = {B.shift(tiles) : +List<B.Tile>}
  +us = {outer(ins, os, ts) : +List<B.Tile>}
  +ns = {B.grid_nodes(grid, ts) : +List<Nat>}
  +own = {B.grid_of(B.leads(ins, ts, B.tlen(ts))) : +List<Nat>}
  +p = {powered(B.Design{B.Layout{w, h, tiles}, ins, os, grid}) : Nat}
  +l = {lit_up(tiles, ins, os, grid) : Nat}
  +pl = {powered_lit(w, h, tiles, ins, os, grid) : Yes(Nat.is_le(p, l))}
  +dark = {outer_light(ins, os, ts) : Yes(light(us))}
  A.le_trans(F.ports_with(p, held_in(tiles, ins, os)), Nat.add(ovens4(tiles), Nat.add(held_in(tiles, ins, os), nodes(tiles))), area_of(B.bounds(tiles)),
    A.add_le_add(Nat.mul(4n, p), ovens4(tiles), Nat.add(held_in(tiles, ins, os), F.poles(p)), Nat.add(held_in(tiles, ins, os), nodes(tiles)),
      (%ovens_shift(tiles) : {Nat.is_le(Nat.mul(4n, p), _) == True{} : Bool}
       A.le_trans(Nat.mul(4n, p), Nat.mul(4n, l), ovens4(ts), A.mul_le_mul_l(4n, p, l, pl), lights4(ts, us, 0n, current(plus(ts, us), ns, own), dark))),
      A.add_le_add_l(held_in(tiles, ins, os), F.poles(p), nodes(tiles),
        (%nodes_shift(tiles) : {Nat.is_le(F.poles(p), _) == True{} : Bool}
         %nodes_plus(ts, us, dark) : {Nat.is_le(F.poles(p), _) == True{} : Bool}
         poles_up(p, l, nodes(plus(ts, us)), pl, reach_most(plus(ts, us), ns, own, a, grid_nodes_ok(grid, ts, us),
           own_light(ins, ts, B.tlen(ts), us, dark, A.le_refl(B.tlen(ts))), one_le(l, A.lt_le_trans(0n, p, l, m, pl))))))),
    A.le_trans(Nat.add(ovens4(tiles), Nat.add(held_in(tiles, ins, os), nodes(tiles))), Pl.area_sum(shapes(tiles)), area_of(B.bounds(tiles)),
      shares(tiles, ins, os), packed_box(tiles, t, apart_pre(ts, us, a))))

# ---- Finding the port blocks ----

def Found(-all: +List<B.Tile>, s: Maybe<&2, B.Spot>, -x: Nat, -y: Nat) -> Type:
  match s:
    case None{}:
      Unit
    case Some{B.Spot{k, t}}:
      {at(all, k) == Some{t} : Maybe<&2, B.Tile>} & Yes(B.covers(t, x, y))

def found_hit(c: Bool, -all: +List<B.Tile>, -k: Nat, -t: B.Tile, -x: Nat, -y: Nat, -rest: Unit -> Maybe<&2, B.Spot>,
    e: {at(all, k) == Some{t} : Maybe<&2, B.Tile>}, h: {B.covers(t, x, y) == c : Bool}, r: Found(all, rest(Unit{}), x, y)) ->
    Found(all, B.hit(c, k, t, rest), x, y):
  match c:
    case True{}:
      (e, h)
    case False{}:
      r

def found(ts: +List<B.Tile>, +k: Nat, +all: +List<B.Tile>, +x: Nat, +y: Nat, +e: {from(all, k) == ts : +List<B.Tile>}) ->
    Found(all, B.find(ts, k, x, y), x, y):
  match ts:
    case Nil{}:
      Unit{}
    case Con{+t, +r}:
      found_hit(B.covers(t, x, y), all, k, t, x, y, u => B.find(r, 1n+k, x, y), here(all, k, t, r, e), {==},
        found(r, 1n+k, all, x, y, next(all, k, t, r, e)))

# A port at x, y on side d stands on block number i, the tile t.
def Stand(-ts: +List<B.Tile>, -b: B.Bounds, -x: Nat, -y: Nat, -d: Game.Rot) -> Type:
  &i: Nat -> (&t: B.Tile -> ({at(ts, i) == Some{t} : Maybe<&2, B.Tile>} & (Yes(B.covers(t, x, y)) & (Yes(B.is_port(B.block_of(t))) &
    (Yes(B.looks_out(b, x, y, d)) & {B.find(ts, 0n, x, y) == Some{B.Spot{i, t}} : Maybe<&2, B.Spot>})))))

def stand_in(s: Maybe<&2, B.Spot>, -ts: +List<B.Tile>, +b: B.Bounds, +x: Nat, +y: Nat, +d: Game.Rot, +i: M.Item, +q: Rate.Rate,
    e: {B.find(ts, 0n, x, y) == s : Maybe<&2, B.Spot>}, f: Found(ts, s, x, y), +ok: Yes(B.inlet_at(s, b, x, y, d, i, q))) -> Stand(ts, b, x, y, d):
  match s:
    case None{}:
      Empty.absurd(Stand(ts, b, x, y, d), A.false_true(ok))
    case Some{B.Spot{k, B.Tile{+c, u, v, r, set, o, ls}}}:
      (a, w) = f
      (k, (B.Tile{c, u, v, r, set, o, ls}, (a, (w, (Pl.and_l(B.is_port(c), B.looks_out(b, x, y, d) && (B.is_input(i) && Rate.is_le(q, B.carries(c))), ok),
        (Pl.and_l(B.looks_out(b, x, y, d), B.is_input(i) && Rate.is_le(q, B.carries(c)),
          Pl.and_r(B.is_port(c), B.looks_out(b, x, y, d) && (B.is_input(i) && Rate.is_le(q, B.carries(c))), ok)), e))))))

def stand_out(s: Maybe<&2, B.Spot>, -ts: +List<B.Tile>, +b: B.Bounds, +x: Nat, +y: Nat, +d: Game.Rot,
    e: {B.find(ts, 0n, x, y) == s : Maybe<&2, B.Spot>}, f: Found(ts, s, x, y), +ok: Yes(B.outlet_at(s, b, x, y, d))) -> Stand(ts, b, x, y, d):
  match s:
    case None{}:
      Empty.absurd(Stand(ts, b, x, y, d), A.false_true(ok))
    case Some{B.Spot{k, B.Tile{+c, u, v, +r, set, o, ls}}}:
      (a, w) = f
      (k, (B.Tile{c, u, v, r, set, o, ls}, (a, (w, (Pl.and_l(B.is_port(c), B.looks_out(b, x, y, d) && (Bool.not(B.is_belt(c)) || P.same_rot(r, d)), ok),
        (Pl.and_l(B.looks_out(b, x, y, d), Bool.not(B.is_belt(c)) || P.same_rot(r, d),
          Pl.and_r(B.is_port(c), B.looks_out(b, x, y, d) && (Bool.not(B.is_belt(c)) || P.same_rot(r, d)), ok)), e))))))

def HasIn(-p: P.Inlet, ins: +List<P.Inlet>) -> Type:
  match ins:
    case Nil{}:
      Empty
    case Con{u, r}:
      {p == u : P.Inlet} | HasIn(p, r)

def item_in(p: P.Inlet) -> M.Item:
  match p:
    case P.Inlet{x, y, d, i, q}:
      i

def Picked(-ins: +List<P.Inlet>, -item: M.Item) -> Type:
  &p: P.Inlet -> (HasIn(p, ins) & Yes(M.same_item(item_in(p), item)))

def picked_more(-u: P.Inlet, -r: +List<P.Inlet>, -item: M.Item, p: Picked(r, item)) -> Picked(u <> r, item):
  (v, w) = p
  (m, e) = w
  (v, (Inr{m}, e))

def pick_go(c: Bool, +x: Nat, +y: Nat, +d: Game.Rot, +i: M.Item, +q: Rate.Rate, -r: +List<P.Inlet>, -item: M.Item, -n: Nat,
    e: {M.same_item(i, item) == c : Bool}, y1: Yes(Nat.is_lt(0n, Nat.add(M.ones(c), n))), f: Yes(Nat.is_lt(0n, n)) -> Picked(r, item)) ->
    Picked(P.Inlet{x, y, d, i, q} <> r, item):
  match c:
    case True{}:
      (P.Inlet{x, y, d, i, q}, (Inl{{==}}, e))
    case False{}:
      picked_more(P.Inlet{x, y, d, i, q}, r, item, f(y1))

def pick(ins: +List<P.Inlet>, +item: M.Item, y: Yes(Nat.is_lt(0n, B.inlets_of(ins, item)))) -> Picked(ins, item):
  match ins:
    case Nil{}:
      Empty.absurd(Picked(Nil{}, item), A.false_true(y))
    case Con{P.Inlet{+x, +z, +d, +i, +q}, +r}:
      pick_go(M.same_item(i, item), x, z, d, i, q, r, item, B.inlets_of(r, item), {==}, y, w => pick(r, item, w))

def minimal_some(n: Nat, -q: Rate.Rate, y: Yes(B.minimal(n, q))) -> Yes(Nat.is_lt(0n, n)):
  match n:
    case 0n:
      y
    case 1n+p:
      {==}

def in_ok1(+p: P.Inlet, +ts: +List<B.Tile>, +b: B.Bounds) -> Bool:
  match p:
    case P.Inlet{+x, +y, d, i, q}:
      B.inlet_at(B.find(ts, 0n, x, y), b, x, y, d, i, q)

def in_ok(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +b: B.Bounds, +p: P.Inlet, m: HasIn(p, ins), +ok: Yes(B.inlets_ok(ins, ts, b))) -> Yes(in_ok1(p, ts, b)):
  match ins:
    case Nil{}:
      Empty.absurd(Yes(in_ok1(p, ts, b)), m)
    case Con{P.Inlet{+x, +y, +d, +i, +q}, +r}:
      match m:
        case Inl{e}:
          fro(in_ok1(p, ts, b), in_ok1(P.Inlet{x, y, d, i, q}, ts, b), Equal.cong(P.Inlet, Bool, v => in_ok1(v, ts, b), p, P.Inlet{x, y, d, i, q}, e),
            Pl.and_l(B.inlet_at(B.find(ts, 0n, x, y), b, x, y, d, i, q), B.inlets_ok(r, ts, b), ok))
        case Inr{n}:
          in_ok(r, ts, b, p, n, Pl.and_r(B.inlet_at(B.find(ts, 0n, x, y), b, x, y, d, i, q), B.inlets_ok(r, ts, b), ok))

def over(+t: B.Tile, p: P.Inlet) -> Bool:
  match p:
    case P.Inlet{x, y, d, i, q}:
      B.covers(t, x, y)

def goes_in_i(ins: +List<P.Inlet>, +t: B.Tile, +p: P.Inlet, m: HasIn(p, ins), c: Yes(over(t, p))) -> Yes(goes_in(ins, t)):
  match ins:
    case Nil{}:
      Empty.absurd(Yes(False{}), m)
    case Con{P.Inlet{+x, +y, +d, +i, +q}, +r}:
      match m:
        case Inl{e}:
          or_l(B.covers(t, x, y), goes_in(r, t), to(over(t, p), B.covers(t, x, y), Equal.cong(P.Inlet, Bool, v => over(t, v), p, P.Inlet{x, y, d, i, q}, e), c))
        case Inr{n}:
          or_r(B.covers(t, x, y), goes_in(r, t), goes_in_i(r, t, p, n, c))

# ---- Counting the tiles of the ports ----

def used_of(m: Maybe<&2, B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{+t}:
      is_used(ins, os, t)

def used_i(+ts: +List<B.Tile>, +i: Nat, +t: B.Tile, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, e: {at(ts, i) == Some{t} : Maybe<&2, B.Tile>},
    y: Yes(is_used(ins, os, t))) -> Yes(used_of(at(ts, i), ins, os)):
  fro(used_of(at(ts, i), ins, os), is_used(ins, os, t), Equal.cong(Maybe<&2, B.Tile>, Bool, m => used_of(m, ins, os), at(ts, i), Some{t}, e), y)

def tiles4_pos(t: B.Tile) -> Yes(Nat.is_le(1n, tiles4(t))):
  match t:
    case B.Tile{b, x, y, r, i, o, ls}:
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
          {==}
        case B.Inverted{}:
          {==}
        case B.Router{}:
          {==}
        case B.Distributor{}:
          {==}
        case B.Overflow{}:
          {==}
        case B.Underflow{}:
          {==}
        case B.Unloader{}:
          {==}
        case B.Driver{}:
          {==}
        case B.Void{}:
          {==}

def gate_ge(b: Bool, -n: Nat, -x: Nat, y: Yes(b), h: Yes(Nat.is_le(n, x))) -> Yes(Nat.is_le(n, F.gate(b, x))):
  match b:
    case True{}:
      h
    case False{}:
      Empty.absurd(Yes(Nat.is_le(n, 0n)), A.false_true(y))

def held_one(ts: +List<B.Tile>, i: Nat, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, h: Yes(used_of(at(ts, i), ins, os))) -> Yes(Nat.is_le(1n, held_in(ts, ins, os))):
  match ts i:
    case Nil{} _:
      h
    case Con{+t, +r} 0n:
      le_sum(F.gate(is_used(ins, os, t), tiles4(t)), held_in(r, ins, os), 1n, Inl{gate_ge(is_used(ins, os, t), 1n, tiles4(t), h, tiles4_pos(t))})
    case Con{+t, +r} 1n+p:
      le_sum(F.gate(is_used(ins, os, t), tiles4(t)), held_in(r, ins, os), 1n, Inr{held_one(r, p, ins, os, h)})

def held_two(ts: +List<B.Tile>, i: Nat, j: Nat, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, n: Yes(Bool.not(Nat.is_eq(i, j))),
    h: Yes(used_of(at(ts, i), ins, os)), g: Yes(used_of(at(ts, j), ins, os))) -> Yes(Nat.is_le(2n, held_in(ts, ins, os))):
  match ts i j:
    case Nil{} _ _:
      Empty.absurd(Yes(Nat.is_le(2n, 0n)), A.false_true(h))
    case Con{+t, +r} 0n 0n:
      Empty.absurd(Yes(Nat.is_le(2n, held_in(t <> r, ins, os))), A.false_true(n))
    case Con{+t, +r} 0n 1n+q:
      A.add_le_add(1n, F.gate(is_used(ins, os, t), tiles4(t)), 1n, held_in(r, ins, os), gate_ge(is_used(ins, os, t), 1n, tiles4(t), h, tiles4_pos(t)), held_one(r, q, ins, os, g))
    case Con{+t, +r} 1n+p 0n:
      A.add_le_add(1n, F.gate(is_used(ins, os, t), tiles4(t)), 1n, held_in(r, ins, os), gate_ge(is_used(ins, os, t), 1n, tiles4(t), g, tiles4_pos(t)), held_one(r, p, ins, os, h))
    case Con{+t, +r} 1n+p 1n+q:
      le_sum(F.gate(is_used(ins, os, t), tiles4(t)), held_in(r, ins, os), 2n, Inr{held_two(r, p, q, ins, os, n, h, g)})

def held_three(ts: +List<B.Tile>, i: Nat, j: Nat, k: Nat, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, a: Yes(Bool.not(Nat.is_eq(i, j))),
    b: Yes(Bool.not(Nat.is_eq(i, k))), c: Yes(Bool.not(Nat.is_eq(j, k))),
    h: Yes(used_of(at(ts, i), ins, os)), g: Yes(used_of(at(ts, j), ins, os)), l: Yes(used_of(at(ts, k), ins, os))) -> Yes(Nat.is_le(3n, held_in(ts, ins, os))):
  match ts i j k:
    case Nil{} _ _ _:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(h))
    case Con{+t, +r} 0n 0n 0n:
      Empty.absurd(Yes(Nat.is_le(3n, held_in(t <> r, ins, os))), A.false_true(a))
    case Con{+t, +r} 0n 0n 1n+v:
      Empty.absurd(Yes(Nat.is_le(3n, held_in(t <> r, ins, os))), A.false_true(a))
    case Con{+t, +r} 0n 1n+u 0n:
      Empty.absurd(Yes(Nat.is_le(3n, held_in(t <> r, ins, os))), A.false_true(b))
    case Con{+t, +r} 0n 1n+u 1n+v:
      A.add_le_add(1n, F.gate(is_used(ins, os, t), tiles4(t)), 2n, held_in(r, ins, os), gate_ge(is_used(ins, os, t), 1n, tiles4(t), h, tiles4_pos(t)), held_two(r, u, v, ins, os, c, g, l))
    case Con{+t, +r} 1n+p 0n 0n:
      Empty.absurd(Yes(Nat.is_le(3n, held_in(t <> r, ins, os))), A.false_true(c))
    case Con{+t, +r} 1n+p 0n 1n+v:
      A.add_le_add(1n, F.gate(is_used(ins, os, t), tiles4(t)), 2n, held_in(r, ins, os), gate_ge(is_used(ins, os, t), 1n, tiles4(t), g, tiles4_pos(t)), held_two(r, p, v, ins, os, b, h, l))
    case Con{+t, +r} 1n+p 1n+u 0n:
      A.add_le_add(1n, F.gate(is_used(ins, os, t), tiles4(t)), 2n, held_in(r, ins, os), gate_ge(is_used(ins, os, t), 1n, tiles4(t), l, tiles4_pos(t)), held_two(r, p, u, ins, os, a, h, g))
    case Con{+t, +r} 1n+p 1n+u 1n+v:
      le_sum(F.gate(is_used(ins, os, t), tiles4(t)), held_in(r, ins, os), 3n, Inr{held_three(r, p, u, v, ins, os, a, b, c, h, g, l)})

def used_big(+n: Nat, m: Maybe<&2, B.Tile>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{t}:
      Nat.is_le(n, tiles4(t))

def held_big(ts: +List<B.Tile>, i: Nat, +n: Nat, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, h: Yes(used_of(at(ts, i), ins, os)),
    g: Yes(used_big(n, at(ts, i)))) -> Yes(Nat.is_le(n, held_in(ts, ins, os))):
  match ts i:
    case Nil{} _:
      Empty.absurd(Yes(Nat.is_le(n, 0n)), A.false_true(h))
    case Con{+t, +r} 0n:
      le_sum(F.gate(is_used(ins, os, t), tiles4(t)), held_in(r, ins, os), n, Inl{gate_ge(is_used(ins, os, t), n, tiles4(t), h, g)})
    case Con{+t, +r} 1n+p:
      le_sum(F.gate(is_used(ins, os, t), tiles4(t)), held_in(r, ins, os), n, Inr{held_big(r, p, n, ins, os, h, g)})

# ---- Two ports can't share a side of a tile ----

# How far outside a port surely has a block: next to a belt, two tiles off any other block.
def reach_of(b: B.Block) -> Nat:
  match b:
    case B.Conveyor{}:
      1n
    case B.Titanium{}:
      1n
    case B.Armored{}:
      1n
    case o:
      2n

def reach(s: Maybe<&2, B.Spot>) -> Nat:
  match s:
    case None{}:
      2n
    case Some{B.Spot{k, B.Tile{b, x, y, r, i, o, ls}}}:
      reach_of(b)

# Whether the port at x, y on side d has that block at u, v.
def aims(+ts: +List<B.Tile>, +x: Nat, +y: Nat, +d: Game.Rot, +u: Nat, +v: Nat) -> Bool:
  B.covers(B.outside(B.Void{}, B.ahead(4n+x, 4n+y, d, reach(B.find(ts, 0n, 4n+x, 4n+y))), d, None{}), u, v)

def aim_in(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +u: Nat, +v: Nat) -> Nat:
  match ins:
    case Nil{}:
      0n
    case Con{P.Inlet{x, y, d, i, q}, r}:
      Nat.add(bit(aims(ts, x, y, d, u, v)), aim_in(r, ts, u, v))

def aim_out(os: +List<P.Outlet>, +ts: +List<B.Tile>, +u: Nat, +v: Nat) -> Nat:
  match os:
    case Nil{}:
      0n
    case Con{P.Outlet{x, y, d}, r}:
      Nat.add(bit(aims(ts, x, y, d, u, v)), aim_out(r, ts, u, v))

def cov1(m: Maybe<&2, B.Tile>, +u: Nat, +v: Nat) -> Nat:
  match m:
    case None{}:
      0n
    case Some{t}:
      bit(B.covers(t, u, v))

def back_tile(l: B.Lead) -> B.Tile:
  match l:
    case B.Lead{i, e, at, d, q}:
      B.outside(B.Conveyor{}, at, d, None{})

def by_extra(b: B.Block, at: Game.Link, -r: Game.Rot, -o: Maybe<&2, Game.Link>, -d: Game.Rot, +u: Nat, +v: Nat, +n: Nat, e: {B.size(b) == 1n : Nat}) ->
    Yes(Nat.is_le(bit(B.covers(B.outside(B.Void{}, at, d, None{}), u, v)), Nat.add(bit(B.covers(B.outside(b, at, r, o), u, v)), n))):
  match at:
    case Game.Link{+x, +y}:
      %Equal.sym(Nat, B.size(b), 1n, e) : {Nat.is_le(bit(M.inside(u, x, 1n) && M.inside(v, y, 1n)), Nat.add(bit(M.inside(u, x, _) && M.inside(v, y, _)), n)) == True{} : Bool}
      A.le_add_r(bit(M.inside(u, x, 1n) && M.inside(v, y, 1n)), n)

def by_back(at: Game.Link, -r: Game.Rot, -d: Game.Rot, +u: Nat, +v: Nat, +n: Nat) ->
    Yes(Nat.is_le(bit(B.covers(B.outside(B.Void{}, at, d, None{}), u, v)), Nat.add(n, bit(B.covers(B.outside(B.Conveyor{}, at, r, None{}), u, v))))):
  match at:
    case Game.Link{+x, +y}:
      A.le_add_l(n, bit(M.inside(u, x, 1n) && M.inside(v, y, 1n)))

# What an inlet puts at u, v.
def puts(l: B.Led, +u: Nat, +v: Nat) -> Nat:
  match l:
    case B.Led{e, ld, own}:
      Nat.add(cov1(e, u, v), bit(B.covers(back_tile(ld), u, v)))

def puts_belt(a: Bool, +b: B.Block, +s: Maybe<&2, B.Spot>, -k: Nat, +x: Nat, +y: Nat, +d: Game.Rot, -i: M.Item, -q: Rate.Rate, +u: Nat, +v: Nat,
    e: {B.size(b) == 1n : Nat}) ->
    Yes(Nat.is_le(bit(B.covers(B.outside(B.Void{}, B.ahead(x, y, d, 1n), d, None{}), u, v)), puts(B.led(B.belt_entry(a, b), s, k, x, y, d, i, q), u, v))):
  match a:
    case True{}:
      by_back(B.ahead(x, y, d, 1n), B.back(d), d, u, v, 0n)
    case False{}:
      by_extra(b, B.ahead(x, y, d, 1n), B.back(d), None{}, d, u, v, bit(B.covers(B.outside(B.Conveyor{}, B.ahead(x, y, d, 2n), B.back(d), None{}), u, v)), e)

def puts_push(+b: B.Block, +s: Maybe<&2, B.Spot>, -k: Nat, +x: Nat, +y: Nat, +d: Game.Rot, -i: M.Item, -q: Rate.Rate, +u: Nat, +v: Nat) ->
    Yes(Nat.is_le(bit(B.covers(B.outside(B.Void{}, B.ahead(x, y, d, 2n), d, None{}), u, v)), puts(B.led(B.Pushed{b}, s, k, x, y, d, i, q), u, v))):
  by_back(B.ahead(x, y, d, 2n), B.back(d), d, u, v, bit(B.covers(B.outside(b, B.ahead(x, y, d, 1n), B.back(d), None{}), u, v)))

def puts_bridge(a: Bool, +b: B.Block, +s: Maybe<&2, B.Spot>, -k: Nat, +x: Nat, +y: Nat, +d: Game.Rot, -i: M.Item, -q: Rate.Rate, +u: Nat, +v: Nat,
    e: {B.size(b) == 1n : Nat}) ->
    Yes(Nat.is_le(bit(B.covers(B.outside(B.Void{}, B.ahead(x, y, d, 2n), d, None{}), u, v)), puts(B.led(B.bridge_entry(a, b), s, k, x, y, d, i, q), u, v))):
  match a:
    case True{}:
      by_extra(b, B.ahead(x, y, d, 2n), B.back(d), Some{Game.Link{x, y}}, d, u, v, bit(B.covers(B.outside(B.Conveyor{}, B.ahead(x, y, d, 3n), B.back(d), None{}), u, v)), e)
    case False{}:
      puts_push(B.Titanium{}, s, k, x, y, d, i, q, u, v)

def puts_of(b: B.Block, +a: Bool, +w: Bool, +f: Bool, +s: Maybe<&2, B.Spot>, -k: Nat, +x: Nat, +y: Nat, +d: Game.Rot, -i: M.Item, -q: Rate.Rate, +u: Nat, +v: Nat) ->
    Yes(Nat.is_le(bit(B.covers(B.outside(B.Void{}, B.ahead(x, y, d, reach_of(b)), d, None{}), u, v)), puts(B.led(B.entry_of(b, a, w, f), s, k, x, y, d, i, q), u, v))):
  match b:
    case B.Conveyor{}:
      puts_belt(a, B.Conveyor{}, s, k, x, y, d, i, q, u, v, {==})
    case B.Titanium{}:
      puts_belt(a, B.Titanium{}, s, k, x, y, d, i, q, u, v, {==})
    case B.Armored{}:
      puts_belt(a, B.Armored{}, s, k, x, y, d, i, q, u, v, {==})
    case B.Phase{}:
      puts_bridge(Bool.or(w, f), B.Phase{}, s, k, x, y, d, i, q, u, v, {==})
    case B.Bridge{}:
      puts_bridge(w, B.Bridge{}, s, k, x, y, d, i, q, u, v, {==})
    case B.Smelter{}:
      puts_push(B.Titanium{}, s, k, x, y, d, i, q, u, v)
    case B.Node{}:
      puts_push(B.Titanium{}, s, k, x, y, d, i, q, u, v)
    case B.Plastanium{}:
      puts_push(B.Titanium{}, s, k, x, y, d, i, q, u, v)
    case B.Junction{}:
      puts_push(B.Titanium{}, s, k, x, y, d, i, q, u, v)
    case B.Sorter{}:
      puts_push(B.Titanium{}, s, k, x, y, d, i, q, u, v)
    case B.Inverted{}:
      puts_push(B.Titanium{}, s, k, x, y, d, i, q, u, v)
    case B.Router{}:
      puts_push(B.Titanium{}, s, k, x, y, d, i, q, u, v)
    case B.Distributor{}:
      puts_push(B.Titanium{}, s, k, x, y, d, i, q, u, v)
    case B.Overflow{}:
      puts_push(B.Titanium{}, s, k, x, y, d, i, q, u, v)
    case B.Underflow{}:
      puts_push(B.Titanium{}, s, k, x, y, d, i, q, u, v)
    case B.Unloader{}:
      puts_push(B.Titanium{}, s, k, x, y, d, i, q, u, v)
    case B.Driver{}:
      puts_push(B.Titanium{}, s, k, x, y, d, i, q, u, v)
    case B.Void{}:
      puts_push(B.Titanium{}, s, k, x, y, d, i, q, u, v)

def puts_spot(+s: Maybe<&2, B.Spot>, -k: Nat, +x: Nat, +y: Nat, +d: Game.Rot, -i: M.Item, +q: Rate.Rate, +u: Nat, +v: Nat) ->
    Yes(Nat.is_le(bit(B.covers(B.outside(B.Void{}, B.ahead(x, y, d, reach(s)), d, None{}), u, v)), puts(B.led(B.entry_kind(s, d, q), s, k, x, y, d, i, q), u, v))):
  match s:
    case None{}:
      puts_push(B.Titanium{}, None{}, k, x, y, d, i, q, u, v)
    case Some{B.Spot{+j, B.Tile{+b, +tx, +ty, +r, +set, +o, +ls}}}:
      puts_of(b, P.same_rot(r, B.back(d)), B.no_link(o), B.fast(q), Some{B.Spot{j, B.Tile{b, tx, ty, r, set, o, ls}}}, k, x, y, d, i, q, u, v)

def cover_cons(m: Maybe<&2, B.Tile>, -ts: +List<B.Tile>, -u: Nat, -v: Nat) -> {cover(B.cons_tile(m, ts), u, v) == Nat.add(cov1(m, u, v), cover(ts, u, v)) : Nat}:
  match m:
    case None{}:
      {==}
    case Some{t}:
      {==}

def cover_plus(ts: +List<B.Tile>, -us: +List<B.Tile>, +u: Nat, +v: Nat) -> {cover(plus(ts, us), u, v) == Nat.add(cover(ts, u, v), cover(us, u, v)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      Equal.trans(Nat, Nat.add(bit(B.covers(t, u, v)), cover(plus(r, us), u, v)), Nat.add(bit(B.covers(t, u, v)), Nat.add(cover(r, u, v), cover(us, u, v))),
        Nat.add(Nat.add(bit(B.covers(t, u, v)), cover(r, u, v)), cover(us, u, v)),
        Equal.cong(Nat, Nat, z => Nat.add(bit(B.covers(t, u, v)), z), cover(plus(r, us), u, v), Nat.add(cover(r, u, v), cover(us, u, v)), cover_plus(r, us, u, v)),
        Equal.sym(Nat, Nat.add(Nat.add(bit(B.covers(t, u, v)), cover(r, u, v)), cover(us, u, v)), Nat.add(bit(B.covers(t, u, v)), Nat.add(cover(r, u, v), cover(us, u, v))),
          A.add_assoc(bit(B.covers(t, u, v)), cover(r, u, v), cover(us, u, v))))

def backs_cons(l: B.Lead, -ls: +List<B.Lead>, -u: Nat, -v: Nat) -> {cover(B.backs(l <> ls), u, v) == Nat.add(bit(B.covers(back_tile(l), u, v)), cover(B.backs(ls), u, v)) : Nat}:
  match l:
    case B.Lead{i, e, at, d, q}:
      {==}

def backs_plus(ls: +List<B.Lead>, +ms: +List<B.Lead>, +u: Nat, +v: Nat) ->
    {cover(B.backs(List.append(&2, B.Lead, ls, ms)), u, v) == Nat.add(cover(B.backs(ls), u, v), cover(B.backs(ms), u, v)) : Nat}:
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +r}:
      +b = {bit(B.covers(back_tile(l), u, v)) : Nat}
      %Equal.sym(Nat, cover(B.backs(l <> List.append(&2, B.Lead, r, ms)), u, v), Nat.add(b, cover(B.backs(List.append(&2, B.Lead, r, ms)), u, v)),
        backs_cons(l, List.append(&2, B.Lead, r, ms), u, v)) : {_ == Nat.add(cover(B.backs(l <> r), u, v), cover(B.backs(ms), u, v)) : Nat}
      %Equal.sym(Nat, cover(B.backs(l <> r), u, v), Nat.add(b, cover(B.backs(r), u, v)), backs_cons(l, r, u, v)) :
        {Nat.add(b, cover(B.backs(List.append(&2, B.Lead, r, ms)), u, v)) == Nat.add(_, cover(B.backs(ms), u, v)) : Nat}
      %Equal.sym(Nat, Nat.add(Nat.add(b, cover(B.backs(r), u, v)), cover(B.backs(ms), u, v)), Nat.add(b, Nat.add(cover(B.backs(r), u, v), cover(B.backs(ms), u, v))),
        A.add_assoc(b, cover(B.backs(r), u, v), cover(B.backs(ms), u, v))) : {Nat.add(b, cover(B.backs(List.append(&2, B.Lead, r, ms)), u, v)) == _ : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(b, z), cover(B.backs(List.append(&2, B.Lead, r, ms)), u, v), Nat.add(cover(B.backs(r), u, v), cover(B.backs(ms), u, v)), backs_plus(r, ms, u, v))

def keep_cover(c: Bool, +l: B.Lead, +ls: +List<B.Lead>, +ms: +List<B.Lead>, +u: Nat, +v: Nat) ->
    {Nat.add(cover(B.backs(B.keep(Bool.not(Bool.xor(c, True{})), l, ls)), u, v), cover(B.backs(B.keep(Bool.not(Bool.xor(c, False{})), l, ms)), u, v)) ==
      Nat.add(bit(B.covers(back_tile(l), u, v)), Nat.add(cover(B.backs(ls), u, v), cover(B.backs(ms), u, v))) : Nat}:
  match c:
    case True{}:
      %Equal.sym(Nat, cover(B.backs(l <> ls), u, v), Nat.add(bit(B.covers(back_tile(l), u, v)), cover(B.backs(ls), u, v)), backs_cons(l, ls, u, v)) :
        {Nat.add(_, cover(B.backs(ms), u, v)) == Nat.add(bit(B.covers(back_tile(l), u, v)), Nat.add(cover(B.backs(ls), u, v), cover(B.backs(ms), u, v))) : Nat}
      A.add_assoc(bit(B.covers(back_tile(l), u, v)), cover(B.backs(ls), u, v), cover(B.backs(ms), u, v))
    case False{}:
      %Equal.sym(Nat, cover(B.backs(l <> ms), u, v), Nat.add(bit(B.covers(back_tile(l), u, v)), cover(B.backs(ms), u, v)), backs_cons(l, ms, u, v)) :
        {Nat.add(cover(B.backs(ls), u, v), _) == Nat.add(bit(B.covers(back_tile(l), u, v)), Nat.add(cover(B.backs(ls), u, v), cover(B.backs(ms), u, v))) : Nat}
      A.add_left_comm(cover(B.backs(ls), u, v), bit(B.covers(back_tile(l), u, v)), cover(B.backs(ms), u, v))

def group_cover(ls: +List<B.Lead>, +i: M.Item, +u: Nat, +v: Nat) ->
    {Nat.add(cover(B.backs(B.group(ls, i, True{})), u, v), cover(B.backs(B.group(ls, i, False{})), u, v)) == cover(B.backs(ls), u, v) : Nat}:
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +r}:
      %Equal.sym(Nat, cover(B.backs(l <> r), u, v), Nat.add(bit(B.covers(back_tile(l), u, v)), cover(B.backs(r), u, v)), backs_cons(l, r, u, v)) :
        {Nat.add(cover(B.backs(B.group(l <> r, i, True{})), u, v), cover(B.backs(B.group(l <> r, i, False{})), u, v)) == _ : Nat}
      %group_cover(r, i, u, v) : {Nat.add(cover(B.backs(B.group(l <> r, i, True{})), u, v), cover(B.backs(B.group(l <> r, i, False{})), u, v)) ==
        Nat.add(bit(B.covers(back_tile(l), u, v)), _) : Nat}
      keep_cover(M.same_item(B.lead_item(l), i), l, B.group(r, i, True{}), B.group(r, i, False{}), u, v)

def grouped_cover(+ls: +List<B.Lead>, +u: Nat, +v: Nat) -> {cover(B.backs(B.grouped(ls)), u, v) == cover(B.backs(ls), u, v) : Nat}:
  Equal.trans(Nat, cover(B.backs(B.grouped(ls)), u, v),
    Nat.add(cover(B.backs(B.group(ls, B.first_item(ls), True{})), u, v), cover(B.backs(B.group(ls, B.first_item(ls), False{})), u, v)), cover(B.backs(ls), u, v),
    backs_plus(B.group(ls, B.first_item(ls), True{}), B.group(ls, B.first_item(ls), False{}), u, v), group_cover(ls, B.first_item(ls), u, v))

def puts_is(l: B.Led, -u: Nat, -v: Nat) -> {puts(l, u, v) == Nat.add(cov1(led_extra(l), u, v), bit(B.covers(back_tile(led_lead(l)), u, v))) : Nat}:
  match l:
    case B.Led{e, ld, own}:
      {==}

def in_cover(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +k: Nat, +u: Nat, +v: Nat) ->
    Yes(Nat.is_le(aim_in(ins, ts, u, v), Nat.add(cover(B.extra_of(B.leads(ins, ts, k)), u, v), cover(B.backs(B.leads_of(B.leads(ins, ts, k))), u, v)))):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +d, +i, +q}, +r}:
      +l = {lead1(ts, k, x, y, d, i, q) : B.Led}
      +ls = {B.leads(r, ts, B.next(l, k)) : B.Leads}
      +a = {Nat.add(bit(aims(ts, x, y, d, u, v)), aim_in(r, ts, u, v)) : Nat}
      +e = {cov1(led_extra(l), u, v) : Nat}
      +b = {bit(B.covers(back_tile(led_lead(l)), u, v)) : Nat}
      %Equal.sym(+List<B.Tile>, B.extra_of(B.join(l, k, ls)), B.cons_tile(led_extra(l), B.extra_of(ls)), join_extra(l, k, ls)) :
        {Nat.is_le(a, Nat.add(cover(_, u, v), cover(B.backs(B.leads_of(B.join(l, k, ls))), u, v))) == True{} : Bool}
      %Equal.sym(+List<B.Lead>, B.leads_of(B.join(l, k, ls)), led_lead(l) <> B.leads_of(ls), join_leads(l, k, ls)) :
        {Nat.is_le(a, Nat.add(cover(B.cons_tile(led_extra(l), B.extra_of(ls)), u, v), cover(B.backs(_), u, v))) == True{} : Bool}
      %Equal.sym(Nat, cover(B.cons_tile(led_extra(l), B.extra_of(ls)), u, v), Nat.add(e, cover(B.extra_of(ls), u, v)), cover_cons(led_extra(l), B.extra_of(ls), u, v)) :
        {Nat.is_le(a, Nat.add(_, cover(B.backs(led_lead(l) <> B.leads_of(ls)), u, v))) == True{} : Bool}
      %Equal.sym(Nat, cover(B.backs(led_lead(l) <> B.leads_of(ls)), u, v), Nat.add(b, cover(B.backs(B.leads_of(ls)), u, v)), backs_cons(led_lead(l), B.leads_of(ls), u, v)) :
        {Nat.is_le(a, Nat.add(Nat.add(e, cover(B.extra_of(ls), u, v)), _)) == True{} : Bool}
      %Pl.swap4(e, b, cover(B.extra_of(ls), u, v), cover(B.backs(B.leads_of(ls)), u, v)) : {Nat.is_le(a, _) == True{} : Bool}
      A.add_le_add(bit(aims(ts, x, y, d, u, v)), Nat.add(e, b), aim_in(r, ts, u, v), Nat.add(cover(B.extra_of(ls), u, v), cover(B.backs(B.leads_of(ls)), u, v)),
        (%puts_is(l, u, v) : {Nat.is_le(bit(aims(ts, x, y, d, u, v)), _) == True{} : Bool}
         puts_spot(B.find(ts, 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, d, i, q, u, v)),
        in_cover(r, ts, B.next(l, k), u, v))

def drained(r: B.Drains, +u: Nat, +v: Nat) -> Nat:
  match r:
    case B.Drains{es, vs}:
      Nat.add(cover(es, u, v), cover(vs, u, v))

def drained_is(r: B.Drains, -u: Nat, -v: Nat) -> {drained(r, u, v) == Nat.add(cover(B.drain_extra(r), u, v), cover(B.voids_of(r), u, v)) : Nat}:
  match r:
    case B.Drains{es, vs}:
      {==}

def left_in(+a: Nat, +c: Nat, +g: Nat, +e: Nat, +w: Nat, h: Yes(Nat.is_le(a, Nat.add(c, g)))) -> Yes(Nat.is_le(Nat.add(a, Nat.add(e, w)), Nat.add(Nat.add(c, e), Nat.add(g, w)))):
  %Pl.swap4(c, g, e, w) : {Nat.is_le(Nat.add(a, Nat.add(e, w)), _) == True{} : Bool}
  A.add_le_add(a, Nat.add(c, g), Nat.add(e, w), Nat.add(e, w), h, A.le_refl(Nat.add(e, w)))

# The drain of a belt that points out has its sink one tile off, any other has a belt there and the sink behind.
def drain_near(c: Bool, +x: Nat, +y: Nat, +d: Game.Rot, r: B.Drains, +u: Nat, +v: Nat) ->
    Yes(Nat.is_le(Nat.add(bit(B.covers(B.outside(B.Void{}, B.ahead(x, y, d, 1n), d, None{}), u, v)), drained(r, u, v)), drained(B.drain(c, x, y, d, r), u, v))):
  match c r:
    case True{} B.Drains{+es, +vs}:
      +a = {bit(B.covers(B.outside(B.Void{}, B.ahead(x, y, d, 1n), d, None{}), u, v)) : Nat}
      left_in(a, 0n, a, cover(es, u, v), cover(vs, u, v), A.le_refl(a))
    case False{} B.Drains{+es, +vs}:
      +a = {bit(B.covers(B.outside(B.Void{}, B.ahead(x, y, d, 1n), d, None{}), u, v)) : Nat}
      +g = {bit(B.covers(B.outside(B.Void{}, B.ahead(x, y, d, 2n), d, None{}), u, v)) : Nat}
      left_in(a, bit(B.covers(B.outside(B.Conveyor{}, B.ahead(x, y, d, 1n), d, None{}), u, v)), g, cover(es, u, v), cover(vs, u, v),
        by_extra(B.Conveyor{}, B.ahead(x, y, d, 1n), d, None{}, d, u, v, g, {==}))

def drain_far(+x: Nat, +y: Nat, +d: Game.Rot, r: B.Drains, +u: Nat, +v: Nat) ->
    Yes(Nat.is_le(Nat.add(bit(B.covers(B.outside(B.Void{}, B.ahead(x, y, d, 2n), d, None{}), u, v)), drained(r, u, v)), drained(B.drain(False{}, x, y, d, r), u, v))):
  match r:
    case B.Drains{+es, +vs}:
      +g = {bit(B.covers(B.outside(B.Void{}, B.ahead(x, y, d, 2n), d, None{}), u, v)) : Nat}
      +c = {bit(B.covers(B.outside(B.Conveyor{}, B.ahead(x, y, d, 1n), d, None{}), u, v)) : Nat}
      left_in(g, c, g, cover(es, u, v), cover(vs, u, v), A.le_add_l(c, g))

def drain_spot(s: Maybe<&2, B.Spot>, +x: Nat, +y: Nat, +d: Game.Rot, +r: B.Drains, +u: Nat, +v: Nat) ->
    Yes(Nat.is_le(Nat.add(bit(B.covers(B.outside(B.Void{}, B.ahead(x, y, d, reach(s)), d, None{}), u, v)), drained(r, u, v)), drained(B.drain(B.faces_out(s, d), x, y, d, r), u, v))):
  match s:
    case None{}:
      drain_far(x, y, d, r, u, v)
    case Some{B.Spot{k, B.Tile{b, tx, ty, rot, i, o, ls}}}:
      match b:
        case B.Conveyor{}:
          drain_near(P.same_rot(rot, d), x, y, d, r, u, v)
        case B.Titanium{}:
          drain_near(P.same_rot(rot, d), x, y, d, r, u, v)
        case B.Armored{}:
          drain_near(P.same_rot(rot, d), x, y, d, r, u, v)
        case B.Smelter{}:
          drain_far(x, y, d, r, u, v)
        case B.Node{}:
          drain_far(x, y, d, r, u, v)
        case B.Plastanium{}:
          drain_far(x, y, d, r, u, v)
        case B.Junction{}:
          drain_far(x, y, d, r, u, v)
        case B.Bridge{}:
          drain_far(x, y, d, r, u, v)
        case B.Phase{}:
          drain_far(x, y, d, r, u, v)
        case B.Sorter{}:
          drain_far(x, y, d, r, u, v)
        case B.Inverted{}:
          drain_far(x, y, d, r, u, v)
        case B.Router{}:
          drain_far(x, y, d, r, u, v)
        case B.Distributor{}:
          drain_far(x, y, d, r, u, v)
        case B.Overflow{}:
          drain_far(x, y, d, r, u, v)
        case B.Underflow{}:
          drain_far(x, y, d, r, u, v)
        case B.Unloader{}:
          drain_far(x, y, d, r, u, v)
        case B.Driver{}:
          drain_far(x, y, d, r, u, v)
        case B.Void{}:
          drain_far(x, y, d, r, u, v)

def out_cover(os: +List<P.Outlet>, +ts: +List<B.Tile>, +u: Nat, +v: Nat) -> Yes(Nat.is_le(aim_out(os, ts, u, v), drained(B.drains(os, ts), u, v))):
  match os:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +d}, +r}:
      +a = {bit(aims(ts, x, y, d, u, v)) : Nat}
      A.le_trans(Nat.add(a, aim_out(r, ts, u, v)), Nat.add(a, drained(B.drains(r, ts), u, v)), drained(B.drains(P.Outlet{x, y, d} <> r, ts), u, v),
        A.add_le_add_l(a, aim_out(r, ts, u, v), drained(B.drains(r, ts), u, v), out_cover(r, ts, u, v)),
        drain_spot(B.find(ts, 0n, 4n+x, 4n+y), 4n+x, 4n+y, d, B.drains(r, ts), u, v))

# At most one block at u, v: at most one port has its block there.
def aim_one(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +a: Yes(B.apart(ground(tiles, ins, os))), +u: Nat, +v: Nat) ->
    Yes(Nat.is_le(Nat.add(aim_in(ins, B.shift(tiles), u, v), aim_out(os, B.shift(tiles), u, v)), 1n)):
  +ts = {B.shift(tiles) : +List<B.Tile>}
  +ld = {B.leads(ins, ts, B.tlen(ts)) : B.Leads}
  +dr = {B.drains(os, ts) : B.Drains}
  +e = {cover(B.extra_of(ld), u, v) : Nat}
  +b = {cover(B.backs(B.leads_of(ld)), u, v) : Nat}
  +de = {cover(B.drain_extra(dr), u, v) : Nat}
  +vo = {cover(B.voids_of(dr), u, v) : Nat}
  +bg = {B.backs(B.grouped(B.leads_of(ld))) : +List<B.Tile>}
  +all = {Nat.add(cover(ts, u, v), Nat.add(e, Nat.add(de, Nat.add(b, vo)))) : Nat}
  A.le_trans(Nat.add(aim_in(ins, ts, u, v), aim_out(os, ts, u, v)), Nat.add(Nat.add(e, b), Nat.add(de, vo)), 1n,
    A.add_le_add(aim_in(ins, ts, u, v), Nat.add(e, b), aim_out(os, ts, u, v), Nat.add(de, vo), in_cover(ins, ts, B.tlen(ts), u, v),
      (%drained_is(dr, u, v) : {Nat.is_le(aim_out(os, ts, u, v), _) == True{} : Bool}
       out_cover(os, ts, u, v))),
    (%Pl.swap4(e, de, b, vo) : {Nat.is_le(_, 1n) == True{} : Bool}
     %Equal.sym(Nat, Nat.add(Nat.add(e, de), Nat.add(b, vo)), Nat.add(e, Nat.add(de, Nat.add(b, vo))), A.add_assoc(e, de, Nat.add(b, vo))) :
       {Nat.is_le(_, 1n) == True{} : Bool}
     A.le_trans(Nat.add(e, Nat.add(de, Nat.add(b, vo))), all, 1n, A.le_add_l(cover(ts, u, v), Nat.add(e, Nat.add(de, Nat.add(b, vo)))),
       (%grouped_cover(B.leads_of(ld), u, v) : {Nat.is_le(Nat.add(cover(ts, u, v), Nat.add(e, Nat.add(de, Nat.add(_, vo)))), 1n) == True{} : Bool}
        %cover_plus(bg, B.voids_of(dr), u, v) : {Nat.is_le(Nat.add(cover(ts, u, v), Nat.add(e, Nat.add(de, _))), 1n) == True{} : Bool}
        %cover_plus(B.drain_extra(dr), plus(bg, B.voids_of(dr)), u, v) : {Nat.is_le(Nat.add(cover(ts, u, v), Nat.add(e, _)), 1n) == True{} : Bool}
        %cover_plus(B.extra_of(ld), plus(B.drain_extra(dr), plus(bg, B.voids_of(dr))), u, v) : {Nat.is_le(Nat.add(cover(ts, u, v), _), 1n) == True{} : Bool}
        %cover_plus(ts, outer(ins, os, ts), u, v) : {Nat.is_le(_, 1n) == True{} : Bool}
        cover_one(ground(tiles, ins, os), u, v, a)))))

def aims_p(+ts: +List<B.Tile>, p: P.Inlet, +u: Nat, +v: Nat) -> Bool:
  match p:
    case P.Inlet{x, y, d, i, q}:
      aims(ts, x, y, d, u, v)

def aim_in_one(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +p: P.Inlet, m: HasIn(p, ins), +u: Nat, +v: Nat, y: Yes(aims_p(ts, p, u, v))) ->
    Yes(Nat.is_le(1n, aim_in(ins, ts, u, v))):
  match ins:
    case Nil{}:
      Empty.absurd(Yes(False{}), m)
    case Con{P.Inlet{+x, +z, +d, +i, +q}, +r}:
      match m:
        case Inl{e}:
          le_sum(bit(aims(ts, x, z, d, u, v)), aim_in(r, ts, u, v), 1n, Inl{bit_i(aims(ts, x, z, d, u, v),
            to(aims_p(ts, p, u, v), aims(ts, x, z, d, u, v), Equal.cong(P.Inlet, Bool, w => aims_p(ts, w, u, v), p, P.Inlet{x, z, d, i, q}, e), y))})
        case Inr{n}:
          le_sum(bit(aims(ts, x, z, d, u, v)), aim_in(r, ts, u, v), 1n, Inr{aim_in_one(r, ts, p, n, u, v, y)})

def coal_sand(i: M.Item, c: Yes(M.same_item(i, M.Coal{})), s: Yes(M.same_item(i, M.Sand{}))) -> Empty:
  match i:
    case M.Coal{}:
      A.false_true(s)
    case M.Sand{}:
      A.false_true(c)
    case M.Silicon{}:
      A.false_true(s)

def item_move(-p: P.Inlet, -u: P.Inlet, -i: M.Item, e: {p == u : P.Inlet}, y: Yes(M.same_item(item_in(p), i))) -> Yes(M.same_item(item_in(u), i)):
  to(M.same_item(item_in(p), i), M.same_item(item_in(u), i), Equal.cong(P.Inlet, Bool, w => M.same_item(item_in(w), i), p, u, e), y)

def aim_in_two(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +p: P.Inlet, +q: P.Inlet, m: HasIn(p, ins), n: HasIn(q, ins),
    ip: Yes(M.same_item(item_in(p), M.Coal{})), iq: Yes(M.same_item(item_in(q), M.Sand{})), +u: Nat, +v: Nat,
    y: Yes(aims_p(ts, p, u, v)), z: Yes(aims_p(ts, q, u, v))) -> Yes(Nat.is_le(2n, aim_in(ins, ts, u, v))):
  match ins:
    case Nil{}:
      Empty.absurd(Yes(False{}), m)
    case Con{P.Inlet{+x, +w, +d, +i, +g}, +r}:
      match m n:
        case Inl{e} Inl{f}:
          Empty.absurd(Yes(Nat.is_le(2n, aim_in(P.Inlet{x, w, d, i, g} <> r, ts, u, v))),
            coal_sand(i, item_move(p, P.Inlet{x, w, d, i, g}, M.Coal{}, e, ip), item_move(q, P.Inlet{x, w, d, i, g}, M.Sand{}, f, iq)))
        case Inl{e} Inr{b}:
          A.add_le_add(1n, bit(aims(ts, x, w, d, u, v)), 1n, aim_in(r, ts, u, v), bit_i(aims(ts, x, w, d, u, v),
            to(aims_p(ts, p, u, v), aims(ts, x, w, d, u, v), Equal.cong(P.Inlet, Bool, k => aims_p(ts, k, u, v), p, P.Inlet{x, w, d, i, g}, e), y)), aim_in_one(r, ts, q, b, u, v, z))
        case Inr{a} Inl{f}:
          A.add_le_add(1n, bit(aims(ts, x, w, d, u, v)), 1n, aim_in(r, ts, u, v), bit_i(aims(ts, x, w, d, u, v),
            to(aims_p(ts, q, u, v), aims(ts, x, w, d, u, v), Equal.cong(P.Inlet, Bool, k => aims_p(ts, k, u, v), q, P.Inlet{x, w, d, i, g}, f), z)), aim_in_one(r, ts, p, a, u, v, y))
        case Inr{a} Inr{b}:
          le_sum(bit(aims(ts, x, w, d, u, v)), aim_in(r, ts, u, v), 2n, Inr{aim_in_two(r, ts, p, q, a, b, ip, iq, u, v, y, z)})

def link_x(l: Game.Link) -> Nat:
  match l:
    case Game.Link{x, y}:
      x

def link_y(l: Game.Link) -> Nat:
  match l:
    case Game.Link{x, y}:
      y

def in_self(+x: Nat) -> Yes(M.inside(x, x, 1n)):
  Pl.and_i(Nat.is_le(x, x), Nat.is_lt(x, Nat.add(x, 1n)), A.le_refl(x),
    (%Equal.sym(Nat, Nat.add(x, 1n), 1n+x, add_one(x)) : {Nat.is_lt(x, _) == True{} : Bool}
     A.lt_succ(x)))

def on_self(l: Game.Link, -d: Game.Rot) -> Yes(B.covers(B.outside(B.Void{}, l, d, None{}), link_x(l), link_y(l))):
  match l:
    case Game.Link{+x, +y}:
      Pl.and_i(M.inside(x, x, 1n), M.inside(y, y, 1n), in_self(x), in_self(y))

def mark(+ts: +List<B.Tile>, +x: Nat, +y: Nat, +d: Game.Rot) -> Game.Link:
  B.ahead(4n+x, 4n+y, d, reach(B.find(ts, 0n, 4n+x, 4n+y)))

# Two ports on the same side of the same tile have their block at the same place.
def same_mark(+ts: +List<B.Tile>, +x: Nat, +y: Nat, +d: Game.Rot, +a: Nat, +b: Nat, +c: Game.Rot, e: {a == x : Nat}, f: {b == y : Nat}, g: {c == d : Game.Rot}) ->
    Yes(aims(ts, a, b, c, link_x(mark(ts, x, y, d)), link_y(mark(ts, x, y, d)))):
  fro(aims(ts, a, b, c, link_x(mark(ts, x, y, d)), link_y(mark(ts, x, y, d))), aims(ts, x, b, c, link_x(mark(ts, x, y, d)), link_y(mark(ts, x, y, d))),
    Equal.cong(Nat, Bool, k => aims(ts, k, b, c, link_x(mark(ts, x, y, d)), link_y(mark(ts, x, y, d))), a, x, e),
    fro(aims(ts, x, b, c, link_x(mark(ts, x, y, d)), link_y(mark(ts, x, y, d))), aims(ts, x, y, c, link_x(mark(ts, x, y, d)), link_y(mark(ts, x, y, d))),
      Equal.cong(Nat, Bool, k => aims(ts, x, k, c, link_x(mark(ts, x, y, d)), link_y(mark(ts, x, y, d))), b, y, f),
      fro(aims(ts, x, y, c, link_x(mark(ts, x, y, d)), link_y(mark(ts, x, y, d))), aims(ts, x, y, d, link_x(mark(ts, x, y, d)), link_y(mark(ts, x, y, d))),
        Equal.cong(Game.Rot, Bool, k => aims(ts, x, y, k, link_x(mark(ts, x, y, d)), link_y(mark(ts, x, y, d))), c, d, g), on_self(mark(ts, x, y, d), d))))

def two_one(+n: Nat, y: Yes(Nat.is_le(2n, n)), z: Yes(Nat.is_le(n, 1n))) -> Empty:
  A.false_true(A.le_trans(2n, n, 1n, y, z))

# ---- Three ports of a tile need three sides ----

def no_self(l: Nat) -> {Nat.is_le(1n+l, l) == False{} : Bool}:
  match l:
    case 0n:
      {==}
    case 1n+p:
      no_self(p)

def across(+l: Nat, +r: Nat, +x: Nat, +w: Yes(Nat.is_le(2n+l, r)), +a: Yes(Nat.is_le(r, 1n+x)), +b: Yes(Nat.is_le(x, l))) -> Empty:
  A.false_true(to(Nat.is_le(1n+l, l), False{}, no_self(l), A.le_trans(1n+l, x, l, A.le_trans(2n+l, r, 1n+x, w, a), b)))

def Same3(-a: Game.Rot, -b: Game.Rot, -c: Game.Rot) -> Type:
  {b == a : Game.Rot} | ({c == a : Game.Rot} | {c == b : Game.Rot})

def sides3(+l: Nat, +o: Nat, +r: Nat, +t: Nat, +x: Nat, +y: Nat, a: Game.Rot, b: Game.Rot, c: Game.Rot,
    +w: Yes(Nat.is_le(2n+l, r)), +h: Yes(Nat.is_le(2n+o, t)),
    +p: Yes(B.looks_out(B.Bounds{l, o, r, t}, x, y, a)), +q: Yes(B.looks_out(B.Bounds{l, o, r, t}, x, y, b)), +s: Yes(B.looks_out(B.Bounds{l, o, r, t}, x, y, c))) ->
    Same3(a, b, c):
  match a b c:
    case Game.East{} Game.East{} Game.East{}:
      Inl{{==}}
    case Game.East{} Game.East{} Game.North{}:
      Inl{{==}}
    case Game.East{} Game.East{} Game.West{}:
      Inl{{==}}
    case Game.East{} Game.East{} Game.South{}:
      Inl{{==}}
    case Game.East{} Game.North{} Game.East{}:
      Inr{Inl{{==}}}
    case Game.East{} Game.North{} Game.North{}:
      Inr{Inr{{==}}}
    case Game.East{} Game.North{} Game.West{}:
      Empty.absurd(Same3(Game.East{}, Game.North{}, Game.West{}), across(l, r, x, w, p, s))
    case Game.East{} Game.North{} Game.South{}:
      Empty.absurd(Same3(Game.East{}, Game.North{}, Game.South{}), across(o, t, y, h, q, s))
    case Game.East{} Game.West{} Game.East{}:
      Inr{Inl{{==}}}
    case Game.East{} Game.West{} Game.North{}:
      Empty.absurd(Same3(Game.East{}, Game.West{}, Game.North{}), across(l, r, x, w, p, q))
    case Game.East{} Game.West{} Game.West{}:
      Inr{Inr{{==}}}
    case Game.East{} Game.West{} Game.South{}:
      Empty.absurd(Same3(Game.East{}, Game.West{}, Game.South{}), across(l, r, x, w, p, q))
    case Game.East{} Game.South{} Game.East{}:
      Inr{Inl{{==}}}
    case Game.East{} Game.South{} Game.North{}:
      Empty.absurd(Same3(Game.East{}, Game.South{}, Game.North{}), across(o, t, y, h, s, q))
    case Game.East{} Game.South{} Game.West{}:
      Empty.absurd(Same3(Game.East{}, Game.South{}, Game.West{}), across(l, r, x, w, p, s))
    case Game.East{} Game.South{} Game.South{}:
      Inr{Inr{{==}}}
    case Game.North{} Game.East{} Game.East{}:
      Inr{Inr{{==}}}
    case Game.North{} Game.East{} Game.North{}:
      Inr{Inl{{==}}}
    case Game.North{} Game.East{} Game.West{}:
      Empty.absurd(Same3(Game.North{}, Game.East{}, Game.West{}), across(l, r, x, w, q, s))
    case Game.North{} Game.East{} Game.South{}:
      Empty.absurd(Same3(Game.North{}, Game.East{}, Game.South{}), across(o, t, y, h, p, s))
    case Game.North{} Game.North{} Game.East{}:
      Inl{{==}}
    case Game.North{} Game.North{} Game.North{}:
      Inl{{==}}
    case Game.North{} Game.North{} Game.West{}:
      Inl{{==}}
    case Game.North{} Game.North{} Game.South{}:
      Inl{{==}}
    case Game.North{} Game.West{} Game.East{}:
      Empty.absurd(Same3(Game.North{}, Game.West{}, Game.East{}), across(l, r, x, w, s, q))
    case Game.North{} Game.West{} Game.North{}:
      Inr{Inl{{==}}}
    case Game.North{} Game.West{} Game.West{}:
      Inr{Inr{{==}}}
    case Game.North{} Game.West{} Game.South{}:
      Empty.absurd(Same3(Game.North{}, Game.West{}, Game.South{}), across(o, t, y, h, p, s))
    case Game.North{} Game.South{} Game.East{}:
      Empty.absurd(Same3(Game.North{}, Game.South{}, Game.East{}), across(o, t, y, h, p, q))
    case Game.North{} Game.South{} Game.North{}:
      Inr{Inl{{==}}}
    case Game.North{} Game.South{} Game.West{}:
      Empty.absurd(Same3(Game.North{}, Game.South{}, Game.West{}), across(o, t, y, h, p, q))
    case Game.North{} Game.South{} Game.South{}:
      Inr{Inr{{==}}}
    case Game.West{} Game.East{} Game.East{}:
      Inr{Inr{{==}}}
    case Game.West{} Game.East{} Game.North{}:
      Empty.absurd(Same3(Game.West{}, Game.East{}, Game.North{}), across(l, r, x, w, q, p))
    case Game.West{} Game.East{} Game.West{}:
      Inr{Inl{{==}}}
    case Game.West{} Game.East{} Game.South{}:
      Empty.absurd(Same3(Game.West{}, Game.East{}, Game.South{}), across(l, r, x, w, q, p))
    case Game.West{} Game.North{} Game.East{}:
      Empty.absurd(Same3(Game.West{}, Game.North{}, Game.East{}), across(l, r, x, w, s, p))
    case Game.West{} Game.North{} Game.North{}:
      Inr{Inr{{==}}}
    case Game.West{} Game.North{} Game.West{}:
      Inr{Inl{{==}}}
    case Game.West{} Game.North{} Game.South{}:
      Empty.absurd(Same3(Game.West{}, Game.North{}, Game.South{}), across(o, t, y, h, q, s))
    case Game.West{} Game.West{} Game.East{}:
      Inl{{==}}
    case Game.West{} Game.West{} Game.North{}:
      Inl{{==}}
    case Game.West{} Game.West{} Game.West{}:
      Inl{{==}}
    case Game.West{} Game.West{} Game.South{}:
      Inl{{==}}
    case Game.West{} Game.South{} Game.East{}:
      Empty.absurd(Same3(Game.West{}, Game.South{}, Game.East{}), across(l, r, x, w, s, p))
    case Game.West{} Game.South{} Game.North{}:
      Empty.absurd(Same3(Game.West{}, Game.South{}, Game.North{}), across(o, t, y, h, s, q))
    case Game.West{} Game.South{} Game.West{}:
      Inr{Inl{{==}}}
    case Game.West{} Game.South{} Game.South{}:
      Inr{Inr{{==}}}
    case Game.South{} Game.East{} Game.East{}:
      Inr{Inr{{==}}}
    case Game.South{} Game.East{} Game.North{}:
      Empty.absurd(Same3(Game.South{}, Game.East{}, Game.North{}), across(o, t, y, h, s, p))
    case Game.South{} Game.East{} Game.West{}:
      Empty.absurd(Same3(Game.South{}, Game.East{}, Game.West{}), across(l, r, x, w, q, s))
    case Game.South{} Game.East{} Game.South{}:
      Inr{Inl{{==}}}
    case Game.South{} Game.North{} Game.East{}:
      Empty.absurd(Same3(Game.South{}, Game.North{}, Game.East{}), across(o, t, y, h, q, p))
    case Game.South{} Game.North{} Game.North{}:
      Inr{Inr{{==}}}
    case Game.South{} Game.North{} Game.West{}:
      Empty.absurd(Same3(Game.South{}, Game.North{}, Game.West{}), across(o, t, y, h, q, p))
    case Game.South{} Game.North{} Game.South{}:
      Inr{Inl{{==}}}
    case Game.South{} Game.West{} Game.East{}:
      Empty.absurd(Same3(Game.South{}, Game.West{}, Game.East{}), across(l, r, x, w, s, q))
    case Game.South{} Game.West{} Game.North{}:
      Empty.absurd(Same3(Game.South{}, Game.West{}, Game.North{}), across(o, t, y, h, s, p))
    case Game.South{} Game.West{} Game.West{}:
      Inr{Inr{{==}}}
    case Game.South{} Game.West{} Game.South{}:
      Inr{Inl{{==}}}
    case Game.South{} Game.South{} Game.East{}:
      Inl{{==}}
    case Game.South{} Game.South{} Game.North{}:
      Inl{{==}}
    case Game.South{} Game.South{} Game.West{}:
      Inl{{==}}
    case Game.South{} Game.South{} Game.South{}:
      Inl{{==}}

def room_go(b: B.Block, +p: Nat, +l: Nat, +r: Nat, +m: Nat, +f: Yes(Nat.is_le(l, p)), +g: Yes(Nat.is_le(Nat.add(p, Game.size(wide(b))), r)),
    y: Yes(Nat.is_lt(0n, Nat.add(bit(smelts(b)), m))), k: Yes(Nat.is_lt(0n, m)) -> Yes(Nat.is_le(2n+l, r))) -> Yes(Nat.is_le(2n+l, r)):
  match b:
    case B.Smelter{}:
      A.le_trans(2n+l, Nat.add(p, 2n), r, (%A.add_comm(2n, p) : {Nat.is_le(2n+l, _) == True{} : Bool} f), g)
    case B.Node{}:
      k(y)
    case B.Conveyor{}:
      k(y)
    case B.Titanium{}:
      k(y)
    case B.Armored{}:
      k(y)
    case B.Plastanium{}:
      k(y)
    case B.Junction{}:
      k(y)
    case B.Bridge{}:
      k(y)
    case B.Phase{}:
      k(y)
    case B.Sorter{}:
      k(y)
    case B.Inverted{}:
      k(y)
    case B.Router{}:
      k(y)
    case B.Distributor{}:
      k(y)
    case B.Overflow{}:
      k(y)
    case B.Underflow{}:
      k(y)
    case B.Unloader{}:
      k(y)
    case B.Driver{}:
      k(y)
    case B.Void{}:
      k(y)

def smelter_count(ts: +List<B.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(bit(sm(t)), smelter_count(r))

# A box with a smelter is two tiles wide and high.
def roomy(ts: +List<B.Tile>, +a: Pl.Axis, +l: Nat, +r: Nat, +f: Yes(Pl.floor(shapes(ts), a, l)), +g: Yes(Pl.roof(shapes(ts), a, r)),
    y: Yes(Nat.is_lt(0n, smelter_count(ts)))) -> Yes(Nat.is_le(2n+l, r)):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(Nat.is_le(2n+l, r)), A.false_true(y))
    case Con{B.Tile{+b, +x, +z, rot, i, o, ls}, +rest}:
      room_go(b, Pl.pick(a, x, z), l, r, smelter_count(rest), Pl.and_l(Nat.is_le(l, Pl.pick(a, x, z)), Pl.floor(shapes(rest), a, l), f),
        Pl.and_l(Nat.is_le(Nat.add(Pl.pick(a, x, z), Game.size(wide(b))), r), Pl.roof(shapes(rest), a, r), g), y,
        k => roomy(rest, a, l, r, Pl.and_r(Nat.is_le(l, Pl.pick(a, x, z)), Pl.floor(shapes(rest), a, l), f),
          Pl.and_r(Nat.is_le(Nat.add(Pl.pick(a, x, z), Game.size(wide(b))), r), Pl.roof(shapes(rest), a, r), g), k))

def smelters_are(ts: +List<B.Tile>) -> {B.smelters(ts) == smelter_count(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{b, x, y, r, i, o, ls}, +rest}:
      match b:
        case B.Smelter{}:
          Equal.cong(Nat, Nat, z => 1n+z, B.smelters(rest), smelter_count(rest), smelters_are(rest))
        case B.Node{}:
          smelters_are(rest)
        case B.Conveyor{}:
          smelters_are(rest)
        case B.Titanium{}:
          smelters_are(rest)
        case B.Armored{}:
          smelters_are(rest)
        case B.Plastanium{}:
          smelters_are(rest)
        case B.Junction{}:
          smelters_are(rest)
        case B.Bridge{}:
          smelters_are(rest)
        case B.Phase{}:
          smelters_are(rest)
        case B.Sorter{}:
          smelters_are(rest)
        case B.Inverted{}:
          smelters_are(rest)
        case B.Router{}:
          smelters_are(rest)
        case B.Distributor{}:
          smelters_are(rest)
        case B.Overflow{}:
          smelters_are(rest)
        case B.Underflow{}:
          smelters_are(rest)
        case B.Unloader{}:
          smelters_are(rest)
        case B.Driver{}:
          smelters_are(rest)
        case B.Void{}:
          smelters_are(rest)

# ---- The ports of a legal design take two tiles ----

def has_both(-p: P.Inlet, -u: P.Inlet, -r: +List<P.Inlet>, m: HasIn(p, r) & HasIn(p, r)) -> HasIn(p, u <> r) & HasIn(p, u <> r):
  (a, b) = m
  (Inr{a}, Inr{b})

def has_dup(-p: P.Inlet, ins: +List<P.Inlet>, m: HasIn(p, ins)) -> HasIn(p, ins) & HasIn(p, ins):
  match ins:
    case Nil{}:
      Empty.absurd(HasIn(p, Nil{}) & HasIn(p, Nil{}), m)
    case Con{+u, +r}:
      match m:
        case Inl{+e}:
          (Inl{e}, Inl{e})
        case Inr{n}:
          has_both(p, u, r, has_dup(p, r, n))

def left_of(-a: Type, -b: Type, p: a & b) -> a:
  (x, y) = p
  x

def right_of(-a: Type, -b: Type, p: a & b) -> b:
  (x, y) = p
  y

def le_anti(a: Nat, b: Nat, +y: Yes(Nat.is_le(a, b)), +z: Yes(Nat.is_le(b, a))) -> {a == b : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      Empty.absurd({0n == 1n+q : Nat}, A.false_true(z))
    case 1n+p 0n:
      Empty.absurd({1n+p == 0n : Nat}, A.false_true(y))
    case 1n+p 1n+q:
      Equal.cong(Nat, Nat, k => 1n+k, p, q, le_anti(p, q, y, z))

def only(+p: Nat, +x: Nat, +a: Yes(M.inside(x, p, 1n))) -> {x == p : Nat}:
  le_anti(x, p, lt_succ_e(x, p, (%add_one(p) : {Nat.is_lt(x, _) == True{} : Bool} Pl.and_r(Nat.is_le(p, x), Nat.is_lt(x, Nat.add(p, 1n)), a))),
    Pl.and_l(Nat.is_le(p, x), Nat.is_lt(x, Nat.add(p, 1n)), a))

def cover_small(-s: Nat, -tx: Nat, -ty: Nat, -x: Nat, -y: Nat, e: {s == 1n : Nat}, a: Yes(M.inside(x, tx, s) && M.inside(y, ty, s))) ->
    Yes(M.inside(x, tx, 1n) && M.inside(y, ty, 1n)):
  to(M.inside(x, tx, s) && M.inside(y, ty, s), M.inside(x, tx, 1n) && M.inside(y, ty, 1n),
    Equal.cong(Nat, Bool, k => M.inside(x, tx, k) && M.inside(y, ty, k), s, 1n, e), a)

def one_place(+p: Nat, +x: Nat, +y: Nat, +a: Yes(M.inside(x, p, 1n)), +b: Yes(M.inside(y, p, 1n))) -> {x == y : Nat}:
  Equal.trans(Nat, x, p, y, only(p, x, a), Equal.sym(Nat, y, p, only(p, y, b)))

# A tile of one square covers one place.
def one_spot(t: B.Tile, +x: Nat, +y: Nat, +u: Nat, +v: Nat, +e: {B.size(B.block_of(t)) == 1n : Nat}, +a: Yes(B.covers(t, x, y)), +b: Yes(B.covers(t, u, v))) ->
    {u == x : Nat} & {v == y : Nat}:
  match t:
    case B.Tile{+c, +tx, +ty, r, i, o, ls}:
      +aa = {cover_small(B.size(c), tx, ty, x, y, e, a) : Yes(M.inside(x, tx, 1n) && M.inside(y, ty, 1n))}
      +bb = {cover_small(B.size(c), tx, ty, u, v, e, b) : Yes(M.inside(u, tx, 1n) && M.inside(v, ty, 1n))}
      (one_place(tx, u, x, Pl.and_l(M.inside(u, tx, 1n), M.inside(v, ty, 1n), bb), Pl.and_l(M.inside(x, tx, 1n), M.inside(y, ty, 1n), aa)),
        one_place(ty, v, y, Pl.and_r(M.inside(u, tx, 1n), M.inside(v, ty, 1n), bb), Pl.and_r(M.inside(x, tx, 1n), M.inside(y, ty, 1n), aa)))

def big_small(t: B.Tile) -> Yes(Nat.is_le(2n, tiles4(t))) | {B.size(B.block_of(t)) == 1n : Nat}:
  match t:
    case B.Tile{b, x, y, r, i, o, ls}:
      match b:
        case B.Smelter{}:
          Inl{{==}}
        case B.Distributor{}:
          Inl{{==}}
        case B.Driver{}:
          Inl{{==}}
        case B.Node{}:
          Inr{{==}}
        case B.Conveyor{}:
          Inr{{==}}
        case B.Titanium{}:
          Inr{{==}}
        case B.Armored{}:
          Inr{{==}}
        case B.Plastanium{}:
          Inr{{==}}
        case B.Junction{}:
          Inr{{==}}
        case B.Bridge{}:
          Inr{{==}}
        case B.Phase{}:
          Inr{{==}}
        case B.Sorter{}:
          Inr{{==}}
        case B.Inverted{}:
          Inr{{==}}
        case B.Router{}:
          Inr{{==}}
        case B.Overflow{}:
          Inr{{==}}
        case B.Underflow{}:
          Inr{{==}}
        case B.Unloader{}:
          Inr{{==}}
        case B.Void{}:
          Inr{{==}}

def on_tile(m: Maybe<&2, B.Tile>, +x: Nat, +y: Nat) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{t}:
      B.covers(t, x, y)

# Ports on the same block lie on the same tile record.
def same_tile(+ts: +List<B.Tile>, +i: Nat, +j: Nat, +t: B.Tile, +u: B.Tile, +x: Nat, +y: Nat, +e: {at(ts, i) == Some{t} : Maybe<&2, B.Tile>},
    +f: {at(ts, j) == Some{u} : Maybe<&2, B.Tile>}, +n: Yes(Nat.is_eq(i, j)), +c: Yes(B.covers(u, x, y))) -> Yes(B.covers(t, x, y)):
  to(on_tile(at(ts, i), x, y), B.covers(t, x, y), Equal.cong(Maybe<&2, B.Tile>, Bool, m => on_tile(m, x, y), at(ts, i), Some{t}, e),
    fro(on_tile(at(ts, i), x, y), on_tile(at(ts, j), x, y), Equal.cong(Nat, Bool, k => on_tile(at(ts, k), x, y), i, j, same_nat(i, j, n)),
      fro(on_tile(at(ts, j), x, y), B.covers(u, x, y), Equal.cong(Maybe<&2, B.Tile>, Bool, m => on_tile(m, x, y), at(ts, j), Some{u}, f), c)))

def two_in(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +a: Yes(B.apart(ground(tiles, ins, os))), +p: P.Inlet, +q: P.Inlet,
    m: HasIn(p, ins), n: HasIn(q, ins), +c: Yes(M.same_item(item_in(p), M.Coal{})), +e: Yes(M.same_item(item_in(q), M.Sand{})), +l: Game.Link,
    y: Yes(aims_p(B.shift(tiles), p, link_x(l), link_y(l))), z: Yes(aims_p(B.shift(tiles), q, link_x(l), link_y(l)))) -> Empty:
  +ts = {B.shift(tiles) : +List<B.Tile>}
  +i = {aim_in(ins, ts, link_x(l), link_y(l)) : Nat}
  +o = {aim_out(os, ts, link_x(l), link_y(l)) : Nat}
  two_one(Nat.add(i, o), le_sum(i, o, 2n, Inl{aim_in_two(ins, ts, p, q, m, n, c, e, link_x(l), link_y(l), y, z)}), aim_one(tiles, ins, os, a, link_x(l), link_y(l)))

def in_out(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +more: +List<P.Outlet>, +x: Nat, +y: Nat, +d: Game.Rot,
    +a: Yes(B.apart(ground(tiles, ins, P.Outlet{x, y, d} <> more))), +p: P.Inlet, m: HasIn(p, ins), +l: Game.Link,
    v: Yes(aims_p(B.shift(tiles), p, link_x(l), link_y(l))), z: Yes(aims(B.shift(tiles), x, y, d, link_x(l), link_y(l)))) -> Empty:
  +ts = {B.shift(tiles) : +List<B.Tile>}
  +i = {aim_in(ins, ts, link_x(l), link_y(l)) : Nat}
  +b = {bit(aims(ts, x, y, d, link_x(l), link_y(l))) : Nat}
  +o = {aim_out(more, ts, link_x(l), link_y(l)) : Nat}
  two_one(Nat.add(i, Nat.add(b, o)), A.add_le_add(1n, i, 1n, Nat.add(b, o), aim_in_one(ins, ts, p, m, link_x(l), link_y(l), v),
      le_sum(b, o, 1n, Inl{bit_i(aims(ts, x, y, d, link_x(l), link_y(l)), z)})),
    aim_one(tiles, ins, P.Outlet{x, y, d} <> more, a, link_x(l), link_y(l)))

# Three ports on one tile: two of them share a side, and their outside blocks overlap.
def clash(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +more: +List<P.Outlet>,
    +x1: Nat, +y1: Nat, +d1: Game.Rot, +i1: M.Item, +q1: Rate.Rate, +x2: Nat, +y2: Nat, +d2: Game.Rot, +i2: M.Item, +q2: Rate.Rate, +x3: Nat, +y3: Nat, +d3: Game.Rot,
    +a: Yes(B.apart(ground(tiles, ins, P.Outlet{x3, y3, d3} <> more))),
    m1: HasIn(P.Inlet{x1, y1, d1, i1, q1}, ins), m2: HasIn(P.Inlet{x2, y2, d2, i2, q2}, ins),
    +c1: Yes(M.same_item(i1, M.Coal{})), +c2: Yes(M.same_item(i2, M.Sand{})),
    +ex: {x2 == x1 : Nat}, +ey: {y2 == y1 : Nat}, +fx: {x3 == x1 : Nat}, +fy: {y3 == y1 : Nat}, s: Same3(d1, d2, d3)) -> Empty:
  match s:
    case Inl{g}:
      two_in(tiles, ins, P.Outlet{x3, y3, d3} <> more, a, P.Inlet{x1, y1, d1, i1, q1}, P.Inlet{x2, y2, d2, i2, q2}, m1, m2, c1, c2, mark(B.shift(tiles), x1, y1, d1),
        same_mark(B.shift(tiles), x1, y1, d1, x1, y1, d1, {==}, {==}, {==}), same_mark(B.shift(tiles), x1, y1, d1, x2, y2, d2, ex, ey, g))
    case Inr{Inl{g}}:
      in_out(tiles, ins, more, x3, y3, d3, a, P.Inlet{x1, y1, d1, i1, q1}, m1, mark(B.shift(tiles), x1, y1, d1),
        same_mark(B.shift(tiles), x1, y1, d1, x1, y1, d1, {==}, {==}, {==}), same_mark(B.shift(tiles), x1, y1, d1, x3, y3, d3, fx, fy, g))
    case Inr{Inr{g}}:
      in_out(tiles, ins, more, x3, y3, d3, a, P.Inlet{x2, y2, d2, i2, q2}, m2, mark(B.shift(tiles), x2, y2, d2),
        same_mark(B.shift(tiles), x2, y2, d2, x2, y2, d2, {==}, {==}, {==}),
        same_mark(B.shift(tiles), x2, y2, d2, x3, y3, d3, Equal.trans(Nat, x3, x1, x2, fx, Equal.sym(Nat, x2, x1, ex)), Equal.trans(Nat, y3, y1, y2, fy, Equal.sym(Nat, y2, y1, ey)), g))

def apart_or(+ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +i: Nat, +j: Nat, +u: Yes(used_of(at(ts, i), ins, os)), +v: Yes(used_of(at(ts, j), ins, os)),
    d: Yes(Nat.is_eq(i, j)) | Yes(Bool.not(Nat.is_eq(i, j))), f: Yes(Nat.is_eq(i, j)) -> Yes(Nat.is_le(2n, held_in(ts, ins, os)))) -> Yes(Nat.is_le(2n, held_in(ts, ins, os))):
  match d:
    case Inl{y}:
      f(y)
    case Inr{n}:
      held_two(ts, i, j, ins, os, n, u, v)

def big_or(+ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +i: Nat, +t: B.Tile, +u: Yes(used_of(at(ts, i), ins, os)), +e: {at(ts, i) == Some{t} : Maybe<&2, B.Tile>},
    d: Yes(Nat.is_le(2n, tiles4(t))) | {B.size(B.block_of(t)) == 1n : Nat}, f: {B.size(B.block_of(t)) == 1n : Nat} -> Yes(Nat.is_le(2n, held_in(ts, ins, os)))) ->
    Yes(Nat.is_le(2n, held_in(ts, ins, os))):
  match d:
    case Inl{y}:
      held_big(ts, i, 2n, ins, os, u, fro(used_big(2n, at(ts, i)), Nat.is_le(2n, tiles4(t)), Equal.cong(Maybe<&2, B.Tile>, Bool, m => used_big(2n, m), at(ts, i), Some{t}, e), y))
    case Inr{s}:
      f(s)

def look_move(+b: B.Bounds, +x: Nat, +y: Nat, +u: Nat, +v: Nat, +d: Game.Rot, e: {x == u : Nat} & {y == v : Nat}, l: Yes(B.looks_out(b, x, y, d))) -> Yes(B.looks_out(b, u, v, d)):
  (f, g) = e
  to(B.looks_out(b, u, y, d), B.looks_out(b, u, v, d), Equal.cong(Nat, Bool, k => B.looks_out(b, u, k, d), y, v, g),
    to(B.looks_out(b, x, y, d), B.looks_out(b, u, y, d), Equal.cong(Nat, Bool, k => B.looks_out(b, k, y, d), x, u, f), l))

def sides_box(b: B.Bounds, +x: Nat, +y: Nat, +d1: Game.Rot, +d2: Game.Rot, +d3: Game.Rot, +w: Yes(Nat.is_le(2n+lo(Pl.X{}, b), hi(Pl.X{}, b))), +h: Yes(Nat.is_le(2n+lo(Pl.Y{}, b), hi(Pl.Y{}, b))),
    +p: Yes(B.looks_out(b, x, y, d1)), +q: Yes(B.looks_out(b, x, y, d2)), +s: Yes(B.looks_out(b, x, y, d3))) -> Same3(d1, d2, d3):
  match b:
    case B.Bounds{+l, +o, +r, +t}:
      sides3(l, o, r, t, x, y, d1, d2, d3, w, h, p, q, s)

def ports_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +more: +List<P.Outlet>,
    +x1: Nat, +y1: Nat, +d1: Game.Rot, +i1: M.Item, +q1: Rate.Rate, +x2: Nat, +y2: Nat, +d2: Game.Rot, +i2: M.Item, +q2: Rate.Rate, +x3: Nat, +y3: Nat, +d3: Game.Rot,
    +b: B.Bounds, +a: Yes(B.apart(ground(tiles, ins, P.Outlet{x3, y3, d3} <> more))),
    +w: Yes(Nat.is_le(2n+lo(Pl.X{}, b), hi(Pl.X{}, b))), +h: Yes(Nat.is_le(2n+lo(Pl.Y{}, b), hi(Pl.Y{}, b))),
    m1: HasIn(P.Inlet{x1, y1, d1, i1, q1}, ins) & HasIn(P.Inlet{x1, y1, d1, i1, q1}, ins),
    m2: HasIn(P.Inlet{x2, y2, d2, i2, q2}, ins) & HasIn(P.Inlet{x2, y2, d2, i2, q2}, ins),
    +c1: Yes(M.same_item(i1, M.Coal{})), +c2: Yes(M.same_item(i2, M.Sand{})),
    s1: Stand(tiles, b, x1, y1, d1), s2: Stand(tiles, b, x2, y2, d2), s3: Stand(tiles, b, x3, y3, d3)) ->
    Yes(Nat.is_le(2n, held_in(tiles, ins, P.Outlet{x3, y3, d3} <> more))):
  (m1a, m1b) = m1
  (m2a, m2b) = m2
  (+k1, r1) = s1
  (+t1, r1b) = r1
  (+e1, r1c) = r1b
  (+v1, r1d) = r1c
  (+p1, r1e) = r1d
  (+l1, z1) = r1e
  (+k2, r2) = s2
  (+t2, r2b) = r2
  (+e2, r2c) = r2b
  (+v2, r2d) = r2c
  (+p2, r2e) = r2d
  (+l2, z2) = r2e
  (+k3, r3) = s3
  (+t3, r3b) = r3
  (+e3, r3c) = r3b
  (+v3, r3d) = r3c
  (+p3, r3e) = r3d
  (+l3, z3) = r3e
  +os = {P.Outlet{x3, y3, d3} <> more : +List<P.Outlet>}
  +u1 = {used_i(tiles, k1, t1, ins, os, e1, Pl.and_i(B.is_port(B.block_of(t1)), Bool.or(goes_in(ins, t1), goes_out(os, t1)), p1,
    or_l(goes_in(ins, t1), goes_out(os, t1), goes_in_i(ins, t1, P.Inlet{x1, y1, d1, i1, q1}, m1a, v1)))) : Yes(used_of(at(tiles, k1), ins, os))}
  +u2 = {used_i(tiles, k2, t2, ins, os, e2, Pl.and_i(B.is_port(B.block_of(t2)), Bool.or(goes_in(ins, t2), goes_out(os, t2)), p2,
    or_l(goes_in(ins, t2), goes_out(os, t2), goes_in_i(ins, t2, P.Inlet{x2, y2, d2, i2, q2}, m2a, v2)))) : Yes(used_of(at(tiles, k2), ins, os))}
  +u3 = {used_i(tiles, k3, t3, ins, os, e3, Pl.and_i(B.is_port(B.block_of(t3)), Bool.or(goes_in(ins, t3), goes_out(os, t3)), p3,
    or_r(goes_in(ins, t3), goes_out(os, t3), or_l(B.covers(t3, x3, y3), goes_out(more, t3), v3)))) : Yes(used_of(at(tiles, k3), ins, os))}
  apart_or(tiles, ins, os, k1, k2, u1, u2, Pl.decide(Nat.is_eq(k1, k2)), +n2 =>
    apart_or(tiles, ins, os, k1, k3, u1, u3, Pl.decide(Nat.is_eq(k1, k3)), +n3 =>
      big_or(tiles, ins, os, k1, t1, u1, e1, big_small(t1), +small =>
        Empty.absurd(Yes(Nat.is_le(2n, held_in(tiles, ins, os))),
          clash(tiles, ins, more, x1, y1, d1, i1, q1, x2, y2, d2, i2, q2, x3, y3, d3, a, m1b, m2b, c1, c2,
            left_of({x2 == x1 : Nat}, {y2 == y1 : Nat}, one_spot(t1, x1, y1, x2, y2, small, v1, same_tile(tiles, k1, k2, t1, t2, x2, y2, e1, e2, n2, v2))),
            right_of({x2 == x1 : Nat}, {y2 == y1 : Nat}, one_spot(t1, x1, y1, x2, y2, small, v1, same_tile(tiles, k1, k2, t1, t2, x2, y2, e1, e2, n2, v2))),
            left_of({x3 == x1 : Nat}, {y3 == y1 : Nat}, one_spot(t1, x1, y1, x3, y3, small, v1, same_tile(tiles, k1, k3, t1, t3, x3, y3, e1, e3, n3, v3))),
            right_of({x3 == x1 : Nat}, {y3 == y1 : Nat}, one_spot(t1, x1, y1, x3, y3, small, v1, same_tile(tiles, k1, k3, t1, t3, x3, y3, e1, e3, n3, v3))),
            sides_box(b, x1, y1, d1, d2, d3, w, h, l1, look_move(b, x2, y2, x1, y1, d2, one_spot(t1, x1, y1, x2, y2, small, v1, same_tile(tiles, k1, k2, t1, t2, x2, y2, e1, e2, n2, v2)), l2),
              look_move(b, x3, y3, x1, y1, d3, one_spot(t1, x1, y1, x3, y3, small, v1, same_tile(tiles, k1, k3, t1, t3, x3, y3, e1, e3, n3, v3)), l3)))))))

# ---- The check that all port blocks differ ----

def spot_no(s: Maybe<&2, B.Spot>) -> Nat:
  match s:
    case None{}:
      0n
    case Some{B.Spot{k, t}}:
      k

# The block under each outlet and each inlet, by its number in the print.
def outs_on(os: +List<P.Outlet>, +ts: +List<B.Tile>) -> +List<Nat>:
  match os:
    case Nil{}:
      Nil{}
    case Con{P.Outlet{x, y, d}, r}:
      spot_no(B.find(ts, 0n, x, y)) <> outs_on(r, ts)

def ports_on(ins: +List<P.Inlet>, +os: +List<P.Outlet>, +ts: +List<B.Tile>) -> +List<Nat>:
  match ins:
    case Nil{}:
      outs_on(os, ts)
    case Con{P.Inlet{x, y, d, i, q}, r}:
      spot_no(B.find(ts, 0n, x, y)) <> ports_on(r, os, ts)

def differ(ks: +List<Nat>) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{+k, +r}:
      Bool.not(B.has_nat(r, k)) && differ(r)

# The blocks under all inlets and outlets are pairwise different. B.legal does not ask for it.
def ports_differ(d: B.Design) -> Bool:
  match d:
    case B.Design{B.Layout{w, h, +tiles}, ins, +os, grid}:
      differ(ports_on(ins, os, tiles))

def no_p(+ts: +List<B.Tile>, p: P.Inlet) -> Nat:
  match p:
    case P.Inlet{x, y, d, i, q}:
      spot_no(B.find(ts, 0n, x, y))

def out_listed(ins: +List<P.Inlet>, +more: +List<P.Outlet>, +ts: +List<B.Tile>, +x: Nat, +y: Nat, +d: Game.Rot) ->
    Yes(B.has_nat(ports_on(ins, P.Outlet{x, y, d} <> more, ts), spot_no(B.find(ts, 0n, x, y)))):
  match ins:
    case Nil{}:
      or_l(Nat.is_eq(spot_no(B.find(ts, 0n, x, y)), spot_no(B.find(ts, 0n, x, y))), B.has_nat(outs_on(more, ts), spot_no(B.find(ts, 0n, x, y))),
        A.is_eq_refl(spot_no(B.find(ts, 0n, x, y))))
    case Con{P.Inlet{+a, +b, +c, i, q}, +r}:
      or_r(Nat.is_eq(spot_no(B.find(ts, 0n, a, b)), spot_no(B.find(ts, 0n, x, y))), B.has_nat(ports_on(r, P.Outlet{x, y, d} <> more, ts), spot_no(B.find(ts, 0n, x, y))),
        out_listed(r, more, ts, x, y, d))

def in_listed(ins: +List<P.Inlet>, +os: +List<P.Outlet>, +ts: +List<B.Tile>, +p: P.Inlet, m: HasIn(p, ins)) -> Yes(B.has_nat(ports_on(ins, os, ts), no_p(ts, p))):
  match ins:
    case Nil{}:
      Empty.absurd(Yes(B.has_nat(outs_on(os, ts), no_p(ts, p))), m)
    case Con{P.Inlet{+a, +b, +c, +i, +q}, +r}:
      match m:
        case Inl{e}:
          or_l(Nat.is_eq(spot_no(B.find(ts, 0n, a, b)), no_p(ts, p)), B.has_nat(ports_on(r, os, ts), no_p(ts, p)),
            A.is_eq_of_eq(spot_no(B.find(ts, 0n, a, b)), no_p(ts, p),
              Equal.sym(Nat, no_p(ts, p), spot_no(B.find(ts, 0n, a, b)), Equal.cong(P.Inlet, Nat, w => no_p(ts, w), p, P.Inlet{a, b, c, i, q}, e))))
        case Inr{n}:
          or_r(Nat.is_eq(spot_no(B.find(ts, 0n, a, b)), no_p(ts, p)), B.has_nat(ports_on(r, os, ts), no_p(ts, p)), in_listed(r, os, ts, p, n))

def not_listed(+ks: +List<Nat>, +a: Nat, +b: Nat, +n: Yes(Bool.not(B.has_nat(ks, a))), +h: Yes(B.has_nat(ks, b))) -> Yes(Bool.not(Nat.is_eq(a, b))):
  Pl.not_i(Nat.is_eq(a, b), y => Pl.not_yes(B.has_nat(ks, a), n,
    fro(B.has_nat(ks, a), B.has_nat(ks, b), Equal.cong(Nat, Bool, k => B.has_nat(ks, k), a, b, same_nat(a, b, y)), h)))

def ne_flip(+a: Nat, +b: Nat, n: Yes(Bool.not(Nat.is_eq(a, b)))) -> Yes(Bool.not(Nat.is_eq(b, a))):
  Pl.not_i(Nat.is_eq(b, a), y => Pl.not_yes(Nat.is_eq(a, b), n, A.is_eq_of_eq(a, b, Equal.sym(Nat, b, a, same_nat(b, a, y)))))

def ne_from(-a: Nat, -b: Nat, -c: Nat, e: {a == b : Nat}, n: Yes(Bool.not(Nat.is_eq(b, c)))) -> Yes(Bool.not(Nat.is_eq(a, c))):
  fro(Bool.not(Nat.is_eq(a, c)), Bool.not(Nat.is_eq(b, c)), Equal.cong(Nat, Bool, k => Bool.not(Nat.is_eq(k, c)), a, b, e), n)

def ne_to(-a: Nat, -b: Nat, -c: Nat, e: {a == b : Nat}, n: Yes(Bool.not(Nat.is_eq(c, b)))) -> Yes(Bool.not(Nat.is_eq(c, a))):
  fro(Bool.not(Nat.is_eq(c, a)), Bool.not(Nat.is_eq(c, b)), Equal.cong(Nat, Bool, k => Bool.not(Nat.is_eq(c, k)), a, b, e), n)

def no_move(-ts: +List<B.Tile>, -p: P.Inlet, -u: P.Inlet, e: {p == u : P.Inlet}) -> {no_p(ts, p) == no_p(ts, u) : Nat}:
  Equal.cong(P.Inlet, Nat, w => no_p(ts, w), p, u, e)

def in_out_or(+ts: +List<B.Tile>, -p: P.Inlet, -u: P.Inlet, -r: +List<P.Inlet>, -o: Nat, m: {p == u : P.Inlet} | HasIn(p, r), y: Yes(Bool.not(Nat.is_eq(no_p(ts, u), o))),
    f: HasIn(p, r) -> Yes(Bool.not(Nat.is_eq(no_p(ts, p), o)))) -> Yes(Bool.not(Nat.is_eq(no_p(ts, p), o))):
  match m:
    case Inl{e}:
      ne_from(no_p(ts, p), no_p(ts, u), o, no_move(ts, p, u, e), y)
    case Inr{n}:
      f(n)

def in_out_ne(ins: +List<P.Inlet>, +more: +List<P.Outlet>, +ts: +List<B.Tile>, +p: P.Inlet, m: HasIn(p, ins), +x: Nat, +y: Nat, +d: Game.Rot,
    +h: Yes(differ(ports_on(ins, P.Outlet{x, y, d} <> more, ts)))) -> Yes(Bool.not(Nat.is_eq(no_p(ts, p), spot_no(B.find(ts, 0n, x, y))))):
  match ins:
    case Nil{}:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(no_p(ts, p), spot_no(B.find(ts, 0n, x, y))))), m)
    case Con{P.Inlet{+a, +b, +c, +i, +q}, +r}:
      +k = {spot_no(B.find(ts, 0n, a, b)) : Nat}
      +ks = {ports_on(r, P.Outlet{x, y, d} <> more, ts) : +List<Nat>}
      in_out_or(ts, p, P.Inlet{a, b, c, i, q}, r, spot_no(B.find(ts, 0n, x, y)), m,
        not_listed(ks, k, spot_no(B.find(ts, 0n, x, y)), Pl.and_l(Bool.not(B.has_nat(ks, k)), differ(ks), h), out_listed(r, more, ts, x, y, d)),
        n => in_out_ne(r, more, ts, p, n, x, y, d, Pl.and_r(Bool.not(B.has_nat(ks, k)), differ(ks), h)))

def in_in_ne(ins: +List<P.Inlet>, +os: +List<P.Outlet>, +ts: +List<B.Tile>, +p: P.Inlet, +q: P.Inlet, m: HasIn(p, ins), n: HasIn(q, ins),
    c: Yes(M.same_item(item_in(p), M.Coal{})), e: Yes(M.same_item(item_in(q), M.Sand{})), +h: Yes(differ(ports_on(ins, os, ts)))) ->
    Yes(Bool.not(Nat.is_eq(no_p(ts, p), no_p(ts, q)))):
  match ins:
    case Nil{}:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(no_p(ts, p), no_p(ts, q)))), m)
    case Con{P.Inlet{+a, +b, +d, +i, +g}, +r}:
      match m n:
        case Inl{f} Inl{l}:
          Empty.absurd(Yes(Bool.not(Nat.is_eq(no_p(ts, p), no_p(ts, q)))),
            coal_sand(i, item_move(p, P.Inlet{a, b, d, i, g}, M.Coal{}, f, c), item_move(q, P.Inlet{a, b, d, i, g}, M.Sand{}, l, e)))
        case Inl{f} Inr{l}:
          ne_from(no_p(ts, p), spot_no(B.find(ts, 0n, a, b)), no_p(ts, q), no_move(ts, p, P.Inlet{a, b, d, i, g}, f),
            not_listed(ports_on(r, os, ts), spot_no(B.find(ts, 0n, a, b)), no_p(ts, q),
              Pl.and_l(Bool.not(B.has_nat(ports_on(r, os, ts), spot_no(B.find(ts, 0n, a, b)))), differ(ports_on(r, os, ts)), h), in_listed(r, os, ts, q, l)))
        case Inr{f} Inl{l}:
          ne_to(no_p(ts, q), spot_no(B.find(ts, 0n, a, b)), no_p(ts, p), no_move(ts, q, P.Inlet{a, b, d, i, g}, l),
            ne_flip(spot_no(B.find(ts, 0n, a, b)), no_p(ts, p), not_listed(ports_on(r, os, ts), spot_no(B.find(ts, 0n, a, b)), no_p(ts, p),
              Pl.and_l(Bool.not(B.has_nat(ports_on(r, os, ts), spot_no(B.find(ts, 0n, a, b)))), differ(ports_on(r, os, ts)), h), in_listed(r, os, ts, p, f))))
        case Inr{f} Inr{l}:
          in_in_ne(r, os, ts, p, q, f, l, c, e, Pl.and_r(Bool.not(B.has_nat(ports_on(r, os, ts), spot_no(B.find(ts, 0n, a, b)))), differ(ports_on(r, os, ts)), h))

def no_is(-ts: +List<B.Tile>, -x: Nat, -y: Nat, -i: Nat, -t: B.Tile, e: {B.find(ts, 0n, x, y) == Some{B.Spot{i, t}} : Maybe<&2, B.Spot>}) -> {spot_no(B.find(ts, 0n, x, y)) == i : Nat}:
  Equal.cong(Maybe<&2, B.Spot>, Nat, s => spot_no(s), B.find(ts, 0n, x, y), Some{B.Spot{i, t}}, e)

def ne_both(+a: Nat, +b: Nat, +i: Nat, +j: Nat, e: {a == i : Nat}, f: {b == j : Nat}, n: Yes(Bool.not(Nat.is_eq(a, b)))) -> Yes(Bool.not(Nat.is_eq(i, j))):
  ne_from(i, a, j, Equal.sym(Nat, a, i, e), ne_to(j, b, a, Equal.sym(Nat, b, j, f), n))

# Three ports on three blocks take three tiles.
def ports_go3(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +more: +List<P.Outlet>,
    +x1: Nat, +y1: Nat, +d1: Game.Rot, +i1: M.Item, +q1: Rate.Rate, +x2: Nat, +y2: Nat, +d2: Game.Rot, +i2: M.Item, +q2: Rate.Rate, +x3: Nat, +y3: Nat, +d3: Game.Rot,
    +b: B.Bounds, +a: Yes(B.apart(ground(tiles, ins, P.Outlet{x3, y3, d3} <> more))),
    +w: Yes(Nat.is_le(2n+lo(Pl.X{}, b), hi(Pl.X{}, b))), +h: Yes(Nat.is_le(2n+lo(Pl.Y{}, b), hi(Pl.Y{}, b))),
    m1: HasIn(P.Inlet{x1, y1, d1, i1, q1}, ins) & HasIn(P.Inlet{x1, y1, d1, i1, q1}, ins),
    m2: HasIn(P.Inlet{x2, y2, d2, i2, q2}, ins) & HasIn(P.Inlet{x2, y2, d2, i2, q2}, ins),
    +c1: Yes(M.same_item(i1, M.Coal{})), +c2: Yes(M.same_item(i2, M.Sand{})),
    +n12: Yes(Bool.not(Nat.is_eq(spot_no(B.find(tiles, 0n, x1, y1)), spot_no(B.find(tiles, 0n, x2, y2))))),
    +n13: Yes(Bool.not(Nat.is_eq(spot_no(B.find(tiles, 0n, x1, y1)), spot_no(B.find(tiles, 0n, x3, y3))))),
    +n23: Yes(Bool.not(Nat.is_eq(spot_no(B.find(tiles, 0n, x2, y2)), spot_no(B.find(tiles, 0n, x3, y3))))),
    s1: Stand(tiles, b, x1, y1, d1), s2: Stand(tiles, b, x2, y2, d2), s3: Stand(tiles, b, x3, y3, d3)) ->
    Yes(Nat.is_le(3n, held_in(tiles, ins, P.Outlet{x3, y3, d3} <> more))):
  (m1a, m1b) = m1
  (m2a, m2b) = m2
  (+k1, r1) = s1
  (+t1, r1b) = r1
  (+e1, r1c) = r1b
  (+v1, r1d) = r1c
  (+p1, r1e) = r1d
  (+l1, z1) = r1e
  (+k2, r2) = s2
  (+t2, r2b) = r2
  (+e2, r2c) = r2b
  (+v2, r2d) = r2c
  (+p2, r2e) = r2d
  (+l2, z2) = r2e
  (+k3, r3) = s3
  (+t3, r3b) = r3
  (+e3, r3c) = r3b
  (+v3, r3d) = r3c
  (+p3, r3e) = r3d
  (+l3, z3) = r3e
  +w1 = {no_is(tiles, x1, y1, k1, t1, z1) : {spot_no(B.find(tiles, 0n, x1, y1)) == k1 : Nat}}
  +w2 = {no_is(tiles, x2, y2, k2, t2, z2) : {spot_no(B.find(tiles, 0n, x2, y2)) == k2 : Nat}}
  +w3 = {no_is(tiles, x3, y3, k3, t3, z3) : {spot_no(B.find(tiles, 0n, x3, y3)) == k3 : Nat}}
  +os = {P.Outlet{x3, y3, d3} <> more : +List<P.Outlet>}
  +u1 = {used_i(tiles, k1, t1, ins, os, e1, Pl.and_i(B.is_port(B.block_of(t1)), Bool.or(goes_in(ins, t1), goes_out(os, t1)), p1,
    or_l(goes_in(ins, t1), goes_out(os, t1), goes_in_i(ins, t1, P.Inlet{x1, y1, d1, i1, q1}, m1a, v1)))) : Yes(used_of(at(tiles, k1), ins, os))}
  +u2 = {used_i(tiles, k2, t2, ins, os, e2, Pl.and_i(B.is_port(B.block_of(t2)), Bool.or(goes_in(ins, t2), goes_out(os, t2)), p2,
    or_l(goes_in(ins, t2), goes_out(os, t2), goes_in_i(ins, t2, P.Inlet{x2, y2, d2, i2, q2}, m2a, v2)))) : Yes(used_of(at(tiles, k2), ins, os))}
  +u3 = {used_i(tiles, k3, t3, ins, os, e3, Pl.and_i(B.is_port(B.block_of(t3)), Bool.or(goes_in(ins, t3), goes_out(os, t3)), p3,
    or_r(goes_in(ins, t3), goes_out(os, t3), or_l(B.covers(t3, x3, y3), goes_out(more, t3), v3)))) : Yes(used_of(at(tiles, k3), ins, os))}
  held_three(tiles, k1, k2, k3, ins, os,
    ne_both(spot_no(B.find(tiles, 0n, x1, y1)), spot_no(B.find(tiles, 0n, x2, y2)), k1, k2, w1, w2, n12),
    ne_both(spot_no(B.find(tiles, 0n, x1, y1)), spot_no(B.find(tiles, 0n, x3, y3)), k1, k3, w1, w3, n13),
    ne_both(spot_no(B.find(tiles, 0n, x2, y2)), spot_no(B.find(tiles, 0n, x3, y3)), k2, k3, w2, w3, n23), u1, u2, u3)

def area(d: B.Design) -> Nat:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, os, grid}:
      area_of(B.bounds(tiles))

# What B.legal says of the ports.
def Ports(-tiles: +List<B.Tile>, -ins: +List<P.Inlet>, -os: +List<P.Outlet>) -> Type:
  Yes(Nat.is_le(2n, held_in(tiles, ins, os))) & (Yes(differ(ports_on(ins, os, tiles))) -> Yes(Nat.is_le(3n, held_in(tiles, ins, os))))

def Four(-p: P.Inlet, -ins: +List<P.Inlet>) -> Type:
  (HasIn(p, ins) & HasIn(p, ins)) & ((HasIn(p, ins) & HasIn(p, ins)) & ((HasIn(p, ins) & HasIn(p, ins)) & HasIn(p, ins)))

def four_more(-p: P.Inlet, +ins: +List<P.Inlet>, m: HasIn(p, ins) & HasIn(p, ins), n: HasIn(p, ins) & HasIn(p, ins)) -> Four(p, ins):
  (a, b) = m
  (c, d) = n
  (has_dup(p, ins, a), (has_dup(p, ins, b), (has_dup(p, ins, c), d)))

def four_go(-p: P.Inlet, +ins: +List<P.Inlet>, m: HasIn(p, ins) & HasIn(p, ins)) -> Four(p, ins):
  (a, b) = m
  four_more(p, ins, has_dup(p, ins, a), has_dup(p, ins, b))

def four(-p: P.Inlet, +ins: +List<P.Inlet>, m: HasIn(p, ins)) -> Four(p, ins):
  four_go(p, ins, has_dup(p, ins, m))

def ports_mid(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +more: +List<P.Outlet>, p1: P.Inlet, p2: P.Inlet, +x3: Nat, +y3: Nat, +d3: Game.Rot,
    +a: Yes(B.apart(ground(tiles, ins, P.Outlet{x3, y3, d3} <> more))),
    +w: Yes(Nat.is_le(2n+lo(Pl.X{}, B.bounds(tiles)), hi(Pl.X{}, B.bounds(tiles)))), +h: Yes(Nat.is_le(2n+lo(Pl.Y{}, B.bounds(tiles)), hi(Pl.Y{}, B.bounds(tiles)))),
    +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: Yes(B.outlet_at(B.find(tiles, 0n, x3, y3), B.bounds(tiles), x3, y3, d3)),
    +c1: Yes(M.same_item(item_in(p1), M.Coal{})), +c2: Yes(M.same_item(item_in(p2), M.Sand{})), m1: Four(p1, ins), m2: Four(p2, ins)) ->
    Ports(tiles, ins, P.Outlet{x3, y3, d3} <> more):
  match p1 p2:
    case P.Inlet{+x1, +y1, +e1, +i1, +q1} P.Inlet{+x2, +y2, +e2, +i2, +q2}:
      (a1, b1) = m1
      (b1a, b1b) = b1
      (b1c, b1d) = b1a
      (b1e, b1f) = b1b
      (g1, h1) = b1e
      (a2, b2) = m2
      (b2a, b2b) = b2
      (b2c, b2d) = b2a
      (b2e, b2f) = b2b
      (g2, h2) = b2e
      +b = {B.bounds(tiles) : B.Bounds}
      +f = {P.Inlet{x1, y1, e1, i1, q1} : P.Inlet}
      +g = {P.Inlet{x2, y2, e2, i2, q2} : P.Inlet}
      +o1 = {in_ok(ins, tiles, b, f, b1f, ok) : Yes(B.inlet_at(B.find(tiles, 0n, x1, y1), b, x1, y1, e1, i1, q1))}
      +o2 = {in_ok(ins, tiles, b, g, b2f, ok) : Yes(B.inlet_at(B.find(tiles, 0n, x2, y2), b, x2, y2, e2, i2, q2))}
      (ports_go(tiles, ins, more, x1, y1, e1, i1, q1, x2, y2, e2, i2, q2, x3, y3, d3, b, a, w, h, a1, a2, c1, c2,
          stand_in(B.find(tiles, 0n, x1, y1), tiles, b, x1, y1, e1, i1, q1, {==}, found(tiles, 0n, tiles, x1, y1, {==}), o1),
          stand_in(B.find(tiles, 0n, x2, y2), tiles, b, x2, y2, e2, i2, q2, {==}, found(tiles, 0n, tiles, x2, y2, {==}), o2),
          stand_out(B.find(tiles, 0n, x3, y3), tiles, b, x3, y3, d3, {==}, found(tiles, 0n, tiles, x3, y3, {==}), ov)),
        +n => ports_go3(tiles, ins, more, x1, y1, e1, i1, q1, x2, y2, e2, i2, q2, x3, y3, d3, b, a, w, h, (b1c, b1d), (b2c, b2d), c1, c2,
          in_in_ne(ins, P.Outlet{x3, y3, d3} <> more, tiles, f, g, g1, g2, c1, c2, n),
          in_out_ne(ins, more, tiles, f, h1, x3, y3, d3, n), in_out_ne(ins, more, tiles, g, h2, x3, y3, d3, n),
          stand_in(B.find(tiles, 0n, x1, y1), tiles, b, x1, y1, e1, i1, q1, {==}, found(tiles, 0n, tiles, x1, y1, {==}), o1),
          stand_in(B.find(tiles, 0n, x2, y2), tiles, b, x2, y2, e2, i2, q2, {==}, found(tiles, 0n, tiles, x2, y2, {==}), o2),
          stand_out(B.find(tiles, 0n, x3, y3), tiles, b, x3, y3, d3, {==}, found(tiles, 0n, tiles, x3, y3, {==}), ov)))

def ports_picked(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +more: +List<P.Outlet>, +x3: Nat, +y3: Nat, +d3: Game.Rot,
    +a: Yes(B.apart(ground(tiles, ins, P.Outlet{x3, y3, d3} <> more))),
    +w: Yes(Nat.is_le(2n+lo(Pl.X{}, B.bounds(tiles)), hi(Pl.X{}, B.bounds(tiles)))), +h: Yes(Nat.is_le(2n+lo(Pl.Y{}, B.bounds(tiles)), hi(Pl.Y{}, B.bounds(tiles)))),
    +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: Yes(B.outlet_at(B.find(tiles, 0n, x3, y3), B.bounds(tiles), x3, y3, d3)),
    c: Picked(ins, M.Coal{}), s: Picked(ins, M.Sand{})) -> Ports(tiles, ins, P.Outlet{x3, y3, d3} <> more):
  (+p1, r1) = c
  (m1, c1) = r1
  (+p2, r2) = s
  (m2, c2) = r2
  ports_mid(tiles, ins, more, p1, p2, x3, y3, d3, a, w, h, ok, ov, c1, c2, four(p1, ins, m1), four(p2, ins, m2))

def ports_all(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, os: +List<P.Outlet>, +a: Yes(B.apart(ground(tiles, ins, os))),
    +n: Yes(Nat.is_lt(0n, B.smelters(tiles))), +so: Yes(B.some_outlet(os)), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))),
    +ov: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +c: Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Coal{}))), +s: Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Sand{})))) ->
    Ports(tiles, ins, os):
  match os:
    case Nil{}:
      Empty.absurd(Ports(tiles, ins, Nil{}), A.false_true(so))
    case Con{P.Outlet{+x, +y, +d}, +more}:
      +b = {B.bounds(tiles) : B.Bounds}
      +k = {to(Nat.is_lt(0n, B.smelters(tiles)), Nat.is_lt(0n, smelter_count(tiles)), Equal.cong(Nat, Bool, z => Nat.is_lt(0n, z), B.smelters(tiles), smelter_count(tiles), smelters_are(tiles)), n) :
        Yes(Nat.is_lt(0n, smelter_count(tiles)))}
      ports_picked(tiles, ins, more, x, y, d, a, roomy(tiles, Pl.X{}, lo(Pl.X{}, b), hi(Pl.X{}, b), box_floor(tiles, Pl.X{}), box_roof(tiles, Pl.X{}), k),
        roomy(tiles, Pl.Y{}, lo(Pl.Y{}, b), hi(Pl.Y{}, b), box_floor(tiles, Pl.Y{}), box_roof(tiles, Pl.Y{}), k), ok,
        Pl.and_l(B.outlet_at(B.find(tiles, 0n, x, y), b, x, y, d), B.outlets_ok(more, tiles, b), ov), pick(ins, M.Coal{}, c), pick(ins, M.Sand{}, s))

# ---- The laws ----

def groups_enough(a: Nat, +d: Nat, r: Nat) -> Yes(Nat.is_le(a, Nat.add(Nat.mul(F.groups(a, d, r), 1n+d), r))):
  match a r:
    case 0n +r:
      A.zero_le(r)
    case 1n++p 0n:
      %Equal.sym(Nat, Nat.add(Nat.add(d, Nat.mul(F.groups(p, d, d), 1n+d)), 0n), Nat.add(d, Nat.mul(F.groups(p, d, d), 1n+d)),
        A.add_zero(Nat.add(d, Nat.mul(F.groups(p, d, d), 1n+d)))) : {Nat.is_le(p, _) == True{} : Bool}
      %A.add_comm(Nat.mul(F.groups(p, d, d), 1n+d), d) : {Nat.is_le(p, _) == True{} : Bool}
      groups_enough(p, d, d)
    case 1n++p 1n++q:
      %Equal.sym(Nat, Nat.add(Nat.mul(F.groups(p, d, q), 1n+d), 1n+q), 1n+Nat.add(Nat.mul(F.groups(p, d, q), 1n+d), q),
        A.add_succ(Nat.mul(F.groups(p, d, q), 1n+d), q)) : {Nat.is_le(1n+p, _) == True{} : Bool}
      groups_enough(p, d, q)

# F.poles(m) is (m + 1) / 14 rounded up: with F.groups_le, the least n with m + 1 <= 14 n.
def poles_enough(+m: Nat) -> Yes(Nat.is_le(1n+m, Nat.mul(F.poles(m), 14n))):
  %A.add_zero(Nat.mul(F.poles(m), 14n)) : {Nat.is_le(1n+m, _) == True{} : Bool}
  groups_enough(1n+m, 13n, 0n)

# The floor: four tiles per powered smelter, p for the ports, and a node for
# every 14 of the powered smelters and the supply, rounded up.
def floor(+m: Nat, +p: Nat) -> Nat:
  Nat.add(Nat.mul(4n, m), Nat.add(p, F.poles(m)))

def legal_ports(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, q: Rate.Request,
    +a: Yes(B.apart(ground(tiles, ins, os))), +y: Yes(B.ports_ok(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q))) -> Yes(tiled(tiles)) & Ports(tiles, ins, os):
  match q:
    case Rate.Request{wanted, +coal, +sand}:
      +y1 = {Pl.and_r(B.box_ok(B.bounds(tiles)), (Nat.is_lt(0n, B.smelters(tiles)) && (B.some_outlet(os) && (B.inlets_ok(ins, tiles, B.bounds(tiles)) && (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))))))))), y) : Yes((Nat.is_lt(0n, B.smelters(tiles)) && (B.some_outlet(os) && (B.inlets_ok(ins, tiles, B.bounds(tiles)) && (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))))))))))}
      +y2 = {Pl.and_r(Nat.is_lt(0n, B.smelters(tiles)), (B.some_outlet(os) && (B.inlets_ok(ins, tiles, B.bounds(tiles)) && (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))))))))), y1) : Yes((B.some_outlet(os) && (B.inlets_ok(ins, tiles, B.bounds(tiles)) && (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))))))))))}
      +y3 = {Pl.and_r(B.some_outlet(os), (B.inlets_ok(ins, tiles, B.bounds(tiles)) && (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))))))), y2) : Yes((B.inlets_ok(ins, tiles, B.bounds(tiles)) && (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))))))))}
      +y4 = {Pl.and_r(B.inlets_ok(ins, tiles, B.bounds(tiles)), (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))))))), y3) : Yes((B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))))))))}
      +y5 = {Pl.and_r(B.outlets_ok(os, tiles, B.bounds(tiles)), (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))))), y4) : Yes((Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))))))}
      +y6 = {Pl.and_r(Rate.is_le(P.total(ins, M.Coal{}), coal), (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))))), y5) : Yes((Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))))))}
      +y7 = {Pl.and_r(Rate.is_le(P.total(ins, M.Sand{}), sand), (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))), y6) : Yes((B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))))}
      +y8 = {Pl.and_r(B.minimal(B.inlets_of(ins, M.Coal{}), coal), (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))), y7) : Yes((B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))))}
      (smelt_some(tiles, Pl.and_l(Nat.is_lt(0n, B.smelters(tiles)), (B.some_outlet(os) && (B.inlets_ok(ins, tiles, B.bounds(tiles)) && (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))))))))), y1)),
        ports_all(tiles, ins, os, a, Pl.and_l(Nat.is_lt(0n, B.smelters(tiles)), (B.some_outlet(os) && (B.inlets_ok(ins, tiles, B.bounds(tiles)) && (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))))))))), y1), Pl.and_l(B.some_outlet(os), (B.inlets_ok(ins, tiles, B.bounds(tiles)) && (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))))))), y2),
          Pl.and_l(B.inlets_ok(ins, tiles, B.bounds(tiles)), (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))))))), y3),
          Pl.and_l(B.outlets_ok(os, tiles, B.bounds(tiles)), (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))))), y4),
          minimal_some(B.inlets_of(ins, M.Coal{}), coal, Pl.and_l(B.minimal(B.inlets_of(ins, M.Coal{}), coal), (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))), y7)),
          minimal_some(B.inlets_of(ins, M.Sand{}), sand, Pl.and_l(B.minimal(B.inlets_of(ins, M.Sand{}), sand), (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))), y8))))

def more_ports(+m: Nat, +p: Nat, +r: Nat, h: Yes(Nat.is_le(p, r))) -> Yes(Nat.is_le(floor(m, p), F.ports_with(m, r))):
  A.add_le_add_l(Nat.mul(4n, m), Nat.add(p, F.poles(m)), Nat.add(r, F.poles(m)), A.add_le_add(p, r, F.poles(m), F.poles(m), h, A.le_refl(F.poles(m))))

def Laws(+d: B.Design) -> Type:
  Yes(Nat.is_le(floor(powered(d), held(d)), area(d))) & (Yes(Nat.is_le(floor(powered(d), 2n), area(d))) &
    (Yes(ports_differ(d)) -> Yes(Nat.is_le(floor(powered(d), 3n), area(d)))))

def laws_go(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>,
    +a: Yes(B.apart(ground(tiles, ins, os))), +m: Yes(Nat.is_lt(0n, powered(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), f: Yes(tiled(tiles)) & Ports(tiles, ins, os)) -> Laws(B.Design{B.Layout{w, h, tiles}, ins, os, grid}):
  (+t, r) = f
  (two, three) = r
  +p = {powered(B.Design{B.Layout{w, h, tiles}, ins, os, grid}) : Nat}
  +g = {held_in(tiles, ins, os) : Nat}
  +base = {box_room(w, h, tiles, ins, os, grid, a, t, m) : Yes(Nat.is_le(floor(p, g), area_of(B.bounds(tiles))))}
  (base, (A.le_trans(floor(p, 2n), floor(p, g), area_of(B.bounds(tiles)), more_ports(p, 2n, g, two), base),
    n => A.le_trans(floor(p, 3n), floor(p, g), area_of(B.bounds(tiles)), more_ports(p, 3n, g, three(n)), base)))

# From B.legal alone.
def laws(+d: B.Design, +q: Rate.Request, +m: Yes(Nat.is_lt(0n, powered(d))), +y: Yes(B.legal(d, q))) -> Laws(d):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +os, +grid}:
      +a = {Pl.and_r(B.all_modelled(tiles), B.apart(ground(tiles, ins, os)), Pl.and_l(B.placed(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), B.ports_ok(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q), y)) : Yes(B.apart(ground(tiles, ins, os)))}
      laws_go(w, h, tiles, ins, os, grid, a, m, legal_ports(w, h, tiles, ins, os, grid, q, a, Pl.and_r(B.placed(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), B.ports_ok(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q), y)))

def first_law(-d: B.Design, l: Laws(d)) -> Yes(Nat.is_le(floor(powered(d), held(d)), area(d))):
  (a, r) = l
  a

def second_law(-d: B.Design, l: Laws(d)) -> Yes(Nat.is_le(floor(powered(d), 2n), area(d))):
  (a, r) = l
  (b, c) = r
  b

def third_law(-d: B.Design, l: Laws(d), n: Yes(ports_differ(d))) -> Yes(Nat.is_le(floor(powered(d), 3n), area(d))):
  (a, r) = l
  (b, c) = r
  c(n)

def works_legal(+q: Rate.Request, +d: B.Design, +n: Nat, w: L.works(q, d, n)) -> Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))):
  left_of(Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), (@l:B.Luck -> B.serves(B.Job{d, M.Nominal{}, l}, q, n) &
    T.busy_on(~B.Live, ~B.step, ~L.dial, B.init(B.Job{d, M.Float{}, l}), q, n)), L.works_works1(q, d, n, w))

# The general law: the ports take the tiles of the blocks they lie on.
def floor_held(+q: Rate.Request, +d: B.Design, +n: Nat, +m: Yes(Nat.is_lt(0n, powered(d))), w: L.works(q, d, n)) ->
    Yes(Nat.is_le(floor(powered(d), held(d)), area(d))):
  first_law(d, laws(d, M.split(q, Nat.sub(n, 1n)), m, works_legal(q, d, n, w)))

# Law one, for every design with L.works: 4 m + 2 + ceil((m + 1) / 14) tiles.
def floor_shared(+q: Rate.Request, +d: B.Design, +n: Nat, +m: Yes(Nat.is_lt(0n, powered(d))), w: L.works(q, d, n)) ->
    Yes(Nat.is_le(floor(powered(d), 2n), area(d))):
  second_law(d, laws(d, M.split(q, Nat.sub(n, 1n)), m, works_legal(q, d, n, w)))

# Law two, if no block is two ports: 4 m + 3 + ceil((m + 1) / 14) tiles.
def floor_differ(+q: Rate.Request, +d: B.Design, +n: Nat, +m: Yes(Nat.is_lt(0n, powered(d))), +p: Yes(ports_differ(d)), w: L.works(q, d, n)) ->
    Yes(Nat.is_le(floor(powered(d), 3n), area(d))):
  third_law(d, laws(d, M.split(q, Nat.sub(n, 1n)), m, works_legal(q, d, n, w)), p)
