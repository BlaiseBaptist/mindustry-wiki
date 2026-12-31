import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PyraCredit.bend as Cr
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# More about the lists of belt states: an item that goes onto a belt makes the wait
# for the next one longer by at most g visits (12 on a conveyor, 5 on a titanium
# conveyor). So a maker may use an item faster than a belt can bring two or three:
# each item only has to be worth g visits. And what a maker with room for 30 says.
# For any print. Written by explore/phase/fill.py from explore/phase/src_bend.

# ---- The check ----

def step_fine(r: Ta.Row, +rs: +List<Ta.Page>, +g: Nat) -> Bool:
  match r:
    case Ta.Row{b, low, n, x, y, z}:
      Ta.imp(Li.takes(b, low), Nat.is_le(Ta.wait(rs, z), Nat.add(n, g)))

def rows_step(xs: +List<Ta.Row>, +rs: +List<Ta.Page>, +g: Nat) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{r, rest}:
      step_fine(r, rs, g) && rows_step(rest, rs, g)

def page_step(p: Ta.Page, +rs: +List<Ta.Page>, +g: Nat) -> Bool:
  match p:
    case Ta.Page{rows}:
      rows_step(rows, rs, g)

def pages_step(ps: +List<Ta.Page>, +rs: +List<Ta.Page>, +g: Nat) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, rest}:
      page_step(p, rs, g) && pages_step(rest, rs, g)

# ---- What it says of one state ----

def step_in(r: Maybe<&2, Ta.Row>, +rs: +List<Ta.Page>, +g: Nat) -> Bool:
  match r:
    case None{}:
      True{}
    case Some{x}:
      step_fine(x, rs, g)

def get_step(xs: +List<Ta.Row>, i: Nat, +rs: +List<Ta.Page>, +g: Nat, +ok: M.Yes(rows_step(xs, rs, g))) -> M.Yes(step_in(List.get(&2, Ta.Row, xs, i), rs, g)):
  match xs i:
    case Nil{} i:
      {==}
    case Con{+r, +t} 0n:
      M.left(step_fine(r, rs, g), rows_step(t, rs, g), ok)
    case Con{+r, +t} 1n+j:
      get_step(t, j, rs, g, M.right(step_fine(r, rs, g), rows_step(t, rs, g), ok))

def page_get(p: Ta.Page, +j: Nat, +rs: +List<Ta.Page>, +g: Nat, +ok: M.Yes(page_step(p, rs, g))) -> M.Yes(step_in(Ta.row_on(Some{p}, j), rs, g)):
  match p:
    case Ta.Page{+rows}:
      get_step(rows, j, rs, g, ok)

def book_step(ps: +List<Ta.Page>, u: Nat, +v: Nat, +rs: +List<Ta.Page>, +g: Nat, +ok: M.Yes(pages_step(ps, rs, g))) -> M.Yes(step_in(Ta.row_on(List.get(&2, Ta.Page, ps, u), v), rs, g)):
  match ps u:
    case Nil{} u:
      {==}
    case Con{+p, +t} 0n:
      page_get(p, v, rs, g, M.left(page_step(p, rs, g), pages_step(t, rs, g), ok))
    case Con{+p, +t} 1n+w:
      book_step(t, w, v, rs, g, M.right(page_step(p, rs, g), pages_step(t, rs, g), ok))

def look_step(i: Ta.Ix, +rs: +List<Ta.Page>, +g: Nat, +ok: M.Yes(pages_step(rs, rs, g))) -> M.Yes(step_in(Ta.look(rs, i), rs, g)):
  match i:
    case Ta.Ix{+u, +v}:
      book_step(rs, u, v, rs, g, ok)

