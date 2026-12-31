import Base
import ./Arith.bend as A
import ./AutoSums.bend as Su
import ./Drift.bend as Dr
import ./GenAutoCert.bend as C
import ./GenAutoSpot.bend as Sp
import ./GenAutoTies.bend as Tz
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The books of a print: sums over its spots, and the limit on what waits before an outlet. AutoTally for any recipe.

# mk: the maker. InLine: the stock of an item, m (T held + n rest) in a maker and m T an item on its line, with the
#   line's credit. Yet: makers still to be updated. Did: makers that worked in this tick.
# Worth: T made + c steps in a maker, T for each item on an outlet: what was made and is not sold yet.
# Pot, Adds, Own, Waits: of the makers at the outlet b, what waits there and the step to come, times 5 g; the most a
#   tick adds; and the items that wait in makers already updated.
# A STOCK THAT MAKERS SHARE THROUGH AN UNLOADER (claude/bend2-genunload) would be a Sel of its own.
type Sel is Data:
  InLine{item: Nat, m: Nat}
  Yet{}
  Did{}
  Worth{}
  Pot{b: Nat}
  Adds{b: Nat}
  Own{b: Nat}
  Waits{b: Nat}

# A maker and its short: the constants of the sums.
type Of is Data:
  Of{mk: G.Maker, short: Nat}

def made(+mk: G.Maker, +held: +List<Nat>) -> Nat:
  G.nth0(held, G.makes_of(mk))

# T held + n rest: what a maker has of an item. rest is T - steps.
def stock(+mk: G.Maker, +item: Nat, +held: +List<Nat>, +rest: Nat) -> Nat:
  Nat.add(Nat.mul(G.ticks_of(mk), G.nth0(held, item)), Nat.mul(C.need(mk, item), rest))

def pot(+mk: G.Maker, +short: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat) -> Nat:
  Nat.mul(Nat.mul(5n, g), Nat.add(Nat.mul(C.pace(mk, short), made(mk, held)), Nat.mul(G.count_of(mk), steps)))

def val(q: Of, k: Sel, x: C.Spot) -> Nat:
  match q k x:
    case Of{+mk, +short} InLine{+item, +m} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      Nat.mul(m, stock(mk, item, held, rest))
    case Of{+mk, +short} InLine{+item, +m} C.Head{fresh, +it, quick, due, h}:
      C.when(Nat.is_eq(it, item), Nat.add(Nat.mul(Nat.mul(m, G.ticks_of(mk)), Dr.many(due)), h))
    case Of{+mk, +short} InLine{+item, +m} C.Link{fresh, +it, +n, odd, had, far}:
      C.when(Nat.is_eq(it, item), Nat.mul(Nat.mul(m, G.ticks_of(mk)), n))
    case Of{+mk, +short} InLine{+item, +m} C.Tail{fresh, +it, +n, r, h, from, side}:
      C.when(Nat.is_eq(it, item), Nat.add(Nat.mul(Nat.mul(m, G.ticks_of(mk)), n), h))
    case Of{+mk, +short} Yet{} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      M.ones(fresh)
    case Of{+mk, +short} Did{} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      M.ones(did)
    case Of{+mk, +short} Worth{} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      Nat.add(Nat.mul(G.ticks_of(mk), made(mk, held)), Nat.mul(G.count_of(mk), steps))
    case Of{+mk, +short} Worth{} C.Drain{fresh, quick, side, due, s}:
      Nat.mul(G.ticks_of(mk), Dr.many(due))
    case Of{+mk, +short} Pot{+b} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      C.when(Nat.is_eq(out, b), pot(mk, short, g, held, steps))
    case Of{+mk, +short} Adds{+b} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      C.when(Nat.is_eq(out, b), C.when(fresh, Nat.mul(Nat.mul(5n, g), G.count_of(mk))))
    case Of{+mk, +short} Own{+b} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      C.when(Nat.is_eq(out, b), Nat.mul(Nat.mul(5n, g), G.count_of(mk)))
    case Of{+mk, +short} Waits{+b} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      C.when(Nat.is_eq(out, b), C.when(Bool.not(fresh), made(mk, held)))
    case _ _ _:
      0n

