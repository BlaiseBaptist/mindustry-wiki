# How far smelter j can get beside the quiet unloader k: the invariant and its
# step for every visit to another block than k. And the unloaders' lists.
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Machine.bend as M
import ./Timing.bend as T
import ./LeakVisit.bend as V
import ./LeakStep.bend as S
import ./LeakSelf.bend as O
import ./LeakLift.bend as L
import ./LeakMate.bend as J
import ./LeakPair.bend as P

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- The rule ----

# early: k isn't due in this tick yet. n: ticks before this one; m: craft steps
# made; q, cj: whether k and j still come in this tick; sp: other unloaders far
# from acting.
def rule(early: Bool, +n: Nat, +m: Nat, +q: Nat, +cj: Nat, +raw: Nat, +sp: Nat) -> Bool:
  match early:
    case True{}:
      Nat.is_le(Nat.add(m, cj), 1n+n)
    case False{}:
      Nat.is_le(m, 5n) || (Nat.is_le(Nat.add(m, cj), 6n+q) && Nat.is_le(3n, Nat.add(raw, sp)))

def steps(m: Nat) -> U32:
  match m:
    case 0n:
      0
    case 1n+p:
      M.within(M.rounded((steps(p) + 1 : U32)))

def Cooks(+early: Bool, +n: Nat, +m: Nat, +q: Nat, +cj: Nat, +sp: Nat, c: Maybe<&2, V.Core>) -> Data:
  match c:
    case None{}:
      Empty
    case Some{V.Core{coal, sand, made, progress}}:
      M.Both(M.Both({made == 0n : Nat}, {progress == steps(m) : U32}), Yes(rule(early, n, m, q, cj, Nat.add(coal, sand), sp)))

def rule_go(b: Bool, +m: Nat, +q: Nat, +cj: Nat, +raw: Nat, +sp: Nat, +raw2: Nat, +sp2: Nat, +h: T.Le(Nat.add(raw, sp), Nat.add(raw2, sp2)),
  r: Yes(b || (Nat.is_le(Nat.add(m, cj), 6n+q) && Nat.is_le(3n, Nat.add(raw, sp))))) -> Yes(b || (Nat.is_le(Nat.add(m, cj), 6n+q) && Nat.is_le(3n, Nat.add(raw2, sp2)))):
  match b:
    case True{}:
      {==}
    case False{}:
      +r2 = r
      M.joined(Nat.is_le(Nat.add(m, cj), 6n+q), Nat.is_le(3n, Nat.add(raw2, sp2)), M.left(Nat.is_le(Nat.add(m, cj), 6n+q), Nat.is_le(3n, Nat.add(raw, sp)), r2),
        A.le_trans(3n, Nat.add(raw, sp), Nat.add(raw2, sp2), M.right(Nat.is_le(Nat.add(m, cj), 6n+q), Nat.is_le(3n, Nat.add(raw, sp)), r2), h))

def rule_up(early: Bool, +n: Nat, +m: Nat, +q: Nat, +cj: Nat, +raw: Nat, +sp: Nat, +raw2: Nat, +sp2: Nat, +h: T.Le(Nat.add(raw, sp), Nat.add(raw2, sp2)), r: Yes(rule(early, n, m, q, cj, raw, sp))) ->
    Yes(rule(early, n, m, q, cj, raw2, sp2)):
  match early:
    case True{}:
      r
    case False{}:
      rule_go(Nat.is_le(m, 5n), m, q, cj, raw, sp, raw2, sp2, h, r)

