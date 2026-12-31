import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./GenWetRecipes.bend as Ws
import ./Machine.bend as M
import ./MultiClock.bend as Ck
import ./MultiLoop.bend as Lo
import ./MultiOne.bend as On
import ./MultiOut.bend as Mo
import ./MultiOutlet.bend as Ou
import ./MultiRows.bend as Ro
import ./MultiSteps.bend as Se
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Or
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The press's turn, the first of a tick: it stands still, works, or ends a craft and
# puts two graphite on the belt outside, which is then free for them.
# Written by explore/multi/fill.py from explore/multi/src.
#
# D: a step of work. q: a coal, ten steps. V: a graphite, 15 steps. The craft ends
# within 1 + c ticks of work and not before R + 1. lag: the work asked and not done,
# with this tick's. top: the most the press may be behind when it has had its turn.

@def C = +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +E: Nat, +top: Nat
@def CA = tm, late, codes, t, rs, ro, N, D, q, V, E, top
@def H = +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ee: T.Le(E, Nat.mul(5n, q)), +hq: T.Le(Nat.mul(3n, q), Nat.mul(30n, D)), +hV: T.Le(Nat.mul(30n, D), Nat.mul(2n, V)), +htop: T.Le(Nat.add(Nat.mul(2n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(30n, D), 0n))), top)
@def HA = okO, iO, jO, ee, hq, hV, htop
@def ST = +a: Nat, +p: U32, +tn: Nat, +I: On.Bt, +O: On.Bt, +z: Nat, +rest: +List<Nat>, +lag: Nat, +c: Nat, +R: Nat
@def STA = a, p, tn, I, O, z, rest, lag, c, R
@def F = i: Lo.In_b(I, rs, N, q, E, Nat.mul(1n+c, D), lag, a, Tu.tally(rest, Tu.Of{3n})), +o: Ou.Out_b(O, ro, R, 0n), +w: Ck.Wound(tm, 1n+c, R, p), +c30: T.Le(1n+c, 30n), +or: Lo.Ord(Nil{}, rest, Lo.nap(I), Lo.nap(O)), +hl: T.Le(lag, Nat.add(top, D))
@def FA = i, o, w, c30, or, hl
@def PARTS = Se.parts(tm, late, codes)
@def WK = On.work(a, p, tn, I, O, z, Nil{}, rest, 0n)

# The state after the press's turn.
type Pr is Data:
  Pr{a: Nat, p: U32, tn: Nat, O: On.Bt, rest: +List<Nat>, lag: Nat, c: Nat, R: Nat}

def Fine(x: Pr, @C, @ST) -> Data:
  match x:
    case Pr{+a2, +p2, +tn2, +O2, +rest2, +lag2, +c2, +R2}:
      M.Both({Se.visit(tm, late, codes, t, 0n, @WK) == On.work(a2, p2, tn2, I, O2, z, [0n], rest2, 0n) : G.Work},
        M.Both(Lo.In_b(I, rs, N, q, E, Nat.mul(1n+c2, D), lag2, a2, Tu.tally(rest2, Tu.Of{3n})),
          M.Both(Ou.Out_b(O2, ro, R2, Tu.tally(rest2, Tu.Of{4n})),
            M.Both(Ck.Wound(tm, 1n+c2, R2, p2),
              M.Both(T.Le(1n+c2, 30n),
                M.Both(Lo.Ord(Nil{}, rest2, Lo.nap(I), Lo.nap(O2)),
                  M.Both(T.Le(lag2, top),
                    T.Le(Nat.add(lag, Nat.add(Nat.mul(Lo.held(O), V), Nat.mul(1n+c2, D))), Nat.add(lag2, Nat.add(Nat.mul(1n+c, D), Nat.mul(Lo.held(O2), V)))))))))))

def Turn(@C, @ST) -> Data:
  Sigma<&2, &2, Pr, x => Fine(x, @CA, @STA)>

# ---- The model ----

def power(+late: Bool, +t: B.Tick) -> Bool:
  Bool.not(late) || B.warm_of(t)

# Nothing is in store, so the dump changes nothing.
def dump_none(f: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +a: Nat, +p: U32, +tn: Nat, +w: G.Work) ->
    {G.dump(f, @PARTS, t, 0n, Se.near(codes), G.Moved{G.Craft{Ws.multi_press(), [0n, a], p, tn}, w}) == G.Moved{G.Craft{Ws.multi_press(), [0n, a], p, tn}, w} : G.Moved}:
  match f:
    case True{}:
      {==}
    case False{}:
      {==}

