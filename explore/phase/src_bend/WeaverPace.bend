import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PyraLine.bend as Li
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./Timing.bend as T
import ./WeaverOne.bend as On
import ./WeaverSteps.bend as Se

# How fast a weaver's sand grows. A titanium conveyor hands on an item in every fifth
# visit, at times one visit sooner. So when a craft has just begun, the weaver's sand
# is low, and it can't be full again before the craft is nearly done, unless the work
# asked is far from behind. For a print in which two weavers share a sand belt
# (WeaverPair.bend). Written by explore/phase/fill.py from explore/phase/src_bend.

# ---- The belt's lead ----

def ones_most(b: Bool) -> T.Le(M.ones(b), 1n):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

# How far the front item is on: 0 is far from the end, 4 leaves at the next visit.
def near_end(+p: U32) -> Nat:
  Nat.add(M.ones(U32.is_le(365125920, p)), Nat.add(M.ones(U32.is_le(408129280, p)), Nat.add(M.ones(U32.is_le(451132640, p)), M.ones(U32.is_le(494136000, p)))))

# One more if the front item waited at the end, and the next one is close behind it.
def lead(b: Li.Pos) -> Nat:
  match b:
    case Li.P0{}:
      0n
    case Li.P1{+p}:
      near_end(p)
    case Li.P2{+p, +q}:
      Nat.add(near_end(p), M.ones(U32.is_le(M.one(), p) && U32.is_le(322122560, q)))
    case Li.P3{+p, +q, r}:
      Nat.add(near_end(p), M.ones(U32.is_le(M.one(), p) && U32.is_le(322122560, q)))

def end_most(+p: U32) -> T.Le(near_end(p), 4n):
  +a = {ones_most(U32.is_le(365125920, p)) : T.Le(M.ones(U32.is_le(365125920, p)), 1n)}
  +b = {ones_most(U32.is_le(408129280, p)) : T.Le(M.ones(U32.is_le(408129280, p)), 1n)}
  +c = {ones_most(U32.is_le(451132640, p)) : T.Le(M.ones(U32.is_le(451132640, p)), 1n)}
  +d = {ones_most(U32.is_le(494136000, p)) : T.Le(M.ones(U32.is_le(494136000, p)), 1n)}
  @lin{{ x + (y + (z + w)) <= 4 ||| x <= 1 :: a ||| y <= 1 :: b ||| z <= 1 :: c ||| w <= 1 :: d ||| x := M.ones(U32.is_le(365125920, p)) ||| y := M.ones(U32.is_le(408129280, p)) ||| z := M.ones(U32.is_le(451132640, p)) ||| w := M.ones(U32.is_le(494136000, p)) }}

def two_most(+p: U32, +c: Bool) -> T.Le(Nat.add(near_end(p), M.ones(c)), 5n):
  +a = {end_most(p) : T.Le(near_end(p), 4n)}
  +b = {ones_most(c) : T.Le(M.ones(c), 1n)}
  @lin{{ x + y <= 5 ||| x <= 4 :: a ||| y <= 1 :: b ||| x := near_end(p) ||| y := M.ones(c) }}

def lead_most(b: Li.Pos) -> T.Le(lead(b), 5n):
  match b:
    case Li.P0{}:
      {==}
    case Li.P1{+p}:
      +a = {end_most(p) : T.Le(near_end(p), 4n)}
      @lin{{ x <= 5 ||| x <= 4 :: a ||| x := near_end(p) }}
    case Li.P2{+p, +q}:
      two_most(p, U32.is_le(M.one(), p) && U32.is_le(322122560, q))
    case Li.P3{+p, +q, r}:
      two_most(p, U32.is_le(M.one(), p) && U32.is_le(322122560, q))

def lead_of(x: On.Bt) -> Nat:
  match x:
    case On.Bt{b, low, nap}:
      lead(b)

def lead_of_most(x: On.Bt) -> T.Le(lead_of(x), 5n):
  match x:
    case On.Bt{b, low, nap}:
      lead_most(b)

def slid(v: Li.Slid) -> Nat:
  lead_of(Se.bt(v))

