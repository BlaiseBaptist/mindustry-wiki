import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./Timing.bend as T
import ./Drift.bend as Dr
import ./GenAutoSpot.bend as Sp

# The belt: its plant, the tick, its index, the block it faces and its item.
type Site is Data:
  Site{parts: +List<G.Part>, t: B.Tick, me: Nat, front: Maybe<&2, Nat>, rot: Game.Rot, item: Nat}

def parts_of(x: Site) -> +List<G.Part>:
  match x:
    case Site{parts, t, me, front, rot, item}:
      parts

def tick_of(x: Site) -> B.Tick:
  match x:
    case Site{parts, t, me, front, rot, item}:
      t

def item_of(x: Site) -> Nat:
  match x:
    case Site{parts, t, me, front, rot, item}:
      item

def front_of(x: Site) -> Maybe<&2, Nat>:
  match x:
    case Site{parts, t, me, front, rot, item}:
      front

def rot_of(x: Site) -> Game.Rot:
  match x:
    case Site{parts, t, me, front, rot, item}:
      rot

def me_of(x: Site) -> Nat:
  match x:
    case Site{parts, t, me, front, rot, item}:
      me

def lane_of(+x: Site) -> B.Lane:
  B.Lane{me_of(x), front_of(x), rot_of(x)}

def giver(+x: Site) -> B.From:
  B.From{me_of(x), True{}, False{}, False{}, False{}, False{}}

# Where an item can end that leaves the belt.
def doors(+x: Site) -> +List<Mo.Door>:
  Mo.outs(3n, parts_of(x), front_of(x), G.part_at(parts_of(x), front_of(x)), rot_of(x), giver(x), item_of(x))

# v is w with one item of the belt handed on.
def Passes(+x: Site, +w: G.Work, +v: G.Work) -> Type:
  Mo.Landing(parts_of(x), tick_of(x), item_of(x), doors(x), w, v)

def Held(+x: Site, +c: Nat, +j: Nat, +d: Dr.Due, +w: G.Work) -> Data:
  M.Both({d == Dr.jam(d, c, j) : Dr.Due}, M.Both(T.Le(1n, Dr.many(d)), {Mo.any(doors(x), G.cells_of(w), item_of(x)) == False{} : Bool}))

# What a visit leaves: a row whose last deadline is at most last, or a jam.
# P(e, n, w): what the print keeps while n items are on the belt.
def Left(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Site, +e: E, +o: U32, +v: Nat, +c: Nat, +j: Nat, +last: Nat, r: G.Moved) -> Type:
  match r:
    case G.Moved{G.Belt{+load, +low, +nap}, +w}:
      &d:Dr.Due -> (Sp.Row(o, v, c, item_of(at(e)), d, load) & ({low == Sp.lowest(load) : U32} & ({nap == 0n : Nat} &
        (P(e, Dr.many(d), w) & (T.Le(Dr.rear(d), Dr.roof(Dr.many(d), j, c)) & (M.Both(T.Le(Dr.rear(d), last), Dr.Alive(d)) | Held(at(e), c, j, d, w)))))))
    case o2:
      Empty

def item_kind(+o: U32, +v: Nat, +it: Nat, +a: Nat, +p: U32, +e: Nat, x: Sp.Item(o, v, it, a, p, e)) -> {a == it : Nat}:
  (i, (t, n)) = x
  i

def item_in(+o: U32, +v: Nat, +it: Nat, +a: Nat, +p: U32, +e: Nat, x: Sp.Item(o, v, it, a, p, e)) -> T.Below(p, M.one()):
  (i, (t, n)) = x
  t

def item_near(+o: U32, +v: Nat, +it: Nat, +a: Nat, +p: U32, +e: Nat, x: Sp.Item(o, v, it, a, p, e)) -> Dr.Near(o, p, Nat.mul(e, v)):
  (i, (t, n)) = x
  n

# Any deadline of 1n+j or more is right for an item anywhere on the belt.
def tidy(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Dr.Speed(o, g, s, v, c), +wide: Dr.Wide(o, v, c, j), +it: Nat, +b: Nat, +q: U32, +f: Nat, +top: Nat, +ib: Sp.Item(o, v, it, b, q, f), +far: T.Le(1n+j, top)) ->
    Sp.Item(o, v, it, b, q, Dr.lesser(f, top)):
  (item_kind(o, v, it, b, q, f, ib), (item_in(o, v, it, b, q, f, ib),
    Dr.least_near(Nat.is_le(f, top), o, q, v, f, top, item_near(o, v, it, b, q, f, ib), Dr.longer(o, q, v, 1n+j, top, Dr.afar(o, q, v, c, j, wide), far))))