def cooks_up(+early: Bool, +n: Nat, +m: Nat, +q: Nat, +cj: Nat, +sp: Nat, +sp2: Nat, c: Maybe<&2, V.Core>, d: Maybe<&2, V.Core>, +h: T.Le(sp, sp2), f: V.Fuller(c, d), k: Cooks(early, n, m, q, cj, sp, c)) ->
    Cooks(early, n, m, q, cj, sp2, d):
  match c d:
    case None{} d:
      Empty.absurd(Cooks(early, n, m, q, cj, sp2, d), k)
    case Some{V.Core{+a, +b, +x, +p}} None{}:
      Empty.absurd(Empty, f)
    case Some{V.Core{+a, +b, +x, +p}} Some{V.Core{+a2, +b2, +x2, +p2}}:
      ((fa, fb), (fx, fp)) = f
      ((kx, kp), kr) = k
      ((Equal.trans(Nat, x2, x, 0n, fx, kx), Equal.trans(U32, p2, p, steps(m), fp, kp)),
        rule_up(early, n, m, q, cj, Nat.add(a, b), sp, Nat.add(a2, b2), sp2, A.add_le_add(Nat.add(a, b), Nat.add(a2, b2), sp, sp2, A.add_le_add(a, a2, b, b2, fa, fb), h), kr))

def cooks_down(+early: Bool, +n: Nat, +m: Nat, +q: Nat, +cj: Nat, +sp: Nat, +sp2: Nat, c: Maybe<&2, V.Core>, d: Maybe<&2, V.Core>, +h: T.Le(1n+sp, sp2), f: V.Thinner(c, d), k: Cooks(early, n, m, q, cj, sp, c)) ->
    Cooks(early, n, m, q, cj, sp2, d):
  match c d:
    case None{} d:
      Empty.absurd(Cooks(early, n, m, q, cj, sp2, d), k)
    case Some{V.Core{+a, +b, +x, +p}} None{}:
      Empty.absurd(Empty, f)
    case Some{V.Core{+a, +b, +x, +p}} Some{V.Core{+a2, +b2, +x2, +p2}}:
      ((fa, fx), fp) = f
      ((kx, kp), kr) = k
      ((A.le_zero(x2, (%kx : T.Le(x2, _)
          fx)), Equal.trans(U32, p2, p, steps(m), fp, kp)),
        rule_up(early, n, m, q, cj, Nat.add(a, b), sp, Nat.add(a2, b2), sp2,
          T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{2n}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{3n}}], [Nat.add(a, b), sp, Nat.add(a2, b2), sp2], (fa, (h, Unit{})), {==}), kr))

# ---- j's own visit ----

def few_go(b: Bool, +m: Nat, +q: Nat, +raw: Nat, +sp: Nat, +e: {Nat.is_le(m, 5n) == b : Bool}, +hq: T.Le(q, 1n), r: Yes(b || (Nat.is_le(Nat.add(m, 1n), 6n+q) && Nat.is_le(3n, Nat.add(raw, sp))))) -> T.Le(m, 6n):
  match b:
    case True{}:
      A.le_trans(m, 5n, 6n, e, {==})
    case False{}:
      T.lin(T.Claim{T.V{0n}, T.K{6n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{6n}, T.V{1n}}}, T.Claim{T.V{1n}, T.K{1n}}], [m, q], (M.left(Nat.is_le(Nat.add(m, 1n), 6n+q), Nat.is_le(3n, Nat.add(raw, sp)), r), (hq, Unit{})), {==})

# At its visit it has made six steps at most.
def few_steps(early: Bool, +n: Nat, +m: Nat, +q: Nat, +raw: Nat, +sp: Nat, +e: {Nat.is_lt(n, 5n) == early : Bool}, +hq: T.Le(q, 1n), r: Yes(rule(early, n, m, q, 1n, raw, sp))) -> T.Le(m, 6n):
  match early:
    case True{}:
      T.lin(T.Claim{T.V{0n}, T.K{6n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{1n}, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.K{5n}}], [m, n], (r, (Equal.trans(Bool, Nat.is_le(1n+n, 5n), Nat.is_lt(n, 5n), True{}, Equal.sym(Bool, Nat.is_lt(n, 5n), Nat.is_le(1n+n, 5n), A.lt_succ_le(n, 5n)), e), Unit{})), {==})
    case False{}:
      few_go(Nat.is_le(m, 5n), m, q, raw, sp, {==}, hq, r)

def short(m: Nat, h: T.Le(m, 6n)) -> Yes(U32.is_lt(M.rounded((steps(m) + 1 : U32)), 40)):
  match m:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n+p:
      Empty.absurd(Yes(U32.is_lt(M.rounded((steps(7n+p) + 1 : U32)), 40)), M.clash(h))

