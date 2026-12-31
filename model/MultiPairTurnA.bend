import Base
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

# The turn of press A in the 6x4 for two (MultiPairOne.bend): it stands still, works,
# or ends a craft and puts two graphite on its belt, which is then free for them.
# As MultiPress.bend. Written by explore/multi/gen_pair_turn.py and fill.py.
#
# D: a step of work. q: a coal, ten steps. V: a graphite, 15 steps. The craft ends
# within 1 + c ticks of work and not before R + 1. xa: the other press's coal, oth:
# what its steps to come are worth, M: its way out. lag: the work asked and not done
# by both. lo: the most of it after this turn, top: when a press lacks coal.


# The state after the press's turn.
type Nw is Data:
  Nw{a: Nat, p: U32, tn: Nat, O: On.Bt, rest: +List<Nat>, lag: Nat, c: Nat, R: Nat}

def Fine(x: Nw, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +Kc: Nat, +E: Nat, +top: Nat, +lo: Nat, +a: Nat, +p: U32, +tn: Nat, +xa: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +C: On.Bt, +O: On.Bt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +oth: Nat, +c: Nat, +R: Nat) -> Data:
  match x:
    case Nw{+a2, +p2, +tn2, +O2, +rest2, +lag2, +c2, +R2}:
      M.Both({Se.visit(tm, late, na, nb, t, 0n, P.work(P.Kt{a, p, tn}, P.Kt{xa, xp, xt}, O, M, C, z, done, Con{1n, rest}, 0n)) == P.work(P.Kt{a2, p2, tn2}, P.Kt{xa, xp, xt}, O2, M, C, z, Con{0n, done}, Con{1n, rest2}, 0n) : G.Work},
        M.Both(Be.In_b(C, rs, N, q, Kc, E, Nat.add(Nat.mul(1n+c2, D), oth), lag2, Nat.add(a2, xa), Tu.tally(rest2, Tu.Of{6n})),
          M.Both(Ou.Out_b(O2, ro, R2, Tu.tally(rest2, Tu.Of{4n})),
            M.Both(Ck.Wound(tm, 1n+c2, R2, p2),
              M.Both(M.Both(T.Le(1n+c2, 30n), T.Le(a2, 20n)),
                M.Both(Or.Ord(Nil{}, rest2, Lo.nap(O2), Lo.nap(M), Lo.nap(C)),
                  M.Both(M.Both(T.Le(lag2, lo), T.Le(lag2, lag)),
                    T.Le(Nat.add(lag, Nat.add(Nat.mul(Lo.held(O), V), Nat.mul(1n+c2, D))), Nat.add(lag2, Nat.add(Nat.mul(1n+c, D), Nat.mul(Lo.held(O2), V)))))))))))

def Turn(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +Kc: Nat, +E: Nat, +top: Nat, +lo: Nat, +a: Nat, +p: U32, +tn: Nat, +xa: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +C: On.Bt, +O: On.Bt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +oth: Nat, +c: Nat, +R: Nat) -> Data:
  Sigma<&2, &2, Nw, x => Fine(x, tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, c, R)>

# ---- The model ----

# Nothing is in store, so the dump changes nothing.
def dump_none(f: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +a: Nat, +p: U32, +tn: Nat, +w: G.Work) -> {G.dump(f, P.parts(tm, late, na, nb), t, 0n, B.permute(na, P.sides_a()), G.Moved{G.Craft{Ws.multi_press(), [0n, a], p, tn}, w}) == G.Moved{G.Craft{Ws.multi_press(), [0n, a], p, tn}, w} : G.Moved}:
  match f:
    case True{}:
      {==}
    case False{}:
      {==}

def cooks(+ready: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +Kc: Nat, +E: Nat, +top: Nat, +lo: Nat, +a: Nat, +p: U32, +tn: Nat, +xa: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +C: On.Bt, +O: On.Bt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +oth: Nat, +c: Nat, +R: Nat) -> G.Moved:
  G.cook(ready, Ws.multi_press(), [0n, a], p, tn, Ck.gain(tm), Ck.full(tm), P.parts(tm, late, na, nb), t, 0n, B.permute(na, P.sides_a()), P.work(P.Kt{a, p, tn}, P.Kt{xa, xp, xt}, O, M, C, z, done, Con{1n, rest}, 0n))

