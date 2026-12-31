import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./FiveBook.bend as Bk
import ./FiveCook.bend as Ck
import ./FiveEightGo.bend as G8
import ./FiveEnd.bend as En5
import ./FiveFacts.bend as Ff
import ./FiveGive.bend as Fg
import ./FiveKay.bend as Co
import ./FiveLink.bend as Lk
import ./FiveMoves.bend as Fm
import ./FiveOven.bend as Ov
import ./FiveQuiet.bend as Qu
import ./FiveSeam.bend as Se
import ./FiveShip.bend as Sh
import ./FiveSixGo.bend as G
import ./FiveState.bend as F
import ./Law.bend as L
import ./Machine.bend as M
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# How much the smelters work in a tick. Each works once or not at all, and its
# dial shows it. The work goes into the silicon. Written by
# explore/three/gen/work5.py.

def my(+w: F.Who) -> Nat:
  Fm.src_at(Ov.src(w))

def if_same(w: F.Who, v: F.Who, d: Nat) -> Nat:
  match w v:
    case F.A{} F.A{}:
      d
    case F.R{} F.R{}:
      d
    case F.H{} F.H{}:
      d
    case F.L{} F.L{}:
      d
    case F.E{} F.E{}:
      d
    case _ _:
      0n

# What the smelter w works in one visit, and in all of them.
def one(+w: F.Who, ev: Ff.Ev) -> Nat:
  match ev:
    case Ff.Cook{v, o}:
      if_same(w, v, Ov.o_d(o))
    case c:
      0n

def by(+w: F.Who, ms: +List<Ff.Mark>) -> Nat:
  match ms:
    case Nil{}:
      0n
    case Con{Ff.Mark{ev, y}, r}:
      Nat.add(one(w, ev), by(w, r))

def works_of(ms: +List<Ff.Mark>) -> Nat:
  match ms:
    case Nil{}:
      0n
    case Con{Ff.Mark{ev, y}, r}:
      Nat.add(Se.works(ev), works_of(r))

# ---- Each smelter by itself ----

# From p0 to p by d steps of work; c: whether it was visited.
def Shown(+t: M.Timing, +p0: U32, +p: U32, +d: Nat, +c: Nat) -> Data:
  St.OneOf(M.Both({d == 0n : Nat}, {p == p0 : U32}), M.Both({d == 1n : Nat}, M.Both({p == T.pace(t, p0) : U32}, T.Le(1n, c))))

def Moved(+t: M.Timing, +p0: U32, +p: U32, +d: Nat, +c0: Nat, +c: Nat) -> Data:
  M.Both(T.Le(c0, c), St.OneOf(M.Both({d == 0n : Nat}, {p == p0 : U32}), M.Both({d == 1n : Nat}, M.Both({p == T.pace(t, p0) : U32}, M.Both({c0 == 0n : Nat}, T.Le(1n, c))))))

def one_and(+b: Nat, +d: Nat, +x: Nat, +y: Nat, +e: {b == x : Nat}, +f: {d == y : Nat}) -> {Nat.add(b, d) == Nat.add(x, y) : Nat}:
  %e : {Nat.add(b, d) == Nat.add(_, y) : Nat}
  %f : {Nat.add(b, d) == Nat.add(b, _) : Nat}
  {==}

def shown_by(+t: M.Timing, +p0: U32, +p: U32, +q: U32, +d: Nat, +b: Nat, +c0: Nat, +c: Nat, +up: T.Le(c0, c), h: Shown(t, p0, p, d, c0), x: St.OneOf(M.Both({b == 0n : Nat}, {q == p : U32}), M.Both({b == 1n : Nat}, M.Both({q == T.pace(t, p) : U32}, M.Both({c0 == 0n : Nat}, T.Le(1n, c)))))) -> Shown(t, p0, q, Nat.add(b, d), c):
  match h:
    case Inl{y}:
      (d0, pp) = y
      match x:
        case Inl{z}:
          (b0, qp) = z
          Inl{(one_and(b, d, 0n, 0n, b0, d0), Equal.trans(U32, q, p, p0, qp, pp))}
        case Inr{z}:
          (b1, z2) = z
          (qp, z3) = z2
          (c1, see) = z3
          Inr{(one_and(b, d, 1n, 0n, b1, d0), ((%pp : {q == T.pace(t, _) : U32}
            qp), see))}
    case Inr{y}:
      (d1, y2) = y
      (pp, see) = y2
      match x:
        case Inl{z}:
          (b0, qp) = z
          Inr{(one_and(b, d, 0n, 1n, b0, d1), (Equal.trans(U32, q, p, T.pace(t, p0), qp, pp), A.le_trans(1n, c0, c, see, up)))}
        case Inr{z}:
          (b1, z2) = z
          (qp, z3) = z2
          (c1, see2) = z3
          Empty.absurd(Shown(t, p0, q, Nat.add(b, d), c), A.false_true(%c1 : T.Le(1n, _)
            see))

def shown_on(+t: M.Timing, +p0: U32, +p: U32, +q: U32, +d: Nat, +b: Nat, +c0: Nat, +c: Nat, h: Shown(t, p0, p, d, c0), g: Moved(t, p, q, b, c0, c)) -> Shown(t, p0, q, Nat.add(b, d), c):
  (+up, x) = g
  shown_by(t, p0, p, q, d, b, c0, c, up, h, x)

# ---- A visit ----

def seen_more(+i: Nat, +k: Nat, +xs: +List<Nat>) -> T.Le(L.count(xs, k), L.count(Con{i, xs}, k)):
  A.le_add_l(M.ones(Nat.is_eq(i, k)), L.count(xs, k))

def seen_of(b: Bool, +i: Nat, +k: Nat, +xs: +List<Nat>) -> T.Le(L.count(xs, k), L.count(Sh.done_of(b, i, xs), k)):
  match b:
    case True{}:
      A.le_refl(L.count(xs, k))
    case False{}:
      seen_more(i, k, xs)