def sum(+q: Of, xs: +List<C.Spot>, +k: Sel) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, r}:
      Nat.add(val(q, k, x), sum(q, r, k))

# ---- Outlets ----

def pace_of(q: Of) -> Nat:
  match q:
    case Of{+mk, +short}:
      C.pace(mk, short)

def limit_of(q: Of) -> Nat:
  match q:
    case Of{+mk, +short}:
      C.limit(mk, short)

def s_of(x: Maybe<&2, C.Spot>) -> Nat:
  match x:
    case Some{C.Drain{fresh, quick, side, due, s}}:
      s
    case o:
      0n

# In how many ticks the outlet b is open again.
def open_in(+xs: +List<C.Spot>, +b: Nat) -> Nat:
  s_of(List.get(&2, C.Spot, xs, b))

# extra: what a maker gave to b in the update under way. If b is open, nothing waits that had its turn.
def Outlet(+q: Of, +xs: +List<C.Spot>, +b: Nat, +extra: Nat) -> Data:
  M.Both(T.Le(Nat.add(Nat.add(sum(q, xs, Pot{b}), sum(q, xs, Adds{b})), Nat.mul(pace_of(q), open_in(xs, b))), Nat.add(limit_of(q), extra)),
    St.OneOf(T.Le(1n, open_in(xs, b)), {sum(q, xs, Waits{b}) == 0n : Nat}))

# own: the outlet with the extra.
def Owes(+q: Of, bs: +List<Nat>, +xs: +List<C.Spot>, +own: Nat, +extra: Nat) -> Data:
  match bs:
    case Nil{}:
      Unit
    case Con{+b, r}:
      M.Both(Outlet(q, xs, b, C.when(Nat.is_eq(own, b), extra)), Owes(q, r, xs, own, extra))

# The outlets, and that every phase conveyor is in step with its end.
def Outlets(+q: Of, +bs: +List<Nat>, +xs: +List<C.Spot>, +own: Nat, +extra: Nat) -> Data:
  M.Both(Owes(q, bs, xs, own, extra), Sp.Ties(xs, xs, 0n))

# ---- When one spot changes ----

law sum_set:
  for +qq: Of
  for xs: +List<C.Spot>
  for j: Nat
  for +k: Sel
  for +x: C.Spot
  for +y: C.Spot
  for +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}
  {Nat.add(sum(qq, List.set(&2, C.Spot, xs, j, y), k), val(qq, k, x)) == Nat.add(sum(qq, xs, k), val(qq, k, y)) : Nat}

def sum_set(qq, xs, j, k, x, y, e):
  match xs j:
    case Nil{} +i:
      Empty.absurd({Nat.add(0n, val(qq, k, x)) == Nat.add(0n, val(qq, k, y)) : Nat}, Su.none_no(~C.Spot, x, e))
    case Con{+h, +r} 0n:
      %Su.some_is(~C.Spot, h, x, e) : {Nat.add(Nat.add(val(qq, k, y), sum(qq, r, k)), val(qq, k, _)) == Nat.add(Nat.add(val(qq, k, h), sum(qq, r, k)), val(qq, k, y)) : Nat}
      Su.turned(val(qq, k, y), sum(qq, r, k), val(qq, k, h))
    case Con{+h, +r} 1n++i:
      Su.deeper(val(qq, k, h), sum(qq, List.set(&2, C.Spot, r, i, y), k), val(qq, k, x), sum(qq, r, k), val(qq, k, y), sum_set(qq, r, i, k, x, y, e))

