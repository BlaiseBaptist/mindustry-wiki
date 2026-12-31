import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./FloorKind.bend as K
import ./FloorMade.bend as D
import ./FloorRoom.bend as R
import ./FloorTake.bend as Tk
import ./FloorWork.bend as F
import ./FluidRise.bend as Rs
import ./FluidWatch.bend as W
import ./FluidWatched.bend as V
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenPour.bend as Gp
import ./Machine.bend as M
import ./Timing.bend as T

# A print with one machine finishes no more crafts than its clock allows: whole
# for each craft, and at most gain and 32 more a tick (32: what rounding may add).

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# ---- One step ----

def below3(+x: U32, +y: U32, +z: U32, +a: T.Below(x, y), +b: T.Below(y, z)) -> T.Below(x, z):
  T.val_le(x, z, A.le_trans(T.val(x), T.val(y), T.val(z), T.le_val(x, y, a), T.le_val(y, z, b)))

# whole when a craft is finished, that is when the progress falls from p to q.
def worth(+p: U32, +q: U32, +whole: U32) -> Nat:
  Nat.add(D.pay(U32.is_lt(q, p), T.val(whole)), T.val(q))

def not_under(b: Bool, +q: U32, +p: U32, +e: {U32.is_lt(q, p) == b : Bool}, +l: Le(T.val(p), T.val(q))) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, T.apart(T.val(p), T.val(q), T.lt_val(q, p, e), l))

def worth_up(+p: U32, +q: U32, +whole: U32, +l: Le(T.val(p), T.val(q))) -> {worth(p, q, whole) == T.val(q) : Nat}:
  %Equal.sym(Bool, U32.is_lt(q, p), False{}, not_under(U32.is_lt(q, p), q, p, {==}, l)) : {Nat.add(D.pay(_, T.val(whole)), T.val(q)) == T.val(q) : Nat}
  {==}

def pay_le(b: Bool, +n: Nat) -> Le(D.pay(b, n), n):
  match b:
    case True{}:
      A.le_refl(n)
    case False{}:
      A.zero_le(n)

def lower_l(+x: U32, +y: U32) -> T.Below(M.lower(x, y), x):
  T.lower_le(x, y, U32.is_lt(y, x), {==})

def pick_r(b: Bool, +x: U32, +y: U32, +e: {U32.is_lt(y, x) == b : Bool}) -> Le(T.val(M.pick(b, y, x)), T.val(y)):
  match b:
    case True{}:
      A.le_refl(T.val(y))
    case False{}:
      T.nlt_val(y, x, e)

def three(+q: Nat, +x: Nat, +p: Nat, +g: Nat, +o: Nat, +a: Le(q, Nat.add(x, o)), +b: Le(x, Nat.add(p, g))) -> Le(q, Nat.add(p, Nat.add(g, o))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{3n}}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.V{2n}}}], [q, p, g, o, x], (a, (b, Unit{})), {==})

def grows(+q: Nat, +x: Nat, +p: Nat, +g: Nat, +o: Nat, +a: Le(x, Nat.add(q, o)), +b: Le(Nat.add(p, g), x), +c: Le(o, g)) -> Le(p, q):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.V{2n}}, T.Claim{T.V{3n}, T.V{4n}}], [p, q, x, o, g], (a, (b, (c, Unit{}))), {==})

# The last rounded sum: at most 32 off p + gain on either side.
def sum_top(+p: U32, +gain: U32, +po: T.Below(p, M.one()), +gl: T.Under(gain, 536870912)) -> Le(T.val(M.rounded((p + gain : U32))), Nat.add(T.val(p), Nat.add(T.val(gain), 32n))):
  +tp = {T.small(p, M.one(), po, {==}) : M.No(T.tall32(p))}
  +tg = {T.small(gain, 536870912, T.lt_le(gain, 536870912, gl), {==}) : M.No(T.tall32(gain))}
  three(T.val(M.rounded((p + gain : U32))), T.val((p + gain : U32)), T.val(p), T.val(gain), 32n, Rs.round_adds((p + gain : U32), T.push_top(p, gain, po, gl)), T.add_most(p, gain, tp, tg))

def low_32() -> Le(32n, T.val(32)):
  {==}

def more_32(+gain: U32, +g32: T.Below(32, gain)) -> Le(32n, T.val(gain)):
  A.le_trans(32n, T.val(32), T.val(gain), low_32(), T.le_val(32, gain, g32))

def sum_low(+p: U32, +gain: U32, +po: T.Below(p, M.one()), +gl: T.Under(gain, 536870912), +g32: T.Below(32, gain)) -> Le(T.val(p), T.val(M.rounded((p + gain : U32)))):
  +tp = {T.small(p, M.one(), po, {==}) : M.No(T.tall32(p))}
  +tg = {T.small(gain, 536870912, T.lt_le(gain, 536870912, gl), {==}) : M.No(T.tall32(gain))}
  grows(T.val(M.rounded((p + gain : U32))), T.val((p + gain : U32)), T.val(p), T.val(gain), 32n, T.round_loses((p + gain : U32), T.push_top(p, gain, po, gl)), T.add_least(p, gain, tp, tg), more_32(gain, g32))

