import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./SurgeOne.bend as On
import ./SurgeSteps.bend as Se
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# The way out that two smelters share: a belt that nobody stops, and the surge alloy
# that waits in the smelters' stores.
# Written by explore/surge/gen/gen_pairorder.py and fill.py, after PyraPairExit.bend of claude/bend2-pyratite.
#
# A smelter offers from its store in every fifth tick. e: ticks until the next such
# tick. 5 m + e: ticks until such a tick finds the belt open for sure. k0, k1: how
# many wait. r0, r1: steps left of the crafts. u0, u1: visits of the smelters to come
# in this tick, uo: the belt's.

# ---- An item raises the belt's wait by at most 12 visits ----

def rise_row(r: Ta.Row, +rs: +List<Ta.Page>) -> Bool:
  match r:
    case Ta.Row{b, low, n, x, y, z}:
      Nat.is_le(Ta.wait(rs, z), 12n+n)

def rise_rows(xs: +List<Ta.Row>, +rs: +List<Ta.Page>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{r, t}:
      rise_row(r, rs) && rise_rows(t, rs)

def rise_page(p: Ta.Page, +rs: +List<Ta.Page>) -> Bool:
  match p:
    case Ta.Page{rows}:
      rise_rows(rows, rs)

def rises(ps: +List<Ta.Page>, +rs: +List<Ta.Page>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, t}:
      rise_page(p, rs) && rises(t, rs)

def Rose(+r: Maybe<&2, Ta.Row>, +rs: +List<Ta.Page>) -> Data:
  M.Yes(Nat.is_le(Ta.wait(rs, Ta.more_in(r)), 12n+Ta.wait_in(r)))

def rose_none(+rs: +List<Ta.Page>, +o: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}) -> Rose(None{}, rs):
  %Equal.sym(Nat, Ta.wait(rs, Ta.Ix{0n, 0n}), 0n, o) : M.Yes(Nat.is_le(_, 12n))
  {==}

def rose_row(xs: +List<Ta.Row>, i: Nat, +rs: +List<Ta.Page>, +o: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +ok: M.Yes(rise_rows(xs, rs))) -> Rose(List.get(&2, Ta.Row, xs, i), rs):
  match xs i:
    case Nil{} i:
      rose_none(rs, o)
    case Con{Ta.Row{+b, +low, +n, +x, +y, +z}, +t} 0n:
      M.left(rise_row(Ta.Row{b, low, n, x, y, z}, rs), rise_rows(t, rs), ok)
    case Con{+r, +t} 1n+j:
      rose_row(t, j, rs, o, M.right(rise_row(r, rs), rise_rows(t, rs), ok))

def rose_page(p: Ta.Page, +j: Nat, +rs: +List<Ta.Page>, +o: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +ok: M.Yes(rise_page(p, rs))) -> Rose(Ta.row_on(Some{p}, j), rs):
  match p:
    case Ta.Page{+rows}:
      rose_row(rows, j, rs, o, ok)

def rose_book(ps: +List<Ta.Page>, u: Nat, +v: Nat, +rs: +List<Ta.Page>, +o: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +ok: M.Yes(rises(ps, rs))) -> Rose(Ta.row_on(List.get(&2, Ta.Page, ps, u), v), rs):
  match ps u:
    case Nil{} u:
      rose_none(rs, o)
    case Con{+p, +t} 0n:
      rose_page(p, v, rs, o, M.left(rise_page(p, rs), rises(t, rs), ok))
    case Con{+p, +t} 1n+w:
      rose_book(t, w, v, rs, o, M.right(rise_page(p, rs), rises(t, rs), ok))

def rose_at(i: Ta.Ix, +rs: +List<Ta.Page>, +o: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +ok: M.Yes(rises(rs, rs))) -> M.Yes(Nat.is_le(Ta.wait(rs, Ta.more_in(Ta.look(rs, i))), 12n+Ta.wait(rs, i))):
  match i:
    case Ta.Ix{+u, +v}:
      rose_book(rs, u, v, rs, o, ok)

def and_true(a: Bool, h: M.Yes(a)) -> M.Yes(a && True{}):
  match a:
    case True{}:
      {==}
    case False{}:
      h