def seen_up(+e: Ff.Env, ev: Ff.Ev, +y: F.Z, +k: Nat) -> T.Le(L.count(F.z_done(y), k), L.count(F.z_done(Ff.after(e, ev, y)), k)):
  match ev:
    case Ff.Cook{+w, +o}:
      seen_more(my(w), k, F.z_done(y))
    case Ff.Coal{+s, +g}:
      seen_of(Co.off(s), 13n, k, F.z_done(y))
    case Ff.Roll{+w, +s, +sd}:
      seen_of(Sh.off(s), Sh.at(w), k, F.z_done(y))
    case Ff.End{}:
      seen_more(12n, k, F.z_done(y))
    case Ff.Link{}:
      seen_more(14n, k, F.z_done(y))
    case Ff.Six{+m, +u}:
      seen_more(2n, k, F.z_done(y))
    case Ff.Eight{+m, +u}:
      seen_more(8n, k, F.z_done(y))
    case Ff.Bare{+w}:
      seen_of(Qu.rests(w, y), Qu.no(w), k, F.z_done(y))
    case Ff.Outlet{+w}:
      seen_more(Qu.out_no(w), k, F.z_done(y))


def did_which(+t: M.Timing, +ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +q: U32, +d: Nat, +c: Nat, +c1: Nat, +fr: {c == 0n : Nat}, +on: T.Le(1n, c1), h: Ck.Did(t, ready, coal, sand, made, left, p, a, s, sum, l, q, d)) ->
    St.OneOf(M.Both({d == 0n : Nat}, {q == p : U32}), M.Both({d == 1n : Nat}, M.Both({q == T.pace(t, p) : U32}, M.Both({c == 0n : Nat}, T.Le(1n, c1))))):
  match h:
    case Inl{x}:
      (d0, (x1, (x2, (x3, (x4, (qp, x5)))))) = x
      Inl{(d0, qp)}
    case Inr{Inl{x}}:
      (d1, (x1, (x2, (x3, (x4, (qp, x5)))))) = x
      Inr{(d1, (qp, (fr, on)))}
    case Inr{Inr{x}}:
      (d1, (x1, (x2, (x3, (x4, qp))))) = x
      Inr{(d1, (qp, (fr, on)))}

def did_moves(+t: M.Timing, +ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +q: U32, +d: Nat, +c: Nat, +c1: Nat, +fr: {c == 0n : Nat}, +ec: {c1 == 1n+c : Nat}, h: Ck.Did(t, ready, coal, sand, made, left, p, a, s, sum, l, q, d)) -> Moved(t, p, q, d, c, c1):
  +up = {(%Equal.sym(Nat, c1, 1n+c, ec) : T.Le(c, _)
    A.le_succ(c)) : T.Le(c, c1)}
  +on = {(%Equal.sym(Nat, c1, 1n+c, ec) : T.Le(1n, _)
    A.zero_le(c)) : T.Le(1n, c1)}
  (up, did_which(t, ready, coal, sand, made, left, p, a, s, sum, l, q, d, c, c1, fr, on, h))