def fell(+n: Nat, +y: Nat, +d: Nat, +w: Nat, +q: Nat, +t: Nat, +a: Le(n, w), +b: Le(y, d), +c: Le(Nat.add(d, w), q), +e: Le(q, t)) -> Le(Nat.add(n, y), t):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.V{3n}}, T.V{5n}}, T.Claim{T.V{5n}, T.V{2n}}], [n, y, t, w, d, q], (a, (b, (c, (e, Unit{})))), {==})

def step_go(b: Bool, +p: U32, +q: U32, +whole: U32, +t: Nat, +e: {U32.is_lt(q, whole) == b : Bool}, +pw: T.Below(p, whole), +lo: Le(T.val(p), T.val(q)), +hi: Le(T.val(q), t)) -> Le(worth(p, W.stepped(b, q, whole, whole), whole), t):
  match b:
    case True{}:
      +z = {M.lower(q, whole) : U32}
      %Equal.sym(Nat, worth(p, z, whole), T.val(z), worth_up(p, z, whole, T.le_val(p, z, T.pick_le(U32.is_lt(whole, q), p, whole, q, pw, T.val_le(p, q, lo))))) : Le(_, t)
      A.le_trans(T.val(z), T.val(q), t, T.le_val(z, q, lower_l(q, whole)), hi)
    case False{}:
      +d = {(q - whole : U32) : U32}
      +z = {M.lower(d, whole) : U32}
      fell(D.pay(U32.is_lt(z, p), T.val(whole)), T.val(z), T.val(d), T.val(whole), T.val(q), t, pay_le(U32.is_lt(z, p), T.val(whole)), T.le_val(z, d, lower_l(d, whole)), T.sub_val(q, whole, T.nlt_val(q, whole, e)), hi)

# What the clock must be.
def Clock(+gain: U32, +whole: U32) -> Data:
  Yes(Bool.and(U32.is_le(whole, M.one()), Bool.and(U32.is_lt(gain, 536870912), U32.is_le(32, gain))))

def step_adv(+p: U32, +gain: U32, +whole: U32, +ck: Clock(gain, whole), +pw: T.Below(p, whole)) -> Le(worth(p, V.adv(p, gain, whole), whole), Nat.add(T.val(p), Nat.add(T.val(gain), 32n))):
  +c1 = {U32.is_le(whole, M.one()) : Bool}
  +c2 = {U32.is_lt(gain, 536870912) : Bool}
  +c3 = {U32.is_le(32, gain) : Bool}
  +r = {R.and_r(c1, Bool.and(c2, c3), ck) : Yes(Bool.and(c2, c3))}
  +po = {below3(p, whole, M.one(), pw, R.and_l(c1, Bool.and(c2, c3), ck)) : T.Below(p, M.one())}
  step_go(U32.is_lt(M.rounded((p + gain : U32)), whole), p, M.rounded((p + gain : U32)), whole, Nat.add(T.val(p), Nat.add(T.val(gain), 32n)), {==}, pw, sum_low(p, gain, po, R.and_l(c2, c3, r), R.and_r(c2, c3, r)), sum_top(p, gain, po, R.and_l(c2, c3, r)))

def step_same(+p: U32, +gain: U32, +whole: U32) -> Le(worth(p, p, whole), Nat.add(T.val(p), Nat.add(T.val(gain), 32n))):
  %Equal.sym(Nat, worth(p, p, whole), T.val(p), worth_up(p, p, whole, A.le_refl(T.val(p)))) : Le(_, Nat.add(T.val(p), Nat.add(T.val(gain), 32n)))
  A.le_add_r(T.val(p), Nat.add(T.val(gain), 32n))

def stepped_le(b: Bool, +q: U32, +whole: U32) -> T.Below(W.stepped(b, q, whole, whole), whole):
  match b:
    case True{}:
      T.val_le(M.lower(q, whole), whole, pick_r(U32.is_lt(whole, q), q, whole, {==}))
    case False{}:
      T.val_le(M.lower((q - whole : U32), whole), whole, pick_r(U32.is_lt(whole, (q - whole : U32)), (q - whole : U32), whole, {==}))

# ---- No other machine ----

# No place but j holds a machine; k: the place of the first of these cells.
def solo(cs: +List<G.Cell>, +j: Nat, +k: Nat) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{c, r}:
      Bool.and(Bool.or(Nat.is_eq(k, j), K.bare(c)), solo(r, j, 1n+k))

def or_true(b: Bool) -> Yes(Bool.or(b, True{})):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def solo_at(cs: +List<G.Cell>, i: Nat, +j: Nat, +k: Nat, y: Yes(solo(cs, j, k))) -> Yes(Bool.or(Nat.is_eq(Nat.add(i, k), j), K.bare_at(List.get(&2, G.Cell, cs, i)))):
  match cs i:
    case Nil{} i:
      or_true(Nat.is_eq(Nat.add(i, k), j))
    case Con{+c, +r} 0n:
      R.and_l(Bool.or(Nat.is_eq(k, j), K.bare(c)), solo(r, j, 1n+k), y)
    case Con{+c, +r} 1n++p:
      %A.add_succ(p, k) : Yes(Bool.or(Nat.is_eq(_, j), K.bare_at(List.get(&2, G.Cell, r, p))))
      solo_at(r, p, j, 1n+k, R.and_r(Bool.or(Nat.is_eq(k, j), K.bare(c)), solo(r, j, 1n+k), y))