def turn_is(+r: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +Kc: Nat, +E: Nat, +top: Nat, +lo: Nat, +a: Nat, +p: U32, +tn: Nat, +xa: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +C: On.Bt, +O: On.Bt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +oth: Nat, +c: Nat, +R: Nat, +e: {(Pr.power(late, t) && Nat.is_le(3n, a)) == r : Bool}) -> {Se.visit(tm, late, na, nb, t, 0n, P.work(P.Kt{a, p, tn}, P.Kt{xa, xp, xt}, O, M, C, z, done, Con{1n, rest}, 0n)) == G.settle(0n, G.dump(B.fire_of(t), P.parts(tm, late, na, nb), t, 0n, B.permute(na, P.sides_a()), cooks(r, tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, c, R))) : G.Work}:
  %Equal.trans(Bool, ((True{} && (Pr.power(late, t) && True{})) && (True{} && (Nat.is_le(3n, a) && True{}))), (Pr.power(late, t) && Nat.is_le(3n, a)), r, Pr.ready_as(Pr.power(late, t), Nat.is_le(3n, a)), e) :
    {Se.visit(tm, late, na, nb, t, 0n, P.work(P.Kt{a, p, tn}, P.Kt{xa, xp, xt}, O, M, C, z, done, Con{1n, rest}, 0n)) == G.settle(0n, G.dump(B.fire_of(t), P.parts(tm, late, na, nb), t, 0n, B.permute(na, P.sides_a()), cooks(_, tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, c, R))) : G.Work}
  {==}

# What the cooking leaves is what the visit leaves.
def leaves(+r: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +Kc: Nat, +E: Nat, +top: Nat, +lo: Nat, +a: Nat, +p: U32, +tn: Nat, +xa: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +C: On.Bt, +O: On.Bt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +oth: Nat, +c: Nat, +R: Nat, +e: {(Pr.power(late, t) && Nat.is_le(3n, a)) == r : Bool}, +a2: Nat, +p2: U32, +tn2: Nat, +O2: On.Bt, +rest2: +List<Nat>, +h: {cooks(r, tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, c, R) == G.Moved{G.Craft{Ws.multi_press(), [0n, a2], p2, tn2}, P.work(P.Kt{a, p, tn}, P.Kt{xa, xp, xt}, O2, M, C, z, done, Con{1n, rest2}, 0n)} : G.Moved}) -> {Se.visit(tm, late, na, nb, t, 0n, P.work(P.Kt{a, p, tn}, P.Kt{xa, xp, xt}, O, M, C, z, done, Con{1n, rest}, 0n)) == P.work(P.Kt{a2, p2, tn2}, P.Kt{xa, xp, xt}, O2, M, C, z, Con{0n, done}, Con{1n, rest2}, 0n) : G.Work}:
  %Equal.sym(G.Work, Se.visit(tm, late, na, nb, t, 0n, P.work(P.Kt{a, p, tn}, P.Kt{xa, xp, xt}, O, M, C, z, done, Con{1n, rest}, 0n)), G.settle(0n, G.dump(B.fire_of(t), P.parts(tm, late, na, nb), t, 0n, B.permute(na, P.sides_a()), cooks(r, tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, c, R))), turn_is(r, tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, c, R, e)) : {_ == P.work(P.Kt{a2, p2, tn2}, P.Kt{xa, xp, xt}, O2, M, C, z, Con{0n, done}, Con{1n, rest2}, 0n) : G.Work}
  %Equal.sym(G.Moved, cooks(r, tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, c, R), G.Moved{G.Craft{Ws.multi_press(), [0n, a2], p2, tn2}, P.work(P.Kt{a, p, tn}, P.Kt{xa, xp, xt}, O2, M, C, z, done, Con{1n, rest2}, 0n)}, h) : {G.settle(0n, G.dump(B.fire_of(t), P.parts(tm, late, na, nb), t, 0n, B.permute(na, P.sides_a()), _)) == P.work(P.Kt{a2, p2, tn2}, P.Kt{xa, xp, xt}, O2, M, C, z, Con{0n, done}, Con{1n, rest2}, 0n) : G.Work}
  %Equal.sym(G.Moved, G.dump(B.fire_of(t), P.parts(tm, late, na, nb), t, 0n, B.permute(na, P.sides_a()), G.Moved{G.Craft{Ws.multi_press(), [0n, a2], p2, tn2}, P.work(P.Kt{a, p, tn}, P.Kt{xa, xp, xt}, O2, M, C, z, done, Con{1n, rest2}, 0n)}), G.Moved{G.Craft{Ws.multi_press(), [0n, a2], p2, tn2}, P.work(P.Kt{a, p, tn}, P.Kt{xa, xp, xt}, O2, M, C, z, done, Con{1n, rest2}, 0n)}, dump_none(B.fire_of(t), tm, late, na, nb, t, a2, p2, tn2, P.work(P.Kt{a, p, tn}, P.Kt{xa, xp, xt}, O2, M, C, z, done, Con{1n, rest2}, 0n))) : {G.settle(0n, _) == P.work(P.Kt{a2, p2, tn2}, P.Kt{xa, xp, xt}, O2, M, C, z, Con{0n, done}, Con{1n, rest2}, 0n) : G.Work}
  {==}

# ---- It stands still ----

