import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./FiveBook.bend as Bk
import ./FiveDusk.bend as Du
import ./FiveFacts.bend as Ff
import ./FiveOven.bend as Ov
import ./FiveSeam.bend as Se
import ./FiveState.bend as F
import ./FiveWork.bend as Wk
import ./Law.bend as L
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# Through the visits of one tick: the invariants for coal and sand (FiveSeam)
# hold after each, and the books close.

# ---- The lag ----

# How far the smelters are behind after the visits ms.
def lag_of(ms: +List<Ff.Mark>, +m: Nat, +lag: Nat) -> Nat:
  match ms:
    case Nil{}:
      lag
    case Con{Ff.Mark{ev, y}, r}:
      Nat.sub(lag_of(r, m, lag), Nat.mul(m, Se.works(ev)))

def sub_back(b: Bool, +x: Nat, +y: Nat, +is0: {Nat.is_le(y, x) == b : Bool}) -> T.Le(x, Nat.add(Nat.sub(x, y), y)):
  match b:
    case True{}:
      A.le_of_eq(x, Nat.add(Nat.sub(x, y), y), Equal.trans(Nat, x, Nat.add(y, Nat.sub(x, y)), Nat.add(Nat.sub(x, y), y), Equal.sym(Nat, Nat.add(y, Nat.sub(x, y)), x, A.add_sub_of_le(y, x, is0)), A.add_comm(y, Nat.sub(x, y))))
    case False{}:
      A.le_trans(x, y, Nat.add(Nat.sub(x, y), y), A.le_trans(x, 1n+x, y, A.le_succ(x), A.succ_le_of_lt(x, y, A.lt_of_le_false(y, x, is0))), A.le_add_l(Nat.sub(x, y), y))

def lag_low(ms: +List<Ff.Mark>, +m: Nat, +lag: Nat) -> T.Le(lag, Nat.add(lag_of(ms, m, lag), Nat.mul(m, Wk.works_of(ms)))):
  match ms:
    case Nil{}:
      A.le_add_r(lag, Nat.mul(m, 0n))
    case Con{Ff.Mark{+ev, +y}, +r}:
      %Equal.sym(Nat, Nat.mul(m, Nat.add(Se.works(ev), Wk.works_of(r))), Nat.add(Nat.mul(m, Se.works(ev)), Nat.mul(m, Wk.works_of(r))), A.mul_add(m, Se.works(ev), Wk.works_of(r))) : T.Le(lag, Nat.add(Nat.sub(lag_of(r, m, lag), Nat.mul(m, Se.works(ev))), _))
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}],
        [lag, lag_of(r, m, lag), Nat.sub(lag_of(r, m, lag), Nat.mul(m, Se.works(ev))), Nat.mul(m, Se.works(ev)), Nat.mul(m, Wk.works_of(r))],
        (lag_low(r, m, lag), (sub_back(Nat.is_le(Nat.mul(m, Se.works(ev)), lag_of(r, m, lag)), lag_of(r, m, lag), Nat.mul(m, Se.works(ev)), {==}), Unit{})), {==})

# ---- The invariants ----

def Both_hold(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, +x: Se.Spot) -> Data:
  M.Both(Coal(x), Sand(x))

def step_on(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, ~Fine: Ff.Ev -> Se.Spot -> Data, ~cv: Se.CoalVisits(~Coal, ~Sand, ~Fine), ~sv: Se.SandVisits(~Sand, ~Fine),
  +ev: Ff.Ev, +x: Se.Spot, +p: Se.Par(x), +v: Se.Visit(ev, x), h: Both_hold(~Coal, ~Sand, x)) -> Both_hold(~Coal, ~Sand, Se.visited(ev, x)):
  (+c, +s) = h
  +g = {cv(x, ev, p, c, s, v) : M.Both(Coal(Se.visited(ev, x)), Fine(ev, x))}
  (M.fst(Coal(Se.visited(ev, x)), Fine(ev, x), g), sv(x, ev, p, s, v, M.snd(Coal(Se.visited(ev, x)), Fine(ev, x), g)))