# A tick puts no machine anywhere.
def still_bare(b: Bool, +m: G.Plant, +h: S.Haul, +s: G.State, +k: Nat, y: Yes(Bool.or(b, K.clean(K.state_cells(s), k)))) -> Yes(Bool.or(b, K.clean(K.state_cells(L.after(m, h, s)), k))):
  match b:
    case True{}:
      {==}
    case False{}:
      K.step_clean(m, h, s, k, y)

def bare_here(b: Bool, +cs: +List<G.Cell>, +k: Nat, +c: G.Cell, +r: +List<G.Cell>, e: {F.drop(k, cs) == c <> r : +List<G.Cell>}, y: Yes(Bool.or(b, K.clean(cs, k)))) -> Yes(Bool.or(b, K.bare(c))):
  %F.drop_get(k, cs, c, r, e) : Yes(Bool.or(b, K.bare_at(_)))
  y

def solo_go(xs: +List<G.Cell>, +m: G.Plant, +h: S.Haul, +s: G.State, +j: Nat, +k: Nat, +e: {F.drop(k, K.state_cells(L.after(m, h, s))) == xs : +List<G.Cell>}, +y: Yes(solo(K.state_cells(s), j, 0n))) -> Yes(solo(xs, j, k)):
  match xs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      +cs = {K.state_cells(L.after(m, h, s)) : +List<G.Cell>}
      R.and_i(Bool.or(Nat.is_eq(k, j), K.bare(c)), solo(r, j, 1n+k), bare_here(Nat.is_eq(k, j), cs, k, c, r, e, still_bare(Nat.is_eq(k, j), m, h, s, k, (%A.add_zero(k) : Yes(Bool.or(Nat.is_eq(_, j), K.clean(K.state_cells(s), k))); solo_at(K.state_cells(s), k, j, 0n, y)))),
        solo_go(r, m, h, s, j, 1n+k, F.drop_next(k, cs, c, r, e), y))

def solo_step(+m: G.Plant, +h: S.Haul, +s: G.State, +j: Nat, +y: Yes(solo(K.state_cells(s), j, 0n))) -> Yes(solo(K.state_cells(L.after(m, h, s)), j, 0n)):
  solo_go(K.state_cells(L.after(m, h, s)), m, h, s, j, 0n, {==}, y)

# ---- The turns of one machine ----

def turn_at(c: Maybe<&2, G.Cell>) -> +List<L.Turn>:
  match c:
    case Some{G.Craft{k, held, p, turn}}:
      [L.Turn{k, p}]
    case o:
      Nil{}

def bare_turns2(c: G.Cell, +r: +List<G.Cell>, +ts: +List<L.Turn>, b: Yes(K.bare(c)), e: {L.turns(r) == ts : +List<L.Turn>}) -> {L.turns(c <> r) == ts : +List<L.Turn>}:
  match c:
    case G.Belt{+load, +low, +nap}:
      e
    case G.Craft{+m, +held, +p, +turn}:
      Empty.absurd({L.turns(G.Craft{m, held, p, turn} <> r) == ts : +List<L.Turn>}, A.true_false(Equal.sym(Bool, False{}, True{}, b)))
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      e
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      e
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      e
    case G.Flips{+e1, +n1, +w1, +s1}:
      e
    case G.Lift{+tm, +ls, +pp}:
      e
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      e
    case G.Still{}:
      e

def bare_turns(+c: G.Cell, +r: +List<G.Cell>, b: Yes(K.bare(c)), e: {L.turns(r) == Nil{} : +List<L.Turn>}) -> {L.turns(c <> r) == Nil{} : +List<L.Turn>}:
  bare_turns2(c, r, Nil{}, b, e)

def own_turn(c: G.Cell, +r: +List<G.Cell>, e: {L.turns(r) == Nil{} : +List<L.Turn>}) -> {L.turns(c <> r) == turn_at(Some{c}) : +List<L.Turn>}:
  match c:
    case G.Belt{+load, +low, +nap}:
      e
    case G.Craft{+m, +held, +p, +turn}:
      Equal.cong(+List<L.Turn>, +List<L.Turn>, z => L.Turn{m, p} <> z, L.turns(r), Nil{}, e)
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      e
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      e
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      e
    case G.Flips{+e1, +n1, +w1, +s1}:
      e
    case G.Lift{+tm, +ls, +pp}:
      e
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      e
    case G.Still{}:
      e

def bare_past(b: Bool, +k: Nat, +j: Nat, -x: Bool, +e: {Nat.is_eq(k, j) == b : Bool}, +l: Yes(Nat.is_lt(j, k)), y: Yes(Bool.or(b, x))) -> Yes(x):
  match b:
    case False{}:
      y
    case True{}:
      Empty.absurd(Yes(x), A.lt_not_le(j, k, l, A.le_of_eq(k, j, A.eq_of_is_eq(k, j, e))))

def bare_before(b: Bool, +k: Nat, +j: Nat, +p: Nat, -x: Bool, +e: {Nat.is_eq(k, j) == b : Bool}, +l: {1n+Nat.add(p, k) == j : Nat}, y: Yes(Bool.or(b, x))) -> Yes(x):
  match b:
    case False{}:
      y
    case True{}:
      Empty.absurd(Yes(x), T.apart(j, Nat.add(p, k), A.le_of_eq(1n+Nat.add(p, k), j, l), (%A.eq_of_is_eq(k, j, e) : Le(_, Nat.add(p, k)); A.le_add_l(p, k))))

