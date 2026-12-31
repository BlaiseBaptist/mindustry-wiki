import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PressShare.bend as H
import ./PressSums.bend as S
import ./Timing.bend as T

# How a sorter shares the coal of one belt between two presses, by turns, and what
# that does to the sums of PressShare. Written by explore/graphite/proof/pre.py from split.src.
#
# m: coal on its way. y: whether the first of it is for this press (then the
# second is for the other, and so on).

# How many of m are for this press.
def half(m: Nat, y: Bool) -> Nat:
  match m y:
    case 0n y:
      0n
    case 1n+p True{}:
      1n+half(p, False{})
    case 1n+p False{}:
      half(p, True{})

# 1 if the next to come after them is.
def who(m: Nat, y: Bool) -> Nat:
  match m y:
    case 0n True{}:
      1n
    case 0n False{}:
      0n
    case 1n+p True{}:
      who(p, False{})
    case 1n+p False{}:
      who(p, True{})

def behind(y: Bool) -> Nat:
  match y:
    case True{}:
      0n
    case False{}:
      1n

def Side(+k: Nat, +g: Nat, +m: Nat, +y: Bool, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat) -> Data:
  H.Share(k, g, behind(y), who(m, y), half(m, y), a, left, d, e, u, f)

def Even(+m: Nat) -> Data:
  M.Both(M.Both({who(m, True{}) == 1n : Nat}, {who(m, False{}) == 0n : Nat}), {half(m, True{}) == half(m, False{}) : Nat})

def Odd(+m: Nat) -> Data:
  M.Both(M.Both({who(m, True{}) == 0n : Nat}, {who(m, False{}) == 1n : Nat}), {half(m, True{}) == 1n+half(m, False{}) : Nat})

def parity_on(+p: Nat, h: Even(p) | Odd(p)) -> Even(1n+p) | Odd(1n+p):
  match h:
    case Inl{x}:
      ((a, b), c) = x
      Inr{((b, a), A.succ_cong(half(p, False{}), half(p, True{}), Equal.sym(Nat, half(p, True{}), half(p, False{}), c)))}
    case Inr{x}:
      ((a, b), c) = x
      Inl{((b, a), Equal.sym(Nat, half(p, True{}), 1n+half(p, False{}), c))}

def parity(m: Nat) -> Even(m) | Odd(m):
  match m:
    case 0n:
      Inl{(({==}, {==}), {==})}
    case 1n++p:
      parity_on(p, parity(p))

# One more: it is for this press, or for the other.
def Mine(+m: Nat, +y: Bool) -> Data:
  M.Both(M.Both({who(m, y) == 1n : Nat}, {who(1n+m, y) == 0n : Nat}), {half(1n+m, y) == 1n+half(m, y) : Nat})

def Others(+m: Nat, +y: Bool) -> Data:
  M.Both(M.Both({who(m, y) == 0n : Nat}, {who(1n+m, y) == 1n : Nat}), {half(1n+m, y) == half(m, y) : Nat})

def grows_by(+m: Nat, y: Bool, h: Even(m) | Odd(m)) -> Mine(m, y) | Others(m, y):
  match y h:
    case True{} Inl{x}:
      ((a, b), c) = x
      Inl{((a, b), A.succ_cong(half(m, False{}), half(m, True{}), Equal.sym(Nat, half(m, True{}), half(m, False{}), c)))}
    case True{} Inr{x}:
      ((a, b), c) = x
      Inr{((a, b), Equal.sym(Nat, half(m, True{}), 1n+half(m, False{}), c))}
    case False{} Inl{x}:
      ((a, b), c) = x
      Inr{((b, a), c)}
    case False{} Inr{x}:
      ((a, b), c) = x
      Inl{((b, a), c)}

def grows(+m: Nat, +y: Bool) -> Mine(m, y) | Others(m, y):
  grows_by(m, y, parity(m))