# The two directions of it.
def sum_up(+qq: Of, +xs: +List<C.Spot>, +j: Nat, +k: Sel, +x: C.Spot, +y: C.Spot, +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}) ->
    T.Le(Nat.add(sum(qq, List.set(&2, C.Spot, xs, j, y), k), val(qq, k, x)), Nat.add(sum(qq, xs, k), val(qq, k, y))):
  A.le_of_eq(Nat.add(sum(qq, List.set(&2, C.Spot, xs, j, y), k), val(qq, k, x)), Nat.add(sum(qq, xs, k), val(qq, k, y)), sum_set(qq, xs, j, k, x, y, e))

def sum_dn(+qq: Of, +xs: +List<C.Spot>, +j: Nat, +k: Sel, +x: C.Spot, +y: C.Spot, +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}) ->
    T.Le(Nat.add(sum(qq, xs, k), val(qq, k, y)), Nat.add(sum(qq, List.set(&2, C.Spot, xs, j, y), k), val(qq, k, x))):
  A.le_of_eq(Nat.add(sum(qq, xs, k), val(qq, k, y)), Nat.add(sum(qq, List.set(&2, C.Spot, xs, j, y), k), val(qq, k, x)),
    Equal.sym(Nat, Nat.add(sum(qq, List.set(&2, C.Spot, xs, j, y), k), val(qq, k, x)), Nat.add(sum(qq, xs, k), val(qq, k, y)), sum_set(qq, xs, j, k, x, y, e)))

def drop_same(+a: Nat, +b: Nat, +c: Nat, e: {Nat.add(a, c) == Nat.add(b, c) : Nat}) -> {a == b : Nat}:
  A.add_cancel_l(c, a, b, Equal.trans(Nat, Nat.add(c, a), Nat.add(a, c), Nat.add(c, b), A.add_comm(c, a), Equal.trans(Nat, Nat.add(a, c), Nat.add(b, c), Nat.add(c, b), e, A.add_comm(b, c))))

# A change the sum doesn't see.
def sum_same(+qq: Of, +xs: +List<C.Spot>, +j: Nat, +k: Sel, +x: C.Spot, +y: C.Spot, +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}, +v: {val(qq, k, x) == val(qq, k, y) : Nat}) ->
    {sum(qq, List.set(&2, C.Spot, xs, j, y), k) == sum(qq, xs, k) : Nat}:
  drop_same(sum(qq, List.set(&2, C.Spot, xs, j, y), k), sum(qq, xs, k), val(qq, k, x), (%Equal.sym(Nat, val(qq, k, x), val(qq, k, y), v) : {Nat.add(sum(qq, List.set(&2, C.Spot, xs, j, y), k), val(qq, k, x)) == Nat.add(sum(qq, xs, k), _) : Nat}
    sum_set(qq, xs, j, k, x, y, e)))

# ---- Outlets ----

def mk_of(qq: Of) -> G.Maker:
  match qq:
    case Of{mk, short}:
      mk

# What the outlets see of a spot: of what a maker holds only the goal, now the one entry of the list.
def seen(+qq: Of, x: C.Spot) -> C.Spot:
  match x:
    case C.Make{fresh, did, out, g, +held, steps, rest}:
      C.Make{fresh, False{}, out, g, [made(mk_of(qq), held)], steps, 0n}
    case C.Drain{fresh, quick, side, due, s}:
      C.Drain{False{}, False{}, False{}, Dr.D0{}, s}
    case C.Link{fresh, item, n, odd, had, far}:
      C.Link{fresh, item, n, odd, had, far}
    case C.Tail{fresh, item, n, r, h, from, froms}:
      C.Tail{fresh, item, n, r, h, from, froms}
    case o:
      C.Rest{}

def get_set(+xs: +List<C.Spot>, +j: Nat, +x: C.Spot, +y: C.Spot, +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}) ->
    {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, j, y), j) == Some{y} : Maybe<&2, C.Spot>}:
  Tz.get_set(xs, j, x, y, e)

