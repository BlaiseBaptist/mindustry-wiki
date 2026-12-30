import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./AnyUp.bend as Up
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Finite.bend as F
import ./FourRuns.bend as W
import ./KeepUp.bend as KU
import ./Law.bend as L
import ./Machine.bend as M
import ./Rate.bend as R
import ./Table.bend as Tb
import ./Timing.bend as T

# The 4x2 of one smelter meets the official law: AnyUp up to 1.5 silicon a
# second, for all arrivals that keep the guarantee (four_any).
#
# FourRuns.keep proves one tick of the 4x2 for any feed rates, and its invariant
# names only the denominators of the rates. So the rates may change from tick to
# tick, as long as each is at least what the request uses. Uneven arrivals are
# such rates: an inlet with w whole items waiting that is behind its guarantee
# by g / (1+p) of an item is a feed with a backlog of w (1+p) + g. When an item
# comes, the backlog grows by at least the guaranteed rate; when none comes, by
# exactly that rate, which is less than one item because the guarantee is kept.

# ---- The rate that stands for one tick of arrivals ----

# n / (1+p) is guaranteed, g is what the inlet is behind.
def pay(+n: Nat, +p: Nat, came: Bool, +g: Nat) -> Nat:
  match came:
    case True{}:
      Nat.add(Nat.sub(1n+p, g), Nat.sub(Nat.add(n, g), 1n+p))
    case False{}:
      n

def debt(+n: Nat, +p: Nat, came: Bool, +g: Nat) -> Nat:
  S.owed(False{}, R.Rate{n, p}, came, g)

def fill_up(+g: Nat, +p: Nat, +lo: T.Le(g, p)) -> {Nat.add(g, Nat.sub(1n+p, g)) == 1n+p : Nat}:
  A.add_sub_of_le(g, 1n+p, A.le_trans(g, p, 1n+p, lo, A.le_succ(p)))

# It is at least the guaranteed rate.
def pay_most(+n: Nat, +p: Nat, +g: Nat, +lo: T.Le(g, p), c: Bool, +ce: {Nat.is_le(1n+p, Nat.add(n, g)) == c : Bool}) -> T.Le(n, pay(n, p, True{}, g)):
  match c:
    case True{}:
      +x = {Nat.sub(1n+p, g) : Nat}
      +y = {Nat.sub(Nat.add(n, g), 1n+p) : Nat}
      +gx = {A.le_of_eq(1n+p, Nat.add(g, x), Equal.sym(Nat, Nat.add(g, x), 1n+p, fill_up(g, p, lo))) : T.Le(1n+p, Nat.add(g, x))}
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}},
        [T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}},
          T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{4n}}}],
        [n, p, g, x, y],
        (gx, (A.le_of_eq(Nat.add(n, g), Nat.add(1n+p, y), Equal.sym(Nat, Nat.add(1n+p, y), Nat.add(n, g), A.add_sub_of_le(1n+p, Nat.add(n, g), ce))), Unit{})), {==})
    case False{}:
      +x = {Nat.sub(1n+p, g) : Nat}
      +y = {Nat.sub(Nat.add(n, g), 1n+p) : Nat}
      +gx = {A.le_of_eq(1n+p, Nat.add(g, x), Equal.sym(Nat, Nat.add(g, x), 1n+p, fill_up(g, p, lo))) : T.Le(1n+p, Nat.add(g, x))}
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}},
        [T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}},
          T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.K{1n}, T.V{1n}}}],
        [n, p, g, x, y],
        (gx, (A.lt_le(Nat.add(n, g), 1n+p, A.lt_of_le_false(1n+p, Nat.add(n, g), ce)), Unit{})), {==})

def pay_least(+n: Nat, +p: Nat, came: Bool, +g: Nat, +lo: T.Le(g, p)) -> T.Le(n, pay(n, p, came, g)):
  match came:
    case True{}:
      pay_most(n, p, g, lo, Nat.is_le(1n+p, Nat.add(n, g)), {==})
    case False{}:
      A.le_refl(n)

# The backlog after it: the item is whole, the rest is the new debt.
def pay_adds(+n: Nat, +p: Nat, +w: Nat, came: Bool, +g: Nat, +lo: T.Le(g, p)) ->
    {Nat.add(pay(n, p, came, g), Nat.add(Nat.mul(w, 1n+p), g)) == Nat.add(Nat.mul(Nat.add(M.ones(came), w), 1n+p), debt(n, p, came, g)) : Nat}:
  match came:
    case False{}:
      A.add_left_comm(n, Nat.mul(w, 1n+p), g)
    case True{}:
      +x = {Nat.sub(1n+p, g) : Nat}
      +y = {Nat.sub(Nat.add(n, g), 1n+p) : Nat}
      +m = {Nat.mul(w, 1n+p) : Nat}
      +e = {fill_up(g, p, lo) : {Nat.add(g, x) == 1n+p : Nat}}
      A.le_antisym(Nat.add(Nat.add(x, y), Nat.add(m, g)), Nat.add(Nat.add(1n+p, m), y),
        T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{4n}}, T.V{2n}}, T.V{1n}}},
          [T.Claim{T.Plus{T.V{3n}, T.V{0n}}, T.Plus{T.K{1n}, T.V{4n}}}], [x, y, m, g, p],
          (A.le_of_eq(Nat.add(g, x), 1n+p, e), Unit{}), {==}),
        T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{4n}}, T.V{2n}}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}},
          [T.Claim{T.Plus{T.K{1n}, T.V{4n}}, T.Plus{T.V{3n}, T.V{0n}}}], [x, y, m, g, p],
          (A.le_of_eq(1n+p, Nat.add(g, x), Equal.sym(Nat, Nat.add(g, x), 1n+p, e)), Unit{}), {==}))

# ---- A feed's rounds with whole items, and with parts ----

def up_fd(+p: Nat, +g: Nat, f: W.Fd) -> W.Fd:
  match f:
    case W.Fd{w, c, b, n, todo}:
      W.Fd{Nat.add(Nat.mul(w, 1n+p), g), c, b, n, todo}

def level(f: W.Fd) -> Nat:
  match f:
    case W.Fd{w, c, b, n, todo}:
      w

def fed_up(ok: Bool, +k: Nat, +x: Nat, +p: Nat, +g: Nat, +c: Nat, +b: W.Pos, +n: Nat, +todo: +List<Nat>) ->
    {W.mfed(ok, k, Nat.add(Nat.mul(1n+x, 1n+p), g), 1n+p, c, b, n, todo) == up_fd(p, g, W.mfed(ok, k, 1n+x, 1n, c, b, n, todo)) : W.Fd}:
  match ok:
    case True{}:
      Equal.cong(Nat, W.Fd, z => W.Fd{z, 1n+c, W.pushed(b), 0n, M.wake(Nat.is_eq(n, 60n), k, todo)},
        Nat.sub(Nat.add(Nat.mul(1n+x, 1n+p), g), 1n+p), Nat.add(Nat.mul(Nat.sub(1n+x, 1n), 1n+p), g), S.item_off(x, p, g))
    case False{}:
      {==}

def round_up(w: Nat, +p: Nat, +g: Nat, +lo: I.covers(g, p), +can: Bool, +k: Nat, +c: Nat, +b: W.Pos, +n: Nat, +todo: +List<Nat>) ->
    {W.mfed(Nat.is_le(1n+p, Nat.add(Nat.mul(w, 1n+p), g)) && can, k, Nat.add(Nat.mul(w, 1n+p), g), 1n+p, c, b, n, todo) ==
      up_fd(p, g, W.mfed(Nat.is_le(1n, w) && can, k, w, 1n, c, b, n, todo)) : W.Fd}:
  match w:
    case 0n:
      %Equal.sym(Bool, Nat.is_le(1n+p, g), False{}, S.not_ripe(p, g, lo)) :
        {W.mfed(_ && can, k, g, 1n+p, c, b, n, todo) == W.Fd{g, c, b, n, todo} : W.Fd}
      {==}
    case 1n++x:
      %Equal.sym(Bool, Nat.is_le(1n+p, Nat.add(Nat.mul(1n+x, 1n+p), g)), True{}, S.ripe_yes(x, p, g)) :
        {W.mfed(_ && can, k, Nat.add(Nat.mul(1n+x, 1n+p), g), 1n+p, c, b, n, todo) == up_fd(p, g, W.mfed(Nat.is_le(0n, x) && can, k, 1n+x, 1n, c, b, n, todo)) : W.Fd}
      %Equal.sym(Bool, Nat.is_le(0n, x), True{}, A.zero_le(x)) :
        {W.mfed(can, k, Nat.add(Nat.mul(1n+x, 1n+p), g), 1n+p, c, b, n, todo) == up_fd(p, g, W.mfed(_ && can, k, 1n+x, 1n, c, b, n, todo)) : W.Fd}
      fed_up(can, k, x, p, g, c, b, n, todo)

def rounds_up(r: Nat, f: W.Fd, +p: Nat, +g: Nat, +lo: I.covers(g, p), +open: Bool, +k: Nat) ->
    {W.mfill.go(r, k, open, 1n+p, up_fd(p, g, f)) == up_fd(p, g, W.mfill.go(r, k, open, 1n, f)) : W.Fd}:
  match r:
    case 0n:
      {==}
    case 1n++j:
      match f:
        case W.Fd{+w, +c, +b, +n, +todo}:
          +next = {W.mfed(Nat.is_le(1n, w) && W.can3(open, b), k, w, 1n, c, b, n, todo) : W.Fd}
          %Equal.sym(W.Fd, W.mfed(Nat.is_le(1n+p, Nat.add(Nat.mul(w, 1n+p), g)) && W.can3(open, b), k, Nat.add(Nat.mul(w, 1n+p), g), 1n+p, c, b, n, todo),
            up_fd(p, g, next), round_up(w, p, g, lo, W.can3(open, b), k, c, b, n, todo)) :
            {W.mfill.go(j, k, open, 1n+p, _) == up_fd(p, g, W.mfill.go(j, k, open, 1n, next)) : W.Fd}
          rounds_up(j, next, p, g, lo, open, k)

def cap_up(f: W.Fd, +p: Nat, +g: Nat, +lo: I.covers(g, p)) ->
    {W.mcap(1n+p, up_fd(p, g, f)) == up_fd(p, S.left_part(S.is_five(level(W.mcap(1n, f))), g), W.mcap(1n, f)) : W.Fd}:
  match f:
    case W.Fd{+w, +c, +b, +n, +todo}:
      Equal.cong(Nat, W.Fd, z => W.Fd{z, c, b, n, todo}, Nat.min(Nat.add(Nat.mul(w, 1n+p), g), Nat.mul(5n, 1n+p)),
        Nat.add(Nat.mul(Nat.min(w, 5n), 1n+p), S.left_part(S.is_five(Nat.min(w, 5n)), g)), S.cap_same(w, p, g, lo))

# What an inlet is behind after the tick, w items waiting.
def later(+n: Nat, +p: Nat, +came: Bool, +g: Nat, w: Nat) -> Nat:
  S.owed(S.is_five(w), R.Rate{n, p}, came, g)

# One feed for one tick.
def fill_up_same(+n: Nat, +p: Nat, +came: Bool, +g: Nat, +lo: T.Le(g, p), +low: I.covers(debt(n, p, came, g), p), +k: Nat, +open: Bool, +w: Nat,
  +b: W.Pos, +i: Nat, +todo: +List<Nat>) ->
    {W.mfill(k, open, pay(n, p, came, g), 1n+p, Nat.add(Nat.mul(w, 1n+p), g), b, i, todo) ==
      up_fd(p, later(n, p, came, g, level(W.mfill(k, open, M.ones(came), 1n, w, b, i, todo))), W.mfill(k, open, M.ones(came), 1n, w, b, i, todo)) : W.Fd}:
  +h = {debt(n, p, came, g) : Nat}
  +f0 = {W.Fd{Nat.add(M.ones(came), w), 0n, b, i, todo} : W.Fd}
  +f = {W.mfill.go(6n, k, open, 1n, f0) : W.Fd}
  +z = {W.mcap(1n, f) : W.Fd}
  %Equal.sym(Nat, Nat.add(pay(n, p, came, g), Nat.add(Nat.mul(w, 1n+p), g)), Nat.add(Nat.mul(Nat.add(M.ones(came), w), 1n+p), h), pay_adds(n, p, w, came, g, lo)) :
    {W.mcap(1n+p, W.mfill.go(6n, k, open, 1n+p, W.Fd{_, 0n, b, i, todo})) == up_fd(p, later(n, p, came, g, level(z)), z) : W.Fd}
  %Equal.sym(W.Fd, W.mfill.go(6n, k, open, 1n+p, up_fd(p, h, f0)), up_fd(p, h, f), rounds_up(6n, f0, p, h, low, open, k)) :
    {W.mcap(1n+p, _) == up_fd(p, later(n, p, came, g, level(z)), z) : W.Fd}
  %S.left_owed(S.is_five(level(z)), R.Rate{n, p}, came, g) : {W.mcap(1n+p, up_fd(p, h, f)) == up_fd(p, _, z) : W.Fd}
  cap_up(f, p, h, low)

