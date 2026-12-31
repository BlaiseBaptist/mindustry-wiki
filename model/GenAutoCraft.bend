import Base
import ./Arith.bend as A
import ./GenAutoCert.bend as C
import ./GenAutoClock.bend as Ck
import ./GenAutoMeal.bend as Ml
import ./GenAutoSpot.bend as Sp
import ./GenAutoTally.bend as Ta
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The three things a maker's clock can do in a tick, with the same facts for each: it stands still, it goes on, or a craft
# ends. For any recipe; where a craft may end a tick early or take a tick more, the work w says what counts.

# r: the recipe's rule. held, steps, rest: before the tick, with the clock at p. base: the list after it with nothing made,
# more: what was made. q: the clock after it. d: it worked. steps2, rest2: after it.
def Beaten(+r: Sp.Rule, +ready: Bool, +held: +List<Nat>, +steps: Nat, +rest: Nat, +p: U32, +base: +List<Nat>, +more: Nat, +q: U32, +d: Bool, +steps2: Nat, +rest2: Nat, +w: Nat) -> Data:
  +mk = {Sp.r_mk(r) : G.Maker}
  +t = {G.ticks_of(mk) : Nat}
  +c = {G.count_of(mk) : Nat}
  +k = {C.pace(mk, Sp.r_short(r)) : Nat}
  M.Both(M.Both(Ml.Fare(mk, held, base, rest, rest2, w), {Ta.made(mk, base) == Ta.made(mk, held) : Nat}), M.Both(M.Both(Sp.Timed(Sp.r_t(r), mk, Sp.r_late(r), steps2, q), {q == Sp.moved(d, Sp.r_t(r), mk, p) : U32}), M.Both({Nat.add(steps2, rest2) == t : Nat},
    M.Both(T.Le(Nat.add(Nat.mul(k, more), Nat.mul(c, steps2)), Nat.add(c, Nat.mul(c, steps))), M.Both(Ml.Honest(Sp.r_late(r), Nat.add(Nat.mul(c, steps), Nat.mul(c, w)), Nat.add(Nat.mul(t, more), Nat.mul(c, steps2))),
      M.Both(M.Both(Ml.Works(Sp.r_late(r), M.ones(d), w), T.Le(w, 1n+Sp.r_short(r))), St.OneOf({d == True{} : Bool}, {ready == False{} : Bool})))))))

# What is checked of the recipe.
def Keen(+r: Sp.Rule) -> Data:
  +mk = {Sp.r_mk(r) : G.Maker}
  M.Both(M.Yes(C.clock_for(Sp.r_t(r), mk, Sp.r_short(r), Sp.r_late(r))), M.Both({C.need(mk, G.makes_of(mk)) == 0n : Nat}, M.Both(M.Yes(Nat.is_lt(G.makes_of(mk), M.len(G.needs_of(mk)))), T.Le(1n, G.count_of(mk)))))

# ---- It stands still ----

def honest_le(late: Nat, +a: Nat, +b: Nat, +h: T.Le(a, b)) -> Ml.Honest(late, a, b):
  match late:
    case 0n:
      h
    case 1n+l:
      Unit{}

def no_works(late: Nat) -> Ml.Works(late, 0n, 0n):
  match late:
    case 0n:
      {==}
    case 1n+l:
      {==}

def none_more(+k: Nat, +b: Nat) -> {Nat.add(Nat.mul(k, 0n), b) == b : Nat}:
  %Equal.sym(Nat, Nat.mul(k, 0n), 0n, A.mul_zero(k)) : {Nat.add(_, b) == b : Nat}
  {==}

