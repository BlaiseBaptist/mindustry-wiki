import Base
import ./Arith.bend as A
import ./ChainBits.bend as Lo
import ./Machine.bend as M
import ./PyraIn.bend as In
import ./PyraLast.bend as La
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./PyraOrder.bend as Or
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# The conveyor that takes the product out, when the machine makes an item every 29 ticks or more. An item
# needs 29 visits to leave, so the next one may come in the very tick in which it leaves, before the belt's
# visit: then the belt holds two for a moment (`pair`).
# r: steps left of the machine's craft at least. u: 1 while the machine's visit is to come, o: while the belt's is.

# An item that leaves at the next visit, and another one behind it.
def last() -> On.Bt:
  On.Bt{Li.P1{526133664}, 526133664, 0n}

def pair() -> On.Bt:
  On.Bt{Li.P2{526133664, 0}, 526133664, 0n}

def Out(x: On.Bt, +rs: +List<Ta.Page>, +r: Nat, +u: Nat, +o: Nat) -> Data:
  match x:
    case On.Bt{Li.P2{h0, h1}, low, n}:
      M.Both({On.Bt{Li.P2{h0, h1}, low, n} == pair() : On.Bt}, M.Both({o == 1n : Nat}, M.Both({u == 0n : Nat}, T.Le(28n, r))))
    case On.Bt{Li.P3{h0, h1, h2}, low, n}:
      Empty
    case x:
      Lo.Out(x, rs, 1n+r, u, o)

# ---- The last state of the list ----

def nigh(r: Ta.Row) -> Bool:
  match r:
    case Ta.Row{+b, +low, +n, x, y, z}:
      Ta.imp(Nat.is_le(n, 1n) && Li.some(b), U32.is_eq(low, 526133664) && Ta.same(b, Li.P1{526133664}))

