import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PulvManyBelt.bend as Mb
import ./PulvManyBooks.bend as Bo
import ./PulvManyCook.bend as Co
import ./PulvManyFour.bend as F
import ./PulvManyMill.bend as Mi
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvManySand.bend as Sa
import ./PulvManySums.bend as S
import ./PulvManyTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The feed of the 4x2 of PulvManyFour, before the turns of a tick: it puts
# scrap onto the belt in as long as there is some and the belt takes it.
# Written by explore/pulver/many/proof/pre.py from ManyFeed.src.

# ---- One scrap ----

def full_of(+m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bs: F.Band, +bn: F.Band, +nb: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>) -> G.Work:
  F.work(m0, m1, m2, m3, ks, kn, fs, fg, fi, F.Band{x, low, nap}, bs, bn, nb, Nil{}, todo, 0n)


def given(c: Bool, w: G.Work) -> Maybe<&2, G.Work>:
  match c:
    case True{}:
      Some{w}
    case False{}:
      None{}

def went(+b: Li.Pos, +low: U32, +i: Nat, +c: Bool, +e: {Li.takes(b, low) == c : Bool}) -> {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(i, b), i, 0, low) == Li.taken_or(c, G.Belt{Li.load(i, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}:
  %e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(i, b), i, 0, low) == Li.taken_or(_, G.Belt{Li.load(i, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}
  Li.enter(b, i, low)

def gives(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bs: F.Band, +bn: F.Band, +nb: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +e: {Li.takes(x, low) == c : Bool}) -> {G.give(F.parts(t, sp, s2, c0, c1, c2, c3), tk, Some{8n}, Game.South{}, B.supply(11n), 1n, full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, x, low, nap, todo)) == given(c, full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, Li.push(x), low, 0n, M.wake(Nat.is_eq(nap, 60n), 8n, todo))) : Maybe<&2, G.Work>}:
  match c:
    case True{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, x), 1n, 0, low), Some{G.Belt{Li.load(1n, Li.push(x)), low, 0n}}, went(x, low, 1n, True{}, e)) : {G.sent(G.taken(_), F.parts(t, sp, s2, c0, c1, c2, c3), tk, Some{8n}, Game.South{}, B.supply(11n), 1n, full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, x, low, nap, todo)) == Some{full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, Li.push(x), low, 0n, M.wake(Nat.is_eq(nap, 60n), 8n, todo))} : Maybe<&2, G.Work>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, x), 1n, 0, low), Some{G.Belt{Li.load(1n, Li.push(x)), low, 0n}}, went(x, low, 1n, True{}, e)) : {Some{G.stored(_, Nat.is_eq(nap, 60n), Some{8n}, full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, x, low, nap, todo))} == Some{full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, Li.push(x), low, 0n, M.wake(Nat.is_eq(nap, 60n), 8n, todo))} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(1n, x), 1n, 0, low), None{}, went(x, low, 1n, False{}, e)) : {G.sent(G.taken(_), F.parts(t, sp, s2, c0, c1, c2, c3), tk, Some{8n}, Game.South{}, B.supply(11n), 1n, full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, x, low, nap, todo)) == None{} : Maybe<&2, G.Work>}
      {==}

# ---- What is known between two scraps ----

# lv: scrap that waits, e: visits until the belt's entry has room, at most.
def Feeding(+ra: +List<Ta.Page>, +k: Nat, +g: Nat, +a: Nat, +w: Nat, +d: Nat, +base: Nat, +got: Nat, +n9: Nat, +n10: Nat, +lv: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +u8: Nat, +e: Nat) -> Data:
  M.Both(Or.Ord(56n, Nil{}, todo, 1n, 1n, 1n, 1n, u8, O.awake(n9), O.awake(n10), nap, n9, n10), M.Both({Nat.add(u8, O.slept(nap)) == 1n : Nat},
    M.Both(Ro.Riding(ra, x, low, nap, e), M.Both(T.Le(e, 15n), Bo.Books(k, g, lv, a, w, d, Li.count(x), e, 4n, 1n, base, got)))))

# An item more: 5 visits more until the entry has room, at most 15.
def later(c: Bool, +e: Nat) -> Nat:
  match c:
    case True{}:
      5n+e
    case False{}:
      15n

def later_top(c: Bool, +e: Nat, +h: {Nat.is_le(5n+e, 15n) == c : Bool}) -> T.Le(later(c, e), 15n):
  match c:
    case True{}:
      h
    case False{}:
      {==}

