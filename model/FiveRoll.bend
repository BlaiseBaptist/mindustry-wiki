import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Machine.bend as M
import ./Timing.bend as T

# One visit of a belt that carries one kind of item, as Drift.roll_is, but it
# says what B.give does with the lead item, not only which doors could take it:
# the order in which neighbours are asked matters for five smelters.
# Written by explore/three/gen/roll.py from Drift.bend.

def gives(+x: D.Site, +w: B.Work) -> Maybe<&2, B.Work>:
  B.give(D.parts_of(x), D.tick_of(x), D.front_of(x), D.rot_of(x), D.giver(x), D.item_of(x), w)

# v is w with one item of the belt handed on.
def Passes(+x: D.Site, +w: B.Work, +v: B.Work) -> Data:
  {gives(x, w) == Some{v} : Maybe<&2, B.Work>}

def Given(+x: D.Site, +w: B.Work, +got: Maybe<&2, B.Work>) -> Type:
  ({got == None{} : Maybe<&2, B.Work>} & {gives(x, w) == None{} : Maybe<&2, B.Work>}) |
    (&v:B.Work -> ({got == Some{v} : Maybe<&2, B.Work>} & Passes(x, w, v)))

def given(+x: D.Site, +w: B.Work, got: Maybe<&2, B.Work>, +e: {gives(x, w) == got : Maybe<&2, B.Work>}) -> Given(x, w, got):
  match got:
    case None{}:
      Inl{({==}, e)}
    case Some{+v}:
      Inr{(v, ({==}, e))}

def Held(+x: D.Site, +c: Nat, +j: Nat, +d: D.Due, +w: B.Work) -> Data:
  M.Both({d == D.jam(d, c, j) : D.Due}, M.Both(T.Le(1n, D.many(d)), {gives(x, w) == None{} : Maybe<&2, B.Work>}))

def Left(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> D.Site, +e: E, +o: U32, +v: Nat, +c: Nat, +j: Nat, +last: Nat, r: B.Moved) -> Type:
  match r:
    case B.Moved{B.Belt{+load, +low, +nap}, +w}:
      &d:D.Due -> (D.Row(o, v, c, D.item_of(at(e)), d, load) & ({low == D.lowest(load) : U32} & ({nap == 0n : Nat} &
        (P(e, D.many(d), w) & (T.Le(D.rear(d), D.roof(D.many(d), j, c)) & (M.Both(T.Le(D.rear(d), last), D.Alive(d)) | Held(at(e), c, j, d, w)))))))
    case o2:
      Empty

def one_go(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> D.Site,
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: D.Speed(o, g, s, v, c), +wide: D.Wide(o, v, c, j), +e: E, +a: M.Item, +p: U32, +f: Nat, +last: Nat, +w: B.Work,
  +it: {a == D.item_of(at(e)) : M.Item}, +tp: T.Below(p, M.one()), +h: D.Near(o, p, Nat.mul(f, v)), +fit: T.Le(f, last), +under: T.Le(f, j), +i: P(e, 1n, w),
  +en: {U32.is_le(M.one(), p) == True{} : Bool}, +got: Maybe<&2, B.Work>, gv: Given(at(e), w, got)) -> Left(~E, ~P, ~at, e, o, v, c, j, last, B.one.go(got, a, p, w)):
  match gv:
    case Inl{x}:
      (none, dry) = x
      %Equal.sym(Maybe<&2, B.Work>, got, None{}, none) : Left(~E, ~P, ~at, e, o, v, c, j, last, B.one.go(_, a, p, w))
      (D.D1{0n}, ((it, (tp, D.ended(o, p, v, D.speed_one(o, g, s, v, c, ok), en))), ({==}, ({==}, (i, (A.zero_le(j), Inr{({==}, ({==}, dry))}))))))
    case Inr{x}:
      (+u, y) = x
      (some, l) = y
      %Equal.sym(Maybe<&2, B.Work>, got, Some{u}, some) : Left(~E, ~P, ~at, e, o, v, c, j, last, B.one.go(_, a, p, w))
      (D.D0{}, (Unit{}, ({==}, ({==}, (pass(e, 0n, w, u, i, l), ({==}, Inl{(A.zero_le(last), Unit{})}))))))