def cooks(+ready: Bool, @C, @ST) -> G.Moved:
  G.cook(ready, Ws.multi_press(), [0n, a], p, tn, Ck.gain(tm), Ck.full(tm), @PARTS, t, 0n, Se.near(codes), @WK)

def ready_as(pw: Bool, three: Bool) -> {((True{} && (pw && True{})) && (True{} && (three && True{}))) == (pw && three) : Bool}:
  match pw three:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} three:
      {==}

# The visit is the cooking.
def turn_is(+r: Bool, @C, @ST, +e: {(power(late, t) && Nat.is_le(3n, a)) == r : Bool}) -> {Se.visit(tm, late, codes, t, 0n, @WK) == G.settle(0n, G.dump(B.fire_of(t), @PARTS, t, 0n, Se.near(codes), cooks(r, @CA, @STA))) : G.Work}:
  %Equal.trans(Bool, ((True{} && (power(late, t) && True{})) && (True{} && (Nat.is_le(3n, a) && True{}))), (power(late, t) && Nat.is_le(3n, a)), r, ready_as(power(late, t), Nat.is_le(3n, a)), e) :
    {Se.visit(tm, late, codes, t, 0n, @WK) == G.settle(0n, G.dump(B.fire_of(t), @PARTS, t, 0n, Se.near(codes), cooks(_, @CA, @STA))) : G.Work}
  {==}

# What the cooking leaves is what the visit leaves.
def leaves(+r: Bool, @C, @ST, +e: {(power(late, t) && Nat.is_le(3n, a)) == r : Bool}, +a2: Nat, +p2: U32, +tn2: Nat, +O2: On.Bt, +rest2: +List<Nat>,
  +h: {cooks(r, @CA, @STA) == G.Moved{G.Craft{Ws.multi_press(), [0n, a2], p2, tn2}, On.work(a, p, tn, I, O2, z, Nil{}, rest2, 0n)} : G.Moved}) ->
    {Se.visit(tm, late, codes, t, 0n, @WK) == On.work(a2, p2, tn2, I, O2, z, [0n], rest2, 0n) : G.Work}:
  %Equal.sym(G.Work, Se.visit(tm, late, codes, t, 0n, @WK), G.settle(0n, G.dump(B.fire_of(t), @PARTS, t, 0n, Se.near(codes), cooks(r, @CA, @STA))), turn_is(r, @CA, @STA, e)) : {_ == On.work(a2, p2, tn2, I, O2, z, [0n], rest2, 0n) : G.Work}
  %Equal.sym(G.Moved, cooks(r, @CA, @STA), G.Moved{G.Craft{Ws.multi_press(), [0n, a2], p2, tn2}, On.work(a, p, tn, I, O2, z, Nil{}, rest2, 0n)}, h) : {G.settle(0n, G.dump(B.fire_of(t), @PARTS, t, 0n, Se.near(codes), _)) == On.work(a2, p2, tn2, I, O2, z, [0n], rest2, 0n) : G.Work}
  %Equal.sym(G.Moved, G.dump(B.fire_of(t), @PARTS, t, 0n, Se.near(codes), G.Moved{G.Craft{Ws.multi_press(), [0n, a2], p2, tn2}, On.work(a, p, tn, I, O2, z, Nil{}, rest2, 0n)}), G.Moved{G.Craft{Ws.multi_press(), [0n, a2], p2, tn2}, On.work(a, p, tn, I, O2, z, Nil{}, rest2, 0n)}, dump_none(B.fire_of(t), tm, late, codes, t, a2, p2, tn2, On.work(a, p, tn, I, O2, z, Nil{}, rest2, 0n))) :
    {G.settle(0n, _) == On.work(a2, p2, tn2, I, O2, z, [0n], rest2, 0n) : G.Work}
  {==}

# ---- The belt outside while the press goes on ----

def asleep_out(b: Li.Pos, +ro: +List<Ta.Page>, +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +low: U32, +n: Nat, +R2: Nat, +u: Nat, +h: {Nat.is_eq(n, 60n) == True{} : Bool}, d: In.Dry(b, low, n)) -> Ou.Out(ro, R2, u, b, low, n):
  match b:
    case Li.P0{}:
      (+d1, d2) = d
      %Equal.sym(U32, low, M.one(), d1) : Ou.Out(ro, R2, u, Li.P0{}, _, n)
      Ou.out_empty(ro, iO, jO, R2, u, n, d2)
@each P, vs in P1 | h0 || P2 | h0, h1 || P3 | h0, h1, h2
    case Li.{{P}}{{{vs}}}:
      Empty.absurd(Ou.Out(ro, R2, u, Li.{{P}}{{{vs}}}, low, n), A.false_true((%d : {Nat.is_eq(_, 60n) == True{} : Bool}; h)))