def stood_honest(+t: Nat, +c: Nat, +steps: Nat) -> T.Le(Nat.add(Nat.mul(c, steps), Nat.mul(c, 0n)), Nat.add(Nat.mul(t, 0n), Nat.mul(c, steps))):
  %Equal.sym(Nat, Nat.add(Nat.mul(t, 0n), Nat.mul(c, steps)), Nat.mul(c, steps), none_more(t, Nat.mul(c, steps))) : T.Le(Nat.add(Nat.mul(c, steps), Nat.mul(c, 0n)), _)
  %Equal.sym(Nat, Nat.mul(c, 0n), 0n, A.mul_zero(c)) : T.Le(Nat.add(Nat.mul(c, steps), _), Nat.mul(c, steps))
  A.le_of_eq(Nat.add(Nat.mul(c, steps), 0n), Nat.mul(c, steps), A.add_zero(Nat.mul(c, steps)))

law stands:
  for +r: Sp.Rule
  for +ready: Bool
  for +held: +List<Nat>
  for +steps: Nat
  for +rest: Nat
  for +p: U32
  for +no: {ready == False{} : Bool}
  for +ti: Sp.Timed(Sp.r_t(r), Sp.r_mk(r), Sp.r_late(r), steps, p)
  for +su: {Nat.add(steps, rest) == G.ticks_of(Sp.r_mk(r)) : Nat}
  Beaten(r, ready, held, steps, rest, p, held, 0n, p, False{}, steps, rest, 0n)

def stands(r, ready, held, steps, rest, p, no, ti, su):
  +mk = {Sp.r_mk(r) : G.Maker}
  +c = {G.count_of(mk) : Nat}
  +k = {C.pace(mk, Sp.r_short(r)) : Nat}
  ((Inl{({==}, Equal.sym(Nat, Nat.add(rest, 0n), rest, A.add_zero(rest)))}, {==}), ((ti, {==}), (su, ((%Equal.sym(Nat, Nat.add(Nat.mul(k, 0n), Nat.mul(c, steps)), Nat.mul(c, steps), none_more(k, Nat.mul(c, steps))) : T.Le(_, Nat.add(c, Nat.mul(c, steps)))
      A.le_add_l(c, Nat.mul(c, steps))), (honest_le(Sp.r_late(r), Nat.add(Nat.mul(c, steps), Nat.mul(c, 0n)), Nat.add(Nat.mul(G.ticks_of(mk), 0n), Nat.mul(c, steps)), stood_honest(G.ticks_of(mk), c, steps)),
        ((no_works(Sp.r_late(r)), A.zero_le(1n+Sp.r_short(r))), Inr{no}))))))

# ---- It goes on ----

def one_works(late: Nat) -> Ml.Works(late, 1n, 1n):
  match late:
    case 0n:
      {==}
    case 1n+l:
      {==}