def get_other(+xs: +List<C.Spot>, +j: Nat, +b: Nat, +y: C.Spot, +ne: M.No(Nat.is_eq(j, b))) ->
    {List.get(&2, C.Spot, List.set(&2, C.Spot, xs, j, y), b) == List.get(&2, C.Spot, xs, b) : Maybe<&2, C.Spot>}:
  Tz.get_other(xs, j, b, y, ne)

def seen_s(+qq: Of, x: C.Spot) -> {s_of(Some{seen(qq, x)}) == s_of(Some{x}) : Nat}:
  match x:
    case C.Make{fresh, did, out, g, coal, steps, rest}:
      {==}
    case C.Drain{fresh, quick, side, due, s}:
      {==}
    case C.Head{fresh, item, quick, due, h}:
      {==}
    case C.Idle{fresh}:
      {==}
    case C.Link{fresh, item, n, odd, had, far}:
      {==}
    case C.Tail{fresh, item, n, r, h, from, froms}:
      {==}
    case C.Rest{}:
      {==}

def for_outlets(k: Sel) -> Bool:
  match k:
    case Pot{b}:
      True{}
    case Adds{b}:
      True{}
    case Own{b}:
      True{}
    case Waits{b}:
      True{}
    case o:
      False{}

# val, from what the outlets see.
def look(qq: Of, k: Sel, x: C.Spot) -> Nat:
  match qq k x:
    case Of{+mk, +short} Pot{+b} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      C.when(Nat.is_eq(out, b), Nat.mul(Nat.mul(5n, g), Nat.add(Nat.mul(C.pace(mk, short), G.nth0(held, 0n)), Nat.mul(G.count_of(mk), steps))))
    case Of{+mk, +short} Adds{+b} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      C.when(Nat.is_eq(out, b), C.when(fresh, Nat.mul(Nat.mul(5n, g), G.count_of(mk))))
    case Of{+mk, +short} Own{+b} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      C.when(Nat.is_eq(out, b), Nat.mul(Nat.mul(5n, g), G.count_of(mk)))
    case Of{+mk, +short} Waits{+b} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      C.when(Nat.is_eq(out, b), C.when(Bool.not(fresh), G.nth0(held, 0n)))
    case _ _ _:
      0n