def over(+e: Nat, +h: {Nat.is_le(5n+e, 15n) == False{} : Bool}) -> T.Le(15n, 5n+e):
  A.lt_le(15n, 5n+e, A.lt_of_le_false(5n+e, 15n, h))

def later_low(c: Bool, +e: Nat, +h: {Nat.is_le(5n+e, 15n) == c : Bool}) -> T.Le(later(c, e), Nat.add(e, 5n)):
  match c:
    case True{}:
      T.lin(T.Claim{T.Plus{T.K{5n}, T.V{0n}}, T.Plus{T.V{0n}, T.K{5n}}}, [], [e], Unit{}, {==})
    case False{}:
      A.le_trans(15n, 5n+e, Nat.add(e, 5n), over(e, h), T.lin(T.Claim{T.Plus{T.K{5n}, T.V{0n}}, T.Plus{T.V{0n}, T.K{5n}}}, [], [e], Unit{}, {==}))

def later_some(c: Bool, +e: Nat, +l: Nat) -> Bo.Wet(later(c, e), l):
  match c:
    case True{}:
      Unit{}
    case False{}:
      Unit{}

def five_on(e: Nat) -> {Nat.add(e, 5n) == 5n+e : Nat}:
  match e:
    case 0n:
      {==}
    case 1n++c:
      Equal.cong(Nat, Nat, q => 1n+q, Nat.add(c, 5n), 5n+c, five_on(c))

def known_later(c: Bool, +ra: +List<Ta.Page>, +sp: U32, +fast: Mb.Road(ra, sp, 15n, 5n), +x: Li.Pos, +low: U32, +e: Nat, +yes: M.Yes(Li.takes(x, low)), +k: Ta.K(ra, x, low, e)) -> Ta.K(ra, Li.push(x), low, later(c, e)):
  match c:
    case True{}:
      (+fine, +up) = fast
      (%five_on(e) : Ta.K(ra, Li.push(x), low, _); Mb.k_rise(ra, sp, 15n, 5n, fine, up, x, low, e, k, yes))
    case False{}:
      (+fine, +up) = fast
      Ta.k_most(ra, sp, 15n, True{}, fine, Li.push(x), low, Nat.add(e, 5n), Mb.k_rise(ra, sp, 15n, 5n, fine, up, x, low, e, k, yes))

def few(+e: Nat, +v: Nat, +k: Nat, +h: T.Le(v, Nat.add(e, 5n))) -> T.Le(Nat.mul(v, Nat.mul(4n, k)), Nat.add(Nat.mul(e, Nat.mul(4n, k)), Nat.mul(40n, k))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{40n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.Times{5n, T.Times{4n, T.V{2n}}}}}], [Nat.mul(v, Nat.mul(4n, k)), Nat.mul(e, Nat.mul(4n, k)), k, Nat.mul(Nat.add(e, 5n), Nat.mul(4n, k))], (A.mul_le_mul_r(v, Nat.add(e, 5n), Nat.mul(4n, k), h), (A.le_of_eq(Nat.mul(Nat.add(e, 5n), Nat.mul(4n, k)), Nat.add(Nat.mul(e, Nat.mul(4n, k)), Nat.mul(5n, Nat.mul(4n, k))), A.add_mul(e, 5n, Nat.mul(4n, k))), Unit{})), {==})

def loaded(+k: Nat, +g: Nat, +lv: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +e: Nat, +v: Nat, +base: Nat, +got: Nat, +h5: T.Le(v, Nat.add(e, 5n)), h: Bo.Books(k, g, 1n+lv, a, w, d, n, e, 4n, 1n, base, got)) -> Bo.Books(k, g, lv, a, w, d, 1n+n, v, 4n, 1n, base, got):
  (s, dn) = h
  (S.many_load(k, 4n, g, lv, a, w, d, n, e, 4n, 1n, v, few(e, v, k, h5), s), dn)

def spare(+todo: +List<Nat>, +u8: Nat, +u9: Nat, +u10: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Or.Ord(56n, Nil{}, todo, 1n, 1n, 1n, 1n, u8, u9, u10, n8, n9, n10)) -> Or.Spare(todo, 1n, 1n, 1n, 1n, 56n):
  (seats, (past, (+room, fuel))) = h
  T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{4n}}, T.K{56n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{10n}}], [Tu.tally(todo, Tu.Each{}), Or.asleep(n8, n9, n10)], (room, Unit{}), {==})

