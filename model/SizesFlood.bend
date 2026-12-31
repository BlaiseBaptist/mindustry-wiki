import Base
import ./Arith.bend as A
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./SharedSize.bend as S
import ./SizesKind.bend as K

# The flood of SizesKind.bend is complete: it holds its start, and with a place every place that comes next.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- Lists of places ----

def or_as(a: Bool, -b: Bool, -c: Bool) -> {(a || (b || c)) == ((a || b) || c) : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def has_keep(b: Bool, +c: S.Cell, +r: +List<S.Cell>, +x: S.Cell, +m: +List<S.Cell>, +q: +List<S.Cell>, e: {S.has(r, x) == (S.has(q, x) || S.has(m, x)) : Bool}) ->
    {S.has(S.keep(b, c, r), x) == (S.has(S.keep(b, c, q), x) || S.has(m, x)) : Bool}:
  match b:
    case True{}:
      %Equal.sym(Bool, S.has(r, x), S.has(q, x) || S.has(m, x), e) : {(S.same(c, x) || _) == ((S.same(c, x) || S.has(q, x)) || S.has(m, x)) : Bool}
      or_as(S.same(c, x), S.has(q, x), S.has(m, x))
    case False{}:
      e

# What `next` puts before the rest.
def fars_split(ps: +List<K.Pt>, +a: K.Role, +rs: +List<K.Row>, +m: +List<S.Cell>, +x: S.Cell) ->
    {S.has(K.fars(ps, a, rs, m), x) == (S.has(K.fars(ps, a, rs, Nil{}), x) || S.has(m, x)) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{K.Pt{+d, +c}, +r}:
      has_keep(K.flies(a, d, K.kind_at(rs, c)), c, K.fars(r, a, rs, m), x, m, K.fars(r, a, rs, Nil{}), fars_split(r, a, rs, m, x))

def nears_split(ps: +List<K.Pt>, +raw: Bool, +a: K.Role, +rs: +List<K.Row>, +m: +List<S.Cell>, +x: S.Cell) ->
    {S.has(K.nears(ps, raw, a, rs, m), x) == (S.has(K.nears(ps, raw, a, rs, Nil{}), x) || S.has(m, x)) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{K.Pt{+d, +c}, +r}:
      has_keep(K.beside(raw, a, d, K.kind_at(rs, c)), c, K.nears(r, raw, a, rs, m), x, m, K.nears(r, raw, a, rs, Nil{}), nears_split(r, raw, a, rs, m, x))

def row_split(+raw: Bool, +a: K.Role, +near: +List<K.Pt>, +far: +List<K.Pt>, +rs: +List<K.Row>, +m: +List<S.Cell>, +x: S.Cell) ->
    {S.has(K.from_row(raw, a, near, far, rs, m), x) == (S.has(K.from_row(raw, a, near, far, rs, Nil{}), x) || S.has(m, x)) : Bool}:
  +n0 = S.has(K.nears(near, raw, a, rs, Nil{}), x)
  +f0 = S.has(K.fars(far, a, rs, Nil{}), x)
  +fm = S.has(K.fars(far, a, rs, m), x)
  %Equal.sym(Bool, S.has(K.nears(near, raw, a, rs, K.fars(far, a, rs, m)), x), n0 || fm, nears_split(near, raw, a, rs, K.fars(far, a, rs, m), x)) :
    {_ == (S.has(K.nears(near, raw, a, rs, K.fars(far, a, rs, Nil{})), x) || S.has(m, x)) : Bool}
  %Equal.sym(Bool, S.has(K.nears(near, raw, a, rs, K.fars(far, a, rs, Nil{})), x), n0 || f0, nears_split(near, raw, a, rs, K.fars(far, a, rs, Nil{}), x)) :
    {(n0 || fm) == (_ || S.has(m, x)) : Bool}
  %Equal.sym(Bool, fm, f0 || S.has(m, x), fars_split(far, a, rs, m, x)) : {(n0 || _) == ((n0 || f0) || S.has(m, x)) : Bool}
  or_as(n0, f0, S.has(m, x))

def next_pick(b: Bool, +raw: Bool, +k: K.Role, +n: +List<K.Pt>, +f: +List<K.Pt>, +r: +List<K.Row>, +rs: +List<K.Row>, +c: S.Cell, +m: +List<S.Cell>, +x: S.Cell,
    e: {S.has(K.next(r, raw, rs, c, m), x) == (S.has(K.next(r, raw, rs, c, Nil{}), x) || S.has(m, x)) : Bool}) ->
    {S.has(K.either_list(b, u => K.from_row(raw, k, n, f, rs, m), u => K.next(r, raw, rs, c, m)), x) ==
      (S.has(K.either_list(b, u => K.from_row(raw, k, n, f, rs, Nil{}), u => K.next(r, raw, rs, c, Nil{})), x) || S.has(m, x)) : Bool}:
  match b:
    case True{}:
      row_split(raw, k, n, f, rs, m, x)
    case False{}:
      e

def next_split(qs: +List<K.Row>, +raw: Bool, +rs: +List<K.Row>, +c: S.Cell, +m: +List<S.Cell>, +x: S.Cell) ->
    {S.has(K.next(qs, raw, rs, c, m), x) == (S.has(K.next(qs, raw, rs, c, Nil{}), x) || S.has(m, x)) : Bool}:
  match qs:
    case Nil{}:
      {==}
    case Con{K.Row{+b, +k, +n, +f, o}, +r}:
      next_pick(S.same(b, c), raw, k, n, f, r, rs, c, m, x, next_split(r, raw, rs, c, m, x))

# ---- The invariant ----

# Each of bs is seen or still to do.
def known(bs: +List<S.Cell>, +seen: +List<S.Cell>, +todo: +List<S.Cell>) -> Bool:
  match bs:
    case Nil{}:
      True{}
    case Con{+b, r}:
      (S.has(seen, b) || S.has(todo, b)) && known(r, seen, todo)

# What comes next after each of ws is seen or still to do.
def kept(ws: +List<S.Cell>, +raw: Bool, +rs: +List<K.Row>, +seen: +List<S.Cell>, +todo: +List<S.Cell>) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{+a, r}:
      known(K.next(rs, raw, rs, a, Nil{}), seen, todo) && kept(r, raw, rs, seen, todo)

def move_has(+cs: +List<S.Cell>, +c: S.Cell, +b: S.Cell, +y: Yes(S.has(cs, c)), +e: Yes(S.same(c, b))) -> Yes(S.has(cs, b)):
  %S.same_eq(c, b, e) : Yes(S.has(cs, _))
  y

# c was seen already.
def old_one(+b: S.Cell, +seen: +List<S.Cell>, +c: S.Cell, +r: +List<S.Cell>, +h: Yes(S.has(seen, c)), y: Yes(S.has(seen, b) || S.has(c <> r, b))) -> Yes(S.has(seen, b) || S.has(r, b)):
  S.either(S.has(seen, b), S.same(c, b) || S.has(r, b), Yes(S.has(seen, b) || S.has(r, b)), y, z => PF.or_l(S.has(seen, b), S.has(r, b), z),
    z => S.either(S.same(c, b), S.has(r, b), Yes(S.has(seen, b) || S.has(r, b)), z, +w => PF.or_l(S.has(seen, b), S.has(r, b), move_has(seen, c, b, h, w)), w => PF.or_r(S.has(seen, b), S.has(r, b), w)))

def old_known(bs: +List<S.Cell>, +seen: +List<S.Cell>, +c: S.Cell, +r: +List<S.Cell>, +h: Yes(S.has(seen, c)), +y: Yes(known(bs, seen, c <> r))) -> Yes(known(bs, seen, r)):
  match bs:
    case Nil{}:
      {==}
    case Con{+b, +q}:
      Pl.and_i(S.has(seen, b) || S.has(r, b), known(q, seen, r), old_one(b, seen, c, r, h, Pl.and_l(S.has(seen, b) || S.has(c <> r, b), known(q, seen, c <> r), y)),
        old_known(q, seen, c, r, h, Pl.and_r(S.has(seen, b) || S.has(c <> r, b), known(q, seen, c <> r), y)))

def old_kept(ws: +List<S.Cell>, +raw: Bool, +rs: +List<K.Row>, +seen: +List<S.Cell>, +c: S.Cell, +r: +List<S.Cell>, +h: Yes(S.has(seen, c)), +y: Yes(kept(ws, raw, rs, seen, c <> r))) -> Yes(kept(ws, raw, rs, seen, r)):
  match ws:
    case Nil{}:
      {==}
    case Con{+a, +q}:
      +n = {K.next(rs, raw, rs, a, Nil{}) : +List<S.Cell>}
      Pl.and_i(known(n, seen, r), kept(q, raw, rs, seen, r), old_known(n, seen, c, r, h, Pl.and_l(known(n, seen, c <> r), kept(q, raw, rs, seen, c <> r), y)),
        old_kept(q, raw, rs, seen, c, r, h, Pl.and_r(known(n, seen, c <> r), kept(q, raw, rs, seen, c <> r), y)))

# c is new: it is seen now, and what comes after it is to do.
def in_next(+raw: Bool, +rs: +List<K.Row>, +c: S.Cell, +r: +List<S.Cell>, +b: S.Cell, y: Yes(S.has(K.next(rs, raw, rs, c, Nil{}), b) || S.has(r, b))) -> Yes(S.has(K.next(rs, raw, rs, c, r), b)):
  %Equal.sym(Bool, S.has(K.next(rs, raw, rs, c, r), b), S.has(K.next(rs, raw, rs, c, Nil{}), b) || S.has(r, b), next_split(rs, raw, rs, c, r, b)) : Yes(_)
  y

def new_one(+b: S.Cell, +raw: Bool, +rs: +List<K.Row>, +seen: +List<S.Cell>, +c: S.Cell, +r: +List<S.Cell>, y: Yes(S.has(seen, b) || S.has(c <> r, b))) -> Yes(S.has(c <> seen, b) || S.has(K.next(rs, raw, rs, c, r), b)):
  +n = {S.has(K.next(rs, raw, rs, c, r), b) : Bool}
  S.either(S.has(seen, b), S.same(c, b) || S.has(r, b), Yes(S.has(c <> seen, b) || n), y, z => PF.or_l(S.has(c <> seen, b), n, PF.or_r(S.same(c, b), S.has(seen, b), z)),
    z => S.either(S.same(c, b), S.has(r, b), Yes(S.has(c <> seen, b) || n), z, w => PF.or_l(S.has(c <> seen, b), n, PF.or_l(S.same(c, b), S.has(seen, b), w)),
      w => PF.or_r(S.has(c <> seen, b), n, in_next(raw, rs, c, r, b, PF.or_r(S.has(K.next(rs, raw, rs, c, Nil{}), b), S.has(r, b), w)))))

def new_known(bs: +List<S.Cell>, +raw: Bool, +rs: +List<K.Row>, +seen: +List<S.Cell>, +c: S.Cell, +r: +List<S.Cell>, +y: Yes(known(bs, seen, c <> r))) -> Yes(known(bs, c <> seen, K.next(rs, raw, rs, c, r))):
  match bs:
    case Nil{}:
      {==}
    case Con{+b, +q}:
      Pl.and_i(S.has(c <> seen, b) || S.has(K.next(rs, raw, rs, c, r), b), known(q, c <> seen, K.next(rs, raw, rs, c, r)),
        new_one(b, raw, rs, seen, c, r, Pl.and_l(S.has(seen, b) || S.has(c <> r, b), known(q, seen, c <> r), y)),
        new_known(q, raw, rs, seen, c, r, Pl.and_r(S.has(seen, b) || S.has(c <> r, b), known(q, seen, c <> r), y)))

def new_kept(ws: +List<S.Cell>, +raw: Bool, +rs: +List<K.Row>, +seen: +List<S.Cell>, +c: S.Cell, +r: +List<S.Cell>, +y: Yes(kept(ws, raw, rs, seen, c <> r))) -> Yes(kept(ws, raw, rs, c <> seen, K.next(rs, raw, rs, c, r))):
  match ws:
    case Nil{}:
      {==}
    case Con{+a, +q}:
      +n = {K.next(rs, raw, rs, a, Nil{}) : +List<S.Cell>}
      Pl.and_i(known(n, c <> seen, K.next(rs, raw, rs, c, r)), kept(q, raw, rs, c <> seen, K.next(rs, raw, rs, c, r)), new_known(n, raw, rs, seen, c, r, Pl.and_l(known(n, seen, c <> r), kept(q, raw, rs, seen, c <> r), y)),
        new_kept(q, raw, rs, seen, c, r, Pl.and_r(known(n, seen, c <> r), kept(q, raw, rs, seen, c <> r), y)))

# Its own next places are on the list.
def self_known(bs: +List<S.Cell>, +raw: Bool, +rs: +List<K.Row>, +seen: +List<S.Cell>, +c: S.Cell, +r: +List<S.Cell>, +y: Yes(K.every_in(bs, K.next(rs, raw, rs, c, Nil{})))) -> Yes(known(bs, c <> seen, K.next(rs, raw, rs, c, r))):
  match bs:
    case Nil{}:
      {==}
    case Con{+b, +q}:
      +n = {K.next(rs, raw, rs, c, Nil{}) : +List<S.Cell>}
      Pl.and_i(S.has(c <> seen, b) || S.has(K.next(rs, raw, rs, c, r), b), known(q, c <> seen, K.next(rs, raw, rs, c, r)),
        PF.or_r(S.has(c <> seen, b), S.has(K.next(rs, raw, rs, c, r), b), in_next(raw, rs, c, r, b, PF.or_l(S.has(n, b), S.has(r, b), Pl.and_l(S.has(n, b), K.every_in(q, n), y)))),
        self_known(q, raw, rs, seen, c, r, Pl.and_r(S.has(n, b), K.every_in(q, n), y)))

def every_more(bs: +List<S.Cell>, +b: S.Cell, +cs: +List<S.Cell>, +y: Yes(K.every_in(bs, cs))) -> Yes(K.every_in(bs, b <> cs)):
  match bs:
    case Nil{}:
      {==}
    case Con{+c, +q}:
      Pl.and_i(S.has(b <> cs, c), K.every_in(q, b <> cs), PF.or_r(S.same(b, c), S.has(cs, c), Pl.and_l(S.has(cs, c), K.every_in(q, cs), y)), every_more(q, b, cs, Pl.and_r(S.has(cs, c), K.every_in(q, cs), y)))

def same_self(c: S.Cell) -> Yes(S.same(c, c)):
  match c:
    case S.Cell{+i, +j}:
      Pl.and_i(Nat.is_eq(i, i), Nat.is_eq(j, j), A.is_eq_of_eq(i, i, {==}), A.is_eq_of_eq(j, j, {==}))

def every_self(bs: +List<S.Cell>) -> Yes(K.every_in(bs, bs)):
  match bs:
    case Nil{}:
      {==}
    case Con{+b, +q}:
      Pl.and_i(S.has(b <> q, b), K.every_in(q, b <> q), PF.or_l(S.same(b, b), S.has(q, b), same_self(b)), every_more(q, b, q, every_self(q)))

# ---- What a finished flood holds ----

def Held(+raw: Bool, +rs: +List<K.Row>, +seen: +List<S.Cell>, +todo: +List<S.Cell>, +cs: +List<S.Cell>) -> Data:
  Yes(K.every_in(seen, cs) && (K.every_in(todo, cs) && kept(cs, raw, rs, cs, Nil{})))

def every_get(bs: +List<S.Cell>, +cs: +List<S.Cell>, +c: S.Cell, +y: Yes(K.every_in(bs, cs)), h: Yes(S.has(bs, c))) -> Yes(S.has(cs, c)):
  match bs:
    case Nil{}:
      Empty.absurd(Yes(S.has(cs, c)), A.false_true(h))
    case Con{+b, +q}:
      S.either(S.same(b, c), S.has(q, c), Yes(S.has(cs, c)), h, +z => move_has(cs, b, c, Pl.and_l(S.has(cs, b), K.every_in(q, cs), y), z),
        z => every_get(q, cs, c, Pl.and_r(S.has(cs, b), K.every_in(q, cs), y), z))

def some_or(-T: Data, m: Maybe<&2, T>, d: T) -> T:
  match m:
    case None{}:
      d
    case Some{x}:
      x

def some_is(-T: Data, +a: T, +b: T, e: {Some{a} == Some{b} : Maybe<&2, T>}) -> {a == b : T}:
  Equal.cong(Maybe<&2, T>, T, z => some_or(T, z, a), Some{a}, Some{b}, e)

def every_next(bs: +List<S.Cell>, +raw: Bool, +rs: +List<K.Row>, +c: S.Cell, +r: +List<S.Cell>, +cs: +List<S.Cell>, +y: Yes(K.every_in(K.next(rs, raw, rs, c, r), cs)), +i: Yes(K.every_in(bs, r))) -> Yes(K.every_in(bs, cs)):
  match bs:
    case Nil{}:
      {==}
    case Con{+b, +q}:
      Pl.and_i(S.has(cs, b), K.every_in(q, cs), every_get(K.next(rs, raw, rs, c, r), cs, b, y, in_next(raw, rs, c, r, b, PF.or_r(S.has(K.next(rs, raw, rs, c, Nil{}), b), S.has(r, b), Pl.and_l(S.has(r, b), K.every_in(q, r), i)))),
        every_next(q, raw, rs, c, r, cs, y, Pl.and_r(S.has(r, b), K.every_in(q, r), i)))

def grown_new(+raw: Bool, +rs: +List<K.Row>, +seen: +List<S.Cell>, +c: S.Cell, +r: +List<S.Cell>, +cs: +List<S.Cell>, +h: Held(raw, rs, c <> seen, K.next(rs, raw, rs, c, r), cs)) -> Held(raw, rs, seen, c <> r, cs):
  +n = {K.next(rs, raw, rs, c, r) : +List<S.Cell>}
  +z = {kept(cs, raw, rs, cs, Nil{}) : Bool}
  +a = {Pl.and_l(S.has(cs, c) && K.every_in(seen, cs), K.every_in(n, cs) && z, h) : Yes(S.has(cs, c) && K.every_in(seen, cs))}
  +b = {Pl.and_r(S.has(cs, c) && K.every_in(seen, cs), K.every_in(n, cs) && z, h) : Yes(K.every_in(n, cs) && z)}
  Pl.and_i(K.every_in(seen, cs), (S.has(cs, c) && K.every_in(r, cs)) && z, Pl.and_r(S.has(cs, c), K.every_in(seen, cs), a),
    Pl.and_i(S.has(cs, c) && K.every_in(r, cs), z, Pl.and_i(S.has(cs, c), K.every_in(r, cs), Pl.and_l(S.has(cs, c), K.every_in(seen, cs), a), every_next(r, raw, rs, c, r, cs, Pl.and_l(K.every_in(n, cs), z, b), every_self(r))),
      Pl.and_r(K.every_in(n, cs), z, b)))

def grown_old(+raw: Bool, +rs: +List<K.Row>, +seen: +List<S.Cell>, +c: S.Cell, +r: +List<S.Cell>, +cs: +List<S.Cell>, +i: Yes(S.has(seen, c)), +h: Held(raw, rs, seen, r, cs)) -> Held(raw, rs, seen, c <> r, cs):
  +z = {kept(cs, raw, rs, cs, Nil{}) : Bool}
  +a = {Pl.and_l(K.every_in(seen, cs), K.every_in(r, cs) && z, h) : Yes(K.every_in(seen, cs))}
  +b = {Pl.and_r(K.every_in(seen, cs), K.every_in(r, cs) && z, h) : Yes(K.every_in(r, cs) && z)}
  Pl.and_i(K.every_in(seen, cs), (S.has(cs, c) && K.every_in(r, cs)) && z, a,
    Pl.and_i(S.has(cs, c) && K.every_in(r, cs), z, Pl.and_i(S.has(cs, c), K.every_in(r, cs), every_get(seen, cs, c, a, i), Pl.and_l(K.every_in(r, cs), z, b)), Pl.and_r(K.every_in(r, cs), z, b)))

def grown_on(b: Bool, +raw: Bool, +rs: +List<K.Row>, +seen: +List<S.Cell>, +c: S.Cell, +r: +List<S.Cell>, +cs: +List<S.Cell>, -x: Unit -> Maybe<&2, +List<S.Cell>>, -y: Unit -> Maybe<&2, +List<S.Cell>>, +q: {S.has(seen, c) == b : Bool},
    e: {K.grow_on(b, x, y) == Some{cs} : Maybe<&2, +List<S.Cell>>}, fx: Yes(S.has(seen, c)) -> {x(Unit{}) == Some{cs} : Maybe<&2, +List<S.Cell>>} -> Held(raw, rs, seen, r, cs),
    fy: {y(Unit{}) == Some{cs} : Maybe<&2, +List<S.Cell>>} -> Held(raw, rs, c <> seen, K.next(rs, raw, rs, c, r), cs)) -> Held(raw, rs, seen, c <> r, cs):
  match b:
    case True{}:
      grown_old(raw, rs, seen, c, r, cs, q, fx(q, e))
    case False{}:
      grown_new(raw, rs, seen, c, r, cs, fy(e))

def is_some(m: Maybe<&2, +List<S.Cell>>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{x}:
      True{}

def grown_end(+raw: Bool, +rs: +List<K.Row>, +seen: +List<S.Cell>, +cs: +List<S.Cell>, +k: Yes(kept(seen, raw, rs, seen, Nil{})), e: {seen == cs : +List<S.Cell>}) -> Held(raw, rs, seen, Nil{}, cs):
  %e : Held(raw, rs, seen, Nil{}, _)
  Pl.and_i(K.every_in(seen, seen), True{} && kept(seen, raw, rs, seen, Nil{}), every_self(seen), k)

def none_not(-r: Type, -x: +List<S.Cell>, e: {None{} == Some{x} : Maybe<&2, +List<S.Cell>>}) -> r:
  Empty.absurd(r, A.false_true(Equal.cong(Maybe<&2, +List<S.Cell>>, Bool, z => is_some(z), None{}, Some{x}, e)))

def grown(fuel: Nat, todo: +List<S.Cell>, +raw: Bool, +rs: +List<K.Row>, +seen: +List<S.Cell>, +cs: +List<S.Cell>, +k: Yes(kept(seen, raw, rs, seen, todo)), e: {K.grow(fuel, todo, raw, rs, seen) == Some{cs} : Maybe<&2, +List<S.Cell>>}) -> Held(raw, rs, seen, todo, cs):
  match fuel todo:
    case 0n Nil{}:
      grown_end(raw, rs, seen, cs, k, some_is(+List<S.Cell>, seen, cs, e))
    case 1n+f Nil{}:
      grown_end(raw, rs, seen, cs, k, some_is(+List<S.Cell>, seen, cs, e))
    case 0n Con{c, r}:
      none_not(Held(raw, rs, seen, c <> r, cs), cs, e)
    case 1n++f Con{+c, +r}:
      grown_on(S.has(seen, c), raw, rs, seen, c, r, cs, u => K.grow(f, r, raw, rs, seen), u => K.grow(f, K.next(rs, raw, rs, c, r), raw, rs, c <> seen), {==}, e,
        +i => z => grown(f, r, raw, rs, seen, cs, old_kept(seen, raw, rs, seen, c, r, i, k), z),
        z => grown(f, K.next(rs, raw, rs, c, r), raw, rs, c <> seen, cs, Pl.and_i(known(K.next(rs, raw, rs, c, Nil{}), c <> seen, K.next(rs, raw, rs, c, r)), kept(seen, raw, rs, c <> seen, K.next(rs, raw, rs, c, r)),
          self_known(K.next(rs, raw, rs, c, Nil{}), raw, rs, seen, c, r, every_self(K.next(rs, raw, rs, c, Nil{}))), new_kept(seen, raw, rs, seen, c, r, k)), z))
