import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Swap.bend as Sw
import ./SwapNear.bend as Nr
import ./SwapParts.bend as Pa
import ./SwapStep.bend as St

# Two neighbours in the file change places. For every luck of the new file there
# is a luck of the old one (ords, uses) with which the old machine starts as the
# new one does, with the two numbers changed: parts_at, cells_at.

# ---- Lists that agree at every place ----

def Each(n: Nat, -A: Data, +xs: +List<A>, +ys: +List<A>) -> Type:
  match n:
    case 0n:
      Unit
    case 1n++p:
      {List.get(&2, A, xs, p) == List.get(&2, A, ys, p) : Maybe<&2, A>} & Each(p, A, xs, ys)

def or_else(-A: Data, m: Maybe<&2, A>, a: A) -> A:
  match m:
    case None{}:
      a
    case Some{b}:
      b

def is_some(-A: Data, m: Maybe<&2, A>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{b}:
      True{}

def some_none(-A: Data, +a: A, e: {Some{a} == None{} : Maybe<&2, A>}) -> Empty:
  M.clash(Equal.sym(Bool, True{}, False{}, Equal.cong(Maybe<&2, A>, Bool, m => is_some(A, m), Some{a}, None{}, e)))

def each_add(+n: Nat, -A: Data, +x: A, +y: A, +xs: +List<A>, +ys: +List<A>, e: {List.get(&2, A, xs, n) == List.get(&2, A, ys, n) : Maybe<&2, A>}, h: {x == y : A} & Each(n, A, xs, ys)) -> {x == y : A} & Each(1n+n, A, xs, ys):
  (q, rest) = h
  (q, (e, rest))

def each_split(n: Nat, -A: Data, +x: A, +y: A, +xs: +List<A>, +ys: +List<A>, h: Each(1n+n, A, x <> xs, y <> ys)) -> {x == y : A} & Each(n, A, xs, ys):
  match n:
    case 0n:
      (e, more) = h
      (Equal.cong(Maybe<&2, A>, A, m => or_else(A, m, x), Some{x}, Some{y}, e), Unit{})
    case 1n++p:
      (e, more) = h
      each_add(p, A, x, y, xs, ys, e, each_split(p, A, x, y, xs, ys, more))

# The first list is a and longer than nothing, the second is empty, or the other way round.
def each_first(n: Nat, -A: Data, +xs: +List<A>, +ys: +List<A>, h: Each(1n+n, A, xs, ys)) -> {List.get(&2, A, xs, 0n) == List.get(&2, A, ys, 0n) : Maybe<&2, A>}:
  match n:
    case 0n:
      (e, more) = h
      e
    case 1n++p:
      (e, more) = h
      each_first(p, A, xs, ys, more)

def alike_con(-A: Data, +x: A, +y: A, +r: +List<A>, +s: +List<A>, h: {x == y : A} & Each(1n+List.length(&2, A, r), A, r, s), more: Each(1n+List.length(&2, A, r), A, r, s) -> {r == s : +List<A>}) -> {x <> r == y <> s : +List<A>}:
  (e, rest) = h
  %e : {x <> r == _ <> s : +List<A>}
  Equal.cong(+List<A>, +List<A>, t => x <> t, r, s, more(rest))

def alike(-A: Data, xs: +List<A>, ys: +List<A>, h: Each(1n+List.length(&2, A, xs), A, xs, ys)) -> {xs == ys : +List<A>}:
  match xs ys:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{+y, +s}:
      (e, more) = h
      Empty.absurd({Nil{} == y <> s : +List<A>}, some_none(A, y, Equal.sym(Maybe<&2, A>, None{}, Some{y}, e)))
    case Con{+x, +r} Nil{}:
      Empty.absurd({x <> r == Nil{} : +List<A>}, some_none(A, x, each_first(1n+List.length(&2, A, r), A, x <> r, Nil{}, h)))
    case Con{+x, +r} Con{+y, +s}:
      alike_con(A, x, y, r, s, each_split(1n+List.length(&2, A, r), A, x, y, r, s, h), t => alike(A, r, s, t))

# ---- The links between nodes ----

def is_one(a: Maybe<&2, +List<Game.Link>>) -> Bool:
  match a:
    case None{}:
      False{}
    case Some{x}:
      True{}

# Of the two that change places at most one is a node.
def calm(z: Nat, ts: +List<B.Tile>) -> Bool:
  match z ts:
    case 0n Con{a, Con{b, r}}:
      Bool.not(is_one(B.node_of(a)) && is_one(B.node_of(b)))
    case 0n ts:
      True{}
    case 1n+z Nil{}:
      True{}
    case 1n+z Con{a, r}:
      calm(z, r)

def next_le(+z: Nat, +k: Nat, h: M.Yes(Nat.is_le(2n+z, k))) -> M.Yes(Nat.is_le(2n+z, 1n+k)):
  A.le_trans(2n+z, k, 1n+k, h, A.le_succ(k))

def wire_tail(+z: Nat, ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +rs: +List<B.Row>, +l: M.Yes(Nat.is_le(2n+z, k)), +h: M.Yes(Pa.fitsL_Tile(z, places)), +g: M.Yes(Pa.fitsL_Row(z, rs))) ->
    {B.wire(ps, k, Pa.eL_Tile(z, places), Pa.eL_Row(z, rs)) == Pa.eL_Row(z, B.wire(ps, k, places, rs)) : +List<B.Row>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +n = B.node_of(t)
      +w = B.wire_one(n, places, rs, k, t)
      %Equal.sym(+List<B.Row>, B.wire_one(n, Pa.eL_Tile(z, places), Pa.eL_Row(z, rs), k, t), Pa.eL_Row(z, w),
        (%Nr.high(z, k, l) : {B.wire_one(n, Pa.eL_Tile(z, places), Pa.eL_Row(z, rs), _, t) == Pa.eL_Row(z, w) : +List<B.Row>}
         Pa.same_wire_one(z, n, places, rs, k, t, h, g))) :
        {B.wire(r, 1n+k, Pa.eL_Tile(z, places), _) == Pa.eL_Row(z, B.wire(r, 1n+k, places, w)) : +List<B.Row>}
      wire_tail(z, r, 1n+k, places, w, next_le(z, k, l), h, Pa.keep_wire_one(z, n, places, rs, k, t, g))

# One of the two does nothing, so their order doesn't matter.
def wire_two(na: Maybe<&2, +List<Game.Link>>, nb: Maybe<&2, +List<Game.Link>>, +places: +List<B.Tile>, +rs: +List<B.Row>, +j: Nat, +k: Nat, +a: B.Tile, +b: B.Tile,
  c: M.Yes(Bool.not(is_one(na) && is_one(nb)))) ->
    {B.wire_one(na, places, B.wire_one(nb, places, rs, k, b), j, a) == B.wire_one(nb, places, B.wire_one(na, places, rs, j, a), k, b) : +List<B.Row>}:
  match na nb:
    case None{} _:
      {==}
    case Some{x} None{}:
      {==}
    case Some{+x} Some{+y}:
      Empty.absurd({B.wire_one(Some{x}, places, B.wire_one(Some{y}, places, rs, k, b), j, a) == B.wire_one(Some{y}, places, B.wire_one(Some{x}, places, rs, j, a), k, b) : +List<B.Row>}, M.clash(c))

def before(i: Nat, +k: Nat, +j: Nat, h: M.Yes(Nat.is_lt(k, j))) -> M.Yes(Nat.is_lt(k, Nr.from(i, j))):
  match i:
    case 0n:
      h
    case 1n+i:
      before(i, k, 1n+j, A.lt_trans(k, j, 1n+j, h, A.lt_succ(j)))

def one_at(+z: Nat, +n: Maybe<&2, +List<Game.Link>>, +places: +List<B.Tile>, +rs: +List<B.Row>, +j: Nat, +k: Nat, +t: B.Tile, +e: {Sw.no(z, k) == j : Nat}, +h: M.Yes(Pa.fitsL_Tile(z, places)), +g: M.Yes(Pa.fitsL_Row(z, rs))) ->
    {B.wire_one(n, Pa.eL_Tile(z, places), Pa.eL_Row(z, rs), j, t) == Pa.eL_Row(z, B.wire_one(n, places, rs, k, t)) : +List<B.Row>}:
  %e : {B.wire_one(n, Pa.eL_Tile(z, places), Pa.eL_Row(z, rs), _, t) == Pa.eL_Row(z, B.wire_one(n, places, rs, k, t)) : +List<B.Row>}
  Pa.same_wire_one(z, n, places, rs, k, t, h, g)

def wire_at(i: Nat, ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +rs: +List<B.Row>, f: M.Yes(Sw.fits(i, B.Tile, ps)), +c: M.Yes(calm(i, ps)),
  +h: M.Yes(Pa.fitsL_Tile(Nr.from(i, k), places)), +g: M.Yes(Pa.fitsL_Row(Nr.from(i, k), rs))) ->
    {B.wire(Sw.at(i, B.Tile, ps), k, Pa.eL_Tile(Nr.from(i, k), places), Pa.eL_Row(Nr.from(i, k), rs)) == Pa.eL_Row(Nr.from(i, k), B.wire(ps, k, places, rs)) : +List<B.Row>}:
  match i ps:
    case 0n Nil{}:
      {==}
    case 0n Con{+a, Nil{}}:
      Empty.absurd({B.wire([a], k, Pa.eL_Tile(k, places), Pa.eL_Row(k, rs)) == Pa.eL_Row(k, B.wire([a], k, places, rs)) : +List<B.Row>}, M.clash(f))
    case 0n Con{+a, Con{+b, +r}}:
      +na = B.node_of(a)
      +nb = B.node_of(b)
      +pe = Pa.eL_Tile(k, places)
      +one = B.wire_one(nb, places, rs, 1n+k, b)
      +two = B.wire_one(na, places, one, k, a)
      +g1 = {Pa.keep_wire_one(k, nb, places, rs, 1n+k, b, g) : M.Yes(Pa.fitsL_Row(k, one))}
      +end = Pa.eL_Row(k, B.wire(r, 2n+k, places, B.wire_one(nb, places, B.wire_one(na, places, rs, k, a), 1n+k, b)))
      %Equal.sym(+List<B.Row>, B.wire_one(nb, pe, Pa.eL_Row(k, rs), k, b), Pa.eL_Row(k, one), one_at(k, nb, places, rs, k, 1n+k, b, Nr.second_no(k), h, g)) :
        {B.wire(r, 2n+k, pe, B.wire_one(na, pe, _, 1n+k, a)) == end : +List<B.Row>}
      %Equal.sym(+List<B.Row>, B.wire_one(na, pe, Pa.eL_Row(k, one), 1n+k, a), Pa.eL_Row(k, two), one_at(k, na, places, one, 1n+k, k, a, Nr.first_no(k), h, g1)) :
        {B.wire(r, 2n+k, pe, _) == end : +List<B.Row>}
      %wire_two(na, nb, places, rs, k, 1n+k, a, b, c) : {B.wire(r, 2n+k, pe, Pa.eL_Row(k, two)) == Pa.eL_Row(k, B.wire(r, 2n+k, places, _)) : +List<B.Row>}
      wire_tail(k, r, 2n+k, places, two, A.le_refl(k), h, Pa.keep_wire_one(k, na, places, one, k, a, g1))
    case 1n+i Nil{}:
      {==}
    case 1n++i Con{+t, +r}:
      +z = Nr.from(i, 1n+k)
      +n = B.node_of(t)
      +w = B.wire_one(n, places, rs, k, t)
      %Equal.sym(+List<B.Row>, B.wire_one(n, Pa.eL_Tile(z, places), Pa.eL_Row(z, rs), k, t), Pa.eL_Row(z, w),
        one_at(z, n, places, rs, k, k, t, Nr.low(z, k, before(i, k, 1n+k, A.lt_succ(k))), h, g)) :
        {B.wire(Sw.at(i, B.Tile, r), 1n+k, Pa.eL_Tile(z, places), _) == Pa.eL_Row(z, B.wire(r, 1n+k, places, w)) : +List<B.Row>}
      wire_at(i, r, 1n+k, places, w, f, c, h, Pa.keep_wire_one(z, n, places, rs, k, t, g))

def wire_fits(+z: Nat, ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +rs: +List<B.Row>, +g: M.Yes(Pa.fitsL_Row(z, rs))) -> M.Yes(Pa.fitsL_Row(z, B.wire(ps, k, places, rs))):
  match ps:
    case Nil{}:
      g
    case Con{+t, +r}:
      wire_fits(z, r, 1n+k, places, B.wire_one(B.node_of(t), places, rs, k, t), Pa.keep_wire_one(z, B.node_of(t), places, rs, k, t, g))

def rows_at(z: Nat, ps: +List<B.Tile>) -> {B.no_rows(Sw.at(z, B.Tile, ps)) == B.no_rows(ps) : +List<B.Row>}:
  match z ps:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{a, Con{b, r}}:
      {==}
    case 1n+z Nil{}:
      {==}
    case 1n++z Con{a, +r}:
      Equal.cong(+List<B.Row>, +List<B.Row>, t => B.Row{Nil{}} <> t, B.no_rows(Sw.at(z, B.Tile, r)), B.no_rows(r), rows_at(z, r))

def rows_each(+z: Nat, ps: +List<B.Tile>) -> {Pa.each_Row(z, B.no_rows(ps)) == B.no_rows(ps) : +List<B.Row>}:
  match ps:
    case Nil{}:
      {==}
    case Con{t, +r}:
      Equal.cong(+List<B.Row>, +List<B.Row>, t => B.Row{Nil{}} <> t, Pa.each_Row(z, B.no_rows(r)), B.no_rows(r), rows_each(z, r))

def rows_same(z: Nat, ps: +List<B.Tile>) -> {Sw.at(z, B.Row, B.no_rows(ps)) == B.no_rows(ps) : +List<B.Row>}:
  match z ps:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{a, Con{b, r}}:
      {==}
    case 1n+z Nil{}:
      {==}
    case 1n++z Con{a, +r}:
      Equal.cong(+List<B.Row>, +List<B.Row>, t => B.Row{Nil{}} <> t, Sw.at(z, B.Row, B.no_rows(r)), B.no_rows(r), rows_same(z, r))

def rows_fit(z: Nat, ps: +List<B.Tile>, h: M.Yes(Sw.fits(z, B.Tile, ps))) -> M.Yes(Pa.fitsL_Row(z, B.no_rows(ps))):
  match z ps:
    case 0n Nil{}:
      h
    case 0n Con{a, Nil{}}:
      h
    case 0n Con{a, Con{b, r}}:
      {==}
    case 1n+z Nil{}:
      h
    case 1n+z Con{a, r}:
      rows_fit(z, r, h)

def fit_of(+z: Nat, +ts: +List<B.Tile>, h: M.Yes(Pa.fitsL_Tile(z, ts))) -> M.Yes(Sw.fits(z, B.Tile, ts)):
  M.left(Sw.fits(z, B.Tile, ts), Nr.parted(z, ts), h)

def wires(+ts: +List<B.Tile>) -> +List<B.Row>:
  B.wire(ts, 0n, ts, B.no_rows(ts))

def wire_go(+z: Nat, +y: Nat, +e: {y == Nr.from(z, 0n) : Nat}, +ts: +List<B.Tile>, +rs: +List<B.Row>, +f: M.Yes(Sw.fits(z, B.Tile, ts)), +c: M.Yes(calm(z, ts)), +h: M.Yes(Pa.fitsL_Tile(y, ts)), +g: M.Yes(Pa.fitsL_Row(y, rs))) ->
    {B.wire(Sw.at(z, B.Tile, ts), 0n, Pa.eL_Tile(y, ts), Pa.eL_Row(y, rs)) == Pa.eL_Row(y, B.wire(ts, 0n, ts, rs)) : +List<B.Row>}:
  %Equal.sym(Nat, y, Nr.from(z, 0n), e) : {B.wire(Sw.at(z, B.Tile, ts), 0n, Pa.eL_Tile(_, ts), Pa.eL_Row(_, rs)) == Pa.eL_Row(_, B.wire(ts, 0n, ts, rs)) : +List<B.Row>}
  wire_at(z, ts, 0n, ts, rs, f, c, (%e : M.Yes(Pa.fitsL_Tile(_, ts)); h), (%e : M.Yes(Pa.fitsL_Row(_, rs)); g))

def wires_at(+z: Nat, +ts: +List<B.Tile>, +h: M.Yes(Pa.fitsL_Tile(z, ts)), +c: M.Yes(calm(z, ts))) -> {wires(Pa.eL_Tile(z, ts)) == Pa.eL_Row(z, wires(ts)) : +List<B.Row>}:
  +te = Pa.eL_Tile(z, ts)
  +no = B.no_rows(ts)
  %Equal.sym(+List<B.Row>, B.no_rows(te), no, rows_at(z, ts)) : {B.wire(te, 0n, te, _) == Pa.eL_Row(z, B.wire(ts, 0n, ts, no)) : +List<B.Row>}
  %Equal.trans(+List<B.Row>, Pa.eL_Row(z, no), Sw.at(z, B.Row, no), no, Equal.cong(+List<B.Row>, +List<B.Row>, t => Sw.at(z, B.Row, t), Pa.each_Row(z, no), no, rows_each(z, ts)), rows_same(z, ts)) :
    {B.wire(te, 0n, te, _) == Pa.eL_Row(z, B.wire(ts, 0n, ts, no)) : +List<B.Row>}
  wire_go(z, z, Equal.sym(Nat, Nr.from(z, 0n), z, Nr.from_zero(z)), ts, no, fit_of(z, ts, h), c, h, rows_fit(z, ts, fit_of(z, ts, h)))

# ---- Who has power ----

def on_at(z: Nat, bs: +List<Bool>, k: Nat, h: M.Yes(Sw.fits(z, Bool, bs))) -> {B.bool_at(Sw.at(z, Bool, bs), Sw.no(z, k)) == B.bool_at(bs, k) : Bool}:
  match z bs k:
    case 0n Nil{} +k:
      Empty.absurd({B.bool_at(Nil{}, Sw.no(0n, k)) == B.bool_at(Nil{}, k) : Bool}, M.clash(h))
    case 0n Con{+a, Nil{}} +k:
      Empty.absurd({B.bool_at([a], Sw.no(0n, k)) == B.bool_at([a], k) : Bool}, M.clash(h))
    case 0n Con{a, Con{b, r}} 0n:
      {==}
    case 0n Con{a, Con{b, r}} 1n:
      {==}
    case 0n Con{a, Con{b, r}} 2n+k:
      {==}
    case 1n++z Nil{} +k:
      Empty.absurd({B.bool_at(Nil{}, Sw.no(1n+z, k)) == B.bool_at(Nil{}, k) : Bool}, M.clash(h))
    case 1n+z Con{a, r} 0n:
      {==}
    case 1n+z Con{a, r} 1n+k:
      on_at(z, r, k, h)

def members_at(z: Nat, ps: +List<B.Tile>) -> {B.members(Sw.at(z, B.Tile, ps)) == B.members(ps) : Nat}:
  match z ps:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{+a, Con{+b, +r}}:
      A.add_left_comm(M.ones(B.has_power(B.block_of(b))), M.ones(B.has_power(B.block_of(a))), B.members(r))
    case 1n+z Nil{}:
      {==}
    case 1n++z Con{+a, +r}:
      Equal.cong(Nat, Nat, n => Nat.add(M.ones(B.has_power(B.block_of(a))), n), B.members(Sw.at(z, B.Tile, r)), B.members(r), members_at(z, r))

def has_at(+z: Nat, +xs: +List<Nat>, +j: Nat, +k: Nat, +e: {Sw.no(z, k) == j : Nat}) -> {B.has_nat(St.eL_Nat(z, xs), j) == B.has_nat(xs, k) : Bool}:
  %e : {B.has_nat(St.eL_Nat(z, xs), _) == B.has_nat(xs, k) : Bool}
  Pa.same_has_nat(z, xs, k)

def any_tail(+z: Nat, ps: +List<B.Tile>, on: +List<Bool>, +k: Nat, +pi: B.Tile, +mine: +List<Nat>, +l: M.Yes(Nat.is_le(2n+z, k))) ->
    {B.any_on(ps, on, k, pi, St.eL_Nat(z, mine)) == B.any_on(ps, on, k, pi, mine) : Bool}:
  match ps on:
    case Nil{} _:
      {==}
    case Con{p, r} Nil{}:
      {==}
    case Con{+p, +r} Con{+o, +s}:
      %Equal.sym(Bool, B.has_nat(St.eL_Nat(z, mine), k), B.has_nat(mine, k), has_at(z, mine, k, k, Nr.high(z, k, l))) :
        {((o && (_ || B.near_power(pi, p))) || B.any_on(r, s, 1n+k, pi, St.eL_Nat(z, mine))) == ((o && (B.has_nat(mine, k) || B.near_power(pi, p))) || B.any_on(r, s, 1n+k, pi, mine)) : Bool}
      Equal.cong(Bool, Bool, t => (o && (B.has_nat(mine, k) || B.near_power(pi, p))) || t, B.any_on(r, s, 1n+k, pi, St.eL_Nat(z, mine)), B.any_on(r, s, 1n+k, pi, mine),
        any_tail(z, r, s, 1n+k, pi, mine, next_le(z, k, l)))

def any_at(i: Nat, ps: +List<B.Tile>, on: +List<Bool>, +k: Nat, +pi: B.Tile, +mine: +List<Nat>, f: M.Yes(Sw.fits(i, B.Tile, ps)), g: M.Yes(Sw.fits(i, Bool, on))) ->
    {B.any_on(Sw.at(i, B.Tile, ps), Sw.at(i, Bool, on), k, pi, St.eL_Nat(Nr.from(i, k), mine)) == B.any_on(ps, on, k, pi, mine) : Bool}:
  match i ps on:
    case 0n Nil{} on:
      {==}
    case 0n Con{+a, Nil{}} +on:
      Empty.absurd({B.any_on([a], Sw.at(0n, Bool, on), k, pi, St.eL_Nat(k, mine)) == B.any_on([a], on, k, pi, mine) : Bool}, M.clash(f))
    case 0n Con{+a, Con{+b, +r}} Nil{}:
      {==}
    case 0n Con{+a, Con{+b, +r}} Con{+o, Nil{}}:
      Empty.absurd({B.any_on(b <> a <> r, [o], k, pi, St.eL_Nat(k, mine)) == B.any_on(a <> b <> r, [o], k, pi, mine) : Bool}, M.clash(g))
    case 0n Con{+a, Con{+b, +r}} Con{+o, Con{+q, +s}}:
      +x = o && (B.has_nat(mine, k) || B.near_power(pi, a))
      +y = q && (B.has_nat(mine, 1n+k) || B.near_power(pi, b))
      +t = B.any_on(r, s, 2n+k, pi, mine)
      %Equal.sym(Bool, B.has_nat(St.eL_Nat(k, mine), k), B.has_nat(mine, 1n+k), has_at(k, mine, k, 1n+k, Nr.second_no(k))) :
        {((q && (_ || B.near_power(pi, b))) || ((o && (B.has_nat(St.eL_Nat(k, mine), 1n+k) || B.near_power(pi, a))) || B.any_on(r, s, 2n+k, pi, St.eL_Nat(k, mine)))) == (x || (y || t)) : Bool}
      %Equal.sym(Bool, B.has_nat(St.eL_Nat(k, mine), 1n+k), B.has_nat(mine, k), has_at(k, mine, 1n+k, k, Nr.first_no(k))) :
        {(y || ((o && (_ || B.near_power(pi, a))) || B.any_on(r, s, 2n+k, pi, St.eL_Nat(k, mine)))) == (x || (y || t)) : Bool}
      %Equal.sym(Bool, B.any_on(r, s, 2n+k, pi, St.eL_Nat(k, mine)), t, any_tail(k, r, s, 2n+k, pi, mine, A.le_refl(k))) :
        {(y || (x || _)) == (x || (y || t)) : Bool}
      Pa.or_swap(y, x, t)
    case 1n+i Nil{} on:
      {==}
    case 1n+i Con{a, r} Nil{}:
      {==}
    case 1n++i Con{+a, +r} Con{+o, +s}:
      +z = Nr.from(i, 1n+k)
      %Equal.sym(Bool, B.has_nat(St.eL_Nat(z, mine), k), B.has_nat(mine, k), has_at(z, mine, k, k, Nr.low(z, k, before(i, k, 1n+k, A.lt_succ(k))))) :
        {((o && (_ || B.near_power(pi, a))) || B.any_on(Sw.at(i, B.Tile, r), Sw.at(i, Bool, s), 1n+k, pi, St.eL_Nat(z, mine))) == ((o && (B.has_nat(mine, k) || B.near_power(pi, a))) || B.any_on(r, s, 1n+k, pi, mine)) : Bool}
      Equal.cong(Bool, Bool, t => (o && (B.has_nat(mine, k) || B.near_power(pi, a))) || t, B.any_on(Sw.at(i, B.Tile, r), Sw.at(i, Bool, s), 1n+k, pi, St.eL_Nat(z, mine)), B.any_on(r, s, 1n+k, pi, mine),
        any_at(i, r, s, 1n+k, pi, mine, f, g))

def any_same(+z: Nat, +ps: +List<B.Tile>, +on: +List<Bool>, +pi: B.Tile, +mine: +List<Nat>, +f: M.Yes(Sw.fits(z, B.Tile, ps)), +g: M.Yes(Sw.fits(z, Bool, on))) ->
    {B.any_on(Sw.at(z, B.Tile, ps), Sw.at(z, Bool, on), 0n, pi, St.eL_Nat(z, mine)) == B.any_on(ps, on, 0n, pi, mine) : Bool}:
  %Nr.from_zero(z) : {B.any_on(Sw.at(z, B.Tile, ps), Sw.at(z, Bool, on), 0n, pi, St.eL_Nat(_, mine)) == B.any_on(ps, on, 0n, pi, mine) : Bool}
  any_at(z, ps, on, 0n, pi, mine, f, g)

# What two lists have at one place of the new file, for all places.
def at_new(+z: Nat, -A: Data, +xs: +List<A>, +ys: +List<A>, +p: Nat, e: {List.get(&2, A, xs, Sw.no(z, Sw.no(z, p))) == List.get(&2, A, ys, Sw.no(z, Sw.no(z, p))) : Maybe<&2, A>}) ->
    {List.get(&2, A, xs, p) == List.get(&2, A, ys, p) : Maybe<&2, A>}:
  %Sw.no_no(z, p) : {List.get(&2, A, xs, _) == List.get(&2, A, ys, _) : Maybe<&2, A>}
  e

# Everything a round of the power needs to know.
def round_get(p: Maybe<&2, B.Tile>, o: Maybe<&2, Bool>, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +rs: +List<B.Row>) -> Maybe<&2, Bool>:
  match p o:
    case Some{+t} Some{b}:
      Some{b || B.any_on(places, on, 0n, t, B.row_at(rs, k))}
    case _ _:
      None{}

def none_get(-A: Data, i: Nat) -> {List.get(&2, A, Nil{}, i) == None{} : Maybe<&2, A>}:
  match i:
    case 0n:
      {==}
    case 1n+i:
      {==}

def no_get(m: Maybe<&2, B.Tile>, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +rs: +List<B.Row>) -> {None{} == round_get(m, None{}, k, places, on, rs) : Maybe<&2, Bool>}:
  match m:
    case None{}:
      {==}
    case Some{t}:
      {==}

def get_round(ps: +List<B.Tile>, old: +List<Bool>, i: Nat, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +rs: +List<B.Row>) ->
    {List.get(&2, Bool, B.round(ps, old, k, places, on, rs), i) == round_get(List.get(&2, B.Tile, ps, i), List.get(&2, Bool, old, i), Nr.from(i, k), places, on, rs) : Maybe<&2, Bool>}:
  match ps old i:
    case Nil{} old 0n:
      {==}
    case Nil{} old 1n+i:
      {==}
    case Con{p, r} Nil{} 0n:
      {==}
    case Con{p, +r} Nil{} 1n++i:
      no_get(List.get(&2, B.Tile, r, i), Nr.from(i, 1n+k), places, on, rs)
    case Con{p, r} Con{o, s} 0n:
      {==}
    case Con{p, r} Con{o, s} 1n+i:
      get_round(r, s, i, 1n+k, places, on, rs)

def round_same(p: Maybe<&2, B.Tile>, o: Maybe<&2, Bool>, +z: Nat, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +rs: +List<B.Row>,
  +f: M.Yes(Sw.fits(z, B.Tile, places)), +g: M.Yes(Sw.fits(z, Bool, on)), +h: M.Yes(Pa.fitsL_Row(z, rs))) ->
    {round_get(p, o, Sw.no(z, k), Pa.eL_Tile(z, places), Sw.at(z, Bool, on), Pa.eL_Row(z, rs)) == round_get(p, o, k, places, on, rs) : Maybe<&2, Bool>}:
  match p o:
    case None{} o:
      {==}
    case Some{t} None{}:
      {==}
    case Some{+t} Some{+b}:
      %Equal.sym(+List<Nat>, B.row_at(Pa.eL_Row(z, rs), Sw.no(z, k)), St.eL_Nat(z, B.row_at(rs, k)), Pa.same_row_at(z, rs, k, h)) :
        {Some{b || B.any_on(Pa.eL_Tile(z, places), Sw.at(z, Bool, on), 0n, t, _)} == Some{b || B.any_on(places, on, 0n, t, B.row_at(rs, k))} : Maybe<&2, Bool>}
      Equal.cong(Bool, Maybe<&2, Bool>, u => Some{b || u}, B.any_on(Pa.eL_Tile(z, places), Sw.at(z, Bool, on), 0n, t, St.eL_Nat(z, B.row_at(rs, k))), B.any_on(places, on, 0n, t, B.row_at(rs, k)),
        any_same(z, places, on, t, B.row_at(rs, k), f, g))

def round_fits(z: Nat, ps: +List<B.Tile>, old: +List<Bool>, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +rs: +List<B.Row>, f: M.Yes(Sw.fits(z, B.Tile, ps)), g: M.Yes(Sw.fits(z, Bool, old))) ->
    M.Yes(Sw.fits(z, Bool, B.round(ps, old, k, places, on, rs))):
  match z ps old:
    case 0n Nil{} old:
      f
    case 0n Con{a, Nil{}} old:
      Empty.absurd(M.Yes(Sw.fits(0n, Bool, B.round([a], old, k, places, on, rs))), M.clash(f))
    case 0n Con{a, Con{b, r}} Nil{}:
      g
    case 0n Con{a, Con{b, r}} Con{o, Nil{}}:
      g
    case 0n Con{a, Con{b, r}} Con{o, Con{q, s}}:
      {==}
    case 1n+z Nil{} old:
      f
    case 1n+z Con{a, r} Nil{}:
      g
    case 1n+z Con{a, r} Con{o, s}:
      round_fits(z, r, s, 1n+k, places, on, rs, f, g)

def round_place(+z: Nat, +q: Nat, +ts: +List<B.Tile>, +on: +List<Bool>, +rs: +List<B.Row>, +h: M.Yes(Pa.fitsL_Tile(z, ts)), +g: M.Yes(Sw.fits(z, Bool, on)), +w: M.Yes(Pa.fitsL_Row(z, rs))) ->
    {List.get(&2, Bool, B.round(Pa.eL_Tile(z, ts), Sw.at(z, Bool, on), 0n, Pa.eL_Tile(z, ts), Sw.at(z, Bool, on), Pa.eL_Row(z, rs)), Sw.no(z, q)) ==
      List.get(&2, Bool, Sw.at(z, Bool, B.round(ts, on, 0n, ts, on, rs)), Sw.no(z, q)) : Maybe<&2, Bool>}:
  +te = Pa.eL_Tile(z, ts)
  +oe = Sw.at(z, Bool, on)
  +re = Pa.eL_Row(z, rs)
  +f = {fit_of(z, ts, h) : M.Yes(Sw.fits(z, B.Tile, ts))}
  +old = B.round(ts, on, 0n, ts, on, rs)
  +end = List.get(&2, Bool, Sw.at(z, Bool, old), Sw.no(z, q))
  +mt = List.get(&2, B.Tile, ts, q)
  +mo = List.get(&2, Bool, on, q)
  %Equal.sym(Maybe<&2, Bool>, List.get(&2, Bool, B.round(te, oe, 0n, te, oe, re), Sw.no(z, q)), round_get(List.get(&2, B.Tile, te, Sw.no(z, q)), List.get(&2, Bool, oe, Sw.no(z, q)), Nr.from(Sw.no(z, q), 0n), te, oe, re),
    get_round(te, oe, Sw.no(z, q), 0n, te, oe, re)) : {_ == end : Maybe<&2, Bool>}
  %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, te, Sw.no(z, q)), mt, Pa.get_Tile(z, ts, q, h)) : {round_get(_, List.get(&2, Bool, oe, Sw.no(z, q)), Nr.from(Sw.no(z, q), 0n), te, oe, re) == end : Maybe<&2, Bool>}
  %Equal.sym(Maybe<&2, Bool>, List.get(&2, Bool, oe, Sw.no(z, q)), mo, Sw.get_at(z, Bool, on, q, g)) : {round_get(mt, _, Nr.from(Sw.no(z, q), 0n), te, oe, re) == end : Maybe<&2, Bool>}
  %Equal.sym(Nat, Nr.from(Sw.no(z, q), 0n), Sw.no(z, q), Nr.from_zero(Sw.no(z, q))) : {round_get(mt, mo, _, te, oe, re) == end : Maybe<&2, Bool>}
  %Equal.sym(Maybe<&2, Bool>, round_get(mt, mo, Sw.no(z, q), te, oe, re), round_get(mt, mo, q, ts, on, rs), round_same(mt, mo, z, q, ts, on, rs, f, g, w)) : {_ == end : Maybe<&2, Bool>}
  %Nr.from_zero(q) : {round_get(mt, mo, _, ts, on, rs) == end : Maybe<&2, Bool>}
  %get_round(ts, on, q, 0n, ts, on, rs) : {_ == end : Maybe<&2, Bool>}
  Equal.sym(Maybe<&2, Bool>, end, List.get(&2, Bool, old, q), Sw.get_at(z, Bool, old, q, round_fits(z, ts, on, 0n, ts, on, rs, f, g)))

