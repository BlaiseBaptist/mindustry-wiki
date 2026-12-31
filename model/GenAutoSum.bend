import Base
import ./Arith.bend as A
import ./GenAutoCert.bend as C
import ./GenBlocks.bend as G
import ./GenAutoSpot.bend as Sp
import ./AutoSums.bend as Su
import ./GenAutoTally.bend as Ta
import ./GenAutoTies.bend as Tz
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The books of a print when one spot changes: the laws of AutoTally for any recipe.

# ---- Sums ----

law sum_set:
  for +q: Ta.Of
  for xs: +List<C.Spot>
  for j: Nat
  for +k: Ta.Sel
  for +x: C.Spot
  for +y: C.Spot
  for +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}
  {Nat.add(Ta.sum(q, List.set(&2, C.Spot, xs, j, y), k), Ta.val(q, k, x)) == Nat.add(Ta.sum(q, xs, k), Ta.val(q, k, y)) : Nat}

def sum_set(q, xs, j, k, x, y, e):
  match xs j:
    case Nil{} +i:
      Empty.absurd({Nat.add(0n, Ta.val(q, k, x)) == Nat.add(0n, Ta.val(q, k, y)) : Nat}, Su.none_no(~C.Spot, x, e))
    case Con{+h, +r} 0n:
      %Su.some_is(~C.Spot, h, x, e) : {Nat.add(Nat.add(Ta.val(q, k, y), Ta.sum(q, r, k)), Ta.val(q, k, _)) == Nat.add(Nat.add(Ta.val(q, k, h), Ta.sum(q, r, k)), Ta.val(q, k, y)) : Nat}
      Su.turned(Ta.val(q, k, y), Ta.sum(q, r, k), Ta.val(q, k, h))
    case Con{+h, +r} 1n++i:
      Su.deeper(Ta.val(q, k, h), Ta.sum(q, List.set(&2, C.Spot, r, i, y), k), Ta.val(q, k, x), Ta.sum(q, r, k), Ta.val(q, k, y), sum_set(q, r, i, k, x, y, e))

# The two directions of it.
def sum_up(+q: Ta.Of, +xs: +List<C.Spot>, +j: Nat, +k: Ta.Sel, +x: C.Spot, +y: C.Spot, +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}) ->
    T.Le(Nat.add(Ta.sum(q, List.set(&2, C.Spot, xs, j, y), k), Ta.val(q, k, x)), Nat.add(Ta.sum(q, xs, k), Ta.val(q, k, y))):
  A.le_of_eq(Nat.add(Ta.sum(q, List.set(&2, C.Spot, xs, j, y), k), Ta.val(q, k, x)), Nat.add(Ta.sum(q, xs, k), Ta.val(q, k, y)), sum_set(q, xs, j, k, x, y, e))

def sum_dn(+q: Ta.Of, +xs: +List<C.Spot>, +j: Nat, +k: Ta.Sel, +x: C.Spot, +y: C.Spot, +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}) ->
    T.Le(Nat.add(Ta.sum(q, xs, k), Ta.val(q, k, y)), Nat.add(Ta.sum(q, List.set(&2, C.Spot, xs, j, y), k), Ta.val(q, k, x))):
  A.le_of_eq(Nat.add(Ta.sum(q, xs, k), Ta.val(q, k, y)), Nat.add(Ta.sum(q, List.set(&2, C.Spot, xs, j, y), k), Ta.val(q, k, x)),
    Equal.sym(Nat, Nat.add(Ta.sum(q, List.set(&2, C.Spot, xs, j, y), k), Ta.val(q, k, x)), Nat.add(Ta.sum(q, xs, k), Ta.val(q, k, y)), sum_set(q, xs, j, k, x, y, e)))

def drop_same(+a: Nat, +b: Nat, +c: Nat, e: {Nat.add(a, c) == Nat.add(b, c) : Nat}) -> {a == b : Nat}:
  A.add_cancel_l(c, a, b, Equal.trans(Nat, Nat.add(c, a), Nat.add(a, c), Nat.add(c, b), A.add_comm(c, a), Equal.trans(Nat, Nat.add(a, c), Nat.add(b, c), Nat.add(c, b), e, A.add_comm(b, c))))