def idles(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +Kc: Nat, +E: Nat, +top: Nat, +lo: Nat, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ee: T.Le(E, Nat.mul(5n, q)), +hq: T.Le(Nat.mul(3n, q), Nat.mul(30n, D)), +hV: T.Le(Nat.mul(30n, D), Nat.mul(2n, V)), +htop: T.Le(Nat.add(Nat.mul(22n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(60n, D), Kc))), top), +tl: T.Le(top, lo), +a: Nat, +p: U32, +tn: Nat, +xa: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +C: On.Bt, +O: On.Bt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +oth: Nat, +c: Nat, +R: Nat, +i: Be.In_b(C, rs, N, q, Kc, E, Nat.add(Nat.mul(1n+c, D), oth), lag, Nat.add(a, xa), Tu.tally(rest, Tu.Of{6n})), +o: Ou.Out_b(O, ro, R, 0n), +w: Ck.Wound(tm, 1n+c, R, p), +c30: T.Le(1n+c, 30n), +a20: T.Le(a, 20n), +or: Or.Ord(Nil{}, rest, Lo.nap(O), Lo.nap(M), Lo.nap(C)), +hl: T.Le(lag, Nat.add(D, lo)), +e: {(Pr.power(late, t) && Nat.is_le(3n, a)) == False{} : Bool}, +ht: T.Le(lag, top)) -> Turn(tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, c, R):
  +x = {Nat.mul(Lo.held(O), V) : Nat}
  +y = {Nat.mul(1n+c, D) : Nat}
  (Nw{a, p, tn, O, rest, lag, c, R}, (leaves(False{}, tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, c, R, e, a, p, tn, O, rest, {==}),
    (i, (Pr.out_goes(O, ro, iO, jO, R, R, A.le_succ(R), Tu.tally(rest, Tu.Of{4n}), Or.of_4(Nil{}, rest, Lo.nap(O), Lo.nap(M), Lo.nap(C), {==}, or), o), (w, ((c30, a20), (or, ((A.le_trans(lag, top, lo, ht, tl), A.le_refl(lag)),
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}}, [], [lag, Nat.mul(Lo.held(O), V), Nat.mul(1n+c, D)], Unit{}, {==})))))))))

# ---- It works ----

# What a press pays with coal when a craft ends, or with none, beside the other's.
def beside(+a: Nat, +a2: Nat, +x: Nat, +q: Nat, +old: Nat, +new: Nat, +oth: Nat, +u: Nat, +h: T.Le(Nat.add(Nat.mul(a, q), old), Nat.add(u, Nat.add(Nat.mul(a2, q), new)))) -> T.Le(Nat.add(Nat.mul(Nat.add(a, x), q), Nat.add(old, oth)), Nat.add(u, Nat.add(Nat.mul(Nat.add(a2, x), q), Nat.add(new, oth)))):
  +d1 = {Nat.mul(a, q) : Nat}
  +d2 = {Nat.mul(a2, q) : Nat}
  +d3 = {Nat.mul(x, q) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.add(a, x), q), Nat.add(Nat.mul(a, q), Nat.mul(x, q)), A.add_mul(a, x, q)) : T.Le(Nat.add(_, Nat.add(old, oth)), Nat.add(u, Nat.add(Nat.mul(Nat.add(a2, x), q), Nat.add(new, oth))))
  %Equal.sym(Nat, Nat.mul(Nat.add(a2, x), q), Nat.add(Nat.mul(a2, q), Nat.mul(x, q)), A.add_mul(a2, x, q)) : T.Le(Nat.add(Nat.add(Nat.mul(a, q), Nat.mul(x, q)), Nat.add(old, oth)), Nat.add(u, Nat.add(_, Nat.add(new, oth))))
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.V{4n}, T.Plus{T.Plus{T.V{5n}, T.V{1n}}, T.Plus{T.V{6n}, T.V{3n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}], [Nat.mul(a, q), Nat.mul(x, q), old, oth, u, Nat.mul(a2, q), new], (h, Unit{}), {==})

def paid(+a: Nat, +q: Nat, +D: Nat, +k: Nat) -> T.Le(Nat.add(Nat.mul(a, q), Nat.mul(2n+k, D)), Nat.add(D, Nat.add(Nat.mul(a, q), Nat.mul(1n+k, D)))):
  +d1 = {Nat.mul(a, q) : Nat}
  +v = {Nat.mul(k, D) : Nat}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}}, [], [Nat.mul(a, q), D, Nat.mul(k, D)], Unit{}, {==})