def round_each(n: Nat, +z: Nat, +ts: +List<B.Tile>, +on: +List<Bool>, +rs: +List<B.Row>, +h: M.Yes(Pa.fitsL_Tile(z, ts)), +g: M.Yes(Sw.fits(z, Bool, on)), +w: M.Yes(Pa.fitsL_Row(z, rs))) ->
    Each(n, Bool, B.round(Pa.eL_Tile(z, ts), Sw.at(z, Bool, on), 0n, Pa.eL_Tile(z, ts), Sw.at(z, Bool, on), Pa.eL_Row(z, rs)), Sw.at(z, Bool, B.round(ts, on, 0n, ts, on, rs))):
  match n:
    case 0n:
      Unit{}
    case 1n++p:
      (at_new(z, Bool, B.round(Pa.eL_Tile(z, ts), Sw.at(z, Bool, on), 0n, Pa.eL_Tile(z, ts), Sw.at(z, Bool, on), Pa.eL_Row(z, rs)), Sw.at(z, Bool, B.round(ts, on, 0n, ts, on, rs)), p,
        round_place(z, Sw.no(z, p), ts, on, rs, h, g, w)), round_each(p, z, ts, on, rs, h, g, w))

def round_at(+z: Nat, +ts: +List<B.Tile>, +on: +List<Bool>, +rs: +List<B.Row>, +h: M.Yes(Pa.fitsL_Tile(z, ts)), +g: M.Yes(Sw.fits(z, Bool, on)), +w: M.Yes(Pa.fitsL_Row(z, rs))) ->
    {B.round(Pa.eL_Tile(z, ts), Sw.at(z, Bool, on), 0n, Pa.eL_Tile(z, ts), Sw.at(z, Bool, on), Pa.eL_Row(z, rs)) == Sw.at(z, Bool, B.round(ts, on, 0n, ts, on, rs)) : +List<Bool>}:
  +x = B.round(Pa.eL_Tile(z, ts), Sw.at(z, Bool, on), 0n, Pa.eL_Tile(z, ts), Sw.at(z, Bool, on), Pa.eL_Row(z, rs))
  alike(Bool, x, Sw.at(z, Bool, B.round(ts, on, 0n, ts, on, rs)), round_each(1n+List.length(&2, Bool, x), z, ts, on, rs, h, g, w))