def one_end(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> D.Site,
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: D.Speed(o, g, s, v, c), +wide: D.Wide(o, v, c, j), +e: E, +a: M.Item, +p: U32, +f: Nat, +last: Nat, +w: B.Work,
  +it: {a == D.item_of(at(e)) : M.Item}, +tp: T.Below(p, M.one()), +h: D.Near(o, p, Nat.mul(f, v)), +fit: T.Le(f, last), +under: T.Le(f, j), +i: P(e, 1n, w),
  b: Bool, +en: {U32.is_le(M.one(), p) == b : Bool}) -> Left(~E, ~P, ~at, e, o, v, c, j, last, B.one.go(B.exits(b, D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), a, w), a, p, w)):
  match b:
    case False{}:
      (D.D1{f}, ((it, (tp, h)), ({==}, ({==}, (i, (under, Inl{(fit, D.still_to_go(f, o, p, v, D.speed_one(o, g, s, v, c, ok), h, en))}))))))
    case True{}:
      %Equal.sym(M.Item, a, D.item_of(at(e)), it) : Left(~E, ~P, ~at, e, o, v, c, j, last, B.one.go(B.exits(True{}, D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), _, w), a, p, w))
      one_go(~E, ~P, ~at, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, f, last, w, it, tp, h, fit, under, i, en, B.give(D.parts_of(at(e)), D.tick_of(at(e)), D.front_of(at(e)), D.rot_of(at(e)), D.giver(at(e)), D.item_of(at(e)), w),
        given(at(e), w, gives(at(e), w), {==}))

def one_is(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> D.Site,
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: D.Speed(o, g, s, v, c), +wide: D.Wide(o, v, c, j), +e: E, +a: M.Item, +p: U32, +f: Nat, +last: Nat, +w: B.Work,
  +it: {a == D.item_of(at(e)) : M.Item}, +tp: T.Below(p, M.one()), +h: D.Near(o, p, Nat.mul(f, v)), +fit: T.Le(f, last), +under: T.Le(f, j), +i: P(e, 1n, w)) ->
    Left(~E, ~P, ~at, e, o, v, c, j, last, B.move1(a, p, D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)):
  one_end(~E, ~P, ~at, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, f, last, w, it, tp, h, fit, under, i, U32.is_le(M.one(), p), {==})

def two_go(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> D.Site,
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: D.Speed(o, g, s, v, c), +wide: D.Wide(o, v, c, j), +e: E, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +ea: Nat, +f: Nat, +last: Nat, +w: B.Work,
  +it: {a == D.item_of(at(e)) : M.Item}, +tp: T.Below(p, M.one()), +h: D.Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: D.Item(o, v, D.item_of(at(e)), b, q, f), +apart: T.Le(Nat.add(ea, c), f), +fit: T.Le(A.pred(f), last), +under: T.Le(A.pred(f), Nat.add(j, c)), +i: P(e, 2n, w),
  +en: {U32.is_le(M.one(), p) == True{} : Bool}, +got: Maybe<&2, B.Work>, gv: Given(at(e), w, got)) ->
    Left(~E, ~P, ~at, e, o, v, c, j, last, B.two.go(got, a, p, b, q, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)):
  match gv:
    case Inl{x}:
      (none, dry) = x
      +hz = {D.ended(o, p, v, D.speed_one(o, g, s, v, c, ok), en) : D.Near(o, p, Nat.mul(0n, v))}
      %Equal.sym(Maybe<&2, B.Work>, got, None{}, none) : Left(~E, ~P, ~at, e, o, v, c, j, last, B.two.go(_, a, p, b, q, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w))
      (D.D2{0n, j}, (((it, (tp, hz)),
          (D.behind_jam(o, g, s, v, c, j, ok, wide, D.item_of(at(e)), b, q, p, f, j, 0n, ib, tp, hz, A.le_refl(j), D.snd(T.Le(T.val(o), Nat.mul(1n+j, v)), T.Le(c, j), wide)),
            D.snd(T.Le(T.val(o), Nat.mul(1n+j, v)), T.Le(c, j), wide))),
        ({==}, ({==}, (i, (A.le_add_r(j, c), Inr{({==}, ({==}, dry))}))))))
    case Inr{x}:
      (+u, y) = x
      (some, l) = y
      +tq = {D.item_in(o, v, D.item_of(at(e)), b, q, f, ib) : T.Below(q, M.one())}
      +f2 = {D.lesser(f, 1n+j) : Nat}
      +ib2 = {D.tidy(o, g, s, v, c, j, ok, wide, D.item_of(at(e)), b, q, f, 1n+j, ib, A.le_refl(1n+j)) : D.Item(o, v, D.item_of(at(e)), b, q, f2)}
      %Equal.sym(Maybe<&2, B.Work>, got, Some{u}, some) : Left(~E, ~P, ~at, e, o, v, c, j, last, B.two.go(_, a, p, b, q, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w))
      one_is(~E, ~P, ~at, ~pass, o, g, s, v, c, j, ok, wide, e, b, M.lead(q, s, M.one()), A.pred(f2), last, u, D.item_kind(o, v, D.item_of(at(e)), b, q, f, ib),
        D.cut_in(M.lower(M.rounded((q + s : U32)), M.one())), D.fall_near(o, g, q, s, v, c, f2, ok, tq, D.item_near(o, v, D.item_of(at(e)), b, q, f2, ib2)),
        A.le_trans(A.pred(f2), A.pred(f), last, D.pred_mono(f2, f, D.low_x(f, 1n+j)), fit), D.pred_le(f2, j, D.low_y(f, 1n+j)),
        pass(e, 1n, w, u, i, l))