@end

def out_goes.at(s: Bool, +ro: +List<Ta.Page>, +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +b: Li.Pos, +low: U32, +n: Nat, +R: Nat, +R2: Nat, +hR: T.Le(R, 1n+R2), +h: {Nat.is_eq(n, 60n) == s : Bool}, +o: Ou.Out(ro, R, 0n, b, low, n)) -> Ou.Out(ro, R2, M.ones(Bool.not(s)), b, low, n):
  match s:
    case True{}:
      (w, r) = o
      (k, r2) = r
      (v, d) = r2
      asleep_out(b, ro, iO, jO, low, n, R2, 0n, h, d)
    case False{}:
      Ou.out_later(ro, R, R2, 1n, b, low, n, o, @lin{{ R <= R2 + 1 ||| R <= 1 + R2 :: hR }})

def out_goes(O: On.Bt, +ro: +List<Ta.Page>, +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +R: Nat, +R2: Nat, +hR: T.Le(R, 1n+R2), +u: Nat, +e: {u == Or.awake(Lo.nap(O)) : Nat}, +o: Ou.Out_b(O, ro, R, 0n)) -> Ou.Out_b(O, ro, R2, u):
  match O:
    case On.Bt{+b, +low, +n}:
      %Equal.sym(Nat, u, Or.awake(n), e) : Ou.Out(ro, R2, _, b, low, n)
      out_goes.at(Nat.is_eq(n, 60n), ro, iO, jO, b, low, n, R, R2, hR, {==}, o)

def of_4(+rest: +List<Nat>, +n3: Nat, +n4: Nat, or: Lo.Ord(Nil{}, rest, n3, n4)) -> {Tu.tally(rest, Tu.Of{4n}) == Or.awake(n4) : Nat}:
  (h3, r3) = or
  (h4, r4) = r3
  h4

# ---- It stands still ----

def idles(@C, @H, @ST, @F, +e: {(power(late, t) && Nat.is_le(3n, a)) == False{} : Bool}, +ht: T.Le(lag, top)) -> Turn(@CA, @STA):
  +x = {Nat.mul(Lo.held(O), V) : Nat}
  +y = {Nat.mul(1n+c, D) : Nat}
  (Pr{a, p, tn, O, rest, lag, c, R}, (leaves(False{}, @CA, @STA, e, a, p, tn, O, rest, {==}),
    (i, (out_goes(O, ro, iO, jO, R, R, A.le_succ(R), Tu.tally(rest, Tu.Of{4n}), of_4(rest, Lo.nap(I), Lo.nap(O), or), o), (w, (c30, (or, (ht,
      @lin{{ lag + (x + y) <= lag + (y + x) ||| x := Nat.mul(Lo.held(O), V) ||| y := Nat.mul(1n+c, D) }}))))))))

# ---- It works ----

def works_b(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +old: Nat, +lag: Nat, +a: Nat, +old_a: Nat, +u: Nat, +D: Nat, i: Lo.In_b(x, rs, N, q, E, old, lag, old_a, u), +g: T.Le(Nat.add(Nat.mul(old_a, q), old), Nat.add(D, Nat.add(Nat.mul(a, q), W)))) -> Lo.In_b(x, rs, N, q, E, W, Nat.sub(lag, D), a, u):
  match x:
    case On.Bt{b, low, n}:
      In.in_work(rs, N, q, 0n, E, W, lag, a, u, b, low, n, D, old, old_a, i, g)

def pred_up(R: Nat) -> T.Le(R, 1n+A.pred(R)):
  match R:
    case 0n:
      {==}
    case 1n++r:
      A.le_refl(1n+r)

def less_one(c: Nat, +h: T.Le(1n, c)) -> {c == 1n+A.pred(c) : Nat}:
  match c:
    case 0n:
      Empty.absurd({0n == 1n+A.pred(0n) : Nat}, A.false_true(h))
    case 1n+k:
      {==}

