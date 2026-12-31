import Base
import ./Arith.bend as A
import ./GenAutoCert.bend as C
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./AutoSums.bend as Su
import ./GenAutoTally.bend as Ta
import ./GenAutoTie.bend as Ti
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Stock.bend as St

# Two lists of spots that differ only where one item's line begins.

def lane(x: C.Spot) -> Maybe<&2, Nat>:
  match x:
    case C.Head{fresh, item, quick, due, h}:
      Some{item}
    case C.Link{fresh, item, n, odd, had, far}:
      Some{item}
    case C.Tail{fresh, item, n, r, h, from, side}:
      Some{item}
    case o:
      None{}

def Alike(+item: Nat, +x: C.Spot, +y: C.Spot) -> Data:
  St.OneOf({x == y : C.Spot}, M.Both({lane(x) == Some{item} : Maybe<&2, Nat>}, {lane(y) == Some{item} : Maybe<&2, Nat>}))

def Kin(+item: Nat, xs: +List<C.Spot>, ys: +List<C.Spot>) -> Data:
  match xs ys:
    case Nil{} Nil{}:
      Unit
    case Con{+x, xr} Con{+y, yr}:
      M.Both(Alike(item, x, y), Kin(item, xr, yr))
    case _ _:
      Empty

def kin_same(+item: Nat, xs: +List<C.Spot>) -> Kin(item, xs, xs):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (Inl{{==}}, kin_same(item, r))

def kin_set(+item: Nat, xs: +List<C.Spot>, j: Nat, +x: C.Spot, +y: C.Spot, +get: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}, +lx: {lane(x) == Some{item} : Maybe<&2, Nat>}, +ly: {lane(y) == Some{item} : Maybe<&2, Nat>}) -> Kin(item, xs, List.set(&2, C.Spot, xs, j, y)):
  match xs j:
    case Nil{} i:
      Unit{}
    case Con{+a, +r} 0n:
      (Inr{((%Equal.sym(C.Spot, a, x, Su.some_is(~C.Spot, a, x, get)) : {lane(_) == Some{item} : Maybe<&2, Nat>}
        lx), ly)}, kin_same(item, r))
    case Con{+a, +r} 1n++i:
      (Inl{{==}}, kin_set(item, r, i, x, y, get, lx, ly))

def alike_trans(+item: Nat, +x: C.Spot, +y: C.Spot, +z: C.Spot, a: Alike(item, x, y), b: Alike(item, y, z)) -> Alike(item, x, z):
  match a b:
    case Inl{+e} Inl{+f}:
      Inl{Equal.trans(C.Spot, x, y, z, e, f)}
    case Inl{+e} Inr{+f}:
      Inr{((%Equal.sym(C.Spot, x, y, e) : {lane(_) == Some{item} : Maybe<&2, Nat>}
        M.fst({lane(y) == Some{item} : Maybe<&2, Nat>}, {lane(z) == Some{item} : Maybe<&2, Nat>}, f)), M.snd({lane(y) == Some{item} : Maybe<&2, Nat>}, {lane(z) == Some{item} : Maybe<&2, Nat>}, f))}
    case Inr{+e} Inl{+f}:
      Inr{(M.fst({lane(x) == Some{item} : Maybe<&2, Nat>}, {lane(y) == Some{item} : Maybe<&2, Nat>}, e), (%f : {lane(_) == Some{item} : Maybe<&2, Nat>}
        M.snd({lane(x) == Some{item} : Maybe<&2, Nat>}, {lane(y) == Some{item} : Maybe<&2, Nat>}, e)))}
    case Inr{+e} Inr{+f}:
      Inr{(M.fst({lane(x) == Some{item} : Maybe<&2, Nat>}, {lane(y) == Some{item} : Maybe<&2, Nat>}, e), M.snd({lane(y) == Some{item} : Maybe<&2, Nat>}, {lane(z) == Some{item} : Maybe<&2, Nat>}, f))}

def kin_trans(+item: Nat, xs: +List<C.Spot>, ys: +List<C.Spot>, zs: +List<C.Spot>, a: Kin(item, xs, ys), b: Kin(item, ys, zs)) -> Kin(item, xs, zs):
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
def minor(k: Ta.Sel, +item: Nat) -> Bool:
  match k:
    case Ta.InLine{it, m}:
      Bool.not(Nat.is_eq(item, it))
    case o:
      True{}

def some_item(+a: Nat, +b: Nat, +e: {Some{a} == Some{b} : Maybe<&2, Nat>}) -> {a == b : Nat}:
  Su.some_is(~Nat, a, b, e)