def two_free(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> D.Site,
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: D.Speed(o, g, s, v, c), +wide: D.Wide(o, v, c, j), +e: E, +a: M.Item, +p: U32, +b: M.Item, +q: U32, ea: Nat, f: Nat, +last: Nat, +w: B.Work,
  +it: {a == D.item_of(at(e)) : M.Item}, +tp: T.Below(p, M.one()), +h: D.Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: D.Item(o, v, D.item_of(at(e)), b, q, f), +apart: T.Le(Nat.add(ea, c), f), +fit: T.Le(A.pred(f), last), +under: T.Le(A.pred(f), Nat.add(j, c)), +i: P(e, 2n, w),
  +en: {U32.is_le(M.one(), p) == False{} : Bool}) -> Left(~E, ~P, ~at, e, o, v, c, j, last, B.two.go(None{}, a, p, b, q, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)):
  match ea f:
    case 0n +f:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, last, B.two.go(None{}, a, p, b, q, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)), D.at_end(o, p, D.speed_one(o, g, s, v, c, ok), h, en))
    case 1n+k 0n:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, last, B.two.go(None{}, a, p, b, q, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)), A.false_true(apart))
    case 1n++k 1n++m:
      (D.D2{k, m}, (((it, (tp, h)), (D.behind_free(o, g, s, v, c, j, ok, wide, D.item_of(at(e)), b, q, p, m, k, ib, tp, h, apart), apart)), ({==}, ({==}, (i, (under, Inl{(fit, Unit{})}))))))

def two_end(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> D.Site,
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: D.Speed(o, g, s, v, c), +wide: D.Wide(o, v, c, j), +e: E, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +ea: Nat, +f: Nat, +last: Nat, +w: B.Work,
  +it: {a == D.item_of(at(e)) : M.Item}, +tp: T.Below(p, M.one()), +h: D.Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: D.Item(o, v, D.item_of(at(e)), b, q, f), +apart: T.Le(Nat.add(ea, c), f), +fit: T.Le(A.pred(f), last), +under: T.Le(A.pred(f), Nat.add(j, c)), +i: P(e, 2n, w),
  b2: Bool, +en: {U32.is_le(M.one(), p) == b2 : Bool}) ->
    Left(~E, ~P, ~at, e, o, v, c, j, last, B.two.go(B.exits(b2, D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), a, w), a, p, b, q, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)):
  match b2:
    case False{}:
      two_free(~E, ~P, ~at, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, b, q, ea, f, last, w, it, tp, h, ib, apart, fit, under, i, en)
    case True{}:
      %Equal.sym(M.Item, a, D.item_of(at(e)), it) : Left(~E, ~P, ~at, e, o, v, c, j, last, B.two.go(B.exits(True{}, D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), _, w), a, p, b, q, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w))
      two_go(~E, ~P, ~at, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, b, q, ea, f, last, w, it, tp, h, ib, apart, fit, under, i, en, B.give(D.parts_of(at(e)), D.tick_of(at(e)), D.front_of(at(e)), D.rot_of(at(e)), D.giver(at(e)), D.item_of(at(e)), w),
        given(at(e), w, gives(at(e), w), {==}))