# ---- One item left ----
def one_go(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Site,
  ~valves: @+e:E -> @+n:Nat -> @+w:G.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), G.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:G.Work -> @+v:G.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Dr.Speed(o, g, s, v, c), +wide: Dr.Wide(o, v, c, j), +e: E, +a: Nat, +p: U32, +f: Nat, +last: Nat, +w: G.Work,
  +it: {a == item_of(at(e)) : Nat}, +tp: T.Below(p, M.one()), +h: Dr.Near(o, p, Nat.mul(f, v)), +fit: T.Le(f, last), +under: T.Le(f, j), +i: P(e, 1n, w),
  +en: {U32.is_le(M.one(), p) == True{} : Bool}, +got: Maybe<&2, G.Work>, gv: Mo.Given(parts_of(at(e)), tick_of(at(e)), item_of(at(e)), doors(at(e)), w, got)) -> Left(~E, ~P, ~at, e, o, v, c, j, last, G.one.go(got, a, p, w)):
  match gv:
    case Inl{x}:
      (none, dry) = x
      %Equal.sym(Maybe<&2, G.Work>, got, None{}, none) : Left(~E, ~P, ~at, e, o, v, c, j, last, G.one.go(_, a, p, w))
      (Dr.D1{0n}, ((it, (tp, Dr.ended(o, p, v, Dr.speed_one(o, g, s, v, c, ok), en))), ({==}, ({==}, (i, (A.zero_le(j), Inr{({==}, ({==}, dry))}))))))
    case Inr{x}:
      (+u, y) = x
      (some, l) = y
      %Equal.sym(Maybe<&2, G.Work>, got, Some{u}, some) : Left(~E, ~P, ~at, e, o, v, c, j, last, G.one.go(_, a, p, w))
      (Dr.D0{}, (Unit{}, ({==}, ({==}, (pass(e, 0n, w, u, i, l), ({==}, Inl{(A.zero_le(last), Unit{})}))))))

def one_end(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Site,
  ~valves: @+e:E -> @+n:Nat -> @+w:G.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), G.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:G.Work -> @+v:G.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Dr.Speed(o, g, s, v, c), +wide: Dr.Wide(o, v, c, j), +e: E, +a: Nat, +p: U32, +f: Nat, +last: Nat, +w: G.Work,
  +it: {a == item_of(at(e)) : Nat}, +tp: T.Below(p, M.one()), +h: Dr.Near(o, p, Nat.mul(f, v)), +fit: T.Le(f, last), +under: T.Le(f, j), +i: P(e, 1n, w),
  b: Bool, +en: {U32.is_le(M.one(), p) == b : Bool}) -> Left(~E, ~P, ~at, e, o, v, c, j, last, G.one.go(G.exits(b, parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), a, w), a, p, w)):
  match b:
    case False{}:
      (Dr.D1{f}, ((it, (tp, h)), ({==}, ({==}, (i, (under, Inl{(fit, Dr.still_to_go(f, o, p, v, Dr.speed_one(o, g, s, v, c, ok), h, en))}))))))
    case True{}:
      %Equal.sym(Nat, a, item_of(at(e)), it) : Left(~E, ~P, ~at, e, o, v, c, j, last, G.one.go(G.exits(True{}, parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), _, w), a, p, w))
      one_go(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, f, last, w, it, tp, h, fit, under, i, en, G.give(parts_of(at(e)), tick_of(at(e)), front_of(at(e)), rot_of(at(e)), giver(at(e)), item_of(at(e)), w),
        Mo.give_is(parts_of(at(e)), tick_of(at(e)), front_of(at(e)), rot_of(at(e)), giver(at(e)), item_of(at(e)), w, valves(e, 1n, w, i)))

def one_is(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Site,
  ~valves: @+e:E -> @+n:Nat -> @+w:G.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), G.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:G.Work -> @+v:G.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Dr.Speed(o, g, s, v, c), +wide: Dr.Wide(o, v, c, j), +e: E, +a: Nat, +p: U32, +f: Nat, +last: Nat, +w: G.Work,
  +it: {a == item_of(at(e)) : Nat}, +tp: T.Below(p, M.one()), +h: Dr.Near(o, p, Nat.mul(f, v)), +fit: T.Le(f, last), +under: T.Le(f, j), +i: P(e, 1n, w)) ->
    Left(~E, ~P, ~at, e, o, v, c, j, last, G.move1(a, p, parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)):
  one_end(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, f, last, w, it, tp, h, fit, under, i, U32.is_le(M.one(), p), {==})

# A follower behind a lead that is stuck at the end.
def behind_jam(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Dr.Speed(o, g, s, v, c), +wide: Dr.Wide(o, v, c, j), +it: Nat, +b: Nat, +q: U32, +p: U32, +f: Nat, +n: Nat, +ea: Nat, +ib: Sp.Item(o, v, it, b, q, f),
  +tp: T.Below(p, M.one()), +hp: Dr.Near(o, p, Nat.mul(ea, v)), +low: T.Le(j, n), +apart: T.Le(Nat.add(ea, c), n)) ->
    Sp.Item(o, v, it, b, M.follow(q, p, s, M.one()), n):
  +tq = {item_in(o, v, it, b, q, f, ib) : T.Below(q, M.one())}
  (item_kind(o, v, it, b, q, f, ib), (Dr.cut_in(M.lower(M.rounded((q + M.lower(M.above(M.above(p, M.gap()), q), s) : U32)), M.one())),
    Dr.follow_due(o, g, q, p, s, v, c, 1n+j, ea, n, ok, tq, tp, Dr.afar(o, q, v, c, j, wide), hp, low, apart)))