# ---- A feed puts nothing back ----

def sub_one(w: Nat) -> T.Le(Nat.sub(w, 1n), w):
  match w:
    case 0n:
      {==}
    case 1n++x:
      %Equal.sym(Nat, Nat.sub(x, 0n), x, S.zero_off(x)) : T.Le(_, 1n+x)
      A.le_succ(x)

def fed_least(ok: Bool, +k: Nat, +w: Nat, +c: Nat, +b: W.Pos, +n: Nat, +todo: +List<Nat>) -> T.Le(level(W.mfed(ok, k, w, 1n, c, b, n, todo)), w):
  match ok:
    case True{}:
      sub_one(w)
    case False{}:
      A.le_refl(w)

def rounds_least(r: Nat, f: W.Fd, +open: Bool, +k: Nat) -> T.Le(level(W.mfill.go(r, k, open, 1n, f)), level(f)):
  match r:
    case 0n:
      A.le_refl(level(f))
    case 1n++j:
      match f:
        case W.Fd{+w, +c, +b, +n, +todo}:
          +ok = {Nat.is_le(1n, w) && W.can3(open, b) : Bool}
          +next = {W.mfed(ok, k, w, 1n, c, b, n, todo) : W.Fd}
          A.le_trans(level(W.mfill.go(j, k, open, 1n, next)), level(next), w, rounds_least(j, next, open, k), fed_least(ok, k, w, c, b, n, todo))

def min_least(a: Nat, b: Nat) -> T.Le(Nat.min(a, b), a):
  match a b:
    case 0n _:
      {==}
    case 1n+x 0n:
      {==}
    case 1n+x 1n+y:
      min_least(x, y)

def cap_least(f: W.Fd) -> T.Le(level(W.mcap(1n, f)), level(f)):
  match f:
    case W.Fd{+w, c, b, n, todo}:
      min_least(w, 5n)

def fill_least(+k: Nat, +open: Bool, +came: Bool, +w: Nat, +b: W.Pos, +i: Nat, +todo: +List<Nat>) ->
    T.Le(level(W.mfill(k, open, M.ones(came), 1n, w, b, i, todo)), Nat.add(M.ones(came), w)):
  +f0 = {W.Fd{Nat.add(M.ones(came), w), 0n, b, i, todo} : W.Fd}
  +f = {W.mfill.go(6n, k, open, 1n, f0) : W.Fd}
  A.le_trans(level(W.mcap(1n, f)), level(f), level(f0), cap_least(f), rounds_least(6n, f0, open, k))

# ---- The debt stays below one item ----

# With five items waiting an inlet owes nothing.
def Clear(+w: Nat, +g: Nat) -> Data:
  {S.left_part(S.is_five(w), g) == g : Nat}

def clear_later(five: Bool, +r: R.Rate, +came: Bool, +g: Nat) -> {S.left_part(five, S.owed(five, r, came, g)) == S.owed(five, r, came, g) : Nat}:
  match five:
    case True{}:
      {==}
    case False{}:
      {==}

def low_came(+n: Nat, +p: Nat, +g: Nat, +np: T.Le(n, p), +lo: T.Le(g, p), c: Bool, +ce: {Nat.is_le(1n+p, Nat.add(n, g)) == c : Bool}) -> T.Le(Nat.sub(Nat.add(n, g), 1n+p), p):
  match c:
    case True{}:
      +y = {Nat.sub(Nat.add(n, g), 1n+p) : Nat}
      T.lin(T.Claim{T.V{3n}, T.V{1n}},
        [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{3n}}, T.Plus{T.V{0n}, T.V{2n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{2n}, T.V{1n}}],
        [n, p, g, y], (A.le_of_eq(Nat.add(1n+p, y), Nat.add(n, g), A.add_sub_of_le(1n+p, Nat.add(n, g), ce)), (np, (lo, Unit{}))), {==})
    case False{}:
      +y = {Nat.sub(Nat.add(n, g), 1n+p) : Nat}
      %Equal.sym(Nat, y, 0n, S.sub_none(Nat.add(n, g), 1n+p, ce)) : T.Le(_, p)
      A.zero_le(p)

def five_none(+w: Nat, +g: Nat, +cl: Clear(w, g), +five: M.Yes(S.is_five(w))) -> {0n == g : Nat}:
  %five : {S.left_part(_, g) == g : Nat}
  cl

# No item came and five wait: they waited before, so nothing was owed.
def low_full(+n: Nat, +p: Nat, +g: Nat, +w: Nat, +v: Nat, +np: T.Le(n, p), +cl: Clear(w, g), +le: T.Le(v, w), +five: M.Yes(S.is_five(v))) -> T.Le(Nat.add(n, g), p):
  %five_none(w, g, cl, A.le_trans(5n, v, w, five, le)) : T.Le(Nat.add(n, _), p)
  %Equal.sym(Nat, Nat.add(n, 0n), n, A.add_zero(n)) : T.Le(_, p)
  np

def low_five(five: Bool, +n: Nat, +p: Nat, +g: Nat, +w: Nat, +v: Nat, +fe: {S.is_five(v) == five : Bool}, +np: T.Le(n, p), +cl: Clear(w, g), +le: T.Le(v, w),
  +kept: M.Yes(Nat.is_le(S.owed(five, R.Rate{n, p}, False{}, g), p))) -> T.Le(Nat.add(n, g), p):
  match five:
    case True{}:
      low_full(n, p, g, w, v, np, cl, le, fe)
    case False{}:
      kept

# came: this tick. v: the items that wait after it.
def low_debt(came: Bool, +n: Nat, +p: Nat, +g: Nat, +w: Nat, +v: Nat, +np: T.Le(n, p), +lo: T.Le(g, p), +cl: Clear(w, g), +le: T.Le(v, Nat.add(M.ones(came), w)),
  +kept: M.Yes(Nat.is_le(S.owed(S.is_five(v), R.Rate{n, p}, came, g), p))) -> T.Le(debt(n, p, came, g), p):
  match came:
    case True{}:
      low_came(n, p, g, np, lo, Nat.is_le(1n+p, Nat.add(n, g)), {==})
    case False{}:
      low_five(S.is_five(v), n, p, g, w, v, {==}, np, cl, le, kept)

# ---- One tick of the short machine ----

def waits1(u: W.U) -> Nat:
  match u:
    case W.U{z, order, l1, l2, clock, warm, fault}:
      l1

def waits2(u: W.U) -> Nat:
  match u:
    case W.U{z, order, l1, l2, clock, warm, fault}:
      l2

# The state with backlogs in parts.
def up_u(+p1: Nat, +g1: Nat, +p2: Nat, +g2: Nat, u: W.U) -> W.U:
  match u:
    case W.U{z, order, l1, l2, clock, warm, fault}:
      W.U{z, order, Nat.add(Nat.mul(l1, 1n+p1), g1), Nat.add(Nat.mul(l2, 1n+p2), g2), clock, warm, fault}

def up_tk(+p1: Nat, +g1: Nat, +p2: Nat, +g2: Nat, k: W.Tk) -> W.Tk:
  match k:
    case W.Tk{u, sold, coal, sand}:
      W.Tk{up_u(p1, g1, p2, g2, u), sold, coal, sand}

# What feeds 1 and 2 of a state hold after the feeds' turn; the rest of the tick keeps it.
def end_up(st: W.St, +n1: Nat, +p1: Nat, +c1: Bool, +g1: Nat, +w1: Nat, +n2: Nat, +p2: Nat, +c2: Bool, +g2: Nat, +w2: Nat, +a: Nat, +s: Nat, +now: Nat, +fault: Bool) ->
    {W.mt3(st, Nat.add(Nat.mul(w1, 1n+p1), later(n1, p1, c1, g1, w1)), Nat.add(Nat.mul(w2, 1n+p2), later(n2, p2, c2, g2, w2)), a, s, now, fault) ==
      up_tk(p1, later(n1, p1, c1, g1, waits1(W.u_of(W.mt3(st, w1, w2, a, s, now, fault)))), p2, later(n2, p2, c2, g2, waits2(W.u_of(W.mt3(st, w1, w2, a, s, now, fault)))),
        W.mt3(st, w1, w2, a, s, now, fault)) : W.Tk}:
  match st:
    case W.St{z, done, todo, sold, lost}:
      {==}

# The state after a tick of arrivals, with the backlogs in parts.
def own(+n1: Nat, +p1: Nat, +c1: Bool, +g1: Nat, +n2: Nat, +p2: Nat, +c2: Bool, +g2: Nat, +k: W.Tk) -> W.Tk:
  up_tk(p1, later(n1, p1, c1, g1, waits1(W.u_of(k))), p2, later(n2, p2, c2, g2, waits2(W.u_of(k))), k)

def mid2(f2: W.Fd, +n1: Nat, +p1: Nat, +c1: Bool, +g1: Nat, +n2: Nat, +p2: Nat, +c2: Bool, +g2: Nat, +w1: Nat, +ca: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: W.Pos, +lo1: U32, +i1: Nat, +lo2: U32, +b3: W.Pos, +lo3: U32, +i3: Nat, +i5: Nat, +i6: Nat, +ks: +List<W.Which>, +g: U32, +fu: U32, +t: B.Tick, +now: Nat, +fault: Bool) ->
    {W.mt2(up_fd(p2, later(n2, p2, c2, g2, level(f2)), f2), Nat.add(Nat.mul(w1, 1n+p1), later(n1, p1, c1, g1, w1)), ca, a, s, m, pr, tn, b1, lo1, i1, lo2, b3, lo3, i3, i5, i6, ks, g, fu, t, now, fault) ==
      own(n1, p1, c1, g1, n2, p2, c2, g2, W.mt2(f2, w1, ca, a, s, m, pr, tn, b1, lo1, i1, lo2, b3, lo3, i3, i5, i6, ks, g, fu, t, now, fault)) : W.Tk}:
  match f2:
    case W.Fd{+w2, +count, +b2, +i2, +todo}:
      end_up(W.mrun(32n, ks, g, fu, t, W.St{W.Z{a, s, m, pr, tn, b1, lo1, i1, b2, lo2, i2, b3, lo3, i3, i5, i6}, Nil{}, todo, 0n, False{}}), n1, p1, c1, g1, w1, n2, p2, c2, g2, w2, ca, count, now, fault)