def two_is(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> D.Site,
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: D.Speed(o, g, s, v, c), +wide: D.Wide(o, v, c, j), +e: E, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +ea: Nat, +f: Nat, +last: Nat, +w: B.Work,
  +it: {a == D.item_of(at(e)) : M.Item}, +tp: T.Below(p, M.one()), +h: D.Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: D.Item(o, v, D.item_of(at(e)), b, q, f), +apart: T.Le(Nat.add(ea, c), f), +fit: T.Le(A.pred(f), last), +under: T.Le(A.pred(f), Nat.add(j, c)), +i: P(e, 2n, w)) -> Left(~E, ~P, ~at, e, o, v, c, j, last, B.move2(a, p, b, q, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)):
  two_end(~E, ~P, ~at, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, b, q, ea, f, last, w, it, tp, h, ib, apart, fit, under, i, U32.is_le(M.one(), p), {==})

def three_go(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> D.Site,
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: D.Speed(o, g, s, v, c), +wide: D.Wide(o, v, c, j), +e: E, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +k: M.Item, +r: U32, +ea: Nat, +f: Nat, +n: Nat, +last: Nat, +w: B.Work,
  +it: {a == D.item_of(at(e)) : M.Item}, +tp: T.Below(p, M.one()), +h: D.Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: D.Item(o, v, D.item_of(at(e)), b, q, f), +ik: D.Item(o, v, D.item_of(at(e)), k, r, n), +apart: T.Le(Nat.add(ea, c), f), +apart2: T.Le(Nat.add(f, c), n),
  +fit: T.Le(A.pred(n), last), +under: T.Le(A.pred(n), Nat.add(Nat.add(j, c), c)), +i: P(e, 3n, w),
  +en: {U32.is_le(M.one(), p) == True{} : Bool}, +got: Maybe<&2, B.Work>, gv: Given(at(e), w, got)) ->
    Left(~E, ~P, ~at, e, o, v, c, j, last, B.three.go(got, a, p, b, q, k, r, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)):
  match gv:
    case Inl{x}:
      (none, dry) = x
      +cj = {D.snd(T.Le(T.val(o), Nat.mul(1n+j, v)), T.Le(c, j), wide) : T.Le(c, j)}
      +hz = {D.ended(o, p, v, D.speed_one(o, g, s, v, c, ok), en) : D.Near(o, p, Nat.mul(0n, v))}
      +q2 = {M.follow(q, p, s, M.one()) : U32}
      +second = {D.behind_jam(o, g, s, v, c, j, ok, wide, D.item_of(at(e)), b, q, p, f, j, 0n, ib, tp, hz, A.le_refl(j), cj) : D.Item(o, v, D.item_of(at(e)), b, q2, j)}
      %Equal.sym(Maybe<&2, B.Work>, got, None{}, none) : Left(~E, ~P, ~at, e, o, v, c, j, last, B.three.go(_, a, p, b, q, k, r, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w))
      (D.D3{0n, j, Nat.add(j, c)}, (((it, (tp, hz)), (second,
          (D.behind_jam(o, g, s, v, c, j, ok, wide, D.item_of(at(e)), k, r, q2, n, Nat.add(j, c), j, ik, D.item_in(o, v, D.item_of(at(e)), b, q2, j, second), D.item_near(o, v, D.item_of(at(e)), b, q2, j, second),
            A.le_add_r(j, c), A.le_refl(Nat.add(j, c))), (cj, A.le_refl(Nat.add(j, c)))))),
        ({==}, ({==}, (i, (A.le_add_r(Nat.add(j, c), c), Inr{({==}, ({==}, dry))}))))))
    case Inr{x}:
      (+u, y) = x
      (some, l) = y
      +tq = {D.item_in(o, v, D.item_of(at(e)), b, q, f, ib) : T.Below(q, M.one())}
      +f2 = {D.lesser(f, 1n+j) : Nat}
      +n2 = {D.lesser(n, 1n+Nat.add(j, c)) : Nat}
      +ib2 = {D.tidy(o, g, s, v, c, j, ok, wide, D.item_of(at(e)), b, q, f, 1n+j, ib, A.le_refl(1n+j)) : D.Item(o, v, D.item_of(at(e)), b, q, f2)}
      +ik2 = {D.tidy(o, g, s, v, c, j, ok, wide, D.item_of(at(e)), k, r, n, 1n+Nat.add(j, c), ik, A.le_add_r(j, c)) : D.Item(o, v, D.item_of(at(e)), k, r, n2)}
      %Equal.sym(Maybe<&2, B.Work>, got, Some{u}, some) : Left(~E, ~P, ~at, e, o, v, c, j, last, B.three.go(_, a, p, b, q, k, r, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w))
      two_is(~E, ~P, ~at, ~pass, o, g, s, v, c, j, ok, wide, e, b, M.lead(q, s, M.one()), k, r, f2, n2, last, u, D.item_kind(o, v, D.item_of(at(e)), b, q, f, ib),
        D.cut_in(M.lower(M.rounded((q + s : U32)), M.one())), D.fall_near(o, g, q, s, v, c, f2, ok, tq, D.item_near(o, v, D.item_of(at(e)), b, q, f2, ib2)), ik2,
        D.lesser_apart(Nat.is_le(n, 1n+Nat.add(j, c)), f, n, 1n+j, c, apart2),
        A.le_trans(A.pred(n2), A.pred(n), last, D.pred_mono(n2, n, D.low_x(n, 1n+Nat.add(j, c))), fit), D.pred_le(n2, Nat.add(j, c), D.low_y(n, 1n+Nat.add(j, c))),
        pass(e, 2n, w, u, i, l))

