import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PulvManyBelt.bend as Mb
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvPool.bend as Po
import ./PulvTri.bend as F
import ./PulvTriFront.bend as Fr
import ./PulvTriMill.bend as Mi
import ./PulvTriTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The feed of the 7x1 of PulvTri, before the turns of a tick: it puts scrap onto the belt in
# as long as there is some and the belt takes it. Written by explore/pulver/proof/trifeed.py
# and pre.py, after PulvManyFeed of claude/bend2-pulver2.

# ---- One scrap ----

def full_of(+m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bc: F.Band, +bs: F.Band, +nb: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>) -> G.Work:
  F.work(m0, m1, m2, ks, fs, lf, bc, F.Band{x, low, nap}, bs, nb, Nil{}, todo, 0n)


def given(c: Bool, w: G.Work) -> Maybe<&2, G.Work>:
  match c:
    case True{}:
      Some{w}
    case False{}:
      None{}

def went(+b: Li.Pos, +low: U32, +i: Nat, +c: Bool, +e: {Li.takes(b, low) == c : Bool}) -> {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(i, b), i, 0, low) == Li.taken_or(c, G.Belt{Li.load(i, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}:
  %e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(i, b), i, 0, low) == Li.taken_or(_, G.Belt{Li.load(i, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}
  Li.enter(b, i, low)

def gives(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bc: F.Band, +bs: F.Band, +nb: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +e: {Li.takes(x, low) == c : Bool}) -> {G.give(F.parts(t, sp, s2, c0, c1, c2), tk, Some{7n}, Game.South{}, B.supply(9n), 1n, full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, x, low, nap, todo)) == given(c, full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, Li.push(x), low, 0n, M.wake(Nat.is_eq(nap, 60n), 7n, todo))) : Maybe<&2, G.Work>}:
  match c:
    case True{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, x), 1n, 0, low), Some{G.Belt{Li.load(1n, Li.push(x)), low, 0n}}, went(x, low, 1n, True{}, e)) : {G.sent(G.taken(_), F.parts(t, sp, s2, c0, c1, c2), tk, Some{7n}, Game.South{}, B.supply(9n), 1n, full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, x, low, nap, todo)) == Some{full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, Li.push(x), low, 0n, M.wake(Nat.is_eq(nap, 60n), 7n, todo))} : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, x), 1n, 0, low), Some{G.Belt{Li.load(1n, Li.push(x)), low, 0n}}, went(x, low, 1n, True{}, e)) : {Some{G.stored(_, Nat.is_eq(nap, 60n), Some{7n}, full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, x, low, nap, todo))} == Some{full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, Li.push(x), low, 0n, M.wake(Nat.is_eq(nap, 60n), 7n, todo))} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, x), 1n, 0, low), None{}, went(x, low, 1n, False{}, e)) : {G.sent(G.taken(_), F.parts(t, sp, s2, c0, c1, c2), tk, Some{7n}, Game.South{}, B.supply(9n), 1n, full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, x, low, nap, todo)) == None{} : Maybe<&2, G.Work>}
      {==}

# ---- What is known between two scraps ----

# lv: scrap that waits. e: visits until the first scrap is offered, which a new one doesn't change.
def Feeding(+ra: +List<Ta.Page>, +sp: U32, +k: Nat, +g: Nat, +s: Po.Mode, +r: Nat, +d: Nat, +v: Nat, +e: Nat, +n5: Nat, +n8: Nat, +lv: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +u7: Nat) -> Data:
  M.Both(Or.Ord(48n, Nil{}, todo, 1n, 1n, 1n, 1n, O.awake(n5), u7, O.awake(n8), n5, nap, n8), M.Both({Nat.add(u7, O.slept(nap)) == 1n : Nat},
    M.Both(Fr.Known(ra, sp, x, low, nap, e), Po.Pool(k, g, Nat.add(Li.count(x), lv), s, r, d, e, v, 3n, 1n, 1n))))

def one_over(n: Nat, +l: Nat) -> {Nat.add(n, 1n+l) == 1n+Nat.add(n, l) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+c:
      Equal.cong(Nat, Nat, q => 1n+q, Nat.add(c, 1n+l), 1n+Nat.add(c, l), one_over(c, l))

def spare(+todo: +List<Nat>, +u5: Nat, +u7: Nat, +u8: Nat, +n5: Nat, +n7: Nat, +n8: Nat, h: Or.Ord(48n, Nil{}, todo, 1n, 1n, 1n, 1n, u5, u7, u8, n5, n7, n8)) -> Or.Spare(todo, 1n, 1n, 1n, 48n):
  (seats, (past, (+room, fuel))) = h
  T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{3n}}, T.K{48n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{10n}}], [Tu.tally(todo, Tu.Each{}), Or.asleep(n5, n7, n8)], (room, Unit{}), {==})

