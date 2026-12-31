import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidClock.bend as C
import ./FluidCraft.bend as Cr
import ./FluidDuo.bend as Du
import ./FluidDuoSums.bend as S
import ./FluidOne.bend as P
import ./FluidTick.bend as Tk
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T

# A whole tick of the two makers of FluidDuo.
# Written by explore/fluids/proof/pre.py from duotick.src, which duotick.py writes.

def went_less(t: Bool, +left: Nat, +new: Nat, +e: {t == False{} : Bool}, h: C.Went(t, left, new)) -> T.Le(1n+new, left):
  match t:
    case False{}:
      A.le_of_eq(1n+new, left, h)
    case True{}:
      Empty.absurd(T.Le(1n+new, left), A.true_false(e))

def ends_some(t: Bool, +left: Nat, +e: {t == False{} : Bool}, h: T.Le(1n, C.Ends(t, left))) -> T.Le(1n, left):
  match t:
    case False{}:
      h
    case True{}:
      Empty.absurd(T.Le(1n, left), A.true_false(e))

def over_seen(+z: C.Brew, +p: U32, +low: T.Under(p, C.full(z)), +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == False{} : Bool}) -> T.Le(1n, P.seen(z, p, C.cut(z, (C.stepped(z, p) - C.full(z) : U32)))):
  %Equal.sym(Bool, P.seen_as(C.by_tick(z), z, p, C.cut(z, (C.stepped(z, p) - C.full(z) : U32))), True{}, Cr.seen_over(C.by_tick(z), z, p, low, e)) : T.Le(1n, M.ones(_))
  {==}

def less_one(+left: Nat, +c: Nat, +o: T.Le(1n, left)) -> T.Le(1n+c, Nat.add(left, Nat.mul(1n, c))):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{1n, T.V{0n}}}}, [T.Claim{T.K{1n}, T.V{1n}}], [c, left], (o, Unit{}), {==})

def same_left(+left: Nat, +new: Nat, +c: Nat, +o: T.Le(1n+new, left)) -> T.Le(1n+new, Nat.add(left, Nat.mul(0n, c))):
  %Equal.sym(Nat, Nat.add(left, 0n), left, A.add_zero(left)) : T.Le(1n+new, _)
  o

# What a maker's turn does to its items a and its craft (left, p); s crafts are done.
def Did(+z: C.Brew, +a: Nat, +left: Nat, +p: U32, +a2: Nat, +left2: Nat, +p2: U32, +s: Nat) -> Data:
  M.Both({Nat.add(s, a2) == a : Nat}, M.Both(C.Wound(z, left2, p2), M.Both(T.Le(left2, C.span(z)), T.Le(s, P.seen(z, p, p2)))))

def Step(+z: C.Brew, +w: Bool, +a: Nat, +left: Nat, +p: U32, +a2: Nat, +left2: Nat, +p2: U32, +s: Nat) -> Type:
  Did(z, a, left, p, a2, left2, p2, s) & S.Used(w, C.span(z), a, left, left2, s)

def items(+z: C.Brew, +a: Nat, +left: Nat, +p: U32, +a2: Nat, +left2: Nat, +p2: U32, +s: Nat, h: Did(z, a, left, p, a2, left2, p2, s)) -> {Nat.add(s, a2) == a : Nat}:
  (x, more) = h
  x

def winds(+z: C.Brew, +a: Nat, +left: Nat, +p: U32, +a2: Nat, +left2: Nat, +p2: U32, +s: Nat, h: Did(z, a, left, p, a2, left2, p2, s)) -> C.Wound(z, left2, p2):
  (x, (y, more)) = h
  y

def short(+z: C.Brew, +a: Nat, +left: Nat, +p: U32, +a2: Nat, +left2: Nat, +p2: U32, +s: Nat, h: Did(z, a, left, p, a2, left2, p2, s)) -> T.Le(left2, C.span(z)):
  (x, (y, (o, more))) = h
  o