def row_step(r: Maybe<&2, Ta.Row>, +b: Li.Pos, +low: U32, +rs: +List<Ta.Page>, +g: Nat, +f: M.Yes(step_in(r, rs, g)), +h: M.Yes(Ta.is_row(r, b, low))) ->
    M.Yes(Ta.imp(Li.takes(b, low), Nat.is_le(Ta.wait(rs, Ta.more_in(r)), Nat.add(Ta.wait_in(r), g)))):
  match r:
    case None{}:
      Empty.absurd(M.Yes(Ta.imp(Li.takes(b, low), Nat.is_le(Ta.wait(rs, Ta.Ix{0n, 0n}), Nat.add(0n, g)))), M.clash(h))
    case Some{Ta.Row{+pos, +l, +n, +x, +y, +z}}:
      %Ta.same_eq(pos, b, M.right(U32.is_eq(l, low), Ta.same(pos, b), h)) : M.Yes(Ta.imp(Li.takes(_, low), Nat.is_le(Ta.wait(rs, z), Nat.add(n, g))))
      %M.u32_sound(l, low, M.left(U32.is_eq(l, low), Ta.same(pos, b), h)) : M.Yes(Ta.imp(Li.takes(pos, _), Nat.is_le(Ta.wait(rs, z), Nat.add(n, g))))
      f

# The belt is in one of the states of the list, and both v and most visits are
# enough until it takes another item.
def Kb(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +v: Nat, +most: Nat) -> Data:
  Sigma<&2, &2, Ta.Ix, i => M.Both(M.Yes(Ta.at(rs, i, b, low)), M.Both(T.Le(Ta.wait(rs, i), v), T.Le(Ta.wait(rs, i), most)))>

def kb_k(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +v: Nat, +most: Nat, k: Kb(rs, b, low, v, most)) -> Ta.K(rs, b, low, v):
  (+i, p) = k
  (a, e) = p
  (e1, e2) = e
  (i, (a, e1))

# The wait itself, with both bounds.
def Sharp(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +v: Nat, +most: Nat) -> Data:
  Sigma<&2, &2, Nat, w => M.Both(M.Both(Ta.K(rs, b, low, w), T.Le(w, v)), T.Le(w, most))>

def sharp(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +v: Nat, +most: Nat, k: Kb(rs, b, low, v, most)) -> Sharp(rs, b, low, v, most):
  (+i, p) = k
  (a, e) = p
  (e1, e2) = e
  (Ta.wait(rs, i), (((i, (a, A.le_refl(Ta.wait(rs, i)))), e1), e2))

def k_step(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +g: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +sk: M.Yes(pages_step(rs, rs, g)), +b: Li.Pos, +low: U32, +w: Nat, k: Ta.K(rs, b, low, w),
  +t: M.Yes(Li.takes(b, low)), +h: M.Yes(Li.takes(b, low) && Ta.comes(b, True{}))) -> Kb(rs, Li.push(b), low, Nat.add(w, g), most):
  (+i, p) = k
  (+a, +e) = p
  +u = {Ta.use(Li.takes(b, low) && Ta.comes(b, True{}), Ta.at(rs, Ta.more_in(Ta.look(rs, i)), Li.push(b), low) && Nat.is_le(Ta.wait(rs, Ta.more_in(Ta.look(rs, i))), most), Ta.fact2(rs, speed, most, True{}, b, low, Ta.wait(rs, i), Ta.go_in(Ta.look(rs, i)), Ta.held_in(Ta.look(rs, i)), Ta.more_in(Ta.look(rs, i)), Ta.fine_at(rs, speed, most, True{}, ok, i, b, low, a)), h) : M.Yes(Ta.at(rs, Ta.more_in(Ta.look(rs, i)), Li.push(b), low) && Nat.is_le(Ta.wait(rs, Ta.more_in(Ta.look(rs, i))), most))}
  +s = {Ta.use(Li.takes(b, low), Nat.is_le(Ta.wait(rs, Ta.more_in(Ta.look(rs, i))), Nat.add(Ta.wait(rs, i), g)), row_step(Ta.look(rs, i), b, low, rs, g, look_step(i, rs, g, sk), a), t) : T.Le(Ta.wait(rs, Ta.more_in(Ta.look(rs, i))), Nat.add(Ta.wait(rs, i), g))}
  (Ta.more_in(Ta.look(rs, i)), (M.left(Ta.at(rs, Ta.more_in(Ta.look(rs, i)), Li.push(b), low), Nat.is_le(Ta.wait(rs, Ta.more_in(Ta.look(rs, i))), most), u),
    (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.V{1n}}], [Ta.wait(rs, Ta.more_in(Ta.look(rs, i))), w, g, Ta.wait(rs, i)], (s, (e, Unit{})), {==}), M.right(Ta.at(rs, Ta.more_in(Ta.look(rs, i)), Li.push(b), low), Nat.is_le(Ta.wait(rs, Ta.more_in(Ta.look(rs, i))), most), u))))