@def P2 = Ck.cut(Ck.stepped(tm, p))
def steps.at(+k: Nat, @C, @H, +a: Nat, +p: U32, +tn: Nat, +I: On.Bt, +O: On.Bt, +z: Nat, +rest: +List<Nat>, +lag: Nat, +R: Nat, i: Lo.In_b(I, rs, N, q, E, Nat.mul(2n+k, D), lag, a, Tu.tally(rest, Tu.Of{3n})), +o: Ou.Out_b(O, ro, R, 0n), +w2: Ck.Wound(tm, 1n+k, A.pred(R), @P2), +c30: T.Le(2n+k, 30n), +or: Lo.Ord(Nil{}, rest, Lo.nap(I), Lo.nap(O)), +hl: T.Le(lag, Nat.add(top, D)),
  +e: {(power(late, t) && Nat.is_le(3n, a)) == True{} : Bool}, +l: {U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == True{} : Bool}) -> Turn(@CA, a, p, tn, I, O, z, rest, lag, 1n+k, R):
  +x = {Nat.mul(Lo.held(O), V) : Nat}
  +y = {Nat.mul(k, D) : Nat}
  +v = {Nat.mul(a, q) : Nat}
  +s = {Nat.sub(lag, D) : Nat}
  +us = {Su.up(lag, D) : T.Le(lag, Nat.add(s, D))}
  (Pr{a, @P2, tn, O, rest, Nat.sub(lag, D), k, A.pred(R)}, (leaves(True{}, @CA, a, p, tn, I, O, z, rest, lag, 1n+k, R, e, a, @P2, tn, O, rest,
      (%Equal.sym(Bool, U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)), True{}, l) : {G.heat(_, Ws.multi_press(), [0n, a], Ck.stepped(tm, p), Ck.full(tm), tn, @PARTS, t, 0n, Se.near(codes), @WK) == G.Moved{G.Craft{Ws.multi_press(), [0n, a], @P2, tn}, @WK} : G.Moved}; {==})),
    (works_b(I, rs, N, q, E, Nat.mul(1n+k, D), Nat.mul(2n+k, D), lag, a, a, Tu.tally(rest, Tu.Of{3n}), D, i, @lin{{ v + (D + (D + y)) <= D + (v + (D + y)) ||| v := Nat.mul(a, q) ||| y := Nat.mul(k, D) }}),
      (out_goes(O, ro, iO, jO, R, A.pred(R), pred_up(R), Tu.tally(rest, Tu.Of{4n}), of_4(rest, Lo.nap(I), Lo.nap(O), or), o), (w2, (A.le_trans(1n+k, 2n+k, 30n, A.le_succ(1n+k), c30), (or,
        (Su.down(lag, D, top, @lin{{ lag <= D + top ||| lag <= top + D :: hl }}),
          @lin{{ lag + (x + (D + y)) <= s + ((D + (D + y)) + x) ||| lag <= s + D :: us ||| x := Nat.mul(Lo.held(O), V) ||| y := Nat.mul(k, D) ||| s := Nat.sub(lag, D) }}))))))))

def steps.to(c: Nat, @C, @H, +a: Nat, +p: U32, +tn: Nat, +I: On.Bt, +O: On.Bt, +z: Nat, +rest: +List<Nat>, +lag: Nat, +R: Nat, i: Lo.In_b(I, rs, N, q, E, Nat.mul(1n+c, D), lag, a, Tu.tally(rest, Tu.Of{3n})), +o: Ou.Out_b(O, ro, R, 0n), +c30: T.Le(1n+c, 30n), +or: Lo.Ord(Nil{}, rest, Lo.nap(I), Lo.nap(O)), +hl: T.Le(lag, Nat.add(top, D)),
  +e: {(power(late, t) && Nat.is_le(3n, a)) == True{} : Bool}, +l: {U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == True{} : Bool}, wo: M.Both(T.Le(1n, c), Ck.Wound(tm, c, A.pred(R), @P2))) -> Turn(@CA, @STA):
  match c:
    case 0n:
      (w1, w2) = wo
      Empty.absurd(Turn(@CA, a, p, tn, I, O, z, rest, lag, 0n, R), A.false_true(w1))
    case 1n++k:
      (w1, w2) = wo
      steps.at(k, @CA, @HA, a, p, tn, I, O, z, rest, lag, R, i, o, w2, c30, or, hl, e, l)

# ---- A craft ends ----

def and_l(+a: Bool, +b: Bool, +h: M.Yes(a && b)) -> M.Yes(a):
  M.left(a, b, h)

def calm_no(R: Nat, +tm: M.Timing, +c: Nat, +p: U32, w: Ck.Wound(tm, 1n+c, R, p), +l: {U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == False{} : Bool}) -> {R == 0n : Nat}:
  match R:
    case 0n:
      {==}
    case 1n++r:
      Empty.absurd({1n+r == 0n : Nat}, A.true_false(Equal.trans(Bool, True{}, U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)), False{}, Equal.sym(Bool, U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)), True{}, Ck.calm_on(tm, 1n+c, r, p, w)), l)))

def last_up(+a: Nat, +b: Nat) -> T.Le(Nat.add(b, Nat.add(a, 0n)), Nat.add(a, b)):
  @lin{{ b + (a + 0) <= a + b }}