def no_turns(cs: +List<G.Cell>, +j: Nat, +k: Nat, +l: Yes(Nat.is_lt(j, k)), +y: Yes(solo(cs, j, k))) -> {L.turns(cs) == Nil{} : +List<L.Turn>}:
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      bare_turns(c, r, bare_past(Nat.is_eq(k, j), k, j, K.bare(c), {==}, l, R.and_l(Bool.or(Nat.is_eq(k, j), K.bare(c)), solo(r, j, 1n+k), y)),
        no_turns(r, j, 1n+k, A.lt_of_succ_le(j, 1n+k, A.le_trans(1n+j, k, 1n+k, A.succ_le_of_lt(j, k, l), A.le_succ(k))), R.and_r(Bool.or(Nat.is_eq(k, j), K.bare(c)), solo(r, j, 1n+k), y)))

def one_turn(cs: +List<G.Cell>, d: Nat, +j: Nat, +k: Nat, +e: {Nat.add(d, k) == j : Nat}, +y: Yes(solo(cs, j, k))) -> {L.turns(cs) == turn_at(List.get(&2, G.Cell, cs, d)) : +List<L.Turn>}:
  match cs d:
    case Nil{} d:
      {==}
    case Con{+c, +r} 0n:
      own_turn(c, r, no_turns(r, j, 1n+k, (%e : Yes(Nat.is_lt(_, 1n+k)); A.lt_succ(k)), R.and_r(Bool.or(Nat.is_eq(k, j), K.bare(c)), solo(r, j, 1n+k), y)))
    case Con{+c, +r} 1n++p:
      bare_turns2(c, r, turn_at(List.get(&2, G.Cell, r, p)), bare_before(Nat.is_eq(k, j), k, j, p, K.bare(c), {==}, e, R.and_l(Bool.or(Nat.is_eq(k, j), K.bare(c)), solo(r, j, 1n+k), y)),
        one_turn(r, p, j, 1n+k, Equal.trans(Nat, Nat.add(p, 1n+k), 1n+Nat.add(p, k), j, A.add_succ(p, k), e), R.and_r(Bool.or(Nat.is_eq(k, j), K.bare(c)), solo(r, j, 1n+k), y)))

# ---- What one tick finishes ----

# The progress at the place, a if there is no machine.
def prog(c: Maybe<&2, G.Cell>, +a: U32) -> U32:
  match c:
    case Some{G.Craft{k, held, p, turn}}:
      p
    case o:
      a

def paid_and(x: Bool, y: Bool, +n: Nat) -> Le(Nat.mul(M.ones(Bool.and(x, y)), n), D.pay(y, n)):
  match x y:
    case True{} True{}:
      A.le_of_eq(Nat.mul(1n, n), n, A.one_mul(n))
    case True{} False{}:
      {==}
    case False{} y:
      A.zero_le(D.pay(y, n))

def worth_pick(b: Bool, +q: U32, +a: U32, +gain: U32, +whole: U32, +ck: Clock(gain, whole), +aw: T.Below(a, whole), +e: {U32.is_eq(q, a) == b : Bool}, +y: Yes(Bool.or(b, U32.is_eq(q, V.adv(a, gain, whole))))) -> Le(worth(a, q, whole), Nat.add(T.val(a), Nat.add(T.val(gain), 32n))):
  match b:
    case True{}:
      %Equal.sym(U32, q, a, M.u32_sound(q, a, e)) : Le(worth(a, _, whole), Nat.add(T.val(a), Nat.add(T.val(gain), 32n)))
      step_same(a, gain, whole)
    case False{}:
      %Equal.sym(U32, q, V.adv(a, gain, whole), M.u32_sound(q, V.adv(a, gain, whole), y)) : Le(worth(a, _, whole), Nat.add(T.val(a), Nat.add(T.val(gain), 32n)))
      step_adv(a, gain, whole, ck, aw)

def one_worth(+q: U32, +a: U32, +gain: U32, +whole: U32, +ck: Clock(gain, whole), +aw: T.Below(a, whole), +y: Yes(Bool.or(U32.is_eq(q, a), U32.is_eq(q, V.adv(a, gain, whole))))) -> Le(worth(a, q, whole), Nat.add(T.val(a), Nat.add(T.val(gain), 32n))):
  worth_pick(U32.is_eq(q, a), q, a, gain, whole, ck, aw, {==}, y)

