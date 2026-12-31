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
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.K{4n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{3n}}, T.Claim{T.V{3n}, T.K{1n}}], [M.ones(U32.is_le(365125920, p)), M.ones(U32.is_le(408129280, p)), M.ones(U32.is_le(451132640, p)), M.ones(U32.is_le(494136000, p))], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{3n}}, [T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.V{2n}, T.K{1n}}], [M.ones(U32.is_le(365125920, p)), M.ones(U32.is_le(408129280, p)), M.ones(U32.is_le(451132640, p))], (a, (b, (c, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(M.ones(U32.is_le(365125920, p)), M.ones(U32.is_le(408129280, p))), M.ones(U32.is_le(451132640, p))), 3n)}, (d, Unit{})), {==})

def two_most(+p: U32, +c: Bool) -> T.Le(Nat.add(near_end(p), M.ones(c)), 5n):
  +a = {end_most(p) : T.Le(near_end(p), 4n)}
  +b = {ones_most(c) : T.Le(M.ones(c), 1n)}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{5n}}, [T.Claim{T.V{0n}, T.K{4n}}, T.Claim{T.V{1n}, T.K{1n}}], [near_end(p), M.ones(c)], (a, (b, Unit{})), {==})

def lead_most(b: Li.Pos) -> T.Le(lead(b), 5n):
  match b:
    case Li.P0{}:
      {==}
    case Li.P1{+p}:
      +a = {end_most(p) : T.Le(near_end(p), 4n)}
      T.lin(T.Claim{T.V{0n}, T.K{5n}}, [T.Claim{T.V{0n}, T.K{4n}}], [near_end(p)], (a, Unit{}), {==})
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

def lead_stay(+b: Li.Pos, +low: U32, +sp: U32, +h: M.Yes(pace(b, low, sp))) -> T.Le(slid(Li.stay(b, sp)), 1n+lead(b)):
  M.left(Nat.is_le(slid(Li.stay(b, sp)), 1n+lead(b)), Ta.imp(Li.at_end(b, sp), Nat.is_le(4n+slid(Li.pass(b, sp)), lead(b))) && Ta.imp(Li.takes(b, low), Nat.is_le(lead(Li.push(b)), lead(b))), h)

def lead_pass(+b: Li.Pos, +low: U32, +sp: U32, +h: M.Yes(pace(b, low, sp)), +e: M.Yes(Li.at_end(b, sp))) -> T.Le(4n+slid(Li.pass(b, sp)), lead(b)):
  Ta.use(Li.at_end(b, sp), Nat.is_le(4n+slid(Li.pass(b, sp)), lead(b)), M.left(Ta.imp(Li.at_end(b, sp), Nat.is_le(4n+slid(Li.pass(b, sp)), lead(b))), Ta.imp(Li.takes(b, low), Nat.is_le(lead(Li.push(b)), lead(b))), M.right(Nat.is_le(slid(Li.stay(b, sp)), 1n+lead(b)), Ta.imp(Li.at_end(b, sp), Nat.is_le(4n+slid(Li.pass(b, sp)), lead(b))) && Ta.imp(Li.takes(b, low), Nat.is_le(lead(Li.push(b)), lead(b))), h)), e)

def lead_push(+b: Li.Pos, +low: U32, +sp: U32, +h: M.Yes(pace(b, low, sp)), +e: M.Yes(Li.takes(b, low))) -> T.Le(lead(Li.push(b)), lead(b)):
  Ta.use(Li.takes(b, low), Nat.is_le(lead(Li.push(b)), lead(b)), M.right(Ta.imp(Li.at_end(b, sp), Nat.is_le(4n+slid(Li.pass(b, sp)), lead(b))), Ta.imp(Li.takes(b, low), Nat.is_le(lead(Li.push(b)), lead(b))), M.right(Nat.is_le(slid(Li.stay(b, sp)), 1n+lead(b)), Ta.imp(Li.at_end(b, sp), Nat.is_le(4n+slid(Li.pass(b, sp)), lead(b))) && Ta.imp(Li.takes(b, low), Nat.is_le(lead(Li.push(b)), lead(b))), h)), e)