def spread_at(fuel: Nat, +z: Nat, +ts: +List<B.Tile>, +rs: +List<B.Row>, +on: +List<Bool>, +h: M.Yes(Pa.fitsL_Tile(z, ts)), +g: M.Yes(Sw.fits(z, Bool, on)), +w: M.Yes(Pa.fitsL_Row(z, rs))) ->
    {B.spread(fuel, Pa.eL_Tile(z, ts), Pa.eL_Row(z, rs), Sw.at(z, Bool, on)) == Sw.at(z, Bool, B.spread(fuel, ts, rs, on)) : +List<Bool>}:
  match fuel:
    case 0n:
      {==}
    case 1n++n:
      +next = B.round(ts, on, 0n, ts, on, rs)
      %Equal.sym(+List<Bool>, B.round(Pa.eL_Tile(z, ts), Sw.at(z, Bool, on), 0n, Pa.eL_Tile(z, ts), Sw.at(z, Bool, on), Pa.eL_Row(z, rs)), Sw.at(z, Bool, next), round_at(z, ts, on, rs, h, g, w)) :
        {B.spread(n, Pa.eL_Tile(z, ts), Pa.eL_Row(z, rs), _) == Sw.at(z, Bool, B.spread(n, ts, rs, next)) : +List<Bool>}
      spread_at(n, z, ts, rs, next, h, round_fits(z, ts, on, 0n, ts, on, rs, fit_of(z, ts, h), g), w)