# ---- The item's inequality ----


def spread(+w: Nat, +k: Nat, +g: Nat, +N: Nat, +q: Nat, +v: Nat, +hv: T.Le(v, Nat.add(w, Nat.mul(1n+k, g))), +hg: T.Le(Nat.mul(g, N), q)) -> T.Le(Nat.mul(v, N), Nat.add(Nat.mul(w, N), Nat.mul(1n+k, q))):
  +a = {A.mul_le_mul_r(v, Nat.add(w, Nat.mul(1n+k, g)), N, hv) : T.Le(Nat.mul(v, N), Nat.mul(Nat.add(w, Nat.mul(1n+k, g)), N))}
  +b = {A.le_of_eq(Nat.mul(Nat.add(w, Nat.mul(1n+k, g)), N), Nat.add(Nat.mul(w, N), Nat.mul(Nat.mul(1n+k, g), N)), A.add_mul(w, Nat.mul(1n+k, g), N)) : T.Le(Nat.mul(Nat.add(w, Nat.mul(1n+k, g)), N), Nat.add(Nat.mul(w, N), Nat.mul(Nat.mul(1n+k, g), N)))}
  +c = {A.le_of_eq(Nat.mul(Nat.mul(1n+k, g), N), Nat.mul(1n+k, Nat.mul(g, N)), A.mul_assoc(1n+k, g, N)) : T.Le(Nat.mul(Nat.mul(1n+k, g), N), Nat.mul(1n+k, Nat.mul(g, N)))}
  +d = {A.mul_le_mul_l(1n+k, Nat.mul(g, N), q, hg) : T.Le(Nat.mul(1n+k, Nat.mul(g, N)), Nat.mul(1n+k, q))}
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{2n}}], [Nat.mul(v, N), Nat.mul(w, N), Nat.mul(1n+k, q), Nat.mul(1n+k, Nat.mul(g, N))], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{2n}}], [Nat.mul(v, N), Nat.mul(w, N), Nat.mul(1n+k, Nat.mul(g, N)), Nat.mul(Nat.add(w, Nat.mul(1n+k, g)), N), Nat.mul(Nat.mul(1n+k, g), N)], (a, (b, (c, Unit{}))), {==}) : T.Le(Nat.mul(v, N), Nat.add(Nat.mul(w, N), Nat.mul(1n+k, Nat.mul(g, N))))}, (d, Unit{})), {==})