def walk(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, ~Fine: Ff.Ev -> Se.Spot -> Data, ~cv: Se.CoalVisits(~Coal, ~Sand, ~Fine), ~sv: Se.SandVisits(~Sand, ~Fine),
  ms: +List<Ff.Mark>, +f: Du.Fix, +m: Nat, +owed: Nat, +b: F.Beat, +c: Nat, +z0: F.Z, +lag: Nat, +gc: Nat, +gs: Nat, +p: Se.Par(Se.Spot{f, m, owed, b, c, z0, lag, gc, gs}), +h: Both_hold(~Coal, ~Sand, Se.Spot{f, m, owed, b, c, z0, lag, gc, gs}),
  +z: F.Z, runs: Ff.Runs(Du.env(f, b, c), ms, z0, z)) -> Both_hold(~Coal, ~Sand, Se.Spot{f, m, owed, b, c, z, lag_of(ms, m, lag), gc, gs}):
  match ms:
    case Nil{}:
      %Equal.sym(F.Z, z, z0, runs) : Both_hold(~Coal, ~Sand, Se.Spot{f, m, owed, b, c, _, lag, gc, gs})
      h
    case Con{Ff.Mark{+ev, +y}, +r}:
      (eq, (+does, (+fr, (+fa, more)))) = runs
      %Equal.sym(F.Z, z, Ff.after(Du.env(f, b, c), ev, y), eq) : Both_hold(~Coal, ~Sand, Se.Spot{f, m, owed, b, c, _, lag_of(Con{Ff.Mark{ev, y}, r}, m, lag), gc, gs})
      step_on(~Coal, ~Sand, ~Fine, ~cv, ~sv, ev, Se.Spot{f, m, owed, b, c, y, lag_of(r, m, lag), gc, gs}, p, (does, (fr, fa)), walk(~Coal, ~Sand, ~Fine, ~cv, ~sv, r, f, m, owed, b, c, z0, lag, gc, gs, p, h, y, more))

# ---- The dials ----

def all_by(+ms: +List<Ff.Mark>) -> Nat:
  Nat.add(Wk.by(F.A{}, ms), Nat.add(Wk.by(F.R{}, ms), Nat.add(Wk.by(F.H{}, ms), Nat.add(Wk.by(F.L{}, ms), Wk.by(F.E{}, ms)))))

def all_one(+ev: Ff.Ev) -> Nat:
  Nat.add(Wk.one(F.A{}, ev), Nat.add(Wk.one(F.R{}, ev), Nat.add(Wk.one(F.H{}, ev), Nat.add(Wk.one(F.L{}, ev), Wk.one(F.E{}, ev)))))

def one_is(ev: Ff.Ev) -> {Se.works(ev) == all_one(ev) : Nat}:
  match ev:
    case Ff.Cook{+w, +o}:
      match w:
        case F.A{}:
          Equal.sym(Nat, Nat.add(Ov.o_d(o), 0n), Ov.o_d(o), A.add_zero(Ov.o_d(o)))
        case F.R{}:
          Equal.sym(Nat, Nat.add(Ov.o_d(o), 0n), Ov.o_d(o), A.add_zero(Ov.o_d(o)))
        case F.H{}:
          Equal.sym(Nat, Nat.add(Ov.o_d(o), 0n), Ov.o_d(o), A.add_zero(Ov.o_d(o)))
        case F.L{}:
          Equal.sym(Nat, Nat.add(Ov.o_d(o), 0n), Ov.o_d(o), A.add_zero(Ov.o_d(o)))
        case F.E{}:
          {==}
    case Ff.Coal{s, g}:
      {==}
    case Ff.Roll{v, s, sd}:
      {==}
    case Ff.End{}:
      {==}
    case Ff.Link{}:
      {==}
    case Ff.Six{m, u}:
      {==}
    case Ff.Eight{m, u}:
      {==}
    case Ff.Bare{v}:
      {==}
    case Ff.Outlet{v}:
      {==}

def mix(+a: Nat, +r: Nat, +h: Nat, +l: Nat, +e: Nat, +u: Nat, +v: Nat, +w: Nat, +x: Nat, +y: Nat) -> {Nat.add(Nat.add(a, Nat.add(r, Nat.add(h, Nat.add(l, e)))), Nat.add(u, Nat.add(v, Nat.add(w, Nat.add(x, y))))) == Nat.add(Nat.add(a, u), Nat.add(Nat.add(r, v), Nat.add(Nat.add(h, w), Nat.add(Nat.add(l, x), Nat.add(e, y))))) : Nat}:
  A.le_antisym(Nat.add(Nat.add(a, Nat.add(r, Nat.add(h, Nat.add(l, e)))), Nat.add(u, Nat.add(v, Nat.add(w, Nat.add(x, y))))), Nat.add(Nat.add(a, u), Nat.add(Nat.add(r, v), Nat.add(Nat.add(h, w), Nat.add(Nat.add(l, x), Nat.add(e, y))))), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}, T.Plus{T.Plus{T.V{0n}, T.V{5n}}, T.Plus{T.Plus{T.V{1n}, T.V{6n}}, T.Plus{T.Plus{T.V{2n}, T.V{7n}}, T.Plus{T.Plus{T.V{3n}, T.V{8n}}, T.Plus{T.V{4n}, T.V{9n}}}}}}}, [], [a, r, h, l, e, u, v, w, x, y], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{5n}}, T.Plus{T.Plus{T.V{1n}, T.V{6n}}, T.Plus{T.Plus{T.V{2n}, T.V{7n}}, T.Plus{T.Plus{T.V{3n}, T.V{8n}}, T.Plus{T.V{4n}, T.V{9n}}}}}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [], [a, r, h, l, e, u, v, w, x, y], Unit{}, {==}))