def counted(+z: C.Brew, +a: Nat, +left: Nat, +p: U32, +a2: Nat, +left2: Nat, +p2: U32, +s: Nat, h: Did(z, a, left, p, a2, left2, p2, s)) -> T.Le(s, P.seen(z, p, p2)):
  (x, (y, (o, more))) = h
  more


# ---- Maker 0 ----

def dump_same0(f: Bool, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +e: Nat, +y: U32, +j: G.Work) -> {G.dump(f, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, 0n, ws, G.Moved{G.Craft{P.maker(z), [e, 0n], y, 0n}, j}) == G.Moved{G.Craft{P.maker(z), [e, 0n], y, 0n}, j} : G.Moved}:
  match f:
    case True{}:
      {==}
    case False{}:
      {==}

def set0(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +c: G.Cell, +n5: Nat, +done: +List<Nat>, +todo: +List<Nat>, +b: Nat, +q: U32, +e0: Nat, +y0: U32, +e: Nat, +y: U32) -> {G.settle(0n, G.dump(fi, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, 0n, ws, G.Moved{G.Craft{P.maker(z), [e, 0n], y, 0n}, Du.work(z, e0, b, y0, q, c, n5, done, todo)})) == Du.work(z, e, b, y, q, c, n5, 0n <> done, todo) : G.Work}:
  %Equal.sym(G.Moved, G.dump(fi, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, 0n, ws, G.Moved{G.Craft{P.maker(z), [e, 0n], y, 0n}, Du.work(z, e0, b, y0, q, c, n5, done, todo)}), G.Moved{G.Craft{P.maker(z), [e, 0n], y, 0n}, Du.work(z, e0, b, y0, q, c, n5, done, todo)}, dump_same0(fi, z, ws, vs, fi, be, tt, w, e, y, Du.work(z, e0, b, y0, q, c, n5, done, todo))) : {G.settle(0n, _) == Du.work(z, e, b, y, q, c, n5, 0n <> done, todo) : G.Work}
  {==}

# j: what the turn comes to.
def Turned0(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +c: G.Cell, +n5: Nat, +done: +List<Nat>, +todo: +List<Nat>, +b: Nat, +q: U32, +e: Nat, +left: Nat, +y: U32, +j: G.Work) -> Type:
  &e2:Nat -> &left2:Nat -> &y2:U32 -> &s:Nat -> {j == Du.work(z, e2, b, y2, q, c, n5, 0n <> done, todo) : G.Work} & Step(z, w, e, left, y, e2, left2, y2, s)

def goes0(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +c: G.Cell, +n5: Nat, +done: +List<Nat>, +todo: +List<Nat>, +b: Nat, +q: U32, +m: Nat, +left: Nat, +y: U32, +nt: {C.by_tick(z) == False{} : Bool}, +most: T.Le(left, C.span(z)), next: M.Both(C.Went(C.by_tick(z), left, A.pred(left)), C.Wound(z, A.pred(left), C.cut(z, C.stepped(z, y))))) ->
    Turned0(z, ws, vs, fi, be, tt, True{}, c, n5, done, todo, b, q, 1n+m, left, y, G.settle(0n, G.dump(fi, Du.parts(z, ws, vs), B.Tick{fi, be, tt, True{}}, 0n, ws, G.Moved{G.Craft{P.maker(z), [1n+m, 0n], C.cut(z, C.stepped(z, y)), 0n}, Du.work(z, 1n+m, b, y, q, c, n5, done, todo)}))):
  (went, wound2) = next
  +less = {went_less(C.by_tick(z), left, A.pred(left), nt, went) : T.Le(1n+A.pred(left), left)}
  (1n+m, (A.pred(left), (C.cut(z, C.stepped(z, y)), (0n, (set0(z, ws, vs, fi, be, tt, True{}, c, n5, done, todo, b, q, 1n+m, y, 1n+m, C.cut(z, C.stepped(z, y))),
    (({==}, (wound2, (A.le_trans(A.pred(left), left, C.span(z), A.le_trans(A.pred(left), 1n+A.pred(left), left, A.le_succ(A.pred(left)), less), most), A.zero_le(P.seen(z, y, C.cut(z, C.stepped(z, y))))))), Inl{same_left(left, A.pred(left), C.span(z), less)}))))))

