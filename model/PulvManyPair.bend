import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T

# Two pulverizers whose sand leaves on one plain conveyor, without the machines.
# Written by explore/pulver/many/proof/pre.py from ManyPair.src.
#
# A sand that finds no room at the entry is kept in its machine, which offers it
# again in every 5th tick. At most one of the two ever keeps one, and it is gone
# long before the next craft ends, so no craft ends on a kept sand.
#   w, x: ticks in which the craft of this machine and of the other surely doesn't end yet.
#   f, h: 1 if this machine, the other still has its turn in this tick.
#   q: visits of the belt until its entry has room, at most 12. b: 1 if the belt has its turn.
#   z: ticks to the next offer, 0 in the tick of it.
# try_pair.py goes through all states these can reach.

def nope(+x: Nat, +e: {1n+x == 0n : Nat}) -> {False{} == True{} : Bool}:
  Equal.cong(Nat, Bool, y => Nat.is_eq(y, 0n), 1n+x, 0n, e)

# The state of a pair.
#   Free: neither keeps a sand. If the entry has no room, then one of them (this
#     one if mine) gave the last sand, and its craft has 10 more ticks to go than that lasts.
#   Mine, Yours: this one, the other keeps a sand, which is gone in r more ticks
#     at most. soon: the entry has room, so only the offer is waited for.
type Kept is Data:
  Free{mine: Bool}
  Mine{r: Nat, soon: Bool}
  Yours{r: Nat, soon: Bool}


def Lately(q: Nat, +w: Nat, +f: Nat, +b: Nat) -> Data:
  match q:
    case 0n:
      Unit
    case 1n+c:
      T.Le(Nat.add(Nat.add(1n, c), Nat.add(10n, f)), Nat.add(w, Nat.add(1n, b)))

def Offers(z: Nat, +f: Nat) -> Data:
  match z:
    case 0n:
      {f == 1n : Nat}
    case 1n+y:
      Unit

# While the belt still has its turn the entry isn't free yet, or soon says so.
def Shut(b: Nat, +q: Nat) -> Data:
  match b:
    case 0n:
      Unit
    case 1n+c:
      T.Le(1n, q)

def Gone(soon: Bool, +r: Nat, +q: Nat, +f: Nat, +b: Nat, +z: Nat) -> Data:
  match soon:
    case False{}:
      M.Both(T.Le(Nat.add(q, 5n), Nat.add(r, b)), Shut(b, q))
    case True{}:
      M.Both({q == 0n : Nat}, M.Both(T.Le(z, r), Offers(z, f)))

# r more ticks: the one that keeps the sand has 22 more than that to go, the other as many.
def Waits(+soon: Bool, +r: Nat, +w: Nat, +x: Nat, +q: Nat, +f: Nat, +h: Nat, +b: Nat, +z: Nat) -> Data:
  M.Both(Gone(soon, r, q, f, b, z), M.Both(T.Le(Nat.add(r, Nat.add(21n, f)), w), T.Le(Nat.add(r, h), x)))

def Duo(s: Kept, +w: Nat, +x: Nat, +q: Nat, +f: Nat, +h: Nat, +b: Nat, +z: Nat) -> Data:
  match s:
    case Free{mine}:
      match mine:
        case True{}:
          Lately(q, w, f, b)
        case False{}:
          Lately(q, x, h, b)
    case Mine{+r, +soon}:
      Waits(soon, r, w, x, q, f, h, b, z)
    case Yours{+r, +soon}:
      Waits(soon, r, x, w, q, h, f, b, z)

# The sand kept in this machine.
def mine(s: Kept) -> Nat:
  match s:
    case Free{m}:
      0n
    case Mine{r, soon}:
      1n
    case Yours{r, soon}:
      0n

def flip(s: Kept) -> Kept:
  match s:
    case Free{m}:
      Free{Bool.not(m)}
    case Mine{r, soon}:
      Yours{r, soon}
    case Yours{r, soon}:
      Mine{r, soon}