# What it says for the weaver that doesn't get the item.
def lead_gone(+f: Nat, +f2: Nat, +h: T.Le(4n+f2, f)) -> T.Le(f2, 1n+f):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, [T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.V{1n}}], [f2, f], (h, Unit{}), {==})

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
      (False{}, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{4n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{0n}, T.V{4n}}], [l2, Nat.mul(r, D), tq, Nat.mul(Nat.add(119n, Nat.mul(2n, ua)), D), lag], (x, (h, Unit{})), {==}))

def fresh_lead.at(c: Bool, +D: Nat, +tq: Nat, +lag: Nat, +a: Nat, +r: Nat, +f: Nat, +f2: Nat, +ul: Nat, +ua: Nat, +h: T.Le(f2, f), +x: Fresh_in(c, D, tq, lag, a, r, f, ul, ua)) -> Fresh(D, tq, lag, a, r, f2, ul, ua):
  match c:
    case True{}:
      (True{}, T.lin(T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.K{225n}, T.V{4n}}}, [T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{5n}, T.V{3n}}}}, T.Plus{T.K{225n}, T.V{4n}}}, T.Claim{T.V{2n}, T.V{5n}}], [a, r, f2, ul, ua, f], (x, (h, Unit{})), {==}))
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
      (True{}, T.lin(T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.Plus{T.K{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.K{225n}, T.K{0n}}}, [T.Claim{T.Times{5n, T.V{0n}}, T.K{150n}}, T.Claim{T.V{1n}, T.K{5n}}, T.Claim{T.V{2n}, T.K{1n}}], [a, f, ul], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.K{150n}}, [T.Claim{T.Times{3n, T.V{0n}}, T.K{90n}}, T.Claim{T.V{0n}, T.K{30n}}, T.Claim{T.V{0n}, T.K{30n}}], [a], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.K{90n}}, [T.Claim{T.V{0n}, T.K{30n}}, T.Claim{T.V{0n}, T.K{30n}}, T.Claim{T.V{0n}, T.K{30n}}], [a], (ha, (ha, (ha, Unit{}))), {==}) : T.Le(Nat.mul(3n, a), 90n)}, (ha, (ha, Unit{}))), {==}) : T.Le(Nat.mul(5n, a), 150n)}, (hf, (hu, Unit{}))), {==}))
    case False{} 0n:
      (True{}, T.lin(T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.Plus{T.K{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.K{225n}, T.K{0n}}}, [T.Claim{T.Times{5n, T.V{0n}}, T.K{150n}}, T.Claim{T.V{1n}, T.K{5n}}, T.Claim{T.V{2n}, T.K{1n}}], [a, f, ul], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.K{150n}}, [T.Claim{T.Times{3n, T.V{0n}}, T.K{90n}}, T.Claim{T.V{0n}, T.K{30n}}, T.Claim{T.V{0n}, T.K{30n}}], [a], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.K{90n}}, [T.Claim{T.V{0n}, T.K{30n}}, T.Claim{T.V{0n}, T.K{30n}}, T.Claim{T.V{0n}, T.K{30n}}], [a], (ha, (ha, (ha, Unit{}))), {==}) : T.Le(Nat.mul(3n, a), 90n)}, (ha, (ha, Unit{}))), {==}) : T.Le(Nat.mul(5n, a), 150n)}, (hf, (hu, Unit{}))), {==}))
    case True{} 1n++k:
      (True{}, T.lin(T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.K{225n}, T.K{0n}}}, [T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.K{225n}, T.K{1n}}}], [a, k, f, ul], (x, Unit{}), {==}))
    case False{} 1n++k:
      +m = {A.mul_le_mul_r(1n+k, 119n, D, hr) : T.Le(Nat.add(D, Nat.mul(k, D)), Nat.mul(119n, D))}
      (False{}, Su.down2(lag, D, Nat.mul(k, D), Nat.add(tq, Nat.mul(119n, D)), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Times{119n, T.V{2n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Plus{T.V{3n}, T.Times{121n, T.V{2n}}}}], [lag, Nat.mul(k, D), D, tq], (x, Unit{}), {==}), T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{119n, T.V{2n}}}}, [T.Claim{T.Plus{T.V{2n}, T.V{0n}}, T.Times{119n, T.V{2n}}}], [Nat.mul(k, D), tq, D], (m, Unit{}), {==})))

