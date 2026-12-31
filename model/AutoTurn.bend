import Base
import ./Arith.bend as A
import ./AutoFire.bend as Fi
import ./AutoGoes.bend as Go
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoScene.bend as Sc
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoTally.bend as Ta
import ./AutoVisit.bend as Vi
import ./Blocks.bend as B
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./Timing.bend as T

# The updates of one tick, one block after another, until nothing is left to do.

def fresh_go(b: Bool, +n: Nat, +i: Nat, +e: {Nat.add(M.ones(Nat.is_eq(i, i)), n) == M.ones(b) : Nat}) -> {b == True{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      +e2 = {(%A.is_eq_refl(i) : {Nat.add(M.ones(_), n) == 0n : Nat}
        e) : {1n+n == 0n : Nat}}
      Empty.absurd({False{} == True{} : Bool}, A.false_true(A.le_of_eq(1n+n, 0n, e2)))

def fresh_in(+i: Nat, +x: Sp.Spot, +c: B.Cell, +todo: +List<Nat>, +done: +List<Nat>, h: Sp.Queue(i, x, c, i <> todo, done)) -> {Sp.fresh_of(x) == True{} : Bool}:
  (a, b) = h
  fresh_go(Sp.fresh_of(x), L.count(todo, i), i, a)

def visit_kind(x: Sp.Spot, +e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +get: {List.get(&2, Sp.Spot, xs, i) == Some{x} : Maybe<&2, Sp.Spot>}, +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}, +go: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>}, +si: Sc.Site(e, i, p, x), +fit: Sp.Fit(S.h_r(e), p, x, c, c0), +q: Sp.Queue(i, x, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w)), +fr: {Sp.fresh_of(x) == True{} : Bool}) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{p}, c, S.h_parts(e), t, i, w))):
  match x:
    case Sp.Melt{True{}, +did, +o, +g, +coal, +sand, +made, +steps, +rest}:
      Vi.visit_melt(e, t, z, v, top, n, xs, w, i, p, c, c0, did, o, g, coal, sand, made, steps, rest, fi, st, ou, fu, le, get, gp, go, si, fit)
    case Sp.Melt{False{}, +did, +o, +g, +coal, +sand, +made, +steps, +rest}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{p}, c, S.h_parts(e), t, i, w))), M.clash(fr))
    case Sp.Head{True{}, +item, +quick, +due, +gg}:
      Vi.visit_head(e, t, z, v, top, n, xs, w, i, p, c, c0, item, quick, due, gg, fi, st, ou, fu, le, get, gp, go, si, fit)
    case Sp.Head{False{}, +item, +quick, +due, +gg}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{p}, c, S.h_parts(e), t, i, w))), M.clash(fr))
    case Sp.Drain{True{}, +quick, +side, +due, +s}:
      Vi.visit_drain(e, t, z, v, top, n, xs, w, i, p, c, c0, quick, side, due, s, fi, st, ou, fu, le, get, gp, go, si, fit)
    case Sp.Drain{False{}, +quick, +side, +due, +s}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{p}, c, S.h_parts(e), t, i, w))), M.clash(fr))
    case Sp.Idle{True{}}:
      Vi.visit_idle(e, t, z, v, top, n, xs, w, i, p, c, c0, fi, st, ou, fu, le, get, gp, go, si, fit)
    case Sp.Link{True{}, +lit, +lk, +odd, +had, +far}:
      Vi.visit_link(e, t, z, v, top, n, xs, w, i, p, c, c0, lit, lk, odd, had, far, fi, st, ou, fu, le, get, gp, gc, go, si, fit, q)
    case Sp.Tail{True{}, +lit, +lk, +lr, +lh, +from}:
      Vi.visit_tail(e, t, z, v, top, n, xs, w, i, p, c, c0, lit, lk, lr, lh, from, fi, st, ou, fu, le, get, gp, gc, go, si, fit, q)
    case Sp.Idle{False{}}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{p}, c, S.h_parts(e), t, i, w))), M.clash(fr))
    case Sp.Link{False{}, +lit, +lk, +odd, +had, +far}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{p}, c, S.h_parts(e), t, i, w))), M.clash(fr))
    case Sp.Tail{False{}, +lit, +lk, +lr, +lh, +from}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{p}, c, S.h_parts(e), t, i, w))), M.clash(fr))
    case Sp.Rest{}:
      Empty.absurd(Sc.After(e, B.warm_of(t), v, 2n+n, top, B.settle(i, B.update(Some{p}, c, S.h_parts(e), t, i, w))), M.clash(fr))