def mid1(f1: W.Fd, +n1: Nat, +p1: Nat, +c1: Bool, +g1: Nat, +n2: Nat, +p2: Nat, +c2: Bool, +g2: Nat, +lo: T.Le(g2, p2), +low: I.covers(debt(n2, p2, c2, g2), p2), +w2: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +b2: W.Pos, +lo2: U32, +i2: Nat, +b3: W.Pos, +lo3: U32, +i3: Nat, +i5: Nat, +i6: Nat, +ks: +List<W.Which>, +g: U32, +fu: U32, +t: B.Tick, +now: Nat, +fault: Bool) ->
    {W.mt1(up_fd(p1, later(n1, p1, c1, g1, level(f1)), f1), a, s, m, pr, tn, lo1, b2, lo2, i2, b3, lo3, i3, i5, i6, ks, g, fu, R.Rate{pay(n2, p2, c2, g2), p2}, Nat.add(Nat.mul(w2, 1n+p2), g2), t, now, fault) ==
      own(n1, p1, c1, g1, n2, p2, c2, g2, W.mt1(f1, a, s, m, pr, tn, lo1, b2, lo2, i2, b3, lo3, i3, i5, i6, ks, g, fu, R.Rate{M.ones(c2), 0n}, w2, t, now, fault)) : W.Tk}:
  match f1:
    case W.Fd{+w1, +ca, +b1, +i1, +todo}:
      +open = {U32.is_le(M.gap(), lo2) : Bool}
      +f = {W.mfill(2n, open, M.ones(c2), 1n, w2, b2, i2, todo) : W.Fd}
      %Equal.sym(W.Fd, W.mfill(2n, open, pay(n2, p2, c2, g2), 1n+p2, Nat.add(Nat.mul(w2, 1n+p2), g2), b2, i2, todo), up_fd(p2, later(n2, p2, c2, g2, level(f)), f),
        fill_up_same(n2, p2, c2, g2, lo, low, 2n, open, w2, b2, i2, todo)) :
        {W.mt2(_, Nat.add(Nat.mul(w1, 1n+p1), later(n1, p1, c1, g1, w1)), ca, a, s, m, pr, tn, b1, lo1, i1, lo2, b3, lo3, i3, i5, i6, ks, g, fu, t, now, fault) == own(n1, p1, c1, g1, n2, p2, c2, g2, W.mt2(f, w1, ca, a, s, m, pr, tn, b1, lo1, i1, lo2, b3, lo3, i3, i5, i6, ks, g, fu, t, now, fault)) : W.Tk}
      mid2(f, n1, p1, c1, g1, n2, p2, c2, g2, w1, ca, a, s, m, pr, tn, b1, lo1, i1, lo2, b3, lo3, i3, i5, i6, ks, g, fu, t, now, fault)

# A tick with one item or none at each inlet, w items waiting there, is a tick
# at the rates pay with the backlogs in parts.
def tick_up(u: W.U, +n1: Nat, +p1: Nat, +c1: Bool, +g1: Nat, +n2: Nat, +p2: Nat, +c2: Bool, +g2: Nat, +lo1: T.Le(g1, p1), +low1: I.covers(debt(n1, p1, c1, g1), p1), +lo2: T.Le(g2, p2), +low2: I.covers(debt(n2, p2, c2, g2), p2),
  +ks: +List<W.Which>, +g: U32, +fu: U32) ->
    {W.mtick(ks, g, fu, R.Rate{pay(n1, p1, c1, g1), p1}, R.Rate{pay(n2, p2, c2, g2), p2}, up_u(p1, g1, p2, g2, u)) ==
      own(n1, p1, c1, g1, n2, p2, c2, g2, W.mtick(ks, g, fu, R.Rate{M.ones(c1), 0n}, R.Rate{M.ones(c2), 0n}, u)) : W.Tk}:
  match u:
    case W.U{z, +order, +w1, +w2, +clock, +warm, +fault}:
      match z:
        case W.Z{+a, +s, +m, +pr, +tn, +b1, +l1, +i1, +b2, +l2, +i2, +b3, +l3, +i3, +i5, +i6}:
          +open = {U32.is_le(M.gap(), l1) : Bool}
          +f = {W.mfill(1n, open, M.ones(c1), 1n, w1, b1, i1, order) : W.Fd}
          +t = {B.tick_of(B.later(clock), warm) : B.Tick}
          %Equal.sym(W.Fd, W.mfill(1n, open, pay(n1, p1, c1, g1), 1n+p1, Nat.add(Nat.mul(w1, 1n+p1), g1), b1, i1, order), up_fd(p1, later(n1, p1, c1, g1, level(f)), f),
            fill_up_same(n1, p1, c1, g1, lo1, low1, 1n, open, w1, b1, i1, order)) :
            {W.mt1(_, a, s, m, pr, tn, l1, b2, l2, i2, b3, l3, i3, i5, i6, ks, g, fu, R.Rate{pay(n2, p2, c2, g2), p2}, Nat.add(Nat.mul(w2, 1n+p2), g2), t, B.later(clock), fault) ==
              own(n1, p1, c1, g1, n2, p2, c2, g2, W.mt1(f, a, s, m, pr, tn, l1, b2, l2, i2, b3, l3, i3, i5, i6, ks, g, fu, R.Rate{M.ones(c2), 0n}, w2, t, B.later(clock), fault)) : W.Tk}
          mid1(f, n1, p1, c1, g1, n2, p2, c2, g2, lo2, low2, w2, a, s, m, pr, tn, l1, b2, l2, i2, b3, l3, i3, i5, i6, ks, g, fu, t, B.later(clock), fault)

# ---- What waits after a tick ----

def keeps1(st: W.St, +w1: Nat, +w2: Nat, +a: Nat, +s: Nat, +now: Nat, +fault: Bool) -> {waits1(W.u_of(W.mt3(st, w1, w2, a, s, now, fault))) == w1 : Nat}:
  match st:
    case W.St{z, done, todo, sold, lost}:
      {==}

def keeps2(st: W.St, +w1: Nat, +w2: Nat, +a: Nat, +s: Nat, +now: Nat, +fault: Bool) -> {waits2(W.u_of(W.mt3(st, w1, w2, a, s, now, fault))) == w2 : Nat}:
  match st:
    case W.St{z, done, todo, sold, lost}:
      {==}

def mid2_w1(f2: W.Fd, +w1: Nat, +ca: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: W.Pos, +lo1: U32, +i1: Nat, +lo2: U32, +b3: W.Pos, +lo3: U32, +i3: Nat, +i5: Nat, +i6: Nat, +ks: +List<W.Which>, +g: U32, +fu: U32, +t: B.Tick, +now: Nat, +fault: Bool) -> {waits1(W.u_of(W.mt2(f2, w1, ca, a, s, m, pr, tn, b1, lo1, i1, lo2, b3, lo3, i3, i5, i6, ks, g, fu, t, now, fault))) == w1 : Nat}:
  match f2:
    case W.Fd{+w2, +count, +b2, +i2, +todo}:
      keeps1(W.mrun(32n, ks, g, fu, t, W.St{W.Z{a, s, m, pr, tn, b1, lo1, i1, b2, lo2, i2, b3, lo3, i3, i5, i6}, Nil{}, todo, 0n, False{}}), w1, w2, ca, count, now, fault)

def mid2_w2(f2: W.Fd, +w1: Nat, +ca: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: W.Pos, +lo1: U32, +i1: Nat, +lo2: U32, +b3: W.Pos, +lo3: U32, +i3: Nat, +i5: Nat, +i6: Nat, +ks: +List<W.Which>, +g: U32, +fu: U32, +t: B.Tick, +now: Nat, +fault: Bool) -> {waits2(W.u_of(W.mt2(f2, w1, ca, a, s, m, pr, tn, b1, lo1, i1, lo2, b3, lo3, i3, i5, i6, ks, g, fu, t, now, fault))) == level(f2) : Nat}:
  match f2:
    case W.Fd{+w2, +count, +b2, +i2, +todo}:
      keeps2(W.mrun(32n, ks, g, fu, t, W.St{W.Z{a, s, m, pr, tn, b1, lo1, i1, b2, lo2, i2, b3, lo3, i3, i5, i6}, Nil{}, todo, 0n, False{}}), w1, w2, ca, count, now, fault)

def mid1_w1(f1: W.Fd, +c2: Bool, +w2: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +b2: W.Pos, +lo2: U32, +i2: Nat, +b3: W.Pos, +lo3: U32, +i3: Nat, +i5: Nat, +i6: Nat, +ks: +List<W.Which>, +g: U32, +fu: U32, +t: B.Tick, +now: Nat, +fault: Bool) -> {waits1(W.u_of(W.mt1(f1, a, s, m, pr, tn, lo1, b2, lo2, i2, b3, lo3, i3, i5, i6, ks, g, fu, R.Rate{M.ones(c2), 0n}, w2, t, now, fault))) == level(f1) : Nat}:
  match f1:
    case W.Fd{+w1, +ca, +b1, +i1, +todo}:
      mid2_w1(W.mfill(2n, U32.is_le(M.gap(), lo2), M.ones(c2), 1n, w2, b2, i2, todo), w1, ca, a, s, m, pr, tn, b1, lo1, i1, lo2, b3, lo3, i3, i5, i6, ks, g, fu, t, now, fault)

def mid1_w2(f1: W.Fd, +c2: Bool, +w2: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +b2: W.Pos, +lo2: U32, +i2: Nat, +b3: W.Pos, +lo3: U32, +i3: Nat, +i5: Nat, +i6: Nat, +ks: +List<W.Which>, +g: U32, +fu: U32, +t: B.Tick, +now: Nat, +fault: Bool) -> T.Le(waits2(W.u_of(W.mt1(f1, a, s, m, pr, tn, lo1, b2, lo2, i2, b3, lo3, i3, i5, i6, ks, g, fu, R.Rate{M.ones(c2), 0n}, w2, t, now, fault))), Nat.add(M.ones(c2), w2)):
  match f1:
    case W.Fd{+w1, +ca, +b1, +i1, +todo}:
      +open = {U32.is_le(M.gap(), lo2) : Bool}
      +f = {W.mfill(2n, open, M.ones(c2), 1n, w2, b2, i2, todo) : W.Fd}
      %Equal.sym(Nat, waits2(W.u_of(W.mt2(f, w1, ca, a, s, m, pr, tn, b1, lo1, i1, lo2, b3, lo3, i3, i5, i6, ks, g, fu, t, now, fault))), level(f), mid2_w2(f, w1, ca, a, s, m, pr, tn, b1, lo1, i1, lo2, b3, lo3, i3, i5, i6, ks, g, fu, t, now, fault)) : T.Le(_, Nat.add(M.ones(c2), w2))
      fill_least(2n, open, c2, w2, b2, i2, todo)

def least1(u: W.U, +c1: Bool, +c2: Bool, +ks: +List<W.Which>, +g: U32, +fu: U32) ->
    T.Le(waits1(W.u_of(W.mtick(ks, g, fu, R.Rate{M.ones(c1), 0n}, R.Rate{M.ones(c2), 0n}, u))), Nat.add(M.ones(c1), waits1(u))):
  match u:
    case W.U{z, +order, +w1, +w2, +clock, +warm, +fault}:
      match z:
        case W.Z{+a, +s, +m, +pr, +tn, +b1, +l1, +i1, +b2, +l2, +i2, +b3, +l3, +i3, +i5, +i6}:
          +open = {U32.is_le(M.gap(), l1) : Bool}
          +f = {W.mfill(1n, open, M.ones(c1), 1n, w1, b1, i1, order) : W.Fd}
          +t = {B.tick_of(B.later(clock), warm) : B.Tick}
          %Equal.sym(Nat, waits1(W.u_of(W.mt1(f, a, s, m, pr, tn, l1, b2, l2, i2, b3, l3, i3, i5, i6, ks, g, fu, R.Rate{M.ones(c2), 0n}, w2, t, B.later(clock), fault))), level(f),
            mid1_w1(f, c2, w2, a, s, m, pr, tn, l1, b2, l2, i2, b3, l3, i3, i5, i6, ks, g, fu, t, B.later(clock), fault)) : T.Le(_, Nat.add(M.ones(c1), w1))
          fill_least(1n, open, c1, w1, b1, i1, order)

def least2(u: W.U, +c1: Bool, +c2: Bool, +ks: +List<W.Which>, +g: U32, +fu: U32) ->
    T.Le(waits2(W.u_of(W.mtick(ks, g, fu, R.Rate{M.ones(c1), 0n}, R.Rate{M.ones(c2), 0n}, u))), Nat.add(M.ones(c2), waits2(u))):
  match u:
    case W.U{z, +order, +w1, +w2, +clock, +warm, +fault}:
      match z:
        case W.Z{+a, +s, +m, +pr, +tn, +b1, +l1, +i1, +b2, +l2, +i2, +b3, +l3, +i3, +i5, +i6}:
          mid1_w2(W.mfill(1n, U32.is_le(M.gap(), l1), M.ones(c1), 1n, w1, b1, i1, order), c2, w2, a, s, m, pr, tn, l1, b2, l2, i2, b3, l3, i3, i5, i6, ks, g, fu,
            B.tick_of(B.later(clock), warm), B.later(clock), fault)