# A step of work.
def fresh_work(+D: Nat, +tq: Nat, +lag: Nat, +a: Nat, +r: Nat, +f: Nat, +ul: Nat, +ha: T.Le(a, 30n), +hr: T.Le(r, 119n), +hf: T.Le(f, 5n), +hu: T.Le(ul, 1n), x: Fresh(D, tq, lag, a, r, f, ul, 1n)) -> Fresh(D, tq, Nat.sub(lag, D), a, A.pred(r), f, ul, 0n):
  (+c, y) = x
  fresh_work.at(c, D, tq, lag, a, r, f, ul, ha, hr, hf, hu, y)

# A craft begins with at most 20 sand left.
def fresh_new(+D: Nat, +tq: Nat, +lag: Nat, +a: Nat, +f: Nat, +ul: Nat, +ha: T.Le(a, 20n), +hf: T.Le(f, 5n), +hu: T.Le(ul, 1n)) -> Fresh(D, tq, lag, a, 119n, f, ul, 0n):
  (True{}, T.lin(T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.Plus{T.K{119n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.K{225n}, T.K{0n}}}, [T.Claim{T.Times{5n, T.V{0n}}, T.K{100n}}, T.Claim{T.V{1n}, T.K{5n}}, T.Claim{T.V{2n}, T.K{1n}}], [a, f, ul], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.K{100n}}, [T.Claim{T.Times{3n, T.V{0n}}, T.K{60n}}, T.Claim{T.V{0n}, T.K{20n}}, T.Claim{T.V{0n}, T.K{20n}}], [a], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.K{60n}}, [T.Claim{T.V{0n}, T.K{20n}}, T.Claim{T.V{0n}, T.K{20n}}, T.Claim{T.V{0n}, T.K{20n}}], [a], (ha, (ha, (ha, Unit{}))), {==}) : T.Le(Nat.mul(3n, a), 60n)}, (ha, (ha, Unit{}))), {==}) : T.Le(Nat.mul(5n, a), 100n)}, (hf, (hu, Unit{}))), {==}))

# It waits for sand.
def fresh_poor(+D: Nat, +tq: Nat, +lag: Nat, +a: Nat, +r: Nat, +f: Nat, +ul: Nat, +ha: T.Le(a, 9n), +hr: T.Le(r, 119n), +hf: T.Le(f, 5n), +hu: T.Le(ul, 1n)) -> Fresh(D, tq, lag, a, r, f, ul, 0n):
  (True{}, T.lin(T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.K{225n}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.Times{5n, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.K{169n}}, T.Claim{T.V{3n}, T.K{1n}}], [a, r, f, ul], ({T.lin(T.Claim{T.Plus{T.Plus{T.Times{5n, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.K{169n}}, [T.Claim{T.Times{5n, T.V{0n}}, T.K{45n}}, T.Claim{T.V{1n}, T.K{119n}}, T.Claim{T.V{2n}, T.K{5n}}], [a, r, f], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.K{45n}}, [T.Claim{T.Times{3n, T.V{0n}}, T.K{27n}}, T.Claim{T.V{0n}, T.K{9n}}, T.Claim{T.V{0n}, T.K{9n}}], [a], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.K{27n}}, [T.Claim{T.V{0n}, T.K{9n}}, T.Claim{T.V{0n}, T.K{9n}}, T.Claim{T.V{0n}, T.K{9n}}], [a], (ha, (ha, (ha, Unit{}))), {==}) : T.Le(Nat.mul(3n, a), 27n)}, (ha, (ha, Unit{}))), {==}) : T.Le(Nat.mul(5n, a), 45n)}, (hr, (hf, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.mul(5n, a), r), f), 169n)}, (hu, Unit{})), {==}))

# It waits for thorium or power.
def fresh_calm(+D: Nat, +tq: Nat, +lag: Nat, +a: Nat, +r: Nat, +f: Nat, +ul: Nat, +hr: T.Le(r, 119n), +h: T.Le(lag, tq)) -> Fresh(D, tq, lag, a, r, f, ul, 0n):
  +m = {A.mul_le_mul_r(r, 119n, D, hr) : T.Le(Nat.mul(r, D), Nat.mul(119n, D))}
  (False{}, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{119n, T.V{3n}}}}, [T.Claim{T.V{1n}, T.Times{119n, T.V{3n}}}, T.Claim{T.V{0n}, T.V{2n}}], [lag, Nat.mul(r, D), tq, D], (m, (h, Unit{})), {==}))