# The belt gets an item.
def k_rise(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +o: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(rises(rs, rs)), +b: Li.Pos, +low: U32, +w: Nat, k: Ta.K(rs, b, low, w), +h: M.Yes(Li.takes(b, low))) -> Ta.K(rs, Li.push(b), low, 12n+w):
  (+i, p) = k
  (+a, +e) = p
  +u = {Ta.use(Li.takes(b, low) && Ta.comes(b, True{}), Ta.at(rs, Ta.more_in(Ta.look(rs, i)), Li.push(b), low) && Nat.is_le(Ta.wait(rs, Ta.more_in(Ta.look(rs, i))), most), Ta.fact2(rs, speed, most, True{}, b, low, Ta.wait(rs, i), Ta.go_in(Ta.look(rs, i)), Ta.held_in(Ta.look(rs, i)), Ta.more_in(Ta.look(rs, i)), Ta.fine_at(rs, speed, most, True{}, ok, i, b, low, a)), and_true(Li.takes(b, low), h)) : M.Yes(Ta.at(rs, Ta.more_in(Ta.look(rs, i)), Li.push(b), low) && Nat.is_le(Ta.wait(rs, Ta.more_in(Ta.look(rs, i))), most))}
  (Ta.more_in(Ta.look(rs, i)), (M.left(Ta.at(rs, Ta.more_in(Ta.look(rs, i)), Li.push(b), low), Nat.is_le(Ta.wait(rs, Ta.more_in(Ta.look(rs, i))), most), u),
    A.le_trans(Ta.wait(rs, Ta.more_in(Ta.look(rs, i))), 12n+Ta.wait(rs, i), 12n+w, rose_at(i, rs, o, up), e)))

# ---- The belt ----

def due(+m: Nat, +e: Nat, +uo: Nat) -> Nat:
  Nat.sub(Nat.add(Nat.mul(m, 5n), Nat.add(e, uo)), 1n)

def Way(+b: Li.Pos, +low: U32, +rs: +List<Ta.Page>, +m: Nat, +e: Nat, +uo: Nat) -> Data:
  Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(v, due(m, e, uo)))>

def Out(x: On.Bt, +rs: +List<Ta.Page>, +m: Nat, +e: Nat, +uo: Nat) -> Data:
  match x:
    case On.Bt{+b, +low, n}:
      M.Both(In.Dry(b, low, n), Way(b, low, rs, m, e, uo))

def later15.at(x: Nat, +v: Nat, +w: Nat, +h: T.Le(v, Nat.sub(x, 1n)), +g: T.Le(w, 12n+v)) -> T.Le(w, Nat.sub(15n+x, 1n)):
  match x:
    case 0n:
      T.lin(T.Claim{T.V{0n}, T.K{14n}}, [T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}], [w, v], (g, (h, Unit{})), {==})
    case 1n++y:
      +k = {(%Ta.sub_none(y) : T.Le(v, _); h) : T.Le(v, y)}
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{15n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{2n}}}, T.Claim{T.V{2n}, T.V{1n}}], [w, y, v], (g, (k, Unit{})), {==})

def way_put(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +o: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(rises(rs, rs)), +b: Li.Pos, +low: U32, +m: Nat, +e: Nat, +uo: Nat, w: Way(b, low, rs, m, e, uo), +h: M.Yes(Li.takes(b, low))) -> Way(Li.push(b), low, rs, 3n+m, e, uo):
  (+v, kg) = w
  (k, +g) = kg
  (12n+v, (k_rise(rs, speed, most, ok, o, up, b, low, v, k, h), later15.at(Nat.add(Nat.mul(m, 5n), Nat.add(e, uo)), v, 12n+v, g, A.le_refl(12n+v))))

def push_dry(b: Li.Pos, +low: U32) -> In.Dry(Li.push(b), low, 0n):
  match b:
    case Li.P0{}:
      {==}
    case Li.P1{p}:
      {==}
    case Li.P2{p, q}:
      {==}
    case Li.P3{p, q, r}:
      {==}

# A smelter puts an item on the belt.
def out_put(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +o: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(rises(rs, rs)), +b: Li.Pos, +low: U32, +n: Nat, +m: Nat, +e: Nat, +uo: Nat, w: Out(On.Bt{b, low, n}, rs, m, e, uo), +h: M.Yes(Li.takes(b, low))) -> Out(On.Bt{Li.push(b), low, 0n}, rs, 3n+m, e, uo):
  (d, g) = w
  (push_dry(b, low), way_put(rs, speed, most, ok, o, up, b, low, m, e, uo, g, h))

def and_no(a: Bool, h: M.No(a)) -> M.No(a && True{}):
  match a:
    case True{}:
      h
    case False{}:
      {==}

def none_due(m: Nat, +v: Nat, +g: T.Le(v, due(m, 0n, 1n)), +h: T.Le(1n, v)) -> T.Le(1n, m):
  match m:
    case 0n:
      A.le_trans(1n, v, 0n, h, g)
    case 1n++j:
      A.zero_le(j)