# ---- The model under arrivals is the short machine ----

def site(+t: M.Timing, +ks: +List<W.Which>, +r1: R.Rate, +r2: R.Rate) -> B.Plant:
  B.Plant{W.parts(W.gain_of(t), W.full_of(t), W.ways(ks)), W.feeds2(r1, r2)}

def came1(h: S.Haul) -> Bool:
  S.head_bool(S.brings_of(h))

def came2(h: S.Haul) -> Bool:
  S.head_bool(S.tail_bool(S.brings_of(h)))

def run_of(+t: M.Timing, +ks: +List<W.Which>, +h: S.Haul, +u: W.U) -> W.Run:
  W.Run{W.Env{ks, W.gain_of(t), W.full_of(t), R.Rate{M.ones(came1(h)), 0n}, R.Rate{M.ones(came2(h)), 0n}}, u}

def ticked(+t: M.Timing, +ks: +List<W.Which>, +h: S.Haul, +u: W.U) -> W.Tk:
  W.mtick(ks, W.gain_of(t), W.full_of(t), R.Rate{M.ones(came1(h)), 0n}, R.Rate{M.ones(came2(h)), 0n}, u)

def next(+t: M.Timing, +ks: +List<W.Which>, +h: S.Haul, +u: W.U) -> W.U:
  W.u_of(ticked(t, ks, h, u))

def fed_is(+t: M.Timing, +ks: +List<W.Which>, +r1: R.Rate, +r2: R.Rate, h: S.Haul, +u: W.U) -> {S.fed(site(t, ks, r1, r2), h, W.state(u)) == W.emb(run_of(t, ks, h, u)) : B.Live}:
  match h:
    case S.Haul{bs}:
      {==}

def after_is(+t: M.Timing, +ks: +List<W.Which>, +r1: R.Rate, +r2: R.Rate, +h: S.Haul, +u: W.U) -> {S.after(site(t, ks, r1, r2), h, W.state(u)) == W.state(next(t, ks, h, u)) : B.State}:
  %Equal.sym(B.Live, S.fed(site(t, ks, r1, r2), h, W.state(u)), W.emb(run_of(t, ks, h, u)), fed_is(t, ks, r1, r2, h, u)) : {B.live_state(B.step(_)) == W.state(next(t, ks, h, u)) : B.State}
  %Equal.sym(B.Live, B.step(W.emb(run_of(t, ks, h, u))), W.emb(W.mstep(run_of(t, ks, h, u))), W.step_eq(run_of(t, ks, h, u))) : {B.live_state(_) == W.state(next(t, ks, h, u)) : B.State}
  {==}

# The smelter's clock.
def hand(u: W.U) -> T.Dial:
  match u:
    case W.U{W.Z{a, s, m, pr, tn, b1, lo1, i1, b2, lo2, i2, b3, lo3, i3, i5, i6}, order, l1, l2, clock, warm, fault}:
      T.Dial{fault, [pr]}

def hand_is(+e: W.Env, u: W.U) -> {W.mdial(W.Run{e, u}) == hand(u) : T.Dial}:
  match u:
    case W.U{W.Z{a, s, m, pr, tn, b1, lo1, i1, b2, lo2, i2, b3, lo3, i3, i5, i6}, order, l1, l2, clock, warm, fault}:
      {==}

def hand_up(+p1: Nat, +g1: Nat, +p2: Nat, +g2: Nat, u: W.U) -> {hand(up_u(p1, g1, p2, g2, u)) == hand(u) : T.Dial}:
  match u:
    case W.U{W.Z{a, s, m, pr, tn, b1, lo1, i1, b2, lo2, i2, b3, lo3, i3, i5, i6}, order, l1, l2, clock, warm, fault}:
      {==}

def size_up(+p1: Nat, +g1: Nat, +p2: Nat, +g2: Nat, u: W.U) -> {W.usz(up_u(p1, g1, p2, g2, u)) == W.usz(u) : Nat}:
  match u:
    case W.U{W.Z{a, s, m, pr, tn, b1, lo1, i1, b2, lo2, i2, b3, lo3, i3, i5, i6}, order, l1, l2, clock, warm, fault}:
      {==}

def works(+t: M.Timing, +u: W.U, +v: W.U) -> Nat:
  T.between(t, hand(u), hand(v))

def labour_out(x: B.Live) -> Nat:
  T.work_on(~B.Live, ~B.step, ~L.dial, x)

def dial_is(+x: W.Run) -> {labour_out(W.emb(x)) == T.between(M.Float{}, W.mdial(x), W.mdial(W.mstep(x))) : Nat}:
  W.lab_eq_F(x)

def work_is(+ks: +List<W.Which>, +r1: R.Rate, +r2: R.Rate, +h: S.Haul, +u: W.U) ->
    {labour_out(S.fed(site(M.Float{}, ks, r1, r2), h, W.state(u))) == works(M.Float{}, u, next(M.Float{}, ks, h, u)) : Nat}:
  +x = {run_of(M.Float{}, ks, h, u) : W.Run}
  +e = {W.Env{ks, W.gain_of(M.Float{}), W.full_of(M.Float{}), R.Rate{M.ones(came1(h)), 0n}, R.Rate{M.ones(came2(h)), 0n}} : W.Env}
  %Equal.sym(B.Live, S.fed(site(M.Float{}, ks, r1, r2), h, W.state(u)), W.emb(x), fed_is(M.Float{}, ks, r1, r2, h, u)) :
    {labour_out(_) == works(M.Float{}, u, next(M.Float{}, ks, h, u)) : Nat}
  %Equal.sym(Nat, labour_out(W.emb(x)), T.between(M.Float{}, W.mdial(x), W.mdial(W.mstep(x))), dial_is(x)) : {_ == works(M.Float{}, u, next(M.Float{}, ks, h, u)) : Nat}
  %Equal.sym(T.Dial, W.mdial(W.Run{e, u}), hand(u), hand_is(e, u)) :
    {T.between(M.Float{}, _, W.mdial(W.Run{e, next(M.Float{}, ks, h, u)})) == works(M.Float{}, u, next(M.Float{}, ks, h, u)) : Nat}
  %Equal.sym(T.Dial, W.mdial(W.Run{e, next(M.Float{}, ks, h, u)}), hand(next(M.Float{}, ks, h, u)), hand_is(e, next(M.Float{}, ks, h, u))) :
    {T.between(M.Float{}, hand(u), _) == works(M.Float{}, u, next(M.Float{}, ks, h, u)) : Nat}
  {==}

def sold_is(+ks: +List<W.Which>, +r1: R.Rate, +r2: R.Rate, +h: S.Haul, +u: W.U) ->
    {B.silicon(S.fed(site(M.Nominal{}, ks, r1, r2), h, W.state(u))) == W.dv(ticked(M.Nominal{}, ks, h, u)) : Nat}:
  %Equal.sym(B.Live, S.fed(site(M.Nominal{}, ks, r1, r2), h, W.state(u)), W.emb(run_of(M.Nominal{}, ks, h, u)), fed_is(M.Nominal{}, ks, r1, r2, h, u)) :
    {B.silicon(_) == W.dv(ticked(M.Nominal{}, ks, h, u)) : Nat}
  W.sil_eq(ks, W.gain_of(M.Nominal{}), W.full_of(M.Nominal{}), R.Rate{M.ones(came1(h)), 0n}, R.Rate{M.ones(came2(h)), 0n}, u)

# ---- The invariant along the arrivals ----

# One inlet: its debt is less than an item, none if five wait, and the arrivals
# to come keep the guarantee.
def Line(+n: Nat, +p: Nat, +g: Nat, +w: Nat, +log: +List<S.Seen>) -> Data:
  M.Both(T.Le(g, p), M.Both(Clear(w, g), M.Yes(S.settles(log, R.Rate{n, p}, g))))

def Held(+t: M.Timing, +kd: Nat, +md: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +ks: +List<W.Which>, +r1: R.Rate, +r2: R.Rate, +w: +List<S.Haul>, +u: W.U, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat) -> Data:
  M.Both(W.Inv(t, md, 1n+p1, 1n+p2, cc, sg, rc, up_u(p1, g1, p2, g2, u)),
    M.Both(Line(n1, p1, g1, waits1(u), S.seen(w, 0n, site(t, ks, r1, r2), W.state(u))),
      Line(n2, p2, g2, waits2(u), S.seen(w, 1n, site(t, ks, r1, r2), W.state(u)))))

# The books of one tick from u to v that sold d.
def Paid(+t: M.Timing, +kd: Nat, +md: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +cc2: Nat, +sg2: Nat, +rc2: Nat, +u: W.U, +v: W.U, +d: Nat) -> Data:
  M.Both(T.Le(Nat.add(Nat.add(kd, rc), Nat.mul(md, sg2)), Nat.add(Nat.add(Nat.mul(md, works(t, u, v)), Nat.mul(md, sg)), rc2)),
    W.SlT(t, works(t, u, v), W.usz(u), W.usz(v), cc, cc2, d))

def Ahead(+t: M.Timing, +kd: Nat, +md: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +ks: +List<W.Which>, +r1: R.Rate, +r2: R.Rate, +w: +List<S.Haul>, +u: W.U, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat) -> Data:
  match w:
    case Nil{}:
      M.Both(T.Le(1n+rc, md), T.Le(W.usz(u), 1n))
    case Con{+h, +rest}:
      Sigma<&2, &2, Nat, cc2 => Sigma<&2, &2, Nat, sg2 => Sigma<&2, &2, Nat, rc2 =>
        M.Both(Held(t, kd, md, n1, p1, n2, p2, ks, r1, r2, rest, next(t, ks, h, u), later(n1, p1, came1(h), g1, waits1(next(t, ks, h, u))), later(n2, p2, came2(h), g2, waits2(next(t, ks, h, u))), cc2, sg2, rc2),
          Paid(t, kd, md, cc, sg, rc, cc2, sg2, rc2, u, next(t, ks, h, u), W.dv(ticked(t, ks, h, u))))>>>

# FourRuns.Post for the state in parts, told of the state with whole items.
def Done(+t: M.Timing, +kd: Nat, +md: Nat, +p1: Nat, +x1: Nat, +p2: Nat, +x2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: W.U, +k: W.Tk) -> Data:
  Sigma<&2, &2, Nat, cc2 => Sigma<&2, &2, Nat, sg2 => Sigma<&2, &2, Nat, rc2 =>
    M.Both(W.Inv(t, md, 1n+p1, 1n+p2, cc2, sg2, rc2, up_u(p1, x1, p2, x2, W.u_of(k))), Paid(t, kd, md, cc, sg, rc, cc2, sg2, rc2, u, W.u_of(k), W.dv(k)))>>>

def fault_up(+p1: Nat, +g1: Nat, +p2: Nat, +g2: Nat, v: W.U) -> {W.fault_of(up_u(p1, g1, p2, g2, v)) == W.fault_of(v) : Bool}:
  match v:
    case W.U{z, order, l1, l2, clock, warm, fault}:
      {==}

def works_up(+t: M.Timing, +ks: +List<W.Which>, +R1: R.Rate, +R2: R.Rate, +p1: Nat, +g1: Nat, +p2: Nat, +g2: Nat, +x1: Nat, +x2: Nat, +u: W.U, +v: W.U) ->
    {W.mw(t, ks, R1, R2, up_u(p1, g1, p2, g2, u), up_u(p1, x1, p2, x2, v)) == works(t, u, v) : Nat}:
  +e = {W.Env{ks, W.gain_of(t), W.full_of(t), R1, R2} : W.Env}
  +a = {up_u(p1, g1, p2, g2, u) : W.U}
  +b = {up_u(p1, x1, p2, x2, v) : W.U}
  %Equal.sym(T.Dial, W.mdial(W.Run{e, a}), hand(a), hand_is(e, a)) : {T.between(t, _, W.mdial(W.Run{e, b})) == works(t, u, v) : Nat}
  %Equal.sym(T.Dial, W.mdial(W.Run{e, b}), hand(b), hand_is(e, b)) : {T.between(t, hand(a), _) == works(t, u, v) : Nat}
  %Equal.sym(T.Dial, hand(a), hand(u), hand_up(p1, g1, p2, g2, u)) : {T.between(t, _, hand(b)) == works(t, u, v) : Nat}
  %Equal.sym(T.Dial, hand(b), hand(v), hand_up(p1, x1, p2, x2, v)) : {T.between(t, hand(u), _) == works(t, u, v) : Nat}
  {==}