def visit_at(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +x: Sp.Spot, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +get: {List.get(&2, Sp.Spot, xs, i) == Some{x} : Maybe<&2, Sp.Spot>}, +p: B.Part, +c: B.Cell, +c0: B.Cell, +g1: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +g2: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}, +g3: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>}, +fit: Sp.Fit(S.h_r(e), p, x, c, c0), +q: Sp.Queue(i, x, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w))) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, B.visit(List.get(&2, B.Cell, B.cells_of(w), i), List.get(&2, B.Part, S.h_parts(e), i), S.h_parts(e), t, i, w)):
  %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(w), i), Some{c}, g2) : Sc.After(e, B.warm_of(t), v, 2n+n, top, B.visit(_, List.get(&2, B.Part, S.h_parts(e), i), S.h_parts(e), t, i, w))
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, S.h_parts(e), i), Some{p}, g1) : Sc.After(e, B.warm_of(t), v, 2n+n, top, B.visit(Some{c}, _, S.h_parts(e), t, i, w))
  visit_kind(x, e, t, z, v, top, n, xs, w, i, p, c, c0, fi, st, ou, fu, le, get, g1, g2, g3, Sc.firm_site(e, t, z, Some{i}, xs, w, i, p, x, g1, get, st, fi), fit, q, fresh_in(i, x, c, Se.todo_of(w), Se.done_of(w), q))

def visit_found(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +x: Sp.Spot, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +get: {List.get(&2, Sp.Spot, xs, i) == Some{x} : Maybe<&2, Sp.Spot>}, fo: Sp.Found(S.h_r(e), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), i, i, x, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, B.visit(List.get(&2, B.Cell, B.cells_of(w), i), List.get(&2, B.Part, S.h_parts(e), i), S.h_parts(e), t, i, w)):
  (p, r1) = fo
  (c, r2) = r1
  (c0, r3) = r2
  (gl, r4) = r3
  (g1, g23) = gl
  (g2, g3) = g23
  (fit, q) = r4
  visit_at(e, t, z, v, top, n, xs, w, i, x, fi, st, ou, fu, le, get, p, c, c0, g1, g2, g3, fit, q)

def visit_lives(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w), h: S.Lives(xs, i)) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, B.visit(List.get(&2, B.Cell, B.cells_of(w), i), List.get(&2, B.Part, S.h_parts(e), i), S.h_parts(e), t, i, w)):
  (+x, h1) = h
  (+get, l) = h1
  visit_found(e, t, z, v, top, n, xs, w, i, x, fi, st, ou, fu, le, get, Fi.found(e, Some{i}, xs, w, i, x, get, st))

law visit_is:
  for +e: S.Hall
  for +t: B.Tick
  for +z: Pu.Sizes
  for +v: Sc.Eve
  for +top: Nat
  for +n: Nat
  for +xs: +List<Sp.Spot>
  for +w: B.Work
  for +i: Nat
  for +fi: Sc.Firm(e, t, z)
  for +st: Pu.Stand(e, Some{i}, xs, w)
  for +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n)
  for +fu: Pu.Fuel(n, top, w)
  for +le: Sc.Level(e, B.warm_of(t), v, xs, w)
  Sc.After(e, B.warm_of(t), v, 2n+n, top, B.visit(List.get(&2, B.Cell, B.cells_of(w), i), List.get(&2, B.Part, S.h_parts(e), i), S.h_parts(e), t, i, w))