# ---- The check over the list of belt states ----

# A visit that hands on nothing raises the lead by at most 1, one that hands on an
# item lowers it by at least 4, and a new item doesn't raise it.
def pace(+b: Li.Pos, +low: U32, +sp: U32) -> Bool:
  Nat.is_le(slid(Li.stay(b, sp)), 1n+lead(b)) && (Ta.imp(Li.at_end(b, sp), Nat.is_le(4n+slid(Li.pass(b, sp)), lead(b))) && Ta.imp(Li.takes(b, low), Nat.is_le(lead(Li.push(b)), lead(b))))

def row_pace(r: Ta.Row, +sp: U32) -> Bool:
  match r:
    case Ta.Row{+b, +low, n, x, y, z}:
      pace(b, low, sp)

def rows_pace(xs: +List<Ta.Row>, +sp: U32) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{r, rest}:
      row_pace(r, sp) && rows_pace(rest, sp)

def page_pace(p: Ta.Page, +sp: U32) -> Bool:
  match p:
    case Ta.Page{rows}:
      rows_pace(rows, sp)

def pages_pace(ps: +List<Ta.Page>, +sp: U32) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, rest}:
      page_pace(p, sp) && pages_pace(rest, sp)

def pace_in(r: Maybe<&2, Ta.Row>, +sp: U32) -> Bool:
  match r:
    case None{}:
      True{}
    case Some{x}:
      row_pace(x, sp)

def get_pace(xs: +List<Ta.Row>, i: Nat, +sp: U32, +ok: M.Yes(rows_pace(xs, sp))) -> M.Yes(pace_in(List.get(&2, Ta.Row, xs, i), sp)):
  match xs i:
    case Nil{} i:
      {==}
    case Con{+r, +t} 0n:
      M.left(row_pace(r, sp), rows_pace(t, sp), ok)
    case Con{+r, +t} 1n+j:
      get_pace(t, j, sp, M.right(row_pace(r, sp), rows_pace(t, sp), ok))

def page_get(p: Ta.Page, +j: Nat, +sp: U32, +ok: M.Yes(page_pace(p, sp))) -> M.Yes(pace_in(Ta.row_on(Some{p}, j), sp)):
  match p:
    case Ta.Page{+rows}:
      get_pace(rows, j, sp, ok)

def book_pace(ps: +List<Ta.Page>, u: Nat, +v: Nat, +sp: U32, +ok: M.Yes(pages_pace(ps, sp))) -> M.Yes(pace_in(Ta.row_on(List.get(&2, Ta.Page, ps, u), v), sp)):
  match ps u:
    case Nil{} u:
      {==}
    case Con{+p, +t} 0n:
      page_get(p, v, sp, M.left(page_pace(p, sp), pages_pace(t, sp), ok))
    case Con{+p, +t} 1n+w:
      book_pace(t, w, v, sp, M.right(page_pace(p, sp), pages_pace(t, sp), ok))

def look_pace(i: Ta.Ix, +rs: +List<Ta.Page>, +sp: U32, +ok: M.Yes(pages_pace(rs, sp))) -> M.Yes(pace_in(Ta.look(rs, i), sp)):
  match i:
    case Ta.Ix{+u, +v}:
      book_pace(rs, u, v, sp, ok)

def row_of(r: Maybe<&2, Ta.Row>, +b: Li.Pos, +low: U32, +sp: U32, +f: M.Yes(pace_in(r, sp)), +h: M.Yes(Ta.is_row(r, b, low))) -> M.Yes(pace(b, low, sp)):
  match r:
    case None{}:
      Empty.absurd(M.Yes(pace(b, low, sp)), M.clash(h))
    case Some{Ta.Row{+pos, +l, +n, +x, +y, +z}}:
      %Ta.same_eq(pos, b, M.right(U32.is_eq(l, low), Ta.same(pos, b), h)) : M.Yes(pace(_, low, sp))
      %M.u32_sound(l, low, M.left(U32.is_eq(l, low), Ta.same(pos, b), h)) : M.Yes(pace(pos, _, sp))
      f