# There was a step left to do: rest is one more than after it.
def left_num(+steps: Nat, +rest: Nat, +t: Nat, +short: Nat, +late: Nat, +su: {Nat.add(steps, rest) == t : Nat}, +ti: T.Le(2n+steps, Nat.add(late, t)), +one: T.Le(Nat.add(short, late), 1n)) -> T.Le(1n, rest):
  T.lin(T.Claim{T.K{1n}, T.V{1n}}, [T.Claim{T.V{2n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Claim{T.Plus{T.K{2n}, T.V{0n}}, T.Plus{T.V{4n}, T.V{2n}}}, T.Claim{T.Plus{T.V{3n}, T.V{4n}}, T.K{1n}}], [steps, rest, t, short, late],
    (A.le_of_eq(t, Nat.add(steps, rest), Equal.sym(Nat, Nat.add(steps, rest), t, su)), (ti, (one, Unit{}))), {==})

def went_go(+steps: Nat, +rest: Nat, +rest2: Nat, +t: Nat, +e: {Nat.add(1n, rest2) == rest : Nat}, +su: {Nat.add(steps, rest) == t : Nat}) -> {Nat.add(1n+steps, rest2) == t : Nat}:
  Equal.trans(Nat, Nat.add(1n+steps, rest2), Nat.add(steps, 1n+rest2), t, Equal.sym(Nat, Nat.add(steps, 1n+rest2), 1n+Nat.add(steps, rest2), A.add_succ(steps, rest2)), (%Equal.sym(Nat, 1n+rest2, rest, e) : {Nat.add(steps, _) == t : Nat}
    su))

def went_honest(+t: Nat, +c: Nat, +steps: Nat) -> T.Le(Nat.add(Nat.mul(c, steps), Nat.mul(c, 1n)), Nat.add(Nat.mul(t, 0n), Nat.mul(c, 1n+steps))):
  %Equal.sym(Nat, Nat.add(Nat.mul(t, 0n), Nat.mul(c, 1n+steps)), Nat.mul(c, 1n+steps), none_more(t, Nat.mul(c, 1n+steps))) : T.Le(Nat.add(Nat.mul(c, steps), Nat.mul(c, 1n)), _)
  %A.mul_add(c, steps, 1n) : T.Le(_, Nat.mul(c, 1n+steps))
  %A.add_comm(1n, steps) : T.Le(Nat.mul(c, _), Nat.mul(c, 1n+steps))
  A.le_refl(Nat.mul(c, 1n+steps))

law went:
  for +r: Sp.Rule
  for +ready: Bool
  for +held: +List<Nat>
  for +steps: Nat
  for +rest: Nat
  for +p: U32
  for +ok: M.Yes(C.clock_for(Sp.r_t(r), Sp.r_mk(r), Sp.r_short(r), Sp.r_late(r)))
  for +su: {Nat.add(steps, rest) == G.ticks_of(Sp.r_mk(r)) : Nat}
  for +g: Ck.Goes(Sp.r_t(r), Sp.r_mk(r), Sp.r_late(r), steps, p)
  Beaten(r, ready, held, steps, rest, p, held, 0n, M.lower(Ck.next(Sp.r_t(r), Sp.r_mk(r), p), G.whole_of(Sp.r_mk(r))), True{}, 1n+steps, Nat.sub(rest, 1n), 1n)

def went(r, ready, held, steps, rest, p, ok, su, g):
  (+ti, g2) = g
  (+lw, mv) = g2
  +mk = {Sp.r_mk(r) : G.Maker}
  +c = {G.count_of(mk) : Nat}
  +k = {C.pace(mk, Sp.r_short(r)) : Nat}
  +q = {Ck.next(Sp.r_t(r), mk, p) : U32}
  +bt = {ti : Sp.Timed(Sp.r_t(r), mk, Sp.r_late(r), 1n+steps, q)}
  +e = {A.add_sub_of_le(1n, rest, left_num(steps, rest, G.ticks_of(mk), Sp.r_short(r), Sp.r_late(r), su, M.snd(Sp.Between(Sp.gain(Sp.r_t(r), mk), Sp.full(Sp.r_t(r), mk), 1n+steps, q), T.Le(2n+steps, Nat.add(Sp.r_late(r), G.ticks_of(mk))), bt), Ck.one_way(Sp.r_t(r), mk, Sp.r_short(r), Sp.r_late(r), ok))) : {Nat.add(1n, Nat.sub(rest, 1n)) == rest : Nat}}
  ((Inl{({==}, Equal.trans(Nat, rest, Nat.add(1n, Nat.sub(rest, 1n)), Nat.add(Nat.sub(rest, 1n), 1n), Equal.sym(Nat, Nat.add(1n, Nat.sub(rest, 1n)), rest, e), A.add_comm(1n, Nat.sub(rest, 1n))))}, {==}),
    (((%Equal.sym(U32, M.lower(q, G.whole_of(mk)), q, lw) : Sp.Timed(Sp.r_t(r), mk, Sp.r_late(r), 1n+steps, _)
        ti), Equal.trans(U32, M.lower(q, G.whole_of(mk)), q, Sp.moved(True{}, Sp.r_t(r), mk, p), lw, Equal.sym(U32, Sp.moved(True{}, Sp.r_t(r), mk, p), q, mv))),
      (went_go(steps, rest, Nat.sub(rest, 1n), G.ticks_of(mk), e, su), ((%Equal.sym(Nat, Nat.add(Nat.mul(k, 0n), Nat.mul(c, 1n+steps)), Nat.mul(c, 1n+steps), none_more(k, Nat.mul(c, 1n+steps))) : T.Le(_, Nat.add(c, Nat.mul(c, steps)))
          A.le_of_eq(Nat.mul(c, 1n+steps), Nat.add(c, Nat.mul(c, steps)), A.mul_succ(c, steps))), (honest_le(Sp.r_late(r), Nat.add(Nat.mul(c, steps), Nat.mul(c, 1n)), Nat.add(Nat.mul(G.ticks_of(mk), 0n), Nat.mul(c, 1n+steps)), went_honest(G.ticks_of(mk), c, steps)),
            ((one_works(Sp.r_late(r)), A.zero_le(Sp.r_short(r))), Inl{{==}}))))))

# ---- A craft ends ----

# Its work: what was left of the craft, or one where it may take a tick more.
def ends_work(late: Nat, +rest: Nat) -> Nat:
  match late:
    case 0n:
      rest
    case 1n+l:
      1n

# With late the pace is T, so at most one step was left.
def Ending(+late: Nat, +c: Nat, +t: Nat, +short: Nat, +steps: Nat, +rest: Nat) -> Data:
  +w = {ends_work(late, rest) : Nat}
  M.Both(M.Both(Ml.Works(late, 1n, w), T.Le(w, 1n+short)), M.Both(T.Le(rest, w), Ml.Honest(late, Nat.add(Nat.mul(c, steps), Nat.mul(c, w)), Nat.add(Nat.mul(t, c), Nat.mul(c, 0n)))))

def sub_up(a: Nat, b: Nat) -> T.Le(a, Nat.add(b, Nat.sub(a, b))):
  match a b:
    case 0n +b:
      A.zero_le(Nat.add(b, Nat.sub(0n, b)))
    case 1n++k 0n:
      A.le_refl(1n+k)
    case 1n++k 1n++j:
      sub_up(k, j)

def pace_low(+t: Nat, +short: Nat, +k: Nat, +h: T.Le(Nat.sub(t, short), k)) -> T.Le(t, Nat.add(short, k)):
  A.le_trans(t, Nat.add(short, Nat.sub(t, short)), Nat.add(short, k), sub_up(t, short), A.add_le_add(short, short, Nat.sub(t, short), k, A.le_refl(short), h))

def ends_honest(+c: Nat, +t: Nat, +steps: Nat, +rest: Nat, +su: {Nat.add(steps, rest) == t : Nat}) -> T.Le(Nat.add(Nat.mul(c, steps), Nat.mul(c, rest)), Nat.add(Nat.mul(t, c), Nat.mul(c, 0n))):
  %A.mul_add(c, steps, rest) : T.Le(_, Nat.add(Nat.mul(t, c), Nat.mul(c, 0n)))
  %Equal.sym(Nat, Nat.add(steps, rest), t, su) : T.Le(Nat.mul(c, _), Nat.add(Nat.mul(t, c), Nat.mul(c, 0n)))
  %A.mul_comm(c, t) : T.Le(Nat.mul(c, t), Nat.add(_, Nat.mul(c, 0n)))
  A.le_add_r(Nat.mul(c, t), Nat.mul(c, 0n))

def ending(late: Nat, +c: Nat, +t: Nat, +short: Nat, +steps: Nat, +rest: Nat, +su: {Nat.add(steps, rest) == t : Nat}, +one: T.Le(Nat.add(short, late), 1n), +ti: T.Le(1n+steps, Nat.add(late, t)), +pa: T.Le(t, Nat.add(short, 1n+steps))) -> Ending(late, c, t, short, steps, rest):
  match late:
    case 0n:
      ((T.lin(T.Claim{T.K{1n}, T.V{1n}}, [T.Claim{T.V{2n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}], [steps, rest, t], (A.le_of_eq(t, Nat.add(steps, rest), Equal.sym(Nat, Nat.add(steps, rest), t, su)), (ti, Unit{})), {==}),
          T.lin(T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.K{1n}, T.V{0n}}}}], [steps, rest, t, short], (A.le_of_eq(Nat.add(steps, rest), t, su), (pa, Unit{})), {==})),
        (A.le_refl(rest), ends_honest(c, t, steps, rest, su)))
    case 1n++l:
      (({==}, A.zero_le(short)), (T.lin(T.Claim{T.V{1n}, T.K{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.K{1n}, T.V{0n}}}}, T.Claim{T.Plus{T.V{3n}, T.Plus{T.K{1n}, T.V{4n}}}, T.K{1n}}], [steps, rest, t, short, l], (A.le_of_eq(Nat.add(steps, rest), t, su), (pa, (one, Unit{}))), {==}), Unit{}))