def nigh_rows(xs: +List<Ta.Row>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{r, t}:
      nigh(r) && nigh_rows(t)

def nigh_page(p: Ta.Page) -> Bool:
  match p:
    case Ta.Page{rows}:
      nigh_rows(rows)

def nigh_all(ps: +List<Ta.Page>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, t}:
      nigh_page(p) && nigh_all(t)

def nigh_in(r: Maybe<&2, Ta.Row>) -> Bool:
  match r:
    case None{}:
      True{}
    case Some{x}:
      nigh(x)

def outs_nigh() -> M.Yes(nigh_all(La.outs())):
  {==}

def nigh_get(xs: +List<Ta.Row>, i: Nat, +ok: M.Yes(nigh_rows(xs))) -> M.Yes(nigh_in(List.get(&2, Ta.Row, xs, i))):
  match xs i:
    case Nil{} i:
      {==}
    case Con{+r, +t} 0n:
      M.left(nigh(r), nigh_rows(t), ok)
    case Con{+r, +t} 1n+j:
      nigh_get(t, j, M.right(nigh(r), nigh_rows(t), ok))

def nigh_on(p: Ta.Page, +j: Nat, +ok: M.Yes(nigh_page(p))) -> M.Yes(nigh_in(Ta.row_on(Some{p}, j))):
  match p:
    case Ta.Page{+rows}:
      nigh_get(rows, j, ok)

def nigh_book(ps: +List<Ta.Page>, u: Nat, +v: Nat, +ok: M.Yes(nigh_all(ps))) -> M.Yes(nigh_in(Ta.row_on(List.get(&2, Ta.Page, ps, u), v))):
  match ps u:
    case Nil{} u:
      {==}
    case Con{+p, +t} 0n:
      nigh_on(p, v, M.left(nigh_page(p), nigh_all(t), ok))
    case Con{+p, +t} 1n+w:
      nigh_book(t, w, v, M.right(nigh_page(p), nigh_all(t), ok))

def nigh_look(i: Ta.Ix, +rs: +List<Ta.Page>, +ok: M.Yes(nigh_all(rs))) -> M.Yes(nigh_in(Ta.look(rs, i))):
  match i:
    case Ta.Ix{+u, +v}:
      nigh_book(rs, u, v, ok)

def nigh_two(+b: Li.Pos, +low: U32, +h: M.Yes(U32.is_eq(low, 526133664) && Ta.same(b, Li.P1{526133664}))) -> {On.Bt{b, low, 0n} == last() : On.Bt}:
  %Equal.sym(U32, low, 526133664, M.u32_sound(low, 526133664, M.left(U32.is_eq(low, 526133664), Ta.same(b, Li.P1{526133664}), h))) : {On.Bt{b, _, 0n} == last() : On.Bt}
  %Equal.sym(Li.Pos, b, Li.P1{526133664}, Ta.same_eq(b, Li.P1{526133664}, M.right(U32.is_eq(low, 526133664), Ta.same(b, Li.P1{526133664}), h))) : {On.Bt{_, 526133664, 0n} == last() : On.Bt}
  {==}

def nigh_row(r: Maybe<&2, Ta.Row>, +b: Li.Pos, +low: U32, +ok: M.Yes(nigh_in(r)), +a: M.Yes(Ta.is_row(r, b, low)), +w: M.Yes(Nat.is_le(Ta.wait_in(r), 1n)), +so: M.Yes(Li.some(b))) -> {On.Bt{b, low, 0n} == last() : On.Bt}:
  match r:
    case None{}:
      Empty.absurd({On.Bt{b, low, 0n} == last() : On.Bt}, M.clash(a))
    case Some{Ta.Row{+pos, +l, +n, x, y, z}}:
      +e = {Ta.same_eq(pos, b, M.right(U32.is_eq(l, low), Ta.same(pos, b), a)) : {pos == b : Li.Pos}}
      +e2 = {M.u32_sound(l, low, M.left(U32.is_eq(l, low), Ta.same(pos, b), a)) : {l == low : U32}}
      nigh_two(b, low, (%e2 : M.Yes(U32.is_eq(_, 526133664) && Ta.same(b, Li.P1{526133664}));
        (%e : M.Yes(U32.is_eq(l, 526133664) && Ta.same(_, Li.P1{526133664}));
         Ta.use(Nat.is_le(n, 1n) && Li.some(pos), U32.is_eq(l, 526133664) && Ta.same(pos, Li.P1{526133664}), ok,
           Ta.both(Nat.is_le(n, 1n), Li.some(pos), w, (%Equal.sym(Li.Pos, pos, b, e) : M.Yes(Li.some(_)); so))))))

# An item with one visit to go is in one place only.
def nigh_is(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +v: Nat, k: Ta.K(rs, b, low, v), +ok: M.Yes(nigh_all(rs)), +h: T.Le(v, 1n), +so: M.Yes(Li.some(b))) -> {On.Bt{b, low, 0n} == last() : On.Bt}:
  (+i, p) = k
  (a, e) = p
  nigh_row(Ta.look(rs, i), b, low, nigh_look(i, rs, ok), a, A.le_trans(Ta.wait(rs, i), v, 1n, e, h), so)

# ---- When a craft ends ----

# The outlet belt is empty or holds the item that leaves at its next visit, which is still to come.
def Free(+b: Li.Pos, +low: U32, +n: Nat, +o: Nat) -> Data:
  M.Both({On.Bt{b, low, n} == last() : On.Bt}, {o == 1n : Nat})

def one_of(o: Nat, +h: T.Le(o, 1n), +g: T.Le(1n, o)) -> {o == 1n : Nat}:
  match o:
    case 0n:
      Empty.absurd({0n == 1n : Nat}, M.clash(g))
    case 1n:
      {==}
    case 2n+k:
      Empty.absurd({2n+k == 1n : Nat}, M.clash(h))

def one_none(+e: {1n == 0n : Nat}) -> Empty:
  M.clash(A.le_of_eq(1n, 0n, e))

def free_at(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +n: Nat, +o: Nat, +mO: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), mO, False{})), +nk: M.Yes(nigh_all(rs)), +so: M.Yes(Li.some(b)), +h: T.Le(o, 1n), +z: {n == 0n : Nat},
  sg: Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 1n), Nat.add(1n, o)))>) -> Free(b, low, n, o):
  (+v, r) = sg
  (+k, +g) = r
  +v1 = {Ta.k_shut(rs, On.slow(), mO, False{}, ok, b, low, v, k, Lo.waits(b, low, so)) : T.Le(1n, v)}
  +vo = {T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{1n}, T.V{1n}}}], [v, o], (g, Unit{}), {==}) : T.Le(v, o)}
  ((%Equal.sym(Nat, n, 0n, z) : {On.Bt{b, low, _} == last() : On.Bt}; nigh_is(rs, b, low, v, k, nk, A.le_trans(v, o, 1n, vo, h), so)), one_of(o, h, A.le_trans(1n, v, o, v1, vo)))

def free_go(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +n: Nat, +o: Nat, +mO: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), mO, False{})), +nk: M.Yes(nigh_all(rs)), +so: M.Yes(Li.some(b)), +h: T.Le(o, 1n),
  p: M.Both({n == 0n : Nat}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 1n), Nat.add(1n, o)))>)) -> Free(b, low, n, o):
  (z, sg) = p
  free_at(rs, b, low, n, o, mO, ok, nk, so, h, z, sg)

def free(b: Li.Pos, +low: U32, +n: Nat, +rs: +List<Ta.Page>, +o: Nat, +mO: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), mO, False{})), +nk: M.Yes(nigh_all(rs)), +so: M.Yes(Li.some(b)), +h: T.Le(o, 1n), x: Out(On.Bt{b, low, n}, rs, 0n, 1n, o)) -> Free(b, low, n, o):
  match b:
    case Li.P0{}:
      Empty.absurd(Free(Li.P0{}, low, n, o), M.clash(so))
    case Li.P1{+h0}:
      free_go(rs, Li.P1{h0}, low, n, o, mO, ok, nk, so, h, x)
    case Li.P2{+h0, +h1}:
      (a, r) = x
      (b1, r1) = r
      (c, d) = r1
      Empty.absurd(Free(Li.P2{h0, h1}, low, n, o), one_none(c))
    case Li.P3{+h0, +h1, +h2}:
      Empty.absurd(Free(Li.P3{h0, h1, h2}, low, n, o), x)