def over0(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +c: G.Cell, +n5: Nat, +done: +List<Nat>, +todo: +List<Nat>, +b: Nat, +q: U32, +m: Nat, +left: Nat, +y: U32, +ec: {U32.is_lt(C.stepped(z, y), C.full(z)) == False{} : Bool}, +nt: {C.by_tick(z) == False{} : Bool}, +low: T.Under(y, C.full(z)), end: M.Both(M.Both(T.Le(left, C.Ends(C.by_tick(z), left)), T.Le(1n, C.Ends(C.by_tick(z), left))), C.Wound(z, C.span(z), C.cut(z, (C.stepped(z, y) - C.full(z) : U32))))) ->
    Turned0(z, ws, vs, fi, be, tt, True{}, c, n5, done, todo, b, q, 1n+m, left, y, G.settle(0n, G.dump(fi, Du.parts(z, ws, vs), B.Tick{fi, be, tt, True{}}, 0n, ws, G.Moved{G.Craft{P.maker(z), [m, 0n], C.cut(z, (C.stepped(z, y) - C.full(z) : U32)), 0n}, Du.work(z, 1n+m, b, y, q, c, n5, done, todo)}))):
  ((all, some), wound2) = end
  (m, (C.span(z), (C.cut(z, (C.stepped(z, y) - C.full(z) : U32)), (1n, (set0(z, ws, vs, fi, be, tt, True{}, c, n5, done, todo, b, q, 1n+m, y, m, C.cut(z, (C.stepped(z, y) - C.full(z) : U32))),
    (({==}, (wound2, (A.le_refl(C.span(z)), over_seen(z, y, low, ec)))), Inl{less_one(left, C.span(z), ends_some(C.by_tick(z), left, nt, some))}))))))

def heats0(c0: Bool, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +c: G.Cell, +n5: Nat, +done: +List<Nat>, +todo: +List<Nat>, +b: Nat, +q: U32, +m: Nat, +left: Nat, +y: U32, +ec: {U32.is_lt(C.stepped(z, y), C.full(z)) == c0 : Bool}, +nt: {C.by_tick(z) == False{} : Bool}, +wound: C.Wound(z, left, y), +most: T.Le(left, C.span(z))) ->
    Turned0(z, ws, vs, fi, be, tt, True{}, c, n5, done, todo, b, q, 1n+m, left, y, G.settle(0n, G.dump(fi, Du.parts(z, ws, vs), B.Tick{fi, be, tt, True{}}, 0n, ws, G.heat(c0, P.maker(z), [1n+m, 0n], C.stepped(z, y), C.full(z), 0n, Du.parts(z, ws, vs), B.Tick{fi, be, tt, True{}}, 0n, ws, Du.work(z, 1n+m, b, y, q, c, n5, done, todo))))):
  match c0:
    case True{}:
      goes0(z, ws, vs, fi, be, tt, c, n5, done, todo, b, q, m, left, y, nt, most, C.wound_on(z, left, y, wound, ec))
    case False{}:
      %Equal.sym(Nat, Nat.sub(m, 0n), m, Cr.sub_zero(m)) : Turned0(z, ws, vs, fi, be, tt, True{}, c, n5, done, todo, b, q, 1n+m, left, y, G.settle(0n, G.dump(fi, Du.parts(z, ws, vs), B.Tick{fi, be, tt, True{}}, 0n, ws, G.Moved{G.Craft{P.maker(z), [_, 0n], C.cut(z, (C.stepped(z, y) - C.full(z) : U32)), 0n}, Du.work(z, 1n+m, b, y, q, c, n5, done, todo)})))
      over0(z, ws, vs, fi, be, tt, c, n5, done, todo, b, q, m, left, y, ec, nt, C.low_of(z, left, y, wound), C.wound_over(z, left, y, wound, ec))