def spread_fits(fuel: Nat, +z: Nat, +ts: +List<B.Tile>, +rs: +List<B.Row>, +on: +List<Bool>, +f: M.Yes(Sw.fits(z, B.Tile, ts)), +g: M.Yes(Sw.fits(z, Bool, on))) -> M.Yes(Sw.fits(z, Bool, B.spread(fuel, ts, rs, on))):
  match fuel:
    case 0n:
      g
    case 1n++n:
      spread_fits(n, z, ts, rs, B.round(ts, on, 0n, ts, on, rs), f, round_fits(z, ts, on, 0n, ts, on, rs, f, g))

# The ones the grid lights.
def lit(+nodes: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>, +k: Nat) -> Bool:
  (B.has_nat(nodes, k) && Nat.is_lt(B.rlen(B.row_at(rs, k)), 10n)) || B.has_nat(own, k)

def lit_get(m: Maybe<&2, B.Tile>, +nodes: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>, +k: Nat) -> Maybe<&2, Bool>:
  match m:
    case None{}:
      None{}
    case Some{t}:
      Some{lit(nodes, own, rs, k)}

def get_lit(ps: +List<B.Tile>, i: Nat, +k: Nat, +nodes: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>) ->
    {List.get(&2, Bool, B.lit_first(ps, k, nodes, own, rs), i) == lit_get(List.get(&2, B.Tile, ps, i), nodes, own, rs, Nr.from(i, k)) : Maybe<&2, Bool>}:
  match ps i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+i:
      {==}
    case Con{t, r} 0n:
      {==}
    case Con{t, r} 1n+i:
      get_lit(r, i, 1n+k, nodes, own, rs)