def is_lane(x: Maybe<&2, Nat>) -> Bool:
  match x:
    case Some{i}:
      True{}
    case None{}:
      False{}

def no_lane(+item: Nat, +e: {None{} == Some{item} : Maybe<&2, Nat>}) -> Empty:
  M.clash(Equal.cong(Maybe<&2, Nat>, Bool, y => is_lane(y), None{}, Some{item}, e))

def none_by(b: Bool, +n: Nat, +ok: M.Yes(Bool.not(b))) -> {C.when(b, n) == 0n : Nat}:
  match b:
    case True{}:
      Empty.absurd({C.when(True{}, n) == 0n : Nat}, M.clash(ok))
    case False{}:
      {==}

def none_when(+it: Nat, +item: Nat, +i2: Nat, +n: Nat, +e: {it == item : Nat}, +ok: M.Yes(Bool.not(Nat.is_eq(item, i2)))) -> {C.when(Nat.is_eq(it, i2), n) == 0n : Nat}:
  %Equal.sym(Nat, it, item, e) : {C.when(Nat.is_eq(_, i2), n) == 0n : Nat}
  none_by(Nat.is_eq(item, i2), n, ok)

def head_none(qq: Ta.Of, k: Ta.Sel, +fresh: Bool, +it: Nat, +quick: Bool, +due: Dr.Due, +hh: Nat, +item: Nat, +ok: M.Yes(minor(k, item)), +e: {it == item : Nat}) -> {Ta.val(qq, k, C.Head{fresh, it, quick, due, hh}) == 0n : Nat}:
  match qq k:
    case Ta.Of{+mk, +short} Ta.InLine{+i2, +m2}:
      none_when(it, item, i2, Nat.add(Nat.mul(Nat.mul(m2, G.ticks_of(mk)), Dr.many(due)), hh), e, ok)
    case Ta.Of{+mk, +short} Ta.Yet{}:
      {==}
    case Ta.Of{+mk, +short} Ta.Did{}:
      {==}
    case Ta.Of{+mk, +short} Ta.Worth{}:
      {==}
    case Ta.Of{+mk, +short} Ta.Pot{+b2}:
      {==}
    case Ta.Of{+mk, +short} Ta.Adds{+b2}:
      {==}
    case Ta.Of{+mk, +short} Ta.Own{+b2}:
      {==}
    case Ta.Of{+mk, +short} Ta.Waits{+b2}:
      {==}

def link_none(qq: Ta.Of, k: Ta.Sel, +fresh: Bool, +it: Nat, +k2: Nat, +odd: Bool, +had: Bool, +far: Nat, +item: Nat, +ok: M.Yes(minor(k, item)), +e: {it == item : Nat}) -> {Ta.val(qq, k, C.Link{fresh, it, k2, odd, had, far}) == 0n : Nat}:
  match qq k:
    case Ta.Of{+mk, +short} Ta.InLine{+i2, +m2}:
      none_when(it, item, i2, Nat.mul(Nat.mul(m2, G.ticks_of(mk)), k2), e, ok)
    case Ta.Of{+mk, +short} Ta.Yet{}:
      {==}
    case Ta.Of{+mk, +short} Ta.Did{}:
      {==}
    case Ta.Of{+mk, +short} Ta.Worth{}:
      {==}
    case Ta.Of{+mk, +short} Ta.Pot{+b2}:
      {==}
    case Ta.Of{+mk, +short} Ta.Adds{+b2}:
      {==}
    case Ta.Of{+mk, +short} Ta.Own{+b2}:
      {==}
    case Ta.Of{+mk, +short} Ta.Waits{+b2}:
      {==}

def tail_none(qq: Ta.Of, k: Ta.Sel, +fresh: Bool, +it: Nat, +k2: Nat, +r2: Nat, +h2: Nat, +from: Nat, +side: Game.Rot, +item: Nat, +ok: M.Yes(minor(k, item)), +e: {it == item : Nat}) -> {Ta.val(qq, k, C.Tail{fresh, it, k2, r2, h2, from, side}) == 0n : Nat}:
  match qq k:
    case Ta.Of{+mk, +short} Ta.InLine{+i2, +m2}:
      none_when(it, item, i2, Nat.add(Nat.mul(Nat.mul(m2, G.ticks_of(mk)), k2), h2), e, ok)
    case Ta.Of{+mk, +short} Ta.Yet{}:
      {==}
    case Ta.Of{+mk, +short} Ta.Did{}:
      {==}
    case Ta.Of{+mk, +short} Ta.Worth{}:
      {==}
    case Ta.Of{+mk, +short} Ta.Pot{+b2}:
      {==}
    case Ta.Of{+mk, +short} Ta.Adds{+b2}:
      {==}
    case Ta.Of{+mk, +short} Ta.Own{+b2}:
      {==}
    case Ta.Of{+mk, +short} Ta.Waits{+b2}:
      {==}