def ended_pay(+k: Nat, +c: Nat, +steps: Nat, +h: T.Le(k, 1n+steps)) -> T.Le(Nat.add(Nat.mul(k, c), Nat.mul(c, 0n)), Nat.add(c, Nat.mul(c, steps))):
  %A.mul_succ(c, steps) : T.Le(Nat.add(Nat.mul(k, c), Nat.mul(c, 0n)), _)
  %Equal.sym(Nat, Nat.mul(c, 0n), 0n, A.mul_zero(c)) : T.Le(Nat.add(Nat.mul(k, c), _), Nat.mul(c, 1n+steps))
  %Equal.sym(Nat, Nat.add(Nat.mul(k, c), 0n), Nat.mul(k, c), A.add_zero(Nat.mul(k, c))) : T.Le(_, Nat.mul(c, 1n+steps))
  %A.mul_comm(c, k) : T.Le(_, Nat.mul(c, 1n+steps))
  A.mul_le_mul_l(c, k, 1n+steps, h)

# The goal isn't used.
def goal_paid(+mk: G.Maker, +held: +List<Nat>, +z: {C.need(mk, G.makes_of(mk)) == 0n : Nat}) -> {Ta.made(mk, G.paid(held, G.needs_of(mk))) == Ta.made(mk, held) : Nat}:
  Equal.trans(Nat, G.nth0(G.paid(held, G.needs_of(mk)), G.makes_of(mk)), Nat.sub(G.nth0(held, G.makes_of(mk)), C.need(mk, G.makes_of(mk))), G.nth0(held, G.makes_of(mk)), Ml.paid_nth(held, G.needs_of(mk), G.makes_of(mk)),
    (%Equal.sym(Nat, C.need(mk, G.makes_of(mk)), 0n, z) : {Nat.sub(G.nth0(held, G.makes_of(mk)), _) == G.nth0(held, G.makes_of(mk)) : Nat}
      Ml.off_zero(G.nth0(held, G.makes_of(mk)))))