def lit_fits(z: Nat, ps: +List<B.Tile>, +k: Nat, +nodes: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>, f: M.Yes(Sw.fits(z, B.Tile, ps))) -> M.Yes(Sw.fits(z, Bool, B.lit_first(ps, k, nodes, own, rs))):
  match z ps:
    case 0n Nil{}:
      f
    case 0n Con{a, Nil{}}:
      f
    case 0n Con{a, Con{b, r}}:
      {==}
    case 1n+z Nil{}:
      f
    case 1n+z Con{a, r}:
      lit_fits(z, r, 1n+k, nodes, own, rs, f)

def lit_same(m: Maybe<&2, B.Tile>, +z: Nat, +k: Nat, +nodes: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>, +w: M.Yes(Pa.fitsL_Row(z, rs))) ->
    {lit_get(m, St.eL_Nat(z, nodes), St.eL_Nat(z, own), Pa.eL_Row(z, rs), Sw.no(z, k)) == lit_get(m, nodes, own, rs, k) : Maybe<&2, Bool>}:
  match m:
    case None{}:
      {==}
    case Some{t}:
      +re = Pa.eL_Row(z, rs)
      %Equal.sym(Bool, B.has_nat(St.eL_Nat(z, nodes), Sw.no(z, k)), B.has_nat(nodes, k), Pa.same_has_nat(z, nodes, k)) :
        {Some{(_ && Nat.is_lt(B.rlen(B.row_at(re, Sw.no(z, k))), 10n)) || B.has_nat(St.eL_Nat(z, own), Sw.no(z, k))} == Some{lit(nodes, own, rs, k)} : Maybe<&2, Bool>}
      %Equal.sym(Bool, B.has_nat(St.eL_Nat(z, own), Sw.no(z, k)), B.has_nat(own, k), Pa.same_has_nat(z, own, k)) :
        {Some{(B.has_nat(nodes, k) && Nat.is_lt(B.rlen(B.row_at(re, Sw.no(z, k))), 10n)) || _} == Some{lit(nodes, own, rs, k)} : Maybe<&2, Bool>}
      %Equal.sym(+List<Nat>, B.row_at(re, Sw.no(z, k)), St.eL_Nat(z, B.row_at(rs, k)), Pa.same_row_at(z, rs, k, w)) :
        {Some{(B.has_nat(nodes, k) && Nat.is_lt(B.rlen(_), 10n)) || B.has_nat(own, k)} == Some{lit(nodes, own, rs, k)} : Maybe<&2, Bool>}
      %Equal.sym(Nat, B.rlen(St.eL_Nat(z, B.row_at(rs, k))), B.rlen(B.row_at(rs, k)), Pa.same_rlen(z, B.row_at(rs, k))) :
        {Some{(B.has_nat(nodes, k) && Nat.is_lt(_, 10n)) || B.has_nat(own, k)} == Some{lit(nodes, own, rs, k)} : Maybe<&2, Bool>}
      {==}

