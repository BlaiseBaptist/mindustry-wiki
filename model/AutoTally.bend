import Base
import ./Arith.bend as A
import ./AutoLine.bend as Li
import ./AutoSpot.bend as Sp
import ./AutoSums.bend as Su
import ./AutoTies.bend as Tz
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The books of a print: sums over its spots, and the limit on what waits in
# front of an outlet. An outlet never owes its smelters more than 1760 / 40 ticks.

# InLine: what an item's line and all smelters hold of it, in steps times m, with
# the steps still to do and the credit. Yet: smelters still to be updated.
# Did: smelters that worked. Worth: steps done for silicon that is still here.
# For the outlet b: Pot: the silicon its smelters hold. Adds: what those still
# to be updated can add. Own: the same for all of them. Waits: silicon that waits
# in smelters whose update is done.
type Sel is Data:
  InLine{item: M.Item, m: Nat}
  Yet{}
  Did{}
  Worth{}
  Pot{b: Nat}
  Adds{b: Nat}
  Own{b: Nat}
  Waits{b: Nat}

def amount(item: M.Item, coal: Nat, sand: Nat) -> Nat:
  match item:
    case M.Coal{}:
      coal
    case M.Sand{}:
      sand
    case M.Silicon{}:
      0n

def when(b: Bool, n: Nat) -> Nat:
  match b:
    case True{}:
      n
    case False{}:
      0n

# In steps of a craft.
def held(+item: M.Item, +coal: Nat, +sand: Nat, +rest: Nat) -> Nat:
  Nat.add(Nat.mul(Sp.worth(item), amount(item, coal, sand)), 1n+rest)

def pot(+g: Nat, +made: Nat, +steps: Nat) -> Nat:
  Nat.mul(Nat.mul(5n, g), Nat.add(Nat.mul(40n, made), steps))

def val(k: Sel, x: Sp.Spot) -> Nat:
  match k x:
    case InLine{+item, +m} Sp.Melt{fresh, did, out, +g, +coal, +sand, +made, +steps, +rest}:
      Nat.mul(m, held(item, coal, sand, rest))
    case InLine{item, +m} Sp.Head{fresh, +it, quick, due, h}:
      when(M.same_item(it, item), Nat.add(Nat.mul(Nat.mul(m, Sp.worth(it)), Dr.many(due)), h))
    case InLine{item, +m} Sp.Link{fresh, +it, +n, odd, had, far}:
      when(M.same_item(it, item), Nat.mul(Nat.mul(m, Sp.worth(it)), n))
    case InLine{item, +m} Sp.Tail{fresh, +it, +n, r, h, from}:
      when(M.same_item(it, item), Nat.add(Nat.mul(Nat.mul(m, Sp.worth(it)), n), h))
    case Yet{} Sp.Melt{fresh, did, out, +g, +coal, +sand, +made, +steps, +rest}:
      M.ones(fresh)
    case Did{} Sp.Melt{fresh, did, out, +g, +coal, +sand, +made, +steps, +rest}:
      M.ones(did)
    case Worth{} Sp.Melt{fresh, did, out, +g, +coal, +sand, +made, +steps, +rest}:
      Nat.add(Nat.mul(40n, made), steps)
    case Worth{} Sp.Drain{fresh, quick, side, due, s}:
      Nat.mul(40n, Dr.many(due))
    case Pot{b} Sp.Melt{fresh, did, out, +g, +coal, +sand, +made, +steps, +rest}:
      when(Nat.is_eq(out, b), pot(g, made, steps))
    case Adds{b} Sp.Melt{fresh, did, out, +g, +coal, +sand, +made, +steps, +rest}:
      when(Nat.is_eq(out, b), when(fresh, Nat.mul(5n, g)))
    case Own{b} Sp.Melt{fresh, did, out, +g, +coal, +sand, +made, +steps, +rest}:
      when(Nat.is_eq(out, b), Nat.mul(5n, g))
    case Waits{b} Sp.Melt{fresh, did, out, +g, +coal, +sand, +made, +steps, +rest}:
      when(Nat.is_eq(out, b), when(Bool.not(fresh), made))
    case _ _:
      0n

def sum(xs: +List<Sp.Spot>, +k: Sel) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, r}:
      Nat.add(val(k, x), sum(r, k))

law sum_set:
  for xs: +List<Sp.Spot>
  for j: Nat
  for +k: Sel
  for +x: Sp.Spot
  for +y: Sp.Spot
  for +e: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}
  {Nat.add(sum(List.set(&2, Sp.Spot, xs, j, y), k), val(k, x)) == Nat.add(sum(xs, k), val(k, y)) : Nat}