def all_works(ms: +List<Ff.Mark>) -> {Wk.works_of(ms) == all_by(ms) : Nat}:
  match ms:
    case Nil{}:
      {==}
    case Con{Ff.Mark{+ev, +y}, +r}:
      %mix(Wk.one(F.A{}, ev), Wk.one(F.R{}, ev), Wk.one(F.H{}, ev), Wk.one(F.L{}, ev), Wk.one(F.E{}, ev), Wk.by(F.A{}, r), Wk.by(F.R{}, r), Wk.by(F.H{}, r), Wk.by(F.L{}, r), Wk.by(F.E{}, r)) : {Nat.add(Se.works(ev), Wk.works_of(r)) == _ : Nat}
      Wk.one_and(Se.works(ev), Wk.works_of(r), all_one(ev), all_by(r), one_is(ev), all_works(r))

# What the five dials show of a tick from z0 to z.
def show(+t: M.Timing, +w: F.Who, +z0: F.Z, +z: F.Z) -> Nat:
  M.ones(U32.is_eq(Bk.dial(w, Bk.till(z)), T.pace(t, Bk.dial(w, Bk.till(z0)))))

def shows(+t: M.Timing, +z0: F.Z, +z: F.Z) -> Nat:
  Nat.add(show(t, F.A{}, z0, z), Nat.add(show(t, F.R{}, z0, z), Nat.add(show(t, F.H{}, z0, z), Nat.add(show(t, F.L{}, z0, z), show(t, F.E{}, z0, z)))))

def seen_all(+t: M.Timing, +p0: U32, +p: U32, +d: Nat, +c: Nat, h: Wk.Shown(t, p0, p, d, c)) -> T.Le(d, M.ones(U32.is_eq(p, T.pace(t, p0)))):
  match h:
    case Inl{y}:
      (a, b) = y
      A.le_trans(d, 0n, M.ones(U32.is_eq(p, T.pace(t, p0))), A.le_of_eq(d, 0n, a), A.zero_le(M.ones(U32.is_eq(p, T.pace(t, p0)))))
    case Inr{y}:
      (a, (b, c1)) = y
      %Equal.sym(U32, p, T.pace(t, p0), b) : T.Le(d, M.ones(U32.is_eq(_, T.pace(t, p0))))
      %Equal.sym(Bool, U32.is_eq(T.pace(t, p0), T.pace(t, p0)), True{}, M.u32_same(T.pace(t, p0))) : T.Le(d, M.ones(_))
      A.le_of_eq(d, 1n, a)

def ones_most(b: Bool) -> T.Le(M.ones(b), 1n):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def seen_nom(+p0: U32, +p: U32, +d: Nat, +c: Nat, +r: Nat, +cr: Cr.Craft(M.Nominal{}, r, p0), h: Wk.Shown(M.Nominal{}, p0, p, d, c)) -> T.Le(M.ones(U32.is_eq(p, T.pace(M.Nominal{}, p0))), d):
  match h:
    case Inl{y}:
      (a, b) = y
      %Equal.sym(U32, p, p0, b) : T.Le(M.ones(U32.is_eq(_, T.pace(M.Nominal{}, p0))), d)
      %Equal.sym(Bool, U32.is_eq(p0, T.pace(M.Nominal{}, p0)), False{}, Cr.craft_still(r, p0, cr)) : T.Le(M.ones(_), d)
      A.zero_le(d)
    case Inr{y}:
      (a, b) = y
      %Equal.sym(Nat, d, 1n, a) : T.Le(M.ones(U32.is_eq(p, T.pace(M.Nominal{}, p0))), _)
      ones_most(U32.is_eq(p, T.pace(M.Nominal{}, p0)))