def steps(+k: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +Kc: Nat, +E: Nat, +top: Nat, +lo: Nat, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ee: T.Le(E, Nat.mul(5n, q)), +hq: T.Le(Nat.mul(3n, q), Nat.mul(30n, D)), +hV: T.Le(Nat.mul(30n, D), Nat.mul(2n, V)), +htop: T.Le(Nat.add(Nat.mul(22n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(60n, D), Kc))), top), +tl: T.Le(top, lo), +a: Nat, +p: U32, +tn: Nat, +xa: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +C: On.Bt, +O: On.Bt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +oth: Nat, +R: Nat, +i: Be.In_b(C, rs, N, q, Kc, E, Nat.add(Nat.mul(2n+k, D), oth), lag, Nat.add(a, xa), Tu.tally(rest, Tu.Of{6n})), +o: Ou.Out_b(O, ro, R, 0n), +w2: Ck.Wound(tm, 1n+k, A.pred(R), Ck.cut(Ck.stepped(tm, p))), +c30: T.Le(2n+k, 30n), +a20: T.Le(a, 20n), +or: Or.Ord(Nil{}, rest, Lo.nap(O), Lo.nap(M), Lo.nap(C)), +hl: T.Le(lag, Nat.add(D, lo)),
  +e: {(Pr.power(late, t) && Nat.is_le(3n, a)) == True{} : Bool}, +l: {U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == True{} : Bool}) -> Turn(tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, 1n+k, R):
  +x = {Nat.mul(Lo.held(O), V) : Nat}
  +y = {Nat.mul(k, D) : Nat}
  +s = {Nat.sub(lag, D) : Nat}
  +us = {Su.up(lag, D) : T.Le(lag, Nat.add(s, D))}
  (Nw{a, Ck.cut(Ck.stepped(tm, p)), tn, O, rest, Nat.sub(lag, D), k, A.pred(R)}, (leaves(True{}, tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, 1n+k, R, e, a, Ck.cut(Ck.stepped(tm, p)), tn, O, rest,
      (%Equal.sym(Bool, U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)), True{}, l) : {G.heat(_, Ws.multi_press(), [0n, a], Ck.stepped(tm, p), Ck.full(tm), tn, P.parts(tm, late, na, nb), t, 0n, B.permute(na, P.sides_a()), P.work(P.Kt{a, p, tn}, P.Kt{xa, xp, xt}, O, M, C, z, done, Con{1n, rest}, 0n)) == G.Moved{G.Craft{Ws.multi_press(), [0n, a], Ck.cut(Ck.stepped(tm, p)), tn}, P.work(P.Kt{a, p, tn}, P.Kt{xa, xp, xt}, O, M, C, z, done, Con{1n, rest}, 0n)} : G.Moved}; {==})),
    (Be.works_b(C, rs, N, q, Kc, E, Nat.add(Nat.mul(1n+k, D), oth), Nat.add(Nat.mul(2n+k, D), oth), lag, Nat.add(a, xa), Nat.add(a, xa), Tu.tally(rest, Tu.Of{6n}), D, i, beside(a, a, xa, q, Nat.mul(2n+k, D), Nat.mul(1n+k, D), oth, D, paid(a, q, D, k))),
      (Pr.out_goes(O, ro, iO, jO, R, A.pred(R), Pr.pred_up(R), Tu.tally(rest, Tu.Of{4n}), Or.of_4(Nil{}, rest, Lo.nap(O), Lo.nap(M), Lo.nap(C), {==}, or), o), (w2, ((A.le_trans(1n+k, 2n+k, 30n, A.le_succ(1n+k), c30), a20), (or,
        ((Su.down(lag, D, lo, hl), Su.down(lag, D, lag, A.le_add_l(D, lag))),
          T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.V{3n}}}, T.V{1n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{2n}}}], [lag, Nat.mul(Lo.held(O), V), D, Nat.mul(k, D), Nat.sub(lag, D)], (us, Unit{}), {==})))))))))

def steps.to(c: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +Kc: Nat, +E: Nat, +top: Nat, +lo: Nat, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ee: T.Le(E, Nat.mul(5n, q)), +hq: T.Le(Nat.mul(3n, q), Nat.mul(30n, D)), +hV: T.Le(Nat.mul(30n, D), Nat.mul(2n, V)), +htop: T.Le(Nat.add(Nat.mul(22n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(60n, D), Kc))), top), +tl: T.Le(top, lo), +a: Nat, +p: U32, +tn: Nat, +xa: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +C: On.Bt, +O: On.Bt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +oth: Nat, +R: Nat, +i: Be.In_b(C, rs, N, q, Kc, E, Nat.add(Nat.mul(1n+c, D), oth), lag, Nat.add(a, xa), Tu.tally(rest, Tu.Of{6n})), +o: Ou.Out_b(O, ro, R, 0n), +w: Ck.Wound(tm, 1n+c, R, p), +c30: T.Le(1n+c, 30n), +a20: T.Le(a, 20n), +or: Or.Ord(Nil{}, rest, Lo.nap(O), Lo.nap(M), Lo.nap(C)), +hl: T.Le(lag, Nat.add(D, lo)), +e: {(Pr.power(late, t) && Nat.is_le(3n, a)) == True{} : Bool}, +l: {U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == True{} : Bool}, wo: M.Both(T.Le(1n, c), Ck.Wound(tm, c, A.pred(R), Ck.cut(Ck.stepped(tm, p))))) -> Turn(tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, c, R):
  match c:
    case 0n:
      (w1, w2) = wo
      Empty.absurd(Turn(tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, 0n, R), A.false_true(w1))
    case 1n++k:
      (w1, w2) = wo
      steps(k, tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, okO, iO, jO, ee, hq, hV, htop, tl, a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, R, i, o, w2, c30, a20, or, hl, e, l)