def add_none(+x: Nat, +v: Nat, +c: Bool, +h: {x == Nat.add(v, Nat.mul(M.ones(c), 0n)) : Nat}) -> {x == v : Nat}:
  Equal.trans(Nat, x, Nat.add(v, Nat.mul(M.ones(c), 0n)), v, h, Equal.trans(Nat, Nat.add(v, Nat.mul(M.ones(c), 0n)), Nat.add(v, 0n), v, Equal.cong(Nat, Nat, m => Nat.add(v, m), Nat.mul(M.ones(c), 0n), 0n, A.mul_zero(M.ones(c))), A.add_zero(v)))

def all_one(+x: Nat, c: Bool, +h: {x == Nat.add(M.ones(Bool.not(c)), Nat.mul(M.ones(c), 1n)) : Nat}) -> {x == 1n : Nat}:
  match c:
    case True{}:
      h
    case False{}:
      h

# A belt that got something is in the order.
def ord_wake_4(+rest: +List<Nat>, +n3: Nat, +n4: Nat, or: Lo.Ord(Nil{}, rest, n3, n4)) -> Lo.Ord(Nil{}, M.wake(Nat.is_eq(n4, 60n), 4n, rest), n3, 0n):
  (h3, r3) = or
  (h4, r4) = r3
  (h0, r0) = r4
  (hp, hr) = r0
  (add_none(Tu.tally(M.wake(Nat.is_eq(n4, 60n), 4n, rest), Tu.Of{3n}), Or.awake(n3), Nat.is_eq(n4, 60n), Or.cnt_wake(Tu.Of{3n}, Nat.is_eq(n4, 60n), 4n, Nil{}, rest, Or.awake(n3), h3)),
    (all_one(Tu.tally(M.wake(Nat.is_eq(n4, 60n), 4n, rest), Tu.Of{4n}), Nat.is_eq(n4, 60n), Or.cnt_wake(Tu.Of{4n}, Nat.is_eq(n4, 60n), 4n, Nil{}, rest, Or.awake(n4), h4)),
      (add_none(Tu.tally(M.wake(Nat.is_eq(n4, 60n), 4n, rest), Tu.Of{0n}), 0n, Nat.is_eq(n4, 60n), Or.cnt_wake(Tu.Of{0n}, Nat.is_eq(n4, 60n), 4n, Nil{}, rest, 0n, h0)),
        (add_none(Tu.tally(M.wake(Nat.is_eq(n4, 60n), 4n, rest), Tu.Past{7n}), 0n, Nat.is_eq(n4, 60n), Or.cnt_wake(Tu.Past{7n}, Nat.is_eq(n4, 60n), 4n, Nil{}, rest, 0n, hp)),
          Or.room_wake(Nat.is_eq(n4, 60n), 4n, Nil{}, rest, Nat.add(Or.slept(n3), Or.slept(n4)), Nat.add(Or.slept(n3), 0n), 4n, hr, last_up(Or.slept(n3), Or.slept(n4)))))))

# The craft's coal is worth what its steps to come are.
def pays(+a: Nat, +q: Nat, +D: Nat, +c: Nat, +h: T.Le(3n, a), +hq: T.Le(Nat.mul(3n, q), Nat.mul(30n, D))) -> T.Le(Nat.add(Nat.mul(a, q), Nat.mul(1n+c, D)), Nat.add(Nat.mul(1n+c, D), Nat.add(Nat.mul(Nat.sub(a, 3n), q), Nat.mul(30n, D)))):
  +e = {Equal.sym(Nat, a, Nat.add(3n, Nat.sub(a, 3n)), Su.sub_yes(a, 3n, h)) : {Nat.add(3n, Nat.sub(a, 3n)) == a : Nat}}
  +y = {Nat.mul(1n+c, D) : Nat}
  +v = {Nat.mul(Nat.sub(a, 3n), q) : Nat}
  %e : T.Le(Nat.add(Nat.mul(_, q), Nat.mul(1n+c, D)), Nat.add(Nat.mul(1n+c, D), Nat.add(Nat.mul(Nat.sub(a, 3n), q), Nat.mul(30n, D))))
  @lin{{ (q + (q + (q + v))) + y <= y + (v + 30 * D) ||| 3 * q <= 30 * D :: hq ||| v := Nat.mul(Nat.sub(a, 3n), q) ||| y := Nat.mul(1n+c, D) }}

def two_count(b: Li.Pos, +h: M.Yes(Nat.is_lt(Li.count(b), 2n))) -> {Li.count(Li.push(Li.push(b))) == 2n+Li.count(b) : Nat}:
  match b:
    case Li.P0{}:
      {==}
    case Li.P1{x}:
      {==}
    case Li.P2{x, y}:
      Empty.absurd({3n == 4n : Nat}, A.false_true(h))
    case Li.P3{x, y, v}:
      Empty.absurd({3n == 5n : Nat}, A.false_true(h))