def ended_go(+r: Sp.Rule, +ready: Bool, +held: +List<Nat>, +steps: Nat, +rest: Nat, +p: U32, +ke: Keen(r), +af: M.Yes(G.affords(held, G.needs_of(Sp.r_mk(r)))), +su: {Nat.add(steps, rest) == G.ticks_of(Sp.r_mk(r)) : Nat}, +g: Ck.Ends(Sp.r_t(r), Sp.r_mk(r), Sp.r_short(r), Sp.r_late(r), steps, p), x: Ending(Sp.r_late(r), G.count_of(Sp.r_mk(r)), G.ticks_of(Sp.r_mk(r)), Sp.r_short(r), steps, rest)) ->
    Beaten(r, ready, held, steps, rest, p, G.paid(held, G.needs_of(Sp.r_mk(r))), G.count_of(Sp.r_mk(r)), M.lower((Ck.next(Sp.r_t(r), Sp.r_mk(r), p) - Sp.full(Sp.r_t(r), Sp.r_mk(r)) : U32), G.whole_of(Sp.r_mk(r))), True{}, 0n, G.ticks_of(Sp.r_mk(r)), ends_work(Sp.r_late(r), rest)):
  (ok, k2) = ke
  (z, k3) = k2
  (g1, g2) = g
  (ti, pa) = g1
  (+lw, mv) = g2
  (wo, x2) = x
  (lr, ho) = x2
  +mk = {Sp.r_mk(r) : G.Maker}
  +q = {(Ck.next(Sp.r_t(r), mk, p) - Sp.full(Sp.r_t(r), mk) : U32) : U32}
  ((Inr{(({==}, af), ({==}, lr))}, goal_paid(mk, held, z)),
    (((%Equal.sym(U32, M.lower(q, G.whole_of(mk)), q, lw) : Sp.Timed(Sp.r_t(r), mk, Sp.r_late(r), 0n, _)
        ti), Equal.trans(U32, M.lower(q, G.whole_of(mk)), q, Sp.moved(True{}, Sp.r_t(r), mk, p), lw, Equal.sym(U32, Sp.moved(True{}, Sp.r_t(r), mk, p), q, mv))),
      ({==}, (ended_pay(C.pace(mk, Sp.r_short(r)), G.count_of(mk), steps, pa), (ho, (wo, Inl{{==}}))))))