def three_free(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> D.Site,
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: D.Speed(o, g, s, v, c), +wide: D.Wide(o, v, c, j), +e: E, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +k: M.Item, +r: U32, ea: Nat, f: Nat, n: Nat, +last: Nat, +w: B.Work,
  +it: {a == D.item_of(at(e)) : M.Item}, +tp: T.Below(p, M.one()), +h: D.Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: D.Item(o, v, D.item_of(at(e)), b, q, f), +ik: D.Item(o, v, D.item_of(at(e)), k, r, n), +apart: T.Le(Nat.add(ea, c), f), +apart2: T.Le(Nat.add(f, c), n),
  +fit: T.Le(A.pred(n), last), +under: T.Le(A.pred(n), Nat.add(Nat.add(j, c), c)), +i: P(e, 3n, w),
  +en: {U32.is_le(M.one(), p) == False{} : Bool}) -> Left(~E, ~P, ~at, e, o, v, c, j, last, B.three.go(None{}, a, p, b, q, k, r, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)):
  match ea f n:
    case 0n +f +n:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, last, B.three.go(None{}, a, p, b, q, k, r, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)), D.at_end(o, p, D.speed_one(o, g, s, v, c, ok), h, en))
    case 1n+z 0n +n:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, last, B.three.go(None{}, a, p, b, q, k, r, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)), A.false_true(apart))
    case 1n+z 1n+m 0n:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, last, B.three.go(None{}, a, p, b, q, k, r, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)), A.false_true(apart2))
    case 1n++z 1n++m 1n++x:
      +q2 = {M.follow(q, p, s, M.one()) : U32}
      +second = {D.behind_free(o, g, s, v, c, j, ok, wide, D.item_of(at(e)), b, q, p, m, z, ib, tp, h, apart) : D.Item(o, v, D.item_of(at(e)), b, q2, m)}
      (D.D3{z, m, x}, (((it, (tp, h)), (second,
          (D.behind_free(o, g, s, v, c, j, ok, wide, D.item_of(at(e)), k, r, q2, x, m, ik, D.item_in(o, v, D.item_of(at(e)), b, q2, m, second), D.item_near(o, v, D.item_of(at(e)), b, q2, m, second), apart2),
            (apart, apart2)))), ({==}, ({==}, (i, (under, Inl{(fit, Unit{})}))))))