def of_3(+rest: +List<Nat>, +n3: Nat, +n4: Nat, or: Lo.Ord(Nil{}, rest, n3, n4)) -> {Tu.tally(rest, Tu.Of{3n}) == Or.awake(n3) : Nat}:
  (h3, r3) = or
  h3

def in_as(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, +u: Nat, +v: Nat, +e: {u == v : Nat}, i: Lo.In_b(x, rs, N, q, E, W, lag, a, u)) -> Lo.In_b(x, rs, N, q, E, W, lag, a, v):
  %e : Lo.In_b(x, rs, N, q, E, W, lag, a, _)
  i

def out_as(x: On.Bt, +ro: +List<Ta.Page>, +R: Nat, +u: Nat, +v: Nat, +e: {u == v : Nat}, i: Ou.Out_b(x, ro, R, u)) -> Ou.Out_b(x, ro, R, v):
  %e : Ou.Out_b(x, ro, R, _)
  i

@def P3 = Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32))
@def O0 = On.Bt{b, low, n}
@def O3 = On.Bt{Li.push(Li.push(b)), low, 0n}
@def R3 = M.wake(Nat.is_eq(n, 60n), 4n, rest)
# What the books say when two graphite come and S steps of 30 were left.
def books(+b: Li.Pos, +D: Nat, +V: Nat, +c: Nat, +lag: Nat, +hV: T.Le(Nat.mul(30n, D), Nat.mul(2n, V)), +e: {Li.count(Li.push(Li.push(b))) == 2n+Li.count(b) : Nat}) ->
    T.Le(Nat.add(lag, Nat.add(Nat.mul(Li.count(b), V), Nat.mul(30n, D))), Nat.add(Nat.sub(lag, Nat.mul(1n+c, D)), Nat.add(Nat.mul(1n+c, D), Nat.mul(Li.count(Li.push(Li.push(b))), V)))):
  %Equal.sym(Nat, Li.count(Li.push(Li.push(b))), 2n+Li.count(b), e) : T.Le(Nat.add(lag, Nat.add(Nat.mul(Li.count(b), V), Nat.mul(30n, D))), Nat.add(Nat.sub(lag, Nat.mul(1n+c, D)), Nat.add(Nat.mul(1n+c, D), Nat.mul(_, V))))
  +y = {Nat.mul(1n+c, D) : Nat}
  +s = {Nat.sub(lag, Nat.mul(1n+c, D)) : Nat}
  +x = {Nat.mul(Li.count(b), V) : Nat}
  +us = {Su.up(lag, y) : T.Le(lag, Nat.add(s, y))}
  @lin{{ lag + (x + 30 * D) <= s + (y + (V + (V + x))) ||| lag <= s + y :: us ||| 30 * D <= 2 * V :: hV ||| x := Nat.mul(Li.count(b), V) ||| y := Nat.mul(1n+c, D) ||| s := Nat.sub(lag, Nat.mul(1n+c, D)) }}

def big_down(+lag: Nat, +D: Nat, +c: Nat, +top: Nat, +hl: T.Le(lag, Nat.add(top, D))) -> T.Le(Nat.sub(lag, Nat.mul(1n+c, D)), top):
  +y = {Nat.mul(c, D) : Nat}
  Su.down(lag, Nat.mul(1n+c, D), top, @lin{{ lag <= (D + y) + top ||| lag <= top + D :: hl ||| y := Nat.mul(c, D) }})