def pace_of(+rs: +List<Ta.Page>, +sp: U32, +ok: M.Yes(pages_pace(rs, sp)), +b: Li.Pos, +low: U32, +w: Nat, k: Ta.K(rs, b, low, w)) -> M.Yes(pace(b, low, sp)):
  (+i, p) = k
  (+a, e) = p
  row_of(Ta.look(rs, i), b, low, sp, look_pace(i, rs, sp, ok), a)

@def A1 = Nat.is_le(slid(Li.stay(b, sp)), 1n+lead(b))
@def A2 = Ta.imp(Li.at_end(b, sp), Nat.is_le(4n+slid(Li.pass(b, sp)), lead(b)))
@def A3 = Ta.imp(Li.takes(b, low), Nat.is_le(lead(Li.push(b)), lead(b)))
def lead_stay(+b: Li.Pos, +low: U32, +sp: U32, +h: M.Yes(pace(b, low, sp))) -> T.Le(slid(Li.stay(b, sp)), 1n+lead(b)):
  M.left(@A1, @A2 && @A3, h)

def lead_pass(+b: Li.Pos, +low: U32, +sp: U32, +h: M.Yes(pace(b, low, sp)), +e: M.Yes(Li.at_end(b, sp))) -> T.Le(4n+slid(Li.pass(b, sp)), lead(b)):
  Ta.use(Li.at_end(b, sp), Nat.is_le(4n+slid(Li.pass(b, sp)), lead(b)), M.left(@A2, @A3, M.right(@A1, @A2 && @A3, h)), e)

def lead_push(+b: Li.Pos, +low: U32, +sp: U32, +h: M.Yes(pace(b, low, sp)), +e: M.Yes(Li.takes(b, low))) -> T.Le(lead(Li.push(b)), lead(b)):
  Ta.use(Li.takes(b, low), Nat.is_le(lead(Li.push(b)), lead(b)), M.right(@A2, @A3, M.right(@A1, @A2 && @A3, h)), e)

# What it says for the weaver that doesn't get the item.
def lead_gone(+f: Nat, +f2: Nat, +h: T.Le(4n+f2, f)) -> T.Le(f2, 1n+f):
  @lin{{ f2 <= 1 + f ||| 4 + f2 <= f :: h }}

# ---- A weaver's sand and its craft ----

# a: its sand, r: steps left of the craft, f: the belt's lead, ul, ua: visits of the
# belt and of the weaver still to come in this tick. Either sand and craft are far from
# both being high, or the work asked and not done (lag) is small. tq: what lag is at
# most when a weaver waits for thorium.
def Fresh_in(c: Bool, +D: Nat, +tq: Nat, +lag: Nat, +a: Nat, +r: Nat, +f: Nat, +ul: Nat, +ua: Nat) -> Data:
  match c:
    case True{}:
      T.Le(Nat.add(Nat.mul(5n, a), Nat.add(r, Nat.add(f, ul))), Nat.add(225n, ua))
    case False{}:
      T.Le(Nat.add(lag, Nat.mul(r, D)), Nat.add(tq, Nat.mul(Nat.add(119n, Nat.mul(2n, ua)), D)))

def Fresh(+D: Nat, +tq: Nat, +lag: Nat, +a: Nat, +r: Nat, +f: Nat, +ul: Nat, +ua: Nat) -> Data:
  Sigma<&2, &2, Bool, c => Fresh_in(c, D, tq, lag, a, r, f, ul, ua)>

def fresh_less.at(c: Bool, +D: Nat, +tq: Nat, +lag: Nat, +l2: Nat, +a: Nat, +r: Nat, +f: Nat, +ul: Nat, +ua: Nat, +h: T.Le(l2, lag), +x: Fresh_in(c, D, tq, lag, a, r, f, ul, ua)) -> Fresh(D, tq, l2, a, r, f, ul, ua):
  match c:
    case True{}:
      (True{}, x)
    case False{}:
      (False{}, @lin{{ l2 + R <= tq + X ||| lag + R <= tq + X :: x ||| l2 <= lag :: h ||| R := Nat.mul(r, D) ||| X := Nat.mul(Nat.add(119n, Nat.mul(2n, ua)), D) }})

