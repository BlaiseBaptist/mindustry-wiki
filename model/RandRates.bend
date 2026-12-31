import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenLiquids.bend as W
import ./Machine.bend as M
import ./RandLaw.bend as L
import ./RandOne.bend as O
import ./RandRecipes.bend as Rs
import ./Rate.bend as R
import ./Timing.bend as T

# From full speed to every request: what a print has to give for a request that n
# separators can meet.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# What a separator at full speed does: 12/7 crafts a second.
def top() -> R.Rate:
  R.Rate{12n, 6n}

# A request for w crafts a second, with b slag a second to take.
def ask(+goal: Maybe<&2, Nat>, +w: R.Rate, +b: R.Rate) -> L.Ask:
  L.Ask{Rs.separating(), [Rs.separator_mix()], Rs.separator_drinks(), goal, w, [], [b]}

def Fits(+w: R.Rate, +n: Nat) -> Data:
  Yes(R.is_le(w, R.scale(n, top())))

# 7a <= 12n(1+p): what Fits says, put in order.
def told(+a: Nat, +p: Nat, +n: Nat, h: T.Le(Nat.mul(a, 7n), Nat.mul(Nat.mul(n, 12n), 1n+p))) -> T.Le(Nat.mul(7n, a), Nat.mul(12n, Nat.mul(1n+p, n))):
  %A.mul_comm(n, 1n+p) : T.Le(Nat.mul(7n, a), Nat.mul(12n, _))
  %A.mul_assoc(12n, n, 1n+p) : T.Le(Nat.mul(7n, a), _)
  %A.mul_comm(n, 12n) : T.Le(Nat.mul(7n, a), Nat.mul(_, 1n+p))
  %A.mul_comm(a, 7n) : T.Le(_, Nat.mul(Nat.mul(n, 12n), 1n+p))
  h

# The work that w takes is work that n machines can do.
law can:
  for w: R.Rate
  for +n: Nat
  for h: Fits(w, n)
  O.Can(L.work_rate(Rs.separating(), w), n)

def can(w, n, h):
  match w:
    case R.Rate{+a, +p}:
      +d = {Nat.mul(1n+p, n) : Nat}
      +x = {Nat.mul(7n, a) : Nat}
      %A.mul_comm(35n, Nat.mul(35n, a)) : T.Le(_, Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(n, 35n)))
      %A.mul_assoc(Nat.mul(60n, 1n+p), n, 35n) : T.Le(Nat.mul(35n, Nat.mul(35n, a)), _)
      %A.mul_comm(35n, Nat.mul(Nat.mul(60n, 1n+p), n)) : T.Le(Nat.mul(35n, Nat.mul(35n, a)), _)
      A.mul_le_mul_l(35n, Nat.mul(35n, a), Nat.mul(Nat.mul(60n, 1n+p), n),
        (%Equal.sym(Nat, Nat.mul(Nat.mul(60n, 1n+p), n), Nat.mul(60n, d), A.mul_assoc(60n, 1n+p, n)) : T.Le(Nat.mul(35n, a), _)
          %Equal.sym(Nat, Nat.mul(60n, d), Nat.mul(5n, Nat.mul(12n, d)), A.mul_assoc(5n, 12n, d)) : T.Le(Nat.mul(35n, a), _)
          %Equal.sym(Nat, Nat.mul(35n, a), Nat.mul(5n, x), A.mul_assoc(5n, 7n, a)) : T.Le(_, Nat.mul(5n, Nat.mul(12n, d)))
          A.mul_le_mul_l(5n, x, Nat.mul(12n, d), told(a, p, n, h))))

# ---- The slag ----

# 7/3 of a share of w is at most what one conduit of 4 a second brings.
def den_three(+q: Nat) -> {1n+Nat.add(Nat.mul(2n, 1n+q), q) == Nat.mul(3n, 1n+q) : Nat}:
  %A.add_succ(Nat.mul(2n, 1n+q), q) : {_ == Nat.mul(3n, 1n+q) : Nat}
  A.add_comm(Nat.mul(2n, 1n+q), 1n+q)

# j: the copies beyond the first.
def slag_enough(w: R.Rate, +j: Nat, h: Fits(w, 1n+j)) -> Yes(R.is_le(GL.times(R.Rate{7n, 2n}, M.share(w, j)), R.Rate{4n, 0n})):
  match w:
    case R.Rate{+a, +p}:
      +q = {Nat.add(p, Nat.mul(j, 1n+p)) : Nat}
      %A.mul_comm(1n, Nat.mul(7n, a)) : T.Le(_, Nat.mul(4n, 1n+Nat.add(Nat.mul(2n, 1n+q), q)))
      %Equal.sym(Nat, Nat.mul(1n, Nat.mul(7n, a)), Nat.mul(7n, a), A.add_zero(Nat.mul(7n, a))) : T.Le(_, Nat.mul(4n, 1n+Nat.add(Nat.mul(2n, 1n+q), q)))
      %Equal.sym(Nat, 1n+Nat.add(Nat.mul(2n, 1n+q), q), Nat.mul(3n, 1n+q), den_three(q)) : T.Le(Nat.mul(7n, a), Nat.mul(4n, _))
      %A.mul_assoc(4n, 3n, 1n+q) : T.Le(Nat.mul(7n, a), _)
      %A.mul_comm(1n+p, 1n+j) : T.Le(Nat.mul(7n, a), Nat.mul(12n, _))
      told(a, p, 1n+j, h)

# ---- The rules of the print ----

def less_one(j: Nat) -> {j == Nat.sub(1n+j, 1n) : Nat}:
  match j:
    case 0n:
      {==}
    case 1n+k:
      {==}

def sources(w: W.Wet) -> +List<W.Source>:
  match w:
    case W.Wet{d, ps, ss}:
      ss

# RandLaw.legal with e copies beyond the first. d, the pipes and the sorts: the print.
def Legal(+goal: Maybe<&2, Nat>, +w: R.Rate, +b: R.Rate, +p: L.Plan, +e: Nat) -> Data:
  Yes(L.marked(ask(goal, w, b), p) && ((W.laid(Rs.separator_drinks(), L.wet_of(p)) && W.enough(Rs.separator_drinks(), sources(L.wet_of(p)), [b], M.share(w, e), e)) &&
    GL.legal(L.dry(p), GL.Request{Rs.separating(), M.share(w, e), []})))

# One source of 4 a second is enough: what the request says of the slag.
def enough_slag(+w: R.Rate, +b: R.Rate, +e: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +h: Fits(w, 1n+e), +s: Yes(R.is_le(R.Rate{4n, 0n}, M.share(b, e)))) ->
    Yes(W.enough(Rs.separator_drinks(), [W.Source{x, y, from, R.Rate{4n, 0n}}], [b], M.share(w, e), e)):
  M.joined(R.is_le(GL.times(R.Rate{7n, 2n}, M.share(w, e)), R.Rate{4n, 0n}) && (R.is_le(R.Rate{4n, 0n}, M.share(b, e)) && R.is_le(R.Rate{4n, 0n}, W.most())), True{},
    M.joined(R.is_le(GL.times(R.Rate{7n, 2n}, M.share(w, e)), R.Rate{4n, 0n}), R.is_le(R.Rate{4n, 0n}, M.share(b, e)) && R.is_le(R.Rate{4n, 0n}, W.most()), slag_enough(w, e, h),
      M.joined(R.is_le(R.Rate{4n, 0n}, M.share(b, e)), R.is_le(R.Rate{4n, 0n}, W.most()), s, {==})), {==})