# A change the sum doesn't see.
def sum_same(+q: Ta.Of, +xs: +List<C.Spot>, +j: Nat, +k: Ta.Sel, +x: C.Spot, +y: C.Spot, +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}, +v: {Ta.val(q, k, x) == Ta.val(q, k, y) : Nat}) ->
    {Ta.sum(q, List.set(&2, C.Spot, xs, j, y), k) == Ta.sum(q, xs, k) : Nat}:
  drop_same(Ta.sum(q, List.set(&2, C.Spot, xs, j, y), k), Ta.sum(q, xs, k), Ta.val(q, k, x), (%Equal.sym(Nat, Ta.val(q, k, x), Ta.val(q, k, y), v) : {Nat.add(Ta.sum(q, List.set(&2, C.Spot, xs, j, y), k), Ta.val(q, k, x)) == Nat.add(Ta.sum(q, xs, k), _) : Nat}
    sum_set(q, xs, j, k, x, y, e)))

def mk_of(q: Ta.Of) -> G.Maker:
  match q:
    case Ta.Of{mk, short}:
      mk

# What the outlets see of a spot: of what a maker holds only the goal, now the one entry of the list.
def seen(+q: Ta.Of, x: C.Spot) -> C.Spot:
  match x:
    case C.Make{fresh, did, out, g, +held, steps, rest}:
      C.Make{fresh, False{}, out, g, [Ta.made(mk_of(q), held)], steps, 0n}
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

def seen_s(+q: Ta.Of, x: C.Spot) -> {Ta.s_of(Some{seen(q, x)}) == Ta.s_of(Some{x}) : Nat}:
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

def for_outlets(k: Ta.Sel) -> Bool:
  match k:
    case Ta.Pot{b}:
      True{}
    case Ta.Adds{b}:
      True{}
    case Ta.Own{b}:
      True{}
    case Ta.Waits{b}:
      True{}
    case o:
      False{}

# val, from what the outlets see.
def look(q: Ta.Of, k: Ta.Sel, x: C.Spot) -> Nat:
  match q k x:
    case Ta.Of{+mk, +short} Ta.Pot{+b} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      C.when(Nat.is_eq(out, b), Nat.mul(Nat.mul(5n, g), Nat.add(Nat.mul(C.pace(mk, short), G.nth0(held, 0n)), Nat.mul(G.count_of(mk), steps))))
    case Ta.Of{+mk, +short} Ta.Adds{+b} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      C.when(Nat.is_eq(out, b), C.when(fresh, Nat.mul(Nat.mul(5n, g), G.count_of(mk))))
    case Ta.Of{+mk, +short} Ta.Own{+b} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      C.when(Nat.is_eq(out, b), Nat.mul(Nat.mul(5n, g), G.count_of(mk)))
    case Ta.Of{+mk, +short} Ta.Waits{+b} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      C.when(Nat.is_eq(out, b), C.when(Bool.not(fresh), G.nth0(held, 0n)))
    case _ _ _:
      0n