def push_ok(+ra: +List<Ta.Page>, +k: Nat, +g: Nat, +a: Nat, +w: Nat, +d: Nat, +base: Nat, +got: Nat, +n9: Nat, +n10: Nat, +lv: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +u8: Nat, +e: Nat, +sp: U32, +fast: Mb.Road(ra, sp, 15n, 5n), +yes: M.Yes(Li.takes(x, low)), h: Feeding(ra, k, g, a, w, d, base, got, n9, n10, 1n+lv, x, low, nap, todo, u8, e)) -> Feeding(ra, k, g, a, w, d, base, got, n9, n10, lv, Li.push(x), low, 0n, M.wake(Nat.is_eq(nap, 60n), 8n, todo), Nat.add(u8, O.slept(nap)), later(Nat.is_le(5n+e, 15n), e)):
  (+ord, (+one, (+ride, (e15, books)))) = h
  (Or.ord_wake8(56n, Nil{}, todo, 1n, 1n, 1n, 1n, u8, O.awake(n9), O.awake(n10), nap, n9, n10, spare(todo, u8, O.awake(n9), O.awake(n10), nap, n9, n10, ord), ord),
    ((%Equal.sym(Nat, Nat.add(Nat.add(u8, O.slept(nap)), 0n), Nat.add(u8, O.slept(nap)), A.add_zero(Nat.add(u8, O.slept(nap)))) : {_ == 1n : Nat}; one),
      (Sa.ride_with(ra, Li.push(x), low, 0n, later(Nat.is_le(5n+e, 15n), e), (Ro.no_nap(Li.push(x)), Unit{}), known_later(Nat.is_le(5n+e, 15n), ra, sp, fast, x, low, e, yes, Mi.known(ra, x, low, nap, e, ride))),
        (later_top(Nat.is_le(5n+e, 15n), e, {==}),
          (%Equal.sym(Nat, Li.count(Li.push(x)), 1n+Li.count(x), Mi.push_count(x, low, yes)) : Bo.Books(k, g, lv, a, w, d, _, later(Nat.is_le(5n+e, 15n), e), 4n, 1n, base, got)
            loaded(k, g, lv, a, w, d, Li.count(x), e, later(Nat.is_le(5n+e, 15n), e), base, got, later_low(Nat.is_le(5n+e, 15n), e, {==}), books))))))

# ---- As often as it goes ----

def Fed(+m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bs: F.Band, +bn: F.Band, +nb: Nat, +ra: +List<Ta.Page>, +k: Nat, +g: Nat, +a: Nat, +w: Nat, +d: Nat, +base: Nat, +got: Nat, +n9: Nat, +n10: Nat, +f: G.Fill) -> Type:
  &lv:Nat -> &ct:Nat -> &x:Li.Pos -> &low:U32 -> &nap:Nat -> &todo:+List<Nat> -> &u8:Nat -> &e:Nat -> {f == G.Fill{lv, ct, full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, x, low, nap, todo)} : G.Fill} & M.Both(Feeding(ra, k, g, a, w, d, base, got, n9, n10, lv, x, low, nap, todo, u8, e), Bo.Wet(e, lv))

def shut_wet(e: Nat, +l: Nat, +some: T.Le(1n, e)) -> Bo.Wet(e, l):
  match e:
    case 0n:
      Empty.absurd({l == 0n : Nat}, M.clash(some))
    case 1n+c:
      Unit{}

def shut_k(+ra: +List<Ta.Page>, +sp: U32, +fast: Mb.Road(ra, sp, 15n, 5n), +x: Li.Pos, +low: U32, +e: Nat, +k: Ta.K(ra, x, low, e), +no: {Li.takes(x, low) == False{} : Bool}) -> T.Le(1n, e):
  (fine, up) = fast
  Ta.k_shut(ra, sp, 15n, True{}, fine, x, low, e, k, Mi.no_and(Li.takes(x, low), no))

def shut(+ra: +List<Ta.Page>, +k: Nat, +g: Nat, +a: Nat, +w: Nat, +d: Nat, +base: Nat, +got: Nat, +n9: Nat, +n10: Nat, +lv: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +u8: Nat, +e: Nat, +sp: U32, +fast: Mb.Road(ra, sp, 15n, 5n), +no: {Li.takes(x, low) == False{} : Bool}, h: Feeding(ra, k, g, a, w, d, base, got, n9, n10, lv, x, low, nap, todo, u8, e)) -> T.Le(1n, e):
  (ord, (one, (+ride, more))) = h
  shut_k(ra, sp, fast, x, low, e, Mi.known(ra, x, low, nap, e, ride), no)