def stay_go(b: Bool, +m: Nat, +q: Nat, +raw: Nat, +sp: Nat, r: Yes(b || (Nat.is_le(Nat.add(m, 1n), 6n+q) && Nat.is_le(3n, Nat.add(raw, sp))))) -> Yes(b || (Nat.is_le(Nat.add(m, 0n), 6n+q) && Nat.is_le(3n, Nat.add(raw, sp)))):
  match b:
    case True{}:
      {==}
    case False{}:
      +r2 = r
      M.joined(Nat.is_le(Nat.add(m, 0n), 6n+q), Nat.is_le(3n, Nat.add(raw, sp)),
        T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.K{6n}, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{6n}, T.V{1n}}}], [m, q], (M.left(Nat.is_le(Nat.add(m, 1n), 6n+q), Nat.is_le(3n, Nat.add(raw, sp)), r2), Unit{}), {==}),
        M.right(Nat.is_le(Nat.add(m, 1n), 6n+q), Nat.is_le(3n, Nat.add(raw, sp)), r2))

def rule_stay(early: Bool, +n: Nat, +m: Nat, +q: Nat, +raw: Nat, +sp: Nat, r: Yes(rule(early, n, m, q, 1n, raw, sp))) -> Yes(rule(early, n, m, q, 0n, raw, sp)):
  match early:
    case True{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.K{1n}, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{1n}, T.V{1n}}}], [m, n], (r, Unit{}), {==})
    case False{}:
      stay_go(Nat.is_le(m, 5n), m, q, raw, sp, r)

def more_go(b: Bool, +m: Nat, +q: Nat, +raw: Nat, +sp: Nat, +e: {Nat.is_le(m, 5n) == b : Bool}, r: Yes(b || (Nat.is_le(Nat.add(m, 1n), 6n+q) && Nat.is_le(3n, Nat.add(raw, sp))))) -> T.Le(1n+Nat.add(m, 0n), 6n+q):
  match b:
    case True{}:
      T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.K{0n}}}, T.Plus{T.K{6n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.K{5n}}], [m, q], (e, Unit{}), {==})
    case False{}:
      T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.K{0n}}}, T.Plus{T.K{6n}, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{6n}, T.V{1n}}}], [m, q], (M.left(Nat.is_le(Nat.add(m, 1n), 6n+q), Nat.is_le(3n, Nat.add(raw, sp)), r), Unit{}), {==})

def rule_more(early: Bool, +n: Nat, +m: Nat, +q: Nat, +raw: Nat, +sp: Nat, +h: T.Le(3n, raw), r: Yes(rule(early, n, m, q, 1n, raw, sp))) -> Yes(rule(early, n, 1n+m, q, 0n, raw, sp)):
  match early:
    case True{}:
      T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.K{0n}}}, T.Plus{T.K{1n}, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{1n}, T.V{1n}}}], [m, n], (r, Unit{}), {==})
    case False{}:
      V.or_r(Nat.is_le(1n+m, 5n), Nat.is_le(1n+Nat.add(m, 0n), 6n+q) && Nat.is_le(3n, Nat.add(raw, sp)), M.joined(Nat.is_le(1n+Nat.add(m, 0n), 6n+q), Nat.is_le(3n, Nat.add(raw, sp)),
        more_go(Nat.is_le(m, 5n), m, q, raw, sp, {==}, r), A.le_trans(3n, raw, Nat.add(raw, sp), h, A.le_add_r(raw, sp))))

# The step is made or not; nothing else changes, for the craft isn't finished.
def Step(b: Bool, +c: Nat, +s: Nat, +p: U32, +turn: Nat, +w: B.Work, +r: B.Moved) -> Data:
  match b:
    case True{}:
      M.Both(T.Le(3n, Nat.add(c, s)), {r == B.Moved{B.Smelt{c, s, 0n, M.within(M.rounded((p + 1 : U32))), turn}, w} : B.Moved})
    case False{}:
      {r == B.Moved{B.Smelt{c, s, 0n, p, turn}, w} : B.Moved}