def seen_val(q: Ta.Of, k: Ta.Sel, x: C.Spot, +o: M.Yes(for_outlets(k))) -> {look(q, k, seen(q, x)) == Ta.val(q, k, x) : Nat}:
  match q k x:
    case Ta.Of{+mk, +short} Ta.InLine{i, m} +x:
      Empty.absurd({look(Ta.Of{mk, short}, Ta.InLine{i, m}, seen(Ta.Of{mk, short}, x)) == Ta.val(Ta.Of{mk, short}, Ta.InLine{i, m}, x) : Nat}, M.clash(o))
    case Ta.Of{+mk, +short} Ta.Yet{} +x:
      Empty.absurd({look(Ta.Of{mk, short}, Ta.Yet{}, seen(Ta.Of{mk, short}, x)) == Ta.val(Ta.Of{mk, short}, Ta.Yet{}, x) : Nat}, M.clash(o))
    case Ta.Of{+mk, +short} Ta.Did{} +x:
      Empty.absurd({look(Ta.Of{mk, short}, Ta.Did{}, seen(Ta.Of{mk, short}, x)) == Ta.val(Ta.Of{mk, short}, Ta.Did{}, x) : Nat}, M.clash(o))
    case Ta.Of{+mk, +short} Ta.Worth{} +x:
      Empty.absurd({look(Ta.Of{mk, short}, Ta.Worth{}, seen(Ta.Of{mk, short}, x)) == Ta.val(Ta.Of{mk, short}, Ta.Worth{}, x) : Nat}, M.clash(o))
    case Ta.Of{+mk, +short} Ta.Pot{b} C.Make{fresh, did, out, g, coal, steps, rest}:
      {==}
    case Ta.Of{+mk, +short} Ta.Pot{b} C.Drain{fresh, quick, side, due, s}:
      {==}
    case Ta.Of{+mk, +short} Ta.Pot{b} C.Head{fresh, item, quick, due, h}:
      {==}
    case Ta.Of{+mk, +short} Ta.Pot{b} C.Idle{fresh}:
      {==}
    case Ta.Of{+mk, +short} Ta.Pot{b} C.Link{fresh, item, n, odd, had, far}:
      {==}
    case Ta.Of{+mk, +short} Ta.Pot{b} C.Tail{fresh, item, n, r, h, from, froms}:
      {==}
    case Ta.Of{+mk, +short} Ta.Pot{b} C.Rest{}:
      {==}
    case Ta.Of{+mk, +short} Ta.Adds{b} C.Make{fresh, did, out, g, coal, steps, rest}:
      {==}
    case Ta.Of{+mk, +short} Ta.Adds{b} C.Drain{fresh, quick, side, due, s}:
      {==}
    case Ta.Of{+mk, +short} Ta.Adds{b} C.Head{fresh, item, quick, due, h}:
      {==}
    case Ta.Of{+mk, +short} Ta.Adds{b} C.Idle{fresh}:
      {==}
    case Ta.Of{+mk, +short} Ta.Adds{b} C.Link{fresh, item, n, odd, had, far}:
      {==}
    case Ta.Of{+mk, +short} Ta.Adds{b} C.Tail{fresh, item, n, r, h, from, froms}:
      {==}
    case Ta.Of{+mk, +short} Ta.Adds{b} C.Rest{}:
      {==}
    case Ta.Of{+mk, +short} Ta.Own{b} C.Make{fresh, did, out, g, coal, steps, rest}:
      {==}
    case Ta.Of{+mk, +short} Ta.Own{b} C.Drain{fresh, quick, side, due, s}:
      {==}
    case Ta.Of{+mk, +short} Ta.Own{b} C.Head{fresh, item, quick, due, h}:
      {==}
    case Ta.Of{+mk, +short} Ta.Own{b} C.Idle{fresh}:
      {==}
    case Ta.Of{+mk, +short} Ta.Own{b} C.Link{fresh, item, n, odd, had, far}:
      {==}
    case Ta.Of{+mk, +short} Ta.Own{b} C.Tail{fresh, item, n, r, h, from, froms}:
      {==}
    case Ta.Of{+mk, +short} Ta.Own{b} C.Rest{}:
      {==}
    case Ta.Of{+mk, +short} Ta.Waits{b} C.Make{fresh, did, out, g, coal, steps, rest}:
      {==}
    case Ta.Of{+mk, +short} Ta.Waits{b} C.Drain{fresh, quick, side, due, s}:
      {==}
    case Ta.Of{+mk, +short} Ta.Waits{b} C.Head{fresh, item, quick, due, h}:
      {==}
    case Ta.Of{+mk, +short} Ta.Waits{b} C.Idle{fresh}:
      {==}
    case Ta.Of{+mk, +short} Ta.Waits{b} C.Link{fresh, item, n, odd, had, far}:
      {==}
    case Ta.Of{+mk, +short} Ta.Waits{b} C.Tail{fresh, item, n, r, h, from, froms}:
      {==}
    case Ta.Of{+mk, +short} Ta.Waits{b} C.Rest{}:
      {==}

def seen_same(+q: Ta.Of, +k: Ta.Sel, +x: C.Spot, +y: C.Spot, +o: M.Yes(for_outlets(k)), +e: {seen(q, x) == seen(q, y) : C.Spot}) -> {Ta.val(q, k, x) == Ta.val(q, k, y) : Nat}:
  %seen_val(q, k, x, o) : {_ == Ta.val(q, k, y) : Nat}
  %seen_val(q, k, y, o) : {look(q, k, seen(q, x)) == _ : Nat}
  Equal.cong(C.Spot, Nat, z => look(q, k, z), seen(q, x), seen(q, y), e)

def open_other(+xs: +List<C.Spot>, +j: Nat, +b: Nat, +y: C.Spot, +ne: M.No(Nat.is_eq(j, b))) -> {Ta.open_in(List.set(&2, C.Spot, xs, j, y), b) == Ta.open_in(xs, b) : Nat}:
  Equal.cong(Maybe<&2, C.Spot>, Nat, z => Ta.s_of(z), List.get(&2, C.Spot, List.set(&2, C.Spot, xs, j, y), b), List.get(&2, C.Spot, xs, b), get_other(xs, j, b, y, ne))