def fresh_lead.at(c: Bool, +D: Nat, +tq: Nat, +lag: Nat, +a: Nat, +r: Nat, +f: Nat, +f2: Nat, +ul: Nat, +ua: Nat, +h: T.Le(f2, f), +x: Fresh_in(c, D, tq, lag, a, r, f, ul, ua)) -> Fresh(D, tq, lag, a, r, f2, ul, ua):
  match c:
    case True{}:
      (True{}, @lin{{ 5*a + (r + (f2 + ul)) <= 225 + ua ||| 5*a + (r + (f + ul)) <= 225 + ua :: x ||| f2 <= f :: h }})
    case False{}:
      (False{}, x)

# The belt gets new items.
def fresh_lead(+D: Nat, +tq: Nat, +lag: Nat, +a: Nat, +r: Nat, +f: Nat, +f2: Nat, +ul: Nat, +ua: Nat, +h: T.Le(f2, f), x: Fresh(D, tq, lag, a, r, f, ul, ua)) -> Fresh(D, tq, lag, a, r, f2, ul, ua):
  (+c, y) = x
  fresh_lead.at(c, D, tq, lag, a, r, f, f2, ul, ua, h, y)

# The other weaver works.
def fresh_less(+D: Nat, +tq: Nat, +lag: Nat, +l2: Nat, +a: Nat, +r: Nat, +f: Nat, +ul: Nat, +ua: Nat, +h: T.Le(l2, lag), x: Fresh(D, tq, lag, a, r, f, ul, ua)) -> Fresh(D, tq, l2, a, r, f, ul, ua):
  (+c, y) = x
  fresh_less.at(c, D, tq, lag, l2, a, r, f, ul, ua, h, y)

def fresh_work.at(c: Bool, +D: Nat, +tq: Nat, +lag: Nat, +a: Nat, r: Nat, +f: Nat, +ul: Nat, +ha: T.Le(a, 30n), +hr: T.Le(r, 119n), +hf: T.Le(f, 5n), +hu: T.Le(ul, 1n), +x: Fresh_in(c, D, tq, lag, a, r, f, ul, 1n)) -> Fresh(D, tq, Nat.sub(lag, D), a, A.pred(r), f, ul, 0n):
  match c r:
    case True{} 0n:
      (True{}, @lin{{ 5*a + (0 + (f + ul)) <= 225 + 0 ||| a <= 30 :: ha ||| f <= 5 :: hf ||| ul <= 1 :: hu }})
    case False{} 0n:
      (True{}, @lin{{ 5*a + (0 + (f + ul)) <= 225 + 0 ||| a <= 30 :: ha ||| f <= 5 :: hf ||| ul <= 1 :: hu }})
    case True{} 1n++k:
      (True{}, @lin{{ 5*a + (k + (f + ul)) <= 225 + 0 ||| 5*a + ((1 + k) + (f + ul)) <= 225 + 1 :: x }})
    case False{} 1n++k:
      +m = {A.mul_le_mul_r(1n+k, 119n, D, hr) : T.Le(Nat.add(D, Nat.mul(k, D)), Nat.mul(119n, D))}
      (False{}, Su.down2(lag, D, Nat.mul(k, D), Nat.add(tq, Nat.mul(119n, D)), @lin{{ lag + K <= D + (tq + 119*D) ||| lag + (D + K) <= tq + 121*D :: x ||| K := Nat.mul(k, D) }}, @lin{{ K <= tq + 119*D ||| D + K <= 119*D :: m ||| K := Nat.mul(k, D) }}))

# A step of work.
def fresh_work(+D: Nat, +tq: Nat, +lag: Nat, +a: Nat, +r: Nat, +f: Nat, +ul: Nat, +ha: T.Le(a, 30n), +hr: T.Le(r, 119n), +hf: T.Le(f, 5n), +hu: T.Le(ul, 1n), x: Fresh(D, tq, lag, a, r, f, ul, 1n)) -> Fresh(D, tq, Nat.sub(lag, D), a, A.pred(r), f, ul, 0n):
  (+c, y) = x
  fresh_work.at(c, D, tq, lag, a, r, f, ul, ha, hr, hf, hu, y)