def lit_place(+z: Nat, +q: Nat, +ts: +List<B.Tile>, +nodes: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>, +h: M.Yes(Pa.fitsL_Tile(z, ts)), +w: M.Yes(Pa.fitsL_Row(z, rs))) ->
    {List.get(&2, Bool, B.lit_first(Pa.eL_Tile(z, ts), 0n, St.eL_Nat(z, nodes), St.eL_Nat(z, own), Pa.eL_Row(z, rs)), Sw.no(z, q)) ==
      List.get(&2, Bool, Sw.at(z, Bool, B.lit_first(ts, 0n, nodes, own, rs)), Sw.no(z, q)) : Maybe<&2, Bool>}:
  +te = Pa.eL_Tile(z, ts)
  +ne = St.eL_Nat(z, nodes)
  +we = St.eL_Nat(z, own)
  +re = Pa.eL_Row(z, rs)
  +old = B.lit_first(ts, 0n, nodes, own, rs)
  +end = List.get(&2, Bool, Sw.at(z, Bool, old), Sw.no(z, q))
  +mt = List.get(&2, B.Tile, ts, q)
  %Equal.sym(Maybe<&2, Bool>, List.get(&2, Bool, B.lit_first(te, 0n, ne, we, re), Sw.no(z, q)), lit_get(List.get(&2, B.Tile, te, Sw.no(z, q)), ne, we, re, Nr.from(Sw.no(z, q), 0n)), get_lit(te, Sw.no(z, q), 0n, ne, we, re)) :
    {_ == end : Maybe<&2, Bool>}
  %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, te, Sw.no(z, q)), mt, Pa.get_Tile(z, ts, q, h)) : {lit_get(_, ne, we, re, Nr.from(Sw.no(z, q), 0n)) == end : Maybe<&2, Bool>}
  %Equal.sym(Nat, Nr.from(Sw.no(z, q), 0n), Sw.no(z, q), Nr.from_zero(Sw.no(z, q))) : {lit_get(mt, ne, we, re, _) == end : Maybe<&2, Bool>}
  %Equal.sym(Maybe<&2, Bool>, lit_get(mt, ne, we, re, Sw.no(z, q)), lit_get(mt, nodes, own, rs, q), lit_same(mt, z, q, nodes, own, rs, w)) : {_ == end : Maybe<&2, Bool>}
  %Nr.from_zero(q) : {lit_get(mt, nodes, own, rs, _) == end : Maybe<&2, Bool>}
  %get_lit(ts, q, 0n, nodes, own, rs) : {_ == end : Maybe<&2, Bool>}
  Equal.sym(Maybe<&2, Bool>, end, List.get(&2, Bool, old, q), Sw.get_at(z, Bool, old, q, lit_fits(z, ts, 0n, nodes, own, rs, fit_of(z, ts, h))))