def done_of(k: W.Tk, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<W.Which>, +q1: Nat, +p1: Nat, +g1: Nat, +x1: Nat, +q2: Nat, +p2: Nat, +g2: Nat, +x2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: W.U,
  +post: W.Post(t, kd, md, ks, R.Rate{q1, p1}, R.Rate{q2, p2}, cc, sg, rc, up_u(p1, g1, p2, g2, u), up_tk(p1, x1, p2, x2, k))) -> Done(t, kd, md, p1, x1, p2, x2, cc, sg, rc, u, k):
  match k:
    case W.Tk{+v, +sold, coal, sand}:
      (+cc2, +w0) = post
      (+sg2, +w1) = w0
      (+rc2, +w2) = w1
      (+inv, +w3) = w2
      (+acc, +slt) = w3
      +a = {up_u(p1, g1, p2, g2, u) : W.U}
      +b = {up_u(p1, x1, p2, x2, v) : W.U}
      +e = {works_up(t, ks, R.Rate{q1, p1}, R.Rate{q2, p2}, p1, g1, p2, g2, x1, x2, u, v) : {W.mw(t, ks, R.Rate{q1, p1}, R.Rate{q2, p2}, a, b) == works(t, u, v) : Nat}}
      (cc2, (sg2, (rc2, (inv,
        ((%e : T.Le(Nat.add(Nat.add(kd, rc), Nat.mul(md, sg2)), Nat.add(Nat.add(Nat.mul(md, _), Nat.mul(md, sg)), rc2)); acc),
         (%e : W.SlT(t, _, W.usz(u), W.usz(v), cc, cc2, M.deliver(W.fault_of(v), sold));
          %size_up(p1, g1, p2, g2, u) : W.SlT(t, W.mw(t, ks, R.Rate{q1, p1}, R.Rate{q2, p2}, a, b), _, W.usz(v), cc, cc2, M.deliver(W.fault_of(v), sold));
          %size_up(p1, x1, p2, x2, v) : W.SlT(t, W.mw(t, ks, R.Rate{q1, p1}, R.Rate{q2, p2}, a, b), W.usz(a), _, cc, cc2, M.deliver(W.fault_of(v), sold));
          %fault_up(p1, x1, p2, x2, v) : W.SlT(t, W.mw(t, ks, R.Rate{q1, p1}, R.Rate{q2, p2}, a, b), W.usz(a), W.usz(b), cc, cc2, M.deliver(_, sold));
          slt))))))

# More supply is supply enough.
def more_supply(+kd: Nat, +md: Nat, +by: Nat, +n: Nat, +p: Nat, +q: Nat, +le: T.Le(n, q), +sup: T.Le(Nat.mul(kd, 1n+p), Nat.mul(by, Nat.mul(md, n)))) ->
    T.Le(Nat.mul(kd, 1n+p), Nat.mul(by, Nat.mul(md, q))):
  A.le_trans(Nat.mul(kd, 1n+p), Nat.mul(by, Nat.mul(md, n)), Nat.mul(by, Nat.mul(md, q)), sup, A.mul_le_mul_l(by, Nat.mul(md, n), Nat.mul(md, q), A.mul_le_mul_l(md, n, q, le)))

# What stays true of all ticks: the supply is enough, the outlet belt is a neighbour.
def Terms(+t: M.Timing, +kd: Nat, +md: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +ks: +List<W.Which>, +r1: R.Rate, +r2: R.Rate) -> Data:
  M.Both(M.Yes(W.has3(ks)), M.Both(T.Le(Nat.mul(kd, 1n+p1), Nat.mul(40n, Nat.mul(md, n1))), M.Both(T.Le(Nat.mul(kd, 1n+p2), Nat.mul(20n, Nat.mul(md, n2))),
    M.Both(T.Le(1n, md), M.Both(T.Le(kd, md), M.Both(T.Le(n1, p1), T.Le(n2, p2)))))))

def nth0(bs: +List<Bool>) -> {S.nth_bool(bs, 0n) == S.head_bool(bs) : Bool}:
  match bs:
    case Nil{}:
      {==}
    case Con{b, r}:
      {==}

def nth1(bs: +List<Bool>) -> {S.nth_bool(bs, 1n) == S.head_bool(S.tail_bool(bs)) : Bool}:
  match bs:
    case Nil{}:
      {==}
    case Con{b, r}:
      nth0(r)

def level0(v: W.U) -> {S.nth_nat(S.levels_of(W.state(v)), 0n) == waits1(v) : Nat}:
  match v:
    case W.U{z, order, l1, l2, clock, warm, fault}:
      {==}

def level1(v: W.U) -> {S.nth_nat(S.levels_of(W.state(v)), 1n) == waits2(v) : Nat}:
  match v:
    case W.U{z, order, l1, l2, clock, warm, fault}:
      {==}

# What the guarantee says of this tick and of those after it.
def Kept(+n: Nat, +p: Nat, +came: Bool, +g: Nat, +v: Nat, +log: +List<S.Seen>) -> Data:
  M.Yes(Nat.is_le(later(n, p, came, g, v), p) && S.settles(log, R.Rate{n, p}, later(n, p, came, g, v)))

def kept1(+t: M.Timing, +ks: +List<W.Which>, +r1: R.Rate, +r2: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +u: W.U, +n: Nat, +p: Nat, +g: Nat,
  +y: M.Yes(S.settles(S.seen(h <> rest, 0n, site(t, ks, r1, r2), W.state(u)), R.Rate{n, p}, g))) ->
    Kept(n, p, came1(h), g, waits1(next(t, ks, h, u)), S.seen(rest, 0n, site(t, ks, r1, r2), W.state(next(t, ks, h, u)))):
  +m = {site(t, ks, r1, r2) : B.Plant}
  +v = {next(t, ks, h, u) : W.U}
  %nth0(S.brings_of(h)) : Kept(n, p, _, g, waits1(v), S.seen(rest, 0n, m, W.state(v)))
  %level0(v) : Kept(n, p, S.nth_bool(S.brings_of(h), 0n), g, _, S.seen(rest, 0n, m, W.state(v)))
  %after_is(t, ks, r1, r2, h, u) : Kept(n, p, S.nth_bool(S.brings_of(h), 0n), g, S.nth_nat(S.levels_of(_), 0n), S.seen(rest, 0n, m, _))
  y

def kept2(+t: M.Timing, +ks: +List<W.Which>, +r1: R.Rate, +r2: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +u: W.U, +n: Nat, +p: Nat, +g: Nat,
  +y: M.Yes(S.settles(S.seen(h <> rest, 1n, site(t, ks, r1, r2), W.state(u)), R.Rate{n, p}, g))) ->
    Kept(n, p, came2(h), g, waits2(next(t, ks, h, u)), S.seen(rest, 1n, site(t, ks, r1, r2), W.state(next(t, ks, h, u)))):
  +m = {site(t, ks, r1, r2) : B.Plant}
  +v = {next(t, ks, h, u) : W.U}
  %nth1(S.brings_of(h)) : Kept(n, p, _, g, waits2(v), S.seen(rest, 1n, m, W.state(v)))
  %level1(v) : Kept(n, p, S.nth_bool(S.brings_of(h), 1n), g, _, S.seen(rest, 1n, m, W.state(v)))
  %after_is(t, ks, r1, r2, h, u) : Kept(n, p, S.nth_bool(S.brings_of(h), 1n), g, S.nth_nat(S.levels_of(_), 1n), S.seen(rest, 1n, m, _))
  y

def kept_now(+n: Nat, +p: Nat, +came: Bool, +g: Nat, +v: Nat, +log: +List<S.Seen>, +k: Kept(n, p, came, g, v, log)) -> M.Yes(Nat.is_le(later(n, p, came, g, v), p)):
  M.left(Nat.is_le(later(n, p, came, g, v), p), S.settles(log, R.Rate{n, p}, later(n, p, came, g, v)), k)

def line_next(+n: Nat, +p: Nat, +came: Bool, +g: Nat, +v: Nat, +log: +List<S.Seen>, +k: Kept(n, p, came, g, v, log)) -> Line(n, p, later(n, p, came, g, v), v, log):
  (kept_now(n, p, came, g, v, log, k), (clear_later(S.is_five(v), R.Rate{n, p}, came, g),
    M.right(Nat.is_le(later(n, p, came, g, v), p), S.settles(log, R.Rate{n, p}, later(n, p, came, g, v)), k)))

def ahead_put(+t: M.Timing, +kd: Nat, +md: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +ks: +List<W.Which>, +r1: R.Rate, +r2: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +u: W.U, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat,
  +l1: Line(n1, p1, later(n1, p1, came1(h), g1, waits1(next(t, ks, h, u))), waits1(next(t, ks, h, u)), S.seen(rest, 0n, site(t, ks, r1, r2), W.state(next(t, ks, h, u)))),
  +l2: Line(n2, p2, later(n2, p2, came2(h), g2, waits2(next(t, ks, h, u))), waits2(next(t, ks, h, u)), S.seen(rest, 1n, site(t, ks, r1, r2), W.state(next(t, ks, h, u)))),
  +d: Done(t, kd, md, p1, later(n1, p1, came1(h), g1, waits1(next(t, ks, h, u))), p2, later(n2, p2, came2(h), g2, waits2(next(t, ks, h, u))), cc, sg, rc, u, ticked(t, ks, h, u))) ->
    Ahead(t, kd, md, n1, p1, n2, p2, ks, r1, r2, h <> rest, u, g1, g2, cc, sg, rc):
  (+cc2, +d0) = d
  (+sg2, +d1) = d0
  (+rc2, +d2) = d1
  (+inv, +paid) = d2
  (cc2, (sg2, (rc2, ((inv, (l1, l2)), paid))))

def ahead(w: +List<S.Haul>, +t: M.Timing, +kd: Nat, +md: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +ks: +List<W.Which>, +r1: R.Rate, +r2: R.Rate, +terms: Terms(t, kd, md, n1, p1, n2, p2, ks, r1, r2), +u: W.U, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +held: Held(t, kd, md, n1, p1, n2, p2, ks, r1, r2, w, u, g1, g2, cc, sg, rc)) ->
    Ahead(t, kd, md, n1, p1, n2, p2, ks, r1, r2, w, u, g1, g2, cc, sg, rc):
  match w:
    case Nil{}:
      (+inv, +lines) = held
      +v = {up_u(p1, g1, p2, g2, u) : W.U}
      (W.inv_rl(v, t, md, 1n+p1, 1n+p2, cc, sg, rc, inv),
        (%size_up(p1, g1, p2, g2, u) : T.Le(_, 1n); W.inv_sz(v, t, md, 1n+p1, 1n+p2, cc, sg, rc, inv)))
    case Con{+h, +rest}:
      (+h3, +t1) = terms
      (+sup1, +t2) = t1
      (+sup2, +t3) = t2
      (+md1, +t4) = t3
      (+kdmd, +t5) = t4
      (+np1, +np2) = t5
      (+inv, +lines) = held
      (+line1, +line2) = lines
      (+lo1, +a1) = line1
      (+cl1, +y1) = a1
      (+lo2, +a2) = line2
      (+cl2, +y2) = a2
      +c1 = {came1(h) : Bool}
      +c2 = {came2(h) : Bool}
      +g = {W.gain_of(t) : U32}
      +fu = {W.full_of(t) : U32}
      +v = {next(t, ks, h, u) : W.U}
      +m = {site(t, ks, r1, r2) : B.Plant}
      +k1 = {kept1(t, ks, r1, r2, h, rest, u, n1, p1, g1, y1) : Kept(n1, p1, c1, g1, waits1(v), S.seen(rest, 0n, m, W.state(v)))}
      +k2 = {kept2(t, ks, r1, r2, h, rest, u, n2, p2, g2, y2) : Kept(n2, p2, c2, g2, waits2(v), S.seen(rest, 1n, m, W.state(v)))}
      +low1 = {A.covers_of_le(debt(n1, p1, c1, g1), p1, low_debt(c1, n1, p1, g1, waits1(u), waits1(v), np1, lo1, cl1, least1(u, c1, c2, ks, g, fu),
        kept_now(n1, p1, c1, g1, waits1(v), S.seen(rest, 0n, m, W.state(v)), k1))) : I.covers(debt(n1, p1, c1, g1), p1)}
      +low2 = {A.covers_of_le(debt(n2, p2, c2, g2), p2, low_debt(c2, n2, p2, g2, waits2(u), waits2(v), np2, lo2, cl2, least2(u, c1, c2, ks, g, fu),
        kept_now(n2, p2, c2, g2, waits2(v), S.seen(rest, 1n, m, W.state(v)), k2))) : I.covers(debt(n2, p2, c2, g2), p2)}
      +q1 = {pay(n1, p1, c1, g1) : Nat}
      +q2 = {pay(n2, p2, c2, g2) : Nat}
      ahead_put(t, kd, md, n1, p1, n2, p2, ks, r1, r2, h, rest, u, g1, g2, cc, sg, rc, line_next(n1, p1, c1, g1, waits1(v), S.seen(rest, 0n, m, W.state(v)), k1),
        line_next(n2, p2, c2, g2, waits2(v), S.seen(rest, 1n, m, W.state(v)), k2),
        done_of(ticked(t, ks, h, u), t, kd, md, ks, q1, p1, g1, later(n1, p1, c1, g1, waits1(v)), q2, p2, g2, later(n2, p2, c2, g2, waits2(v)), cc, sg, rc, u,
          (%tick_up(u, n1, p1, c1, g1, n2, p2, c2, g2, lo1, low1, lo2, low2, ks, g, fu) : W.Post(t, kd, md, ks, R.Rate{q1, p1}, R.Rate{q2, p2}, cc, sg, rc, up_u(p1, g1, p2, g2, u), _);
           W.keep(t, kd, md, ks, R.Rate{q1, p1}, R.Rate{q2, p2}, cc, sg, rc, up_u(p1, g1, p2, g2, u), h3,
             more_supply(kd, md, 40n, n1, p1, q1, pay_least(n1, p1, c1, g1, lo1), sup1), more_supply(kd, md, 20n, n2, p2, q2, pay_least(n2, p2, c2, g2, lo2), sup2), md1, kdmd, inv))))