def Stepped(+c: Nat, +s: Nat, +p: U32, +turn: Nat, +w: B.Work, +r: B.Moved) -> Data:
  Sigma<&2, &2, Bool, b => Step(b, c, s, p, turn, w, r)>

def three_raw(+c: Nat, +s: Nat) -> T.Le(3n, Nat.add(1n+c, 2n+s)):
  T.lin(T.Claim{T.K{3n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{2n}, T.V{1n}}}}, [], [c, s], Unit{}, {==})

def cook_step(ready: Bool, coal: Nat, sand: Nat, +p: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +j: Nat, +near: +List<B.Way>, +w: B.Work, +h: Yes(U32.is_lt(M.rounded((p + 1 : U32)), 40))) ->
    Stepped(coal, sand, p, turn, w, B.cook(ready, coal, sand, 0n, p, turn, 1, 40, parts, t, j, near, w)):
  match ready coal sand:
    case False{} c s:
      (False{}, {==})
    case True{} 0n s:
      (False{}, {==})
    case True{} 1n+c 0n:
      (False{}, {==})
    case True{} 1n+c 1n+0n:
      (False{}, {==})
    case True{} 1n++c 1n+(1n++s):
      (True{}, (three_raw(c, s),
        (%Equal.sym(Bool, U32.is_lt(M.rounded((p + 1 : U32)), 40), True{}, h) : {B.heat(_, c, s, 0n, M.rounded((p + 1 : U32)), 40, turn, parts, t, j, near, w) == B.Moved{B.Smelt{1n+c, 2n+s, 0n, M.within(M.rounded((p + 1 : U32))), turn}, w} : B.Moved}
          {==})))

def dump_same(fire: Bool, +c: Nat, +s: Nat, +p: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +j: Nat, +near: +List<B.Way>, +w: B.Work) ->
    {B.dump(fire, parts, t, j, near, B.Moved{B.Smelt{c, s, 0n, p, turn}, w}) == B.Moved{B.Smelt{c, s, 0n, p, turn}, w} : B.Moved}:
  match fire:
    case True{}:
      {==}
    case False{}:
      {==}

def dump_none(fire: Bool, +c: Nat, +s: Nat, +p: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +j: Nat, +near: +List<B.Way>, +w: B.Work, +r: B.Moved, +e: {r == B.Moved{B.Smelt{c, s, 0n, p, turn}, w} : B.Moved}) ->
    {B.dump(fire, parts, t, j, near, r) == B.Moved{B.Smelt{c, s, 0n, p, turn}, w} : B.Moved}:
  %Equal.sym(B.Moved, r, B.Moved{B.Smelt{c, s, 0n, p, turn}, w}, e) : {B.dump(fire, parts, t, j, near, _) == B.Moved{B.Smelt{c, s, 0n, p, turn}, w} : B.Moved}
  dump_same(fire, c, s, p, turn, parts, t, j, near, w)

def dumped_step(b: Bool, +fire: Bool, +c: Nat, +s: Nat, +p: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +j: Nat, +near: +List<B.Way>, +w: B.Work, +r: B.Moved, k: Step(b, c, s, p, turn, w, r)) ->
    Step(b, c, s, p, turn, w, B.dump(fire, parts, t, j, near, r)):
  match b:
    case True{}:
      (h, e) = k
      (h, dump_none(fire, c, s, M.within(M.rounded((p + 1 : U32))), turn, parts, t, j, near, w, r, e))
    case False{}:
      dump_none(fire, c, s, p, turn, parts, t, j, near, w, r, k)

def dumped_any(+fire: Bool, +c: Nat, +s: Nat, +p: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +j: Nat, +near: +List<B.Way>, +w: B.Work, +r: B.Moved, k: Stepped(c, s, p, turn, w, r)) ->
    Stepped(c, s, p, turn, w, B.dump(fire, parts, t, j, near, r)):
  (+b, x) = k
  (b, dumped_step(b, fire, c, s, p, turn, parts, t, j, near, w, r, x))