def sum_set(xs, j, k, x, y, e):
  match xs j:
    case Nil{} +i:
      Empty.absurd({Nat.add(0n, val(k, x)) == Nat.add(0n, val(k, y)) : Nat}, Su.none_no(~Sp.Spot, x, e))
    case Con{+h, +r} 0n:
      %Su.some_is(~Sp.Spot, h, x, e) : {Nat.add(Nat.add(val(k, y), sum(r, k)), val(k, _)) == Nat.add(Nat.add(val(k, h), sum(r, k)), val(k, y)) : Nat}
      Su.turned(val(k, y), sum(r, k), val(k, h))
    case Con{+h, +r} 1n++i:
      Su.deeper(val(k, h), sum(List.set(&2, Sp.Spot, r, i, y), k), val(k, x), sum(r, k), val(k, y), sum_set(r, i, k, x, y, e))

# The two directions of it.
def sum_up(+xs: +List<Sp.Spot>, +j: Nat, +k: Sel, +x: Sp.Spot, +y: Sp.Spot, +e: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}) ->
    T.Le(Nat.add(sum(List.set(&2, Sp.Spot, xs, j, y), k), val(k, x)), Nat.add(sum(xs, k), val(k, y))):
  A.le_of_eq(Nat.add(sum(List.set(&2, Sp.Spot, xs, j, y), k), val(k, x)), Nat.add(sum(xs, k), val(k, y)), sum_set(xs, j, k, x, y, e))

def sum_dn(+xs: +List<Sp.Spot>, +j: Nat, +k: Sel, +x: Sp.Spot, +y: Sp.Spot, +e: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}) ->
    T.Le(Nat.add(sum(xs, k), val(k, y)), Nat.add(sum(List.set(&2, Sp.Spot, xs, j, y), k), val(k, x))):
  A.le_of_eq(Nat.add(sum(xs, k), val(k, y)), Nat.add(sum(List.set(&2, Sp.Spot, xs, j, y), k), val(k, x)),
    Equal.sym(Nat, Nat.add(sum(List.set(&2, Sp.Spot, xs, j, y), k), val(k, x)), Nat.add(sum(xs, k), val(k, y)), sum_set(xs, j, k, x, y, e)))

def drop_same(+a: Nat, +b: Nat, +c: Nat, e: {Nat.add(a, c) == Nat.add(b, c) : Nat}) -> {a == b : Nat}:
  A.add_cancel_l(c, a, b, Equal.trans(Nat, Nat.add(c, a), Nat.add(a, c), Nat.add(c, b), A.add_comm(c, a), Equal.trans(Nat, Nat.add(a, c), Nat.add(b, c), Nat.add(c, b), e, A.add_comm(b, c))))

# A change the sum doesn't see.
def sum_same(+xs: +List<Sp.Spot>, +j: Nat, +k: Sel, +x: Sp.Spot, +y: Sp.Spot, +e: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +v: {val(k, x) == val(k, y) : Nat}) ->
    {sum(List.set(&2, Sp.Spot, xs, j, y), k) == sum(xs, k) : Nat}:
  drop_same(sum(List.set(&2, Sp.Spot, xs, j, y), k), sum(xs, k), val(k, x), (%Equal.sym(Nat, val(k, x), val(k, y), v) : {Nat.add(sum(List.set(&2, Sp.Spot, xs, j, y), k), val(k, x)) == Nat.add(sum(xs, k), _) : Nat}
    sum_set(xs, j, k, x, y, e)))

# ---- Outlets ----

def s_of(x: Maybe<&2, Sp.Spot>) -> Nat:
  match x:
    case Some{Sp.Drain{fresh, quick, side, due, s}}:
      s
    case o:
      0n

def open_in(+xs: +List<Sp.Spot>, +b: Nat) -> Nat:
  s_of(List.get(&2, Sp.Spot, xs, b))

# extra: what a smelter gave to b in the update under way.
def Outlet(+xs: +List<Sp.Spot>, +b: Nat, +extra: Nat) -> Data:
  M.Both(T.Le(Nat.add(Nat.add(sum(xs, Pot{b}), sum(xs, Adds{b})), Nat.mul(40n, open_in(xs, b))), Nat.add(1760n, extra)),
    St.OneOf(T.Le(1n, open_in(xs, b)), {sum(xs, Waits{b}) == 0n : Nat}))

# own: the outlet with the extra.
def Owes(bs: +List<Nat>, +xs: +List<Sp.Spot>, +own: Nat, +extra: Nat) -> Data:
  match bs:
    case Nil{}:
      Unit
    case Con{+b, r}:
      M.Both(Outlet(xs, b, when(Nat.is_eq(own, b), extra)), Owes(r, xs, own, extra))

