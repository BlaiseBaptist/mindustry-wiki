#!/usr/bin/env python3
"""Writes src/MultiPairTurnA.bend and ...B.bend: a press's turn in the 6x4 with two multi-presses."""
import os
H = os.path.dirname(os.path.abspath(__file__))
def one(X):
    A = X == 'A'; me, wy = ('0n', '4') if A else ('1n', '5'); co = 'na' if A else 'nb'
    two = lambda a, b: f'{a}, {b}' if A else f'{b}, {a}'
    SUM = lambda a, x: f'Nat.add({two(a, x)})'
    L = lambda a, x: f'({a} + {x})' if A else f'({x} + {a})'
    todo = lambda r: f'Con{{1n, {r}}}' if A else r
    naps = lambda n: two(n, 'Lo.nap(M)') + ', Lo.nap(C)'
    item = lambda W, lag, a, rest: f'Be.In_b(C, rs, N, q, Kc, E, {W}, {lag}, {SUM(a, "xa")}, Tu.tally({rest}, Tu.Of{{6n}}))'
    W2 = SUM('Nat.mul(1n+c2, D)', 'oth')
    of = lambda i, r, n, w: f'Or.of_{i}(Nil{{}}, {r}, {naps(n)}, {{==}}, {w})'
    work = lambda a, O, dn, r: f'P.work({two(a, "@X1")}, {two(O, "M")}, C, z, {dn}, {todo(r)}, 0n)'
    HEAT = lambda new: f'G.heat({new}, Ws.multi_press(), [0n, a], Ck.stepped(tm, p), Ck.full(tm), tn, @PARTS, t, {me}, @NEAR, @WK)'
    o = f'''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./GenWetRecipes.bend as Ws
import ./Machine.bend as M
import ./MultiClock.bend as Ck
import ./MultiCruBelt.bend as Be
import ./MultiLoop.bend as Lo
import ./MultiOne.bend as On
import ./MultiOut.bend as Mo
import ./MultiOutlet.bend as Ou
import ./MultiPairOne.bend as P
import ./MultiPairOrder.bend as Or
import ./MultiPairOut.bend as Po
import ./MultiPairSteps.bend as Se
import ./MultiPress.bend as Pr
import ./MultiRows.bend as Ro
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Yo
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The turn of press {X} in the 6x4 for two (MultiPairOne.bend): it stands still, works,
# or ends a craft and puts two graphite on its belt, which is then free for them.
# As MultiPress.bend. Written by explore/multi/gen_pair_turn.py and fill.py.
#
# D: a step of work. q: a coal, ten steps. V: a graphite, 15 steps. The craft ends
# within 1 + c ticks of work and not before R + 1. xa: the other press's coal, oth:
# what its steps to come are worth, M: its way out. lag: the work asked and not done
# by both. lo: the most of it after this turn, top: when a press lacks coal.

@def C = +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +Kc: Nat, +E: Nat, +top: Nat, +lo: Nat
@def CA = tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo
@def H = +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{{0n, 0n}}, Li.P0{{}}, M.one())), +jO: {{Ta.wait(ro, Ta.Ix{{0n, 0n}}) == 0n : Nat}}, +ee: T.Le(E, Nat.mul(5n, q)), +hq: T.Le(Nat.mul(3n, q), Nat.mul(30n, D)), +hV: T.Le(Nat.mul(30n, D), Nat.mul(2n, V)), +htop: T.Le(Nat.add(Nat.mul(22n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(60n, D), Kc))), top), +tl: T.Le(top, lo)
@def HA = okO, iO, jO, ee, hq, hV, htop, tl
@def ST = +a: Nat, +p: U32, +tn: Nat, +xa: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +C: On.Bt, +O: On.Bt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +oth: Nat, +c: Nat, +R: Nat
@def STA = a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, c, R
@def X1 = P.Kt{{xa, xp, xt}}
@def WK = {work("P.Kt{a, p, tn}", "O", "done", "rest")}
@def PARTS = P.parts(tm, late, na, nb)
@def NEAR = B.permute({co}, P.sides_{X.lower()}())
@def W1 = Nat.mul(1n+c, D)
@def F = +i: {item(SUM("@W1", "oth"), "lag", "a", "rest")}, +o: Ou.Out_b(O, ro, R, 0n), +w: Ck.Wound(tm, 1n+c, R, p), +c30: T.Le(1n+c, 30n), +a20: T.Le(a, 20n), +or: Or.Ord(Nil{{}}, rest, {naps("Lo.nap(O)")}), +hl: T.Le(lag, Nat.add(D, lo))
@def FA = i, o, w, c30, a20, or, hl

# The state after the press's turn.
type Nw is Data:
  Nw{{a: Nat, p: U32, tn: Nat, O: On.Bt, rest: +List<Nat>, lag: Nat, c: Nat, R: Nat}}

def Fine(x: Nw, @C, @ST) -> Data:
  match x:
    case Nw{{+a2, +p2, +tn2, +O2, +rest2, +lag2, +c2, +R2}}:
      M.Both({{Se.visit(tm, late, na, nb, t, {me}, @WK) == {work("P.Kt{a2, p2, tn2}", "O2", f"Con{{{me}, done}}", "rest2")} : G.Work}},
        M.Both({item(W2, "lag2", "a2", "rest2")},
          M.Both(Ou.Out_b(O2, ro, R2, Tu.tally(rest2, Tu.Of{{{wy}n}})),
            M.Both(Ck.Wound(tm, 1n+c2, R2, p2),
              M.Both(M.Both(T.Le(1n+c2, 30n), T.Le(a2, 20n)),
                M.Both(Or.Ord(Nil{{}}, rest2, {naps("Lo.nap(O2)")}),
                  M.Both(M.Both(T.Le(lag2, lo), T.Le(lag2, lag)),
                    T.Le(Nat.add(lag, Nat.add(Nat.mul(Lo.held(O), V), Nat.mul(1n+c2, D))), Nat.add(lag2, Nat.add(@W1, Nat.mul(Lo.held(O2), V)))))))))))

def Turn(@C, @ST) -> Data:
  Sigma<&2, &2, Nw, x => Fine(x, @CA, @STA)>

# ---- The model ----

@def CR = G.Craft{{Ws.multi_press(), [0n, a], p, tn}}
# Nothing is in store, so the dump changes nothing.
def dump_none(f: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Nat, +p: U32, +tn: Nat, +w: G.Work) -> {{G.dump(f, @PARTS, t, {me}, @NEAR, G.Moved{{@CR, w}}) == G.Moved{{@CR, w}} : G.Moved}}:
  match f:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def cooks(+ready: Bool, @C, @ST) -> G.Moved:
  G.cook(ready, Ws.multi_press(), [0n, a], p, tn, Ck.gain(tm), Ck.full(tm), @PARTS, t, {me}, @NEAR, @WK)

@def READY = (Pr.power(late, t) && Nat.is_le(3n, a))
def turn_is(+r: Bool, @C, @ST, +e: {{@READY == r : Bool}}) -> {{Se.visit(tm, late, na, nb, t, {me}, @WK) == G.settle({me}, G.dump(B.fire_of(t), @PARTS, t, {me}, @NEAR, cooks(r, @CA, @STA))) : G.Work}}:
  %Equal.trans(Bool, ((True{{}} && (Pr.power(late, t) && True{{}})) && (True{{}} && (Nat.is_le(3n, a) && True{{}}))), @READY, r, Pr.ready_as(Pr.power(late, t), Nat.is_le(3n, a)), e) :
    {{Se.visit(tm, late, na, nb, t, {me}, @WK) == G.settle({me}, G.dump(B.fire_of(t), @PARTS, t, {me}, @NEAR, cooks(_, @CA, @STA))) : G.Work}}
  {{==}}

@def NC = G.Moved{{G.Craft{{Ws.multi_press(), [0n, a2], p2, tn2}}, {work("P.Kt{a, p, tn}", "O2", "done", "rest2")}}}
@def NW = {work("P.Kt{a2, p2, tn2}", "O2", f"Con{{{me}, done}}", "rest2")}
# What the cooking leaves is what the visit leaves.
def leaves(+r: Bool, @C, @ST, +e: {{@READY == r : Bool}}, +a2: Nat, +p2: U32, +tn2: Nat, +O2: On.Bt, +rest2: +List<Nat>, +h: {{cooks(r, @CA, @STA) == @NC : G.Moved}}) -> {{Se.visit(tm, late, na, nb, t, {me}, @WK) == @NW : G.Work}}:
  %Equal.sym(G.Work, Se.visit(tm, late, na, nb, t, {me}, @WK), G.settle({me}, G.dump(B.fire_of(t), @PARTS, t, {me}, @NEAR, cooks(r, @CA, @STA))), turn_is(r, @CA, @STA, e)) : {{_ == @NW : G.Work}}
  %Equal.sym(G.Moved, cooks(r, @CA, @STA), @NC, h) : {{G.settle({me}, G.dump(B.fire_of(t), @PARTS, t, {me}, @NEAR, _)) == @NW : G.Work}}
  %Equal.sym(G.Moved, G.dump(B.fire_of(t), @PARTS, t, {me}, @NEAR, @NC), @NC, dump_none(B.fire_of(t), tm, late, na, nb, t, a2, p2, tn2, {work("P.Kt{a, p, tn}", "O2", "done", "rest2")})) : {{G.settle({me}, _) == @NW : G.Work}}
  {{==}}

# ---- It stands still ----

@def GO = Tu.tally(rest, Tu.Of{{{wy}n}}), {of(wy, "rest", "Lo.nap(O)", "or")}, o
def idles(@C, @H, @ST, @F, +e: {{@READY == False{{}} : Bool}}, +ht: T.Le(lag, top)) -> Turn(@CA, @STA):
  +x = {{Nat.mul(Lo.held(O), V) : Nat}}
  +y = {{@W1 : Nat}}
  (Nw{{a, p, tn, O, rest, lag, c, R}}, (leaves(False{{}}, @CA, @STA, e, a, p, tn, O, rest, {{==}}),
    (i, (Pr.out_goes(O, ro, iO, jO, R, R, A.le_succ(R), @GO), (w, ((c30, a20), (or, ((A.le_trans(lag, top, lo, ht, tl), A.le_refl(lag)),
      @lin{{{{ lag + (x + y) <= lag + (y + x) ||| x := Nat.mul(Lo.held(O), V) ||| y := Nat.mul(1n+c, D) }}}}))))))))

# ---- It works ----

# What a press pays with coal when a craft ends, or with none, beside the other's.
def beside(+a: Nat, +a2: Nat, +x: Nat, +q: Nat, +old: Nat, +new: Nat, +oth: Nat, +u: Nat, +h: T.Le(Nat.add(Nat.mul(a, q), old), Nat.add(u, Nat.add(Nat.mul(a2, q), new)))) -> T.Le(Nat.add(Nat.mul({SUM("a", "x")}, q), {SUM("old", "oth")}), Nat.add(u, Nat.add(Nat.mul({SUM("a2", "x")}, q), {SUM("new", "oth")}))):
  +d1 = {{Nat.mul(a, q) : Nat}}
  +d2 = {{Nat.mul(a2, q) : Nat}}
  +d3 = {{Nat.mul(x, q) : Nat}}
  %Equal.sym(Nat, Nat.mul({SUM("a", "x")}, q), {SUM("Nat.mul(a, q)", "Nat.mul(x, q)")}, A.add_mul({two("a", "x")}, q)) : T.Le(Nat.add(_, {SUM("old", "oth")}), Nat.add(u, Nat.add(Nat.mul({SUM("a2", "x")}, q), {SUM("new", "oth")})))
  %Equal.sym(Nat, Nat.mul({SUM("a2", "x")}, q), {SUM("Nat.mul(a2, q)", "Nat.mul(x, q)")}, A.add_mul({two("a2", "x")}, q)) : T.Le(Nat.add({SUM("Nat.mul(a, q)", "Nat.mul(x, q)")}, {SUM("old", "oth")}), Nat.add(u, Nat.add(_, {SUM("new", "oth")})))
  @lin{{{{ {L("d1", "d3")} + {L("old", "oth")} <= u + ({L("d2", "d3")} + {L("new", "oth")}) ||| d1 + old <= u + (d2 + new) :: h ||| d1 := Nat.mul(a, q) ||| d2 := Nat.mul(a2, q) ||| d3 := Nat.mul(x, q) }}}}

def paid(+a: Nat, +q: Nat, +D: Nat, +k: Nat) -> T.Le(Nat.add(Nat.mul(a, q), Nat.mul(2n+k, D)), Nat.add(D, Nat.add(Nat.mul(a, q), Nat.mul(1n+k, D)))):
  +d1 = {{Nat.mul(a, q) : Nat}}
  +v = {{Nat.mul(k, D) : Nat}}
  @lin{{{{ d1 + (D + (D + v)) <= D + (d1 + (D + v)) ||| d1 := Nat.mul(a, q) ||| v := Nat.mul(k, D) }}}}

@def P2 = Ck.cut(Ck.stepped(tm, p))
@def SK = +a: Nat, +p: U32, +tn: Nat, +xa: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +C: On.Bt, +O: On.Bt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +oth: Nat
@def SKA = a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth
def steps(+k: Nat, @C, @H, @SK, +R: Nat, +i: {item(SUM("Nat.mul(2n+k, D)", "oth"), "lag", "a", "rest")}, +o: Ou.Out_b(O, ro, R, 0n), +w2: Ck.Wound(tm, 1n+k, A.pred(R), @P2), +c30: T.Le(2n+k, 30n), +a20: T.Le(a, 20n), +or: Or.Ord(Nil{{}}, rest, {naps("Lo.nap(O)")}), +hl: T.Le(lag, Nat.add(D, lo)),
  +e: {{@READY == True{{}} : Bool}}, +l: {{U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == True{{}} : Bool}}) -> Turn(@CA, @SKA, 1n+k, R):
  +x = {{Nat.mul(Lo.held(O), V) : Nat}}
  +y = {{Nat.mul(k, D) : Nat}}
  +s = {{Nat.sub(lag, D) : Nat}}
  +us = {{Su.up(lag, D) : T.Le(lag, Nat.add(s, D))}}
  (Nw{{a, @P2, tn, O, rest, Nat.sub(lag, D), k, A.pred(R)}}, (leaves(True{{}}, @CA, @SKA, 1n+k, R, e, a, @P2, tn, O, rest,
      (%Equal.sym(Bool, U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)), True{{}}, l) : {{{HEAT("_")} == G.Moved{{G.Craft{{Ws.multi_press(), [0n, a], @P2, tn}}, @WK}} : G.Moved}}; {{==}})),
    (Be.works_b(C, rs, N, q, Kc, E, {SUM("Nat.mul(1n+k, D)", "oth")}, {SUM("Nat.mul(2n+k, D)", "oth")}, lag, {SUM("a", "xa")}, {SUM("a", "xa")}, Tu.tally(rest, Tu.Of{{6n}}), D, i, beside(a, a, xa, q, Nat.mul(2n+k, D), Nat.mul(1n+k, D), oth, D, paid(a, q, D, k))),
      (Pr.out_goes(O, ro, iO, jO, R, A.pred(R), Pr.pred_up(R), @GO), (w2, ((A.le_trans(1n+k, 2n+k, 30n, A.le_succ(1n+k), c30), a20), (or,
        ((Su.down(lag, D, lo, hl), Su.down(lag, D, lag, A.le_add_l(D, lag))),
          @lin{{{{ lag + (x + (D + y)) <= s + ((D + (D + y)) + x) ||| lag <= s + D :: us ||| x := Nat.mul(Lo.held(O), V) ||| y := Nat.mul(k, D) ||| s := Nat.sub(lag, D) }}}}))))))))

def steps.to(c: Nat, @C, @H, @SK, +R: Nat, @F, +e: {{@READY == True{{}} : Bool}}, +l: {{U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == True{{}} : Bool}}, wo: M.Both(T.Le(1n, c), Ck.Wound(tm, c, A.pred(R), @P2))) -> Turn(@CA, @STA):
  match c:
    case 0n:
      (w1, w2) = wo
      Empty.absurd(Turn(@CA, @SKA, 0n, R), A.false_true(w1))
    case 1n++k:
      (w1, w2) = wo
      steps(k, @CA, @HA, @SKA, R, i, o, w2, c30, a20, or, hl, e, l)

# ---- A craft ends ----

@def P3 = Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32))
@def O0 = On.Bt{{b, low, n}}
@def O3 = On.Bt{{Li.push(Li.push(b)), low, 0n}}
@def R3 = M.wake(Nat.is_eq(n, 60n), {wy}n, rest)
@def L3 = Nat.sub(lag, @W1)
@def S0 = a, p, tn, xa, xp, xt, M, C, @O0, z, done, rest, lag, oth, c, R
@def OFF = G.offload(2n, @PARTS, t, {me}, @NEAR, G.Moved{{G.Craft{{Ws.multi_press(), [0n, Nat.sub(a, 3n)], @P3, tn}}, {work("P.Kt{a, p, tn}", "@O0", "done", "rest")}}})

def wake_on(b: Bool, +j: Nat, +k: Nat, +rest: +List<Nat>) -> {{M.wake(b, j, Con{{k, rest}}) == Con{{k, M.wake(b, j, rest)}} : +List<Nat>}}:
  match b:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def over.at(@C, @H, +a: Nat, +p: U32, +tn: Nat, +xa: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +C: On.Bt, +b: Li.Pos, +low: U32, +n: Nat, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +oth: Nat, +c: Nat, +R: Nat, +i: {item(SUM("@W1", "oth"), "lag", "a", "rest")}, +o: Ou.Out(ro, 0n, 0n, b, low, n), +w: Ck.Wound(tm, 1n+c, R, p), +a20: T.Le(a, 20n), +or: Or.Ord(Nil{{}}, rest, {naps("n")}), +hl: T.Le(lag, Nat.add(D, lo)),
  +or2: Or.Ord(Nil{{}}, @R3, {naps("0n")}), +e: {{@READY == True{{}} : Bool}}, +l: {{U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == False{{}} : Bool}}, +fr: M.Yes(Ro.free(b, low)), two: Mo.Ends(@OFF, Nat.sub(a, 3n), @P3, {work("P.Kt{a, p, tn}", "@O3", "done", "@R3")})) -> Turn(@CA, @S0):
  (+j, +g) = two
  +v = {{Nat.mul(c, D) : Nat}}
  (Nw{{Nat.sub(a, 3n), @P3, j, @O3, @R3, @L3, 29n, 28n}}, (leaves(True{{}}, @CA, @S0, e, Nat.sub(a, 3n), @P3, j, @O3, @R3,
      (%Equal.sym(Bool, U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)), False{{}}, l) : {{{HEAT("_").replace("@WK", work("P.Kt{a, p, tn}", "@O0", "done", "rest"))} == G.Moved{{G.Craft{{Ws.multi_press(), [0n, Nat.sub(a, 3n)], @P3, j}}, {work("P.Kt{a, p, tn}", "@O3", "done", "@R3")}}} : G.Moved}}; g)),
    (Be.in_as(C, rs, N, q, Kc, E, {SUM("Nat.mul(30n, D)", "oth")}, @L3, {SUM("Nat.sub(a, 3n)", "xa")}, Tu.tally(rest, Tu.Of{{6n}}), Tu.tally(@R3, Tu.Of{{6n}}), Equal.trans(Nat, Tu.tally(rest, Tu.Of{{6n}}), Yo.awake(Lo.nap(C)), Tu.tally(@R3, Tu.Of{{6n}}), {of(6, "rest", "n", "or")}, Equal.sym(Nat, Tu.tally(@R3, Tu.Of{{6n}}), Yo.awake(Lo.nap(C)), {of(6, "@R3", "0n", "or2")})),
        Be.works_b(C, rs, N, q, Kc, E, {SUM("Nat.mul(30n, D)", "oth")}, {SUM("@W1", "oth")}, lag, {SUM("Nat.sub(a, 3n)", "xa")}, {SUM("a", "xa")}, Tu.tally(rest, Tu.Of{{6n}}), @W1, i, beside(a, Nat.sub(a, 3n), xa, q, @W1, Nat.mul(30n, D), oth, @W1, Be.pays(3n, a, q, @W1, Nat.mul(30n, D), M.right(Pr.power(late, t), Nat.is_le(3n, a), e), hq)))),
      (Pr.out_as(@O3, ro, 28n, 1n, Tu.tally(@R3, Tu.Of{{{wy}n}}), Equal.sym(Nat, Tu.tally(@R3, Tu.Of{{{wy}n}}), 1n, {of(wy, "@R3", "0n", "or2")}), Ou.out_two(ro, okO, b, low, n, o, fr)),
        (Ck.wound_over(tm, 1n+c, R, p, w, l), (({{==}}, Su.down(a, 3n, 20n, A.le_trans(a, 20n, 23n, a20, {{==}}))), (or2, ((Su.down(lag, @W1, lo, @lin{{{{ lag <= (D + v) + lo ||| lag <= D + lo :: hl ||| v := Nat.mul(c, D) }}}}), Su.down(lag, @W1, lag, A.le_add_l(@W1, lag))),
          Pr.books(b, D, V, c, lag, hV, Pr.two_count(b, M.left(Nat.is_lt(Li.count(b), 2n), U32.is_le(M.gap(), low), fr)))))))))))

'''
    oth = ('mb, ml, mn'); my = 'b, low, n'
    CALL = f'Po.two_{X.lower()}(tn, Nat.sub(a, 3n), @P3, tm, late, na, nb, {two("a, p, tn", "xa, xp, xt")}, {two(my, oth)}, cb, cl, cn, z, done, {todo("rest")}, 0n, t, M.left(Nat.is_lt(Li.count(b), 2n), U32.is_le(M.gap(), low), fr), M.right(Nat.is_lt(Li.count(b), 2n), U32.is_le(M.gap(), low), fr))'
    if A:
        w3 = lambda r: f'P.work(P.Kt{{a, p, tn}}, P.Kt{{xa, xp, xt}}, @O3, On.Bt{{mb, ml, mn}}, On.Bt{{cb, cl, cn}}, z, done, {r}, 0n)'
        OF2 = f'G.offload(2n, @PARTS, t, {me}, @NEAR, G.Moved{{G.Craft{{Ws.multi_press(), [0n, Nat.sub(a, 3n)], @P3, tn}}, P.work(P.Kt{{a, p, tn}}, P.Kt{{xa, xp, xt}}, @O0, On.Bt{{mb, ml, mn}}, On.Bt{{cb, cl, cn}}, z, done, Con{{1n, rest}}, 0n)}})'
        CALL = f'(%wake_on(Nat.is_eq(n, 60n), {wy}n, 1n, rest) : Mo.Ends({OF2}, Nat.sub(a, 3n), @P3, {w3("_")}); {CALL})'
    o += f'''def over(O: On.Bt, M: On.Bt, C: On.Bt, @C, @H, +a: Nat, +p: U32, +tn: Nat, +xa: Nat, +xp: U32, +xt: Nat, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +oth: Nat, +c: Nat, +R: Nat, @F,
  +e: {{@READY == True{{}} : Bool}}, +l: {{U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == False{{}} : Bool}}, +r0: {{R == 0n : Nat}}) -> Turn(@CA, @STA):
  match O M C:
    case On.Bt{{+b, +low, +n}} On.Bt{{+mb, +ml, +mn}} On.Bt{{+cb, +cl, +cn}}:
      +o2 = {{(%r0 : Ou.Out(ro, _, 0n, b, low, n); o) : Ou.Out(ro, 0n, 0n, b, low, n)}}
      +fr = {{Ou.out_free(ro, okO, b, low, n, o2) : M.Yes(Ro.free(b, low))}}
      over.at(@CA, @HA, a, p, tn, xa, xp, xt, On.Bt{{mb, ml, mn}}, On.Bt{{cb, cl, cn}}, b, low, n, z, done, rest, lag, oth, c, R, i, o2, w, a20, or, hl, Or.ord_wake_{wy}(Nil{{}}, rest, {two("n", "mn")}, cn, or), e, l, fr,
        {CALL})

# ---- The press's turn ----

def lack(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +w: Nat, +oth: Nat, +lag: Nat, +a: Nat, +xa: Nat, +u: Nat, +D: Nat, i: Be.In_b(x, rs, N, q, Kc, E, {SUM("w", "oth")}, lag, {SUM("a", "xa")}, u), +ee: T.Le(E, Nat.mul(5n, q)), +top: Nat, +ha: T.Le(a, 2n), +hx: T.Le(xa, 20n), +hw: T.Le(w, Nat.mul(30n, D)), +ho: T.Le(oth, Nat.mul(30n, D)),
  +h: T.Le(Nat.add(Nat.mul(22n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(60n, D), Kc))), top)) -> T.Le(lag, top):
  Be.idle_b(x, rs, N, q, Kc, E, {SUM("w", "oth")}, lag, {SUM("a", "xa")}, u, i, ee, 22n, top, Nat.mul(60n, D), @lin{{{{ {L("a", "xa")} <= 22 ||| a <= 2 :: ha ||| xa <= 20 :: hx }}}}, @lin{{{{ {L("w", "oth")} <= 60 * D ||| w <= 30 * D :: hw ||| oth <= 30 * D :: ho }}}}, h)

def works(l: Bool, @C, @H, @ST, @F, +e: {{@READY == True{{}} : Bool}}, +el: {{U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == l : Bool}}) -> Turn(@CA, @STA):
  match l:
    case True{{}}:
      steps.to(c, @CA, @HA, @SKA, R, @FA, e, el, Ck.wound_on(tm, c, R, p, w, el))
    case False{{}}:
      over(O, M, C, @CA, @HA, a, p, tn, xa, xp, xt, z, done, rest, lag, oth, c, R, @FA, e, el, Pr.calm_no(R, tm, c, p, w, el))

@def G = +x20: T.Le(xa, 20n), +o30: T.Le(oth, Nat.mul(30n, D))
def choose(cp: Bool, ca: Bool, @C, @H, @ST, @F, @G, +ep: {{Pr.power(late, t) == cp : Bool}}, +ea: {{Nat.is_le(3n, a) == ca : Bool}}, +cold: Pr.Cold(cp, lag, top)) -> Turn(@CA, @STA):
  match cp ca:
    case False{{}} ca:
      idles(@CA, @HA, @STA, @FA, (%Equal.sym(Bool, Pr.power(late, t), False{{}}, ep) : {{(_ && Nat.is_le(3n, a)) == False{{}} : Bool}}; {{==}}), cold)
    case True{{}} False{{}}:
      idles(@CA, @HA, @STA, @FA, (%Equal.sym(Bool, Pr.power(late, t), True{{}}, ep) : {{(_ && Nat.is_le(3n, a)) == False{{}} : Bool}}; ea),
        lack(C, rs, N, q, Kc, E, @W1, oth, lag, a, xa, Tu.tally(rest, Tu.Of{{6n}}), D, i, ee, top, Pr.few_two(a, ea), x20, A.mul_le_mul_r(1n+c, 30n, D, c30), o30, htop))
    case True{{}} True{{}}:
      works(U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)), @CA, @HA, @STA, @FA, (%Equal.sym(Bool, Pr.power(late, t), True{{}}, ep) : {{(_ && Nat.is_le(3n, a)) == True{{}} : Bool}}; ea), {{==}})

def press(@C, @H, @ST, @F, @G, +cold: Pr.Cold(Pr.power(late, t), lag, top)) -> Turn(@CA, @STA):
  choose(Pr.power(late, t), Nat.is_le(3n, a), @CA, @HA, @STA, @FA, x20, o30, {{==}}, {{==}}, cold)
'''
    open(f'{H}/src/MultiPairTurn{X}.bend', 'w').write(o)
one('A'); one('B')