# A craft begins with at most 20 sand left.
def fresh_new(+D: Nat, +tq: Nat, +lag: Nat, +a: Nat, +f: Nat, +ul: Nat, +ha: T.Le(a, 20n), +hf: T.Le(f, 5n), +hu: T.Le(ul, 1n)) -> Fresh(D, tq, lag, a, 119n, f, ul, 0n):
  (True{}, @lin{{ 5*a + (119 + (f + ul)) <= 225 + 0 ||| a <= 20 :: ha ||| f <= 5 :: hf ||| ul <= 1 :: hu }})

# It waits for sand.
def fresh_poor(+D: Nat, +tq: Nat, +lag: Nat, +a: Nat, +r: Nat, +f: Nat, +ul: Nat, +ha: T.Le(a, 9n), +hr: T.Le(r, 119n), +hf: T.Le(f, 5n), +hu: T.Le(ul, 1n)) -> Fresh(D, tq, lag, a, r, f, ul, 0n):
  (True{}, @lin{{ 5*a + (r + (f + ul)) <= 225 + 0 ||| a <= 9 :: ha ||| r <= 119 :: hr ||| f <= 5 :: hf ||| ul <= 1 :: hu }})

# It waits for thorium or power.
def fresh_calm(+D: Nat, +tq: Nat, +lag: Nat, +a: Nat, +r: Nat, +f: Nat, +ul: Nat, +hr: T.Le(r, 119n), +h: T.Le(lag, tq)) -> Fresh(D, tq, lag, a, r, f, ul, 0n):
  +m = {A.mul_le_mul_r(r, 119n, D, hr) : T.Le(Nat.mul(r, D), Nat.mul(119n, D))}
  (False{}, @lin{{ lag + R <= tq + 119*D ||| R <= 119*D :: m ||| lag <= tq :: h ||| R := Nat.mul(r, D) }})

def fresh_belt.at(c: Bool, +D: Nat, +tq: Nat, +lag: Nat, +a: Nat, +r: Nat, +f: Nat, +f2: Nat, +ua: Nat, +h: T.Le(f2, 1n+f), +x: Fresh_in(c, D, tq, lag, a, r, f, 1n, ua)) -> Fresh(D, tq, lag, a, r, f2, 0n, ua):
  match c:
    case True{}:
      (True{}, @lin{{ 5*a + (r + (f2 + 0)) <= 225 + ua ||| 5*a + (r + (f + 1)) <= 225 + ua :: x ||| f2 <= 1 + f :: h }})
    case False{}:
      (False{}, x)

# The belt's visit, and this weaver gets nothing.
def fresh_belt(+D: Nat, +tq: Nat, +lag: Nat, +a: Nat, +r: Nat, +f: Nat, +f2: Nat, +ua: Nat, +h: T.Le(f2, 1n+f), x: Fresh(D, tq, lag, a, r, f, 1n, ua)) -> Fresh(D, tq, lag, a, r, f2, 0n, ua):
  (+c, y) = x
  fresh_belt.at(c, D, tq, lag, a, r, f, f2, ua, h, y)

def fresh_take.at(c: Bool, +D: Nat, +tq: Nat, +lag: Nat, +a: Nat, +r: Nat, +f: Nat, +f2: Nat, +ua: Nat, +h: T.Le(4n+f2, f), +x: Fresh_in(c, D, tq, lag, a, r, f, 1n, ua)) -> Fresh(D, tq, lag, 1n+a, r, f2, 0n, ua):
  match c:
    case True{}:
      (True{}, @lin{{ 5*(1 + a) + (r + (f2 + 0)) <= 225 + ua ||| 5*a + (r + (f + 1)) <= 225 + ua :: x ||| 4 + f2 <= f :: h }})
    case False{}:
      (False{}, x)

