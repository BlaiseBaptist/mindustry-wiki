import Base
import ./Arith.bend as A
import ./GenAutoRefuse.bend as Rf
import ./GenAutoCert.bend as C
import ./GenAutoInv.bend as In
import ./GenAutoOk.bend as Ok
import ./GenBlocks.bend as G
import ./GenAutoRead.bend as Rd
import ./GenAutoBoard.bend as Bo
import ./GenAutoDrop.bend as De
import ./GenAutoFire.bend as Fi
import ./GenAutoGoes.bend as Go
import ./GenAutoPut.bend as Pu
import ./GenAutoSpot.bend as Sp
import ./Game.bend as Game
import ./GenAutoList.bend as Ls
import ./GenMoves.bend as Mo
import ./GenAutoState.bend as S
import ./GenAutoStep.bend as Se
import ./AutoSums.bend as Su
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Timing.bend as T

# Between the feeds, the blocks' updates and the evening: the same print with
# another cap on the credits, and what the head of a line is like in the evening.

# ---- Another cap ----

def Held(+a: Sp.Caps, x: C.Spot) -> Data:
  match x:
    case C.Head{fresh, +item, quick, due, +h}:
      Sp.Under(a, item, h)
    case C.Tail{fresh, +item, n, r, +h, from, side}:
      Sp.Under(a, item, h)
    case o:
      Unit

def Unders(+a: Sp.Caps, xs: +List<C.Spot>) -> Data:
  match xs:
    case Nil{}:
      Unit
    case Con{+x, r}:
      M.Both(Held(a, x), Unders(a, r))

def held_free(x: C.Spot) -> Held(Sp.Free{}, x):
  match x:
    case C.Make{+fresh, +did, +out, +gg, +held, +steps, +rest}:
      Unit{}
    case C.Head{+fresh, +item, +quick, +due, +hh}:
      Unit{}
    case C.Drain{+fresh, +quick, +side, +due, +s}:
      Unit{}
    case C.Idle{+fresh}:
      Unit{}
    case C.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      Unit{}
    case C.Tail{+fresh, +lit, +lk, +lr, +lh, +from, +side}:
      Unit{}
    case C.Rest{}:
      Unit{}

def unders_free(xs: +List<C.Spot>) -> Unders(Sp.Free{}, xs):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (held_free(x), unders_free(r))

def fit_cap(x: C.Spot, +ts: M.Timing, +mk: G.Maker, +short: Nat, +late: Nat, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +now: Nat, +c1: Sp.Caps, +c2: Sp.Caps, +p: G.Part, +c: G.Cell, +c0: G.Cell, +u: Held(c2, x), h: Sp.Fit(Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, c1}, p, x, c, c0)) -> Sp.Fit(Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, c2}, p, x, c, c0):
  match x:
    case C.Make{+fresh, +did, +out, +gg, +held, +steps, +rest}:
      h
    case C.Head{+fresh, +item, +quick, +due, +hh}:
      (a, h1) = h
      (nm, w) = a
      ((nm, u), h1)
    case C.Drain{+fresh, +quick, +side, +due, +s}:
      h
    case C.Idle{+fresh}:
      h
    case C.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      h
    case C.Tail{+fresh, +lit, +lk, +lr, +lh, +from, +side}:
      (a, h1) = h
      (nm, w) = a
      ((nm, u), h1)
    case C.Rest{}:
      h