def push_ok(+ra: +List<Ta.Page>, +sp: U32, +k: Nat, +g: Nat, +s: Po.Mode, +r: Nat, +d: Nat, +v: Nat, +e: Nat, +n5: Nat, +n8: Nat, +lv: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +u7: Nat, +fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +yes: M.Yes(Li.takes(x, low)), h: Feeding(ra, sp, k, g, s, r, d, v, e, n5, n8, 1n+lv, x, low, nap, todo, u7)) -> Feeding(ra, sp, k, g, s, r, d, v, e, n5, n8, lv, Li.push(x), low, 0n, M.wake(Nat.is_eq(nap, 60n), 7n, todo), Nat.add(u7, O.slept(nap))):
  (+ord, (+one, (known, pool))) = h
  (Or.ord_wake7(48n, Nil{}, todo, 1n, 1n, 1n, 1n, O.awake(n5), u7, O.awake(n8), n5, nap, n8, spare(todo, O.awake(n5), u7, O.awake(n8), n5, nap, n8, ord), ord),
    ((%Equal.sym(Nat, Nat.add(Nat.add(u7, O.slept(nap)), 0n), Nat.add(u7, O.slept(nap)), A.add_zero(Nat.add(u7, O.slept(nap)))) : {_ == 1n : Nat}; one),
      (Fr.push_known(ra, sp, x, low, nap, e, fast, ok, yes, known),
        (%Equal.sym(Nat, Li.count(Li.push(x)), 1n+Li.count(x), Mi.push_count(x, low, yes)) : Po.Pool(k, g, Nat.add(_, lv), s, r, d, e, v, 3n, 1n, 1n)
          (%one_over(Li.count(x), lv) : Po.Pool(k, g, _, s, r, d, e, v, 3n, 1n, 1n); pool)))))

# ---- As often as it goes ----

# At the end nothing waits, or the belt has some.
def Wet(n: Nat, +l: Nat) -> Data:
  match n:
    case 0n:
      {l == 0n : Nat}
    case 1n+c:
      Unit

def Fed(+m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bc: F.Band, +bs: F.Band, +nb: Nat, +ra: +List<Ta.Page>, +sp: U32, +k: Nat, +g: Nat, +s: Po.Mode, +r: Nat, +d: Nat, +v: Nat, +e: Nat, +n5: Nat, +n8: Nat, +f: G.Fill) -> Type:
  &lv:Nat -> &ct:Nat -> &x:Li.Pos -> &low:U32 -> &nap:Nat -> &todo:+List<Nat> -> &u7:Nat -> {f == G.Fill{lv, ct, full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, x, low, nap, todo)} : G.Fill} & M.Both(Feeding(ra, sp, k, g, s, r, d, v, e, n5, n8, lv, x, low, nap, todo, u7), Wet(Li.count(x), lv))

def wet_push(+x: Li.Pos, +low: U32, +l: Nat, +yes: M.Yes(Li.takes(x, low))) -> Wet(Li.count(Li.push(x)), l):
  %Equal.sym(Nat, Li.count(Li.push(x)), 1n+Li.count(x), Mi.push_count(x, low, yes)) : Wet(_, l)
  Unit{}

def wet_none(n: Nat) -> Wet(n, 0n):
  match n:
    case 0n:
      {==}
    case 1n+c:
      Unit{}

def idle_is(+low: U32, +e: {low == M.one() : U32}) -> {low == M.one() : U32}:
  e

def refused(x: Li.Pos, +low: U32, +l: Nat, +no: {Li.takes(x, low) == False{} : Bool}, +idle: Fr.Idle(x, low)) -> Wet(Li.count(x), l):
  match x:
    case Li.P0{}:
      Empty.absurd({l == 0n : Nat}, A.true_false((%idle_is(low, idle) : {Li.takes(Li.P0{}, _) == False{} : Bool}; no)))
    case Li.P1{p}:
      Unit{}
    case Li.P2{p, q}:
      Unit{}
    case Li.P3{p, q, r}:
      Unit{}

def idle_of(+ra: +List<Ta.Page>, +sp: U32, +k: Nat, +g: Nat, +s: Po.Mode, +r: Nat, +d: Nat, +v: Nat, +e: Nat, +n5: Nat, +n8: Nat, +lv: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +u7: Nat, h: Feeding(ra, sp, k, g, s, r, d, v, e, n5, n8, lv, x, low, nap, todo, u7)) -> Fr.Idle(x, low):
  (ord, (one, ((ride, (f, idle)), pool))) = h
  idle