def over.at(@C, @H, +a: Nat, +p: U32, +tn: Nat, +I: On.Bt, +b: Li.Pos, +low: U32, +n: Nat, +z: Nat, +rest: +List<Nat>, +lag: Nat, +c: Nat, +R: Nat, i: Lo.In_b(I, rs, N, q, E, Nat.mul(1n+c, D), lag, a, Tu.tally(rest, Tu.Of{3n})), +o: Ou.Out(ro, 0n, 0n, b, low, n), +w: Ck.Wound(tm, 1n+c, R, p), +or: Lo.Ord(Nil{}, rest, Lo.nap(I), n), +or2: Lo.Ord(Nil{}, @R3, Lo.nap(I), 0n), +hl: T.Le(lag, Nat.add(top, D)),
  +e: {(power(late, t) && Nat.is_le(3n, a)) == True{} : Bool}, +l: {U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == False{} : Bool}, +fr: M.Yes(Ro.free(b, low)), two: Mo.Ends(G.offload(2n, @PARTS, t, 0n, Se.near(codes), G.Moved{G.Craft{Ws.multi_press(), [0n, Nat.sub(a, 3n)], @P3, tn}, On.work(a, p, tn, I, @O0, z, Nil{}, rest, 0n)}), Nat.sub(a, 3n), @P3, On.work(a, p, tn, I, @O3, z, Nil{}, @R3, 0n))) -> Turn(@CA, a, p, tn, I, @O0, z, rest, lag, c, R):
  (+j, +g) = two
  (Pr{Nat.sub(a, 3n), @P3, j, @O3, @R3, Nat.sub(lag, Nat.mul(1n+c, D)), 29n, 28n}, (leaves(True{}, @CA, a, p, tn, I, @O0, z, rest, lag, c, R, e, Nat.sub(a, 3n), @P3, j, @O3, @R3,
      (%Equal.sym(Bool, U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)), False{}, l) : {G.heat(_, Ws.multi_press(), [0n, a], Ck.stepped(tm, p), Ck.full(tm), tn, @PARTS, t, 0n, Se.near(codes), On.work(a, p, tn, I, @O0, z, Nil{}, rest, 0n)) == G.Moved{G.Craft{Ws.multi_press(), [0n, Nat.sub(a, 3n)], @P3, j}, On.work(a, p, tn, I, @O3, z, Nil{}, @R3, 0n)} : G.Moved}; g)),
    (in_as(I, rs, N, q, E, Nat.mul(30n, D), Nat.sub(lag, Nat.mul(1n+c, D)), Nat.sub(a, 3n), Tu.tally(rest, Tu.Of{3n}), Tu.tally(@R3, Tu.Of{3n}), Equal.trans(Nat, Tu.tally(rest, Tu.Of{3n}), Or.awake(Lo.nap(I)), Tu.tally(@R3, Tu.Of{3n}), of_3(rest, Lo.nap(I), n, or), Equal.sym(Nat, Tu.tally(@R3, Tu.Of{3n}), Or.awake(Lo.nap(I)), of_3(@R3, Lo.nap(I), 0n, or2))),
        works_b(I, rs, N, q, E, Nat.mul(30n, D), Nat.mul(1n+c, D), lag, Nat.sub(a, 3n), a, Tu.tally(rest, Tu.Of{3n}), Nat.mul(1n+c, D), i, pays(a, q, D, c, M.right(power(late, t), Nat.is_le(3n, a), e), hq))),
      (out_as(@O3, ro, 28n, 1n, Tu.tally(@R3, Tu.Of{4n}), Equal.sym(Nat, Tu.tally(@R3, Tu.Of{4n}), 1n, of_4(@R3, Lo.nap(I), 0n, or2)), Ou.out_two(ro, okO, b, low, n, o, fr)),
        (Ck.wound_over(tm, 1n+c, R, p, w, l), ({==}, (or2, (big_down(lag, D, c, top, hl), books(b, D, V, c, lag, hV, two_count(b, M.left(Nat.is_lt(Li.count(b), 2n), U32.is_le(M.gap(), low), fr)))))))))))

def over(O: On.Bt, @C, @H, +a: Nat, +p: U32, +tn: Nat, +I: On.Bt, +z: Nat, +rest: +List<Nat>, +lag: Nat, +c: Nat, +R: Nat, i: Lo.In_b(I, rs, N, q, E, Nat.mul(1n+c, D), lag, a, Tu.tally(rest, Tu.Of{3n})), +o: Ou.Out_b(O, ro, R, 0n), +w: Ck.Wound(tm, 1n+c, R, p), +or: Lo.Ord(Nil{}, rest, Lo.nap(I), Lo.nap(O)), +hl: T.Le(lag, Nat.add(top, D)),
  +e: {(power(late, t) && Nat.is_le(3n, a)) == True{} : Bool}, +l: {U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == False{} : Bool}, +r0: {R == 0n : Nat}) -> Turn(@CA, @STA):
  match O:
    case On.Bt{+b, +low, +n}:
      +o2 = {(%r0 : Ou.Out(ro, _, 0n, b, low, n); o) : Ou.Out(ro, 0n, 0n, b, low, n)}
      +fr = {Ou.out_free(ro, okO, b, low, n, o2) : M.Yes(Ro.free(b, low))}
      over.at(@CA, @HA, a, p, tn, I, b, low, n, z, rest, lag, c, R, i, o2, w, or, ord_wake_4(rest, Lo.nap(I), n, or), hl, e, l, fr,
        Mo.two_out(codes, tn, Nat.sub(a, 3n), @P3, b, low, n, a, p, tn, I, z, late, Ck.gain(tm), Ck.full(tm), Se.near(codes), t, Nil{}, rest, 0n, M.left(Nat.is_lt(Li.count(b), 2n), U32.is_le(M.gap(), low), fr), M.right(Nat.is_lt(Li.count(b), 2n), U32.is_le(M.gap(), low), fr)))