# The same behind one that moves on.
def behind_free(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Dr.Speed(o, g, s, v, c), +wide: Dr.Wide(o, v, c, j), +it: Nat, +b: Nat, +q: U32, +p: U32, +f: Nat, +ea: Nat, +ib: Sp.Item(o, v, it, b, q, 1n+f),
  +tp: T.Below(p, M.one()), +hp: Dr.Near(o, p, Nat.mul(ea, v)), +apart: T.Le(Nat.add(ea, c), f)) ->
    Sp.Item(o, v, it, b, M.follow(q, p, s, M.one()), f):
  +tq = {item_in(o, v, it, b, q, 1n+f, ib) : T.Below(q, M.one())}
  (item_kind(o, v, it, b, q, 1n+f, ib), (Dr.cut_in(M.lower(M.rounded((q + M.lower(M.above(M.above(p, M.gap()), q), s) : U32)), M.one())),
    Dr.follow_due(o, g, q, p, s, v, c, 1n+f, ea, f, ok, tq, tp, item_near(o, v, it, b, q, 1n+f, ib), hp, A.le_refl(1n+f), apart)))

# ---- Two items left ----
def two_go(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Site,
  ~valves: @+e:E -> @+n:Nat -> @+w:G.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), G.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:G.Work -> @+v:G.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Dr.Speed(o, g, s, v, c), +wide: Dr.Wide(o, v, c, j), +e: E, +a: Nat, +p: U32, +b: Nat, +q: U32, +ea: Nat, +f: Nat, +last: Nat, +w: G.Work,
  +it: {a == item_of(at(e)) : Nat}, +tp: T.Below(p, M.one()), +h: Dr.Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: Sp.Item(o, v, item_of(at(e)), b, q, f), +apart: T.Le(Nat.add(ea, c), f), +fit: T.Le(A.pred(f), last), +under: T.Le(A.pred(f), Nat.add(j, c)), +i: P(e, 2n, w),
  +en: {U32.is_le(M.one(), p) == True{} : Bool}, +got: Maybe<&2, G.Work>, gv: Mo.Given(parts_of(at(e)), tick_of(at(e)), item_of(at(e)), doors(at(e)), w, got)) ->
    Left(~E, ~P, ~at, e, o, v, c, j, last, G.two.go(got, a, p, b, q, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)):
  match gv:
    case Inl{x}:
      (none, dry) = x
      +hz = {Dr.ended(o, p, v, Dr.speed_one(o, g, s, v, c, ok), en) : Dr.Near(o, p, Nat.mul(0n, v))}
      %Equal.sym(Maybe<&2, G.Work>, got, None{}, none) : Left(~E, ~P, ~at, e, o, v, c, j, last, G.two.go(_, a, p, b, q, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w))
      (Dr.D2{0n, j}, (((it, (tp, hz)),
          (behind_jam(o, g, s, v, c, j, ok, wide, item_of(at(e)), b, q, p, f, j, 0n, ib, tp, hz, A.le_refl(j), Dr.snd(T.Le(T.val(o), Nat.mul(1n+j, v)), T.Le(c, j), wide)),
            Dr.snd(T.Le(T.val(o), Nat.mul(1n+j, v)), T.Le(c, j), wide))),
        ({==}, ({==}, (i, (A.le_add_r(j, c), Inr{({==}, ({==}, dry))}))))))
    case Inr{x}:
      (+u, y) = x
      (some, l) = y
      +tq = {item_in(o, v, item_of(at(e)), b, q, f, ib) : T.Below(q, M.one())}
      +f2 = {Dr.lesser(f, 1n+j) : Nat}
      +ib2 = {tidy(o, g, s, v, c, j, ok, wide, item_of(at(e)), b, q, f, 1n+j, ib, A.le_refl(1n+j)) : Sp.Item(o, v, item_of(at(e)), b, q, f2)}
      %Equal.sym(Maybe<&2, G.Work>, got, Some{u}, some) : Left(~E, ~P, ~at, e, o, v, c, j, last, G.two.go(_, a, p, b, q, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w))
      one_is(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, b, M.lead(q, s, M.one()), A.pred(f2), last, u, item_kind(o, v, item_of(at(e)), b, q, f, ib),
        Dr.cut_in(M.lower(M.rounded((q + s : U32)), M.one())), Dr.fall_near(o, g, q, s, v, c, f2, ok, tq, item_near(o, v, item_of(at(e)), b, q, f2, ib2)),
        A.le_trans(A.pred(f2), A.pred(f), last, Dr.pred_mono(f2, f, Dr.low_x(f, 1n+j)), fit), Dr.pred_le(f2, j, Dr.low_y(f, 1n+j)),
        pass(e, 1n, w, u, i, l))