def none_done(ts: +List<L.Turn>, +name: Nat) -> {Gp.finished(ts, Nil{}, name) == 0n : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{L.Turn{k, p}, r}:
      {==}

def ends_low(+a: U32, +gain: U32, +n: Nat, e: {n == 0n : Nat}, +vw: Nat) -> Le(Nat.add(Nat.mul(n, vw), T.val(a)), Nat.add(T.val(a), Nat.add(T.val(gain), 32n))):
  %Equal.sym(Nat, n, 0n, e) : Le(Nat.add(Nat.mul(_, vw), T.val(a)), Nat.add(T.val(a), Nat.add(T.val(gain), 32n)))
  A.le_add_r(T.val(a), Nat.add(T.val(gain), 32n))

def craft_made(+m: G.Maker, +p: U32, +q: U32, +a: U32, +gain: U32, +whole: U32, +name: Nat, +x: Yes(Bool.or(U32.is_eq(p, a), U32.is_eq(p, a))), +o: Le(worth(a, q, whole), Nat.add(T.val(a), Nat.add(T.val(gain), 32n)))) -> Le(Nat.add(Nat.mul(Nat.add(M.ones(Bool.and(Nat.is_eq(G.name_of(m), name), U32.is_lt(q, p))), 0n), T.val(whole)), T.val(q)), Nat.add(T.val(a), Nat.add(T.val(gain), 32n))):
  %Equal.sym(U32, p, a, M.u32_sound(p, a, V.two_same(U32.is_eq(p, a), x))) : Le(Nat.add(Nat.mul(Nat.add(M.ones(Bool.and(Nat.is_eq(G.name_of(m), name), U32.is_lt(q, _))), 0n), T.val(whole)), T.val(q)), Nat.add(T.val(a), Nat.add(T.val(gain), 32n)))
  +b = {M.ones(Bool.and(Nat.is_eq(G.name_of(m), name), U32.is_lt(q, a))) : Nat}
  %Equal.sym(Nat, Nat.add(b, 0n), b, A.add_zero(b)) : Le(Nat.add(Nat.mul(_, T.val(whole)), T.val(q)), Nat.add(T.val(a), Nat.add(T.val(gain), 32n)))
  A.le_trans(Nat.add(Nat.mul(b, T.val(whole)), T.val(q)), worth(a, q, whole), Nat.add(T.val(a), Nat.add(T.val(gain), 32n)), A.add_le_add(Nat.mul(b, T.val(whole)), D.pay(U32.is_lt(q, a), T.val(whole)), T.val(q), T.val(q), paid_and(Nat.is_eq(G.name_of(m), name), U32.is_lt(q, a), T.val(whole)), A.le_refl(T.val(q))), o)

def both_made(c: Maybe<&2, G.Cell>, +m2: G.Maker, +held2: +List<Nat>, +q: U32, +turn2: Nat, +j: Nat, +a: U32, +gain: U32, +whole: U32, +name: Nat, +x: Yes(W.bare_at(c, W.Eye{j, a, a, 1n, 1n, gain, whole})), +o: Le(worth(a, q, whole), Nat.add(T.val(a), Nat.add(T.val(gain), 32n)))) -> Le(Nat.add(Nat.mul(Gp.finished(turn_at(c), [L.Turn{m2, q}], name), T.val(whole)), T.val(q)), Nat.add(T.val(a), Nat.add(T.val(gain), 32n))):
  match c:
    case None{}:
      A.le_trans(T.val(q), worth(a, q, whole), Nat.add(T.val(a), Nat.add(T.val(gain), 32n)), A.le_add_l(D.pay(U32.is_lt(q, a), T.val(whole)), T.val(q)), o)
    case Some{G.Belt{+load, +low, +nap}}:
      A.le_trans(T.val(q), worth(a, q, whole), Nat.add(T.val(a), Nat.add(T.val(gain), 32n)), A.le_add_l(D.pay(U32.is_lt(q, a), T.val(whole)), T.val(q)), o)
    case Some{G.Craft{+m, +held, +p, +turn}}:
      craft_made(m, p, q, a, gain, whole, name, R.and_r(U32.is_eq(G.whole_of(m), whole), Bool.or(U32.is_eq(p, a), U32.is_eq(p, a)), x), o)
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      A.le_trans(T.val(q), worth(a, q, whole), Nat.add(T.val(a), Nat.add(T.val(gain), 32n)), A.le_add_l(D.pay(U32.is_lt(q, a), T.val(whole)), T.val(q)), o)
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      A.le_trans(T.val(q), worth(a, q, whole), Nat.add(T.val(a), Nat.add(T.val(gain), 32n)), A.le_add_l(D.pay(U32.is_lt(q, a), T.val(whole)), T.val(q)), o)
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      A.le_trans(T.val(q), worth(a, q, whole), Nat.add(T.val(a), Nat.add(T.val(gain), 32n)), A.le_add_l(D.pay(U32.is_lt(q, a), T.val(whole)), T.val(q)), o)
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      A.le_trans(T.val(q), worth(a, q, whole), Nat.add(T.val(a), Nat.add(T.val(gain), 32n)), A.le_add_l(D.pay(U32.is_lt(q, a), T.val(whole)), T.val(q)), o)
    case Some{G.Lift{+tm, +ls, +pp}}:
      A.le_trans(T.val(q), worth(a, q, whole), Nat.add(T.val(a), Nat.add(T.val(gain), 32n)), A.le_add_l(D.pay(U32.is_lt(q, a), T.val(whole)), T.val(q)), o)
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      A.le_trans(T.val(q), worth(a, q, whole), Nat.add(T.val(a), Nat.add(T.val(gain), 32n)), A.le_add_l(D.pay(U32.is_lt(q, a), T.val(whole)), T.val(q)), o)
    case Some{G.Still{}}:
      A.le_trans(T.val(q), worth(a, q, whole), Nat.add(T.val(a), Nat.add(T.val(gain), 32n)), A.le_add_l(D.pay(U32.is_lt(q, a), T.val(whole)), T.val(q)), o)

def pair_made(+c: Maybe<&2, G.Cell>, d: Maybe<&2, G.Cell>, +j: Nat, +a: U32, +gain: U32, +whole: U32, +name: Nat, +ck: Clock(gain, whole), +aw: T.Below(a, whole), +x: Yes(W.bare_at(c, W.Eye{j, a, a, 1n, 1n, gain, whole})), +y: Yes(W.bare_at(d, W.Eye{j, a, V.adv(a, gain, whole), 1n, 1n, gain, whole}))) -> Le(Nat.add(Nat.mul(Gp.finished(turn_at(c), turn_at(d), name), T.val(whole)), T.val(prog(d, a))), Nat.add(T.val(a), Nat.add(T.val(gain), 32n))):
  match d:
    case None{}:
      ends_low(a, gain, Gp.finished(turn_at(c), Nil{}, name), none_done(turn_at(c), name), T.val(whole))
    case Some{G.Belt{+load, +low, +nap}}:
      ends_low(a, gain, Gp.finished(turn_at(c), Nil{}, name), none_done(turn_at(c), name), T.val(whole))
    case Some{G.Craft{+m, +held, +p, +turn}}:
      both_made(c, m, held, p, turn, j, a, gain, whole, name, x, one_worth(p, a, gain, whole, ck, aw, R.and_r(U32.is_eq(G.whole_of(m), whole), Bool.or(U32.is_eq(p, a), U32.is_eq(p, V.adv(a, gain, whole))), y)))
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      ends_low(a, gain, Gp.finished(turn_at(c), Nil{}, name), none_done(turn_at(c), name), T.val(whole))
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      ends_low(a, gain, Gp.finished(turn_at(c), Nil{}, name), none_done(turn_at(c), name), T.val(whole))
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      ends_low(a, gain, Gp.finished(turn_at(c), Nil{}, name), none_done(turn_at(c), name), T.val(whole))
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      ends_low(a, gain, Gp.finished(turn_at(c), Nil{}, name), none_done(turn_at(c), name), T.val(whole))
    case Some{G.Lift{+tm, +ls, +pp}}:
      ends_low(a, gain, Gp.finished(turn_at(c), Nil{}, name), none_done(turn_at(c), name), T.val(whole))
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      ends_low(a, gain, Gp.finished(turn_at(c), Nil{}, name), none_done(turn_at(c), name), T.val(whole))
    case Some{G.Still{}}:
      ends_low(a, gain, Gp.finished(turn_at(c), Nil{}, name), none_done(turn_at(c), name), T.val(whole))


# ---- All ticks ----

def le_deliver(f: Bool, +n: Nat) -> Le(M.deliver(f, n), n):
  match f:
    case True{}:
      A.zero_le(n)
    case False{}:
      A.le_refl(n)

def done_le(a: G.State, b: G.State, +name: Nat) -> Le(Gp.done(a, b, name), Gp.finished(L.turns(K.state_cells(a)), L.turns(K.state_cells(b)), name)):
  match a b:
    case G.State{+xs, o1, l1, c1, w1, f1} G.State{+ys, o2, l2, c2, w2, f2}:
      le_deliver(f2, Gp.finished(L.turns(xs), L.turns(ys), name))

def gauge_in(m: G.Plant) -> Nat:
  match m:
    case G.Plant{parts, feeds, gauge}:
      gauge

def crafts_le(m: G.Plant, h: S.Haul, +s: G.State) -> Le(Gp.crafts(L.fed(m, h, s)), Gp.finished(L.turns(K.state_cells(s)), L.turns(K.state_cells(L.after(m, h, s))), gauge_in(m))):
  match m h:
    case G.Plant{+parts, +feeds, +gauge} S.Haul{+bs}:
      done_le(s, L.live_state(G.step(G.Live{G.Plant{parts, L.loaded(feeds, bs), gauge}, s})), gauge)

def held_bare(s: G.State, +k: W.Eye, y: Yes(V.held(s, k))) -> Yes(W.clean(K.state_cells(s), k)):
  match s:
    case G.State{+cells, order, levels, clock, warm, fault}:
      R.and_l(W.clean(cells, k), Nat.is_le(W.times(W.at(k), order), 1n), y)

def same_or(+p: U32) -> Yes(Bool.or(U32.is_eq(p, p), U32.is_eq(p, p))):
  %Equal.sym(Bool, U32.is_eq(p, p), True{}, M.u32_same(p)) : Yes(Bool.or(_, _))
  {==}

def eq_in(b: Bool, +q: U32, +a: U32, +gain: U32, +whole: U32, +aw: T.Below(a, whole), +e: {U32.is_eq(q, a) == b : Bool}, +y: Yes(Bool.or(b, U32.is_eq(q, V.adv(a, gain, whole))))) -> T.Below(q, whole):
  match b:
    case True{}:
      %Equal.sym(U32, q, a, M.u32_sound(q, a, e)) : T.Below(_, whole)
      aw
    case False{}:
      %Equal.sym(U32, q, V.adv(a, gain, whole), M.u32_sound(q, V.adv(a, gain, whole), y)) : T.Below(_, whole)
      stepped_le(U32.is_lt(M.rounded((a + gain : U32)), whole), M.rounded((a + gain : U32)), whole)

# From here on the place holds exactly what it holds now.
def now_bare(c: Maybe<&2, G.Cell>, +j: Nat, +a: U32, +b: U32, +gain: U32, +whole: U32, y: Yes(W.bare_at(c, W.Eye{j, a, b, 1n, 1n, gain, whole}))) -> Yes(W.bare_at(c, W.Eye{j, prog(c, a), prog(c, a), 1n, 1n, gain, whole})):
  match c:
    case None{}:
      {==}
    case Some{G.Belt{+load, +low, +nap}}:
      {==}
    case Some{G.Craft{+m, +held, +p, +turn}}:
      R.and_i(U32.is_eq(G.whole_of(m), whole), Bool.or(U32.is_eq(p, p), U32.is_eq(p, p)), R.and_l(U32.is_eq(G.whole_of(m), whole), Bool.or(U32.is_eq(p, a), U32.is_eq(p, b)), y), same_or(p))
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      {==}
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      {==}
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      {==}
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      {==}
    case Some{G.Lift{+tm, +ls, +pp}}:
      {==}
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      {==}
    case Some{G.Still{}}:
      {==}

def now_held(s: G.State, +j: Nat, +a: U32, +gain: U32, +whole: U32, +y: Yes(V.held(s, W.Eye{j, a, V.adv(a, gain, whole), 1n, 1n, gain, whole}))) -> Yes(V.held(s, W.Eye{j, prog(List.get(&2, G.Cell, K.state_cells(s), j), a), prog(List.get(&2, G.Cell, K.state_cells(s), j), a), 1n, 1n, gain, whole})):
  match s:
    case G.State{+cells, +order, levels, clock, warm, fault}:
      +q = {prog(List.get(&2, G.Cell, cells, j), a) : U32}
      R.and_i(W.clean(cells, W.Eye{j, q, q, 1n, 1n, gain, whole}), Nat.is_le(W.times(j, order), 1n), now_bare(List.get(&2, G.Cell, cells, j), j, a, V.adv(a, gain, whole), gain, whole, R.and_l(W.clean(cells, W.Eye{j, a, V.adv(a, gain, whole), 1n, 1n, gain, whole}), Nat.is_le(W.times(j, order), 1n), y)),
        R.and_r(W.clean(cells, W.Eye{j, a, V.adv(a, gain, whole), 1n, 1n, gain, whole}), Nat.is_le(W.times(j, order), 1n), y))

def prog_in(c: Maybe<&2, G.Cell>, +j: Nat, +a: U32, +gain: U32, +whole: U32, +aw: T.Below(a, whole), y: Yes(W.bare_at(c, W.Eye{j, a, V.adv(a, gain, whole), 1n, 1n, gain, whole}))) -> T.Below(prog(c, a), whole):
  match c:
    case None{}:
      aw
    case Some{G.Belt{+load, +low, +nap}}:
      aw
    case Some{G.Craft{+m, +held, +p, +turn}}:
      eq_in(U32.is_eq(p, a), p, a, gain, whole, aw, {==}, R.and_r(U32.is_eq(G.whole_of(m), whole), Bool.or(U32.is_eq(p, a), U32.is_eq(p, V.adv(a, gain, whole))), y))
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      aw
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      aw
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      aw
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      aw
    case Some{G.Lift{+tm, +ls, +pp}}:
      aw
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      aw
    case Some{G.Still{}}:
      aw

def tick_made(+m: G.Plant, +h: S.Haul, +s: G.State, +j: Nat, +a: U32, +gain: U32, +whole: U32, +ck: Clock(gain, whole), +nt: Yes(W.calm(V.plant_parts(m), W.Eye{j, a, a, 1n, 1n, gain, whole})), +y: Yes(V.held(s, W.Eye{j, a, a, 1n, 1n, gain, whole})), +so: Yes(solo(K.state_cells(s), j, 0n)), +aw: T.Below(a, whole)) ->
    Le(Nat.add(Nat.mul(Gp.crafts(L.fed(m, h, s)), T.val(whole)), T.val(prog(List.get(&2, G.Cell, K.state_cells(L.after(m, h, s)), j), a))), Nat.add(T.val(a), Nat.add(T.val(gain), 32n))):
  +xs = {K.state_cells(s) : +List<G.Cell>}
  +ys = {K.state_cells(L.after(m, h, s)) : +List<G.Cell>}
  +c = {List.get(&2, G.Cell, xs, j) : Maybe<&2, G.Cell>}
  +d = {List.get(&2, G.Cell, ys, j) : Maybe<&2, G.Cell>}
  +g = {gauge_in(m) : Nat}
  +n = {Gp.finished(L.turns(xs), L.turns(ys), g) : Nat}
  +v = {T.val(whole) : Nat}
  +p = {pair_made(c, d, j, a, gain, whole, g, ck, aw, held_bare(s, W.Eye{j, a, a, 1n, 1n, gain, whole}, y), held_bare(L.after(m, h, s), W.Eye{j, a, V.adv(a, gain, whole), 1n, 1n, gain, whole}, V.one_step(m, h, s, j, a, gain, whole, nt, y))) : Le(Nat.add(Nat.mul(Gp.finished(turn_at(c), turn_at(d), g), v), T.val(prog(d, a))), Nat.add(T.val(a), Nat.add(T.val(gain), 32n)))}
  A.le_trans(Nat.add(Nat.mul(Gp.crafts(L.fed(m, h, s)), v), T.val(prog(List.get(&2, G.Cell, K.state_cells(L.after(m, h, s)), j), a))), Nat.add(Nat.mul(n, v), T.val(prog(List.get(&2, G.Cell, K.state_cells(L.after(m, h, s)), j), a))), Nat.add(T.val(a), Nat.add(T.val(gain), 32n)),
    A.add_le_add(Nat.mul(Gp.crafts(L.fed(m, h, s)), v), Nat.mul(n, v), T.val(prog(List.get(&2, G.Cell, K.state_cells(L.after(m, h, s)), j), a)), T.val(prog(List.get(&2, G.Cell, K.state_cells(L.after(m, h, s)), j), a)), A.mul_le_mul_r(Gp.crafts(L.fed(m, h, s)), n, v, crafts_le(m, h, s)), A.le_refl(T.val(prog(List.get(&2, G.Cell, K.state_cells(L.after(m, h, s)), j), a)))),
    (%Equal.sym(+List<L.Turn>, L.turns(xs), turn_at(c), one_turn(xs, j, j, 0n, A.add_zero(j), so)) : Le(Nat.add(Nat.mul(Gp.finished(_, L.turns(ys), g), v), T.val(prog(d, a))), Nat.add(T.val(a), Nat.add(T.val(gain), 32n)))
      (%Equal.sym(+List<L.Turn>, L.turns(ys), turn_at(d), one_turn(ys, j, j, 0n, A.add_zero(j), solo_step(m, h, s, j, so))) : Le(Nat.add(Nat.mul(Gp.finished(turn_at(c), _, g), v), T.val(prog(d, a))), Nat.add(T.val(a), Nat.add(T.val(gain), 32n)))
        p)))

def sum_lin(+xv: Nat, +rv: Nat, +a: Nat, +q: Nat, +g: Nat, +tg: Nat, +e: Le(Nat.add(xv, q), Nat.add(a, g)), +f: Le(rv, Nat.add(q, tg))) -> Le(Nat.add(xv, rv), Nat.add(a, Nat.add(g, tg))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{5n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{1n}, T.Plus{T.V{5n}, T.V{4n}}}], [xv, rv, a, g, tg, q], (e, (f, Unit{})), {==})