# k + 1 items went onto the belt. v: the visits until it takes another now.
def item_fed(+full: Bool, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +w: Nat, +i: Su.Item(N, q, C, E, R, a, n, lag, w, 0n), +e: T.Le(E, Nat.mul(5n, q)), +z: Nat, +k: Nat, +v: Nat, +g: Nat, +most: Nat, +sd: Cr.Side(full, z, q, E, N, Nat.mul(1n+k, q)), +hN: T.Le(N, q),
  +hv: T.Le(v, Nat.add(w, Nat.mul(1n+k, g))), +hm: T.Le(v, most), +hg: T.Le(Nat.mul(g, N), q), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q))) -> Su.Item(N, q, C, z, R, a, Nat.add(n, 1n+k), Nat.add(lag, N), v, 1n):
  (+i1, r) = i
  (+i2, +i3) = r
  +m = {(%A.add_mul(n, 1n+k, q) : T.Le(_, Nat.mul(Nat.add(n, 1n+k), q)); A.le_refl(Nat.mul(Nat.add(n, 1n+k), q))) : T.Le(Nat.add(Nat.mul(n, q), Nat.mul(1n+k, q)), Nat.mul(Nat.add(n, 1n+k), q))}
  +s = {spread(w, k, g, N, q, v, hv, hg) : T.Le(Nat.mul(v, N), Nat.add(Nat.mul(w, N), Nat.mul(1n+k, q)))}
  (Cr.item_fed.one(full, N, q, C, E, R, a, n, lag, z, k, i1, e, sd, hN, m),
    (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{5n, T.V{7n}}, T.Plus{T.V{1n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{8n}}, T.Plus{T.Plus{T.V{3n}, T.Plus{T.V{9n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{5n, T.V{7n}}, T.K{0n}}}}, T.Claim{T.V{2n}, T.Plus{T.V{8n}, T.V{10n}}}, T.Claim{T.Plus{T.V{9n}, T.V{10n}}, T.V{4n}}], [lag, N, Nat.mul(v, N), Nat.mul(a, q), Nat.mul(Nat.add(n, 1n+k), q), R, C, q, Nat.mul(w, N), Nat.mul(n, q), Nat.mul(1n+k, q)], (i2, (s, (m, Unit{}))), {==}),
     A.le_trans(Nat.mul(v, N), Nat.mul(most, N), Nat.mul(5n, q), A.mul_le_mul_r(v, most, N, hm), h5)))

# The maker holds 30 of the item, so it is far ahead.
def item_held(+N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +w: Nat, +u: Nat, +i: Su.Item(N, q, C, E, R, a, 1n+n, lag, w, 1n+u),
  +top: Nat, +most: Nat, +full: T.Le(30n, a), +t: T.Le(lag, Nat.add(top, N)), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)),
  +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(36n, q), C))) -> Su.Item(N, q, C, E, R, a, 1n+n, lag, most, u):
  (+i1, r) = i
  +ma = {A.mul_le_mul_r(30n, a, q, full) : T.Le(Nat.mul(30n, q), Nat.mul(a, q))}
  (i1, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{5n, T.V{3n}}, T.V{7n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{8n}, T.V{9n}}}, T.Claim{T.Times{30n, T.V{3n}}, T.V{2n}}, T.Claim{T.Plus{T.V{8n}, T.Plus{T.V{9n}, T.V{1n}}}, T.Plus{T.Times{36n, T.V{3n}}, T.V{6n}}}], [lag, Nat.mul(most, N), Nat.mul(a, q), q, Nat.mul(n, q), R, C, Nat.mul(u, N), top, N], (t, (ma, (h4, Unit{}))), {==}), h5))

def in_held(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +nap: Nat,
  i: In.In(rs, N, q, C, E, R, lag, a, 1n+u, b, low, nap), +n: M.Yes(Li.some(b)), +full: T.Le(30n, a), +top: Nat, +t: T.Le(lag, Nat.add(top, N)),
  +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(36n, q), C))) -> In.In_s(Li.stay(b, speed), rs, N, q, C, E, R, lag, a, u):
  (+w, r) = i
  (+k, r2) = r
  (+it, dr) = r2
  In.in_slid(Li.stay(b, speed), rs, N, q, C, E, R, lag, a, u, most, Li.count(b), Ta.k_held(rs, speed, most, True{}, ok, b, low, w, k, {==}), In.stay_left(b, speed), In.clear_stay(b, speed),
    (%Equal.sym(Nat, Li.count(b), 1n+A.pred(Li.count(b)), In.full_count(b, n)) : Su.Item(N, q, C, E, R, a, _, lag, most, u);
      item_held(N, q, C, E, R, a, A.pred(Li.count(b)), lag, w, u, (%In.full_count(b, n) : Su.Item(N, q, C, E, R, a, _, lag, w, 1n+u); it), top, most, full, t, h5, h4)))