def three_end(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> D.Site,
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: D.Speed(o, g, s, v, c), +wide: D.Wide(o, v, c, j), +e: E, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +k: M.Item, +r: U32, +ea: Nat, +f: Nat, +n: Nat, +last: Nat, +w: B.Work,
  +it: {a == D.item_of(at(e)) : M.Item}, +tp: T.Below(p, M.one()), +h: D.Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: D.Item(o, v, D.item_of(at(e)), b, q, f), +ik: D.Item(o, v, D.item_of(at(e)), k, r, n), +apart: T.Le(Nat.add(ea, c), f), +apart2: T.Le(Nat.add(f, c), n),
  +fit: T.Le(A.pred(n), last), +under: T.Le(A.pred(n), Nat.add(Nat.add(j, c), c)), +i: P(e, 3n, w),
  b2: Bool, +en: {U32.is_le(M.one(), p) == b2 : Bool}) ->
    Left(~E, ~P, ~at, e, o, v, c, j, last, B.three.go(B.exits(b2, D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), a, w), a, p, b, q, k, r, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)):
  match b2:
    case False{}:
      three_free(~E, ~P, ~at, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, b, q, k, r, ea, f, n, last, w, it, tp, h, ib, ik, apart, apart2, fit, under, i, en)
    case True{}:
      %Equal.sym(M.Item, a, D.item_of(at(e)), it) : Left(~E, ~P, ~at, e, o, v, c, j, last, B.three.go(B.exits(True{}, D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), _, w), a, p, b, q, k, r, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w))
      three_go(~E, ~P, ~at, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, b, q, k, r, ea, f, n, last, w, it, tp, h, ib, ik, apart, apart2, fit, under, i, en, B.give(D.parts_of(at(e)), D.tick_of(at(e)), D.front_of(at(e)), D.rot_of(at(e)), D.giver(at(e)), D.item_of(at(e)), w),
        given(at(e), w, gives(at(e), w), {==}))

def three_is(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> D.Site,
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: D.Speed(o, g, s, v, c), +wide: D.Wide(o, v, c, j), +e: E, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +k: M.Item, +r: U32, +ea: Nat, +f: Nat, +n: Nat, +last: Nat, +w: B.Work,
  +it: {a == D.item_of(at(e)) : M.Item}, +tp: T.Below(p, M.one()), +h: D.Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: D.Item(o, v, D.item_of(at(e)), b, q, f), +ik: D.Item(o, v, D.item_of(at(e)), k, r, n), +apart: T.Le(Nat.add(ea, c), f), +apart2: T.Le(Nat.add(f, c), n),
  +fit: T.Le(A.pred(n), last), +under: T.Le(A.pred(n), Nat.add(Nat.add(j, c), c)), +i: P(e, 3n, w)) -> Left(~E, ~P, ~at, e, o, v, c, j, last, B.move3(a, p, b, q, k, r, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)):
  three_end(~E, ~P, ~at, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, b, q, k, r, ea, f, n, last, w, it, tp, h, ib, ik, apart, apart2, fit, under, i, U32.is_le(M.one(), p), {==})

# ---- B.roll ----

law roll_is:
  for ~E: Data
  for ~P: E -> Nat -> B.Work -> Data
  for ~at: E -> D.Site
  for ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v)
  for load: M.Load
  for d: D.Due
  for +o: U32
  for +g: U32
  for +s: U32
  for +v: Nat
  for +c: Nat
  for +j: Nat
  for +ok: D.Speed(o, g, s, v, c)
  for +wide: D.Wide(o, v, c, j)
  for +e: E
  for +nap: Nat
  for +w: B.Work
  for +some: T.Le(1n, D.many(d))
  for +row: D.Row(o, v, c, D.item_of(at(e)), d, load)
  for +tall: T.Le(D.rear(d), 1n+D.roof(D.many(d), j, c))
  for +i: P(e, D.many(d), w)
  Left(~E, ~P, ~at, e, o, v, c, j, A.pred(D.rear(d)), B.roll(load, nap, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w))