def seen_val(qq: Of, k: Sel, x: C.Spot, +o: M.Yes(for_outlets(k))) -> {look(qq, k, seen(qq, x)) == val(qq, k, x) : Nat}:
  match qq k x:
    case Of{+mk, +short} InLine{i, m} +x:
      Empty.absurd({look(Of{mk, short}, InLine{i, m}, seen(Of{mk, short}, x)) == val(Of{mk, short}, InLine{i, m}, x) : Nat}, M.clash(o))
    case Of{+mk, +short} Yet{} +x:
      Empty.absurd({look(Of{mk, short}, Yet{}, seen(Of{mk, short}, x)) == val(Of{mk, short}, Yet{}, x) : Nat}, M.clash(o))
    case Of{+mk, +short} Did{} +x:
      Empty.absurd({look(Of{mk, short}, Did{}, seen(Of{mk, short}, x)) == val(Of{mk, short}, Did{}, x) : Nat}, M.clash(o))
    case Of{+mk, +short} Worth{} +x:
      Empty.absurd({look(Of{mk, short}, Worth{}, seen(Of{mk, short}, x)) == val(Of{mk, short}, Worth{}, x) : Nat}, M.clash(o))
    case Of{+mk, +short} Pot{b} C.Make{fresh, did, out, g, coal, steps, rest}:
      {==}
    case Of{+mk, +short} Pot{b} C.Drain{fresh, quick, side, due, s}:
      {==}
    case Of{+mk, +short} Pot{b} C.Head{fresh, item, quick, due, h}:
      {==}
    case Of{+mk, +short} Pot{b} C.Idle{fresh}:
      {==}
    case Of{+mk, +short} Pot{b} C.Link{fresh, item, n, odd, had, far}:
      {==}
    case Of{+mk, +short} Pot{b} C.Tail{fresh, item, n, r, h, from, froms}:
      {==}
    case Of{+mk, +short} Pot{b} C.Rest{}:
      {==}
    case Of{+mk, +short} Adds{b} C.Make{fresh, did, out, g, coal, steps, rest}:
      {==}
    case Of{+mk, +short} Adds{b} C.Drain{fresh, quick, side, due, s}:
      {==}
    case Of{+mk, +short} Adds{b} C.Head{fresh, item, quick, due, h}:
      {==}
    case Of{+mk, +short} Adds{b} C.Idle{fresh}:
      {==}
    case Of{+mk, +short} Adds{b} C.Link{fresh, item, n, odd, had, far}:
      {==}
    case Of{+mk, +short} Adds{b} C.Tail{fresh, item, n, r, h, from, froms}:
      {==}
    case Of{+mk, +short} Adds{b} C.Rest{}:
      {==}
    case Of{+mk, +short} Own{b} C.Make{fresh, did, out, g, coal, steps, rest}:
      {==}
    case Of{+mk, +short} Own{b} C.Drain{fresh, quick, side, due, s}:
      {==}
    case Of{+mk, +short} Own{b} C.Head{fresh, item, quick, due, h}:
      {==}
    case Of{+mk, +short} Own{b} C.Idle{fresh}:
      {==}
    case Of{+mk, +short} Own{b} C.Link{fresh, item, n, odd, had, far}:
      {==}
    case Of{+mk, +short} Own{b} C.Tail{fresh, item, n, r, h, from, froms}:
      {==}
    case Of{+mk, +short} Own{b} C.Rest{}:
      {==}
    case Of{+mk, +short} Waits{b} C.Make{fresh, did, out, g, coal, steps, rest}:
      {==}
    case Of{+mk, +short} Waits{b} C.Drain{fresh, quick, side, due, s}:
      {==}
    case Of{+mk, +short} Waits{b} C.Head{fresh, item, quick, due, h}:
      {==}
    case Of{+mk, +short} Waits{b} C.Idle{fresh}:
      {==}
    case Of{+mk, +short} Waits{b} C.Link{fresh, item, n, odd, had, far}:
      {==}
    case Of{+mk, +short} Waits{b} C.Tail{fresh, item, n, r, h, from, froms}:
      {==}
    case Of{+mk, +short} Waits{b} C.Rest{}:
      {==}

def seen_same(+qq: Of, +k: Sel, +x: C.Spot, +y: C.Spot, +o: M.Yes(for_outlets(k)), +e: {seen(qq, x) == seen(qq, y) : C.Spot}) -> {val(qq, k, x) == val(qq, k, y) : Nat}:
  %seen_val(qq, k, x, o) : {_ == val(qq, k, y) : Nat}
  %seen_val(qq, k, y, o) : {look(qq, k, seen(qq, x)) == _ : Nat}
  Equal.cong(C.Spot, Nat, z => look(qq, k, z), seen(qq, x), seen(qq, y), e)

def open_other(+xs: +List<C.Spot>, +j: Nat, +b: Nat, +y: C.Spot, +ne: M.No(Nat.is_eq(j, b))) -> {open_in(List.set(&2, C.Spot, xs, j, y), b) == open_in(xs, b) : Nat}:
  Equal.cong(Maybe<&2, C.Spot>, Nat, z => s_of(z), List.get(&2, C.Spot, List.set(&2, C.Spot, xs, j, y), b), List.get(&2, C.Spot, xs, b), get_other(xs, j, b, y, ne))

def open_at(+xs: +List<C.Spot>, +j: Nat, +x: C.Spot, +y: C.Spot, +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}) ->
    {open_in(List.set(&2, C.Spot, xs, j, y), j) == s_of(Some{y}) : Nat}:
  Equal.cong(Maybe<&2, C.Spot>, Nat, z => s_of(z), List.get(&2, C.Spot, List.set(&2, C.Spot, xs, j, y), j), Some{y}, get_set(xs, j, x, y, e))