def sum_up(+x: Nat, +r: Nat, +v: Nat, +a: Nat, +q: Nat, +g: Nat, +t: Nat, +e: Le(Nat.add(Nat.mul(x, v), q), Nat.add(a, g)), +f: Le(Nat.mul(r, v), Nat.add(q, Nat.mul(t, g)))) -> Le(Nat.mul(Nat.add(x, r), v), Nat.add(a, Nat.mul(1n+t, g))):
  +xv = {Nat.mul(x, v) : Nat}
  +rv = {Nat.mul(r, v) : Nat}
  +tg = {Nat.mul(t, g) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.add(x, r), v), Nat.add(xv, rv), A.add_mul(x, r, v)) : Le(_, Nat.add(a, Nat.add(g, tg)))
  sum_lin(xv, rv, a, q, g, tg, e, f)

# A PRINT WITH ONE MACHINE, at place j, that is a after its last craft: over any
# arrivals w its crafts, each worth whole, come to no more than a and gain + 32 a
# tick.
def all_made(w: +List<S.Haul>, +m: G.Plant, +s: G.State, +j: Nat, +a: U32, +gain: U32, +whole: U32, +ck: Clock(gain, whole), +nt: Yes(W.calm(V.plant_parts(m), W.Eye{j, a, a, 1n, 1n, gain, whole})), +y: Yes(V.held(s, W.Eye{j, a, a, 1n, 1n, gain, whole})), +so: Yes(solo(K.state_cells(s), j, 0n)), +aw: T.Below(a, whole)) ->
    Le(Nat.mul(L.gained(~(z => Gp.crafts(z)), w, m, s), T.val(whole)), Nat.add(T.val(a), Nat.mul(S.ticks(w), Nat.add(T.val(gain), 32n)))):
  match w:
    case Nil{}:
      A.zero_le(Nat.add(T.val(a), 0n))
    case Con{+h, +rest}:
      +q = {prog(List.get(&2, G.Cell, K.state_cells(L.after(m, h, s)), j), a) : U32}
      +e = {V.one_step(m, h, s, j, a, gain, whole, nt, y) : Yes(V.held(L.after(m, h, s), W.Eye{j, a, V.adv(a, gain, whole), 1n, 1n, gain, whole}))}
      sum_up(Gp.crafts(L.fed(m, h, s)), L.gained(~(z => Gp.crafts(z)), rest, m, L.after(m, h, s)), T.val(whole), T.val(a), T.val(q), Nat.add(T.val(gain), 32n), S.ticks(rest), tick_made(m, h, s, j, a, gain, whole, ck, nt, y, so, aw),
        all_made(rest, m, L.after(m, h, s), j, q, gain, whole, ck, V.calm_same(List.get(&2, G.Part, V.plant_parts(m), j), j, a, a, q, q, gain, whole, 1n, 1n, 1n, 1n, nt), now_held(L.after(m, h, s), j, a, gain, whole, e), solo_step(m, h, s, j, so),
          prog_in(List.get(&2, G.Cell, K.state_cells(L.after(m, h, s)), j), j, a, gain, whole, aw, held_bare(L.after(m, h, s), W.Eye{j, a, V.adv(a, gain, whole), 1n, 1n, gain, whole}, e))))