def cook_moves(w: F.Who, v: F.Who, +t: M.Timing, +ready: Bool, +y: F.Z, +a: Nat, +s: Nat, +m: Nat, +qq: U32, +turn: Nat, +left: Nat, +d: Nat, +n: Nat, +strip: F.Strip, +woke: Bool, +g: Fm.Trio, +fr: {L.count(F.z_done(y), my(v)) == 0n : Nat}, h: Ck.Did(t, ready, F.p_coal(F.pot(v, y)), F.p_sand(F.pot(v, y)), F.p_made(F.pot(v, y)), F.p_left(F.pot(v, y)), F.p_prog(F.pot(v, y)), a, s, Nat.add(m, n), left, qq, d)) -> Moved(t, Bk.dial(w, Bk.till(y)), Bk.dial(w, Bk.till(Ov.after(v, y, Ov.Out{a, s, m, qq, turn, left, d, n, strip, woke, g}))), if_same(w, v, d), L.count(F.z_done(y), my(w)), L.count(F.z_done(Ov.after(v, y, Ov.Out{a, s, m, qq, turn, left, d, n, strip, woke, g})), my(w))):
  match w v:
    case F.A{} F.A{}:
      did_moves(t, ready, F.p_coal(F.pot(F.A{}, y)), F.p_sand(F.pot(F.A{}, y)), F.p_made(F.pot(F.A{}, y)), F.p_left(F.pot(F.A{}, y)), F.p_prog(F.pot(F.A{}, y)), a, s, Nat.add(m, n), left, qq, d, L.count(F.z_done(y), my(F.A{})), 1n+L.count(F.z_done(y), my(F.A{})), fr, {==}, h)
    case F.A{} F.R{}:
      (A.le_refl(L.count(F.z_done(y), my(F.A{}))), Inl{({==}, {==})})
    case F.A{} F.H{}:
      (A.le_refl(L.count(F.z_done(y), my(F.A{}))), Inl{({==}, {==})})
    case F.A{} F.L{}:
      (A.le_refl(L.count(F.z_done(y), my(F.A{}))), Inl{({==}, {==})})
    case F.A{} F.E{}:
      (A.le_refl(L.count(F.z_done(y), my(F.A{}))), Inl{({==}, {==})})
    case F.R{} F.A{}:
      (A.le_refl(L.count(F.z_done(y), my(F.R{}))), Inl{({==}, {==})})
    case F.R{} F.R{}:
      did_moves(t, ready, F.p_coal(F.pot(F.R{}, y)), F.p_sand(F.pot(F.R{}, y)), F.p_made(F.pot(F.R{}, y)), F.p_left(F.pot(F.R{}, y)), F.p_prog(F.pot(F.R{}, y)), a, s, Nat.add(m, n), left, qq, d, L.count(F.z_done(y), my(F.R{})), 1n+L.count(F.z_done(y), my(F.R{})), fr, {==}, h)
    case F.R{} F.H{}:
      (A.le_refl(L.count(F.z_done(y), my(F.R{}))), Inl{({==}, {==})})
    case F.R{} F.L{}:
      (A.le_refl(L.count(F.z_done(y), my(F.R{}))), Inl{({==}, {==})})
    case F.R{} F.E{}:
      (A.le_refl(L.count(F.z_done(y), my(F.R{}))), Inl{({==}, {==})})
    case F.H{} F.A{}:
      (A.le_refl(L.count(F.z_done(y), my(F.H{}))), Inl{({==}, {==})})
    case F.H{} F.R{}:
      (A.le_refl(L.count(F.z_done(y), my(F.H{}))), Inl{({==}, {==})})
    case F.H{} F.H{}:
      did_moves(t, ready, F.p_coal(F.pot(F.H{}, y)), F.p_sand(F.pot(F.H{}, y)), F.p_made(F.pot(F.H{}, y)), F.p_left(F.pot(F.H{}, y)), F.p_prog(F.pot(F.H{}, y)), a, s, Nat.add(m, n), left, qq, d, L.count(F.z_done(y), my(F.H{})), 1n+L.count(F.z_done(y), my(F.H{})), fr, {==}, h)
    case F.H{} F.L{}:
      (A.le_refl(L.count(F.z_done(y), my(F.H{}))), Inl{({==}, {==})})
    case F.H{} F.E{}:
      (A.le_refl(L.count(F.z_done(y), my(F.H{}))), Inl{({==}, {==})})
    case F.L{} F.A{}:
      (A.le_refl(L.count(F.z_done(y), my(F.L{}))), Inl{({==}, {==})})
    case F.L{} F.R{}:
      (A.le_refl(L.count(F.z_done(y), my(F.L{}))), Inl{({==}, {==})})
    case F.L{} F.H{}:
      (A.le_refl(L.count(F.z_done(y), my(F.L{}))), Inl{({==}, {==})})
    case F.L{} F.L{}:
      did_moves(t, ready, F.p_coal(F.pot(F.L{}, y)), F.p_sand(F.pot(F.L{}, y)), F.p_made(F.pot(F.L{}, y)), F.p_left(F.pot(F.L{}, y)), F.p_prog(F.pot(F.L{}, y)), a, s, Nat.add(m, n), left, qq, d, L.count(F.z_done(y), my(F.L{})), 1n+L.count(F.z_done(y), my(F.L{})), fr, {==}, h)
    case F.L{} F.E{}:
      (A.le_refl(L.count(F.z_done(y), my(F.L{}))), Inl{({==}, {==})})
    case F.E{} F.A{}:
      (A.le_refl(L.count(F.z_done(y), my(F.E{}))), Inl{({==}, {==})})
    case F.E{} F.R{}:
      (A.le_refl(L.count(F.z_done(y), my(F.E{}))), Inl{({==}, {==})})
    case F.E{} F.H{}:
      (A.le_refl(L.count(F.z_done(y), my(F.E{}))), Inl{({==}, {==})})
    case F.E{} F.L{}:
      (A.le_refl(L.count(F.z_done(y), my(F.E{}))), Inl{({==}, {==})})
    case F.E{} F.E{}:
      did_moves(t, ready, F.p_coal(F.pot(F.E{}, y)), F.p_sand(F.pot(F.E{}, y)), F.p_made(F.pot(F.E{}, y)), F.p_left(F.pot(F.E{}, y)), F.p_prog(F.pot(F.E{}, y)), a, s, Nat.add(m, n), left, qq, d, L.count(F.z_done(y), my(F.E{})), 1n+L.count(F.z_done(y), my(F.E{})), fr, {==}, h)

def still_moves(+e: Ff.Env, +ev: Ff.Ev, +w: F.Who, +y: F.Z, +q: {one(w, ev) == 0n : Nat}, +n: {Bk.at_still(ev) == True{} : Bool}, +does: Ff.Does(e, ev, y)) -> Moved(Ff.e_t(e), Bk.dial(w, Bk.till(y)), Bk.dial(w, Bk.till(Ff.after(e, ev, y))), one(w, ev), L.count(F.z_done(y), my(w)), L.count(F.z_done(Ff.after(e, ev, y)), my(w))):
  (seen_up(e, ev, y, my(w)), Inl{(q, Equal.cong(Bk.Till, U32, x => Bk.dial(w, x), Bk.till(Ff.after(e, ev, y)), Bk.till(y), Bk.quiet(e, ev, y, n, does)))})

def moves(+e: Ff.Env, ev: Ff.Ev, +w: F.Who, +y: F.Z, +fr: {L.count(F.z_done(y), Ff.at(ev)) == 0n : Nat}, +does: Ff.Does(e, ev, y)) -> Moved(Ff.e_t(e), Bk.dial(w, Bk.till(y)), Bk.dial(w, Bk.till(Ff.after(e, ev, y))), one(w, ev), L.count(F.z_done(y), my(w)), L.count(F.z_done(Ff.after(e, ev, y)), my(w))):
  match ev:
    case Ff.Cook{+v, Ov.Out{+a, +s, +m, +qq, +turn, +left, +d, +n, +strip, +woke, +g}}:
      cook_moves(w, v, Ff.e_t(e), F.had_of(Ff.e_b(e)), y, a, s, m, qq, turn, left, d, n, strip, woke, g, fr, M.fst(Ck.Did(Ff.e_t(e), F.had_of(Ff.e_b(e)), F.p_coal(F.pot(v, y)), F.p_sand(F.pot(v, y)), F.p_made(F.pot(v, y)), F.p_left(F.pot(v, y)), F.p_prog(F.pot(v, y)), a, s, Nat.add(m, n), left, qq, d), {Dr.many(F.s_due(strip)) == Nat.add(n, Dr.many(F.s_due(Fm.my_lane(Ov.src(v), y)))) : Nat}, does))
    case Ff.Coal{+s, +g}:
      still_moves(e, Ff.Coal{s, g}, w, y, {==}, {==}, does)
    case Ff.Roll{+v, +s, +sd}:
      still_moves(e, Ff.Roll{v, s, sd}, w, y, {==}, {==}, does)
    case Ff.End{}:
      still_moves(e, Ff.End{}, w, y, {==}, {==}, does)
    case Ff.Link{}:
      still_moves(e, Ff.Link{}, w, y, {==}, {==}, does)
    case Ff.Six{+m, +u}:
      still_moves(e, Ff.Six{m, u}, w, y, {==}, {==}, does)
    case Ff.Eight{+m, +u}:
      still_moves(e, Ff.Eight{m, u}, w, y, {==}, {==}, does)
    case Ff.Bare{+v}:
      still_moves(e, Ff.Bare{v}, w, y, {==}, {==}, does)
    case Ff.Outlet{+v}:
      still_moves(e, Ff.Outlet{v}, w, y, {==}, {==}, does)