def fresh_belt.at(c: Bool, +D: Nat, +tq: Nat, +lag: Nat, +a: Nat, +r: Nat, +f: Nat, +f2: Nat, +ua: Nat, +h: T.Le(f2, 1n+f), +x: Fresh_in(c, D, tq, lag, a, r, f, 1n, ua)) -> Fresh(D, tq, lag, a, r, f2, 0n, ua):
  match c:
    case True{}:
      (True{}, T.lin(T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}}, T.Plus{T.K{225n}, T.V{3n}}}, [T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{4n}, T.K{1n}}}}, T.Plus{T.K{225n}, T.V{3n}}}, T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{4n}}}], [a, r, f2, ua, f], (x, (h, Unit{})), {==}))
    case False{}:
      (False{}, x)

# The belt's visit, and this weaver gets nothing.
def fresh_belt(+D: Nat, +tq: Nat, +lag: Nat, +a: Nat, +r: Nat, +f: Nat, +f2: Nat, +ua: Nat, +h: T.Le(f2, 1n+f), x: Fresh(D, tq, lag, a, r, f, 1n, ua)) -> Fresh(D, tq, lag, a, r, f2, 0n, ua):
  (+c, y) = x
  fresh_belt.at(c, D, tq, lag, a, r, f, f2, ua, h, y)

def fresh_take.at(c: Bool, +D: Nat, +tq: Nat, +lag: Nat, +a: Nat, +r: Nat, +f: Nat, +f2: Nat, +ua: Nat, +h: T.Le(4n+f2, f), +x: Fresh_in(c, D, tq, lag, a, r, f, 1n, ua)) -> Fresh(D, tq, lag, 1n+a, r, f2, 0n, ua):
  match c:
    case True{}:
      (True{}, T.lin(T.Claim{T.Plus{T.Times{5n, T.Plus{T.K{1n}, T.V{0n}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}}, T.Plus{T.K{225n}, T.V{3n}}}, [T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{4n}, T.K{1n}}}}, T.Plus{T.K{225n}, T.V{3n}}}, T.Claim{T.Plus{T.K{4n}, T.V{2n}}, T.V{4n}}], [a, r, f2, ua, f], (x, (h, Unit{})), {==}))
    case False{}:
      (False{}, x)

# The belt's visit, and this weaver gets the item.
def fresh_take(+D: Nat, +tq: Nat, +lag: Nat, +a: Nat, +r: Nat, +f: Nat, +f2: Nat, +ua: Nat, +h: T.Le(4n+f2, f), x: Fresh(D, tq, lag, a, r, f, 1n, ua)) -> Fresh(D, tq, lag, 1n+a, r, f2, 0n, ua):
  (+c, y) = x
  fresh_take.at(c, D, tq, lag, a, r, f, f2, ua, h, y)

def fresh_tick.at(c: Bool, +D: Nat, +tq: Nat, +lag: Nat, +N: Nat, +a: Nat, +r: Nat, +f: Nat, +f2: Nat, +ul: Nat, +h: T.Le(f2, f), +hu: T.Le(ul, 1n), +hN: T.Le(N, Nat.mul(2n, D)), +x: Fresh_in(c, D, tq, lag, a, r, f, 0n, 0n)) -> Fresh(D, tq, Nat.add(lag, N), a, r, f2, ul, 1n):
  match c:
    case True{}:
      (True{}, T.lin(T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.K{225n}, T.K{1n}}}, [T.Claim{T.Plus{T.Times{5n, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{4n}, T.K{0n}}}}, T.Plus{T.K{225n}, T.K{0n}}}, T.Claim{T.V{2n}, T.V{4n}}, T.Claim{T.V{3n}, T.K{1n}}], [a, r, f2, ul, f], (x, (h, (hu, Unit{}))), {==}))
    case False{}:
      (False{}, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.Times{121n, T.V{4n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.Times{119n, T.V{4n}}}}, T.Claim{T.V{1n}, T.Times{2n, T.V{4n}}}], [lag, N, Nat.mul(r, D), tq, D], (x, (hN, Unit{})), {==}))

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
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{663n, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.V{1n}}, T.Times{663n, T.V{2n}}}], [Nat.mul(n, q), Nat.mul(R, D), D, Nat.mul(n, Nat.mul(12n, D)), Nat.mul(Nat.mul(12n, n), D)], (a, (b, (c, Unit{}))), {==})