# ---- The work under Float ----

def work_all(+ks: +List<W.Which>, +r1: R.Rate, +r2: R.Rate, +w: +List<S.Haul>, +u: W.U) -> Nat:
  S.gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), w, site(M.Float{}, ks, r1, r2), W.state(u))

def work_con(+ks: +List<W.Which>, +r1: R.Rate, +r2: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +u: W.U) ->
    {work_all(ks, r1, r2, h <> rest, u) == Nat.add(works(M.Float{}, u, next(M.Float{}, ks, h, u)), work_all(ks, r1, r2, rest, next(M.Float{}, ks, h, u))) : Nat}:
  +m = {site(M.Float{}, ks, r1, r2) : B.Plant}
  +v = {next(M.Float{}, ks, h, u) : W.U}
  %work_is(ks, r1, r2, h, u) : {work_all(ks, r1, r2, h <> rest, u) == Nat.add(_, work_all(ks, r1, r2, rest, v)) : Nat}
  %after_is(M.Float{}, ks, r1, r2, h, u) :
    {work_all(ks, r1, r2, h <> rest, u) == Nat.add(labour_out(S.fed(m, h, W.state(u))), S.gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), rest, m, _)) : Nat}
  {==}

def mul_two(+m: Nat, +x: Nat, +a: Nat, +b: Nat, +e: {x == Nat.add(a, b) : Nat}) -> T.Le(Nat.add(Nat.mul(m, a), Nat.mul(m, b)), Nat.mul(m, x)):
  %Equal.sym(Nat, x, Nat.add(a, b), e) : T.Le(Nat.add(Nat.mul(m, a), Nat.mul(m, b)), Nat.mul(m, _))
  %A.mul_add(m, a, b) : T.Le(_, Nat.mul(m, Nat.add(a, b)))
  A.le_refl(Nat.mul(m, Nat.add(a, b)))

def mul_more(+kd: Nat, +t: Nat) -> T.Le(Nat.mul(kd, 1n+t), Nat.add(kd, Nat.mul(kd, t))):
  A.le_of_eq(Nat.mul(kd, 1n+t), Nat.add(kd, Nat.mul(kd, t)), A.mul_succ(kd, t))

# In any number of ticks the smelter falls behind by at most md sg + md.
def lag_work(w: +List<S.Haul>, +kd: Nat, +md: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +ks: +List<W.Which>, +r1: R.Rate, +r2: R.Rate, +terms: Terms(M.Float{}, kd, md, n1, p1, n2, p2, ks, r1, r2), +u: W.U, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +on: Ahead(M.Float{}, kd, md, n1, p1, n2, p2, ks, r1, r2, w, u, g1, g2, cc, sg, rc)) ->
    T.Le(Nat.add(Nat.mul(kd, S.ticks(w)), rc), Nat.add(Nat.add(Nat.mul(md, work_all(ks, r1, r2, w, u)), Nat.mul(md, sg)), md)):
  match w:
    case Nil{}:
      (+rl, +small) = on
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{4n}}],
        [Nat.mul(kd, 0n), rc, Nat.mul(md, 0n), Nat.mul(md, sg), md], (A.le_of_eq(Nat.mul(kd, 0n), 0n, A.mul_zero(kd)), (rl, Unit{})), {==})
    case Con{+h, +rest}:
      (+cc2, +d0) = on
      (+sg2, +d1) = d0
      (+rc2, +d2) = d1
      (+held, +paid) = d2
      (+acc, +slt) = paid
      +v = {next(M.Float{}, ks, h, u) : W.U}
      +x1 = {later(n1, p1, came1(h), g1, waits1(v)) : Nat}
      +x2 = {later(n2, p2, came2(h), g2, waits2(v)) : Nat}
      +more = {lag_work(rest, kd, md, n1, p1, n2, p2, ks, r1, r2, terms, v, x1, x2, cc2, sg2, rc2, ahead(rest, M.Float{}, kd, md, n1, p1, n2, p2, ks, r1, r2, terms, v, x1, x2, cc2, sg2, rc2, held)) :
        T.Le(Nat.add(Nat.mul(kd, S.ticks(rest)), rc2), Nat.add(Nat.add(Nat.mul(md, work_all(ks, r1, r2, rest, v)), Nat.mul(md, sg2)), md))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}},
        [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.V{6n}}},
         T.Claim{T.Plus{T.Plus{T.V{5n}, T.V{1n}}, T.V{7n}}, T.Plus{T.Plus{T.V{8n}, T.V{3n}}, T.V{9n}}},
         T.Claim{T.Plus{T.V{6n}, T.V{9n}}, T.Plus{T.Plus{T.V{10n}, T.V{7n}}, T.V{4n}}},
         T.Claim{T.Plus{T.V{8n}, T.V{10n}}, T.V{2n}}],
        [Nat.mul(kd, S.ticks(h <> rest)), rc, Nat.mul(md, work_all(ks, r1, r2, h <> rest, u)), Nat.mul(md, sg), md, kd, Nat.mul(kd, S.ticks(rest)), Nat.mul(md, sg2),
          Nat.mul(md, works(M.Float{}, u, v)), rc2, Nat.mul(md, work_all(ks, r1, r2, rest, v))],
        (mul_more(kd, S.ticks(rest)), (acc, (more, (mul_two(md, work_all(ks, r1, r2, h <> rest, u), works(M.Float{}, u, v), work_all(ks, r1, r2, rest, v), work_con(ks, r1, r2, h, rest, u)), Unit{})))), {==})

# ---- The silicon under Nominal ----

def sold_all(+ks: +List<W.Which>, +r1: R.Rate, +r2: R.Rate, +w: +List<S.Haul>, +u: W.U) -> Nat:
  S.gained(~B.silicon, w, site(M.Nominal{}, ks, r1, r2), W.state(u))

def sold_con(+ks: +List<W.Which>, +r1: R.Rate, +r2: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +u: W.U) ->
    {sold_all(ks, r1, r2, h <> rest, u) == Nat.add(W.dv(ticked(M.Nominal{}, ks, h, u)), sold_all(ks, r1, r2, rest, next(M.Nominal{}, ks, h, u))) : Nat}:
  +m = {site(M.Nominal{}, ks, r1, r2) : B.Plant}
  %sold_is(ks, r1, r2, h, u) : {sold_all(ks, r1, r2, h <> rest, u) == Nat.add(_, sold_all(ks, r1, r2, rest, next(M.Nominal{}, ks, h, u))) : Nat}
  %after_is(M.Nominal{}, ks, r1, r2, h, u) : {sold_all(ks, r1, r2, h <> rest, u) == Nat.add(B.silicon(S.fed(m, h, W.state(u))), S.gained(~B.silicon, rest, m, _)) : Nat}
  {==}

def three_out(+m: Nat, +a: Nat, +b: Nat, +c: Nat) -> {Nat.mul(m, Nat.add(Nat.add(a, b), c)) == Nat.add(Nat.add(Nat.mul(m, a), Nat.mul(m, b)), Nat.mul(m, c)) : Nat}:
  %Equal.sym(Nat, Nat.mul(m, Nat.add(Nat.add(a, b), c)), Nat.add(Nat.mul(m, Nat.add(a, b)), Nat.mul(m, c)), A.mul_add(m, Nat.add(a, b), c)) :
    {_ == Nat.add(Nat.add(Nat.mul(m, a), Nat.mul(m, b)), Nat.mul(m, c)) : Nat}
  %Equal.sym(Nat, Nat.mul(m, Nat.add(a, b)), Nat.add(Nat.mul(m, a), Nat.mul(m, b)), A.mul_add(m, a, b)) :
    {Nat.add(_, Nat.mul(m, c)) == Nat.add(Nat.add(Nat.mul(m, a), Nat.mul(m, b)), Nat.mul(m, c)) : Nat}
  {==}

def three_le(+m: Nat, +a: Nat, +b: Nat, +c: Nat, +x: Nat, +y: Nat, +z: Nat, +h: T.Le(Nat.add(Nat.add(a, b), c), Nat.add(Nat.add(x, y), z))) ->
    T.Le(Nat.add(Nat.add(Nat.mul(m, a), Nat.mul(m, b)), Nat.mul(m, c)), Nat.add(Nat.add(Nat.mul(m, x), Nat.mul(m, y)), Nat.mul(m, z))):
  %three_out(m, a, b, c) : T.Le(_, Nat.add(Nat.add(Nat.mul(m, x), Nat.mul(m, y)), Nat.mul(m, z)))
  %three_out(m, x, y, z) : T.Le(Nat.mul(m, Nat.add(Nat.add(a, b), c)), _)
  A.mul_le_mul_l(m, Nat.add(Nat.add(a, b), c), Nat.add(Nat.add(x, y), z), h)

def forty_sum(+x: Nat, +a: Nat, +b: Nat, +e: {x == Nat.add(a, b) : Nat}) -> {Nat.mul(40n, x) == Nat.add(Nat.mul(40n, a), Nat.mul(40n, b)) : Nat}:
  %Equal.sym(Nat, x, Nat.add(a, b), e) : {Nat.mul(40n, _) == Nat.add(Nat.mul(40n, a), Nat.mul(40n, b)) : Nat}
  A.mul_add(40n, a, b)