def add_all(+a: Nat, +r: Nat, +h: Nat, +l: Nat, +e: Nat, +u: Nat, +v: Nat, +w: Nat, +x: Nat, +y: Nat, +q0: T.Le(a, u), +q1: T.Le(r, v), +q2: T.Le(h, w), +q3: T.Le(l, x), +q4: T.Le(e, y)) -> T.Le(Nat.add(a, Nat.add(r, Nat.add(h, Nat.add(l, e)))), Nat.add(u, Nat.add(v, Nat.add(w, Nat.add(x, y))))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}, [T.Claim{T.V{0n}, T.V{5n}}, T.Claim{T.V{1n}, T.V{6n}}, T.Claim{T.V{2n}, T.V{7n}}, T.Claim{T.V{3n}, T.V{8n}}, T.Claim{T.V{4n}, T.V{9n}}], [a, r, h, l, e, u, v, w, x, y], (q0, (q1, (q2, (q3, (q4, Unit{}))))), {==})

# The dials show all the work.
def work_seen(+ms: +List<Ff.Mark>, +e: Ff.Env, +z0: F.Z, +z: F.Z, +runs: Ff.Runs(e, ms, z0, z)) -> T.Le(Wk.works_of(ms), shows(Ff.e_t(e), z0, z)):
  %Equal.sym(Nat, Wk.works_of(ms), all_by(ms), all_works(ms)) : T.Le(_, shows(Ff.e_t(e), z0, z))
  add_all(Wk.by(F.A{}, ms), Wk.by(F.R{}, ms), Wk.by(F.H{}, ms), Wk.by(F.L{}, ms), Wk.by(F.E{}, ms), show(Ff.e_t(e), F.A{}, z0, z), show(Ff.e_t(e), F.R{}, z0, z), show(Ff.e_t(e), F.H{}, z0, z), show(Ff.e_t(e), F.L{}, z0, z), show(Ff.e_t(e), F.E{}, z0, z),
    seen_all(Ff.e_t(e), Bk.dial(F.A{}, Bk.till(z0)), Bk.dial(F.A{}, Bk.till(z)), Wk.by(F.A{}, ms), L.count(F.z_done(z), Wk.my(F.A{})), Wk.shown(ms, F.A{}, e, z0, z, runs)),
    seen_all(Ff.e_t(e), Bk.dial(F.R{}, Bk.till(z0)), Bk.dial(F.R{}, Bk.till(z)), Wk.by(F.R{}, ms), L.count(F.z_done(z), Wk.my(F.R{})), Wk.shown(ms, F.R{}, e, z0, z, runs)),
    seen_all(Ff.e_t(e), Bk.dial(F.H{}, Bk.till(z0)), Bk.dial(F.H{}, Bk.till(z)), Wk.by(F.H{}, ms), L.count(F.z_done(z), Wk.my(F.H{})), Wk.shown(ms, F.H{}, e, z0, z, runs)),
    seen_all(Ff.e_t(e), Bk.dial(F.L{}, Bk.till(z0)), Bk.dial(F.L{}, Bk.till(z)), Wk.by(F.L{}, ms), L.count(F.z_done(z), Wk.my(F.L{})), Wk.shown(ms, F.L{}, e, z0, z, runs)),
    seen_all(Ff.e_t(e), Bk.dial(F.E{}, Bk.till(z0)), Bk.dial(F.E{}, Bk.till(z)), Wk.by(F.E{}, ms), L.count(F.z_done(z), Wk.my(F.E{})), Wk.shown(ms, F.E{}, e, z0, z, runs)))

# In nominal time they show no more.
def Crafts(+t: M.Timing, +z: F.Z) -> Data:
  M.Both(Cr.Craft(t, F.p_left(F.z_a(z)), F.p_prog(F.z_a(z))), M.Both(Cr.Craft(t, F.p_left(F.z_r(z)), F.p_prog(F.z_r(z))), M.Both(Cr.Craft(t, F.p_left(F.z_h(z)), F.p_prog(F.z_h(z))), M.Both(Cr.Craft(t, F.p_left(F.z_l(z)), F.p_prog(F.z_l(z))), Cr.Craft(t, F.p_left(F.z_e(z)), F.p_prog(F.z_e(z)))))))