# Everything here holds for either machine.
def pair_flip(s: Kept, +w: Nat, +x: Nat, +q: Nat, +f: Nat, +h: Nat, +b: Nat, +z: Nat, p: Duo(s, w, x, q, f, h, b, z)) -> Duo(flip(s), x, w, q, h, f, b, z):
  match s:
    case Free{m}:
      match m:
        case True{}:
          p
        case False{}:
          p
    case Mine{r, soon}:
      p
    case Yours{r, soon}:
      p

# ---- This machine's turn ----

def down(w: Nat) -> T.Le(w, Nat.add(A.pred(w), 1n)):
  match w:
    case 0n:
      {==}
    case 1n++c:
      T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [c], Unit{}, {==})

def lately_work(q: Nat, +w: Nat, +b: Nat, h: Lately(q, w, 1n, b)) -> Lately(q, A.pred(w), 0n, b):
  match q:
    case 0n:
      Unit{}
    case 1n++c:
      T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{10n}, T.K{0n}}}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{10n}, T.K{1n}}}, T.Plus{T.V{3n}, T.Plus{T.K{1n}, T.V{2n}}}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.K{1n}}}], [c, A.pred(w), b, w], (h, (down(w), Unit{})), {==})

def lately_idle(q: Nat, +w: Nat, +b: Nat, h: Lately(q, w, 1n, b)) -> Lately(q, w, 0n, b):
  match q:
    case 0n:
      Unit{}
    case 1n++c:
      T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{10n}, T.K{0n}}}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{10n}, T.K{1n}}}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}], [c, w, b], (h, Unit{}), {==})

# No offer in this tick, so the turn is over without one.
def gone_past(soon: Bool, z: Nat, +r: Nat, +q: Nat, +b: Nat, +no: T.Le(1n, z), h: Gone(soon, r, q, 1n, b, z)) -> Gone(soon, r, q, 0n, b, z):
  match soon z:
    case False{} +z:
      h
    case True{} 0n:
      Empty.absurd(Gone(True{}, r, q, 0n, b, 0n), M.clash(no))
    case True{} 1n+y:
      (e, (le, u)) = h
      (e, (le, Unit{}))

# A tick of work in which the craft doesn't end, and no offer.
law pair_work:
  for s: Kept
  for +w: Nat
  for +x: Nat
  for +q: Nat
  for +h: Nat
  for +b: Nat
  for +z: Nat
  for +no: T.Le(1n, z)
  for p: Duo(s, w, x, q, 1n, h, b, z)
  Duo(s, A.pred(w), x, q, 0n, h, b, z)

def pair_work(s, w, x, q, h, b, z, no, p):
  match s:
    case Free{m}:
      match m:
        case True{}:
          lately_work(q, w, b, p)
        case False{}:
          p
    case Mine{+r, +soon}:
      (g, (own, other)) = p
      (gone_past(soon, z, r, q, b, no, g), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{21n}, T.K{0n}}}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{21n}, T.K{1n}}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.K{1n}}}], [r, A.pred(w), w], (own, (down(w), Unit{})), {==}), other))
    case Yours{+r, +soon}:
      (g, (own, other)) = p
      (g, (own, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.K{1n}}}], [r, A.pred(w), w], (other, (down(w), Unit{})), {==})))

# A turn without work, and no offer.
law pair_idle:
  for s: Kept
  for +w: Nat
  for +x: Nat
  for +q: Nat
  for +h: Nat
  for +b: Nat
  for +z: Nat
  for +no: T.Le(1n, z)
  for p: Duo(s, w, x, q, 1n, h, b, z)
  Duo(s, w, x, q, 0n, h, b, z)

def pair_idle(s, w, x, q, h, b, z, no, p):
  match s:
    case Free{m}:
      match m:
        case True{}:
          lately_idle(q, w, b, p)
        case False{}:
          p
    case Mine{+r, +soon}:
      (g, (own, other)) = p
      (gone_past(soon, z, r, q, b, no, g), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{21n}, T.K{0n}}}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{21n}, T.K{1n}}}, T.V{1n}}], [r, w], (own, Unit{}), {==}), other))
    case Yours{+r, +soon}:
      (g, (own, other)) = p
      (g, (own, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.V{1n}}], [r, w], (other, Unit{}), {==})))