# ---- A craft ends ----


def wake_on(b: Bool, +j: Nat, +k: Nat, +rest: +List<Nat>) -> {M.wake(b, j, Con{k, rest}) == Con{k, M.wake(b, j, rest)} : +List<Nat>}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def over.at(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +Kc: Nat, +E: Nat, +top: Nat, +lo: Nat, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ee: T.Le(E, Nat.mul(5n, q)), +hq: T.Le(Nat.mul(3n, q), Nat.mul(30n, D)), +hV: T.Le(Nat.mul(30n, D), Nat.mul(2n, V)), +htop: T.Le(Nat.add(Nat.mul(22n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(60n, D), Kc))), top), +tl: T.Le(top, lo), +a: Nat, +p: U32, +tn: Nat, +xa: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +C: On.Bt, +b: Li.Pos, +low: U32, +n: Nat, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +oth: Nat, +c: Nat, +R: Nat, +i: Be.In_b(C, rs, N, q, Kc, E, Nat.add(Nat.mul(1n+c, D), oth), lag, Nat.add(a, xa), Tu.tally(rest, Tu.Of{6n})), +o: Ou.Out(ro, 0n, 0n, b, low, n), +w: Ck.Wound(tm, 1n+c, R, p), +a20: T.Le(a, 20n), +or: Or.Ord(Nil{}, rest, n, Lo.nap(M), Lo.nap(C)), +hl: T.Le(lag, Nat.add(D, lo)),
  +or2: Or.Ord(Nil{}, M.wake(Nat.is_eq(n, 60n), 4n, rest), 0n, Lo.nap(M), Lo.nap(C)), +e: {(Pr.power(late, t) && Nat.is_le(3n, a)) == True{} : Bool}, +l: {U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == False{} : Bool}, +fr: M.Yes(Ro.free(b, low)), two: Mo.Ends(G.offload(2n, P.parts(tm, late, na, nb), t, 0n, B.permute(na, P.sides_a()), G.Moved{G.Craft{Ws.multi_press(), [0n, Nat.sub(a, 3n)], Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), tn}, P.work(P.Kt{a, p, tn}, P.Kt{xa, xp, xt}, On.Bt{b, low, n}, M, C, z, done, Con{1n, rest}, 0n)}), Nat.sub(a, 3n), Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), P.work(P.Kt{a, p, tn}, P.Kt{xa, xp, xt}, On.Bt{Li.push(Li.push(b)), low, 0n}, M, C, z, done, Con{1n, M.wake(Nat.is_eq(n, 60n), 4n, rest)}, 0n))) -> Turn(tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, a, p, tn, xa, xp, xt, M, C, On.Bt{b, low, n}, z, done, rest, lag, oth, c, R):
  (+j, +g) = two
  +v = {Nat.mul(c, D) : Nat}
  (Nw{Nat.sub(a, 3n), Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), j, On.Bt{Li.push(Li.push(b)), low, 0n}, M.wake(Nat.is_eq(n, 60n), 4n, rest), Nat.sub(lag, Nat.mul(1n+c, D)), 29n, 28n}, (leaves(True{}, tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, a, p, tn, xa, xp, xt, M, C, On.Bt{b, low, n}, z, done, rest, lag, oth, c, R, e, Nat.sub(a, 3n), Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), j, On.Bt{Li.push(Li.push(b)), low, 0n}, M.wake(Nat.is_eq(n, 60n), 4n, rest),
      (%Equal.sym(Bool, U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)), False{}, l) : {G.heat(_, Ws.multi_press(), [0n, a], Ck.stepped(tm, p), Ck.full(tm), tn, P.parts(tm, late, na, nb), t, 0n, B.permute(na, P.sides_a()), P.work(P.Kt{a, p, tn}, P.Kt{xa, xp, xt}, On.Bt{b, low, n}, M, C, z, done, Con{1n, rest}, 0n)) == G.Moved{G.Craft{Ws.multi_press(), [0n, Nat.sub(a, 3n)], Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), j}, P.work(P.Kt{a, p, tn}, P.Kt{xa, xp, xt}, On.Bt{Li.push(Li.push(b)), low, 0n}, M, C, z, done, Con{1n, M.wake(Nat.is_eq(n, 60n), 4n, rest)}, 0n)} : G.Moved}; g)),
    (Be.in_as(C, rs, N, q, Kc, E, Nat.add(Nat.mul(30n, D), oth), Nat.sub(lag, Nat.mul(1n+c, D)), Nat.add(Nat.sub(a, 3n), xa), Tu.tally(rest, Tu.Of{6n}), Tu.tally(M.wake(Nat.is_eq(n, 60n), 4n, rest), Tu.Of{6n}), Equal.trans(Nat, Tu.tally(rest, Tu.Of{6n}), Yo.awake(Lo.nap(C)), Tu.tally(M.wake(Nat.is_eq(n, 60n), 4n, rest), Tu.Of{6n}), Or.of_6(Nil{}, rest, n, Lo.nap(M), Lo.nap(C), {==}, or), Equal.sym(Nat, Tu.tally(M.wake(Nat.is_eq(n, 60n), 4n, rest), Tu.Of{6n}), Yo.awake(Lo.nap(C)), Or.of_6(Nil{}, M.wake(Nat.is_eq(n, 60n), 4n, rest), 0n, Lo.nap(M), Lo.nap(C), {==}, or2))),
        Be.works_b(C, rs, N, q, Kc, E, Nat.add(Nat.mul(30n, D), oth), Nat.add(Nat.mul(1n+c, D), oth), lag, Nat.add(Nat.sub(a, 3n), xa), Nat.add(a, xa), Tu.tally(rest, Tu.Of{6n}), Nat.mul(1n+c, D), i, beside(a, Nat.sub(a, 3n), xa, q, Nat.mul(1n+c, D), Nat.mul(30n, D), oth, Nat.mul(1n+c, D), Be.pays(3n, a, q, Nat.mul(1n+c, D), Nat.mul(30n, D), M.right(Pr.power(late, t), Nat.is_le(3n, a), e), hq)))),
      (Pr.out_as(On.Bt{Li.push(Li.push(b)), low, 0n}, ro, 28n, 1n, Tu.tally(M.wake(Nat.is_eq(n, 60n), 4n, rest), Tu.Of{4n}), Equal.sym(Nat, Tu.tally(M.wake(Nat.is_eq(n, 60n), 4n, rest), Tu.Of{4n}), 1n, Or.of_4(Nil{}, M.wake(Nat.is_eq(n, 60n), 4n, rest), 0n, Lo.nap(M), Lo.nap(C), {==}, or2)), Ou.out_two(ro, okO, b, low, n, o, fr)),
        (Ck.wound_over(tm, 1n+c, R, p, w, l), (({==}, Su.down(a, 3n, 20n, A.le_trans(a, 20n, 23n, a20, {==}))), (or2, ((Su.down(lag, Nat.mul(1n+c, D), lo, T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}], [lag, D, Nat.mul(c, D), lo], (hl, Unit{}), {==})), Su.down(lag, Nat.mul(1n+c, D), lag, A.le_add_l(Nat.mul(1n+c, D), lag))),
          Pr.books(b, D, V, c, lag, hV, Pr.two_count(b, M.left(Nat.is_lt(Li.count(b), 2n), U32.is_le(M.gap(), low), fr)))))))))))