def shown(ms: +List<Ff.Mark>, +w: F.Who, +e: Ff.Env, +z0: F.Z, +z: F.Z, runs: Ff.Runs(e, ms, z0, z)) -> Shown(Ff.e_t(e), Bk.dial(w, Bk.till(z0)), Bk.dial(w, Bk.till(z)), by(w, ms), L.count(F.z_done(z), my(w))):
  match ms:
    case Nil{}:
      %Equal.sym(F.Z, z, z0, runs) : Shown(Ff.e_t(e), Bk.dial(w, Bk.till(z0)), Bk.dial(w, Bk.till(_)), 0n, L.count(F.z_done(_), my(w)))
      Inl{({==}, {==})}
    case Con{Ff.Mark{+ev, +y}, +r}:
      (eq, (does, (fr, (fa, more)))) = runs
      %Equal.sym(F.Z, z, Ff.after(e, ev, y), eq) : Shown(Ff.e_t(e), Bk.dial(w, Bk.till(z0)), Bk.dial(w, Bk.till(_)), by(w, Con{Ff.Mark{ev, y}, r}), L.count(F.z_done(_), my(w)))
      shown_on(Ff.e_t(e), Bk.dial(w, Bk.till(z0)), Bk.dial(w, Bk.till(y)), Bk.dial(w, Bk.till(Ff.after(e, ev, y))), by(w, r), one(w, ev), L.count(F.z_done(y), my(w)), L.count(F.z_done(Ff.after(e, ev, y)), my(w)),
        shown(r, w, e, z0, y, more), moves(e, ev, w, y, fr, does))

# ---- The work goes into the silicon ----

def did_paid(+ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +q: U32, +d: Nat, h: Ck.Did(M.Nominal{}, ready, coal, sand, made, left, p, a, s, sum, l, q, d)) -> T.Le(Nat.add(Nat.mul(40n, made), Nat.add(l, d)), Nat.add(Nat.mul(40n, sum), left)):
  match h:
    case Inl{x}:
      (d0, (x1, (x2, (ll, (sm, (qp, x5)))))) = x
      %Equal.sym(Nat, d, 0n, d0) : T.Le(Nat.add(Nat.mul(40n, made), Nat.add(l, _)), Nat.add(Nat.mul(40n, sum), left))
      %Equal.sym(Nat, l, left, ll) : T.Le(Nat.add(Nat.mul(40n, made), Nat.add(_, 0n)), Nat.add(Nat.mul(40n, sum), left))
      %Equal.sym(Nat, sum, made, sm) : T.Le(Nat.add(Nat.mul(40n, made), Nat.add(left, 0n)), Nat.add(Nat.mul(40n, _), left))
      T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.V{1n}, T.K{0n}}}, T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}}, [], [made, left], Unit{}, {==})
    case Inr{Inl{x}}:
      (d1, (x1, (x2, (dn, (sm, qp))))) = x
      %Equal.sym(Nat, d, 1n, d1) : T.Le(Nat.add(Nat.mul(40n, made), Nat.add(l, _)), Nat.add(Nat.mul(40n, sum), left))
      %Equal.sym(Nat, left, 1n+l, dn) : T.Le(Nat.add(Nat.mul(40n, made), Nat.add(l, 1n)), Nat.add(Nat.mul(40n, sum), _))
      %Equal.sym(Nat, sum, made, sm) : T.Le(Nat.add(Nat.mul(40n, made), Nat.add(l, 1n)), Nat.add(Nat.mul(40n, _), 1n+l))
      T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.V{1n}, T.K{1n}}}, T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.K{1n}, T.V{1n}}}}, [], [made, l], Unit{}, {==})
    case Inr{Inr{x}}:
      (d1, (x1, (x2, ((l0, l39), (sm, qp))))) = x
      %Equal.sym(Nat, d, 1n, d1) : T.Le(Nat.add(Nat.mul(40n, made), Nat.add(l, _)), Nat.add(Nat.mul(40n, sum), left))
      %Equal.sym(Nat, left, 0n, l0) : T.Le(Nat.add(Nat.mul(40n, made), Nat.add(l, 1n)), Nat.add(Nat.mul(40n, sum), _))
      %Equal.sym(Nat, l, 39n, l39) : T.Le(Nat.add(Nat.mul(40n, made), Nat.add(_, 1n)), Nat.add(Nat.mul(40n, sum), 0n))
      %Equal.sym(Nat, sum, 1n+made, sm) : T.Le(Nat.add(Nat.mul(40n, made), Nat.add(39n, 1n)), Nat.add(Nat.mul(40n, _), 0n))
      T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.K{39n}, T.K{1n}}}, T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.K{0n}}}, [], [made], Unit{}, {==})

# d steps of work, from the till x to y.
def Paid(+d: Nat, +x: Bk.Till, +y: Bk.Till) -> Data:
  T.Le(Nat.add(d, Nat.add(Nat.mul(40n, Bk.t_s(x)), Bk.t_n(y))), Nat.add(Nat.mul(40n, Bk.t_s(y)), Bk.t_n(x)))