# ---- The press's turn ----

# There may be no power in the first tick.
def Cold(on: Bool, +lag: Nat, +top: Nat) -> Data:
  match on:
    case True{}:
      Unit
    case False{}:
      T.Le(lag, top)

def few_two(a: Nat, +h: {Nat.is_le(3n, a) == False{} : Bool}) -> T.Le(a, 2n):
  match a:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n+k:
      Empty.absurd(T.Le(3n+k, 2n), A.true_false(Equal.trans(Bool, True{}, Nat.is_le(0n, k), False{}, Equal.sym(Bool, Nat.is_le(0n, k), True{}, A.zero_le(k)), h)))

def idle_b(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, +u: Nat, i: Lo.In_b(x, rs, N, q, E, W, lag, a, u), +ee: T.Le(E, Nat.mul(5n, q)), +top: Nat, +most: Nat, +ha: T.Le(a, 2n), +hr: T.Le(W, most), +h: T.Le(Nat.add(Nat.mul(2n, q), Nat.add(Nat.mul(8n, q), Nat.add(most, 0n))), top)) -> T.Le(lag, top):
  match x:
    case On.Bt{b, low, n}:
      In.in_idle(rs, N, q, 0n, E, W, lag, a, u, b, low, n, i, ee, 2n, top, most, ha, hr, h)

def works(l: Bool, @C, @H, @ST, @F, +e: {(power(late, t) && Nat.is_le(3n, a)) == True{} : Bool}, +el: {U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == l : Bool}) -> Turn(@CA, @STA):
  match l:
    case True{}:
      steps.to(c, @CA, @HA, a, p, tn, I, O, z, rest, lag, R, i, o, c30, or, hl, e, el, Ck.wound_on(tm, c, R, p, w, el))
    case False{}:
      over(O, @CA, @HA, a, p, tn, I, z, rest, lag, c, R, i, o, w, or, hl, e, el, calm_no(R, tm, c, p, w, el))

def choose(cp: Bool, ca: Bool, @C, @H, @ST, +i: Lo.In_b(I, rs, N, q, E, Nat.mul(1n+c, D), lag, a, Tu.tally(rest, Tu.Of{3n})), +o: Ou.Out_b(O, ro, R, 0n), +w: Ck.Wound(tm, 1n+c, R, p), +c30: T.Le(1n+c, 30n), +or: Lo.Ord(Nil{}, rest, Lo.nap(I), Lo.nap(O)), +hl: T.Le(lag, Nat.add(top, D)),
  +ep: {power(late, t) == cp : Bool}, +ea: {Nat.is_le(3n, a) == ca : Bool}, +cold: Cold(cp, lag, top)) -> Turn(@CA, @STA):
  match cp ca:
    case False{} ca:
      idles(@CA, @HA, @STA, @FA, (%Equal.sym(Bool, power(late, t), False{}, ep) : {(_ && Nat.is_le(3n, a)) == False{} : Bool}; {==}), cold)
    case True{} False{}:
      idles(@CA, @HA, @STA, @FA, (%Equal.sym(Bool, power(late, t), True{}, ep) : {(_ && Nat.is_le(3n, a)) == False{} : Bool}; ea),
        idle_b(I, rs, N, q, E, Nat.mul(1n+c, D), lag, a, Tu.tally(rest, Tu.Of{3n}), i, ee, top, Nat.mul(30n, D), few_two(a, ea), A.mul_le_mul_r(1n+c, 30n, D, c30), htop))
    case True{} True{}:
      works(U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)), @CA, @HA, @STA, @FA, (%Equal.sym(Bool, power(late, t), True{}, ep) : {(_ && Nat.is_le(3n, a)) == True{} : Bool}; ea), {==})

def press(@C, @H, @ST, +i: Lo.In_b(I, rs, N, q, E, Nat.mul(1n+c, D), lag, a, Tu.tally(rest, Tu.Of{3n})), +o: Ou.Out_b(O, ro, R, 0n), +w: Ck.Wound(tm, 1n+c, R, p), +c30: T.Le(1n+c, 30n), +or: Lo.Ord(Nil{}, rest, Lo.nap(I), Lo.nap(O)), +hl: T.Le(lag, Nat.add(top, D)), +cold: Cold(power(late, t), lag, top)) -> Turn(@CA, @STA):
  choose(power(late, t), Nat.is_le(3n, a), @CA, @HA, @STA, @FA, {==}, {==}, cold)