# The same in the tick of an offer, if this machine keeps none: v is w or w - 1.
law pair_none:
  for s: Kept
  for +w: Nat
  for +v: Nat
  for +x: Nat
  for +q: Nat
  for +h: Nat
  for +b: Nat
  for +z: Nat
  for +le: T.Le(w, Nat.add(v, 1n))
  for +none: {mine(s) == 0n : Nat}
  for p: Duo(s, w, x, q, 1n, h, b, z)
  Duo(s, v, x, q, 0n, h, b, z)

def lately_turn(q: Nat, +w: Nat, +v: Nat, +b: Nat, +le: T.Le(w, Nat.add(v, 1n)), h: Lately(q, w, 1n, b)) -> Lately(q, v, 0n, b):
  match q:
    case 0n:
      Unit{}
    case 1n++c:
      T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{10n}, T.K{0n}}}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{10n}, T.K{1n}}}, T.Plus{T.V{3n}, T.Plus{T.K{1n}, T.V{2n}}}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.K{1n}}}], [c, v, b, w], (h, (le, Unit{})), {==})

def pair_none(s, w, v, x, q, h, b, z, le, none, p):
  match s:
    case Free{m}:
      match m:
        case True{}:
          lately_turn(q, w, v, b, le, p)
        case False{}:
          p
    case Mine{+r, +soon}:
      Empty.absurd(Waits(soon, r, v, x, q, 0n, h, b, z), M.clash(nope(0n, none)))
    case Yours{+r, +soon}:
      (g, (own, other)) = p
      (g, (own, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.K{1n}}}], [r, v, w], (other, (le, Unit{})), {==})))

# The kept sand is offered and gets onto the belt. v: w after this tick's work.
law pair_offer:
  for +r: Nat
  for +soon: Bool
  for +w: Nat
  for +v: Nat
  for +x: Nat
  for +q: Nat
  for +h: Nat
  for +b: Nat
  for +z: Nat
  for +le: T.Le(w, Nat.add(v, 1n))
  for p: Duo(Mine{r, soon}, w, x, q, 1n, h, b, z)
  Duo(Free{True{}}, v, x, 12n, 0n, h, b, z)

def pair_offer(r, soon, w, v, x, q, h, b, z, le, p):
  (g, (own, other)) = p
  T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.K{11n}}, T.Plus{T.K{10n}, T.K{0n}}}, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, [T.Claim{T.Plus{T.V{2n}, T.Plus{T.K{21n}, T.K{1n}}}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{0n}, T.K{1n}}}], [v, b, r, w], (own, (le, Unit{})), {==})

# It is offered and there is no room: then the entry isn't free yet.
law pair_refused:
  for +r: Nat
  for soon: Bool
  for +w: Nat
  for +v: Nat
  for +x: Nat
  for +q: Nat
  for +h: Nat
  for +b: Nat
  for +z: Nat
  for +le: T.Le(w, Nat.add(v, 1n))
  for +shut: T.Le(1n, q)
  for p: Duo(Mine{r, soon}, w, x, q, 1n, h, b, z)
  Duo(Mine{r, soon}, v, x, q, 0n, h, b, z)

def pair_refused(r, soon, w, v, x, q, h, b, z, le, shut, p):
  match soon:
    case False{}:
      (g, (own, other)) = p
      (g, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{21n}, T.K{0n}}}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{21n}, T.K{1n}}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.K{1n}}}], [r, v, w], (own, (le, Unit{})), {==}), other))
    case True{}:
      ((e, more), rest) = p
      Empty.absurd(Duo(Mine{r, True{}}, v, x, q, 0n, h, b, z), M.clash((%e : T.Le(1n, _); shut)))

# ---- The end of a craft ----

def Open(+s: Kept) -> Type:
  &m:Bool -> {s == Free{m} : Kept}