def work_most(+ms: +List<Ff.Mark>, +e: Ff.Env, +z0: F.Z, +z: F.Z, +nm: {Ff.e_t(e) == M.Nominal{} : M.Timing}, +runs: Ff.Runs(e, ms, z0, z), cs: Crafts(M.Nominal{}, z0)) -> T.Le(shows(M.Nominal{}, z0, z), Wk.works_of(ms)):
  (+ca, (+cr, (+ch, (+cl, ce)))) = cs
  %Equal.sym(Nat, Wk.works_of(ms), all_by(ms), all_works(ms)) : T.Le(shows(M.Nominal{}, z0, z), _)
  add_all(show(M.Nominal{}, F.A{}, z0, z), show(M.Nominal{}, F.R{}, z0, z), show(M.Nominal{}, F.H{}, z0, z), show(M.Nominal{}, F.L{}, z0, z), show(M.Nominal{}, F.E{}, z0, z), Wk.by(F.A{}, ms), Wk.by(F.R{}, ms), Wk.by(F.H{}, ms), Wk.by(F.L{}, ms), Wk.by(F.E{}, ms),
    seen_nom(F.p_prog(F.z_a(z0)), F.p_prog(F.z_a(z)), Wk.by(F.A{}, ms), L.count(F.z_done(z), Wk.my(F.A{})), F.p_left(F.z_a(z0)), ca, (%nm : Wk.Shown(_, F.p_prog(F.z_a(z0)), F.p_prog(F.z_a(z)), Wk.by(F.A{}, ms), L.count(F.z_done(z), Wk.my(F.A{})))
      Wk.shown(ms, F.A{}, e, z0, z, runs))),
    seen_nom(F.p_prog(F.z_r(z0)), F.p_prog(F.z_r(z)), Wk.by(F.R{}, ms), L.count(F.z_done(z), Wk.my(F.R{})), F.p_left(F.z_r(z0)), cr, (%nm : Wk.Shown(_, F.p_prog(F.z_r(z0)), F.p_prog(F.z_r(z)), Wk.by(F.R{}, ms), L.count(F.z_done(z), Wk.my(F.R{})))
      Wk.shown(ms, F.R{}, e, z0, z, runs))),
    seen_nom(F.p_prog(F.z_h(z0)), F.p_prog(F.z_h(z)), Wk.by(F.H{}, ms), L.count(F.z_done(z), Wk.my(F.H{})), F.p_left(F.z_h(z0)), ch, (%nm : Wk.Shown(_, F.p_prog(F.z_h(z0)), F.p_prog(F.z_h(z)), Wk.by(F.H{}, ms), L.count(F.z_done(z), Wk.my(F.H{})))
      Wk.shown(ms, F.H{}, e, z0, z, runs))),
    seen_nom(F.p_prog(F.z_l(z0)), F.p_prog(F.z_l(z)), Wk.by(F.L{}, ms), L.count(F.z_done(z), Wk.my(F.L{})), F.p_left(F.z_l(z0)), cl, (%nm : Wk.Shown(_, F.p_prog(F.z_l(z0)), F.p_prog(F.z_l(z)), Wk.by(F.L{}, ms), L.count(F.z_done(z), Wk.my(F.L{})))
      Wk.shown(ms, F.L{}, e, z0, z, runs))),
    seen_nom(F.p_prog(F.z_e(z0)), F.p_prog(F.z_e(z)), Wk.by(F.E{}, ms), L.count(F.z_done(z), Wk.my(F.E{})), F.p_left(F.z_e(z0)), ce, (%nm : Wk.Shown(_, F.p_prog(F.z_e(z0)), F.p_prog(F.z_e(z)), Wk.by(F.E{}, ms), L.count(F.z_done(z), Wk.my(F.E{})))
      Wk.shown(ms, F.E{}, e, z0, z, runs))))

# The machine's own count of the work is the same.
def dials(+z: F.Z) -> +List<U32>:
  [F.p_prog(F.z_a(z)), F.p_prog(F.z_r(z)), F.p_prog(F.z_h(z)), F.p_prog(F.z_l(z)), F.p_prog(F.z_e(z))]

def dials_are(+b: F.Beat, +z: F.Z) -> {L.clocks(F.cells(b, z)) == dials(z) : +List<U32>}:
  {==}

def counted(+t: M.Timing, +z0: F.Z, +z: F.Z) -> {T.paced(t, dials(z0), dials(z)) == shows(t, z0, z) : Nat}:
  Equal.cong(Nat, Nat, x => Nat.add(show(t, F.A{}, z0, z), Nat.add(show(t, F.R{}, z0, z), Nat.add(show(t, F.H{}, z0, z), Nat.add(show(t, F.L{}, z0, z), x)))), Nat.add(show(t, F.E{}, z0, z), 0n), show(t, F.E{}, z0, z), A.add_zero(show(t, F.E{}, z0, z)))