def cooks0(c0: Bool, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +c: G.Cell, +n5: Nat, +done: +List<Nat>, +todo: +List<Nat>, +b: Nat, +q: U32, +ec: {c0 == True{} : Bool}, +m: Nat, +left: Nat, +y: U32, +nt: {C.by_tick(z) == False{} : Bool}, +wound: C.Wound(z, left, y), +most: T.Le(left, C.span(z))) ->
    Turned0(z, ws, vs, fi, be, tt, True{}, c, n5, done, todo, b, q, 1n+m, left, y, G.settle(0n, G.dump(fi, Du.parts(z, ws, vs), B.Tick{fi, be, tt, True{}}, 0n, ws, G.cook(c0, P.maker(z), [1n+m, 0n], y, 0n, C.gain(z), C.full(z), Du.parts(z, ws, vs), B.Tick{fi, be, tt, True{}}, 0n, ws, Du.work(z, 1n+m, b, y, q, c, n5, done, todo))))):
  match c0:
    case True{}:
      heats0(U32.is_lt(C.stepped(z, y), C.full(z)), z, ws, vs, fi, be, tt, c, n5, done, todo, b, q, m, left, y, {==}, nt, wound, most)
    case False{}:
      Empty.absurd(Turned0(z, ws, vs, fi, be, tt, True{}, c, n5, done, todo, b, q, 1n+m, left, y, G.settle(0n, G.dump(fi, Du.parts(z, ws, vs), B.Tick{fi, be, tt, True{}}, 0n, ws, G.cook(False{}, P.maker(z), [1n+m, 0n], y, 0n, C.gain(z), C.full(z), Du.parts(z, ws, vs), B.Tick{fi, be, tt, True{}}, 0n, ws, Du.work(z, 1n+m, b, y, q, c, n5, done, todo))))), A.false_true(ec))

def rests0(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +c: G.Cell, +n5: Nat, +done: +List<Nat>, +todo: +List<Nat>, +b: Nat, +q: U32, +e: Nat, +left: Nat, +y: U32, +wound: C.Wound(z, left, y), +most: T.Le(left, C.span(z)), idle: {e == 0n : Nat} | {w == False{} : Bool}) ->
    Turned0(z, ws, vs, fi, be, tt, w, c, n5, done, todo, b, q, e, left, y, G.settle(0n, G.dump(fi, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, 0n, ws, G.Moved{G.Craft{P.maker(z), [e, 0n], y, 0n}, Du.work(z, e, b, y, q, c, n5, done, todo)}))):
  (e, (left, (y, (0n, (set0(z, ws, vs, fi, be, tt, w, c, n5, done, todo, b, q, e, y, e, y), (({==}, (wound, (most, A.zero_le(P.seen(z, y, y))))), Inr{idle}))))))

def turn0(w: Bool, e: Nat, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +c: G.Cell, +n5: Nat, +done: +List<Nat>, +todo: +List<Nat>, +b: Nat, +q: U32, +left: Nat, +y: U32, +nt: {C.by_tick(z) == False{} : Bool}, +wound: C.Wound(z, left, y), +most: T.Le(left, C.span(z))) ->
    Turned0(z, ws, vs, fi, be, tt, w, c, n5, done, todo, b, q, e, left, y, G.visit(Some{G.Craft{P.maker(z), [e, 0n], y, 0n}}, Some{G.Oven{True{}, True{}, C.gain(z), C.full(z), ws}}, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, 0n, Du.work(z, e, b, y, q, c, n5, done, todo))):
  match w e:
    case False{} +e:
      rests0(z, ws, vs, fi, be, tt, False{}, c, n5, done, todo, b, q, e, left, y, wound, most, Inr{{==}})
    case True{} 0n:
      rests0(z, ws, vs, fi, be, tt, True{}, c, n5, done, todo, b, q, 0n, left, y, wound, most, Inl{{==}})
    case True{} 1n++m:
      cooks0((Nat.is_le(1n, 1n+m) && True{}), z, ws, vs, fi, be, tt, c, n5, done, todo, b, q, Cr.one_there(m), m, left, y, nt, wound, most)