def paid_still(+x: Bk.Till) -> Paid(0n, x, x):
  A.le_refl(Nat.add(Nat.mul(40n, Bk.t_s(x)), Bk.t_n(x)))

def paid_on(+d: Nat, +b: Nat, +x: Bk.Till, +y: Bk.Till, +u: Bk.Till, +h: Paid(d, x, y), +g: Paid(b, y, u)) -> Paid(Nat.add(b, d), x, u):
  +sx = {Nat.mul(40n, Bk.t_s(x)) : Nat}
  +sy = {Nat.mul(40n, Bk.t_s(y)) : Nat}
  +su = {Nat.mul(40n, Bk.t_s(u)) : Nat}
  T.lin(T.Claim{T.Plus{T.Plus{T.V{1n}, T.V{0n}}, T.Plus{T.V{2n}, T.V{7n}}}, T.Plus{T.V{4n}, T.V{5n}}},
    [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{6n}}}, T.Plus{T.V{3n}, T.V{5n}}}, T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{3n}, T.V{7n}}}, T.Plus{T.V{4n}, T.V{6n}}}],
    [d, b, sx, sy, su, Bk.t_n(x), Bk.t_n(y), Bk.t_n(u)], (h, (g, Unit{})), {==})

def pay_a(+x: Nat, +a: Nat, +r: Nat, +h: Nat, +l: Nat, +e: Nat, +c: Nat, +j: Nat, +i: Nat, +m: Nat, +n: Nat, +left: Nat, +d: Nat, +oa: Nat, +or: Nat, +oh: Nat, +ol: Nat, +oe: Nat, +q: T.Le(Nat.add(Nat.mul(40n, a), Nat.add(left, d)), Nat.add(Nat.mul(40n, Nat.add(m, n)), oa))) -> T.Le(Nat.add(d, Nat.add(Nat.mul(40n, Bk.goods(x, a, r, h, l, e, c, j, i)), Bk.lefts(left, or, oh, ol, oe))), Nat.add(Nat.mul(40n, Bk.goods(x, m, r, h, l, e, c, Nat.add(n, j), i)), Bk.lefts(oa, or, oh, ol, oe))):
  T.lin(T.Claim{T.Plus{T.V{12n}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}, T.Plus{T.V{11n}, T.Plus{T.V{14n}, T.Plus{T.V{15n}, T.Plus{T.V{16n}, T.V{17n}}}}}}}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{9n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.Plus{T.V{10n}, T.V{7n}}, T.V{8n}}}}}}, T.Plus{T.V{13n}, T.Plus{T.V{14n}, T.Plus{T.V{15n}, T.Plus{T.V{16n}, T.V{17n}}}}}}},
    [T.Claim{T.Plus{T.Times{40n, T.V{1n}}, T.Plus{T.V{11n}, T.V{12n}}}, T.Plus{T.Times{40n, T.Plus{T.V{9n}, T.V{10n}}}, T.V{13n}}}], [x, a, r, h, l, e, c, j, i, m, n, left, d, oa, or, oh, ol, oe], (q, Unit{}), {==})

def pay_r(+x: Nat, +a: Nat, +r: Nat, +h: Nat, +l: Nat, +e: Nat, +c: Nat, +j: Nat, +i: Nat, +m: Nat, +n: Nat, +left: Nat, +d: Nat, +oa: Nat, +or: Nat, +oh: Nat, +ol: Nat, +oe: Nat, +q: T.Le(Nat.add(Nat.mul(40n, r), Nat.add(left, d)), Nat.add(Nat.mul(40n, Nat.add(m, n)), or))) -> T.Le(Nat.add(d, Nat.add(Nat.mul(40n, Bk.goods(x, a, r, h, l, e, c, j, i)), Bk.lefts(oa, left, oh, ol, oe))), Nat.add(Nat.mul(40n, Bk.goods(x, a, m, h, l, e, Nat.add(n, c), j, i)), Bk.lefts(oa, or, oh, ol, oe))):
  T.lin(T.Claim{T.Plus{T.V{12n}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}, T.Plus{T.V{13n}, T.Plus{T.V{11n}, T.Plus{T.V{15n}, T.Plus{T.V{16n}, T.V{17n}}}}}}}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{9n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.Plus{T.V{10n}, T.V{6n}}, T.Plus{T.V{7n}, T.V{8n}}}}}}, T.Plus{T.V{13n}, T.Plus{T.V{14n}, T.Plus{T.V{15n}, T.Plus{T.V{16n}, T.V{17n}}}}}}},
    [T.Claim{T.Plus{T.Times{40n, T.V{2n}}, T.Plus{T.V{11n}, T.V{12n}}}, T.Plus{T.Times{40n, T.Plus{T.V{9n}, T.V{10n}}}, T.V{14n}}}], [x, a, r, h, l, e, c, j, i, m, n, left, d, oa, or, oh, ol, oe], (q, Unit{}), {==})