def open_same(q: Bool, +xs: +List<C.Spot>, +j: Nat, +b: Nat, +x: C.Spot, +y: C.Spot, +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}, +v: {s_of(Some{x}) == s_of(Some{y}) : Nat}, +is0: {Nat.is_eq(j, b) == q : Bool}) ->
    {open_in(List.set(&2, C.Spot, xs, j, y), b) == open_in(xs, b) : Nat}:
  match q:
    case False{}:
      open_other(xs, j, b, y, is0)
    case True{}:
      %A.eq_of_is_eq(j, b, is0) : {open_in(List.set(&2, C.Spot, xs, j, y), _) == open_in(xs, _) : Nat}
      Equal.trans(Nat, open_in(List.set(&2, C.Spot, xs, j, y), j), s_of(Some{y}), open_in(xs, j), open_at(xs, j, x, y, e),
        Equal.trans(Nat, s_of(Some{y}), s_of(Some{x}), open_in(xs, j), Equal.sym(Nat, s_of(Some{x}), s_of(Some{y}), v),
          Equal.cong(Maybe<&2, C.Spot>, Nat, z => s_of(z), Some{x}, List.get(&2, C.Spot, xs, j), Equal.sym(Maybe<&2, C.Spot>, List.get(&2, C.Spot, xs, j), Some{x}, e))))

def outlet_as(+qq: Of, +xs: +List<C.Spot>, +ys: +List<C.Spot>, +b: Nat, +extra: Nat, +a: {sum(qq, ys, Pot{b}) == sum(qq, xs, Pot{b}) : Nat}, +c: {sum(qq, ys, Adds{b}) == sum(qq, xs, Adds{b}) : Nat}, +d: {sum(qq, ys, Waits{b}) == sum(qq, xs, Waits{b}) : Nat},
  +f: {open_in(ys, b) == open_in(xs, b) : Nat}, +h: Outlet(qq, xs, b, extra)) -> Outlet(qq, ys, b, extra):
  %Equal.sym(Nat, sum(qq, ys, Pot{b}), sum(qq, xs, Pot{b}), a) : M.Both(T.Le(Nat.add(Nat.add(_, sum(qq, ys, Adds{b})), Nat.mul(pace_of(qq), open_in(ys, b))), Nat.add(limit_of(qq), extra)), St.OneOf(T.Le(1n, open_in(ys, b)), {sum(qq, ys, Waits{b}) == 0n : Nat}))
  %Equal.sym(Nat, sum(qq, ys, Adds{b}), sum(qq, xs, Adds{b}), c) : M.Both(T.Le(Nat.add(Nat.add(sum(qq, xs, Pot{b}), _), Nat.mul(pace_of(qq), open_in(ys, b))), Nat.add(limit_of(qq), extra)), St.OneOf(T.Le(1n, open_in(ys, b)), {sum(qq, ys, Waits{b}) == 0n : Nat}))
  %Equal.sym(Nat, sum(qq, ys, Waits{b}), sum(qq, xs, Waits{b}), d) : M.Both(T.Le(Nat.add(Nat.add(sum(qq, xs, Pot{b}), sum(qq, xs, Adds{b})), Nat.mul(pace_of(qq), open_in(ys, b))), Nat.add(limit_of(qq), extra)), St.OneOf(T.Le(1n, open_in(ys, b)), {_ == 0n : Nat}))
  %Equal.sym(Nat, open_in(ys, b), open_in(xs, b), f) : M.Both(T.Le(Nat.add(Nat.add(sum(qq, xs, Pot{b}), sum(qq, xs, Adds{b})), Nat.mul(pace_of(qq), _)), Nat.add(limit_of(qq), extra)), St.OneOf(T.Le(1n, _), {sum(qq, xs, Waits{b}) == 0n : Nat}))
  h