def sub_none(c: Nat) -> {Nat.sub(c, 0n) == c : Nat}:
  match c:
    case 0n:
      {==}
    case 1n+k:
      {==}

def tried(c: Bool, +t: M.Timing, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bc: F.Band, +bs: F.Band, +nb: Nat, +ra: +List<Ta.Page>, +sp: U32, +k: Nat, +g: Nat, +s: Po.Mode, +r: Nat, +d: Nat, +v: Nat, +e: Nat, +n5: Nat, +n8: Nat, +lv: Nat, +ct: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +u7: Nat, +fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +its: {Li.takes(x, low) == c : Bool}, +h: Feeding(ra, sp, k, g, s, r, d, v, e, n5, n8, 1n+lv, x, low, nap, todo, u7)) -> Fed(m0, m1, m2, ks, fs, lf, bc, bs, nb, ra, sp, k, g, s, r, d, v, e, n5, n8, G.fed(given(c, full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, Li.push(x), low, 0n, M.wake(Nat.is_eq(nap, 60n), 7n, todo))), 1n+lv, 1n, ct, full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, x, low, nap, todo))):
  match c:
    case True{}:
      %Equal.sym(Nat, Nat.sub(lv, 0n), lv, sub_none(lv)) : Fed(m0, m1, m2, ks, fs, lf, bc, bs, nb, ra, sp, k, g, s, r, d, v, e, n5, n8, G.Fill{_, 1n+ct, full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, Li.push(x), low, 0n, M.wake(Nat.is_eq(nap, 60n), 7n, todo))})
      (lv, (1n+ct, (Li.push(x), (low, (0n, (M.wake(Nat.is_eq(nap, 60n), 7n, todo), (Nat.add(u7, O.slept(nap)), ({==}, (push_ok(ra, sp, k, g, s, r, d, v, e, n5, n8, lv, x, low, nap, todo, u7, fast, ok, its, h), wet_push(x, low, lv, its))))))))))
    case False{}:
      (1n+lv, (ct, (x, (low, (nap, (todo, (u7, ({==}, (h, refused(x, low, 1n+lv, its, idle_of(ra, sp, k, g, s, r, d, v, e, n5, n8, 1n+lv, x, low, nap, todo, u7, h)))))))))))

def once(lv: Nat, +t: M.Timing, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bc: F.Band, +bs: F.Band, +nb: Nat, +ra: +List<Ta.Page>, +sp: U32, +k: Nat, +g: Nat, +s: Po.Mode, +r: Nat, +d: Nat, +v: Nat, +e: Nat, +n5: Nat, +n8: Nat, +ct: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +u7: Nat, +fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +h: Feeding(ra, sp, k, g, s, r, d, v, e, n5, n8, lv, x, low, nap, todo, u7)) -> Fed(m0, m1, m2, ks, fs, lf, bc, bs, nb, ra, sp, k, g, s, r, d, v, e, n5, n8, G.fed(G.ripe_give(Nat.is_le(1n, lv), F.parts(t, sp, s2, c0, c1, c2), tk, Some{7n}, Game.South{}, B.supply(9n), 1n, full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, x, low, nap, todo)), lv, 1n, ct, full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, x, low, nap, todo))):
  match lv:
    case 0n:
      (0n, (ct, (x, (low, (nap, (todo, (u7, ({==}, (h, wet_none(Li.count(x)))))))))))
    case 1n++j:
      %Equal.sym(Bool, Nat.is_le(0n, j), True{}, A.zero_le(j)) : Fed(m0, m1, m2, ks, fs, lf, bc, bs, nb, ra, sp, k, g, s, r, d, v, e, n5, n8, G.fed(G.ripe_give(_, F.parts(t, sp, s2, c0, c1, c2), tk, Some{7n}, Game.South{}, B.supply(9n), 1n, full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, x, low, nap, todo)), 1n+j, 1n, ct, full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, x, low, nap, todo)))
      %Equal.sym(Maybe<&2, G.Work>, G.give(F.parts(t, sp, s2, c0, c1, c2), tk, Some{7n}, Game.South{}, B.supply(9n), 1n, full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, x, low, nap, todo)), given(Li.takes(x, low), full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, Li.push(x), low, 0n, M.wake(Nat.is_eq(nap, 60n), 7n, todo))), gives(Li.takes(x, low), t, sp, s2, c0, c1, c2, tk, m0, m1, m2, ks, fs, lf, bc, bs, nb, x, low, nap, todo, {==})) : Fed(m0, m1, m2, ks, fs, lf, bc, bs, nb, ra, sp, k, g, s, r, d, v, e, n5, n8, G.fed(_, 1n+j, 1n, ct, full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, x, low, nap, todo)))
      tried(Li.takes(x, low), t, s2, c0, c1, c2, tk, m0, m1, m2, ks, fs, lf, bc, bs, nb, ra, sp, k, g, s, r, d, v, e, n5, n8, j, ct, x, low, nap, todo, u7, fast, ok, {==}, h)