def pay_h(+x: Nat, +a: Nat, +r: Nat, +h: Nat, +l: Nat, +e: Nat, +c: Nat, +j: Nat, +i: Nat, +m: Nat, +n: Nat, +left: Nat, +d: Nat, +oa: Nat, +or: Nat, +oh: Nat, +ol: Nat, +oe: Nat, +q: T.Le(Nat.add(Nat.mul(40n, h), Nat.add(left, d)), Nat.add(Nat.mul(40n, Nat.add(m, n)), oh))) -> T.Le(Nat.add(d, Nat.add(Nat.mul(40n, Bk.goods(x, a, r, h, l, e, c, j, i)), Bk.lefts(oa, or, left, ol, oe))), Nat.add(Nat.mul(40n, Bk.goods(x, a, r, m, l, e, c, j, Nat.add(n, i))), Bk.lefts(oa, or, oh, ol, oe))):
  T.lin(T.Claim{T.Plus{T.V{12n}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}, T.Plus{T.V{13n}, T.Plus{T.V{14n}, T.Plus{T.V{11n}, T.Plus{T.V{16n}, T.V{17n}}}}}}}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{9n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{10n}, T.V{8n}}}}}}}, T.Plus{T.V{13n}, T.Plus{T.V{14n}, T.Plus{T.V{15n}, T.Plus{T.V{16n}, T.V{17n}}}}}}},
    [T.Claim{T.Plus{T.Times{40n, T.V{3n}}, T.Plus{T.V{11n}, T.V{12n}}}, T.Plus{T.Times{40n, T.Plus{T.V{9n}, T.V{10n}}}, T.V{15n}}}], [x, a, r, h, l, e, c, j, i, m, n, left, d, oa, or, oh, ol, oe], (q, Unit{}), {==})

def pay_l(+x: Nat, +a: Nat, +r: Nat, +h: Nat, +l: Nat, +e: Nat, +c: Nat, +j: Nat, +i: Nat, +m: Nat, +n: Nat, +left: Nat, +d: Nat, +oa: Nat, +or: Nat, +oh: Nat, +ol: Nat, +oe: Nat, +q: T.Le(Nat.add(Nat.mul(40n, l), Nat.add(left, d)), Nat.add(Nat.mul(40n, Nat.add(m, n)), ol))) -> T.Le(Nat.add(d, Nat.add(Nat.mul(40n, Bk.goods(x, a, r, h, l, e, c, j, i)), Bk.lefts(oa, or, oh, left, oe))), Nat.add(Nat.mul(40n, Bk.goods(x, a, r, h, m, e, c, j, Nat.add(n, i))), Bk.lefts(oa, or, oh, ol, oe))):
  T.lin(T.Claim{T.Plus{T.V{12n}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}, T.Plus{T.V{13n}, T.Plus{T.V{14n}, T.Plus{T.V{15n}, T.Plus{T.V{11n}, T.V{17n}}}}}}}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{9n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{10n}, T.V{8n}}}}}}}, T.Plus{T.V{13n}, T.Plus{T.V{14n}, T.Plus{T.V{15n}, T.Plus{T.V{16n}, T.V{17n}}}}}}},
    [T.Claim{T.Plus{T.Times{40n, T.V{4n}}, T.Plus{T.V{11n}, T.V{12n}}}, T.Plus{T.Times{40n, T.Plus{T.V{9n}, T.V{10n}}}, T.V{16n}}}], [x, a, r, h, l, e, c, j, i, m, n, left, d, oa, or, oh, ol, oe], (q, Unit{}), {==})

def pay_e(+x: Nat, +a: Nat, +r: Nat, +h: Nat, +l: Nat, +e: Nat, +c: Nat, +j: Nat, +i: Nat, +m: Nat, +n: Nat, +left: Nat, +d: Nat, +oa: Nat, +or: Nat, +oh: Nat, +ol: Nat, +oe: Nat, +q: T.Le(Nat.add(Nat.mul(40n, e), Nat.add(left, d)), Nat.add(Nat.mul(40n, Nat.add(m, n)), oe))) -> T.Le(Nat.add(d, Nat.add(Nat.mul(40n, Bk.goods(x, a, r, h, l, e, c, j, i)), Bk.lefts(oa, or, oh, ol, left))), Nat.add(Nat.mul(40n, Bk.goods(x, a, r, h, l, m, Nat.add(n, c), j, i)), Bk.lefts(oa, or, oh, ol, oe))):
  T.lin(T.Claim{T.Plus{T.V{12n}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.V{8n}}}}}}, T.Plus{T.V{13n}, T.Plus{T.V{14n}, T.Plus{T.V{15n}, T.Plus{T.V{16n}, T.V{11n}}}}}}}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{9n}}}}}, T.Plus{T.Plus{T.V{10n}, T.V{6n}}, T.Plus{T.V{7n}, T.V{8n}}}}}}, T.Plus{T.V{13n}, T.Plus{T.V{14n}, T.Plus{T.V{15n}, T.Plus{T.V{16n}, T.V{17n}}}}}}},
    [T.Claim{T.Plus{T.Times{40n, T.V{5n}}, T.Plus{T.V{11n}, T.V{12n}}}, T.Plus{T.Times{40n, T.Plus{T.V{9n}, T.V{10n}}}, T.V{17n}}}], [x, a, r, h, l, e, c, j, i, m, n, left, d, oa, or, oh, ol, oe], (q, Unit{}), {==})