def none_due0(m: Nat, +v: Nat, +g: T.Le(v, due(m, 0n, 0n)), +h: T.Le(1n, v)) -> T.Le(1n, m):
  match m:
    case 0n:
      A.le_trans(1n, v, 0n, h, g)
    case 1n++j:
      A.zero_le(j)

# The belt is shut in a tick with offers from the stores: then more than that is still to come.
def shut_more(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +b: Li.Pos, +low: U32, +m: Nat, uo: Nat, w: Way(b, low, rs, m, 0n, uo), +h: M.No(Li.takes(b, low)), +hu: T.Le(uo, 1n)) -> T.Le(1n, m):
  match uo:
    case 0n:
      (+v, kg) = w
      (k, +g) = kg
      none_due0(m, v, g, Ta.k_shut(rs, speed, most, True{}, ok, b, low, v, k, and_no(Li.takes(b, low), h)))
    case 1n+0n:
      (+v, kg) = w
      (k, +g) = kg
      none_due(m, v, g, Ta.k_shut(rs, speed, most, True{}, ok, b, low, v, k, and_no(Li.takes(b, low), h)))
    case 2n+j:
      Empty.absurd(T.Le(1n, m), M.clash(hu))

# The belt is visited: one visit less.
def due_less(+m: Nat, +e: Nat) -> T.Le(Nat.sub(due(m, e, 1n), 1n), due(m, e, 0n)):
  +x = {A.le_of_eq(Nat.add(Nat.mul(m, 5n), Nat.add(e, 1n)), 1n+Nat.add(Nat.mul(m, 5n), Nat.add(e, 0n)), A.le_antisym(Nat.add(Nat.mul(m, 5n), Nat.add(e, 1n)), 1n+Nat.add(Nat.mul(m, 5n), Nat.add(e, 0n)),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{1n}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}}}, [], [Nat.mul(m, 5n), e], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{1n}}}}, [], [Nat.mul(m, 5n), e], Unit{}, {==}))) : T.Le(Nat.add(Nat.mul(m, 5n), Nat.add(e, 1n)), 1n+Nat.add(Nat.mul(m, 5n), Nat.add(e, 0n)))}
  +y = {Ta.pred_le(Nat.add(Nat.mul(m, 5n), Nat.add(e, 1n)), 1n+Nat.add(Nat.mul(m, 5n), Nat.add(e, 0n)), x) : T.Le(due(m, e, 1n), Nat.sub(Nat.add(Nat.mul(m, 5n), Nat.add(e, 0n)), 0n))}
  Ta.pred_le(due(m, e, 1n), Nat.add(Nat.mul(m, 5n), Nat.add(e, 0n)), (%Ta.sub_none(Nat.add(Nat.mul(m, 5n), Nat.add(e, 0n))) : T.Le(due(m, e, 1n), _); y))

def out_slid(v: Li.Slid, +rs: +List<Ta.Page>, +m: Nat, +e: Nat, +w: Nat, +k: Ta.Slid_k(v, rs, Nat.sub(w, 1n)), +c: In.Clear(v), +g: T.Le(w, due(m, e, 1n))) -> Out(Se.bt(v), rs, m, e, 0n):
  match v:
    case Li.Slid{+b, +low, +h}:
      (In.dry(b, low, h, c), (Nat.sub(w, 1n), (k, A.le_trans(Nat.sub(w, 1n), Nat.sub(due(m, e, 1n), 1n), due(m, e, 0n), Ta.pred_le(w, due(m, e, 1n), g), due_less(m, e)))))

def way_empty(+rs: +List<Ta.Page>, +m: Nat, +e: Nat, +uo: Nat, +i: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +o: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}) -> Way(Li.P0{}, M.one(), rs, m, e, uo):
  (0n, ((Ta.Ix{0n, 0n}, (i, A.le_of_eq(Ta.wait(rs, Ta.Ix{0n, 0n}), 0n, o))), A.zero_le(due(m, e, uo))))

# ---- What waits in the stores ----

def Pend(+m: Nat, +e: Nat, +k0: Nat, +k1: Nat, +r0: Nat, +r1: Nat, +u0: Nat, +u1: Nat) -> Data:
  T.Le(Nat.add(Nat.mul(225n, Nat.add(k0, k1)), Nat.add(Nat.mul(75n, m), Nat.add(Nat.mul(15n, e), Nat.mul(3n, Nat.add(u0, u1))))), Nat.add(86n, Nat.mul(3n, Nat.add(r0, r1))))

# If the belt is open for sure now, every smelter that had its turn has nothing left.
def Calm(m: Nat, e: Nat, u: Nat, k: Nat) -> Data:
  match m e u k:
    case 0n 0n 0n 1n+j:
      Empty
    case _ _ _ _:
      Unit