# It never ends while a sand is kept.
law no_end:
  for +s: Kept
  for +x: Nat
  for +q: Nat
  for +h: Nat
  for +b: Nat
  for +z: Nat
  for p: Duo(s, 0n, x, q, 1n, h, b, z)
  Open(s)

def no_end(s, x, q, h, b, z, p):
  match s:
    case Free{m}:
      (m, {==})
    case Mine{+r, +soon}:
      (g, (own, other)) = p
      Empty.absurd(Open(Mine{r, soon}), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{21n}, T.K{1n}}}, T.K{0n}}], [r], (own, Unit{}), {==})))
    case Yours{+r, +soon}:
      (g, (own, other)) = p
      Empty.absurd(Open(Yours{r, soon}), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.K{0n}}], [r], (other, Unit{}), {==})))

# The sand gets onto the belt.
law pair_out:
  for +x: Nat
  for +h: Nat
  for +b: Nat
  for +z: Nat
  Duo(Free{True{}}, 39n, x, 12n, 0n, h, b, z)

def pair_out(x, h, b, z):
  T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.K{11n}}, T.Plus{T.K{10n}, T.K{0n}}}, T.Plus{T.K{39n}, T.Plus{T.K{1n}, T.V{0n}}}}, [], [b], Unit{}, {==})

# There is no room, so it is kept.
def wait_of(b: Nat, +q: Nat) -> Nat:
  match b:
    case 0n:
      Nat.add(q, 5n)
    case 1n+c:
      Nat.add(q, 4n)

law pair_keep:
  for m: Bool
  for b: Nat
  for +x: Nat
  for q: Nat
  for +h: Nat
  for +z: Nat
  for +b1: T.Le(b, 1n)
  for +q12: T.Le(q, 12n)
  for +shut: T.Le(1n, q)
  for p: Duo(Free{m}, 0n, x, q, 1n, h, b, z)
  Duo(Mine{wait_of(b, q), False{}}, 39n, x, q, 0n, h, b, z)

def pair_keep(m, b, x, q, h, z, b1, q12, shut, p):
  match m b q:
    case +m +b 0n:
      Empty.absurd(Duo(Mine{wait_of(b, 0n), False{}}, 39n, x, 0n, 0n, h, b, z), M.clash(shut))
    case True{} +b 1n++c:
      Empty.absurd(Duo(Mine{wait_of(b, 1n+c), False{}}, 39n, x, 1n+c, 0n, h, b, z), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{10n}, T.K{1n}}}, T.Plus{T.K{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, T.Claim{T.V{1n}, T.K{1n}}], [c, b], (p, (b1, Unit{})), {==})))
    case False{} 0n 1n++c:
      ((T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{5n}}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{5n}}, T.K{0n}}}, [], [c], Unit{}, {==}), Unit{}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{5n}}, T.Plus{T.K{21n}, T.K{0n}}}, T.K{39n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.K{12n}}], [c], (q12, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{5n}}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{10n}, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.K{0n}}}}], [c, h, x], (p, Unit{}), {==})))
    case False{} 1n+0n 1n++c:
      ((T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{5n}}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{4n}}, T.K{1n}}}, [], [c], Unit{}, {==}), A.zero_le(c)), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{4n}}, T.Plus{T.K{21n}, T.K{0n}}}, T.K{39n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.K{12n}}], [c], (q12, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{4n}}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{10n}, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.K{1n}}}}], [c, h, x], (p, Unit{}), {==})))
    case False{} 2n++y 1n++c:
      Empty.absurd(Duo(Mine{wait_of(2n+y, 1n+c), False{}}, 39n, x, 1n+c, 0n, h, 2n+y, z), M.clash(b1))

# ---- The belt's turn ----

def lately_roll(q: Nat, +w: Nat, +f: Nat, h: Lately(q, w, f, 1n)) -> Lately(A.pred(q), w, f, 0n):
  match q:
    case 0n:
      Unit{}
    case 1n+0n:
      Unit{}
    case 2n++c:
      T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{10n}, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.K{0n}}}}, [T.Claim{T.Plus{T.Plus{T.K{2n}, T.V{0n}}, T.Plus{T.K{10n}, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.K{1n}}}}], [c, f, w], (h, Unit{}), {==})