def lit_each(n: Nat, +z: Nat, +ts: +List<B.Tile>, +nodes: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>, +h: M.Yes(Pa.fitsL_Tile(z, ts)), +w: M.Yes(Pa.fitsL_Row(z, rs))) ->
    Each(n, Bool, B.lit_first(Pa.eL_Tile(z, ts), 0n, St.eL_Nat(z, nodes), St.eL_Nat(z, own), Pa.eL_Row(z, rs)), Sw.at(z, Bool, B.lit_first(ts, 0n, nodes, own, rs))):
  match n:
    case 0n:
      Unit{}
    case 1n++p:
      (at_new(z, Bool, B.lit_first(Pa.eL_Tile(z, ts), 0n, St.eL_Nat(z, nodes), St.eL_Nat(z, own), Pa.eL_Row(z, rs)), Sw.at(z, Bool, B.lit_first(ts, 0n, nodes, own, rs)), p,
        lit_place(z, Sw.no(z, p), ts, nodes, own, rs, h, w)), lit_each(p, z, ts, nodes, own, rs, h, w))

def power_fits(+z: Nat, +ts: +List<B.Tile>, +nodes: +List<Nat>, +own: +List<Nat>, +f: M.Yes(Sw.fits(z, B.Tile, ts))) -> M.Yes(Sw.fits(z, Bool, B.power(ts, nodes, own))):
  spread_fits(B.members(ts), z, ts, wires(ts), B.lit_first(ts, 0n, nodes, own, wires(ts)), f, lit_fits(z, ts, 0n, nodes, own, wires(ts), f))