def visit_is(e, t, z, v, top, n, xs, w, i, fi, st, ou, fu, le):
  visit_lives(e, t, z, v, top, n, xs, w, i, fi, st, ou, fu, le, S.known_get(xs, i,
    (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(xs), Pl.p_kinds(S.h_p(e)), Go.stand_kinds(e, Some{i}, xs, w, st)) : M.Yes(S.known(_, i))
      S.all_head(i, Se.todo_of(w), Pl.p_kinds(S.h_p(e)), S.b_todo(e, xs, B.cells_of(w), i <> Se.todo_of(w), Se.done_of(w), Fi.in_todo(e, Some{i}, xs, w, st))))))

# ---- All of them ----

type Scene is Data:
  Scene{e: S.Hall, t: B.Tick, z: Pu.Sizes, v: Sc.Eve, top: Nat}

def hall(u: Scene) -> Or.Hall:
  match u:
    case Scene{+e, t, z, v, top}:
      Or.Hall{S.h_parts(e), t}

# n: the fuel that is left.
def Going(u: Scene, +n: Nat, +w: B.Work) -> Data:
  match u:
    case Scene{+e, +t, +z, +v, +top}:
      M.Both(Sc.Firm(e, t, z), Sc.After(e, B.warm_of(t), v, n, top, w))

# When nothing is left to do.
def Over(u: Scene, +w: B.Work) -> Data:
  match u:
    case Scene{+e, +t, +z, +v, +top}:
      M.Both({Se.todo_of(w) == Nil{} : +List<Nat>}, Sigma<&2, &2, Nat, +n => Sc.After(e, B.warm_of(t), v, n, top, w)>)

def popped(f: Nat, +l: Nat, +c: Nat, +h: T.Le(Nat.add(Nat.mul(3n, 1n+l), c), 1n+f)) -> Sigma<&2, &2, Nat, +n => M.Both({f == 2n+n : Nat}, T.Le(Nat.add(Nat.mul(3n, l), c), n))>:
  match f:
    case 0n:
      Empty.absurd(Sigma<&2, &2, Nat, +n => M.Both({0n == 2n+n : Nat}, T.Le(Nat.add(Nat.mul(3n, l), c), n))>, A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.Times{3n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}, T.K{1n}}], [l, c], (h, Unit{}), {==})))
    case 1n:
      Empty.absurd(Sigma<&2, &2, Nat, +n => M.Both({1n == 2n+n : Nat}, T.Le(Nat.add(Nat.mul(3n, l), c), n))>, A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.Times{3n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}, T.K{2n}}], [l, c], (h, Unit{}), {==})))
    case 2n++g:
      (g, ({==}, T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Times{3n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.K{3n}, T.V{2n}}}], [l, c, g], (h, Unit{}), {==})))

def turn_go(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +f: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +fi: Sc.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  h: Sigma<&2, &2, Nat, +n => M.Both({f == 2n+n : Nat}, Pu.Fuel(n, top, w))>) -> Going(Scene{e, t, z, v, top}, f, B.visit(List.get(&2, B.Cell, B.cells_of(w), i), List.get(&2, B.Part, S.h_parts(e), i), S.h_parts(e), t, i, w)):
  (+n, h1) = h
  (+ef, fu) = h1
  %Equal.sym(Nat, f, 2n+n, ef) : Going(Scene{e, t, z, v, top}, _, B.visit(List.get(&2, B.Cell, B.cells_of(w), i), List.get(&2, B.Part, S.h_parts(e), i), S.h_parts(e), t, i, w))
  (fi, visit_is(e, t, z, v, top, n, xs, w, i, fi, st, ou, fu, le))