# The outlets, and that every phase conveyor is in step with its end.
def Outlets(+bs: +List<Nat>, +xs: +List<Sp.Spot>, +own: Nat, +extra: Nat) -> Data:
  M.Both(Owes(bs, xs, own, extra), Sp.Ties(xs, xs, 0n))

# What the outlets see of a spot.
def seen(x: Sp.Spot) -> Sp.Spot:
  match x:
    case Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}:
      Sp.Melt{fresh, False{}, out, g, 0n, 0n, made, steps, 0n}
    case Sp.Drain{fresh, quick, side, due, s}:
      Sp.Drain{False{}, False{}, False{}, Dr.D0{}, s}
    case Sp.Link{fresh, item, n, odd, had, far}:
      Sp.Link{fresh, item, n, odd, had, far}
    case Sp.Tail{fresh, item, n, r, h, from}:
      Sp.Tail{fresh, item, n, r, h, from}
    case o:
      Sp.Rest{}

def get_set(+xs: +List<Sp.Spot>, +j: Nat, +x: Sp.Spot, +y: Sp.Spot, +e: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}) ->
    {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, j, y), j) == Some{y} : Maybe<&2, Sp.Spot>}:
  Tz.get_set(xs, j, x, y, e)

def get_other(+xs: +List<Sp.Spot>, +j: Nat, +b: Nat, +y: Sp.Spot, +ne: M.No(Nat.is_eq(j, b))) ->
    {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, j, y), b) == List.get(&2, Sp.Spot, xs, b) : Maybe<&2, Sp.Spot>}:
  Tz.get_other(xs, j, b, y, ne)

def seen_s(x: Sp.Spot) -> {s_of(Some{seen(x)}) == s_of(Some{x}) : Nat}:
  match x:
    case Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}:
      {==}
    case Sp.Drain{fresh, quick, side, due, s}:
      {==}
    case Sp.Head{fresh, item, quick, due, h}:
      {==}
    case Sp.Idle{fresh}:
      {==}
    case Sp.Link{fresh, item, n, odd, had, far}:
      {==}
    case Sp.Tail{fresh, item, n, r, h, from}:
      {==}
    case Sp.Rest{}:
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

def seen_val(k: Sel, x: Sp.Spot, +o: M.Yes(for_outlets(k))) -> {val(k, seen(x)) == val(k, x) : Nat}:
  match k x:
    case InLine{i, m} +x:
      Empty.absurd({val(InLine{i, m}, seen(x)) == val(InLine{i, m}, x) : Nat}, M.clash(o))
    case Yet{} +x:
      Empty.absurd({val(Yet{}, seen(x)) == val(Yet{}, x) : Nat}, M.clash(o))
    case Did{} +x:
      Empty.absurd({val(Did{}, seen(x)) == val(Did{}, x) : Nat}, M.clash(o))
    case Worth{} +x:
      Empty.absurd({val(Worth{}, seen(x)) == val(Worth{}, x) : Nat}, M.clash(o))
    case Pot{b} Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}:
      {==}
    case Pot{b} Sp.Drain{fresh, quick, side, due, s}:
      {==}
    case Pot{b} Sp.Head{fresh, item, quick, due, h}:
      {==}
    case Pot{b} Sp.Idle{fresh}:
      {==}
    case Pot{b} Sp.Link{fresh, item, n, odd, had, far}:
      {==}
    case Pot{b} Sp.Tail{fresh, item, n, r, h, from}:
      {==}
    case Pot{b} Sp.Rest{}:
      {==}
    case Adds{b} Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}:
      {==}
    case Adds{b} Sp.Drain{fresh, quick, side, due, s}:
      {==}
    case Adds{b} Sp.Head{fresh, item, quick, due, h}:
      {==}
    case Adds{b} Sp.Idle{fresh}:
      {==}
    case Adds{b} Sp.Link{fresh, item, n, odd, had, far}:
      {==}
    case Adds{b} Sp.Tail{fresh, item, n, r, h, from}:
      {==}
    case Adds{b} Sp.Rest{}:
      {==}
    case Own{b} Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}:
      {==}
    case Own{b} Sp.Drain{fresh, quick, side, due, s}:
      {==}
    case Own{b} Sp.Head{fresh, item, quick, due, h}:
      {==}
    case Own{b} Sp.Idle{fresh}:
      {==}
    case Own{b} Sp.Link{fresh, item, n, odd, had, far}:
      {==}
    case Own{b} Sp.Tail{fresh, item, n, r, h, from}:
      {==}
    case Own{b} Sp.Rest{}:
      {==}
    case Waits{b} Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}:
      {==}
    case Waits{b} Sp.Drain{fresh, quick, side, due, s}:
      {==}
    case Waits{b} Sp.Head{fresh, item, quick, due, h}:
      {==}
    case Waits{b} Sp.Idle{fresh}:
      {==}
    case Waits{b} Sp.Link{fresh, item, n, odd, had, far}:
      {==}
    case Waits{b} Sp.Tail{fresh, item, n, r, h, from}:
      {==}
    case Waits{b} Sp.Rest{}:
      {==}