def two_free(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Site,
  ~valves: @+e:E -> @+n:Nat -> @+w:G.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), G.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:G.Work -> @+v:G.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Dr.Speed(o, g, s, v, c), +wide: Dr.Wide(o, v, c, j), +e: E, +a: Nat, +p: U32, +b: Nat, +q: U32, ea: Nat, f: Nat, +last: Nat, +w: G.Work,
  +it: {a == item_of(at(e)) : Nat}, +tp: T.Below(p, M.one()), +h: Dr.Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: Sp.Item(o, v, item_of(at(e)), b, q, f), +apart: T.Le(Nat.add(ea, c), f), +fit: T.Le(A.pred(f), last), +under: T.Le(A.pred(f), Nat.add(j, c)), +i: P(e, 2n, w),
  +en: {U32.is_le(M.one(), p) == False{} : Bool}) -> Left(~E, ~P, ~at, e, o, v, c, j, last, G.two.go(None{}, a, p, b, q, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)):
  match ea f:
    case 0n +f:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, last, G.two.go(None{}, a, p, b, q, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), Dr.at_end(o, p, Dr.speed_one(o, g, s, v, c, ok), h, en))
    case 1n+k 0n:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, last, G.two.go(None{}, a, p, b, q, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), A.false_true(apart))
    case 1n++k 1n++m:
      (Dr.D2{k, m}, (((it, (tp, h)), (behind_free(o, g, s, v, c, j, ok, wide, item_of(at(e)), b, q, p, m, k, ib, tp, h, apart), apart)), ({==}, ({==}, (i, (under, Inl{(fit, Unit{})}))))))

def two_end(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Site,
  ~valves: @+e:E -> @+n:Nat -> @+w:G.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), G.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:G.Work -> @+v:G.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Dr.Speed(o, g, s, v, c), +wide: Dr.Wide(o, v, c, j), +e: E, +a: Nat, +p: U32, +b: Nat, +q: U32, +ea: Nat, +f: Nat, +last: Nat, +w: G.Work,
  +it: {a == item_of(at(e)) : Nat}, +tp: T.Below(p, M.one()), +h: Dr.Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: Sp.Item(o, v, item_of(at(e)), b, q, f), +apart: T.Le(Nat.add(ea, c), f), +fit: T.Le(A.pred(f), last), +under: T.Le(A.pred(f), Nat.add(j, c)), +i: P(e, 2n, w),
  b2: Bool, +en: {U32.is_le(M.one(), p) == b2 : Bool}) ->
    Left(~E, ~P, ~at, e, o, v, c, j, last, G.two.go(G.exits(b2, parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), a, w), a, p, b, q, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)):
  match b2:
    case False{}:
      two_free(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, b, q, ea, f, last, w, it, tp, h, ib, apart, fit, under, i, en)
    case True{}:
      %Equal.sym(Nat, a, item_of(at(e)), it) : Left(~E, ~P, ~at, e, o, v, c, j, last, G.two.go(G.exits(True{}, parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), _, w), a, p, b, q, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w))
      two_go(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, b, q, ea, f, last, w, it, tp, h, ib, apart, fit, under, i, en, G.give(parts_of(at(e)), tick_of(at(e)), front_of(at(e)), rot_of(at(e)), giver(at(e)), item_of(at(e)), w),
        Mo.give_is(parts_of(at(e)), tick_of(at(e)), front_of(at(e)), rot_of(at(e)), giver(at(e)), item_of(at(e)), w, valves(e, 2n, w, i)))

def two_is(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Site,
  ~valves: @+e:E -> @+n:Nat -> @+w:G.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), G.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:G.Work -> @+v:G.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Dr.Speed(o, g, s, v, c), +wide: Dr.Wide(o, v, c, j), +e: E, +a: Nat, +p: U32, +b: Nat, +q: U32, +ea: Nat, +f: Nat, +last: Nat, +w: G.Work,
  +it: {a == item_of(at(e)) : Nat}, +tp: T.Below(p, M.one()), +h: Dr.Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: Sp.Item(o, v, item_of(at(e)), b, q, f), +apart: T.Le(Nat.add(ea, c), f), +fit: T.Le(A.pred(f), last), +under: T.Le(A.pred(f), Nat.add(j, c)), +i: P(e, 2n, w)) -> Left(~E, ~P, ~at, e, o, v, c, j, last, G.move2(a, p, b, q, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)):
  two_end(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, b, q, ea, f, last, w, it, tp, h, ib, apart, fit, under, i, U32.is_le(M.one(), p), {==})

