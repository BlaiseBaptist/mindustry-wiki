import Base
import ./Arith.bend as A
import ./AutoPlan.bend as Pl
import ./AutoSpot.bend as Sp
import ./AutoSums.bend as Su
import ./AutoTally.bend as Ta
import ./AutoTie.bend as Ti
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# Two lists of spots that differ only where one item's line begins.

def lane(x: Sp.Spot) -> Maybe<&2, M.Item>:
  match x:
    case Sp.Head{fresh, item, quick, due, h}:
      Some{item}
    case Sp.Link{fresh, item, n, odd, had, far}:
      Some{item}
    case Sp.Tail{fresh, item, n, r, h, from}:
      Some{item}
    case o:
      None{}

def Alike(+item: M.Item, +x: Sp.Spot, +y: Sp.Spot) -> Data:
  St.OneOf({x == y : Sp.Spot}, M.Both({lane(x) == Some{item} : Maybe<&2, M.Item>}, {lane(y) == Some{item} : Maybe<&2, M.Item>}))

def Kin(+item: M.Item, xs: +List<Sp.Spot>, ys: +List<Sp.Spot>) -> Data:
  match xs ys:
    case Nil{} Nil{}:
      Unit
    case Con{+x, xr} Con{+y, yr}:
      M.Both(Alike(item, x, y), Kin(item, xr, yr))
    case _ _:
      Empty

def kin_same(+item: M.Item, xs: +List<Sp.Spot>) -> Kin(item, xs, xs):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (Inl{{==}}, kin_same(item, r))

def kin_set(+item: M.Item, xs: +List<Sp.Spot>, j: Nat, +x: Sp.Spot, +y: Sp.Spot, +get: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +lx: {lane(x) == Some{item} : Maybe<&2, M.Item>}, +ly: {lane(y) == Some{item} : Maybe<&2, M.Item>}) -> Kin(item, xs, List.set(&2, Sp.Spot, xs, j, y)):
  match xs j:
    case Nil{} i:
      Unit{}
    case Con{+a, +r} 0n:
      (Inr{((%Equal.sym(Sp.Spot, a, x, Su.some_is(~Sp.Spot, a, x, get)) : {lane(_) == Some{item} : Maybe<&2, M.Item>}
        lx), ly)}, kin_same(item, r))
    case Con{+a, +r} 1n++i:
      (Inl{{==}}, kin_set(item, r, i, x, y, get, lx, ly))

def alike_trans(+item: M.Item, +x: Sp.Spot, +y: Sp.Spot, +z: Sp.Spot, a: Alike(item, x, y), b: Alike(item, y, z)) -> Alike(item, x, z):
  match a b:
    case Inl{+e} Inl{+f}:
      Inl{Equal.trans(Sp.Spot, x, y, z, e, f)}
    case Inl{+e} Inr{+f}:
      Inr{((%Equal.sym(Sp.Spot, x, y, e) : {lane(_) == Some{item} : Maybe<&2, M.Item>}
        M.fst({lane(y) == Some{item} : Maybe<&2, M.Item>}, {lane(z) == Some{item} : Maybe<&2, M.Item>}, f)), M.snd({lane(y) == Some{item} : Maybe<&2, M.Item>}, {lane(z) == Some{item} : Maybe<&2, M.Item>}, f))}
    case Inr{+e} Inl{+f}:
      Inr{(M.fst({lane(x) == Some{item} : Maybe<&2, M.Item>}, {lane(y) == Some{item} : Maybe<&2, M.Item>}, e), (%f : {lane(_) == Some{item} : Maybe<&2, M.Item>}
        M.snd({lane(x) == Some{item} : Maybe<&2, M.Item>}, {lane(y) == Some{item} : Maybe<&2, M.Item>}, e)))}
    case Inr{+e} Inr{+f}:
      Inr{(M.fst({lane(x) == Some{item} : Maybe<&2, M.Item>}, {lane(y) == Some{item} : Maybe<&2, M.Item>}, e), M.snd({lane(y) == Some{item} : Maybe<&2, M.Item>}, {lane(z) == Some{item} : Maybe<&2, M.Item>}, f))}