def fuel_go(+n: Nat, +top: Nat, +cells: +List<B.Cell>, +todo: +List<Nat>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +f: Nat, +b: T.Le(Nat.add(Nat.add(1n+M.len(todo), M.len(done)), S.naps(cells)), 1n+top),
  h: Sigma<&2, &2, Nat, +n => M.Both({f == 2n+n : Nat}, T.Le(Nat.add(Nat.mul(3n, M.len(todo)), Nat.mul(2n, S.naps(cells))), n))>) -> Sigma<&2, &2, Nat, +n => M.Both({f == 2n+n : Nat}, Pu.Fuel(n, top, B.Work{cells, done, todo, sold, wrong, lost}))>:
  (+m, h1) = h
  (ef, le) = h1
  (m, (ef, (le, b)))

def level_pop(+e: S.Hall, +warm: Bool, v: Sc.Eve, +xs: +List<Sp.Spot>, +cells: +List<B.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +more: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, h: Sc.Level(e, warm, v, xs, B.Work{cells, done, more, sold, wrong, lost})) -> Sc.Level(e, warm, v, xs, B.Work{cells, done, todo, sold, wrong, lost}):
  match v:
    case Sc.Eve{+c, +s, +w}:
      h

def turn(u: Scene, +f: Nat, w: B.Work, +h: Going(u, 1n+f, w), +m: {Or.more(w) == True{} : Bool}) -> Going(u, f, Or.next(Or.parts_of(hall(u)), Or.tick_of(hall(u)), w)):
  match u w:
    case Scene{+e, +t, +z, +v, +top} B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      Empty.absurd(Going(Scene{e, t, z, v, top}, f, B.Work{cells, done, Nil{}, sold, wrong, lost}), M.clash(m))
    case Scene{+e, +t, +z, +v, +top} B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      (fi, h1) = h
      (+xs, h2) = h1
      (st, h3) = h2
      (ou, h4) = h3
      (fu, le) = h4
      (a, b) = fu
      turn_go(e, t, z, v, top, f, xs, B.Work{cells, done, rest, sold, wrong, lost}, i, fi, st, ou, level_pop(e, B.warm_of(t), v, xs, cells, done, rest, i <> rest, sold, wrong, lost, le), fuel_go(f, top, cells, rest, done, sold, wrong, lost, f, b, popped(f, M.len(rest), Nat.mul(2n, S.naps(cells)), a)))

def over(u: Scene, +n: Nat, w: B.Work, +h: Going(u, n, w), +m: {Or.more(w) == False{} : Bool}) -> Over(u, w):
  match u w:
    case Scene{+e, +t, +z, +v, +top} B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      (fi, af) = h
      ({==}, (n, af))
    case Scene{+e, +t, +z, +v, +top} B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      Empty.absurd(Over(Scene{e, t, z, v, top}, B.Work{cells, done, i <> rest, sold, wrong, lost}), A.true_false(m))

def short(u: Scene, w: B.Work, +h: Going(u, 0n, w), +m: {Or.more(w) == True{} : Bool}, +y: B.Work) -> Over(u, y):
  match u w:
    case Scene{+e, +t, +z, +v, +top} B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      Empty.absurd(Over(Scene{e, t, z, v, top}, y), M.clash(m))
    case Scene{+e, +t, +z, +v, +top} B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      (fi, h1) = h
      (+xs, h2) = h1
      (st, h3) = h2
      (ou, h4) = h3
      (fu, le) = h4
      (a, b) = fu
      Empty.absurd(Over(Scene{e, t, z, v, top}, y), A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.Times{3n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}, T.K{0n}}], [M.len(rest), Nat.mul(2n, S.naps(cells))], (a, Unit{}), {==})))

law runs_is:
  for +fuel: Nat
  for +u: Scene
  for +w: B.Work
  for +h: Going(u, fuel, w)
  Over(u, B.run(fuel, Or.parts_of(hall(u)), Or.tick_of(hall(u)), w))

def runs_is(fuel, u, w, h):
  Or.run_is(~Scene, ~(u => n => w => Going(u, n, w)), ~(u => w => Over(u, w)), ~hall, ~(+u => +n => +w => +h => +m => turn(u, n, w, h, m)), ~(+u => +n => +w => +h => +m => over(u, n, w, h, m)), ~(+u => +w => +h => +m => +y => short(u, w, h, m, y)), fuel, u, w, h)