# ---- Maker 1 ----

def dump_same1(f: Bool, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +e: Nat, +y: U32, +j: G.Work) -> {G.dump(f, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, 1n, vs, G.Moved{G.Craft{P.maker(z), [e, 0n], y, 0n}, j}) == G.Moved{G.Craft{P.maker(z), [e, 0n], y, 0n}, j} : G.Moved}:
  match f:
    case True{}:
      {==}
    case False{}:
      {==}

def set1(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +c: G.Cell, +n5: Nat, +done: +List<Nat>, +todo: +List<Nat>, +a: Nat, +p: U32, +e0: Nat, +y0: U32, +e: Nat, +y: U32) -> {G.settle(1n, G.dump(fi, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, 1n, vs, G.Moved{G.Craft{P.maker(z), [e, 0n], y, 0n}, Du.work(z, a, e0, p, y0, c, n5, done, todo)})) == Du.work(z, a, e, p, y, c, n5, 1n <> done, todo) : G.Work}:
  %Equal.sym(G.Moved, G.dump(fi, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, 1n, vs, G.Moved{G.Craft{P.maker(z), [e, 0n], y, 0n}, Du.work(z, a, e0, p, y0, c, n5, done, todo)}), G.Moved{G.Craft{P.maker(z), [e, 0n], y, 0n}, Du.work(z, a, e0, p, y0, c, n5, done, todo)}, dump_same1(fi, z, ws, vs, fi, be, tt, w, e, y, Du.work(z, a, e0, p, y0, c, n5, done, todo))) : {G.settle(1n, _) == Du.work(z, a, e, p, y, c, n5, 1n <> done, todo) : G.Work}
  {==}

# j: what the turn comes to.
def Turned1(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +c: G.Cell, +n5: Nat, +done: +List<Nat>, +todo: +List<Nat>, +a: Nat, +p: U32, +e: Nat, +left: Nat, +y: U32, +j: G.Work) -> Type:
  &e2:Nat -> &left2:Nat -> &y2:U32 -> &s:Nat -> {j == Du.work(z, a, e2, p, y2, c, n5, 1n <> done, todo) : G.Work} & Step(z, w, e, left, y, e2, left2, y2, s)

def goes1(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +c: G.Cell, +n5: Nat, +done: +List<Nat>, +todo: +List<Nat>, +a: Nat, +p: U32, +m: Nat, +left: Nat, +y: U32, +nt: {C.by_tick(z) == False{} : Bool}, +most: T.Le(left, C.span(z)), next: M.Both(C.Went(C.by_tick(z), left, A.pred(left)), C.Wound(z, A.pred(left), C.cut(z, C.stepped(z, y))))) ->
    Turned1(z, ws, vs, fi, be, tt, True{}, c, n5, done, todo, a, p, 1n+m, left, y, G.settle(1n, G.dump(fi, Du.parts(z, ws, vs), B.Tick{fi, be, tt, True{}}, 1n, vs, G.Moved{G.Craft{P.maker(z), [1n+m, 0n], C.cut(z, C.stepped(z, y)), 0n}, Du.work(z, a, 1n+m, p, y, c, n5, done, todo)}))):
  (went, wound2) = next
  +less = {went_less(C.by_tick(z), left, A.pred(left), nt, went) : T.Le(1n+A.pred(left), left)}
  (1n+m, (A.pred(left), (C.cut(z, C.stepped(z, y)), (0n, (set1(z, ws, vs, fi, be, tt, True{}, c, n5, done, todo, a, p, 1n+m, y, 1n+m, C.cut(z, C.stepped(z, y))),
    (({==}, (wound2, (A.le_trans(A.pred(left), left, C.span(z), A.le_trans(A.pred(left), 1n+A.pred(left), left, A.le_succ(A.pred(left)), less), most), A.zero_le(P.seen(z, y, C.cut(z, C.stepped(z, y))))))), Inl{same_left(left, A.pred(left), C.span(z), less)}))))))