def seen_same(+k: Sel, +x: Sp.Spot, +y: Sp.Spot, +o: M.Yes(for_outlets(k)), +e: {seen(x) == seen(y) : Sp.Spot}) -> {val(k, x) == val(k, y) : Nat}:
  %seen_val(k, x, o) : {_ == val(k, y) : Nat}
  %seen_val(k, y, o) : {val(k, seen(x)) == _ : Nat}
  Equal.cong(Sp.Spot, Nat, z => val(k, z), seen(x), seen(y), e)

def open_other(+xs: +List<Sp.Spot>, +j: Nat, +b: Nat, +y: Sp.Spot, +ne: M.No(Nat.is_eq(j, b))) -> {open_in(List.set(&2, Sp.Spot, xs, j, y), b) == open_in(xs, b) : Nat}:
  Equal.cong(Maybe<&2, Sp.Spot>, Nat, z => s_of(z), List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, j, y), b), List.get(&2, Sp.Spot, xs, b), get_other(xs, j, b, y, ne))

def open_at(+xs: +List<Sp.Spot>, +j: Nat, +x: Sp.Spot, +y: Sp.Spot, +e: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}) ->
    {open_in(List.set(&2, Sp.Spot, xs, j, y), j) == s_of(Some{y}) : Nat}:
  Equal.cong(Maybe<&2, Sp.Spot>, Nat, z => s_of(z), List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, j, y), j), Some{y}, get_set(xs, j, x, y, e))

def open_same(q: Bool, +xs: +List<Sp.Spot>, +j: Nat, +b: Nat, +x: Sp.Spot, +y: Sp.Spot, +e: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +v: {s_of(Some{x}) == s_of(Some{y}) : Nat}, +is0: {Nat.is_eq(j, b) == q : Bool}) ->
    {open_in(List.set(&2, Sp.Spot, xs, j, y), b) == open_in(xs, b) : Nat}:
  match q:
    case False{}:
      open_other(xs, j, b, y, is0)
    case True{}:
      %A.eq_of_is_eq(j, b, is0) : {open_in(List.set(&2, Sp.Spot, xs, j, y), _) == open_in(xs, _) : Nat}
      Equal.trans(Nat, open_in(List.set(&2, Sp.Spot, xs, j, y), j), s_of(Some{y}), open_in(xs, j), open_at(xs, j, x, y, e),
        Equal.trans(Nat, s_of(Some{y}), s_of(Some{x}), open_in(xs, j), Equal.sym(Nat, s_of(Some{x}), s_of(Some{y}), v),
          Equal.cong(Maybe<&2, Sp.Spot>, Nat, z => s_of(z), Some{x}, List.get(&2, Sp.Spot, xs, j), Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, xs, j), Some{x}, e))))

def outlet_as(+xs: +List<Sp.Spot>, +ys: +List<Sp.Spot>, +b: Nat, +extra: Nat, +a: {sum(ys, Pot{b}) == sum(xs, Pot{b}) : Nat}, +c: {sum(ys, Adds{b}) == sum(xs, Adds{b}) : Nat}, +d: {sum(ys, Waits{b}) == sum(xs, Waits{b}) : Nat},
  +f: {open_in(ys, b) == open_in(xs, b) : Nat}, +h: Outlet(xs, b, extra)) -> Outlet(ys, b, extra):
  %Equal.sym(Nat, sum(ys, Pot{b}), sum(xs, Pot{b}), a) : M.Both(T.Le(Nat.add(Nat.add(_, sum(ys, Adds{b})), Nat.mul(40n, open_in(ys, b))), Nat.add(1760n, extra)), St.OneOf(T.Le(1n, open_in(ys, b)), {sum(ys, Waits{b}) == 0n : Nat}))
  %Equal.sym(Nat, sum(ys, Adds{b}), sum(xs, Adds{b}), c) : M.Both(T.Le(Nat.add(Nat.add(sum(xs, Pot{b}), _), Nat.mul(40n, open_in(ys, b))), Nat.add(1760n, extra)), St.OneOf(T.Le(1n, open_in(ys, b)), {sum(ys, Waits{b}) == 0n : Nat}))
  %Equal.sym(Nat, sum(ys, Waits{b}), sum(xs, Waits{b}), d) : M.Both(T.Le(Nat.add(Nat.add(sum(xs, Pot{b}), sum(xs, Adds{b})), Nat.mul(40n, open_in(ys, b))), Nat.add(1760n, extra)), St.OneOf(T.Le(1n, open_in(ys, b)), {_ == 0n : Nat}))
  %Equal.sym(Nat, open_in(ys, b), open_in(xs, b), f) : M.Both(T.Le(Nat.add(Nat.add(sum(xs, Pot{b}), sum(xs, Adds{b})), Nat.mul(40n, _)), Nat.add(1760n, extra)), St.OneOf(T.Le(1n, _), {sum(xs, Waits{b}) == 0n : Nat}))
  h