def calm_none(m: Nat, e: Nat, u: Nat) -> Calm(m, e, u, 0n):
  match m e u:
    case 0n 0n 0n:
      Unit{}
    case 0n 0n 1n+a:
      Unit{}
    case 0n 1n+b a:
      Unit{}
    case 1n+c b a:
      Unit{}

def calm_more(m: Nat, +e: Nat, +u: Nat, +k: Nat, +h: T.Le(1n, m)) -> Calm(m, e, u, k):
  match m:
    case 0n:
      Empty.absurd(Calm(0n, e, u, k), M.clash(h))
    case 1n+c:
      Unit{}

def calm_early(+m: Nat, e: Nat, +u: Nat, +k: Nat, +h: M.No(Nat.is_eq(e, 0n))) -> Calm(m, e, u, k):
  match m e:
    case m 0n:
      Empty.absurd(Calm(m, 0n, u, k), M.clash(Equal.sym(Bool, True{}, False{}, h)))
    case 0n 1n+c:
      Unit{}
    case 1n+j 1n+c:
      Unit{}

# At most two wait.
def few_wait(+m: Nat, +e: Nat, +k0: Nat, +k1: Nat, +r0: Nat, +r1: Nat, +u0: Nat, +u1: Nat, +h: Pend(m, e, k0, k1, r0, r1, u0, u1), +g0: T.Le(r0, 74n), +g1: T.Le(r1, 74n), +n: Nat, +hn: T.Le(3n, Nat.add(k0, k1))) -> Empty:
  +m3 = {A.mul_le_mul_l(225n, 3n, Nat.add(k0, k1), hn) : T.Le(675n, Nat.mul(225n, Nat.add(k0, k1)))}
  M.clash(T.lin(T.Claim{T.K{145n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Times{75n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.Times{3n, T.V{3n}}}, T.Times{3n, T.V{4n}}}, T.K{530n}}, T.Claim{T.K{675n}, T.V{0n}}], [Nat.mul(225n, Nat.add(k0, k1)), m, e, u0, u1], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Times{75n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.Times{3n, T.V{3n}}}, T.Times{3n, T.V{4n}}}, T.K{530n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Times{75n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.Times{3n, T.V{3n}}}, T.Times{3n, T.V{4n}}}, T.Plus{T.Times{2n, T.V{5n}}, T.K{382n}}}, T.Claim{T.V{5n}, T.K{74n}}, T.Claim{T.V{5n}, T.K{74n}}], [Nat.mul(225n, Nat.add(k0, k1)), m, e, u0, u1, r1], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Times{75n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.Times{3n, T.V{3n}}}, T.Times{3n, T.V{4n}}}, T.Plus{T.Times{2n, T.V{5n}}, T.K{382n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Times{75n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.Times{3n, T.V{3n}}}, T.Times{3n, T.V{4n}}}, T.Plus{T.Plus{T.V{6n}, T.Times{3n, T.V{5n}}}, T.K{234n}}}, T.Claim{T.V{6n}, T.K{74n}}, T.Claim{T.V{5n}, T.K{74n}}], [Nat.mul(225n, Nat.add(k0, k1)), m, e, u0, u1, r1, r0], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Times{75n, T.V{1n}}}, T.Times{15n, T.V{2n}}}, T.Times{3n, T.V{3n}}}, T.Times{3n, T.V{4n}}}, T.Plus{T.Plus{T.V{5n}, T.Times{3n, T.V{6n}}}, T.K{234n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{75n, T.V{1n}}, T.Plus{T.Times{15n, T.V{2n}}, T.Times{3n, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.K{86n}, T.Times{3n, T.Plus{T.V{5n}, T.V{6n}}}}}, T.Claim{T.V{5n}, T.K{74n}}, T.Claim{T.V{5n}, T.K{74n}}], [Nat.mul(225n, Nat.add(k0, k1)), m, e, u0, u1, r0, r1], (h, (g0, (g0, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(225n, Nat.add(k0, k1)), Nat.mul(75n, m)), Nat.mul(15n, e)), Nat.mul(3n, u0)), Nat.mul(3n, u1)), Nat.add(Nat.add(r0, Nat.mul(3n, r1)), 234n))}, (g0, (g1, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(225n, Nat.add(k0, k1)), Nat.mul(75n, m)), Nat.mul(15n, e)), Nat.mul(3n, u0)), Nat.mul(3n, u1)), Nat.add(Nat.mul(2n, r1), 382n))}, (g1, (g1, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(225n, Nat.add(k0, k1)), Nat.mul(75n, m)), Nat.mul(15n, e)), Nat.mul(3n, u0)), Nat.mul(3n, u1)), 530n)}, (m3, Unit{})), {==}))