def over(O: On.Bt, M: On.Bt, C: On.Bt, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +Kc: Nat, +E: Nat, +top: Nat, +lo: Nat, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ee: T.Le(E, Nat.mul(5n, q)), +hq: T.Le(Nat.mul(3n, q), Nat.mul(30n, D)), +hV: T.Le(Nat.mul(30n, D), Nat.mul(2n, V)), +htop: T.Le(Nat.add(Nat.mul(22n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(60n, D), Kc))), top), +tl: T.Le(top, lo), +a: Nat, +p: U32, +tn: Nat, +xa: Nat, +xp: U32, +xt: Nat, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +oth: Nat, +c: Nat, +R: Nat, +i: Be.In_b(C, rs, N, q, Kc, E, Nat.add(Nat.mul(1n+c, D), oth), lag, Nat.add(a, xa), Tu.tally(rest, Tu.Of{6n})), +o: Ou.Out_b(O, ro, R, 0n), +w: Ck.Wound(tm, 1n+c, R, p), +c30: T.Le(1n+c, 30n), +a20: T.Le(a, 20n), +or: Or.Ord(Nil{}, rest, Lo.nap(O), Lo.nap(M), Lo.nap(C)), +hl: T.Le(lag, Nat.add(D, lo)),
  +e: {(Pr.power(late, t) && Nat.is_le(3n, a)) == True{} : Bool}, +l: {U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == False{} : Bool}, +r0: {R == 0n : Nat}) -> Turn(tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, c, R):
  match O M C:
    case On.Bt{+b, +low, +n} On.Bt{+mb, +ml, +mn} On.Bt{+cb, +cl, +cn}:
      +o2 = {(%r0 : Ou.Out(ro, _, 0n, b, low, n); o) : Ou.Out(ro, 0n, 0n, b, low, n)}
      +fr = {Ou.out_free(ro, okO, b, low, n, o2) : M.Yes(Ro.free(b, low))}
      over.at(tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, okO, iO, jO, ee, hq, hV, htop, tl, a, p, tn, xa, xp, xt, On.Bt{mb, ml, mn}, On.Bt{cb, cl, cn}, b, low, n, z, done, rest, lag, oth, c, R, i, o2, w, a20, or, hl, Or.ord_wake_4(Nil{}, rest, n, mn, cn, or), e, l, fr,
        (%wake_on(Nat.is_eq(n, 60n), 4n, 1n, rest) : Mo.Ends(G.offload(2n, P.parts(tm, late, na, nb), t, 0n, B.permute(na, P.sides_a()), G.Moved{G.Craft{Ws.multi_press(), [0n, Nat.sub(a, 3n)], Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), tn}, P.work(P.Kt{a, p, tn}, P.Kt{xa, xp, xt}, On.Bt{b, low, n}, On.Bt{mb, ml, mn}, On.Bt{cb, cl, cn}, z, done, Con{1n, rest}, 0n)}), Nat.sub(a, 3n), Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), P.work(P.Kt{a, p, tn}, P.Kt{xa, xp, xt}, On.Bt{Li.push(Li.push(b)), low, 0n}, On.Bt{mb, ml, mn}, On.Bt{cb, cl, cn}, z, done, _, 0n)); Po.two_a(tn, Nat.sub(a, 3n), Ck.cut((Ck.stepped(tm, p) - Ck.full(tm) : U32)), tm, late, na, nb, a, p, tn, xa, xp, xt, b, low, n, mb, ml, mn, cb, cl, cn, z, done, Con{1n, rest}, 0n, t, M.left(Nat.is_lt(Li.count(b), 2n), U32.is_le(M.gap(), low), fr), M.right(Nat.is_lt(Li.count(b), 2n), U32.is_le(M.gap(), low), fr))))