def kin_trans(+item: M.Item, xs: +List<Sp.Spot>, ys: +List<Sp.Spot>, zs: +List<Sp.Spot>, a: Kin(item, xs, ys), b: Kin(item, ys, zs)) -> Kin(item, xs, zs):
  match xs ys zs:
    case Nil{} Nil{} Nil{}:
      Unit{}
    case Nil{} Nil{} Con{+z, +zr}:
      Empty.absurd(Kin(item, Nil{}, z <> zr), b)
    case Nil{} Con{+y, +yr} Nil{}:
      Empty.absurd(Kin(item, Nil{}, Nil{}), a)
    case Nil{} Con{+y, +yr} Con{+z, +zr}:
      Empty.absurd(Kin(item, Nil{}, z <> zr), a)
    case Con{+x, +xr} Nil{} Nil{}:
      Empty.absurd(Kin(item, x <> xr, Nil{}), a)
    case Con{+x, +xr} Nil{} Con{+z, +zr}:
      Empty.absurd(Kin(item, x <> xr, z <> zr), a)
    case Con{+x, +xr} Con{+y, +yr} Nil{}:
      Empty.absurd(Kin(item, x <> xr, Nil{}), b)
    case Con{+x, +xr} Con{+y, +yr} Con{+z, +zr}:
      (a1, a2) = a
      (b1, b2) = b
      (alike_trans(item, x, y, z, a1, b1), kin_trans(item, xr, yr, zr, a2, b2))

# ---- The other sums stay ----

# k counts nothing at the start of the item's line.
def minor(k: Ta.Sel, +item: M.Item) -> Bool:
  match k:
    case Ta.InLine{it, m}:
      Bool.not(M.same_item(item, it))
    case o:
      True{}

def some_item(+a: M.Item, +b: M.Item, +e: {Some{a} == Some{b} : Maybe<&2, M.Item>}) -> {a == b : M.Item}:
  Su.some_is(~M.Item, a, b, e)

def is_lane(x: Maybe<&2, M.Item>) -> Bool:
  match x:
    case Some{i}:
      True{}
    case None{}:
      False{}

def no_lane(+item: M.Item, +e: {None{} == Some{item} : Maybe<&2, M.Item>}) -> Empty:
  M.clash(Equal.cong(Maybe<&2, M.Item>, Bool, y => is_lane(y), None{}, Some{item}, e))

def none_by(b: Bool, +n: Nat, +ok: M.Yes(Bool.not(b))) -> {Ta.when(b, n) == 0n : Nat}:
  match b:
    case True{}:
      Empty.absurd({Ta.when(True{}, n) == 0n : Nat}, M.clash(ok))
    case False{}:
      {==}

def none_when(+it: M.Item, +item: M.Item, +i2: M.Item, +n: Nat, +e: {it == item : M.Item}, +ok: M.Yes(Bool.not(M.same_item(item, i2)))) -> {Ta.when(M.same_item(it, i2), n) == 0n : Nat}:
  %Equal.sym(M.Item, it, item, e) : {Ta.when(M.same_item(_, i2), n) == 0n : Nat}
  none_by(M.same_item(item, i2), n, ok)

def head_none(k: Ta.Sel, +fresh: Bool, +it: M.Item, +quick: Bool, +due: Dr.Due, +hh: Nat, +item: M.Item, +ok: M.Yes(minor(k, item)), +e: {it == item : M.Item}) -> {Ta.val(k, Sp.Head{fresh, it, quick, due, hh}) == 0n : Nat}:
  match k:
    case Ta.InLine{+i2, +m2}:
      none_when(it, item, i2, Nat.add(Nat.mul(Nat.mul(m2, Sp.worth(it)), Dr.many(due)), hh), e, ok)
    case Ta.Yet{}:
      {==}
    case Ta.Did{}:
      {==}
    case Ta.Worth{}:
      {==}
    case Ta.Pot{+b2}:
      {==}
    case Ta.Adds{+b2}:
      {==}
    case Ta.Own{+b2}:
      {==}
    case Ta.Waits{+b2}:
      {==}

def link_none(k: Ta.Sel, +fresh: Bool, +it: M.Item, +k2: Nat, +odd: Bool, +had: Bool, +far: Nat, +item: M.Item, +ok: M.Yes(minor(k, item)), +e: {it == item : M.Item}) -> {Ta.val(k, Sp.Link{fresh, it, k2, odd, had, far}) == 0n : Nat}:
  match k:
    case Ta.InLine{+i2, +m2}:
      none_when(it, item, i2, Nat.mul(Nat.mul(m2, Sp.worth(it)), k2), e, ok)
    case Ta.Yet{}:
      {==}
    case Ta.Did{}:
      {==}
    case Ta.Worth{}:
      {==}
    case Ta.Pot{+b2}:
      {==}
    case Ta.Adds{+b2}:
      {==}
    case Ta.Own{+b2}:
      {==}
    case Ta.Waits{+b2}:
      {==}