def gone_roll(soon: Bool, q: Nat, +r: Nat, +f: Nat, +z: Nat, h: Gone(soon, r, q, f, 1n, z)) -> Gone(soon, r, A.pred(q), f, 0n, z):
  match soon q:
    case True{} 0n:
      h
    case True{} 1n+c:
      (e, more) = h
      Empty.absurd(Gone(True{}, r, c, f, 0n, z), M.clash(nope(c, e)))
    case False{} 0n:
      (le, no) = h
      Empty.absurd(Gone(False{}, r, 0n, f, 0n, z), M.clash(no))
    case False{} 1n++c:
      (le, some) = h
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{5n}}, T.Plus{T.V{1n}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{5n}}, T.Plus{T.V{1n}, T.K{1n}}}], [c, r], (le, Unit{}), {==}), Unit{})

law pair_roll:
  for s: Kept
  for +w: Nat
  for +x: Nat
  for +q: Nat
  for +f: Nat
  for +h: Nat
  for +z: Nat
  for p: Duo(s, w, x, q, f, h, 1n, z)
  Duo(s, w, x, A.pred(q), f, h, 0n, z)

def pair_roll(s, w, x, q, f, h, z, p):
  match s:
    case Free{m}:
      match m:
        case True{}:
          lately_roll(q, w, f, p)
        case False{}:
          lately_roll(q, x, h, p)
    case Mine{+r, +soon}:
      (g, more) = p
      (gone_roll(soon, q, r, f, z, g), more)
    case Yours{+r, +soon}:
      (g, more) = p
      (gone_roll(soon, q, r, h, z, g), more)

# ---- A new tick ----

# Ticks to the next offer.
def ahead(z: Nat) -> Nat:
  match z:
    case 0n:
      4n
    case 1n+y:
      y

def free_now(q: Nat, soon: Bool) -> Bool:
  match q:
    case 0n:
      True{}
    case 1n+c:
      soon

def day(s: Kept, +q: Nat) -> Kept:
  match s:
    case Free{m}:
      Free{m}
    case Mine{r, soon}:
      Mine{A.pred(r), free_now(q, soon)}
    case Yours{r, soon}:
      Yours{A.pred(r), free_now(q, soon)}

def lately_day(q: Nat, +w: Nat, h: Lately(q, w, 0n, 0n)) -> Lately(q, w, 1n, 1n):
  match q:
    case 0n:
      Unit{}
    case 1n++c:
      T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{10n}, T.K{1n}}}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.K{1n}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{10n}, T.K{0n}}}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.K{0n}}}}], [c, w], (h, Unit{}), {==})

def offers_new(z: Nat) -> Offers(z, 1n):
  match z:
    case 0n:
      {==}
    case 1n+y:
      Unit{}

def ahead_most(z: Nat, +z4: T.Le(z, 4n)) -> T.Le(ahead(z), 4n):
  match z:
    case 0n:
      {==}
    case 1n++y:
      A.le_trans(y, 1n+y, 4n, A.le_succ(y), z4)