# ---- The press's turn ----

def lack(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +w: Nat, +oth: Nat, +lag: Nat, +a: Nat, +xa: Nat, +u: Nat, +D: Nat, i: Be.In_b(x, rs, N, q, Kc, E, Nat.add(w, oth), lag, Nat.add(a, xa), u), +ee: T.Le(E, Nat.mul(5n, q)), +top: Nat, +ha: T.Le(a, 2n), +hx: T.Le(xa, 20n), +hw: T.Le(w, Nat.mul(30n, D)), +ho: T.Le(oth, Nat.mul(30n, D)),
  +h: T.Le(Nat.add(Nat.mul(22n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(60n, D), Kc))), top)) -> T.Le(lag, top):
  Be.idle_b(x, rs, N, q, Kc, E, Nat.add(w, oth), lag, Nat.add(a, xa), u, i, ee, 22n, top, Nat.mul(60n, D), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{22n}}, [T.Claim{T.V{0n}, T.K{2n}}, T.Claim{T.V{1n}, T.K{20n}}], [a, xa], (ha, (hx, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{60n, T.V{2n}}}, [T.Claim{T.V{0n}, T.Times{30n, T.V{2n}}}, T.Claim{T.V{1n}, T.Times{30n, T.V{2n}}}], [w, oth, D], (hw, (ho, Unit{})), {==}), h)

def works(l: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +Kc: Nat, +E: Nat, +top: Nat, +lo: Nat, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ee: T.Le(E, Nat.mul(5n, q)), +hq: T.Le(Nat.mul(3n, q), Nat.mul(30n, D)), +hV: T.Le(Nat.mul(30n, D), Nat.mul(2n, V)), +htop: T.Le(Nat.add(Nat.mul(22n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(60n, D), Kc))), top), +tl: T.Le(top, lo), +a: Nat, +p: U32, +tn: Nat, +xa: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +C: On.Bt, +O: On.Bt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +oth: Nat, +c: Nat, +R: Nat, +i: Be.In_b(C, rs, N, q, Kc, E, Nat.add(Nat.mul(1n+c, D), oth), lag, Nat.add(a, xa), Tu.tally(rest, Tu.Of{6n})), +o: Ou.Out_b(O, ro, R, 0n), +w: Ck.Wound(tm, 1n+c, R, p), +c30: T.Le(1n+c, 30n), +a20: T.Le(a, 20n), +or: Or.Ord(Nil{}, rest, Lo.nap(O), Lo.nap(M), Lo.nap(C)), +hl: T.Le(lag, Nat.add(D, lo)), +e: {(Pr.power(late, t) && Nat.is_le(3n, a)) == True{} : Bool}, +el: {U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)) == l : Bool}) -> Turn(tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, c, R):
  match l:
    case True{}:
      steps.to(c, tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, okO, iO, jO, ee, hq, hV, htop, tl, a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, R, i, o, w, c30, a20, or, hl, e, el, Ck.wound_on(tm, c, R, p, w, el))
    case False{}:
      over(O, M, C, tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, okO, iO, jO, ee, hq, hV, htop, tl, a, p, tn, xa, xp, xt, z, done, rest, lag, oth, c, R, i, o, w, c30, a20, or, hl, e, el, Pr.calm_no(R, tm, c, p, w, el))