# ---- The visits ----

def less_flat(k: Nat) -> T.Le(Nat.sub(k, 0n), 1n+k):
  match k:
    case 0n:
      {==}
    case 1n++j:
      A.le_succ(1n+j)

def less(m: Nat) -> T.Le(Nat.sub(m, 1n), m):
  match m:
    case 0n:
      {==}
    case 1n++k:
      less_flat(k)

# The machine's visit, without an item: at most one step less is left.
def out_done(x: On.Bt, +rs: +List<Ta.Page>, +r: Nat, +o: Nat, h: Out(x, rs, r, 1n, o), +z: Nat, +g: T.Le(r, 1n+z)) -> Out(x, rs, z, 0n, o):
  match x:
    case On.Bt{Li.P0{}, +low, +n}:
      Lo.out_done(On.Bt{Li.P0{}, low, n}, rs, 1n+r, o, h, 1n+z, g)
    case On.Bt{Li.P1{+h0}, +low, +n}:
      Lo.out_done(On.Bt{Li.P1{h0}, low, n}, rs, 1n+r, o, h, 1n+z, g)
    case On.Bt{Li.P2{+h0, +h1}, +low, +n}:
      (a, r0) = h
      (b1, r1) = r0
      (c, d) = r1
      Empty.absurd(Out(On.Bt{Li.P2{h0, h1}, low, n}, rs, z, 0n, o), one_none(c))
    case On.Bt{Li.P3{+h0, +h1, +h2}, +low, +n}:
      Empty.absurd(Out(On.Bt{Li.P3{h0, h1, h2}, low, n}, rs, z, 0n, o), h)

# From one tick to the next.
def out_up(x: On.Bt, +rs: +List<Ta.Page>, +r: Nat, h: Out(x, rs, r, 0n, 0n)) -> Out(x, rs, r, 1n, Or.awake(Lo.nap(x))):
  match x:
    case On.Bt{Li.P0{}, +low, +n}:
      Lo.out_up(On.Bt{Li.P0{}, low, n}, rs, 1n+r, h)
    case On.Bt{Li.P1{+h0}, +low, +n}:
      Lo.out_up(On.Bt{Li.P1{h0}, low, n}, rs, 1n+r, h)
    case On.Bt{Li.P2{+h0, +h1}, +low, +n}:
      (a, r0) = h
      (b1, r1) = r0
      Empty.absurd(Out(On.Bt{Li.P2{h0, h1}, low, n}, rs, r, 1n, Or.awake(n)), one_none(Equal.sym(Nat, 0n, 1n, b1)))
    case On.Bt{Li.P3{+h0, +h1, +h2}, +low, +n}:
      Empty.absurd(Out(On.Bt{Li.P3{h0, h1, h2}, low, n}, rs, r, 1n, Or.awake(n)), h)

# An item comes onto the empty belt.
def out_new(+rs: +List<Ta.Page>, +o: Nat, +mO: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), mO, False{})), +i0: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +j0: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +r: Nat, +h: T.Le(mO, 1n+r)) ->
    Out(On.Bt{Li.P1{0}, M.one(), 0n}, rs, r, 0n, o):
  ({==}, (mO, (Ta.k_push(rs, On.slow(), mO, False{}, ok, Li.P0{}, M.one(), 0n, (Ta.Ix{0n, 0n}, (i0, A.le_of_eq(Ta.wait(rs, Ta.Ix{0n, 0n}), 0n, j0))), {==}),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [mO, r, o], (h, Unit{}), {==}))))

def empty_most(+low: U32, +n: Nat, h: M.Both({low == M.one() : U32}, T.Le(n, 60n))) -> {M.one() == low : U32}:
  (a, b) = h
  Equal.sym(U32, low, M.one(), a)

# The belt's visit when it holds the pair: the first leaves and the other is as after its first visit.
def pair_goes(+rs: +List<Ta.Page>, +mO: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), mO, False{})), +i0: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +j0: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +r: Nat, +h: T.Le(mO, 1n+r)) ->
    Out(Lo.bt(Li.pass(Li.P2{526133664, 0}, On.slow())), rs, r, 0n, 0n):
  ({==}, (Nat.sub(mO, 1n), (Ta.k_on(rs, On.slow(), mO, False{}, ok, Li.P1{0}, M.one(), mO,
      Ta.k_push(rs, On.slow(), mO, False{}, ok, Li.P0{}, M.one(), 0n, (Ta.Ix{0n, 0n}, (i0, A.le_of_eq(Ta.wait(rs, Ta.Ix{0n, 0n}), 0n, j0))), {==}), {==}),
    A.le_trans(Nat.add(Nat.sub(mO, 1n), 0n), Nat.add(mO, 0n), 1n+Nat.add(r, 0n), A.add_le_add_r(Nat.sub(mO, 1n), mO, 0n, less(mO)), A.add_le_add_r(mO, 1n+r, 0n, h)))))