def good_cap(parts: +List<G.Part>, xs: +List<C.Spot>, cells: +List<G.Cell>, olds: +List<G.Cell>, +ts: M.Timing, +mk: G.Maker, +short: Nat, +late: Nat, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +now: Nat, +c1: Sp.Caps, +c2: Sp.Caps, +todo: +List<Nat>, +done: +List<Nat>, +k: Nat, +u: Unders(c2, xs), h: Sp.Good(parts, xs, cells, olds, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, c1}, todo, done, k)) -> Sp.Good(parts, xs, cells, olds, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, c2}, todo, done, k):
  match parts xs cells olds:
    case Nil{} Nil{} Nil{} Nil{}:
      Unit{}
    case Con{+p, +ps} Con{+x, +xr} Con{+c, +cs} Con{+c0, +os}:
      (u1, u2) = u
      (hd, tl) = h
      (fit, q) = hd
      ((fit_cap(x, ts, mk, short, late, o, g, vq, vs, m, owed, now, c1, c2, p, c, c0, u1, fit), q), good_cap(ps, xr, cs, os, ts, mk, short, late, o, g, vq, vs, m, owed, now, c1, c2, todo, done, 1n+k, u2, tl))
    case Nil{} Nil{} Nil{} Con{+c0, +os}:
      Empty.absurd(Sp.Good(Nil{}, Nil{}, Nil{}, c0 <> os, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Nil{} Nil{} Con{+c, +cs} Nil{}:
      Empty.absurd(Sp.Good(Nil{}, Nil{}, c <> cs, Nil{}, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Nil{} Nil{} Con{+c, +cs} Con{+c0, +os}:
      Empty.absurd(Sp.Good(Nil{}, Nil{}, c <> cs, c0 <> os, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Nil{} Con{+x, +xr} Nil{} Nil{}:
      Empty.absurd(Sp.Good(Nil{}, x <> xr, Nil{}, Nil{}, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Nil{} Con{+x, +xr} Nil{} Con{+c0, +os}:
      Empty.absurd(Sp.Good(Nil{}, x <> xr, Nil{}, c0 <> os, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Nil{} Con{+x, +xr} Con{+c, +cs} Nil{}:
      Empty.absurd(Sp.Good(Nil{}, x <> xr, c <> cs, Nil{}, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Nil{} Con{+x, +xr} Con{+c, +cs} Con{+c0, +os}:
      Empty.absurd(Sp.Good(Nil{}, x <> xr, c <> cs, c0 <> os, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Con{+p, +ps} Nil{} Nil{} Nil{}:
      Empty.absurd(Sp.Good(p <> ps, Nil{}, Nil{}, Nil{}, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Con{+p, +ps} Nil{} Nil{} Con{+c0, +os}:
      Empty.absurd(Sp.Good(p <> ps, Nil{}, Nil{}, c0 <> os, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Con{+p, +ps} Nil{} Con{+c, +cs} Nil{}:
      Empty.absurd(Sp.Good(p <> ps, Nil{}, c <> cs, Nil{}, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Con{+p, +ps} Nil{} Con{+c, +cs} Con{+c0, +os}:
      Empty.absurd(Sp.Good(p <> ps, Nil{}, c <> cs, c0 <> os, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Con{+p, +ps} Con{+x, +xr} Nil{} Nil{}:
      Empty.absurd(Sp.Good(p <> ps, x <> xr, Nil{}, Nil{}, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Con{+p, +ps} Con{+x, +xr} Nil{} Con{+c0, +os}:
      Empty.absurd(Sp.Good(p <> ps, x <> xr, Nil{}, c0 <> os, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Con{+p, +ps} Con{+x, +xr} Con{+c, +cs} Nil{}:
      Empty.absurd(Sp.Good(p <> ps, x <> xr, c <> cs, Nil{}, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)

law stand_cap:
  for +p: Ok.Plan
  for +parts: +List<G.Part>
  for +olds: +List<G.Cell>
  for +ts: M.Timing
  for +mk: G.Maker
  for +short: Nat
  for +late: Nat
  for +o: U32
  for +g: U32
  for +vq: Nat
  for +vs: Nat
  for +m: Nat
  for +owed: Nat
  for +now: Nat
  for +c1: Sp.Caps
  for +c2: Sp.Caps
  for +xs: +List<C.Spot>
  for w: G.Work
  for +u: Unders(c2, xs)
  for h: Pu.Stand(S.Hall{p, parts, olds, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, c1}}, None{}, xs, w)
  Pu.Stand(S.Hall{p, parts, olds, Sp.Rule{ts, mk, short, late, o, g, vq, vs, m, owed, now, c2}}, None{}, xs, w)

def stand_cap(p, parts, olds, ts, mk, short, late, o, g, vq, vs, m, owed, now, c1, c2, xs, w, u, h):
  match w:
    case G.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (bl, ok) = h
      (go, re) = bl
      ((good_cap(parts, xs, cells, olds, ts, mk, short, late, o, g, vq, vs, m, owed, now, c1, c2, todo, done, 0n, u, go), re), ok)

# ---- One line for each item ----

# How many lines of the item start at a block: GenAutoOk.heads_of for one spot.
def line_at(x: C.Spot, +item: Nat) -> Nat:
  match x:
    case C.Head{fresh, it, quick, due, h}:
      M.ones(Nat.is_eq(it, item))
    case C.Tail{fresh, it, n, r, h, from, side}:
      M.ones(Nat.is_eq(it, item))
    case o:
      0n

def heads_cons(x: C.Spot, +r: +List<C.Spot>, +item: Nat) -> {Ok.heads_of(In.kinds_of(x <> r), item) == Nat.add(line_at(x, item), Ok.heads_of(In.kinds_of(r), item)) : Nat}:
  match x:
    case C.Make{fresh, did, out, g, held, steps, rest}:
      {==}
    case C.Head{fresh, it, quick, due, h}:
      {==}
    case C.Drain{fresh, quick, side, due, s}:
      {==}
    case C.Idle{fresh}:
      {==}
    case C.Link{fresh, it, n, odd, had, far}:
      {==}
    case C.Tail{fresh, it, n, r2, h, from, side}:
      {==}
    case C.Rest{}:
      {==}

# If it is a line of the item, its credit is at most c.
def Lim(b: Bool, +c: Nat, +h: Nat) -> Data:
  match b:
    case True{}:
      T.Le(h, c)
    case False{}:
      Unit

def Limit(+item: Nat, +c: Nat, x: C.Spot) -> Data:
  match x:
    case C.Head{fresh, +it, quick, due, +h}:
      Lim(Nat.is_eq(it, item), c, h)
    case C.Tail{fresh, +it, n, r, +h, from, side}:
      Lim(Nat.is_eq(it, item), c, h)
    case o:
      Unit

def Limits(+item: Nat, +c: Nat, xs: +List<C.Spot>) -> Data:
  match xs:
    case Nil{}:
      Unit
    case Con{+x, r}:
      M.Both(Limit(item, c, x), Limits(item, c, r))

def lim_other(b: Bool, +c: Nat, +h: Nat, +no: {M.ones(b) == 0n : Nat}) -> Lim(b, c, h):
  match b:
    case True{}:
      Empty.absurd(T.Le(h, c), A.false_true(A.le_of_eq(1n, 0n, no)))
    case False{}:
      Unit{}

def lim_own(+item: Nat, +c: Nat, +h: Nat, +le: T.Le(h, c)) -> Lim(Nat.is_eq(item, item), c, h):
  %Equal.sym(Bool, Nat.is_eq(item, item), True{}, A.is_eq_refl(item)) : Lim(_, c, h)
  le

def limit_lone(x: C.Spot, +item: Nat, +c: Nat, +no: {line_at(x, item) == 0n : Nat}) -> Limit(item, c, x):
  match x:
    case C.Make{fresh, did, out, g, held, steps, rest}:
      Unit{}
    case C.Head{fresh, +it, quick, due, +h}:
      lim_other(Nat.is_eq(it, item), c, h, no)
    case C.Drain{fresh, quick, side, due, s}:
      Unit{}
    case C.Idle{fresh}:
      Unit{}
    case C.Link{fresh, it, n, odd, had, far}:
      Unit{}
    case C.Tail{fresh, +it, n, r2, +h, from, side}:
      lim_other(Nat.is_eq(it, item), c, h, no)
    case C.Rest{}:
      Unit{}

# a and b count two parts of a list: with at most n + b in all, a is at most n.
def left_few(+a: Nat, +b: Nat, +n: Nat, +m: Nat, +le: T.Le(Nat.add(a, b), n), +some: T.Le(n, Nat.add(m, b))) -> T.Le(a, m):
  T.lin(T.Claim{T.V{0n}, T.V{3n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{3n}, T.V{1n}}}], [a, b, n, m], (le, (some, Unit{})), {==})

def zero_is(+a: Nat, +le: T.Le(a, 0n)) -> {a == 0n : Nat}:
  A.le_antisym(a, 0n, le, A.zero_le(a))

def limits_none(xs: +List<C.Spot>, +item: Nat, +c: Nat, +no: T.Le(Ok.heads_of(In.kinds_of(xs), item), 0n)) -> Limits(item, c, xs):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      +a = {line_at(x, item) : Nat}
      +b = {Ok.heads_of(In.kinds_of(r), item) : Nat}
      +le = {(%heads_cons(x, r, item) : T.Le(_, 0n)
        no) : T.Le(Nat.add(a, b), 0n)}
      (limit_lone(x, item, c, zero_is(a, left_few(a, b, 0n, 0n, le, A.zero_le(b)))),
        limits_none(r, item, c, left_few(b, a, 0n, 0n, (%A.add_comm(a, b) : T.Le(_, 0n)
          le), A.zero_le(a))))

def line_in(xs: +List<C.Spot>, j: Nat, +item: Nat, +y: C.Spot, +ly: {line_at(y, item) == 1n : Nat}, +get: {List.get(&2, C.Spot, xs, j) == Some{y} : Maybe<&2, C.Spot>}) -> T.Le(1n, Ok.heads_of(In.kinds_of(xs), item)):
  match xs j:
    case Nil{} i:
      Empty.absurd(T.Le(1n, Ok.heads_of(In.kinds_of(Nil{}), item)), Su.none_no(~C.Spot, y, get))
    case Con{+x, +r} 0n:
      %Equal.sym(Nat, Ok.heads_of(In.kinds_of(x <> r), item), Nat.add(line_at(x, item), Ok.heads_of(In.kinds_of(r), item)), heads_cons(x, r, item)) : T.Le(1n, _)
      %Equal.sym(C.Spot, x, y, Su.some_is(~C.Spot, x, y, get)) : T.Le(1n, Nat.add(line_at(_, item), Ok.heads_of(In.kinds_of(r), item)))
      %Equal.sym(Nat, line_at(y, item), 1n, ly) : T.Le(1n, Nat.add(_, Ok.heads_of(In.kinds_of(r), item)))
      A.zero_le(Ok.heads_of(In.kinds_of(r), item))
    case Con{+x, +r} 1n++i:
      %Equal.sym(Nat, Ok.heads_of(In.kinds_of(x <> r), item), Nat.add(line_at(x, item), Ok.heads_of(In.kinds_of(r), item)), heads_cons(x, r, item)) : T.Le(1n, _)
      T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.K{1n}, T.V{1n}}], [line_at(x, item), Ok.heads_of(In.kinds_of(r), item)], (line_in(r, i, item, y, ly, get), Unit{}), {==})

# The item has one line at most, and it starts at j.
law limits_solo:
  for xs: +List<C.Spot>
  for j: Nat
  for +item: Nat
  for +c: Nat
  for +y: C.Spot
  for +one: T.Le(Ok.heads_of(In.kinds_of(xs), item), 1n)
  for +ly: {line_at(y, item) == 1n : Nat}
  for +get: {List.get(&2, C.Spot, xs, j) == Some{y} : Maybe<&2, C.Spot>}
  for +own: Limit(item, c, y)
  Limits(item, c, xs)

def limits_solo(xs, j, item, c, y, one, ly, get, own):
  match xs j:
    case Nil{} i:
      Unit{}
    case Con{+x, +r} 0n:
      +xy = {Su.some_is(~C.Spot, x, y, get) : {x == y : C.Spot}}
      +b = {Ok.heads_of(In.kinds_of(r), item) : Nat}
      +lx = {(%Equal.sym(C.Spot, x, y, xy) : {line_at(_, item) == 1n : Nat}
        ly) : {line_at(x, item) == 1n : Nat}}
      +le = {(%lx : T.Le(Nat.add(_, b), 1n)
        %heads_cons(x, r, item) : T.Le(_, 1n)
        one) : T.Le(Nat.add(1n, b), 1n)}
      ((%Equal.sym(C.Spot, x, y, xy) : Limit(item, c, _)
        own), limits_none(r, item, c, le))
    case Con{+x, +r} 1n++i:
      +a = {line_at(x, item) : Nat}
      +b = {Ok.heads_of(In.kinds_of(r), item) : Nat}
      +le = {(%heads_cons(x, r, item) : T.Le(_, 1n)
        one) : T.Le(Nat.add(a, b), 1n)}
      (limit_lone(x, item, c, zero_is(a, left_few(a, b, 1n, 0n, le, line_in(r, i, item, y, ly, get)))),
        limits_solo(r, i, item, c, y, left_few(b, a, 1n, 1n, (%A.add_comm(a, b) : T.Le(_, 1n)
          le), A.zero_le(a)), ly, get, own))

# ---- All items at once ----

# most: a cap for each item from i on.
def Each(most: +List<Nat>, +i: Nat, +xs: +List<C.Spot>) -> Data:
  match most:
    case Nil{}:
      Unit
    case Con{+c, r}:
      M.Both(Limits(i, c, xs), Each(r, 1n+i, xs))

def each_head(most: +List<Nat>, +i: Nat, +x: C.Spot, +r: +List<C.Spot>, h: Each(most, i, x <> r)) -> Each(most, i, [x]):
  match most:
    case Nil{}:
      Unit{}
    case Con{+c, +ms}:
      (a, b) = h
      (l1, l2) = a
      ((l1, Unit{}), each_head(ms, 1n+i, x, r, b))

def each_rest(most: +List<Nat>, +i: Nat, +x: C.Spot, +r: +List<C.Spot>, h: Each(most, i, x <> r)) -> Each(most, i, r):
  match most:
    case Nil{}:
      Unit{}
    case Con{+c, +ms}:
      (a, b) = h
      (l1, l2) = a
      (l2, each_rest(ms, 1n+i, x, r, b))

# The item is a place in the list of caps.
def inside(x: C.Spot, +n: Nat) -> Bool:
  match x:
    case C.Head{fresh, it, quick, due, h}:
      Nat.is_lt(it, n)
    case C.Tail{fresh, it, n2, r, h, from, side}:
      Nat.is_lt(it, n)
    case o:
      True{}

def insides(xs: +List<C.Spot>, +n: Nat) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      inside(x, n) && insides(r, n)

def lim_true(b: Bool, +c: Nat, +h: Nat, +e: {b == True{} : Bool}, l: Lim(b, c, h)) -> T.Le(h, c):
  match b:
    case True{}:
      l
    case False{}:
      Empty.absurd(T.Le(h, c), A.false_true(e))

# x: a line of the item it with credit h.
def under_at(most: +List<Nat>, k: Nat, +i: Nat, +it: Nat, +h: Nat, +x: C.Spot, +e: {it == Nat.add(k, i) : Nat}, +lt: M.Yes(Nat.is_lt(k, M.len(most))), has: @+n:Nat -> @+c:Nat -> @l:Limit(n, c, x) -> Lim(Nat.is_eq(it, n), c, h), a: Each(most, i, [x])) -> T.Le(h, G.nth0(most, k)):
  match most k:
    case Nil{} 0n:
      Empty.absurd(T.Le(h, G.nth0(Nil{}, 0n)), M.clash(lt))
    case Nil{} 1n++m:
      Empty.absurd(T.Le(h, G.nth0(Nil{}, 1n+m)), M.clash(lt))
    case Con{+c, +r} 0n:
      (b, d) = a
      (l, u) = b
      lim_true(Nat.is_eq(it, i), c, h, A.is_eq_of_eq(it, i, e), has(i, c, l))
    case Con{+c, +r} 1n++m:
      (b, d) = a
      under_at(r, m, 1n+i, it, h, x, Equal.trans(Nat, it, 1n+Nat.add(m, i), Nat.add(m, 1n+i), e, Equal.sym(Nat, Nat.add(m, 1n+i), 1n+Nat.add(m, i), A.add_succ(m, i))), lt, has, d)

def start_at(+it: Nat) -> {it == Nat.add(it, 0n) : Nat}:
  Equal.sym(Nat, Nat.add(it, 0n), it, A.add_zero(it))

def held_each(x: C.Spot, +most: +List<Nat>, +ins: M.Yes(inside(In.kind(x), M.len(most))), a: Each(most, 0n, [x])) -> Held(Sp.Tied{most}, x):
  match x:
    case C.Make{fresh, did, out, g, held, steps, rest}:
      Unit{}
    case C.Head{+fresh, +it, +quick, +due, +h}:
      under_at(most, it, 0n, it, h, C.Head{fresh, it, quick, due, h}, start_at(it), ins, +n => +c => l => l, a)
    case C.Drain{fresh, quick, side, due, s}:
      Unit{}
    case C.Idle{fresh}:
      Unit{}
    case C.Link{fresh, it, n, odd, had, far}:
      Unit{}
    case C.Tail{+fresh, +it, +n2, +r, +h, +from, +side}:
      under_at(most, it, 0n, it, h, C.Tail{fresh, it, n2, r, h, from, side}, start_at(it), ins, +n => +c => l => l, a)
    case C.Rest{}:
      Unit{}

law unders_each:
  for xs: +List<C.Spot>
  for +most: +List<Nat>
  for +ins: M.Yes(insides(In.kinds_of(xs), M.len(most)))
  for +a: Each(most, 0n, xs)
  Unders(Sp.Tied{most}, xs)

def unders_each(xs, most, ins, a):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (held_each(x, most, M.left(inside(In.kind(x), M.len(most)), insides(In.kinds_of(r), M.len(most)), ins), each_head(most, 0n, x, r, a)), unders_each(r, most, M.right(inside(In.kind(x), M.len(most)), insides(In.kinds_of(r), M.len(most)), ins), each_rest(most, 0n, x, r, a)))

# ---- Without its credit ----

def set_same(xs: +List<G.Cell>, j: Nat, +c: G.Cell, +h: {List.get(&2, G.Cell, xs, j) == Some{c} : Maybe<&2, G.Cell>}) -> {List.set(&2, G.Cell, xs, j, c) == xs : +List<G.Cell>}:
  match xs j:
    case Nil{} j2:
      {==}
    case Con{+a, +r} 0n:
      Equal.cong(G.Cell, +List<G.Cell>, y => y <> r, c, a, Equal.sym(G.Cell, a, c, Su.some_is(~G.Cell, a, c, h)))
    case Con{+a, +r} 1n++m:
      Equal.cong(+List<G.Cell>, +List<G.Cell>, s => a <> s, List.set(&2, G.Cell, r, m, c), r, set_same(r, m, c, h))

def stand_note(+e: S.Hall, +zs: +List<C.Spot>, w: G.Work, +j: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +item: Nat, +quick: Bool, +due: Dr.Due, +g: Nat, +h: Nat,
  +get: {List.get(&2, C.Spot, zs, j) == Some{C.Head{fresh, item, quick, due, g}} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, G.Part>}, +gc: {List.get(&2, G.Cell, G.cells_of(w), j) == Some{c} : Maybe<&2, G.Cell>},
  +go: {List.get(&2, G.Cell, S.h_olds(e), j) == Some{c0} : Maybe<&2, G.Cell>}, +pl: M.Yes(Mo.plain(Some{p})), +fit: Sp.Fit(S.h_r(e), p, C.Head{fresh, item, quick, due, h}, c, c0), +q: Sp.Queue(j, C.Head{fresh, item, quick, due, g}, c, Pu.before(None{}, Se.todo_of(w)), Se.done_of(w)),
  all: Pu.Stand(e, None{}, zs, w)) -> Pu.Stand(e, None{}, List.set(&2, C.Spot, zs, j, C.Head{fresh, item, quick, due, h}), w):
  match w:
    case G.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (+b, ok) = all
      ((%set_same(cells, j, c, gc) : S.Blocks(e, List.set(&2, C.Spot, zs, j, C.Head{fresh, item, quick, due, h}), _, todo, done)
        S.blocks_set(e, zs, cells, Ls.Keep{}, j, todo, done, p, c0, C.Head{fresh, item, quick, due, g}, C.Head{fresh, item, quick, due, h}, c, get, gp, go, pl, {==}, {==}, fit, q, b)), ok)

def zero_found(+e: S.Hall, +zs: +List<C.Spot>, +w: G.Work, +j: Nat, +fresh: Bool, +item: Nat, +quick: Bool, +due: Dr.Due, +g: Nat, +long: Bo.Long(S.h_r(e), item, quick), +get: {List.get(&2, C.Spot, zs, j) == Some{C.Head{fresh, item, quick, due, g}} : Maybe<&2, C.Spot>}, +st: Pu.Stand(e, None{}, zs, w),
  fo: Rd.Found(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), j, j, C.Head{fresh, item, quick, due, g}, S.h_parts(e), G.cells_of(w), S.h_olds(e))) -> Pu.Stand(e, None{}, List.set(&2, C.Spot, zs, j, C.Head{fresh, item, quick, due, 0n}), w):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (+fit, q) = r4
  +ru = {Bo.head_runs(S.h_r(e), p, c, c0, fresh, item, quick, due, g, fit) : Sp.Runs(S.h_r(e), item, quick, p, c, due)}
  stand_note(e, zs, w, j, p, c, c0, fresh, item, quick, due, g, 0n, get, g1, g2, g3, De.track_plain(quick, p, De.part_is(S.h_r(e), item, quick, p, c, due, ru)),
    ((Bo.head_belt(S.h_r(e), p, c, c0, fresh, item, quick, due, g, fit), Rf.under_none(Sp.r_cap(S.h_r(e)), item, g, Bo.head_under(S.h_r(e), p, c, c0, fresh, item, quick, due, g, fit))), (ru, Bo.free_calm(S.h_r(e), item, quick, due, fresh, long, Bo.runs_tall(S.h_r(e), item, quick, p, c, due, ru)))), q, st)

law zero_head:
  for +e: S.Hall
  for +zs: +List<C.Spot>
  for +w: G.Work
  for +j: Nat
  for +fresh: Bool
  for +item: Nat
  for +quick: Bool
  for +due: Dr.Due
  for +g: Nat
  for +long: Bo.Long(S.h_r(e), item, quick)
  for +get: {List.get(&2, C.Spot, zs, j) == Some{C.Head{fresh, item, quick, due, g}} : Maybe<&2, C.Spot>}
  for +st: Pu.Stand(e, None{}, zs, w)
  Pu.Stand(e, None{}, List.set(&2, C.Spot, zs, j, C.Head{fresh, item, quick, due, 0n}), w)

def zero_head(e, zs, w, j, fresh, item, quick, due, g, long, get, st):
  zero_found(e, zs, w, j, fresh, item, quick, due, g, long, get, st, Fi.found(e, None{}, zs, w, j, C.Head{fresh, item, quick, due, g}, get, st))

# ---- The other head ----

def item_of(x: C.Spot) -> Nat:
  match x:
    case C.Head{fresh, item, quick, due, h}:
      item
    case C.Link{fresh, item, n, odd, had, far}:
      item
    case C.Tail{fresh, item, n, r, h, from, side}:
      item
    case o:
      0n

def get_other(xs: +List<C.Spot>, i: Nat, j: Nat, +x: C.Spot, +y: C.Spot, +z: C.Spot, +gi: {List.get(&2, C.Spot, xs, i) == Some{x} : Maybe<&2, C.Spot>}, +gj: {List.get(&2, C.Spot, xs, j) == Some{y} : Maybe<&2, C.Spot>}, +no: M.No(Nat.is_eq(item_of(x), item_of(y))), +si: M.Yes(Nat.is_eq(item_of(x), item_of(x)))) -> {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, i, z), j) == Some{y} : Maybe<&2, C.Spot>}:
  match xs i j:
    case Nil{} a b:
      Empty.absurd({List.get(&2, C.Spot, List.set(&2, C.Spot, Nil{}, a, z), b) == Some{y} : Maybe<&2, C.Spot>}, Su.none_no(~C.Spot, x, gi))
    case Con{+u, +r} 0n 0n:
      Empty.absurd({List.get(&2, C.Spot, List.set(&2, C.Spot, u <> r, 0n, z), 0n) == Some{y} : Maybe<&2, C.Spot>}, A.true_false(Equal.trans(Bool, True{}, Nat.is_eq(item_of(x), item_of(x)), False{}, Equal.sym(Bool, Nat.is_eq(item_of(x), item_of(x)), True{}, si),
        (%Equal.trans(C.Spot, y, u, x, Equal.sym(C.Spot, u, y, Su.some_is(~C.Spot, u, y, gj)), Su.some_is(~C.Spot, u, x, gi)) : {Nat.is_eq(item_of(x), item_of(_)) == False{} : Bool}
          no))))
    case Con{+u, +r} 0n 1n++b:
      gj
    case Con{+u, +r} 1n++a 0n:
      gj
    case Con{+u, +r} 1n++a 1n++b:
      get_other(r, a, b, x, y, z, gi, gj, no, si)

# ---- The head by its kind ----

def Lead(+xs: +List<C.Spot>, +j: Nat, +item: Nat, +quick: Bool) -> Data:
  Sigma<&2, &2, Bool, +fresh => Sigma<&2, &2, Dr.Due, +due => Sigma<&2, &2, Nat, +h => {List.get(&2, C.Spot, xs, j) == Some{C.Head{fresh, item, quick, due, h}} : Maybe<&2, C.Spot>}>>>

def is_head(x: C.Spot) -> Bool:
  match x:
    case C.Head{fresh, item, quick, due, h}:
      True{}
    case o:
      False{}

def quick_of(x: C.Spot) -> Bool:
  match x:
    case C.Head{fresh, item, quick, due, h}:
      quick
    case o:
      False{}

def head_kind(x: C.Spot, +xs: +List<C.Spot>, +j: Nat, +item: Nat, +quick: Bool, +gx: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}, +e: {In.kind(x) == C.Head{False{}, item, quick, Dr.D0{}, 0n} : C.Spot}) -> Lead(xs, j, item, quick):
  match x:
    case C.Head{+fresh, +it, +qu, +due, +h}:
      (fresh, (due, (h, (%Equal.cong(C.Spot, Nat, y => item_of(y), C.Head{False{}, it, qu, Dr.D0{}, 0n}, C.Head{False{}, item, quick, Dr.D0{}, 0n}, e) : {List.get(&2, C.Spot, xs, j) == Some{C.Head{fresh, _, quick, due, h}} : Maybe<&2, C.Spot>}
        %Equal.cong(C.Spot, Bool, y => quick_of(y), C.Head{False{}, it, qu, Dr.D0{}, 0n}, C.Head{False{}, item, quick, Dr.D0{}, 0n}, e) : {List.get(&2, C.Spot, xs, j) == Some{C.Head{fresh, it, _, due, h}} : Maybe<&2, C.Spot>}
        gx))))
    case C.Make{+fresh, +did, +out, +gg, +held, +steps, +rest}:
      Empty.absurd(Lead(xs, j, item, quick), M.clash(Equal.cong(C.Spot, Bool, y => is_head(y), In.kind(C.Make{fresh, did, out, gg, held, steps, rest}), C.Head{False{}, item, quick, Dr.D0{}, 0n}, e)))
    case C.Drain{+fresh, +qu, +side, +due, +s}:
      Empty.absurd(Lead(xs, j, item, quick), M.clash(Equal.cong(C.Spot, Bool, y => is_head(y), In.kind(C.Drain{fresh, qu, side, due, s}), C.Head{False{}, item, quick, Dr.D0{}, 0n}, e)))
    case C.Idle{+fresh}:
      Empty.absurd(Lead(xs, j, item, quick), M.clash(Equal.cong(C.Spot, Bool, y => is_head(y), In.kind(C.Idle{fresh}), C.Head{False{}, item, quick, Dr.D0{}, 0n}, e)))
    case C.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      Empty.absurd(Lead(xs, j, item, quick), M.clash(Equal.cong(C.Spot, Bool, y => is_head(y), In.kind(C.Link{fresh, lit, lk, odd, had, far}), C.Head{False{}, item, quick, Dr.D0{}, 0n}, e)))
    case C.Tail{+fresh, +lit, +lk, +lr, +lh, +from, +side}:
      Empty.absurd(Lead(xs, j, item, quick), M.clash(Equal.cong(C.Spot, Bool, y => is_head(y), In.kind(C.Tail{fresh, lit, lk, lr, lh, from, side}), C.Head{False{}, item, quick, Dr.D0{}, 0n}, e)))
    case C.Rest{}:
      Empty.absurd(Lead(xs, j, item, quick), M.clash(Equal.cong(C.Spot, Bool, y => is_head(y), In.kind(C.Rest{}), C.Head{False{}, item, quick, Dr.D0{}, 0n}, e)))

def lead_kind(xs: +List<C.Spot>, j: Nat, +ys: +List<C.Spot>, +n: Nat, +item: Nat, +quick: Bool, +same: {List.get(&2, C.Spot, ys, n) == List.get(&2, C.Spot, xs, j) : Maybe<&2, C.Spot>}, +h: {List.get(&2, C.Spot, In.kinds_of(xs), j) == Some{C.Head{False{}, item, quick, Dr.D0{}, 0n}} : Maybe<&2, C.Spot>}) -> Lead(ys, n, item, quick):
  match xs j:
    case Nil{} i:
      Empty.absurd(Lead(ys, n, item, quick), Su.none_no(~C.Spot, C.Head{False{}, item, quick, Dr.D0{}, 0n}, h))
    case Con{+x, +r} 0n:
      head_kind(x, ys, n, item, quick, same, Su.some_is(~C.Spot, In.kind(x), C.Head{False{}, item, quick, Dr.D0{}, 0n}, h))
    case Con{+x, +r} 1n++i:
      lead_kind(r, i, ys, n, item, quick, same, h)

law lead_is:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<C.Spot>
  for +w: G.Work
  for +j: Nat
  for +item: Nat
  for +quick: Bool
  for +kj: {List.get(&2, C.Spot, S.p_kinds(S.h_p(e)), j) == Some{C.Head{False{}, item, quick, Dr.D0{}, 0n}} : Maybe<&2, C.Spot>}
  for +st: Pu.Stand(e, v, xs, w)
  Lead(xs, j, item, quick)

def lead_is(e, v, xs, w, j, item, quick, kj, st):
  lead_kind(xs, j, xs, j, item, quick, {==}, (%Equal.sym(+List<C.Spot>, In.kinds_of(xs), S.p_kinds(S.h_p(e)), Go.stand_kinds(e, v, xs, w, st)) : {List.get(&2, C.Spot, _, j) == Some{C.Head{False{}, item, quick, Dr.D0{}, 0n}} : Maybe<&2, C.Spot>}
    kj))

# ---- A phase conveyor by its kind ----

# The first block of a line, as the plan has it.
def Stem(+ks: +List<C.Spot>, +j: Nat, +item: Nat, lip: C.Lip) -> Data:
  match lip:
    case C.Onto{+quick}:
      {List.get(&2, C.Spot, ks, j) == Some{C.Head{False{}, item, quick, Dr.D0{}, 0n}} : Maybe<&2, C.Spot>}
    case C.Thru{+far}:
      M.Both({List.get(&2, C.Spot, ks, j) == Some{C.Link{False{}, item, 0n, False{}, False{}, far}} : Maybe<&2, C.Spot>}, Sigma<&2, &2, Game.Rot, +side => {List.get(&2, C.Spot, ks, far) == Some{C.Tail{False{}, item, 0n, 0n, 0n, j, side}} : Maybe<&2, C.Spot>}>)

def Linked(+xs: +List<C.Spot>, +j: Nat, +item: Nat, +far: Nat) -> Data:
  Sigma<&2, &2, Bool, +fresh => Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Bool, +odd => Sigma<&2, &2, Bool, +had => {List.get(&2, C.Spot, xs, j) == Some{C.Link{fresh, item, n, odd, had, far}} : Maybe<&2, C.Spot>}>>>>

def Tailed(+xs: +List<C.Spot>, +far: Nat, +item: Nat, +from: Nat, +side: Game.Rot) -> Data:
  Sigma<&2, &2, Bool, +fresh => Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Nat, +r => Sigma<&2, &2, Nat, +h => {List.get(&2, C.Spot, xs, far) == Some{C.Tail{fresh, item, n, r, h, from, side}} : Maybe<&2, C.Spot>}>>>>

def far_of(x: C.Spot) -> Nat:
  match x:
    case C.Link{fresh, item, n, odd, had, far}:
      far
    case C.Tail{fresh, item, n, r, h, from, side}:
      from
    case o:
      0n

def side_of(x: C.Spot) -> Game.Rot:
  match x:
    case C.Tail{fresh, item, n, r, h, from, side}:
      side
    case o:
      Game.East{}

def link_like(x: C.Spot) -> Bool:
  match x:
    case C.Link{fresh, item, n, odd, had, far}:
      True{}
    case o:
      False{}

def tail_like(x: C.Spot) -> Bool:
  match x:
    case C.Tail{fresh, item, n, r, h, from, side}:
      True{}
    case o:
      False{}

def linked_kind(x: C.Spot, +xs: +List<C.Spot>, +j: Nat, +item: Nat, +far: Nat, +gx: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}, +e: {In.kind(x) == C.Link{False{}, item, 0n, False{}, False{}, far} : C.Spot}) -> Linked(xs, j, item, far):
  match x:
    case C.Make{+fresh, +did, +out, +gg, +held, +steps, +rest}:
      Empty.absurd(Linked(xs, j, item, far), M.clash(Equal.cong(C.Spot, Bool, y => link_like(y), In.kind(C.Make{fresh, did, out, gg, held, steps, rest}), C.Link{False{}, item, 0n, False{}, False{}, far}, e)))
    case C.Head{+fresh, +it, +quick, +due, +hh}:
      Empty.absurd(Linked(xs, j, item, far), M.clash(Equal.cong(C.Spot, Bool, y => link_like(y), In.kind(C.Head{fresh, it, quick, due, hh}), C.Link{False{}, item, 0n, False{}, False{}, far}, e)))
    case C.Drain{+fresh, +quick, +sd, +due, +s9}:
      Empty.absurd(Linked(xs, j, item, far), M.clash(Equal.cong(C.Spot, Bool, y => link_like(y), In.kind(C.Drain{fresh, quick, sd, due, s9}), C.Link{False{}, item, 0n, False{}, False{}, far}, e)))
    case C.Idle{+fresh}:
      Empty.absurd(Linked(xs, j, item, far), M.clash(Equal.cong(C.Spot, Bool, y => link_like(y), In.kind(C.Idle{fresh}), C.Link{False{}, item, 0n, False{}, False{}, far}, e)))
    case C.Link{+fresh, +it, +k2, +odd, +had, +fa}:
      (fresh, (k2, (odd, (had, (%Equal.cong(C.Spot, Nat, y => item_of(y), C.Link{False{}, it, 0n, False{}, False{}, fa}, C.Link{False{}, item, 0n, False{}, False{}, far}, e) : {List.get(&2, C.Spot, xs, j) == Some{C.Link{fresh, _, k2, odd, had, far}} : Maybe<&2, C.Spot>}
        %Equal.cong(C.Spot, Nat, y => far_of(y), C.Link{False{}, it, 0n, False{}, False{}, fa}, C.Link{False{}, item, 0n, False{}, False{}, far}, e) : {List.get(&2, C.Spot, xs, j) == Some{C.Link{fresh, it, k2, odd, had, _}} : Maybe<&2, C.Spot>}
        gx)))))
    case C.Tail{+fresh, +it, +k2, +r2, +h2, +fa, +fas}:
      Empty.absurd(Linked(xs, j, item, far), M.clash(Equal.cong(C.Spot, Bool, y => link_like(y), In.kind(C.Tail{fresh, it, k2, r2, h2, fa, fas}), C.Link{False{}, item, 0n, False{}, False{}, far}, e)))
    case C.Rest{}:
      Empty.absurd(Linked(xs, j, item, far), M.clash(Equal.cong(C.Spot, Bool, y => link_like(y), In.kind(C.Rest{}), C.Link{False{}, item, 0n, False{}, False{}, far}, e)))

def linked_at(xs: +List<C.Spot>, j: Nat, +ys: +List<C.Spot>, +n: Nat, +item: Nat, +far: Nat, +same: {List.get(&2, C.Spot, ys, n) == List.get(&2, C.Spot, xs, j) : Maybe<&2, C.Spot>}, +h: {List.get(&2, C.Spot, In.kinds_of(xs), j) == Some{C.Link{False{}, item, 0n, False{}, False{}, far}} : Maybe<&2, C.Spot>}) -> Linked(ys, n, item, far):
  match xs j:
    case Nil{} i:
      Empty.absurd(Linked(ys, n, item, far), Su.none_no(~C.Spot, C.Link{False{}, item, 0n, False{}, False{}, far}, h))
    case Con{+x, +r} 0n:
      linked_kind(x, ys, n, item, far, same, Su.some_is(~C.Spot, In.kind(x), C.Link{False{}, item, 0n, False{}, False{}, far}, h))
    case Con{+x, +r} 1n++i:
      linked_at(r, i, ys, n, item, far, same, h)

def linked_is(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +w: G.Work, +j: Nat, +item: Nat, +far: Nat, +kj: {List.get(&2, C.Spot, S.p_kinds(S.h_p(e)), j) == Some{C.Link{False{}, item, 0n, False{}, False{}, far}} : Maybe<&2, C.Spot>}, +st: Pu.Stand(e, v, xs, w)) -> Linked(xs, j, item, far):
  linked_at(xs, j, xs, j, item, far, {==}, (%Equal.sym(+List<C.Spot>, In.kinds_of(xs), S.p_kinds(S.h_p(e)), Go.stand_kinds(e, v, xs, w, st)) : {List.get(&2, C.Spot, _, j) == Some{C.Link{False{}, item, 0n, False{}, False{}, far}} : Maybe<&2, C.Spot>}
    kj))

def tailed_kind(x: C.Spot, +xs: +List<C.Spot>, +j: Nat, +item: Nat, +from: Nat, +side: Game.Rot, +gx: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}, +e: {In.kind(x) == C.Tail{False{}, item, 0n, 0n, 0n, from, side} : C.Spot}) -> Tailed(xs, j, item, from, side):
  match x:
    case C.Make{+fresh, +did, +out, +gg, +held, +steps, +rest}:
      Empty.absurd(Tailed(xs, j, item, from, side), M.clash(Equal.cong(C.Spot, Bool, y => tail_like(y), In.kind(C.Make{fresh, did, out, gg, held, steps, rest}), C.Tail{False{}, item, 0n, 0n, 0n, from, side}, e)))
    case C.Head{+fresh, +it, +quick, +due, +hh}:
      Empty.absurd(Tailed(xs, j, item, from, side), M.clash(Equal.cong(C.Spot, Bool, y => tail_like(y), In.kind(C.Head{fresh, it, quick, due, hh}), C.Tail{False{}, item, 0n, 0n, 0n, from, side}, e)))
    case C.Drain{+fresh, +quick, +sd, +due, +s9}:
      Empty.absurd(Tailed(xs, j, item, from, side), M.clash(Equal.cong(C.Spot, Bool, y => tail_like(y), In.kind(C.Drain{fresh, quick, sd, due, s9}), C.Tail{False{}, item, 0n, 0n, 0n, from, side}, e)))
    case C.Idle{+fresh}:
      Empty.absurd(Tailed(xs, j, item, from, side), M.clash(Equal.cong(C.Spot, Bool, y => tail_like(y), In.kind(C.Idle{fresh}), C.Tail{False{}, item, 0n, 0n, 0n, from, side}, e)))
    case C.Link{+fresh, +it, +k2, +odd, +had, +fa}:
      Empty.absurd(Tailed(xs, j, item, from, side), M.clash(Equal.cong(C.Spot, Bool, y => tail_like(y), In.kind(C.Link{fresh, it, k2, odd, had, fa}), C.Tail{False{}, item, 0n, 0n, 0n, from, side}, e)))
    case C.Tail{+fresh, +it, +k2, +r2, +h2, +fa, +fas}:
      (fresh, (k2, (r2, (h2, (%Equal.cong(C.Spot, Nat, y => item_of(y), C.Tail{False{}, it, 0n, 0n, 0n, fa, fas}, C.Tail{False{}, item, 0n, 0n, 0n, from, side}, e) : {List.get(&2, C.Spot, xs, j) == Some{C.Tail{fresh, _, k2, r2, h2, from, side}} : Maybe<&2, C.Spot>}
        %Equal.cong(C.Spot, Nat, y => far_of(y), C.Tail{False{}, it, 0n, 0n, 0n, fa, fas}, C.Tail{False{}, item, 0n, 0n, 0n, from, side}, e) : {List.get(&2, C.Spot, xs, j) == Some{C.Tail{fresh, it, k2, r2, h2, _, side}} : Maybe<&2, C.Spot>}
        %Equal.cong(C.Spot, Game.Rot, y => side_of(y), C.Tail{False{}, it, 0n, 0n, 0n, fa, fas}, C.Tail{False{}, item, 0n, 0n, 0n, from, side}, e) : {List.get(&2, C.Spot, xs, j) == Some{C.Tail{fresh, it, k2, r2, h2, fa, _}} : Maybe<&2, C.Spot>}
        gx)))))
    case C.Rest{}:
      Empty.absurd(Tailed(xs, j, item, from, side), M.clash(Equal.cong(C.Spot, Bool, y => tail_like(y), In.kind(C.Rest{}), C.Tail{False{}, item, 0n, 0n, 0n, from, side}, e)))

def tailed_at(xs: +List<C.Spot>, j: Nat, +ys: +List<C.Spot>, +n: Nat, +item: Nat, +from: Nat, +side: Game.Rot, +same: {List.get(&2, C.Spot, ys, n) == List.get(&2, C.Spot, xs, j) : Maybe<&2, C.Spot>}, +h: {List.get(&2, C.Spot, In.kinds_of(xs), j) == Some{C.Tail{False{}, item, 0n, 0n, 0n, from, side}} : Maybe<&2, C.Spot>}) -> Tailed(ys, n, item, from, side):
  match xs j:
    case Nil{} i:
      Empty.absurd(Tailed(ys, n, item, from, side), Su.none_no(~C.Spot, C.Tail{False{}, item, 0n, 0n, 0n, from, side}, h))
    case Con{+x, +r} 0n:
      tailed_kind(x, ys, n, item, from, side, same, Su.some_is(~C.Spot, In.kind(x), C.Tail{False{}, item, 0n, 0n, 0n, from, side}, h))
    case Con{+x, +r} 1n++i:
      tailed_at(r, i, ys, n, item, from, side, same, h)

def tailed_is(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +w: G.Work, +j: Nat, +item: Nat, +from: Nat, +side: Game.Rot, +kj: {List.get(&2, C.Spot, S.p_kinds(S.h_p(e)), j) == Some{C.Tail{False{}, item, 0n, 0n, 0n, from, side}} : Maybe<&2, C.Spot>}, +st: Pu.Stand(e, v, xs, w)) -> Tailed(xs, j, item, from, side):
  tailed_at(xs, j, xs, j, item, from, side, {==}, (%Equal.sym(+List<C.Spot>, In.kinds_of(xs), S.p_kinds(S.h_p(e)), Go.stand_kinds(e, v, xs, w, st)) : {List.get(&2, C.Spot, _, j) == Some{C.Tail{False{}, item, 0n, 0n, 0n, from, side}} : Maybe<&2, C.Spot>}
    kj))