law power_at:
  for +z: Nat
  for +ts: +List<B.Tile>
  for +nodes: +List<Nat>
  for +own: +List<Nat>
  for +h: M.Yes(Pa.fitsL_Tile(z, ts))
  for +c: M.Yes(calm(z, ts))
  {B.power(Pa.eL_Tile(z, ts), St.eL_Nat(z, nodes), St.eL_Nat(z, own)) == Sw.at(z, Bool, B.power(ts, nodes, own)) : +List<Bool>}

def power_at(z, ts, nodes, own, h, c):
  +te = Pa.eL_Tile(z, ts)
  +ne = St.eL_Nat(z, nodes)
  +we = St.eL_Nat(z, own)
  +rs = wires(ts)
  +w = {wire_fits(z, ts, 0n, ts, B.no_rows(ts), rows_fit(z, ts, fit_of(z, ts, h))) : M.Yes(Pa.fitsL_Row(z, rs))}
  +old = B.lit_first(ts, 0n, nodes, own, rs)
  +end = Sw.at(z, Bool, B.spread(B.members(ts), ts, rs, old))
  +new = B.lit_first(te, 0n, ne, we, Pa.eL_Row(z, rs))
  %Equal.sym(+List<B.Row>, wires(te), Pa.eL_Row(z, rs), wires_at(z, ts, h, c)) : {B.spread(B.members(te), te, _, B.lit_first(te, 0n, ne, we, _)) == end : +List<Bool>}
  %Equal.sym(Nat, B.members(te), B.members(ts), members_at(z, ts)) : {B.spread(_, te, Pa.eL_Row(z, rs), new) == end : +List<Bool>}
  %Equal.sym(+List<Bool>, new, Sw.at(z, Bool, old), alike(Bool, new, Sw.at(z, Bool, old), lit_each(1n+List.length(&2, Bool, new), z, ts, nodes, own, rs, h, w))) :
    {B.spread(B.members(ts), te, Pa.eL_Row(z, rs), _) == end : +List<Bool>}
  spread_at(B.members(ts), z, ts, rs, old, h, lit_fits(z, ts, 0n, nodes, own, rs, fit_of(z, ts, h)), w)