def gone_day(soon: Bool, q: Nat, r: Nat, z: Nat, +z4: T.Le(z, 4n), h: Gone(soon, r, q, 0n, 0n, z)) -> Gone(free_now(q, soon), A.pred(r), q, 1n, 1n, ahead(z)):
  match soon q r z:
    case False{} +q 0n +z:
      (le, u) = h
      Empty.absurd(Gone(free_now(q, False{}), 0n, q, 1n, 1n, ahead(z)), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.K{5n}}, T.Plus{T.K{0n}, T.K{0n}}}], [q], (le, Unit{}), {==})))
    case False{} 0n 1n++r +z:
      (le, u) = h
      ({==}, (A.le_trans(ahead(z), 4n, r, ahead_most(z, z4), T.lin(T.Claim{T.K{4n}, T.V{0n}}, [T.Claim{T.Plus{T.K{0n}, T.K{5n}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{0n}}}], [r], (le, Unit{}), {==})), offers_new(ahead(z))))
    case False{} 1n++c 1n++r +z:
      (le, u) = h
      (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{5n}}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{5n}}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.K{0n}}}], [c, r], (le, Unit{}), {==}), A.zero_le(c))
    case True{} 1n++c +r +z:
      (e, more) = h
      Empty.absurd(Gone(True{}, A.pred(r), 1n+c, 1n, 1n, ahead(z)), M.clash(nope(c, e)))
    case True{} 0n +r 0n:
      (e, (le, no)) = h
      Empty.absurd(Gone(True{}, A.pred(r), 0n, 1n, 1n, ahead(0n)), M.clash(nope(0n, Equal.sym(Nat, 0n, 1n, no))))
    case True{} 0n 0n 1n+y:
      (e, (le, u)) = h
      Empty.absurd(Gone(True{}, 0n, 0n, 1n, 1n, y), M.clash(le))
    case True{} 0n 1n++r 1n++y:
      (e, (le, u)) = h
      ({==}, (le, offers_new(y)))

def some_left(soon: Bool, z: Nat, +r: Nat, +q: Nat, h: Gone(soon, r, q, 0n, 0n, z)) -> T.Le(1n, r):
  match soon z:
    case False{} +z:
      (le, u) = h
      T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.Plus{T.V{1n}, T.K{5n}}, T.Plus{T.V{0n}, T.K{0n}}}], [r, q], (le, Unit{}), {==})
    case True{} 0n:
      (e, (le, no)) = h
      Empty.absurd(T.Le(1n, r), M.clash(nope(0n, Equal.sym(Nat, 0n, 1n, no))))
    case True{} 1n++y:
      (e, (le, u)) = h
      A.le_trans(1n, 1n+y, r, A.zero_le(y), le)

def less(r: Nat, +some: T.Le(1n, r)) -> T.Le(1n+A.pred(r), r):
  match r:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), M.clash(some))
    case 1n++c:
      A.le_refl(1n+c)

def waits_day(+soon: Bool, +r: Nat, +w: Nat, +x: Nat, +q: Nat, +z: Nat, +z4: T.Le(z, 4n), h: Waits(soon, r, w, x, q, 0n, 0n, 0n, z)) ->
    Waits(free_now(q, soon), A.pred(r), w, x, q, 1n, 1n, 1n, ahead(z)):
  (g_, (own, other)) = h
  +g = {g_ : Gone(soon, r, q, 0n, 0n, z)}
  +le = {less(r, some_left(soon, z, r, q, g)) : T.Le(Nat.add(1n, A.pred(r)), r)}
  (gone_day(soon, q, r, z, z4, g), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{21n}, T.K{1n}}}, T.V{1n}}, [T.Claim{T.Plus{T.V{2n}, T.Plus{T.K{21n}, T.K{0n}}}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}], [A.pred(r), w, r], (own, (le, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.V{1n}}, [T.Claim{T.Plus{T.V{2n}, T.K{0n}}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}], [A.pred(r), x, r], (other, (le, Unit{})), {==})))

law pair_day:
  for s: Kept
  for +w: Nat
  for +x: Nat
  for +q: Nat
  for +z: Nat
  for +z4: T.Le(z, 4n)
  for p: Duo(s, w, x, q, 0n, 0n, 0n, z)
  Duo(day(s, q), w, x, q, 1n, 1n, 1n, ahead(z))

def pair_day(s, w, x, q, z, z4, p):
  match s:
    case Free{m}:
      match m:
        case True{}:
          lately_day(q, w, p)
        case False{}:
          lately_day(q, x, p)
    case Mine{+r, +soon}:
      waits_day(soon, r, w, x, q, z, z4, p)
    case Yours{+r, +soon}:
      waits_day(soon, r, x, w, q, z, z4, p)

def pair_start(+z: Nat) -> Duo(Free{True{}}, 39n, 39n, 0n, 0n, 0n, 0n, z):
  Unit{}