# The belt's visit, and this weaver gets the item.
def fresh_take(+D: Nat, +tq: Nat, +lag: Nat, +a: Nat, +r: Nat, +f: Nat, +f2: Nat, +ua: Nat, +h: T.Le(4n+f2, f), x: Fresh(D, tq, lag, a, r, f, 1n, ua)) -> Fresh(D, tq, lag, 1n+a, r, f2, 0n, ua):
  (+c, y) = x
  fresh_take.at(c, D, tq, lag, a, r, f, f2, ua, h, y)

def fresh_tick.at(c: Bool, +D: Nat, +tq: Nat, +lag: Nat, +N: Nat, +a: Nat, +r: Nat, +f: Nat, +f2: Nat, +ul: Nat, +h: T.Le(f2, f), +hu: T.Le(ul, 1n), +hN: T.Le(N, Nat.mul(2n, D)), +x: Fresh_in(c, D, tq, lag, a, r, f, 0n, 0n)) -> Fresh(D, tq, Nat.add(lag, N), a, r, f2, ul, 1n):
  match c:
    case True{}:
      (True{}, @lin{{ 5*a + (r + (f2 + ul)) <= 225 + 1 ||| 5*a + (r + (f + 0)) <= 225 + 0 :: x ||| f2 <= f :: h ||| ul <= 1 :: hu }})
    case False{}:
      (False{}, @lin{{ (lag + N) + R <= tq + 121*D ||| lag + R <= tq + 119*D :: x ||| N <= 2*D :: hN ||| R := Nat.mul(r, D) }})

# A tick begins.
def fresh_tick(+D: Nat, +tq: Nat, +lag: Nat, +N: Nat, +a: Nat, +r: Nat, +f: Nat, +f2: Nat, +ul: Nat, +h: T.Le(f2, f), +hu: T.Le(ul, 1n), +hN: T.Le(N, Nat.mul(2n, D)), x: Fresh(D, tq, lag, a, r, f, 0n, 0n)) -> Fresh(D, tq, Nat.add(lag, N), a, r, f2, ul, 1n):
  (+c, y) = x
  fresh_tick.at(c, D, tq, lag, N, a, r, f, f2, ul, h, hu, hN, y)

# ---- One weaver waits for sand ----

# n: the sand of both, R: the steps left of both.
def in_steps(+n: Nat, +R: Nat, +q: Nat, +D: Nat, +hq: T.Le(q, Nat.mul(12n, D)), +h: T.Le(Nat.add(Nat.mul(12n, n), R), 663n)) -> T.Le(Nat.add(Nat.mul(n, q), Nat.mul(R, D)), Nat.mul(663n, D)):
  +a = {A.mul_le_mul_l(n, q, Nat.mul(12n, D), hq) : T.Le(Nat.mul(n, q), Nat.mul(n, Nat.mul(12n, D)))}
  +b = {A.le_of_eq(Nat.mul(n, Nat.mul(12n, D)), Nat.mul(Nat.mul(12n, n), D), Equal.trans(Nat, Nat.mul(n, Nat.mul(12n, D)), Nat.mul(Nat.mul(n, 12n), D), Nat.mul(Nat.mul(12n, n), D), Equal.sym(Nat, Nat.mul(Nat.mul(n, 12n), D), Nat.mul(n, Nat.mul(12n, D)), A.mul_assoc(n, 12n, D)), Equal.cong(Nat, Nat, z => Nat.mul(z, D), Nat.mul(n, 12n), Nat.mul(12n, n), A.mul_comm(n, 12n)))) : T.Le(Nat.mul(n, Nat.mul(12n, D)), Nat.mul(Nat.mul(12n, n), D))}
  +c = {(%A.add_mul(Nat.mul(12n, n), R, D) : T.Le(_, Nat.mul(663n, D)); A.mul_le_mul_r(Nat.add(Nat.mul(12n, n), R), 663n, D, h)) : T.Le(Nat.add(Nat.mul(Nat.mul(12n, n), D), Nat.mul(R, D)), Nat.mul(663n, D))}
  @lin{{ x + r <= 663*D ||| x <= y :: a ||| y <= z :: b ||| z + r <= 663*D :: c ||| x := Nat.mul(n, q) ||| y := Nat.mul(n, Nat.mul(12n, D)) ||| z := Nat.mul(Nat.mul(12n, n), D) ||| r := Nat.mul(R, D) }}