def tried(c: Bool, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bs: F.Band, +bn: F.Band, +nb: Nat, +ra: +List<Ta.Page>, +k: Nat, +g: Nat, +a: Nat, +w: Nat, +d: Nat, +base: Nat, +got: Nat, +n9: Nat, +n10: Nat, +lv: Nat, +ct: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +u8: Nat, +e: Nat, +fast: Mb.Road(ra, sp, 15n, 5n), +its: {Li.takes(x, low) == c : Bool}, +h: Feeding(ra, k, g, a, w, d, base, got, n9, n10, 1n+lv, x, low, nap, todo, u8, e)) -> Fed(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, ra, k, g, a, w, d, base, got, n9, n10, G.fed(given(c, full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, Li.push(x), low, 0n, M.wake(Nat.is_eq(nap, 60n), 8n, todo))), 1n+lv, 1n, ct, full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, x, low, nap, todo))):
  match c:
    case True{}:
      %Equal.sym(Nat, Nat.sub(lv, 0n), lv, Sa.sub_none(lv)) : Fed(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, ra, k, g, a, w, d, base, got, n9, n10, G.Fill{_, 1n+ct, full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, Li.push(x), low, 0n, M.wake(Nat.is_eq(nap, 60n), 8n, todo))})
      (lv, (1n+ct, (Li.push(x), (low, (0n, (M.wake(Nat.is_eq(nap, 60n), 8n, todo), (Nat.add(u8, O.slept(nap)), (later(Nat.is_le(5n+e, 15n), e), ({==}, (push_ok(ra, k, g, a, w, d, base, got, n9, n10, lv, x, low, nap, todo, u8, e, sp, fast, its, h), later_some(Nat.is_le(5n+e, 15n), e, lv)))))))))))
    case False{}:
      (1n+lv, (ct, (x, (low, (nap, (todo, (u8, (e, ({==}, (h, shut_wet(e, 1n+lv, shut(ra, k, g, a, w, d, base, got, n9, n10, 1n+lv, x, low, nap, todo, u8, e, sp, fast, its, h))))))))))))

def none_wet(e: Nat) -> Bo.Wet(e, 0n):
  match e:
    case 0n:
      {==}
    case 1n+c:
      Unit{}

def once(lv: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bs: F.Band, +bn: F.Band, +nb: Nat, +ra: +List<Ta.Page>, +k: Nat, +g: Nat, +a: Nat, +w: Nat, +d: Nat, +base: Nat, +got: Nat, +n9: Nat, +n10: Nat, +ct: Nat, +x: Li.Pos, +low: U32, +nap: Nat, +todo: +List<Nat>, +u8: Nat, +e: Nat, +fast: Mb.Road(ra, sp, 15n, 5n), +h: Feeding(ra, k, g, a, w, d, base, got, n9, n10, lv, x, low, nap, todo, u8, e)) -> Fed(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, ra, k, g, a, w, d, base, got, n9, n10, G.fed(G.ripe_give(Nat.is_le(1n, lv), F.parts(t, sp, s2, c0, c1, c2, c3), tk, Some{8n}, Game.South{}, B.supply(11n), 1n, full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, x, low, nap, todo)), lv, 1n, ct, full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, x, low, nap, todo))):
  match lv:
    case 0n:
      (0n, (ct, (x, (low, (nap, (todo, (u8, (e, ({==}, (h, none_wet(e)))))))))))
    case 1n++j:
      %Equal.sym(Bool, Nat.is_le(0n, j), True{}, A.zero_le(j)) : Fed(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, ra, k, g, a, w, d, base, got, n9, n10, G.fed(G.ripe_give(_, F.parts(t, sp, s2, c0, c1, c2, c3), tk, Some{8n}, Game.South{}, B.supply(11n), 1n, full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, x, low, nap, todo)), 1n+j, 1n, ct, full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, x, low, nap, todo)))
      %Equal.sym(Maybe<&2, G.Work>, G.give(F.parts(t, sp, s2, c0, c1, c2, c3), tk, Some{8n}, Game.South{}, B.supply(11n), 1n, full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, x, low, nap, todo)), given(Li.takes(x, low), full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, Li.push(x), low, 0n, M.wake(Nat.is_eq(nap, 60n), 8n, todo))), gives(Li.takes(x, low), t, sp, s2, c0, c1, c2, c3, tk, m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, x, low, nap, todo, {==})) : Fed(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, ra, k, g, a, w, d, base, got, n9, n10, G.fed(_, 1n+j, 1n, ct, full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, x, low, nap, todo)))
      tried(Li.takes(x, low), t, sp, s2, c0, c1, c2, c3, tk, m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, ra, k, g, a, w, d, base, got, n9, n10, j, ct, x, low, nap, todo, u8, e, fast, {==}, h)