def open_at(+xs: +List<C.Spot>, +j: Nat, +x: C.Spot, +y: C.Spot, +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}) ->
    {Ta.open_in(List.set(&2, C.Spot, xs, j, y), j) == Ta.s_of(Some{y}) : Nat}:
  Equal.cong(Maybe<&2, C.Spot>, Nat, z => Ta.s_of(z), List.get(&2, C.Spot, List.set(&2, C.Spot, xs, j, y), j), Some{y}, get_set(xs, j, x, y, e))

def open_same(q: Bool, +xs: +List<C.Spot>, +j: Nat, +b: Nat, +x: C.Spot, +y: C.Spot, +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}, +v: {Ta.s_of(Some{x}) == Ta.s_of(Some{y}) : Nat}, +is0: {Nat.is_eq(j, b) == q : Bool}) ->
    {Ta.open_in(List.set(&2, C.Spot, xs, j, y), b) == Ta.open_in(xs, b) : Nat}:
  match q:
    case False{}:
      open_other(xs, j, b, y, is0)
    case True{}:
      %A.eq_of_is_eq(j, b, is0) : {Ta.open_in(List.set(&2, C.Spot, xs, j, y), _) == Ta.open_in(xs, _) : Nat}
      Equal.trans(Nat, Ta.open_in(List.set(&2, C.Spot, xs, j, y), j), Ta.s_of(Some{y}), Ta.open_in(xs, j), open_at(xs, j, x, y, e),
        Equal.trans(Nat, Ta.s_of(Some{y}), Ta.s_of(Some{x}), Ta.open_in(xs, j), Equal.sym(Nat, Ta.s_of(Some{x}), Ta.s_of(Some{y}), v),
          Equal.cong(Maybe<&2, C.Spot>, Nat, z => Ta.s_of(z), Some{x}, List.get(&2, C.Spot, xs, j), Equal.sym(Maybe<&2, C.Spot>, List.get(&2, C.Spot, xs, j), Some{x}, e))))

def outlet_as(+q: Ta.Of, +xs: +List<C.Spot>, +ys: +List<C.Spot>, +b: Nat, +extra: Nat, +a: {Ta.sum(q, ys, Ta.Pot{b}) == Ta.sum(q, xs, Ta.Pot{b}) : Nat}, +c: {Ta.sum(q, ys, Ta.Adds{b}) == Ta.sum(q, xs, Ta.Adds{b}) : Nat}, +d: {Ta.sum(q, ys, Ta.Waits{b}) == Ta.sum(q, xs, Ta.Waits{b}) : Nat},
  +f: {Ta.open_in(ys, b) == Ta.open_in(xs, b) : Nat}, +h: Ta.Outlet(q, xs, b, extra)) -> Ta.Outlet(q, ys, b, extra):
  %Equal.sym(Nat, Ta.sum(q, ys, Ta.Pot{b}), Ta.sum(q, xs, Ta.Pot{b}), a) : M.Both(T.Le(Nat.add(Nat.add(_, Ta.sum(q, ys, Ta.Adds{b})), Nat.mul(Ta.pace_of(q), Ta.open_in(ys, b))), Nat.add(Ta.limit_of(q), extra)), St.OneOf(T.Le(1n, Ta.open_in(ys, b)), {Ta.sum(q, ys, Ta.Waits{b}) == 0n : Nat}))
  %Equal.sym(Nat, Ta.sum(q, ys, Ta.Adds{b}), Ta.sum(q, xs, Ta.Adds{b}), c) : M.Both(T.Le(Nat.add(Nat.add(Ta.sum(q, xs, Ta.Pot{b}), _), Nat.mul(Ta.pace_of(q), Ta.open_in(ys, b))), Nat.add(Ta.limit_of(q), extra)), St.OneOf(T.Le(1n, Ta.open_in(ys, b)), {Ta.sum(q, ys, Ta.Waits{b}) == 0n : Nat}))
  %Equal.sym(Nat, Ta.sum(q, ys, Ta.Waits{b}), Ta.sum(q, xs, Ta.Waits{b}), d) : M.Both(T.Le(Nat.add(Nat.add(Ta.sum(q, xs, Ta.Pot{b}), Ta.sum(q, xs, Ta.Adds{b})), Nat.mul(Ta.pace_of(q), Ta.open_in(ys, b))), Nat.add(Ta.limit_of(q), extra)), St.OneOf(T.Le(1n, Ta.open_in(ys, b)), {_ == 0n : Nat}))
  %Equal.sym(Nat, Ta.open_in(ys, b), Ta.open_in(xs, b), f) : M.Both(T.Le(Nat.add(Nat.add(Ta.sum(q, xs, Ta.Pot{b}), Ta.sum(q, xs, Ta.Adds{b})), Nat.mul(Ta.pace_of(q), _)), Nat.add(Ta.limit_of(q), extra)), St.OneOf(T.Le(1n, _), {Ta.sum(q, xs, Ta.Waits{b}) == 0n : Nat}))
  h