# A belt moves, or a smelter gets coal or sand.
law owes_same:
  for bs: +List<Nat>
  for +xs: +List<Sp.Spot>
  for +own: Nat
  for +extra: Nat
  for +j: Nat
  for +x: Sp.Spot
  for +y: Sp.Spot
  for +e: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}
  for +v: {seen(x) == seen(y) : Sp.Spot}
  for +h: Owes(bs, xs, own, extra)
  Owes(bs, List.set(&2, Sp.Spot, xs, j, y), own, extra)

def s_same(+x: Sp.Spot, +y: Sp.Spot, +v: {seen(x) == seen(y) : Sp.Spot}) -> {s_of(Some{x}) == s_of(Some{y}) : Nat}:
  %seen_s(x) : {_ == s_of(Some{y}) : Nat}
  %seen_s(y) : {s_of(Some{seen(x)}) == _ : Nat}
  Equal.cong(Sp.Spot, Nat, z => s_of(Some{z}), seen(x), seen(y), v)

def owes_same(bs, xs, own, extra, j, x, y, e, v, h):
  match bs:
    case Nil{}:
      Unit{}
    case Con{+b, +r}:
      (a, c) = h
      (outlet_as(xs, List.set(&2, Sp.Spot, xs, j, y), b, when(Nat.is_eq(own, b), extra),
          sum_same(xs, j, Pot{b}, x, y, e, seen_same(Pot{b}, x, y, {==}, v)), sum_same(xs, j, Adds{b}, x, y, e, seen_same(Adds{b}, x, y, {==}, v)), sum_same(xs, j, Waits{b}, x, y, e, seen_same(Waits{b}, x, y, {==}, v)),
          open_same(Nat.is_eq(j, b), xs, j, b, x, y, e, s_same(x, y, v), {==}), a),
        owes_same(r, xs, own, extra, j, x, y, e, v, c))

def told_seen(x: Sp.Spot) -> {Tz.told(seen(x)) == Tz.told(x) : Sp.Spot}:
  match x:
    case Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}:
      {==}
    case Sp.Drain{fresh, quick, side, due, s}:
      {==}
    case Sp.Head{fresh, item, quick, due, h}:
      {==}
    case Sp.Link{fresh, item, n, odd, had, far}:
      {==}
    case Sp.Tail{fresh, item, n, r, h, from}:
      {==}
    case Sp.Idle{fresh}:
      {==}
    case Sp.Rest{}:
      {==}

def told_same(+x: Sp.Spot, +y: Sp.Spot, +v: {seen(x) == seen(y) : Sp.Spot}) -> {Tz.told(x) == Tz.told(y) : Sp.Spot}:
  %told_seen(x) : {_ == Tz.told(y) : Sp.Spot}
  %told_seen(y) : {Tz.told(seen(x)) == _ : Sp.Spot}
  Equal.cong(Sp.Spot, Sp.Spot, z => Tz.told(z), seen(x), seen(y), v)

law outlets_same:
  for +bs: +List<Nat>
  for +xs: +List<Sp.Spot>
  for +own: Nat
  for +extra: Nat
  for +j: Nat
  for +x: Sp.Spot
  for +y: Sp.Spot
  for +e: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}
  for +v: {seen(x) == seen(y) : Sp.Spot}
  for h: Outlets(bs, xs, own, extra)
  Outlets(bs, List.set(&2, Sp.Spot, xs, j, y), own, extra)

def outlets_same(bs, xs, own, extra, j, x, y, e, v, h):
  (a, c) = h
  (owes_same(bs, xs, own, extra, j, x, y, e, v, a), Tz.ties_same(xs, j, x, y, e, told_same(x, y, v), c))