# ---- Three items ----
def three_go(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Site,
  ~valves: @+e:E -> @+n:Nat -> @+w:G.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), G.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:G.Work -> @+v:G.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Dr.Speed(o, g, s, v, c), +wide: Dr.Wide(o, v, c, j), +e: E, +a: Nat, +p: U32, +b: Nat, +q: U32, +k: Nat, +r: U32, +ea: Nat, +f: Nat, +n: Nat, +last: Nat, +w: G.Work,
  +it: {a == item_of(at(e)) : Nat}, +tp: T.Below(p, M.one()), +h: Dr.Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: Sp.Item(o, v, item_of(at(e)), b, q, f), +ik: Sp.Item(o, v, item_of(at(e)), k, r, n), +apart: T.Le(Nat.add(ea, c), f), +apart2: T.Le(Nat.add(f, c), n),
  +fit: T.Le(A.pred(n), last), +under: T.Le(A.pred(n), Nat.add(Nat.add(j, c), c)), +i: P(e, 3n, w),
  +en: {U32.is_le(M.one(), p) == True{} : Bool}, +got: Maybe<&2, G.Work>, gv: Mo.Given(parts_of(at(e)), tick_of(at(e)), item_of(at(e)), doors(at(e)), w, got)) ->
    Left(~E, ~P, ~at, e, o, v, c, j, last, G.three.go(got, a, p, b, q, k, r, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)):
  match gv:
    case Inl{x}:
      (none, dry) = x
      +cj = {Dr.snd(T.Le(T.val(o), Nat.mul(1n+j, v)), T.Le(c, j), wide) : T.Le(c, j)}
      +hz = {Dr.ended(o, p, v, Dr.speed_one(o, g, s, v, c, ok), en) : Dr.Near(o, p, Nat.mul(0n, v))}
      +q2 = {M.follow(q, p, s, M.one()) : U32}
      +second = {behind_jam(o, g, s, v, c, j, ok, wide, item_of(at(e)), b, q, p, f, j, 0n, ib, tp, hz, A.le_refl(j), cj) : Sp.Item(o, v, item_of(at(e)), b, q2, j)}
      %Equal.sym(Maybe<&2, G.Work>, got, None{}, none) : Left(~E, ~P, ~at, e, o, v, c, j, last, G.three.go(_, a, p, b, q, k, r, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w))
      (Dr.D3{0n, j, Nat.add(j, c)}, (((it, (tp, hz)), (second,
          (behind_jam(o, g, s, v, c, j, ok, wide, item_of(at(e)), k, r, q2, n, Nat.add(j, c), j, ik, item_in(o, v, item_of(at(e)), b, q2, j, second), item_near(o, v, item_of(at(e)), b, q2, j, second),
            A.le_add_r(j, c), A.le_refl(Nat.add(j, c))), (cj, A.le_refl(Nat.add(j, c)))))),
        ({==}, ({==}, (i, (A.le_add_r(Nat.add(j, c), c), Inr{({==}, ({==}, dry))}))))))
    case Inr{x}:
      (+u, y) = x
      (some, l) = y
      +tq = {item_in(o, v, item_of(at(e)), b, q, f, ib) : T.Below(q, M.one())}
      +f2 = {Dr.lesser(f, 1n+j) : Nat}
      +n2 = {Dr.lesser(n, 1n+Nat.add(j, c)) : Nat}
      +ib2 = {tidy(o, g, s, v, c, j, ok, wide, item_of(at(e)), b, q, f, 1n+j, ib, A.le_refl(1n+j)) : Sp.Item(o, v, item_of(at(e)), b, q, f2)}
      +ik2 = {tidy(o, g, s, v, c, j, ok, wide, item_of(at(e)), k, r, n, 1n+Nat.add(j, c), ik, A.le_add_r(j, c)) : Sp.Item(o, v, item_of(at(e)), k, r, n2)}
      %Equal.sym(Maybe<&2, G.Work>, got, Some{u}, some) : Left(~E, ~P, ~at, e, o, v, c, j, last, G.three.go(_, a, p, b, q, k, r, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w))
      two_is(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, b, M.lead(q, s, M.one()), k, r, f2, n2, last, u, item_kind(o, v, item_of(at(e)), b, q, f, ib),
        Dr.cut_in(M.lower(M.rounded((q + s : U32)), M.one())), Dr.fall_near(o, g, q, s, v, c, f2, ok, tq, item_near(o, v, item_of(at(e)), b, q, f2, ib2)), ik2,
        Dr.lesser_apart(Nat.is_le(n, 1n+Nat.add(j, c)), f, n, 1n+j, c, apart2),
        A.le_trans(A.pred(n2), A.pred(n), last, Dr.pred_mono(n2, n, Dr.low_x(n, 1n+Nat.add(j, c))), fit), Dr.pred_le(n2, Nat.add(j, c), Dr.low_y(n, 1n+Nat.add(j, c))),
        pass(e, 2n, w, u, i, l))