def poor.at(c: Bool, +D: Nat, +tq: Nat, +top: Nat, +q: Nat, +C: Nat, +lag: Nat, +a: Nat, +b: Nat, +r: Nat, +s: Nat, +f: Nat, +ul: Nat, +ub: Nat, +n: Nat, +R: Nat, +hn: T.Le(n, Nat.add(a, b)), +hR: T.Le(R, Nat.add(r, s)),
  +ha: T.Le(a, 9n), +hr: T.Le(r, 119n), +hb: T.Le(b, 30n), +hu: T.Le(ub, 1n), +hq: T.Le(q, Nat.mul(12n, D)), +f9: T.Le(Nat.add(Nat.mul(663n, D), Nat.add(Nat.mul(8n, q), C)), top), +ft: T.Le(Nat.add(tq, Nat.mul(121n, D)), top),
  +h: T.Le(lag, Nat.add(Nat.mul(n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(R, D), C)))), +x: Fresh_in(c, D, tq, lag, b, s, f, ul, ub)) -> T.Le(lag, top):
  match c:
    case True{}:
      +m = {in_steps(n, R, q, D, hq, T.lin(T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.K{663n}}, [T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Times{5n, T.V{2n}}, T.V{3n}}, T.K{437n}}}, T.Claim{T.V{4n}, T.K{1n}}, T.Claim{T.Plus{T.Times{5n, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.K{225n}, T.V{4n}}}], [n, R, b, s, ub, f, ul], ({T.lin(T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Times{5n, T.V{2n}}, T.V{3n}}, T.K{437n}}}, [T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Times{7n, T.V{2n}}, T.V{3n}}, T.K{377n}}}, T.Claim{T.V{2n}, T.K{30n}}, T.Claim{T.V{2n}, T.K{30n}}], [n, R, b, s], ({T.lin(T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Times{7n, T.V{2n}}, T.V{3n}}, T.K{377n}}}, [T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Times{9n, T.V{2n}}, T.V{3n}}, T.K{317n}}}, T.Claim{T.V{2n}, T.K{30n}}, T.Claim{T.V{2n}, T.K{30n}}], [n, R, b, s], ({T.lin(T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Times{9n, T.V{2n}}, T.V{3n}}, T.K{317n}}}, [T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Times{11n, T.V{2n}}, T.V{3n}}, T.K{257n}}}, T.Claim{T.V{2n}, T.K{30n}}, T.Claim{T.V{2n}, T.K{30n}}], [n, R, b, s], ({T.lin(T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Times{11n, T.V{2n}}, T.V{3n}}, T.K{257n}}}, [T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.Times{12n, T.V{2n}}, T.V{4n}}, T.V{3n}}, T.K{108n}}}, T.Claim{T.V{4n}, T.K{119n}}, T.Claim{T.V{2n}, T.K{30n}}], [n, R, b, s, r], ({T.lin(T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.Times{12n, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.K{108n}}}, [T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Times{2n, T.V{5n}}, T.Times{12n, T.V{2n}}}, T.V{3n}}, T.V{4n}}, T.K{90n}}}, T.Claim{T.V{5n}, T.K{9n}}, T.Claim{T.V{5n}, T.K{9n}}], [n, R, b, r, s, a], ({T.lin(T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Times{2n, T.V{2n}}, T.Times{12n, T.V{3n}}}, T.V{4n}}, T.V{5n}}, T.K{90n}}}, [T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Times{4n, T.V{2n}}, T.Times{12n, T.V{3n}}}, T.V{4n}}, T.V{5n}}, T.K{72n}}}, T.Claim{T.V{2n}, T.K{9n}}, T.Claim{T.V{2n}, T.K{9n}}], [n, R, a, b, r, s], ({T.lin(T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Times{4n, T.V{2n}}, T.Times{12n, T.V{3n}}}, T.V{4n}}, T.V{5n}}, T.K{72n}}}, [T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Times{6n, T.V{2n}}, T.Times{12n, T.V{3n}}}, T.V{4n}}, T.V{5n}}, T.K{54n}}}, T.Claim{T.V{2n}, T.K{9n}}, T.Claim{T.V{2n}, T.K{9n}}], [n, R, a, b, r, s], ({T.lin(T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Times{6n, T.V{2n}}, T.Times{12n, T.V{3n}}}, T.V{4n}}, T.V{5n}}, T.K{54n}}}, [T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Times{8n, T.V{2n}}, T.Times{12n, T.V{3n}}}, T.V{4n}}, T.V{5n}}, T.K{36n}}}, T.Claim{T.V{2n}, T.K{9n}}, T.Claim{T.V{2n}, T.K{9n}}], [n, R, a, b, r, s], ({T.lin(T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Times{8n, T.V{2n}}, T.Times{12n, T.V{3n}}}, T.V{4n}}, T.V{5n}}, T.K{36n}}}, [T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Times{10n, T.V{2n}}, T.Times{12n, T.V{3n}}}, T.V{4n}}, T.V{5n}}, T.K{18n}}}, T.Claim{T.V{2n}, T.K{9n}}, T.Claim{T.V{2n}, T.K{9n}}], [n, R, a, b, r, s], ({T.lin(T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Times{10n, T.V{2n}}, T.Times{12n, T.V{3n}}}, T.V{4n}}, T.V{5n}}, T.K{18n}}}, [T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.Times{12n, T.V{2n}}, T.Times{12n, T.V{3n}}}, T.V{4n}}, T.V{5n}}}, T.Claim{T.V{2n}, T.K{9n}}, T.Claim{T.V{2n}, T.K{9n}}], [n, R, a, b, r, s], ({T.lin(T.Claim{T.Plus{T.Times{12n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.Times{12n, T.V{2n}}, T.Times{12n, T.V{3n}}}, T.V{4n}}, T.V{5n}}}, [T.Claim{T.Times{11n, T.V{0n}}, T.Plus{T.Times{11n, T.V{2n}}, T.Times{11n, T.V{3n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{1n}, T.Plus{T.V{4n}, T.V{5n}}}], [n, R, a, b, r, s], ({T.lin(T.Claim{T.Times{11n, T.V{0n}}, T.Plus{T.Times{11n, T.V{1n}}, T.Times{11n, T.V{2n}}}}, [T.Claim{T.Times{9n, T.V{0n}}, T.Plus{T.Times{9n, T.V{1n}}, T.Times{9n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}], [n, a, b], ({T.lin(T.Claim{T.Times{9n, T.V{0n}}, T.Plus{T.Times{9n, T.V{1n}}, T.Times{9n, T.V{2n}}}}, [T.Claim{T.Times{7n, T.V{0n}}, T.Plus{T.Times{7n, T.V{1n}}, T.Times{7n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}], [n, a, b], ({T.lin(T.Claim{T.Times{7n, T.V{0n}}, T.Plus{T.Times{7n, T.V{1n}}, T.Times{7n, T.V{2n}}}}, [T.Claim{T.Times{5n, T.V{0n}}, T.Plus{T.Times{5n, T.V{1n}}, T.Times{5n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}], [n, a, b], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Plus{T.Times{5n, T.V{1n}}, T.Times{5n, T.V{2n}}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Plus{T.Times{3n, T.V{1n}}, T.Times{3n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}], [n, a, b], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Plus{T.Times{3n, T.V{1n}}, T.Times{3n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}], [n, a, b], (hn, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.mul(3n, n), Nat.add(Nat.mul(3n, a), Nat.mul(3n, b)))}, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.mul(5n, n), Nat.add(Nat.mul(5n, a), Nat.mul(5n, b)))}, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.mul(7n, n), Nat.add(Nat.mul(7n, a), Nat.mul(7n, b)))}, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.mul(9n, n), Nat.add(Nat.mul(9n, a), Nat.mul(9n, b)))}, (hn, (hn, Unit{}))), {==}) : T.Le(Nat.mul(11n, n), Nat.add(Nat.mul(11n, a), Nat.mul(11n, b)))}, (hn, (hR, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(12n, n), R), Nat.add(Nat.add(Nat.add(Nat.mul(12n, a), Nat.mul(12n, b)), r), s))}, (ha, (ha, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(12n, n), R), Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(10n, a), Nat.mul(12n, b)), r), s), 18n))}, (ha, (ha, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(12n, n), R), Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(8n, a), Nat.mul(12n, b)), r), s), 36n))}, (ha, (ha, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(12n, n), R), Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(6n, a), Nat.mul(12n, b)), r), s), 54n))}, (ha, (ha, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(12n, n), R), Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(4n, a), Nat.mul(12n, b)), r), s), 72n))}, (ha, (ha, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(12n, n), R), Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(2n, a), Nat.mul(12n, b)), r), s), 90n))}, (ha, (ha, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(12n, n), R), Nat.add(Nat.add(Nat.add(Nat.mul(12n, b), r), s), 108n))}, (hr, (hb, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(12n, n), R), Nat.add(Nat.add(Nat.mul(11n, b), s), 257n))}, (hb, (hb, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(12n, n), R), Nat.add(Nat.add(Nat.mul(9n, b), s), 317n))}, (hb, (hb, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(12n, n), R), Nat.add(Nat.add(Nat.mul(7n, b), s), 377n))}, (hb, (hb, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(12n, n), R), Nat.add(Nat.add(Nat.mul(5n, b), s), 437n))}, (hu, (x, Unit{}))), {==})) : T.Le(Nat.add(Nat.mul(n, q), Nat.mul(R, D)), Nat.mul(663n, D))}
      T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.Times{8n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Claim{T.Plus{T.V{2n}, T.V{4n}}, T.Times{663n, T.V{6n}}}, T.Claim{T.Plus{T.Times{663n, T.V{6n}}, T.Plus{T.Times{8n, T.V{3n}}, T.V{5n}}}, T.V{1n}}], [lag, top, Nat.mul(n, q), q, Nat.mul(R, D), C, D], (h, (m, (f9, Unit{}))), {==})
    case False{}:
      +m = {A.mul_le_mul_r(Nat.add(119n, Nat.mul(2n, ub)), 121n, D, T.lin(T.Claim{T.Plus{T.K{119n}, T.Times{2n, T.V{0n}}}, T.K{121n}}, [T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [ub], (hu, (hu, Unit{})), {==})) : T.Le(Nat.mul(Nat.add(119n, Nat.mul(2n, ub)), D), Nat.mul(121n, D))}
      T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Times{121n, T.V{5n}}}, T.Claim{T.Plus{T.V{3n}, T.Times{121n, T.V{5n}}}, T.V{1n}}], [lag, top, Nat.mul(s, D), tq, Nat.mul(Nat.add(119n, Nat.mul(2n, ub)), D), D], (x, (m, (ft, Unit{}))), {==})