# A belt moves, or a smelter gets coal or sand.
law owes_same:
  for +q: Ta.Of
  for bs: +List<Nat>
  for +xs: +List<C.Spot>
  for +own: Nat
  for +extra: Nat
  for +j: Nat
  for +x: C.Spot
  for +y: C.Spot
  for +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}
  for +v: {seen(q, x) == seen(q, y) : C.Spot}
  for +h: Ta.Owes(q, bs, xs, own, extra)
  Ta.Owes(q, bs, List.set(&2, C.Spot, xs, j, y), own, extra)

def s_same(+q: Ta.Of, +x: C.Spot, +y: C.Spot, +v: {seen(q, x) == seen(q, y) : C.Spot}) -> {Ta.s_of(Some{x}) == Ta.s_of(Some{y}) : Nat}:
  %seen_s(q, x) : {_ == Ta.s_of(Some{y}) : Nat}
  %seen_s(q, y) : {Ta.s_of(Some{seen(q, x)}) == _ : Nat}
  Equal.cong(C.Spot, Nat, z => Ta.s_of(Some{z}), seen(q, x), seen(q, y), v)

def owes_same(q, bs, xs, own, extra, j, x, y, e, v, h):
  match bs:
    case Nil{}:
      Unit{}
    case Con{+b, +r}:
      (a, c) = h
      (outlet_as(q, xs, List.set(&2, C.Spot, xs, j, y), b, C.when(Nat.is_eq(own, b), extra),
          sum_same(q, xs, j, Ta.Pot{b}, x, y, e, seen_same(q, Ta.Pot{b}, x, y, {==}, v)), sum_same(q, xs, j, Ta.Adds{b}, x, y, e, seen_same(q, Ta.Adds{b}, x, y, {==}, v)), sum_same(q, xs, j, Ta.Waits{b}, x, y, e, seen_same(q, Ta.Waits{b}, x, y, {==}, v)),
          open_same(Nat.is_eq(j, b), xs, j, b, x, y, e, s_same(q, x, y, v), {==}), a),
        owes_same(q, r, xs, own, extra, j, x, y, e, v, c))

def told_seen(+q: Ta.Of, x: C.Spot) -> {Tz.told(seen(q, x)) == Tz.told(x) : C.Spot}:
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

def told_same(+q: Ta.Of, +x: C.Spot, +y: C.Spot, +v: {seen(q, x) == seen(q, y) : C.Spot}) -> {Tz.told(x) == Tz.told(y) : C.Spot}:
  %told_seen(q, x) : {_ == Tz.told(y) : C.Spot}
  %told_seen(q, y) : {Tz.told(seen(q, x)) == _ : C.Spot}
  Equal.cong(C.Spot, C.Spot, z => Tz.told(z), seen(q, x), seen(q, y), v)

law outlets_same:
  for +q: Ta.Of
  for +bs: +List<Nat>
  for +xs: +List<C.Spot>
  for +own: Nat
  for +extra: Nat
  for +j: Nat
  for +x: C.Spot
  for +y: C.Spot
  for +e: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}
  for +v: {seen(q, x) == seen(q, y) : C.Spot}
  for h: Ta.Outlets(q, bs, xs, own, extra)
  Ta.Outlets(q, bs, List.set(&2, C.Spot, xs, j, y), own, extra)

def outlets_same(q, bs, xs, own, extra, j, x, y, e, v, h):
  (a, c) = h
  (owes_same(q, bs, xs, own, extra, j, x, y, e, v, a), Tz.ties_same(xs, j, x, y, e, told_same(q, x, y, v), c))