# 40 silicon is one craft of 40 ticks; one may be under way and one on the outlet.
def lag_sold(w: +List<S.Haul>, +kd: Nat, +md: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +ks: +List<W.Which>, +r1: R.Rate, +r2: R.Rate, +terms: Terms(M.Nominal{}, kd, md, n1, p1, n2, p2, ks, r1, r2), +u: W.U, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +on: Ahead(M.Nominal{}, kd, md, n1, p1, n2, p2, ks, r1, r2, w, u, g1, g2, cc, sg, rc)) ->
    T.Le(Nat.add(Nat.add(Nat.mul(kd, S.ticks(w)), rc), Nat.mul(md, Nat.mul(40n, W.usz(u)))),
      Nat.add(Nat.add(Nat.add(Nat.mul(md, Nat.mul(40n, sold_all(ks, r1, r2, w, u))), Nat.mul(md, sg)), Nat.mul(md, cc)), Nat.add(md, Nat.mul(md, 40n)))):
  match w:
    case Nil{}:
      (+rl, +small) = on
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{5n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{6n}}, T.Plus{T.V{4n}, T.V{7n}}}},
        [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{4n}}, T.Claim{T.V{5n}, T.V{7n}}],
        [Nat.mul(kd, 0n), rc, Nat.mul(md, Nat.mul(40n, 0n)), Nat.mul(md, sg), md, Nat.mul(md, Nat.mul(40n, W.usz(u))), Nat.mul(md, cc), Nat.mul(md, 40n)],
        (A.le_of_eq(Nat.mul(kd, 0n), 0n, A.mul_zero(kd)), (rl, (A.mul_le_mul_l(md, Nat.mul(40n, W.usz(u)), 40n, A.mul_le_mul_l(40n, W.usz(u), 1n, small)), Unit{}))), {==})
    case Con{+h, +rest}:
      (+cc2, +d0) = on
      (+sg2, +d1) = d0
      (+rc2, +d2) = d1
      (+held, +paid) = d2
      (+acc, +slt) = paid
      +v = {next(M.Nominal{}, ks, h, u) : W.U}
      +d = {W.dv(ticked(M.Nominal{}, ks, h, u)) : Nat}
      +x1 = {later(n1, p1, came1(h), g1, waits1(v)) : Nat}
      +x2 = {later(n2, p2, came2(h), g2, waits2(v)) : Nat}
      +more = {lag_sold(rest, kd, md, n1, p1, n2, p2, ks, r1, r2, terms, v, x1, x2, cc2, sg2, rc2, ahead(rest, M.Nominal{}, kd, md, n1, p1, n2, p2, ks, r1, r2, terms, v, x1, x2, cc2, sg2, rc2, held)) :
        T.Le(Nat.add(Nat.add(Nat.mul(kd, S.ticks(rest)), rc2), Nat.mul(md, Nat.mul(40n, W.usz(v)))),
          Nat.add(Nat.add(Nat.add(Nat.mul(md, Nat.mul(40n, sold_all(ks, r1, r2, rest, v))), Nat.mul(md, sg2)), Nat.mul(md, cc2)), Nat.add(md, Nat.mul(md, 40n))))}
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{5n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{6n}}, T.Plus{T.V{4n}, T.V{7n}}}},
        [T.Claim{T.V{0n}, T.Plus{T.V{8n}, T.V{9n}}},
         T.Claim{T.Plus{T.Plus{T.V{8n}, T.V{1n}}, T.V{10n}}, T.Plus{T.Plus{T.V{11n}, T.V{3n}}, T.V{12n}}},
         T.Claim{T.Plus{T.Plus{T.V{11n}, T.V{5n}}, T.V{13n}}, T.Plus{T.Plus{T.V{14n}, T.V{15n}}, T.V{6n}}},
         T.Claim{T.Plus{T.Plus{T.V{9n}, T.V{12n}}, T.V{15n}}, T.Plus{T.Plus{T.Plus{T.V{16n}, T.V{10n}}, T.V{13n}}, T.Plus{T.V{4n}, T.V{7n}}}},
         T.Claim{T.Plus{T.V{14n}, T.V{16n}}, T.V{2n}}],
        [Nat.mul(kd, S.ticks(h <> rest)), rc, Nat.mul(md, Nat.mul(40n, sold_all(ks, r1, r2, h <> rest, u))), Nat.mul(md, sg), md, Nat.mul(md, Nat.mul(40n, W.usz(u))), Nat.mul(md, cc), Nat.mul(md, 40n),
          kd, Nat.mul(kd, S.ticks(rest)), Nat.mul(md, sg2), Nat.mul(md, works(M.Nominal{}, u, v)), rc2, Nat.mul(md, cc2), Nat.mul(md, Nat.mul(40n, d)), Nat.mul(md, Nat.mul(40n, W.usz(v))),
          Nat.mul(md, Nat.mul(40n, sold_all(ks, r1, r2, rest, v)))],
        (mul_more(kd, S.ticks(rest)), (acc,
          (three_le(md, works(M.Nominal{}, u, v), Nat.mul(40n, W.usz(u)), cc2, Nat.mul(40n, d), Nat.mul(40n, W.usz(v)), cc, slt),
            (more, (mul_two(md, Nat.mul(40n, sold_all(ks, r1, r2, h <> rest, u)), Nat.mul(40n, d), Nat.mul(40n, sold_all(ks, r1, r2, rest, v)),
              forty_sum(sold_all(ks, r1, r2, h <> rest, u), d, sold_all(ks, r1, r2, rest, v), sold_con(ks, r1, r2, h, rest, u))), Unit{}))))), {==})

# ---- For every rate, supply, luck and arrivals ----

def slow(+n: Nat, +d: Nat, +h: R.Le(R.Rate{n, d}, Tb.first_cap(Tb.base_of(Tb.chosen(1n))))) -> T.Le(n, Nat.add(d, Nat.mul(59n, 1n+d))):
  A.le_trans(n, Nat.mul(4n, 1n+d), Nat.add(d, Nat.mul(59n, 1n+d)),
    (%A.mul_one(n) : T.Le(_, Nat.mul(4n, 1n+d)); h),
    T.lin(T.Claim{T.Times{4n, T.Plus{T.K{1n}, T.V{0n}}}, T.Plus{T.V{0n}, T.Times{59n, T.Plus{T.K{1n}, T.V{0n}}}}}, [], [d], Unit{}, {==}))

# The guarantee holds at both inlets. It is asked for once.
def both_kept(+gs: +List<R.Rate>, +w: +List<S.Haul>, +m: B.Plant, +s: B.State, c0: Bool, +e0: {S.settles(S.seen(w, 0n, m, s), S.nth_rate(gs, 0n), 0n) == c0 : Bool},
  c1: Bool, +e1: {S.settles(S.seen(w, 1n, m, s), S.nth_rate(gs, 1n), 0n) == c1 : Bool}, fair: S.Fair(gs, w, m, s)) ->
    M.Both(M.Yes(S.settles(S.seen(w, 0n, m, s), S.nth_rate(gs, 0n), 0n)), M.Yes(S.settles(S.seen(w, 1n, m, s), S.nth_rate(gs, 1n), 0n))):
  match c0 c1:
    case True{} True{}:
      (e0, e1)
    case False{} _:
      Empty.absurd(M.Both(M.Yes(S.settles(S.seen(w, 0n, m, s), S.nth_rate(gs, 0n), 0n)), M.Yes(S.settles(S.seen(w, 1n, m, s), S.nth_rate(gs, 1n), 0n))),
        A.false_true(S.enough_settled(S.nth_rate(gs, 0n), S.seen(w, 0n, m, s), False{}, e0, fair(0n))))
    case True{} False{}:
      Empty.absurd(M.Both(M.Yes(S.settles(S.seen(w, 0n, m, s), S.nth_rate(gs, 0n), 0n)), M.Yes(S.settles(S.seen(w, 1n, m, s), S.nth_rate(gs, 1n), 0n))),
        A.false_true(S.enough_settled(S.nth_rate(gs, 1n), S.seen(w, 1n, m, s), False{}, e1, fair(1n))))

# At the start nothing is owed.
def held0(w: +List<S.Haul>, +t: M.Timing, +kd: Nat, +md: Nat, +n1: Nat, +p1: Nat, +n2: Nat, +p2: Nat, +ks: +List<W.Which>, +r1: R.Rate, +r2: R.Rate, +md1: T.Le(1n, md), +y: M.Both(M.Yes(S.settles(S.seen(w, 0n, site(t, ks, r1, r2), W.state(W.u0())), R.Rate{n1, p1}, 0n)),
  M.Yes(S.settles(S.seen(w, 1n, site(t, ks, r1, r2), W.state(W.u0())), R.Rate{n2, p2}, 0n)))) -> Held(t, kd, md, n1, p1, n2, p2, ks, r1, r2, w, W.u0(), 0n, 0n, 39n, 70n, 0n):
  (+y1, +y2) = y
  (W.inv0(t, md, 1n+p1, 1n+p2, md1), ((A.zero_le(p1), ({==}, y1)), (A.zero_le(p2), ({==}, y2))))

def half(+x: Nat, +z: Nat, +h: T.Le(Nat.mul(2n, x), Nat.mul(2n, z)), c: Bool, +ce: {Nat.is_le(x, z) == c : Bool}) -> T.Le(x, z):
  match c:
    case True{}:
      ce
    case False{}:
      +low = {A.succ_le_of_lt(z, x, A.lt_of_le_false(x, z, ce)) : T.Le(1n+z, x)}
      Empty.absurd(T.Le(x, z), A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}},
        [T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{0n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{0n}}, T.Claim{T.Times{2n, T.V{0n}}, T.Times{2n, T.V{1n}}}],
        [x, z], (low, (low, (h, Unit{}))), {==})))

# md is 3 (1 + p), a the silicon and t the ticks, g the silicon made.
def slack_sold(+md: Nat) -> Nat:
  Nat.add(Nat.add(Nat.mul(md, 70n), Nat.mul(md, 39n)), Nat.add(md, Nat.mul(md, 40n)))