def roll_is(E, P, at, pass, load, d, o, g, s, v, c, j, ok, wide, e, nap, w, some, row, tall, i):
  match load d:
    case M.Empty{} D.D0{}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, 0n, B.roll(M.Empty{}, nap, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)), A.false_true(some))
    case M.One{+a, +p} D.D1{+ea}:
      +tp = {D.item_in(o, v, D.item_of(at(e)), a, p, ea, row) : T.Below(p, M.one())}
      one_is(~E, ~P, ~at, ~pass, o, g, s, v, c, j, ok, wide, e, a, M.lead(p, s, M.one()), A.pred(ea), A.pred(ea), w, D.item_kind(o, v, D.item_of(at(e)), a, p, ea, row),
        D.cut_in(M.lower(M.rounded((p + s : U32)), M.one())), D.fall_near(o, g, p, s, v, c, ea, ok, tp, D.item_near(o, v, D.item_of(at(e)), a, p, ea, row)), A.le_refl(A.pred(ea)), D.pred_le(ea, j, tall), i)
    case M.Two{+a, +p, +b, +q} D.D2{+ea, +f}:
      +ia = {D.item1(o, v, c, D.item_of(at(e)), a, p, b, q, ea, f, row) : D.Item(o, v, D.item_of(at(e)), a, p, ea)}
      two_is(~E, ~P, ~at, ~pass, o, g, s, v, c, j, ok, wide, e, a, M.lead(p, s, M.one()), b, q, ea, f, A.pred(f), w, D.item_kind(o, v, D.item_of(at(e)), a, p, ea, ia),
        D.cut_in(M.lower(M.rounded((p + s : U32)), M.one())), D.fall_near(o, g, p, s, v, c, ea, ok, D.item_in(o, v, D.item_of(at(e)), a, p, ea, ia), D.item_near(o, v, D.item_of(at(e)), a, p, ea, ia)),
        D.item2(o, v, c, D.item_of(at(e)), a, p, b, q, ea, f, row), D.gap2(o, v, c, D.item_of(at(e)), a, p, b, q, ea, f, row), A.le_refl(A.pred(f)), D.pred_le(f, Nat.add(j, c), tall), i)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D3{+ea, +f, +n}:
      +ia = {D.first3(o, v, c, D.item_of(at(e)), a, p, b, q, k, r, ea, f, n, row) : D.Item(o, v, D.item_of(at(e)), a, p, ea)}
      three_is(~E, ~P, ~at, ~pass, o, g, s, v, c, j, ok, wide, e, a, M.lead(p, s, M.one()), b, q, k, r, ea, f, n, A.pred(n), w, D.item_kind(o, v, D.item_of(at(e)), a, p, ea, ia),
        D.cut_in(M.lower(M.rounded((p + s : U32)), M.one())), D.fall_near(o, g, p, s, v, c, ea, ok, D.item_in(o, v, D.item_of(at(e)), a, p, ea, ia), D.item_near(o, v, D.item_of(at(e)), a, p, ea, ia)),
        D.second3(o, v, c, D.item_of(at(e)), a, p, b, q, k, r, ea, f, n, row), D.third3(o, v, c, D.item_of(at(e)), a, p, b, q, k, r, ea, f, n, row),
        D.gap3(o, v, c, D.item_of(at(e)), a, p, b, q, k, r, ea, f, n, row), D.gap3b(o, v, c, D.item_of(at(e)), a, p, b, q, k, r, ea, f, n, row), A.le_refl(A.pred(n)), D.pred_le(n, Nat.add(Nat.add(j, c), c), tall), i)
    case M.Empty{} D.D1{+ea}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(D.rear(D.D1{ea})), B.roll(M.Empty{}, nap, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)), row)
    case M.Empty{} D.D2{+ea, +f}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(D.rear(D.D2{ea, f})), B.roll(M.Empty{}, nap, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)), row)
    case M.Empty{} D.D3{+ea, +f, +n}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(D.rear(D.D3{ea, f, n})), B.roll(M.Empty{}, nap, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)), row)
    case M.One{+a, +p} D.D0{}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(D.rear(D.D0{})), B.roll(M.One{a, p}, nap, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)), row)
    case M.One{+a, +p} D.D2{+ea, +f}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(D.rear(D.D2{ea, f})), B.roll(M.One{a, p}, nap, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)), row)
    case M.One{+a, +p} D.D3{+ea, +f, +n}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(D.rear(D.D3{ea, f, n})), B.roll(M.One{a, p}, nap, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)), row)
    case M.Two{+a, +p, +b, +q} D.D0{}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(D.rear(D.D0{})), B.roll(M.Two{a, p, b, q}, nap, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)), row)
    case M.Two{+a, +p, +b, +q} D.D1{+ea}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(D.rear(D.D1{ea})), B.roll(M.Two{a, p, b, q}, nap, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)), row)
    case M.Two{+a, +p, +b, +q} D.D3{+ea, +f, +n}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(D.rear(D.D3{ea, f, n})), B.roll(M.Two{a, p, b, q}, nap, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D0{}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(D.rear(D.D0{})), B.roll(M.Three{a, p, b, q, k, r}, nap, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D1{+ea}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(D.rear(D.D1{ea})), B.roll(M.Three{a, p, b, q, k, r}, nap, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D2{+ea, +f}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(D.rear(D.D2{ea, f})), B.roll(M.Three{a, p, b, q, k, r}, nap, s, M.one(), D.parts_of(at(e)), D.tick_of(at(e)), D.lane_of(at(e)), w)), row)