# a, r: the weaver that waits for sand. b, s: the other one.
def poor(+D: Nat, +tq: Nat, +top: Nat, +q: Nat, +C: Nat, +lag: Nat, +a: Nat, +b: Nat, +r: Nat, +s: Nat, +f: Nat, +ul: Nat, +ub: Nat, +n: Nat, +R: Nat, +hn: T.Le(n, Nat.add(a, b)), +hR: T.Le(R, Nat.add(r, s)),
  +ha: T.Le(a, 9n), +hr: T.Le(r, 119n), +hb: T.Le(b, 30n), +hu: T.Le(ub, 1n), +hq: T.Le(q, Nat.mul(12n, D)), +f9: T.Le(Nat.add(Nat.mul(663n, D), Nat.add(Nat.mul(8n, q), C)), top), +ft: T.Le(Nat.add(tq, Nat.mul(121n, D)), top),
  +h: T.Le(lag, Nat.add(Nat.mul(n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(R, D), C)))), x: Fresh(D, tq, lag, b, s, f, ul, ub)) -> T.Le(lag, top):
  (+c, y) = x
  poor.at(c, D, tq, top, q, C, lag, a, b, r, s, f, ul, ub, n, R, hn, hR, ha, hr, hb, hu, hq, f9, ft, h, y)