def tail_none(k: Ta.Sel, +fresh: Bool, +it: M.Item, +k2: Nat, +r2: Nat, +h2: Nat, +from: Nat, +item: M.Item, +ok: M.Yes(minor(k, item)), +e: {it == item : M.Item}) -> {Ta.val(k, Sp.Tail{fresh, it, k2, r2, h2, from}) == 0n : Nat}:
  match k:
    case Ta.InLine{+i2, +m2}:
      none_when(it, item, i2, Nat.add(Nat.mul(Nat.mul(m2, Sp.worth(it)), k2), h2), e, ok)
    case Ta.Yet{}:
      {==}
    case Ta.Did{}:
      {==}
    case Ta.Worth{}:
      {==}
    case Ta.Pot{+b2}:
      {==}
    case Ta.Adds{+b2}:
      {==}
    case Ta.Own{+b2}:
      {==}
    case Ta.Waits{+b2}:
      {==}

def lane_none(x: Sp.Spot, +k: Ta.Sel, +item: M.Item, +ok: M.Yes(minor(k, item)), +l: {lane(x) == Some{item} : Maybe<&2, M.Item>}) -> {Ta.val(k, x) == 0n : Nat}:
  match x:
    case Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}:
      Empty.absurd({Ta.val(k, Sp.Melt{fresh, did, out, gg, coal, sand, made, steps, rest}) == 0n : Nat}, no_lane(item, l))
    case Sp.Head{+fresh, +it, +quick, +due, +hh}:
      head_none(k, fresh, it, quick, due, hh, item, ok, some_item(it, item, l))
    case Sp.Drain{+fresh, +quick, +side, +due, +s9}:
      Empty.absurd({Ta.val(k, Sp.Drain{fresh, quick, side, due, s9}) == 0n : Nat}, no_lane(item, l))
    case Sp.Idle{+fresh}:
      Empty.absurd({Ta.val(k, Sp.Idle{fresh}) == 0n : Nat}, no_lane(item, l))
    case Sp.Link{+fresh, +it, +k2, +odd, +had, +far}:
      link_none(k, fresh, it, k2, odd, had, far, item, ok, some_item(it, item, l))
    case Sp.Tail{+fresh, +it, +k2, +r2, +h2, +from}:
      tail_none(k, fresh, it, k2, r2, h2, from, item, ok, some_item(it, item, l))
    case Sp.Rest{}:
      Empty.absurd({Ta.val(k, Sp.Rest{}) == 0n : Nat}, no_lane(item, l))

def alike_val(+k: Ta.Sel, +item: M.Item, +x: Sp.Spot, +y: Sp.Spot, +ok: M.Yes(minor(k, item)), a: Alike(item, x, y)) -> {Ta.val(k, x) == Ta.val(k, y) : Nat}:
  match a:
    case Inl{+e}:
      Equal.cong(Sp.Spot, Nat, z => Ta.val(k, z), x, y, e)
    case Inr{e}:
      (u, v) = e
      Equal.trans(Nat, Ta.val(k, x), 0n, Ta.val(k, y), lane_none(x, k, item, ok, u), Equal.sym(Nat, Ta.val(k, y), 0n, lane_none(y, k, item, ok, v)))

def add_two(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: {a == b : Nat}, +f: {c == d : Nat}) -> {Nat.add(a, c) == Nat.add(b, d) : Nat}:
  %e : {Nat.add(a, c) == Nat.add(_, d) : Nat}
  %f : {Nat.add(a, c) == Nat.add(a, _) : Nat}
  {==}

def kin_sum(+k: Ta.Sel, +item: M.Item, xs: +List<Sp.Spot>, ys: +List<Sp.Spot>, +ok: M.Yes(minor(k, item)), a: Kin(item, xs, ys)) -> {Ta.sum(xs, k) == Ta.sum(ys, k) : Nat}:
  match xs ys:
    case Nil{} Nil{}:
      {==}
    case Con{+x, +xr} Con{+y, +yr}:
      (a1, a2) = a
      add_two(Ta.val(k, x), Ta.val(k, y), Ta.sum(xr, k), Ta.sum(yr, k), alike_val(k, item, x, y, ok, a1), kin_sum(k, item, xr, yr, ok, a2))
    case Nil{} Con{+y, +yr}:
      Empty.absurd({Ta.sum(Nil{}, k) == Ta.sum(y <> yr, k) : Nat}, a)
    case Con{+x, +xr} Nil{}:
      Empty.absurd({Ta.sum(x <> xr, k) == Ta.sum(Nil{}, k) : Nat}, a)

# ---- The other line's spots stay ----

def alike_keep(+item: M.Item, +it: M.Item, +x: Sp.Spot, +y: Sp.Spot, +l: {lane(x) == Some{it} : Maybe<&2, M.Item>}, +no: M.No(M.same_item(it, item)), +si: M.Yes(M.same_item(it, it)), a: Alike(item, x, y)) -> {y == x : Sp.Spot}:
  match a:
    case Inl{+e}:
      Equal.sym(Sp.Spot, x, y, e)
    case Inr{e}:
      (u, v) = e
      Empty.absurd({y == x : Sp.Spot}, A.true_false(Equal.trans(Bool, True{}, M.same_item(it, it), False{}, Equal.sym(Bool, M.same_item(it, it), True{}, si),
        (%Equal.sym(M.Item, it, item, some_item(it, item, Equal.trans(Maybe<&2, M.Item>, Some{it}, lane(x), Some{item}, Equal.sym(Maybe<&2, M.Item>, lane(x), Some{it}, l), u))) : {M.same_item(it, _) == False{} : Bool}
          no))))