def lane_none(+qq: Ta.Of, x: C.Spot, +k: Ta.Sel, +item: Nat, +ok: M.Yes(minor(k, item)), +l: {lane(x) == Some{item} : Maybe<&2, Nat>}) -> {Ta.val(qq, k, x) == 0n : Nat}:
  match x:
    case C.Make{+fresh, +did, +out, +gg, +held, +steps, +rest}:
      Empty.absurd({Ta.val(qq, k, C.Make{fresh, did, out, gg, held, steps, rest}) == 0n : Nat}, no_lane(item, l))
    case C.Head{+fresh, +it, +quick, +due, +hh}:
      head_none(qq, k, fresh, it, quick, due, hh, item, ok, some_item(it, item, l))
    case C.Drain{+fresh, +quick, +side, +due, +s9}:
      Empty.absurd({Ta.val(qq, k, C.Drain{fresh, quick, side, due, s9}) == 0n : Nat}, no_lane(item, l))
    case C.Idle{+fresh}:
      Empty.absurd({Ta.val(qq, k, C.Idle{fresh}) == 0n : Nat}, no_lane(item, l))
    case C.Link{+fresh, +it, +k2, +odd, +had, +far}:
      link_none(qq, k, fresh, it, k2, odd, had, far, item, ok, some_item(it, item, l))
    case C.Tail{+fresh, +it, +k2, +r2, +h2, +from, +side}:
      tail_none(qq, k, fresh, it, k2, r2, h2, from, side, item, ok, some_item(it, item, l))
    case C.Rest{}:
      Empty.absurd({Ta.val(qq, k, C.Rest{}) == 0n : Nat}, no_lane(item, l))

def alike_val(+qq: Ta.Of, +k: Ta.Sel, +item: Nat, +x: C.Spot, +y: C.Spot, +ok: M.Yes(minor(k, item)), a: Alike(item, x, y)) -> {Ta.val(qq, k, x) == Ta.val(qq, k, y) : Nat}:
  match a:
    case Inl{+e}:
      Equal.cong(C.Spot, Nat, z => Ta.val(qq, k, z), x, y, e)
    case Inr{e}:
      (u, v) = e
      Equal.trans(Nat, Ta.val(qq, k, x), 0n, Ta.val(qq, k, y), lane_none(qq, x, k, item, ok, u), Equal.sym(Nat, Ta.val(qq, k, y), 0n, lane_none(qq, y, k, item, ok, v)))

def add_two(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: {a == b : Nat}, +f: {c == d : Nat}) -> {Nat.add(a, c) == Nat.add(b, d) : Nat}:
  %e : {Nat.add(a, c) == Nat.add(_, d) : Nat}
  %f : {Nat.add(a, c) == Nat.add(a, _) : Nat}
  {==}

def kin_sum(+qq: Ta.Of, +k: Ta.Sel, +item: Nat, xs: +List<C.Spot>, ys: +List<C.Spot>, +ok: M.Yes(minor(k, item)), a: Kin(item, xs, ys)) -> {Ta.sum(qq, xs, k) == Ta.sum(qq, ys, k) : Nat}:
  match xs ys:
    case Nil{} Nil{}:
      {==}
    case Con{+x, +xr} Con{+y, +yr}:
      (a1, a2) = a
      add_two(Ta.val(qq, k, x), Ta.val(qq, k, y), Ta.sum(qq, xr, k), Ta.sum(qq, yr, k), alike_val(qq, k, item, x, y, ok, a1), kin_sum(qq, k, item, xr, yr, ok, a2))
    case Nil{} Con{+y, +yr}:
      Empty.absurd({Ta.sum(qq, Nil{}, k) == Ta.sum(qq, y <> yr, k) : Nat}, a)
    case Con{+x, +xr} Nil{}:
      Empty.absurd({Ta.sum(qq, x <> xr, k) == Ta.sum(qq, Nil{}, k) : Nat}, a)

# ---- The other line's spots stay ----