def over1(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +c: G.Cell, +n5: Nat, +done: +List<Nat>, +todo: +List<Nat>, +a: Nat, +p: U32, +m: Nat, +left: Nat, +y: U32, +ec: {U32.is_lt(C.stepped(z, y), C.full(z)) == False{} : Bool}, +nt: {C.by_tick(z) == False{} : Bool}, +low: T.Under(y, C.full(z)), end: M.Both(M.Both(T.Le(left, C.Ends(C.by_tick(z), left)), T.Le(1n, C.Ends(C.by_tick(z), left))), C.Wound(z, C.span(z), C.cut(z, (C.stepped(z, y) - C.full(z) : U32))))) ->
    Turned1(z, ws, vs, fi, be, tt, True{}, c, n5, done, todo, a, p, 1n+m, left, y, G.settle(1n, G.dump(fi, Du.parts(z, ws, vs), B.Tick{fi, be, tt, True{}}, 1n, vs, G.Moved{G.Craft{P.maker(z), [m, 0n], C.cut(z, (C.stepped(z, y) - C.full(z) : U32)), 0n}, Du.work(z, a, 1n+m, p, y, c, n5, done, todo)}))):
  ((all, some), wound2) = end
  (m, (C.span(z), (C.cut(z, (C.stepped(z, y) - C.full(z) : U32)), (1n, (set1(z, ws, vs, fi, be, tt, True{}, c, n5, done, todo, a, p, 1n+m, y, m, C.cut(z, (C.stepped(z, y) - C.full(z) : U32))),
    (({==}, (wound2, (A.le_refl(C.span(z)), over_seen(z, y, low, ec)))), Inl{less_one(left, C.span(z), ends_some(C.by_tick(z), left, nt, some))}))))))

def heats1(c0: Bool, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +c: G.Cell, +n5: Nat, +done: +List<Nat>, +todo: +List<Nat>, +a: Nat, +p: U32, +m: Nat, +left: Nat, +y: U32, +ec: {U32.is_lt(C.stepped(z, y), C.full(z)) == c0 : Bool}, +nt: {C.by_tick(z) == False{} : Bool}, +wound: C.Wound(z, left, y), +most: T.Le(left, C.span(z))) ->
    Turned1(z, ws, vs, fi, be, tt, True{}, c, n5, done, todo, a, p, 1n+m, left, y, G.settle(1n, G.dump(fi, Du.parts(z, ws, vs), B.Tick{fi, be, tt, True{}}, 1n, vs, G.heat(c0, P.maker(z), [1n+m, 0n], C.stepped(z, y), C.full(z), 0n, Du.parts(z, ws, vs), B.Tick{fi, be, tt, True{}}, 1n, vs, Du.work(z, a, 1n+m, p, y, c, n5, done, todo))))):
  match c0:
    case True{}:
      goes1(z, ws, vs, fi, be, tt, c, n5, done, todo, a, p, m, left, y, nt, most, C.wound_on(z, left, y, wound, ec))
    case False{}:
      %Equal.sym(Nat, Nat.sub(m, 0n), m, Cr.sub_zero(m)) : Turned1(z, ws, vs, fi, be, tt, True{}, c, n5, done, todo, a, p, 1n+m, left, y, G.settle(1n, G.dump(fi, Du.parts(z, ws, vs), B.Tick{fi, be, tt, True{}}, 1n, vs, G.Moved{G.Craft{P.maker(z), [_, 0n], C.cut(z, (C.stepped(z, y) - C.full(z) : U32)), 0n}, Du.work(z, a, 1n+m, p, y, c, n5, done, todo)})))
      over1(z, ws, vs, fi, be, tt, c, n5, done, todo, a, p, m, left, y, ec, nt, C.low_of(z, left, y, wound), C.wound_over(z, left, y, wound, ec))