def often(n: Nat, +t: M.Timing, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bc: F.Band, +bs: F.Band, +nb: Nat, +ra: +List<Ta.Page>, +sp: U32, +k: Nat, +g: Nat, +s: Po.Mode, +r: Nat, +d: Nat, +v: Nat, +e: Nat, +n5: Nat, +n8: Nat, +fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +f: G.Fill, h: Fed(m0, m1, m2, ks, fs, lf, bc, bs, nb, ra, sp, k, g, s, r, d, v, e, n5, n8, f)) -> Fed(m0, m1, m2, ks, fs, lf, bc, bs, nb, ra, sp, k, g, s, r, d, v, e, n5, n8, G.fill.go(n, F.parts(t, sp, s2, c0, c1, c2), tk, Some{7n}, Game.South{}, 9n, 1n, 1n, f)):
  match n:
    case 0n:
      h
    case 1n++p:
      (+lv, y1) = h
      (+ct, y2) = y1
      (+x, y3) = y2
      (+low, y4) = y3
      (+nap, y5) = y4
      (+todo, y6) = y5
      (+u7, y8) = y6
      (eqn, (feeding, wet)) = y8
      %Equal.sym(G.Fill, f, G.Fill{lv, ct, full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, x, low, nap, todo)}, eqn) : Fed(m0, m1, m2, ks, fs, lf, bc, bs, nb, ra, sp, k, g, s, r, d, v, e, n5, n8, G.fill.go(1n+p, F.parts(t, sp, s2, c0, c1, c2), tk, Some{7n}, Game.South{}, 9n, 1n, 1n, _))
      often(p, t, s2, c0, c1, c2, tk, m0, m1, m2, ks, fs, lf, bc, bs, nb, ra, sp, k, g, s, r, d, v, e, n5, n8, fast, ok, G.fed(G.ripe_give(Nat.is_le(1n, lv), F.parts(t, sp, s2, c0, c1, c2), tk, Some{7n}, Game.South{}, B.supply(9n), 1n, full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, x, low, nap, todo)), lv, 1n, ct, full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, x, low, nap, todo)), once(lv, t, s2, c0, c1, c2, tk, m0, m1, m2, ks, fs, lf, bc, bs, nb, ra, sp, k, g, s, r, d, v, e, n5, n8, ct, x, low, nap, todo, u7, fast, ok, feeding))

def feeds(+t: M.Timing, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +tk: B.Tick, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: F.Lift, +bc: F.Band, +bs: F.Band, +nb: Nat, +ra: +List<Ta.Page>, +sp: U32, +k: Nat, +g: Nat, +s: Po.Mode, +r: Nat, +d: Nat, +v: Nat, +e: Nat, +n5: Nat, +n8: Nat, +lv: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +u7: Nat, +fast: Mb.Road(ra, sp, 15n, 5n), +ok: M.Yes(Fr.book_leads(ra, sp)), +h: Feeding(ra, sp, k, g, s, r, d, v, e, n5, n8, lv, x, low, nap, todo, u7)) -> Fed(m0, m1, m2, ks, fs, lf, bc, bs, nb, ra, sp, k, g, s, r, d, v, e, n5, n8, G.fill.go(6n, F.parts(t, sp, s2, c0, c1, c2), tk, Some{7n}, Game.South{}, 9n, 1n, 1n, G.Fill{lv, 0n, full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, x, low, nap, todo)})):
  often(5n, t, s2, c0, c1, c2, tk, m0, m1, m2, ks, fs, lf, bc, bs, nb, ra, sp, k, g, s, r, d, v, e, n5, n8, fast, ok, G.fed(G.ripe_give(Nat.is_le(1n, lv), F.parts(t, sp, s2, c0, c1, c2), tk, Some{7n}, Game.South{}, B.supply(9n), 1n, full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, x, low, nap, todo)), lv, 1n, 0n, full_of(m0, m1, m2, ks, fs, lf, bc, bs, nb, x, low, nap, todo)), once(lv, t, s2, c0, c1, c2, tk, m0, m1, m2, ks, fs, lf, bc, bs, nb, ra, sp, k, g, s, r, d, v, e, n5, n8, 0n, x, low, nap, todo, u7, fast, ok, h))