def alike_keep(+item: Nat, +it: Nat, +x: C.Spot, +y: C.Spot, +l: {lane(x) == Some{it} : Maybe<&2, Nat>}, +no: M.No(Nat.is_eq(it, item)), +si: M.Yes(Nat.is_eq(it, it)), a: Alike(item, x, y)) -> {y == x : C.Spot}:
  match a:
    case Inl{+e}:
      Equal.sym(C.Spot, x, y, e)
    case Inr{e}:
      (u, v) = e
      Empty.absurd({y == x : C.Spot}, A.true_false(Equal.trans(Bool, True{}, Nat.is_eq(it, it), False{}, Equal.sym(Bool, Nat.is_eq(it, it), True{}, si),
        (%Equal.sym(Nat, it, item, some_item(it, item, Equal.trans(Maybe<&2, Nat>, Some{it}, lane(x), Some{item}, Equal.sym(Maybe<&2, Nat>, lane(x), Some{it}, l), u))) : {Nat.is_eq(it, _) == False{} : Bool}
          no))))

def kin_get(+item: Nat, xs: +List<C.Spot>, ys: +List<C.Spot>, j: Nat, +it: Nat, +x: C.Spot, +get: {List.get(&2, C.Spot, xs, j) == Some{x} : Maybe<&2, C.Spot>}, +l: {lane(x) == Some{it} : Maybe<&2, Nat>}, +no: M.No(Nat.is_eq(it, item)), +si: M.Yes(Nat.is_eq(it, it)), a: Kin(item, xs, ys)) -> {List.get(&2, C.Spot, ys, j) == Some{x} : Maybe<&2, C.Spot>}:
  match xs ys j:
    case Nil{} +ys +i:
      Empty.absurd({List.get(&2, C.Spot, ys, i) == Some{x} : Maybe<&2, C.Spot>}, Su.none_no(~C.Spot, x, get))
    case Con{+u, +xr} Nil{} +i:
      Empty.absurd({List.get(&2, C.Spot, Nil{}, i) == Some{x} : Maybe<&2, C.Spot>}, a)
    case Con{+u, +xr} Con{+y, +yr} 0n:
      (a1, a2) = a
      +ux = {Su.some_is(~C.Spot, u, x, get) : {u == x : C.Spot}}
      Equal.cong(C.Spot, Maybe<&2, C.Spot>, z => Some{z}, y, x, Equal.trans(C.Spot, y, u, x, alike_keep(item, it, u, y, (%Equal.sym(C.Spot, u, x, ux) : {lane(_) == Some{it} : Maybe<&2, Nat>}
        l), no, si, a1), ux))
    case Con{+u, +xr} Con{+y, +yr} 1n++i:
      (a1, a2) = a
      kin_get(item, xr, yr, i, it, x, get, l, no, si, a2)

# ---- The other credit's limit stays ----

def limit_off(y: C.Spot, +item: Nat, +it: Nat, +c: Nat, +no: M.No(Nat.is_eq(item, it)), +l: {lane(y) == Some{item} : Maybe<&2, Nat>}) -> Ti.Limit(it, c, y):
  match y:
    case C.Make{+fresh, +did, +out, +gg, +held, +steps, +rest}:
      Unit{}
    case C.Head{+fresh, +i2, +quick, +due, +hh}:
      Ti.lim_other(Nat.is_eq(i2, it), c, hh, (%Equal.sym(Nat, i2, item, some_item(i2, item, l)) : {M.ones(Nat.is_eq(_, it)) == 0n : Nat}
        Equal.cong(Bool, Nat, b => M.ones(b), Nat.is_eq(item, it), False{}, no)))
    case C.Drain{+fresh, +quick, +side, +due, +s9}:
      Unit{}
    case C.Idle{+fresh}:
      Unit{}
    case C.Link{+fresh, +i2, +k2, +odd, +had, +far}:
      Unit{}
    case C.Tail{+fresh, +i2, +k2, +r2, +h2, +from, +side}:
      Ti.lim_other(Nat.is_eq(i2, it), c, h2, (%Equal.sym(Nat, i2, item, some_item(i2, item, l)) : {M.ones(Nat.is_eq(_, it)) == 0n : Nat}
        Equal.cong(Bool, Nat, b => M.ones(b), Nat.is_eq(item, it), False{}, no)))
    case C.Rest{}:
      Unit{}

def limit_kin(+item: Nat, +it: Nat, +c: Nat, +x: C.Spot, +y: C.Spot, +no: M.No(Nat.is_eq(item, it)), a: Alike(item, x, y), h: Ti.Limit(it, c, x)) -> Ti.Limit(it, c, y):
  match a:
    case Inl{+e}:
      %e : Ti.Limit(it, c, _)
      h
    case Inr{e}:
      (u, v) = e
      limit_off(y, item, it, c, no, v)

def limits_kin(+item: Nat, +it: Nat, +c: Nat, xs: +List<C.Spot>, ys: +List<C.Spot>, +no: M.No(Nat.is_eq(item, it)), a: Kin(item, xs, ys), h: Ti.Limits(it, c, xs)) -> Ti.Limits(it, c, ys):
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