def clock_in(+r: Sp.Rule, h: Keen(r)) -> M.Yes(C.clock_for(Sp.r_t(r), Sp.r_mk(r), Sp.r_short(r), Sp.r_late(r))):
  (a, b) = h
  a

def pace_in(+t: M.Timing, +mk: G.Maker, +short: Nat, +late: Nat, +steps: Nat, +p: U32, h: Ck.Ends(t, mk, short, late, steps, p)) -> T.Le(C.pace(mk, short), 1n+steps):
  (a, b) = h
  (c, d) = a
  d

law ended:
  for +r: Sp.Rule
  for +ready: Bool
  for +held: +List<Nat>
  for +steps: Nat
  for +rest: Nat
  for +p: U32
  for +ke: Keen(r)
  for +af: M.Yes(G.affords(held, G.needs_of(Sp.r_mk(r))))
  for +ti: Sp.Timed(Sp.r_t(r), Sp.r_mk(r), Sp.r_late(r), steps, p)
  for +su: {Nat.add(steps, rest) == G.ticks_of(Sp.r_mk(r)) : Nat}
  for +g: Ck.Ends(Sp.r_t(r), Sp.r_mk(r), Sp.r_short(r), Sp.r_late(r), steps, p)
  Beaten(r, ready, held, steps, rest, p, G.paid(held, G.needs_of(Sp.r_mk(r))), G.count_of(Sp.r_mk(r)), M.lower((Ck.next(Sp.r_t(r), Sp.r_mk(r), p) - Sp.full(Sp.r_t(r), Sp.r_mk(r)) : U32), G.whole_of(Sp.r_mk(r))), True{}, 0n, G.ticks_of(Sp.r_mk(r)), ends_work(Sp.r_late(r), rest))

def ended(r, ready, held, steps, rest, p, ke, af, ti, su, g):
  (bt, tt) = ti
  +mk = {Sp.r_mk(r) : G.Maker}
  ended_go(r, ready, held, steps, rest, p, ke, af, su, g, ending(Sp.r_late(r), G.count_of(mk), G.ticks_of(mk), Sp.r_short(r), steps, rest, su, Ck.one_way(Sp.r_t(r), mk, Sp.r_short(r), Sp.r_late(r), clock_in(r, ke)), tt, pace_low(G.ticks_of(mk), Sp.r_short(r), 1n+steps, pace_in(Sp.r_t(r), mk, Sp.r_short(r), Sp.r_late(r), steps, p, g))))
