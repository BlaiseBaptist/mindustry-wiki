# What is known of the sizes: x is asked for in a tick, at most a tick k of
# work for each of the three and at most what the supply guarantees; c times one scrap is 40 k.
def Fits(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat) -> Data:
  M.Both(@le{x <= 3k}, M.Both(T.Le(x, Nat.mul(c, n)), {Nat.mul(c, 1n+p1) == Nat.mul(40n, Nat.mul(1n, k)) : Nat}))

def fit_x(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, h: Fits(k, c, n, p1, x)) -> @le{x <= 3k}:
  (a, (b, d)) = h
  a

def fit_n(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, h: Fits(k, c, n, p1, x)) -> T.Le(x, Nat.mul(c, n)):
  (a, (b, d)) = h
  b

def fit_c(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, h: Fits(k, c, n, p1, x)) -> {Nat.mul(c, 1n+p1) == Nat.mul(40n, Nat.mul(1n, k)) : Nat}:
  (a, (b, d)) = h
  d

# ---- What is owed ----

#: cg = Nat.mul(c, g)
#: cn = Nat.mul(c, n)
#: cs = Nat.mul(c, s)
#: cp = Nat.mul(c, 1n+p1)
#: csum = Nat.mul(c, Nat.add(n, g))
#: cadd = Nat.mul(c, Nat.add(s, 1n+p1))

def owed_most(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +g: Nat, +h: Fits(k, c, n, p1, x), +low: T.Le(g, p1)) -> @le{cg <= 40k}:
  @lin{cg <= 40k | cg <= cp : A.mul_le_mul_l(c, g, 1n+p1, A.le_trans(g, p1, 1n+p1, low, A.le_succ(p1)))
    | cp <= 40(1k) : A.le_of_eq(Nat.mul(c, 1n+p1), Nat.mul(40n, Nat.mul(1n, k)), fit_c(k, c, n, p1, x, h))}

def sub_most(+a: Nat, +b: Nat, or: {Nat.is_le(b, a) == True{} : Bool} | {Nat.is_lt(a, b) == True{} : Bool}) -> T.Le(a, Nat.add(Nat.sub(a, b), b)):
  match or:
    case Inl{y}:
      %A.add_comm(b, Nat.sub(a, b)) : T.Le(a, _)
      %Equal.sym(Nat, Nat.add(b, Nat.sub(a, b)), a, A.add_sub_of_le(b, a, y)) : T.Le(a, _)
      A.le_refl(a)
    case Inr{y}:
      A.le_trans(a, b, Nat.add(Nat.sub(a, b), b), A.lt_le(a, b, y), A.le_add_l(Nat.sub(a, b), b))

def owing(b: Bool, +k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +g: Nat, +h: Fits(k, c, n, p1, x)) -> T.Le(Nat.add(Nat.mul(c, g), x), Nat.add(Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, g)), Nat.mul(40n, Nat.mul(M.ones(b), k)))):
  match b:
    case True{}:
      +s = {Nat.sub(Nat.add(n, g), 1n+p1) : Nat}
      @lin{cg + x <= cs + 40(1k) | x <= cn : fit_n(k, c, n, p1, x, h) | cn + cg <= csum : A.le_of_eq(Nat.add(Nat.mul(c, n), Nat.mul(c, g)), Nat.mul(c, Nat.add(n, g)), Equal.sym(Nat, Nat.mul(c, Nat.add(n, g)), Nat.add(Nat.mul(c, n), Nat.mul(c, g)), A.mul_add(c, n, g)))
        | csum <= cadd : A.mul_le_mul_l(c, Nat.add(n, g), Nat.add(s, 1n+p1), sub_most(Nat.add(n, g), 1n+p1, A.le_or_gt(1n+p1, Nat.add(n, g))))
        | cadd <= cs + cp : A.le_of_eq(Nat.mul(c, Nat.add(s, 1n+p1)), Nat.add(Nat.mul(c, s), Nat.mul(c, 1n+p1)), A.mul_add(c, s, 1n+p1))
        | cp <= 40(1k) : A.le_of_eq(Nat.mul(c, 1n+p1), Nat.mul(40n, Nat.mul(1n, k)), fit_c(k, c, n, p1, x, h))}
    case False{}:
      @lin{cg + x <= csum + 40(0) | x <= cn : fit_n(k, c, n, p1, x, h) | cn + cg <= csum : A.le_of_eq(Nat.add(Nat.mul(c, n), Nat.mul(c, g)), Nat.mul(c, Nat.add(n, g)), Equal.sym(Nat, Nat.mul(c, Nat.add(n, g)), Nat.add(Nat.mul(c, n), Nat.mul(c, g)), A.mul_add(c, n, g)))}

def kept_owed(full: Bool, +c: Nat, +n: Nat, +p1: Nat, +b: Bool, +g: Nat) -> {kept(full, Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, g))) == Nat.mul(c, Any.owed(full, R.Rate{n, p1}, b, g)) : Nat}:
  match full:
    case True{}:
      Equal.sym(Nat, Nat.mul(c, 0n), 0n, A.mul_zero(c))
    case False{}:
      {==}


# The supply settles when it owes less than one scrap after each tick.
def low_of(+re: G.After, +k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +b: Bool, +g: Nat, +h: Fits(k, c, n, p1, x), +low: T.Le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(Tk.state_in(re)), 0n)), R.Rate{n, p1}, b, g), p1)) -> Tk.Low(k, Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, g)), re):
  %Equal.sym(Nat, kept(Nat.is_le(5n, Any.nth_nat(GL.levels_of(Tk.state_in(re)), 0n)), Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, g))), Nat.mul(c, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(Tk.state_in(re)), 0n)), R.Rate{n, p1}, b, g)), kept_owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(Tk.state_in(re)), 0n)), c, n, p1, b, g)) : T.Le(_, Nat.mul(40n, k))
  owed_most(k, c, n, p1, x, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(Tk.state_in(re)), 0n)), R.Rate{n, p1}, b, g), h, low)

def seen_is(+m: G.Plant, re: G.After) -> {GL.live_state(G.after(m, re)) == Tk.state_in(re) : G.State}:
  match re:
    case G.After{s, sold}:
      {==}