def cook_paid(v: F.Who, +ready: Bool, +y: F.Z, +a: Nat, +s: Nat, +m: Nat, +qq: U32, +turn: Nat, +left: Nat, +d: Nat, +n: Nat, +strip: F.Strip, +woke: Bool, +g: Fm.Trio, +h: Ck.Did(M.Nominal{}, ready, F.p_coal(F.pot(v, y)), F.p_sand(F.pot(v, y)), F.p_made(F.pot(v, y)), F.p_left(F.pot(v, y)), F.p_prog(F.pot(v, y)), a, s, Nat.add(m, n), left, qq, d), +mo: {Dr.many(F.s_due(strip)) == Nat.add(n, Dr.many(F.s_due(Fm.my_lane(Ov.src(v), y)))) : Nat}) -> Paid(d, Bk.till(y), Bk.till(Ov.after(v, y, Ov.Out{a, s, m, qq, turn, left, d, n, strip, woke, g}))):
  match v:
    case F.A{}:
      %Equal.sym(Nat, Bk.many(strip), Nat.add(n, Bk.many(F.z_j(y))), mo) : T.Le(Nat.add(d, Nat.add(Nat.mul(40n, Bk.t_s(Bk.till(y))), Bk.lefts(left, F.p_left(F.z_r(y)), F.p_left(F.z_h(y)), F.p_left(F.z_l(y)), F.p_left(F.z_e(y))))), Nat.add(Nat.mul(40n, Bk.goods(F.z_sold(y), m, F.p_made(F.z_r(y)), F.p_made(F.z_h(y)), F.p_made(F.z_l(y)), F.p_made(F.z_e(y)), Bk.many(F.z_c(y)), _, Bk.many(F.z_i(y)))), Bk.t_n(Bk.till(y))))
      pay_a(F.z_sold(y), F.p_made(F.z_a(y)), F.p_made(F.z_r(y)), F.p_made(F.z_h(y)), F.p_made(F.z_l(y)), F.p_made(F.z_e(y)), Bk.many(F.z_c(y)), Bk.many(F.z_j(y)), Bk.many(F.z_i(y)), m, n, left, d, F.p_left(F.z_a(y)), F.p_left(F.z_r(y)), F.p_left(F.z_h(y)), F.p_left(F.z_l(y)), F.p_left(F.z_e(y)), did_paid(ready, F.p_coal(F.pot(F.A{}, y)), F.p_sand(F.pot(F.A{}, y)), F.p_made(F.pot(F.A{}, y)), F.p_left(F.pot(F.A{}, y)), F.p_prog(F.pot(F.A{}, y)), a, s, Nat.add(m, n), left, qq, d, h))
    case F.R{}:
      %Equal.sym(Nat, Bk.many(strip), Nat.add(n, Bk.many(F.z_c(y))), mo) : T.Le(Nat.add(d, Nat.add(Nat.mul(40n, Bk.t_s(Bk.till(y))), Bk.lefts(F.p_left(F.z_a(y)), left, F.p_left(F.z_h(y)), F.p_left(F.z_l(y)), F.p_left(F.z_e(y))))), Nat.add(Nat.mul(40n, Bk.goods(F.z_sold(y), F.p_made(F.z_a(y)), m, F.p_made(F.z_h(y)), F.p_made(F.z_l(y)), F.p_made(F.z_e(y)), _, Bk.many(F.z_j(y)), Bk.many(F.z_i(y)))), Bk.t_n(Bk.till(y))))
      pay_r(F.z_sold(y), F.p_made(F.z_a(y)), F.p_made(F.z_r(y)), F.p_made(F.z_h(y)), F.p_made(F.z_l(y)), F.p_made(F.z_e(y)), Bk.many(F.z_c(y)), Bk.many(F.z_j(y)), Bk.many(F.z_i(y)), m, n, left, d, F.p_left(F.z_a(y)), F.p_left(F.z_r(y)), F.p_left(F.z_h(y)), F.p_left(F.z_l(y)), F.p_left(F.z_e(y)), did_paid(ready, F.p_coal(F.pot(F.R{}, y)), F.p_sand(F.pot(F.R{}, y)), F.p_made(F.pot(F.R{}, y)), F.p_left(F.pot(F.R{}, y)), F.p_prog(F.pot(F.R{}, y)), a, s, Nat.add(m, n), left, qq, d, h))
    case F.H{}:
      %Equal.sym(Nat, Bk.many(strip), Nat.add(n, Bk.many(F.z_i(y))), mo) : T.Le(Nat.add(d, Nat.add(Nat.mul(40n, Bk.t_s(Bk.till(y))), Bk.lefts(F.p_left(F.z_a(y)), F.p_left(F.z_r(y)), left, F.p_left(F.z_l(y)), F.p_left(F.z_e(y))))), Nat.add(Nat.mul(40n, Bk.goods(F.z_sold(y), F.p_made(F.z_a(y)), F.p_made(F.z_r(y)), m, F.p_made(F.z_l(y)), F.p_made(F.z_e(y)), Bk.many(F.z_c(y)), Bk.many(F.z_j(y)), _)), Bk.t_n(Bk.till(y))))
      pay_h(F.z_sold(y), F.p_made(F.z_a(y)), F.p_made(F.z_r(y)), F.p_made(F.z_h(y)), F.p_made(F.z_l(y)), F.p_made(F.z_e(y)), Bk.many(F.z_c(y)), Bk.many(F.z_j(y)), Bk.many(F.z_i(y)), m, n, left, d, F.p_left(F.z_a(y)), F.p_left(F.z_r(y)), F.p_left(F.z_h(y)), F.p_left(F.z_l(y)), F.p_left(F.z_e(y)), did_paid(ready, F.p_coal(F.pot(F.H{}, y)), F.p_sand(F.pot(F.H{}, y)), F.p_made(F.pot(F.H{}, y)), F.p_left(F.pot(F.H{}, y)), F.p_prog(F.pot(F.H{}, y)), a, s, Nat.add(m, n), left, qq, d, h))
    case F.L{}:
      %Equal.sym(Nat, Bk.many(strip), Nat.add(n, Bk.many(F.z_i(y))), mo) : T.Le(Nat.add(d, Nat.add(Nat.mul(40n, Bk.t_s(Bk.till(y))), Bk.lefts(F.p_left(F.z_a(y)), F.p_left(F.z_r(y)), F.p_left(F.z_h(y)), left, F.p_left(F.z_e(y))))), Nat.add(Nat.mul(40n, Bk.goods(F.z_sold(y), F.p_made(F.z_a(y)), F.p_made(F.z_r(y)), F.p_made(F.z_h(y)), m, F.p_made(F.z_e(y)), Bk.many(F.z_c(y)), Bk.many(F.z_j(y)), _)), Bk.t_n(Bk.till(y))))
      pay_l(F.z_sold(y), F.p_made(F.z_a(y)), F.p_made(F.z_r(y)), F.p_made(F.z_h(y)), F.p_made(F.z_l(y)), F.p_made(F.z_e(y)), Bk.many(F.z_c(y)), Bk.many(F.z_j(y)), Bk.many(F.z_i(y)), m, n, left, d, F.p_left(F.z_a(y)), F.p_left(F.z_r(y)), F.p_left(F.z_h(y)), F.p_left(F.z_l(y)), F.p_left(F.z_e(y)), did_paid(ready, F.p_coal(F.pot(F.L{}, y)), F.p_sand(F.pot(F.L{}, y)), F.p_made(F.pot(F.L{}, y)), F.p_left(F.pot(F.L{}, y)), F.p_prog(F.pot(F.L{}, y)), a, s, Nat.add(m, n), left, qq, d, h))
    case F.E{}:
      %Equal.sym(Nat, Bk.many(strip), Nat.add(n, Bk.many(F.z_c(y))), mo) : T.Le(Nat.add(d, Nat.add(Nat.mul(40n, Bk.t_s(Bk.till(y))), Bk.lefts(F.p_left(F.z_a(y)), F.p_left(F.z_r(y)), F.p_left(F.z_h(y)), F.p_left(F.z_l(y)), left))), Nat.add(Nat.mul(40n, Bk.goods(F.z_sold(y), F.p_made(F.z_a(y)), F.p_made(F.z_r(y)), F.p_made(F.z_h(y)), F.p_made(F.z_l(y)), m, _, Bk.many(F.z_j(y)), Bk.many(F.z_i(y)))), Bk.t_n(Bk.till(y))))
      pay_e(F.z_sold(y), F.p_made(F.z_a(y)), F.p_made(F.z_r(y)), F.p_made(F.z_h(y)), F.p_made(F.z_l(y)), F.p_made(F.z_e(y)), Bk.many(F.z_c(y)), Bk.many(F.z_j(y)), Bk.many(F.z_i(y)), m, n, left, d, F.p_left(F.z_a(y)), F.p_left(F.z_r(y)), F.p_left(F.z_h(y)), F.p_left(F.z_l(y)), F.p_left(F.z_e(y)), did_paid(ready, F.p_coal(F.pot(F.E{}, y)), F.p_sand(F.pot(F.E{}, y)), F.p_made(F.pot(F.E{}, y)), F.p_left(F.pot(F.E{}, y)), F.p_prog(F.pot(F.E{}, y)), a, s, Nat.add(m, n), left, qq, d, h))