def three_free(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Site,
  ~valves: @+e:E -> @+n:Nat -> @+w:G.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), G.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:G.Work -> @+v:G.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Dr.Speed(o, g, s, v, c), +wide: Dr.Wide(o, v, c, j), +e: E, +a: Nat, +p: U32, +b: Nat, +q: U32, +k: Nat, +r: U32, ea: Nat, f: Nat, n: Nat, +last: Nat, +w: G.Work,
  +it: {a == item_of(at(e)) : Nat}, +tp: T.Below(p, M.one()), +h: Dr.Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: Sp.Item(o, v, item_of(at(e)), b, q, f), +ik: Sp.Item(o, v, item_of(at(e)), k, r, n), +apart: T.Le(Nat.add(ea, c), f), +apart2: T.Le(Nat.add(f, c), n),
  +fit: T.Le(A.pred(n), last), +under: T.Le(A.pred(n), Nat.add(Nat.add(j, c), c)), +i: P(e, 3n, w),
  +en: {U32.is_le(M.one(), p) == False{} : Bool}) -> Left(~E, ~P, ~at, e, o, v, c, j, last, G.three.go(None{}, a, p, b, q, k, r, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)):
  match ea f n:
    case 0n +f +n:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, last, G.three.go(None{}, a, p, b, q, k, r, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), Dr.at_end(o, p, Dr.speed_one(o, g, s, v, c, ok), h, en))
    case 1n+z 0n +n:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, last, G.three.go(None{}, a, p, b, q, k, r, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), A.false_true(apart))
    case 1n+z 1n+m 0n:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, last, G.three.go(None{}, a, p, b, q, k, r, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), A.false_true(apart2))
    case 1n++z 1n++m 1n++x:
      +q2 = {M.follow(q, p, s, M.one()) : U32}
      +second = {behind_free(o, g, s, v, c, j, ok, wide, item_of(at(e)), b, q, p, m, z, ib, tp, h, apart) : Sp.Item(o, v, item_of(at(e)), b, q2, m)}
      (Dr.D3{z, m, x}, (((it, (tp, h)), (second,
          (behind_free(o, g, s, v, c, j, ok, wide, item_of(at(e)), k, r, q2, x, m, ik, item_in(o, v, item_of(at(e)), b, q2, m, second), item_near(o, v, item_of(at(e)), b, q2, m, second), apart2),
            (apart, apart2)))), ({==}, ({==}, (i, (under, Inl{(fit, Unit{})}))))))

def three_end(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Site,
  ~valves: @+e:E -> @+n:Nat -> @+w:G.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), G.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:G.Work -> @+v:G.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Dr.Speed(o, g, s, v, c), +wide: Dr.Wide(o, v, c, j), +e: E, +a: Nat, +p: U32, +b: Nat, +q: U32, +k: Nat, +r: U32, +ea: Nat, +f: Nat, +n: Nat, +last: Nat, +w: G.Work,
  +it: {a == item_of(at(e)) : Nat}, +tp: T.Below(p, M.one()), +h: Dr.Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: Sp.Item(o, v, item_of(at(e)), b, q, f), +ik: Sp.Item(o, v, item_of(at(e)), k, r, n), +apart: T.Le(Nat.add(ea, c), f), +apart2: T.Le(Nat.add(f, c), n),
  +fit: T.Le(A.pred(n), last), +under: T.Le(A.pred(n), Nat.add(Nat.add(j, c), c)), +i: P(e, 3n, w),
  b2: Bool, +en: {U32.is_le(M.one(), p) == b2 : Bool}) ->
    Left(~E, ~P, ~at, e, o, v, c, j, last, G.three.go(G.exits(b2, parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), a, w), a, p, b, q, k, r, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)):
  match b2:
    case False{}:
      three_free(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, b, q, k, r, ea, f, n, last, w, it, tp, h, ib, ik, apart, apart2, fit, under, i, en)
    case True{}:
      %Equal.sym(Nat, a, item_of(at(e)), it) : Left(~E, ~P, ~at, e, o, v, c, j, last, G.three.go(G.exits(True{}, parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), _, w), a, p, b, q, k, r, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w))
      three_go(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, b, q, k, r, ea, f, n, last, w, it, tp, h, ib, ik, apart, apart2, fit, under, i, en, G.give(parts_of(at(e)), tick_of(at(e)), front_of(at(e)), rot_of(at(e)), giver(at(e)), item_of(at(e)), w),
        Mo.give_is(parts_of(at(e)), tick_of(at(e)), front_of(at(e)), rot_of(at(e)), giver(at(e)), item_of(at(e)), w, valves(e, 3n, w, i)))

def three_is(~E: Data, ~P: E -> Nat -> G.Work -> Data, ~at: E -> Site,
  ~valves: @+e:E -> @+n:Nat -> @+w:G.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), G.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:G.Work -> @+v:G.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Dr.Speed(o, g, s, v, c), +wide: Dr.Wide(o, v, c, j), +e: E, +a: Nat, +p: U32, +b: Nat, +q: U32, +k: Nat, +r: U32, +ea: Nat, +f: Nat, +n: Nat, +last: Nat, +w: G.Work,
  +it: {a == item_of(at(e)) : Nat}, +tp: T.Below(p, M.one()), +h: Dr.Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: Sp.Item(o, v, item_of(at(e)), b, q, f), +ik: Sp.Item(o, v, item_of(at(e)), k, r, n), +apart: T.Le(Nat.add(ea, c), f), +apart2: T.Le(Nat.add(f, c), n),
  +fit: T.Le(A.pred(n), last), +under: T.Le(A.pred(n), Nat.add(Nat.add(j, c), c)), +i: P(e, 3n, w)) -> Left(~E, ~P, ~at, e, o, v, c, j, last, G.move3(a, p, b, q, k, r, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)):
  three_end(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, b, q, k, r, ea, f, n, last, w, it, tp, h, ib, ik, apart, apart2, fit, under, i, U32.is_le(M.one(), p), {==})

# ---- G.roll ----