def who_few(m: Nat, y: Bool) -> T.Le(who(m, y), 1n):
  match m y:
    case 0n True{}:
      {==}
    case 0n False{}:
      {==}
    case 1n+p True{}:
      who_few(p, False{})
    case 1n+p False{}:
      who_few(p, True{})

def behind_few(y: Bool) -> T.Le(behind(y), 1n):
  match y:
    case True{}:
      {==}
    case False{}:
      {==}

# ---- The lead coal goes into a press ----

# They take turns: it is for this press ...
def gets(+k: Nat, +g: Nat, +m: Nat, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat, +fu: T.Le(u, 1n), +ff: T.Le(f, 1n), st: Side(k, g, 1n+m, True{}, a, left, d, e, u, f)) -> Side(k, g, m, False{}, 1n+a, left, d, 13n, u, 0n):
  H.mine(k, g, who(m, False{}), half(m, False{}), a, left, d, e, u, f, fu, ff, st)

# ... or for the other.
def lets(+k: Nat, +g: Nat, +m: Nat, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat, +ff: T.Le(f, 1n), st: Side(k, g, 1n+m, False{}, a, left, d, e, u, f)) -> Side(k, g, m, True{}, a, left, d, 13n, u, 0n):
  H.other(k, g, who(m, True{}), half(m, True{}), a, left, d, e, u, f, ff, st)

# The other press is full, so this one gets it in any case, and the turns stay.
def alone_by(+k: Nat, +g: Nat, +m: Nat, +y: Bool, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat, +fu: T.Le(u, 1n), +ff: T.Le(f, 1n), st: H.Share(k, g, behind(y), who(1n+m, y), half(1n+m, y), a, left, d, e, u, f), or: Mine(m, y) | Others(m, y)) -> Side(k, g, m, y, 1n+a, left, d, 13n, u, 0n):
  match or:
    case Inl{x}:
      ((z, i), j) = x
      %Equal.sym(Nat, who(m, y), 1n, z) : H.Share(k, g, behind(y), _, half(m, y), 1n+a, left, d, 13n, u, 0n)
      H.next(k, g, behind(y), half(m, y), a, left, d, e, u, f, fu, ff,
        (%i : H.Share(k, g, behind(y), _, 1n+half(m, y), a, left, d, e, u, f)
          (%j : H.Share(k, g, behind(y), who(1n+m, y), _, a, left, d, e, u, f)
            st)))
    case Inr{x}:
      ((z, i), j) = x
      %Equal.sym(Nat, who(m, y), 0n, z) : H.Share(k, g, behind(y), _, half(m, y), 1n+a, left, d, 13n, u, 0n)
      H.more(k, g, behind(y), half(m, y), a, left, d, e, u, f, fu, ff,
        (%i : H.Share(k, g, behind(y), _, half(m, y), a, left, d, e, u, f)
          (%j : H.Share(k, g, behind(y), who(1n+m, y), _, a, left, d, e, u, f)
            st)))

def alone(+k: Nat, +g: Nat, +m: Nat, +y: Bool, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat, +fu: T.Le(u, 1n), +ff: T.Le(f, 1n), st: Side(k, g, 1n+m, y, a, left, d, e, u, f)) -> Side(k, g, m, y, 1n+a, left, d, 13n, u, 0n):
  alone_by(k, g, m, y, a, left, d, e, u, f, fu, ff, st, grows(m, y))

# A full press has all it needs, whatever is on its way.
def sated(+k: Nat, +g: Nat, +m: Nat, +y: Bool, +b: Nat, +left: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat, +m2: Nat, +y2: Bool, +e2: Nat, +f2: Nat, +fu: T.Le(u, 1n), +some: T.Le(1n, e2), +most: T.Le(e2, 13n),
  st: Side(k, g, m, y, 10n+b, left, d, e, u, f)) -> Side(k, g, m2, y2, 10n+b, left, d, e2, u, f2):
  H.full(k, g, behind(y), who(m, y), half(m, y), b, left, d, e, u, f, behind(y2), who(m2, y2), half(m2, y2), e2, f2, fu, ((some, most), (behind_few(y2), who_few(m2, y2))), st)