def often(n: Nat, +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>, +tk: B.Tick, +m0: F.Mill, +m1: F.Mill, +m2: F.Mill, +m3: F.Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bs: F.Band, +bn: F.Band, +nb: Nat, +ra: +List<Ta.Page>, +k: Nat, +g: Nat, +a: Nat, +w: Nat, +d: Nat, +base: Nat, +got: Nat, +n9: Nat, +n10: Nat, +fast: Mb.Road(ra, sp, 15n, 5n), +f: G.Fill, h: Fed(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, ra, k, g, a, w, d, base, got, n9, n10, f)) -> Fed(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, ra, k, g, a, w, d, base, got, n9, n10, G.fill.go(n, F.parts(t, sp, s2, c0, c1, c2, c3), tk, Some{8n}, Game.South{}, 11n, 1n, 1n, f)):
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
      (+u8, y7) = y6
      (+e, y8) = y7
      (eqn, (feeding, wet)) = y8
      %Equal.sym(G.Fill, f, G.Fill{lv, ct, full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, x, low, nap, todo)}, eqn) : Fed(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, ra, k, g, a, w, d, base, got, n9, n10, G.fill.go(1n+p, F.parts(t, sp, s2, c0, c1, c2, c3), tk, Some{8n}, Game.South{}, 11n, 1n, 1n, _))
      often(p, t, sp, s2, c0, c1, c2, c3, tk, m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, ra, k, g, a, w, d, base, got, n9, n10, fast, G.fed(G.ripe_give(Nat.is_le(1n, lv), F.parts(t, sp, s2, c0, c1, c2, c3), tk, Some{8n}, Game.South{}, B.supply(11n), 1n, full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, x, low, nap, todo)), lv, 1n, ct, full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, x, low, nap, todo)), once(lv, t, sp, s2, c0, c1, c2, c3, tk, m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, ra, k, g, a, w, d, base, got, n9, n10, ct, x, low, nap, todo, u8, e, fast, feeding))

law feeds:
  for +t: M.Timing
  for +sp: U32
  for +s2: U32
  for +c0: +List<Nat>
  for +c1: +List<Nat>
  for +c2: +List<Nat>
  for +c3: +List<Nat>
  for +tk: B.Tick
  for +m0: F.Mill
  for +m1: F.Mill
  for +m2: F.Mill
  for +m3: F.Mill
  for +ks: Pa.Kept
  for +kn: Pa.Kept
  for +fs: B.Sides
  for +fg: B.Sides
  for +fi: B.Sides
  for +bs: F.Band
  for +bn: F.Band
  for +nb: Nat
  for +ra: +List<Ta.Page>
  for +k: Nat
  for +g: Nat
  for +a: Nat
  for +w: Nat
  for +d: Nat
  for +base: Nat
  for +got: Nat
  for +n9: Nat
  for +n10: Nat
  for +lv: Nat
  for +x: Li.Pos
  for +low: U32
  for +nap: Nat
  for +todo: +List<Nat>
  for +u8: Nat
  for +e: Nat
  for +fast: Mb.Road(ra, sp, 15n, 5n)
  for +h: Feeding(ra, k, g, a, w, d, base, got, n9, n10, lv, x, low, nap, todo, u8, e)
  Fed(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, ra, k, g, a, w, d, base, got, n9, n10, G.fill.go(6n, F.parts(t, sp, s2, c0, c1, c2, c3), tk, Some{8n}, Game.South{}, 11n, 1n, 1n, G.Fill{lv, 0n, full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, x, low, nap, todo)}))

def feeds(t, sp, s2, c0, c1, c2, c3, tk, m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, ra, k, g, a, w, d, base, got, n9, n10, lv, x, low, nap, todo, u8, e, fast, h):
  often(5n, t, sp, s2, c0, c1, c2, c3, tk, m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, ra, k, g, a, w, d, base, got, n9, n10, fast, G.fed(G.ripe_give(Nat.is_le(1n, lv), F.parts(t, sp, s2, c0, c1, c2, c3), tk, Some{8n}, Game.South{}, B.supply(11n), 1n, full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, x, low, nap, todo)), lv, 1n, 0n, full_of(m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, x, low, nap, todo)), once(lv, t, sp, s2, c0, c1, c2, c3, tk, m0, m1, m2, m3, ks, kn, fs, fg, fi, bs, bn, nb, ra, k, g, a, w, d, base, got, n9, n10, 0n, x, low, nap, todo, u8, e, fast, h))