# A visit of a belt with items on it. Every deadline falls by one, or the lead is
# stuck: then nobody took the item at the end of the visit, w.
law roll_is:
  for ~E: Data
  for ~P: E -> Nat -> G.Work -> Data
  for ~at: E -> Site
  for ~valves: @+e:E -> @+n:Nat -> @+w:G.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), G.cells_of(w))
  for ~pass: @+e:E -> @+n:Nat -> @+w:G.Work -> @+v:G.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v)
  for load: G.Load
  for d: Dr.Due
  for +o: U32
  for +g: U32
  for +s: U32
  for +v: Nat
  for +c: Nat
  for +j: Nat
  for +ok: Dr.Speed(o, g, s, v, c)
  for +wide: Dr.Wide(o, v, c, j)
  for +e: E
  for +nap: Nat
  for +w: G.Work
  for +some: T.Le(1n, Dr.many(d))
  for +row: Sp.Row(o, v, c, item_of(at(e)), d, load)
  for +tall: T.Le(Dr.rear(d), 1n+Dr.roof(Dr.many(d), j, c))
  for +i: P(e, Dr.many(d), w)
  Left(~E, ~P, ~at, e, o, v, c, j, A.pred(Dr.rear(d)), G.roll(load, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w))

def item1(+o: U32, +v: Nat, +c: Nat, +it: Nat, +a: Nat, +p: U32, +b: Nat, +q: U32, +e: Nat, +f: Nat,
  x: M.Both(Sp.Item(o, v, it, a, p, e), M.Both(Sp.Item(o, v, it, b, q, f), T.Le(Nat.add(e, c), f)))) -> Sp.Item(o, v, it, a, p, e):
  (i, (k, n)) = x
  i

def item2(+o: U32, +v: Nat, +c: Nat, +it: Nat, +a: Nat, +p: U32, +b: Nat, +q: U32, +e: Nat, +f: Nat,
  x: M.Both(Sp.Item(o, v, it, a, p, e), M.Both(Sp.Item(o, v, it, b, q, f), T.Le(Nat.add(e, c), f)))) -> Sp.Item(o, v, it, b, q, f):
  (i, (k, n)) = x
  k

def gap2(+o: U32, +v: Nat, +c: Nat, +it: Nat, +a: Nat, +p: U32, +b: Nat, +q: U32, +e: Nat, +f: Nat,
  x: M.Both(Sp.Item(o, v, it, a, p, e), M.Both(Sp.Item(o, v, it, b, q, f), T.Le(Nat.add(e, c), f)))) -> T.Le(Nat.add(e, c), f):
  (i, (k, n)) = x
  n

def first3(+o: U32, +v: Nat, +c: Nat, +it: Nat, +a: Nat, +p: U32, +b: Nat, +q: U32, +k: Nat, +r: U32, +e: Nat, +f: Nat, +h: Nat,
  x: M.Both(Sp.Item(o, v, it, a, p, e), M.Both(Sp.Item(o, v, it, b, q, f), M.Both(Sp.Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h)))))) -> Sp.Item(o, v, it, a, p, e):
  (i, (y, (z, (m, n)))) = x
  i

def second3(+o: U32, +v: Nat, +c: Nat, +it: Nat, +a: Nat, +p: U32, +b: Nat, +q: U32, +k: Nat, +r: U32, +e: Nat, +f: Nat, +h: Nat,
  x: M.Both(Sp.Item(o, v, it, a, p, e), M.Both(Sp.Item(o, v, it, b, q, f), M.Both(Sp.Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h)))))) -> Sp.Item(o, v, it, b, q, f):
  (i, (y, (z, (m, n)))) = x
  y

def third3(+o: U32, +v: Nat, +c: Nat, +it: Nat, +a: Nat, +p: U32, +b: Nat, +q: U32, +k: Nat, +r: U32, +e: Nat, +f: Nat, +h: Nat,
  x: M.Both(Sp.Item(o, v, it, a, p, e), M.Both(Sp.Item(o, v, it, b, q, f), M.Both(Sp.Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h)))))) -> Sp.Item(o, v, it, k, r, h):
  (i, (y, (z, (m, n)))) = x
  z

def gap3(+o: U32, +v: Nat, +c: Nat, +it: Nat, +a: Nat, +p: U32, +b: Nat, +q: U32, +k: Nat, +r: U32, +e: Nat, +f: Nat, +h: Nat,
  x: M.Both(Sp.Item(o, v, it, a, p, e), M.Both(Sp.Item(o, v, it, b, q, f), M.Both(Sp.Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h)))))) -> T.Le(Nat.add(e, c), f):
  (i, (y, (z, (m, n)))) = x
  m

def gap3b(+o: U32, +v: Nat, +c: Nat, +it: Nat, +a: Nat, +p: U32, +b: Nat, +q: U32, +k: Nat, +r: U32, +e: Nat, +f: Nat, +h: Nat,
  x: M.Both(Sp.Item(o, v, it, a, p, e), M.Both(Sp.Item(o, v, it, b, q, f), M.Both(Sp.Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h)))))) -> T.Le(Nat.add(f, c), h):
  (i, (y, (z, (m, n)))) = x
  n