def poor.at(c: Bool, +D: Nat, +tq: Nat, +top: Nat, +q: Nat, +C: Nat, +lag: Nat, +a: Nat, +b: Nat, +r: Nat, +s: Nat, +f: Nat, +ul: Nat, +ub: Nat, +n: Nat, +R: Nat, +hn: T.Le(n, Nat.add(a, b)), +hR: T.Le(R, Nat.add(r, s)),
  +ha: T.Le(a, 9n), +hr: T.Le(r, 119n), +hb: T.Le(b, 30n), +hu: T.Le(ub, 1n), +hq: T.Le(q, Nat.mul(12n, D)), +f9: T.Le(Nat.add(Nat.mul(663n, D), Nat.add(Nat.mul(8n, q), C)), top), +ft: T.Le(Nat.add(tq, Nat.mul(121n, D)), top),
  +h: T.Le(lag, Nat.add(Nat.mul(n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(R, D), C)))), +x: Fresh_in(c, D, tq, lag, b, s, f, ul, ub)) -> T.Le(lag, top):
  match c:
    case True{}:
      +m = {in_steps(n, R, q, D, hq, @lin{{ 12*n + R <= 663 ||| n <= a + b :: hn ||| R <= r + s :: hR ||| a <= 9 :: ha ||| r <= 119 :: hr ||| b <= 30 :: hb ||| ub <= 1 :: hu ||| 5*b + (s + (f + ul)) <= 225 + ub :: x }}) : T.Le(Nat.add(Nat.mul(n, q), Nat.mul(R, D)), Nat.mul(663n, D))}
      @lin{{ lag <= top ||| lag <= x + (8*q + (y + C)) :: h ||| x + y <= 663*D :: m ||| 663*D + (8*q + C) <= top :: f9 ||| x := Nat.mul(n, q) ||| y := Nat.mul(R, D) }}
    case False{}:
      +m = {A.mul_le_mul_r(Nat.add(119n, Nat.mul(2n, ub)), 121n, D, @lin{{ 119 + 2*ub <= 121 ||| ub <= 1 :: hu }}) : T.Le(Nat.mul(Nat.add(119n, Nat.mul(2n, ub)), D), Nat.mul(121n, D))}
      @lin{{ lag <= top ||| lag + y <= tq + z :: x ||| z <= 121*D :: m ||| tq + 121*D <= top :: ft ||| y := Nat.mul(s, D) ||| z := Nat.mul(Nat.add(119n, Nat.mul(2n, ub)), D) }}

# a, r: the weaver that waits for sand. b, s: the other one.
def poor(+D: Nat, +tq: Nat, +top: Nat, +q: Nat, +C: Nat, +lag: Nat, +a: Nat, +b: Nat, +r: Nat, +s: Nat, +f: Nat, +ul: Nat, +ub: Nat, +n: Nat, +R: Nat, +hn: T.Le(n, Nat.add(a, b)), +hR: T.Le(R, Nat.add(r, s)),
  +ha: T.Le(a, 9n), +hr: T.Le(r, 119n), +hb: T.Le(b, 30n), +hu: T.Le(ub, 1n), +hq: T.Le(q, Nat.mul(12n, D)), +f9: T.Le(Nat.add(Nat.mul(663n, D), Nat.add(Nat.mul(8n, q), C)), top), +ft: T.Le(Nat.add(tq, Nat.mul(121n, D)), top),
  +h: T.Le(lag, Nat.add(Nat.mul(n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(R, D), C)))), x: Fresh(D, tq, lag, b, s, f, ul, ub)) -> T.Le(lag, top):
  (+c, y) = x
  poor.at(c, D, tq, top, q, C, lag, a, b, r, s, f, ul, ub, n, R, hn, hR, ha, hr, hb, hu, hq, f9, ft, h, y)