def cooks1(c0: Bool, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +c: G.Cell, +n5: Nat, +done: +List<Nat>, +todo: +List<Nat>, +a: Nat, +p: U32, +ec: {c0 == True{} : Bool}, +m: Nat, +left: Nat, +y: U32, +nt: {C.by_tick(z) == False{} : Bool}, +wound: C.Wound(z, left, y), +most: T.Le(left, C.span(z))) ->
    Turned1(z, ws, vs, fi, be, tt, True{}, c, n5, done, todo, a, p, 1n+m, left, y, G.settle(1n, G.dump(fi, Du.parts(z, ws, vs), B.Tick{fi, be, tt, True{}}, 1n, vs, G.cook(c0, P.maker(z), [1n+m, 0n], y, 0n, C.gain(z), C.full(z), Du.parts(z, ws, vs), B.Tick{fi, be, tt, True{}}, 1n, vs, Du.work(z, a, 1n+m, p, y, c, n5, done, todo))))):
  match c0:
    case True{}:
      heats1(U32.is_lt(C.stepped(z, y), C.full(z)), z, ws, vs, fi, be, tt, c, n5, done, todo, a, p, m, left, y, {==}, nt, wound, most)
    case False{}:
      Empty.absurd(Turned1(z, ws, vs, fi, be, tt, True{}, c, n5, done, todo, a, p, 1n+m, left, y, G.settle(1n, G.dump(fi, Du.parts(z, ws, vs), B.Tick{fi, be, tt, True{}}, 1n, vs, G.cook(False{}, P.maker(z), [1n+m, 0n], y, 0n, C.gain(z), C.full(z), Du.parts(z, ws, vs), B.Tick{fi, be, tt, True{}}, 1n, vs, Du.work(z, a, 1n+m, p, y, c, n5, done, todo))))), A.false_true(ec))

def rests1(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +c: G.Cell, +n5: Nat, +done: +List<Nat>, +todo: +List<Nat>, +a: Nat, +p: U32, +e: Nat, +left: Nat, +y: U32, +wound: C.Wound(z, left, y), +most: T.Le(left, C.span(z)), idle: {e == 0n : Nat} | {w == False{} : Bool}) ->
    Turned1(z, ws, vs, fi, be, tt, w, c, n5, done, todo, a, p, e, left, y, G.settle(1n, G.dump(fi, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, 1n, vs, G.Moved{G.Craft{P.maker(z), [e, 0n], y, 0n}, Du.work(z, a, e, p, y, c, n5, done, todo)}))):
  (e, (left, (y, (0n, (set1(z, ws, vs, fi, be, tt, w, c, n5, done, todo, a, p, e, y, e, y), (({==}, (wound, (most, A.zero_le(P.seen(z, y, y))))), Inr{idle}))))))

def turn1(w: Bool, e: Nat, +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +c: G.Cell, +n5: Nat, +done: +List<Nat>, +todo: +List<Nat>, +a: Nat, +p: U32, +left: Nat, +y: U32, +nt: {C.by_tick(z) == False{} : Bool}, +wound: C.Wound(z, left, y), +most: T.Le(left, C.span(z))) ->
    Turned1(z, ws, vs, fi, be, tt, w, c, n5, done, todo, a, p, e, left, y, G.visit(Some{G.Craft{P.maker(z), [e, 0n], y, 0n}}, Some{G.Oven{True{}, True{}, C.gain(z), C.full(z), vs}}, Du.parts(z, ws, vs), B.Tick{fi, be, tt, w}, 1n, Du.work(z, a, e, p, y, c, n5, done, todo))):
  match w e:
    case False{} +e:
      rests1(z, ws, vs, fi, be, tt, False{}, c, n5, done, todo, a, p, e, left, y, wound, most, Inr{{==}})
    case True{} 0n:
      rests1(z, ws, vs, fi, be, tt, True{}, c, n5, done, todo, a, p, 0n, left, y, wound, most, Inl{{==}})
    case True{} 1n++m:
      cooks1((Nat.is_le(1n, 1n+m) && True{}), z, ws, vs, fi, be, tt, c, n5, done, todo, a, p, Cr.one_there(m), m, left, y, nt, wound, most)