def end_sold(+a: Nat, +u: Nat, +t: Nat, +g: Nat, +z: Nat,
  +h: T.Le(Nat.add(Nat.add(Nat.mul(Nat.mul(2n, a), t), 0n), z),
    Nat.add(Nat.add(Nat.add(Nat.mul(Nat.mul(3n, u), Nat.mul(40n, g)), Nat.mul(Nat.mul(3n, u), 70n)), Nat.mul(Nat.mul(3n, u), 39n)), Nat.add(Nat.mul(3n, u), Nat.mul(Nat.mul(3n, u), 40n))))) ->
    I.covers(Nat.mul(a, t), Nat.add(Nat.mul(Nat.mul(60n, u), Nat.mul(1n, g)), slack_sold(Nat.mul(3n, u)))):
  +md = {Nat.mul(3n, u) : Nat}
  +x = {Nat.mul(a, t) : Nat}
  +y = {Nat.mul(Nat.mul(60n, u), g) : Nat}
  +e40 = {A.le_trans(Nat.mul(md, Nat.mul(40n, g)), Nat.mul(40n, Nat.mul(md, g)), Nat.mul(40n, Nat.mul(3n, Nat.mul(u, g))),
    A.le_of_eq(Nat.mul(md, Nat.mul(40n, g)), Nat.mul(40n, Nat.mul(md, g)), R.mul_left(md, 40n, g)),
    A.mul_le_mul_l(40n, Nat.mul(md, g), Nat.mul(3n, Nat.mul(u, g)), A.le_of_eq(Nat.mul(md, g), Nat.mul(3n, Nat.mul(u, g)), A.mul_assoc(3n, u, g)))) :
    T.Le(Nat.mul(md, Nat.mul(40n, g)), Nat.mul(40n, Nat.mul(3n, Nat.mul(u, g))))}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.add_zero(g)) : I.covers(x, Nat.add(Nat.mul(Nat.mul(60n, u), _), slack_sold(md)))
  A.covers_of_le(x, Nat.add(y, slack_sold(md)), half(x, Nat.add(y, slack_sold(md)),
    T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Times{2n, T.Plus{T.V{1n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}},
      [T.Claim{T.Plus{T.Plus{T.V{6n}, T.K{0n}}, T.V{7n}}, T.Plus{T.Plus{T.Plus{T.V{8n}, T.V{2n}}, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}},
       T.Claim{T.Times{2n, T.V{0n}}, T.V{6n}},
       T.Claim{T.V{8n}, T.Times{40n, T.Times{3n, T.V{9n}}}},
       T.Claim{T.Times{2n, T.Times{60n, T.V{9n}}}, T.Times{2n, T.V{1n}}}],
      [x, y, Nat.mul(md, 70n), Nat.mul(md, 39n), md, Nat.mul(md, 40n), Nat.mul(Nat.mul(2n, a), t), z, Nat.mul(md, Nat.mul(40n, g)), Nat.mul(u, g)],
      (h, (A.le_of_eq(Nat.mul(2n, x), Nat.mul(Nat.mul(2n, a), t), Equal.sym(Nat, Nat.mul(Nat.mul(2n, a), t), Nat.mul(2n, x), A.mul_assoc(2n, a, t))), (e40,
        (A.mul_le_mul_l(2n, Nat.mul(60n, Nat.mul(u, g)), y, A.le_of_eq(Nat.mul(60n, Nat.mul(u, g)), y, Equal.sym(Nat, y, Nat.mul(60n, Nat.mul(u, g)), A.mul_assoc(60n, u, g)))), Unit{})))), {==}),
    Nat.is_le(x, Nat.add(y, slack_sold(md))), {==}))

def slack_work(+md: Nat) -> Nat:
  Nat.mul(20n, Nat.add(Nat.mul(md, 70n), md))

def end_work(+a: Nat, +u: Nat, +t: Nat, +g: Nat,
  +h: T.Le(Nat.add(Nat.mul(Nat.mul(2n, a), t), 0n), Nat.add(Nat.add(Nat.mul(Nat.mul(3n, u), g), Nat.mul(Nat.mul(3n, u), 70n)), Nat.mul(3n, u)))) ->
    I.covers(Nat.mul(Nat.mul(40n, a), t), Nat.add(Nat.mul(Nat.mul(60n, u), Nat.mul(1n, g)), slack_work(Nat.mul(3n, u)))):
  +md = {Nat.mul(3n, u) : Nat}
  +x = {Nat.mul(a, t) : Nat}
  +y = {Nat.mul(Nat.mul(60n, u), g) : Nat}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.add_zero(g)) : I.covers(Nat.mul(Nat.mul(40n, a), t), Nat.add(Nat.mul(Nat.mul(60n, u), _), slack_work(md)))
  A.covers_of_le(Nat.mul(Nat.mul(40n, a), t), Nat.add(y, slack_work(md)),
    T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{20n, T.Plus{T.V{2n}, T.V{3n}}}}},
      [T.Claim{T.Times{20n, T.Plus{T.V{4n}, T.K{0n}}}, T.Times{20n, T.Plus{T.Plus{T.V{5n}, T.V{2n}}, T.V{3n}}}},
       T.Claim{T.V{0n}, T.Times{40n, T.V{6n}}},
       T.Claim{T.Times{20n, T.Times{2n, T.V{6n}}}, T.Times{20n, T.V{4n}}},
       T.Claim{T.Times{20n, T.V{5n}}, T.Times{20n, T.Times{3n, T.V{7n}}}},
       T.Claim{T.Times{60n, T.V{7n}}, T.V{1n}}],
      [Nat.mul(Nat.mul(40n, a), t), y, Nat.mul(md, 70n), md, Nat.mul(Nat.mul(2n, a), t), Nat.mul(md, g), x, Nat.mul(u, g)],
      (A.mul_le_mul_l(20n, Nat.add(Nat.mul(Nat.mul(2n, a), t), 0n), Nat.add(Nat.add(Nat.mul(md, g), Nat.mul(md, 70n)), md), h),
        (A.le_of_eq(Nat.mul(Nat.mul(40n, a), t), Nat.mul(40n, x), A.mul_assoc(40n, a, t)),
        (A.mul_le_mul_l(20n, Nat.mul(2n, x), Nat.mul(Nat.mul(2n, a), t), A.le_of_eq(Nat.mul(2n, x), Nat.mul(Nat.mul(2n, a), t), Equal.sym(Nat, Nat.mul(Nat.mul(2n, a), t), Nat.mul(2n, x), A.mul_assoc(2n, a, t)))),
        (A.mul_le_mul_l(20n, Nat.mul(md, g), Nat.mul(3n, Nat.mul(u, g)), A.le_of_eq(Nat.mul(md, g), Nat.mul(3n, Nat.mul(u, g)), A.mul_assoc(3n, u, g))),
        (A.le_of_eq(Nat.mul(60n, Nat.mul(u, g)), y, Equal.sym(Nat, y, Nat.mul(60n, Nat.mul(u, g)), A.mul_assoc(60n, u, g))), Unit{}))))), {==}))

# n / (1 + d) a second is guaranteed: the part of an item a tick.
def tickly(+d: Nat) -> Nat:
  Nat.add(d, Nat.mul(59n, 1n+d))

def terms4(+t: M.Timing, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +ks: +List<W.Which>, +r1: R.Rate, +r2: R.Rate, +h3: M.Yes(W.has3(ks)),
  +le: R.Le(R.Rate{a, p}, Tb.most(1n)), +g: KU.Enough(Tb.base_of(Tb.chosen(1n)), R.Rate{a, p}, R.Rate{cn, cd}, R.Rate{sn, sd})) ->
    Terms(t, Nat.mul(2n, a), Nat.mul(3n, 1n+p), cn, tickly(cd), sn, tickly(sd), ks, r1, r2):
  (+enough, +caps) = g
  (+hc, +hs) = enough
  (+pc, +ps) = caps
  (h3, (W.sup_coal(a, p, cn, cd, hc), (W.sup_sand(a, p, sn, sd, hs), (T.lin(T.Claim{T.K{1n}, T.Times{3n, T.Plus{T.K{1n}, T.V{0n}}}}, [], [p], Unit{}, {==}),
    (W.rate_fits(a, p, le), (slow(cn, cd, pc), slow(sn, sd, ps)))))))

def three_most(+p: Nat) -> T.Le(1n, Nat.mul(3n, 1n+p)):
  T.lin(T.Claim{T.K{1n}, T.Times{3n, T.Plus{T.K{1n}, T.V{0n}}}}, [], [p], Unit{}, {==})

def sold4(+a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +ks: +List<W.Which>, +r1: R.Rate, +r2: R.Rate, +h3: M.Yes(W.has3(ks)),
  +le: R.Le(R.Rate{a, p}, Tb.most(1n)), +g: KU.Enough(Tb.base_of(Tb.chosen(1n)), R.Rate{a, p}, R.Rate{cn, cd}, R.Rate{sn, sd})) ->
    S.sure(~B.silicon, R.per_tick(R.Rate{a, p}), 1n, [R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})], site(M.Nominal{}, ks, r1, r2), W.state(W.u0())):
  +kd = {Nat.mul(2n, a) : Nat}
  +md = {Nat.mul(3n, 1n+p) : Nat}
  +gs = {[R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})] : +List<R.Rate>}
  +m = {site(M.Nominal{}, ks, r1, r2) : B.Plant}
  +s = {W.state(W.u0()) : B.State}
  +terms = {terms4(M.Nominal{}, a, p, cn, cd, sn, sd, ks, r1, r2, h3, le, g) : Terms(M.Nominal{}, kd, md, cn, tickly(cd), sn, tickly(sd), ks, r1, r2)}
  (slack_sold(md), +w => fair => end_sold(a, 1n+p, S.ticks(w), sold_all(ks, r1, r2, w, W.u0()), Nat.mul(md, Nat.mul(40n, 0n)),
    lag_sold(w, kd, md, cn, tickly(cd), sn, tickly(sd), ks, r1, r2, terms, W.u0(), 0n, 0n, 39n, 70n, 0n,
      ahead(w, M.Nominal{}, kd, md, cn, tickly(cd), sn, tickly(sd), ks, r1, r2, terms, W.u0(), 0n, 0n, 39n, 70n, 0n,
        held0(w, M.Nominal{}, kd, md, cn, tickly(cd), sn, tickly(sd), ks, r1, r2, three_most(p),
          both_kept(gs, w, m, s, S.settles(S.seen(w, 0n, m, s), S.nth_rate(gs, 0n), 0n), {==}, S.settles(S.seen(w, 1n, m, s), S.nth_rate(gs, 1n), 0n), {==}, fair))))))

def work4(+a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +ks: +List<W.Which>, +r1: R.Rate, +r2: R.Rate, +h3: M.Yes(W.has3(ks)),
  +le: R.Le(R.Rate{a, p}, Tb.most(1n)), +g: KU.Enough(Tb.base_of(Tb.chosen(1n)), R.Rate{a, p}, R.Rate{cn, cd}, R.Rate{sn, sd})) ->
    S.sure(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), R.per_tick(T.labour(R.Rate{a, p})), 1n, [R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})],
      site(M.Float{}, ks, r1, r2), W.state(W.u0())):
  +kd = {Nat.mul(2n, a) : Nat}
  +md = {Nat.mul(3n, 1n+p) : Nat}
  +gs = {[R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})] : +List<R.Rate>}
  +m = {site(M.Float{}, ks, r1, r2) : B.Plant}
  +s = {W.state(W.u0()) : B.State}
  +terms = {terms4(M.Float{}, a, p, cn, cd, sn, sd, ks, r1, r2, h3, le, g) : Terms(M.Float{}, kd, md, cn, tickly(cd), sn, tickly(sd), ks, r1, r2)}
  (slack_work(md), +w => fair => end_work(a, 1n+p, S.ticks(w), work_all(ks, r1, r2, w, W.u0()),
    lag_work(w, kd, md, cn, tickly(cd), sn, tickly(sd), ks, r1, r2, terms, W.u0(), 0n, 0n, 39n, 70n, 0n,
      ahead(w, M.Float{}, kd, md, cn, tickly(cd), sn, tickly(sd), ks, r1, r2, terms, W.u0(), 0n, 0n, 39n, 70n, 0n,
        held0(w, M.Float{}, kd, md, cn, tickly(cd), sn, tickly(sd), ks, r1, r2, three_most(p),
          both_kept(gs, w, m, s, S.settles(S.seen(w, 0n, m, s), S.nth_rate(gs, 0n), 0n), {==}, S.settles(S.seen(w, 1n, m, s), S.nth_rate(gs, 1n), 0n), {==}, fair))))))

def begun(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> B.Live:
  B.Live{site(t, W.order_of(l), R.per_tick(c), R.per_tick(s)), W.state(W.u0())}

def steady_any(r: R.Rate, c: R.Rate, s: R.Rate, gc: R.Rate, gd: R.Rate, +l: B.Luck, +le: R.Le(r, Tb.most(1n)), +g: KU.Enough(Tb.base_of(Tb.chosen(1n)), r, gc, gd)) ->
    Up.SteadyAny(KU.begin(Tb.chosen(1n), c, s, M.Nominal{}, l), KU.begin(Tb.chosen(1n), c, s, M.Float{}, l), r, S.asked(Tb.made(Tb.chosen(1n), gc, gd))):
  match r c s gc gd:
    case R.Rate{+a, +p} R.Rate{+n1, +d1} R.Rate{+n2, +d2} R.Rate{+cn, +cd} R.Rate{+sn, +sd}:
      +r1 = {R.per_tick(R.Rate{n1, d1}) : R.Rate}
      +r2 = {R.per_tick(R.Rate{n2, d2}) : R.Rate}
      +gs = {[R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})] : +List<R.Rate>}
      ((%Equal.sym(B.Live, B.init(B.Job{W.p4x2(n1, d1, n2, d2), M.Nominal{}, l}), W.emb(W.run0(M.Nominal{}, l, n1, d1, n2, d2)), W.init_eq(M.Nominal{}, l, n1, d1, n2, d2)) :
          S.sure_from(~B.silicon, R.per_tick(R.Rate{a, p}), 1n, gs, _);
        sold4(a, p, cn, cd, sn, sd, W.order_of(l), r1, r2, W.order_has3(l), le, g)),
       (%Equal.sym(B.Live, B.init(B.Job{W.p4x2(n1, d1, n2, d2), M.Float{}, l}), W.emb(W.run0(M.Float{}, l, n1, d1, n2, d2)), W.init_eq(M.Float{}, l, n1, d1, n2, d2)) :
          S.sure_from(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), R.per_tick(T.labour(R.Rate{a, p})), 1n, gs, _);
        work4(a, p, cn, cd, sn, sd, W.order_of(l), r1, r2, W.order_has3(l), le, g)))

# The official law's claim for the 4x2: at every rate up to 1.5 silicon a
# second, for every supply, every guarantee that covers the rate, every luck
# and all arrivals.
def four_any() -> Up.AnyUp(Tb.chosen(1n), Tb.most(1n)):
  +r => +some => +le => +c => +s => +h => +gc => +gd => +g => +fit => +l => steady_any(r, c, s, gc, gd, l, le, g)