def roll_is(E, P, at, valves, pass, load, d, o, g, s, v, c, j, ok, wide, e, nap, w, some, row, tall, i):
  match load d:
    case G.Empty{} Dr.D0{}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, 0n, G.roll(G.Empty{}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), A.false_true(some))
    case G.One{+a, +p} Dr.D1{+ea}:
      +tp = {item_in(o, v, item_of(at(e)), a, p, ea, row) : T.Below(p, M.one())}
      one_is(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, a, M.lead(p, s, M.one()), A.pred(ea), A.pred(ea), w, item_kind(o, v, item_of(at(e)), a, p, ea, row),
        Dr.cut_in(M.lower(M.rounded((p + s : U32)), M.one())), Dr.fall_near(o, g, p, s, v, c, ea, ok, tp, item_near(o, v, item_of(at(e)), a, p, ea, row)), A.le_refl(A.pred(ea)), Dr.pred_le(ea, j, tall), i)
    case G.Two{+a, +p, +b, +q} Dr.D2{+ea, +f}:
      +ia = {item1(o, v, c, item_of(at(e)), a, p, b, q, ea, f, row) : Sp.Item(o, v, item_of(at(e)), a, p, ea)}
      two_is(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, a, M.lead(p, s, M.one()), b, q, ea, f, A.pred(f), w, item_kind(o, v, item_of(at(e)), a, p, ea, ia),
        Dr.cut_in(M.lower(M.rounded((p + s : U32)), M.one())), Dr.fall_near(o, g, p, s, v, c, ea, ok, item_in(o, v, item_of(at(e)), a, p, ea, ia), item_near(o, v, item_of(at(e)), a, p, ea, ia)),
        item2(o, v, c, item_of(at(e)), a, p, b, q, ea, f, row), gap2(o, v, c, item_of(at(e)), a, p, b, q, ea, f, row), A.le_refl(A.pred(f)), Dr.pred_le(f, Nat.add(j, c), tall), i)
    case G.Three{+a, +p, +b, +q, +k, +r} Dr.D3{+ea, +f, +n}:
      +ia = {first3(o, v, c, item_of(at(e)), a, p, b, q, k, r, ea, f, n, row) : Sp.Item(o, v, item_of(at(e)), a, p, ea)}
      three_is(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, a, M.lead(p, s, M.one()), b, q, k, r, ea, f, n, A.pred(n), w, item_kind(o, v, item_of(at(e)), a, p, ea, ia),
        Dr.cut_in(M.lower(M.rounded((p + s : U32)), M.one())), Dr.fall_near(o, g, p, s, v, c, ea, ok, item_in(o, v, item_of(at(e)), a, p, ea, ia), item_near(o, v, item_of(at(e)), a, p, ea, ia)),
        second3(o, v, c, item_of(at(e)), a, p, b, q, k, r, ea, f, n, row), third3(o, v, c, item_of(at(e)), a, p, b, q, k, r, ea, f, n, row),
        gap3(o, v, c, item_of(at(e)), a, p, b, q, k, r, ea, f, n, row), gap3b(o, v, c, item_of(at(e)), a, p, b, q, k, r, ea, f, n, row), A.le_refl(A.pred(n)), Dr.pred_le(n, Nat.add(Nat.add(j, c), c), tall), i)
    case G.Empty{} Dr.D1{+ea}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(Dr.rear(Dr.D1{ea})), G.roll(G.Empty{}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
    case G.Empty{} Dr.D2{+ea, +f}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(Dr.rear(Dr.D2{ea, f})), G.roll(G.Empty{}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
    case G.Empty{} Dr.D3{+ea, +f, +n}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(Dr.rear(Dr.D3{ea, f, n})), G.roll(G.Empty{}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
    case G.One{+a, +p} Dr.D0{}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(Dr.rear(Dr.D0{})), G.roll(G.One{a, p}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
    case G.One{+a, +p} Dr.D2{+ea, +f}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(Dr.rear(Dr.D2{ea, f})), G.roll(G.One{a, p}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
    case G.One{+a, +p} Dr.D3{+ea, +f, +n}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(Dr.rear(Dr.D3{ea, f, n})), G.roll(G.One{a, p}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
    case G.Two{+a, +p, +b, +q} Dr.D0{}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(Dr.rear(Dr.D0{})), G.roll(G.Two{a, p, b, q}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
    case G.Two{+a, +p, +b, +q} Dr.D1{+ea}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(Dr.rear(Dr.D1{ea})), G.roll(G.Two{a, p, b, q}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
    case G.Two{+a, +p, +b, +q} Dr.D3{+ea, +f, +n}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(Dr.rear(Dr.D3{ea, f, n})), G.roll(G.Two{a, p, b, q}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
    case G.Three{+a, +p, +b, +q, +k, +r} Dr.D0{}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(Dr.rear(Dr.D0{})), G.roll(G.Three{a, p, b, q, k, r}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
    case G.Three{+a, +p, +b, +q, +k, +r} Dr.D1{+ea}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(Dr.rear(Dr.D1{ea})), G.roll(G.Three{a, p, b, q, k, r}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
    case G.Three{+a, +p, +b, +q, +k, +r} Dr.D2{+ea, +f}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(Dr.rear(Dr.D2{ea, f})), G.roll(G.Three{a, p, b, q, k, r}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