def still_paid(+e: Ff.Env, +ev: Ff.Ev, +y: F.Z, +q: {Se.works(ev) == 0n : Nat}, +n: {Bk.at_still(ev) == True{} : Bool}, +does: Ff.Does(e, ev, y)) -> Paid(Se.works(ev), Bk.till(y), Bk.till(Ff.after(e, ev, y))):
  %Equal.sym(Nat, Se.works(ev), 0n, q) : Paid(_, Bk.till(y), Bk.till(Ff.after(e, ev, y)))
  %Equal.sym(Bk.Till, Bk.till(Ff.after(e, ev, y)), Bk.till(y), Bk.quiet(e, ev, y, n, does)) : Paid(0n, Bk.till(y), _)
  paid_still(Bk.till(y))

def pays(+e: Ff.Env, ev: Ff.Ev, +y: F.Z, +nm: {Ff.e_t(e) == M.Nominal{} : M.Timing}, +does: Ff.Does(e, ev, y)) -> Paid(Se.works(ev), Bk.till(y), Bk.till(Ff.after(e, ev, y))):
  match ev:
    case Ff.Cook{+v, Ov.Out{+a, +s, +m, +qq, +turn, +left, +d, +n, +strip, +woke, +g}}:
      (did, mo) = does
      cook_paid(v, F.had_of(Ff.e_b(e)), y, a, s, m, qq, turn, left, d, n, strip, woke, g, (%nm : Ck.Did(_, F.had_of(Ff.e_b(e)), F.p_coal(F.pot(v, y)), F.p_sand(F.pot(v, y)), F.p_made(F.pot(v, y)), F.p_left(F.pot(v, y)), F.p_prog(F.pot(v, y)), a, s, Nat.add(m, n), left, qq, d)
        did), mo)
    case Ff.Coal{+s, +g}:
      still_paid(e, Ff.Coal{s, g}, y, {==}, {==}, does)
    case Ff.Roll{+v, +s, +sd}:
      still_paid(e, Ff.Roll{v, s, sd}, y, {==}, {==}, does)
    case Ff.End{}:
      still_paid(e, Ff.End{}, y, {==}, {==}, does)
    case Ff.Link{}:
      still_paid(e, Ff.Link{}, y, {==}, {==}, does)
    case Ff.Six{+m, +u}:
      still_paid(e, Ff.Six{m, u}, y, {==}, {==}, does)
    case Ff.Eight{+m, +u}:
      still_paid(e, Ff.Eight{m, u}, y, {==}, {==}, does)
    case Ff.Bare{+v}:
      still_paid(e, Ff.Bare{v}, y, {==}, {==}, does)
    case Ff.Outlet{+v}:
      still_paid(e, Ff.Outlet{v}, y, {==}, {==}, does)

def paid(ms: +List<Ff.Mark>, +e: Ff.Env, +z0: F.Z, +z: F.Z, +nm: {Ff.e_t(e) == M.Nominal{} : M.Timing}, runs: Ff.Runs(e, ms, z0, z)) -> Paid(works_of(ms), Bk.till(z0), Bk.till(z)):
  match ms:
    case Nil{}:
      %Equal.sym(F.Z, z, z0, runs) : Paid(0n, Bk.till(z0), Bk.till(_))
      paid_still(Bk.till(z0))
    case Con{Ff.Mark{+ev, +y}, +r}:
      (eq, (+does, (fr, (fa, more)))) = runs
      %Equal.sym(F.Z, z, Ff.after(e, ev, y), eq) : Paid(works_of(Con{Ff.Mark{ev, y}, r}), Bk.till(z0), Bk.till(_))
      paid_on(works_of(r), Se.works(ev), Bk.till(z0), Bk.till(y), Bk.till(Ff.after(e, ev, y)), paid(r, e, z0, y, nm, more), pays(e, ev, y, nm, does))