# A belt moves, or a smelter gets coal or sand.
law owes_same:
  for +qq: Of
  for bs: +List<Nat>
  for +xs: +List<C.Spot>
  for +own: Nat
  for +extra: Nat
  for +j: Nat
  for +x: C.Spot
  for +y: C.Spot
  for +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}
  for +v: {seen(qq, x) == seen(qq, y) : C.Spot}
  for +h: Owes(qq, bs, xs, own, extra)
  Owes(qq, bs, List.set(&2, C.Spot, xs, j, y), own, extra)

def s_same(+qq: Of, +x: C.Spot, +y: C.Spot, +v: {seen(qq, x) == seen(qq, y) : C.Spot}) -> {s_of(Some{x}) == s_of(Some{y}) : Nat}:
  %seen_s(qq, x) : {_ == s_of(Some{y}) : Nat}
  %seen_s(qq, y) : {s_of(Some{seen(qq, x)}) == _ : Nat}
  Equal.cong(C.Spot, Nat, z => s_of(Some{z}), seen(qq, x), seen(qq, y), v)

def owes_same(qq, bs, xs, own, extra, j, x, y, e, v, h):
  match bs:
    case Nil{}:
      Unit{}
    case Con{+b, +r}:
      (a, c) = h
      (outlet_as(qq, xs, List.set(&2, C.Spot, xs, j, y), b, C.when(Nat.is_eq(own, b), extra),
          sum_same(qq, xs, j, Pot{b}, x, y, e, seen_same(qq, Pot{b}, x, y, {==}, v)), sum_same(qq, xs, j, Adds{b}, x, y, e, seen_same(qq, Adds{b}, x, y, {==}, v)), sum_same(qq, xs, j, Waits{b}, x, y, e, seen_same(qq, Waits{b}, x, y, {==}, v)),
          open_same(Nat.is_eq(j, b), xs, j, b, x, y, e, s_same(qq, x, y, v), {==}), a),
        owes_same(qq, r, xs, own, extra, j, x, y, e, v, c))

def told_seen(+qq: Of, x: C.Spot) -> {Tz.told(seen(qq, x)) == Tz.told(x) : C.Spot}:
  match x:
    case C.Make{fresh, did, out, g, coal, steps, rest}:
      {==}
    case C.Drain{fresh, quick, side, due, s}:
      {==}
    case C.Head{fresh, item, quick, due, h}:
      {==}
    case C.Link{fresh, item, n, odd, had, far}:
      {==}
    case C.Tail{fresh, item, n, r, h, from, froms}:
      {==}
    case C.Idle{fresh}:
      {==}
    case C.Rest{}:
      {==}

def told_same(+qq: Of, +x: C.Spot, +y: C.Spot, +v: {seen(qq, x) == seen(qq, y) : C.Spot}) -> {Tz.told(x) == Tz.told(y) : C.Spot}:
  %told_seen(qq, x) : {_ == Tz.told(y) : C.Spot}
  %told_seen(qq, y) : {Tz.told(seen(qq, x)) == _ : C.Spot}
  Equal.cong(C.Spot, C.Spot, z => Tz.told(z), seen(qq, x), seen(qq, y), v)

law outlets_same:
  for +qq: Of
  for +bs: +List<Nat>
  for +xs: +List<C.Spot>
  for +own: Nat
  for +extra: Nat
  for +j: Nat
  for +x: C.Spot
  for +y: C.Spot
  for +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}
  for +v: {seen(qq, x) == seen(qq, y) : C.Spot}
  for h: Outlets(qq, bs, xs, own, extra)
  Outlets(qq, bs, List.set(&2, C.Spot, xs, j, y), own, extra)

def outlets_same(qq, bs, xs, own, extra, j, x, y, e, v, h):
  (a, c) = h
  (owes_same(qq, bs, xs, own, extra, j, x, y, e, v, a), Tz.ties_same(xs, j, x, y, e, told_same(qq, x, y, v), c))