def kin_get(+item: M.Item, xs: +List<Sp.Spot>, ys: +List<Sp.Spot>, j: Nat, +it: M.Item, +x: Sp.Spot, +get: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +l: {lane(x) == Some{it} : Maybe<&2, M.Item>}, +no: M.No(M.same_item(it, item)), +si: M.Yes(M.same_item(it, it)), a: Kin(item, xs, ys)) -> {List.get(&2, Sp.Spot, ys, j) == Some{x} : Maybe<&2, Sp.Spot>}:
  match xs ys j:
    case Nil{} +ys +i:
      Empty.absurd({List.get(&2, Sp.Spot, ys, i) == Some{x} : Maybe<&2, Sp.Spot>}, Su.none_no(~Sp.Spot, x, get))
    case Con{+u, +xr} Nil{} +i:
      Empty.absurd({List.get(&2, Sp.Spot, Nil{}, i) == Some{x} : Maybe<&2, Sp.Spot>}, a)
    case Con{+u, +xr} Con{+y, +yr} 0n:
      (a1, a2) = a
      +ux = {Su.some_is(~Sp.Spot, u, x, get) : {u == x : Sp.Spot}}
      Equal.cong(Sp.Spot, Maybe<&2, Sp.Spot>, z => Some{z}, y, x, Equal.trans(Sp.Spot, y, u, x, alike_keep(item, it, u, y, (%Equal.sym(Sp.Spot, u, x, ux) : {lane(_) == Some{it} : Maybe<&2, M.Item>}
        l), no, si, a1), ux))
    case Con{+u, +xr} Con{+y, +yr} 1n++i:
      (a1, a2) = a
      kin_get(item, xr, yr, i, it, x, get, l, no, si, a2)

# ---- The other credit's limit stays ----

def limit_off(y: Sp.Spot, +item: M.Item, +it: M.Item, +c: Nat, +no: M.Yes(Bool.not(M.same_item(item, it))), +l: {lane(y) == Some{item} : Maybe<&2, M.Item>}) -> Ti.Limit(it, c, y):
  match y:
    case Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}:
      Unit{}
    case Sp.Head{+fresh, +i2, +quick, +due, +hh}:
      Ti.lim_other(i2, it, c, hh, (%Equal.sym(M.Item, i2, item, some_item(i2, item, l)) : M.Yes(Bool.not(M.same_item(_, it)))
        no))
    case Sp.Drain{+fresh, +quick, +side, +due, +s9}:
      Unit{}
    case Sp.Idle{+fresh}:
      Unit{}
    case Sp.Link{+fresh, +i2, +k2, +odd, +had, +far}:
      Unit{}
    case Sp.Tail{+fresh, +i2, +k2, +r2, +h2, +from}:
      Ti.lim_other(i2, it, c, h2, (%Equal.sym(M.Item, i2, item, some_item(i2, item, l)) : M.Yes(Bool.not(M.same_item(_, it)))
        no))
    case Sp.Rest{}:
      Unit{}

def limit_kin(+item: M.Item, +it: M.Item, +c: Nat, +x: Sp.Spot, +y: Sp.Spot, +no: M.Yes(Bool.not(M.same_item(item, it))), a: Alike(item, x, y), h: Ti.Limit(it, c, x)) -> Ti.Limit(it, c, y):
  match a:
    case Inl{+e}:
      %e : Ti.Limit(it, c, _)
      h
    case Inr{e}:
      (u, v) = e
      limit_off(y, item, it, c, no, v)

def limits_kin(+item: M.Item, +it: M.Item, +c: Nat, xs: +List<Sp.Spot>, ys: +List<Sp.Spot>, +no: M.Yes(Bool.not(M.same_item(item, it))), a: Kin(item, xs, ys), h: Ti.Limits(it, c, xs)) -> Ti.Limits(it, c, ys):
  match xs ys:
    case Nil{} Nil{}:
      Unit{}
    case Con{+x, +xr} Con{+y, +yr}:
      (a1, a2) = a
      (h1, h2) = h
      (limit_kin(item, it, c, x, y, no, a1, h1), limits_kin(item, it, c, xr, yr, no, a2, h2))
    case Nil{} Con{+y, +yr}:
      Empty.absurd(Ti.Limits(it, c, y <> yr), a)
    case Con{+x, +xr} Nil{}:
      Unit{}