def choose(cp: Bool, ca: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +Kc: Nat, +E: Nat, +top: Nat, +lo: Nat, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ee: T.Le(E, Nat.mul(5n, q)), +hq: T.Le(Nat.mul(3n, q), Nat.mul(30n, D)), +hV: T.Le(Nat.mul(30n, D), Nat.mul(2n, V)), +htop: T.Le(Nat.add(Nat.mul(22n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(60n, D), Kc))), top), +tl: T.Le(top, lo), +a: Nat, +p: U32, +tn: Nat, +xa: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +C: On.Bt, +O: On.Bt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +oth: Nat, +c: Nat, +R: Nat, +i: Be.In_b(C, rs, N, q, Kc, E, Nat.add(Nat.mul(1n+c, D), oth), lag, Nat.add(a, xa), Tu.tally(rest, Tu.Of{6n})), +o: Ou.Out_b(O, ro, R, 0n), +w: Ck.Wound(tm, 1n+c, R, p), +c30: T.Le(1n+c, 30n), +a20: T.Le(a, 20n), +or: Or.Ord(Nil{}, rest, Lo.nap(O), Lo.nap(M), Lo.nap(C)), +hl: T.Le(lag, Nat.add(D, lo)), +x20: T.Le(xa, 20n), +o30: T.Le(oth, Nat.mul(30n, D)), +ep: {Pr.power(late, t) == cp : Bool}, +ea: {Nat.is_le(3n, a) == ca : Bool}, +cold: Pr.Cold(cp, lag, top)) -> Turn(tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, c, R):
  match cp ca:
    case False{} ca:
      idles(tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, okO, iO, jO, ee, hq, hV, htop, tl, a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, c, R, i, o, w, c30, a20, or, hl, (%Equal.sym(Bool, Pr.power(late, t), False{}, ep) : {(_ && Nat.is_le(3n, a)) == False{} : Bool}; {==}), cold)
    case True{} False{}:
      idles(tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, okO, iO, jO, ee, hq, hV, htop, tl, a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, c, R, i, o, w, c30, a20, or, hl, (%Equal.sym(Bool, Pr.power(late, t), True{}, ep) : {(_ && Nat.is_le(3n, a)) == False{} : Bool}; ea),
        lack(C, rs, N, q, Kc, E, Nat.mul(1n+c, D), oth, lag, a, xa, Tu.tally(rest, Tu.Of{6n}), D, i, ee, top, Pr.few_two(a, ea), x20, A.mul_le_mul_r(1n+c, 30n, D, c30), o30, htop))
    case True{} True{}:
      works(U32.is_lt(Ck.stepped(tm, p), Ck.full(tm)), tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, okO, iO, jO, ee, hq, hV, htop, tl, a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, c, R, i, o, w, c30, a20, or, hl, (%Equal.sym(Bool, Pr.power(late, t), True{}, ep) : {(_ && Nat.is_le(3n, a)) == True{} : Bool}; ea), {==})

def press(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +Kc: Nat, +E: Nat, +top: Nat, +lo: Nat, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ee: T.Le(E, Nat.mul(5n, q)), +hq: T.Le(Nat.mul(3n, q), Nat.mul(30n, D)), +hV: T.Le(Nat.mul(30n, D), Nat.mul(2n, V)), +htop: T.Le(Nat.add(Nat.mul(22n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(60n, D), Kc))), top), +tl: T.Le(top, lo), +a: Nat, +p: U32, +tn: Nat, +xa: Nat, +xp: U32, +xt: Nat, +M: On.Bt, +C: On.Bt, +O: On.Bt, +z: Nat, +done: +List<Nat>, +rest: +List<Nat>, +lag: Nat, +oth: Nat, +c: Nat, +R: Nat, +i: Be.In_b(C, rs, N, q, Kc, E, Nat.add(Nat.mul(1n+c, D), oth), lag, Nat.add(a, xa), Tu.tally(rest, Tu.Of{6n})), +o: Ou.Out_b(O, ro, R, 0n), +w: Ck.Wound(tm, 1n+c, R, p), +c30: T.Le(1n+c, 30n), +a20: T.Le(a, 20n), +or: Or.Ord(Nil{}, rest, Lo.nap(O), Lo.nap(M), Lo.nap(C)), +hl: T.Le(lag, Nat.add(D, lo)), +x20: T.Le(xa, 20n), +o30: T.Le(oth, Nat.mul(30n, D)), +cold: Pr.Cold(Pr.power(late, t), lag, top)) -> Turn(tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, c, R):
  choose(Pr.power(late, t), Nat.is_le(3n, a), tm, late, na, nb, t, rs, ro, N, D, q, V, Kc, E, top, lo, okO, iO, jO, ee, hq, hV, htop, tl, a, p, tn, xa, xp, xt, M, C, O, z, done, rest, lag, oth, c, R, i, o, w, c30, a20, or, hl, x20, o30, {==}, {==}, cold)