# ---- A new tick ----

def rests(+k: Nat, +g: Nat, +g2: Nat, +x: Nat, +m: Nat, +y: Bool, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(45n, k)), +owe: T.Le(Nat.add(g, Nat.mul(2n, x)), g2),
  st: Side(k, g, m, y, a, left, d, e, 0n, 0n)) -> Side(k, g2, m, y, a, left, Nat.add(d, x), e, 1n, 1n):
  H.quiet(k, g, g2, x, behind(y), who(m, y), half(m, y), a, left, d, e, hx, hg, owe, st)

def comes_by(+k: Nat, +g: Nat, +g2: Nat, +x: Nat, +m: Nat, +y: Bool, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(45n, k)), +owe: T.Le(Nat.add(g, Nat.mul(2n, x)), Nat.add(g2, Nat.mul(45n, k))),
  st: H.Share(k, g, behind(y), who(m, y), half(m, y), a, left, d, e, 0n, 0n), or: Mine(m, y) | Others(m, y)) -> Side(k, g2, 1n+m, y, a, left, Nat.add(d, x), e, 1n, 1n):
  match or:
    case Inl{r}:
      ((z, i), j) = r
      %Equal.sym(Nat, who(1n+m, y), 0n, i) : H.Share(k, g2, behind(y), _, half(1n+m, y), a, left, Nat.add(d, x), e, 1n, 1n)
      %Equal.sym(Nat, half(1n+m, y), 1n+half(m, y), j) : H.Share(k, g2, behind(y), 0n, _, a, left, Nat.add(d, x), e, 1n, 1n)
      H.came(k, g, g2, x, behind(y), half(m, y), a, left, d, e, hx, hg, owe, (%z : H.Share(k, g, behind(y), _, half(m, y), a, left, d, e, 0n, 0n); st))
    case Inr{r}:
      ((z, i), j) = r
      %Equal.sym(Nat, who(1n+m, y), 1n, i) : H.Share(k, g2, behind(y), _, half(1n+m, y), a, left, Nat.add(d, x), e, 1n, 1n)
      %Equal.sym(Nat, half(1n+m, y), half(m, y), j) : H.Share(k, g2, behind(y), 1n, _, a, left, Nat.add(d, x), e, 1n, 1n)
      H.passed(k, g, g2, x, behind(y), half(m, y), a, left, d, e, hx, hg, owe, (%z : H.Share(k, g, behind(y), _, half(m, y), a, left, d, e, 0n, 0n); st))

def comes(+k: Nat, +g: Nat, +g2: Nat, +x: Nat, +m: Nat, +y: Bool, +a: Nat, +left: Nat, +d: Nat, +e: Nat, +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(45n, k)), +owe: T.Le(Nat.add(g, Nat.mul(2n, x)), Nat.add(g2, Nat.mul(45n, k))),
  st: Side(k, g, m, y, a, left, d, e, 0n, 0n)) -> Side(k, g2, 1n+m, y, a, left, Nat.add(d, x), e, 1n, 1n):
  comes_by(k, g, g2, x, m, y, a, left, d, e, hx, hg, owe, st, grows(m, y))

# The inlet is full: nothing is owed.
def brims(+k: Nat, +g: Nat, +r: Nat, +r2: Nat, y: Bool, +a: Nat, +left: Nat, +d: Nat, +e: Nat, st: Side(k, g, 6n+r, y, a, left, d, e, 1n, 1n)) -> Side(k, 0n, 6n+r2, y, a, left, d, e, 1n, 1n):
  match y:
    case True{}:
      H.brim(k, g, 0n, who(r, True{}), half(r, True{}), who(r2, True{}), half(r2, True{}), a, left, d, e, who_few(r2, True{}), st)
    case False{}:
      H.brim(k, g, 1n, who(r, False{}), half(r, False{}), who(r2, False{}), half(r2, False{}), a, left, d, e, who_few(r2, False{}), st)
