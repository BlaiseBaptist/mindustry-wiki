
# ---- All smelters, and all blocks, in one tick ----

# The smelter waits for update number 1 + t with its clock on one of the first 1 + t places, or has just had it.
def phased(+t: Nat, +j: Nat, +w: B.Work) -> Bool:
  V.placed(V.Awaits{}, V.Young{t}, j, w) || V.placed(V.Updated{}, V.Young{1n+t}, j, w)

# Every smelter is on Nominal timing.
def even(p: B.Part) -> Bool:
  match p:
    case B.Oven{on, gain, full, near}:
      U32.is_eq(gain, 1) && U32.is_eq(full, 40)
    case o:
      True{}

def evens(ps: +List<B.Part>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, r}:
      even(p) && evens(r)

def even_at(p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case None{}:
      True{}
    case Some{p}:
      even(p)

def evens_get(ps: +List<B.Part>, i: Nat, +h: M.Yes(evens(ps))) -> M.Yes(even_at(List.get(&2, B.Part, ps, i))):
  match ps i:
    case Nil{} i:
      {==}
    case Con{+p, +r} 0n:
      M.left(even(p), evens(r), h)
    case Con{+p, +r} 1n+k:
      evens_get(r, k, M.right(even(p), evens(r), h))

def no_young(p: Maybe<&2, B.Part>, b: Bool) -> Bool:
  match p:
    case Some{p}:
      dull(p) || b
    case None{}:
      True{}

def marks_at(+parts: +List<B.Part>, +i: Nat, +p: Maybe<&2, B.Part>, +ep: {List.get(&2, B.Part, parts, i) == p : Maybe<&2, B.Part>}) -> {List.get(&2, H.Mark, raws(parts), i) == some_part(p) : Maybe<&2, H.Mark>}:
  %ep : {List.get(&2, H.Mark, raws(parts), i) == some_part(_) : Maybe<&2, H.Mark>}
  raws_get(parts, i)

# A new cell for block i that holds no silicon.
def put_clean(+c: B.Cell, +i: Nat, +p: B.Part, +w: B.Work, +parts: +List<B.Part>, +hw: M.Yes(H.sane(parts, raws(parts), w)), +ep: {List.get(&2, B.Part, parts, i) == Some{p} : Maybe<&2, B.Part>},
  +hc: M.Yes(H.hold(parts, raws(parts), i, p, rawm(), c)), +mz: {H.mass(p, rawm(), c) == 0n : Nat}) -> M.Yes(H.sane(parts, raws(parts), B.settle(i, B.Moved{c, w}))):
  +ms = raws(parts)
  +c0 = H.mass_at(parts, ms, B.cells_of(w), i)
  +b = Nat.add(c0, H.pay(p, rawm()))
  H.turn_sane(parts, ms, w, H.pay(p, rawm()), B.settle(i, B.Moved{c, w}),
    H.settle_ok(B.Moved{c, w}, parts, ms, i, p, rawm(), w, c0, ep, marks_at(parts, i, Some{p}, ep), {==},
      H.kept_same(parts, ms, i, p, rawm(), w, b, c, hw, hc, (%Equal.sym(Nat, H.mass(p, rawm(), c), 0n, mz) : T.Le(_, b)
        A.zero_le(b)))))

def no_mass(on: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +coal: Nat, +sand: Nat, +p: U32, +turn: Nat) -> {H.mass(B.Oven{on, gain, full, near}, rawm(), B.Smelt{coal, sand, 0n, p, turn}) == 0n : Nat}:
  match on:
    case True{}:
      {==}
    case False{}:
      {==}

# What holds after the update of a smelter in its first craft.
def Kept(+parts: +List<B.Part>, +t: Nat, +i: Nat, +u: B.Work) -> Data:
  M.Both(M.Yes(V.placed(V.Updated{}, V.Young{1n+t}, i, u)), M.Yes(H.sane(parts, raws(parts), u)))

def eq_nat0(n: Nat, +h: M.Yes(Nat.is_eq(n, 0n))) -> {n == 0n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+m:
      H.no_yes({1n+m == 0n : Nat}, h)

def kept_oven(+c: Nat, +s: Nat, +made: Nat, +p: U32, +turn: Nat, +w: B.Work, +parts: +List<B.Part>, +t: Nat, +d: Nat, +i: Nat, +on: Bool, +gain: U32, +full: U32, +near: +List<B.Way>,
  +en: {Nat.add(d, 2n+t) == 40n : Nat}, +hw: M.Yes(H.sane(parts, raws(parts), w)), +ep: {List.get(&2, B.Part, parts, i) == Some{B.Oven{on, gain, full, near}} : Maybe<&2, B.Part>},
  +hm: M.Yes(V.placed(V.Midway{}, V.Young{t}, i, w)), +mz: {made == 0n : Nat}, +hs: M.Yes(H.seated(2n+t, p))) -> Kept(parts, t, i, B.settle(i, B.Moved{B.Smelt{c, s, made, p, turn}, w})):
  %Equal.sym(Nat, made, 0n, mz) : Kept(parts, t, i, B.settle(i, B.Moved{B.Smelt{c, s, _, p, turn}, w}))
  +pt = {B.Oven{on, gain, full, near} : B.Part}
  +x = {B.Smelt{c, s, 0n, p, turn} : B.Cell}
  (own_awake(x, i, w, V.Young{t}, V.Young{1n+t}, hm, hs, {==}, {==}),
    put_clean(x, i, pt, w, parts, hw, ep,
      M.joined(H.store_ok(rawk(), c, s, 0n), H.imp(H.timed(pt), H.seated(40n, p)), M.joined(H.imp(H.some(c), True{}), H.imp(H.some(s), True{}) && True{}, imp_true(H.some(c), True{}, {==}), M.joined(H.imp(H.some(s), True{}), True{}, imp_true(H.some(s), True{}, {==}), {==})),
        imp_true(H.timed(pt), H.seated(40n, p), (%en : M.Yes(H.seated(_, p))
          seated_more(d, 2n+t, p, hs)))),
      no_mass(on, gain, full, near, c, s, p, turn)))

def kept_still(r: B.Moved, +w: B.Work, +parts: +List<B.Part>, +t: Nat, +d: Nat, +i: Nat, +on: Bool, +gain: U32, +full: U32, +near: +List<B.Way>,
  +en: {Nat.add(d, 2n+t) == 40n : Nat}, +hw: M.Yes(H.sane(parts, raws(parts), w)), +ep: {List.get(&2, B.Part, parts, i) == Some{B.Oven{on, gain, full, near}} : Maybe<&2, B.Part>},
  +hm: M.Yes(V.placed(V.Midway{}, V.Young{t}, i, w)), h: Still(2n+t, w, r)) -> Kept(parts, t, i, B.settle(i, r)):
  match r:
    case B.Moved{B.Smelt{+c, +s, +made, +p, +turn}, +v}:
      (e, +f) = h
      %Equal.sym(B.Work, v, w, e) : Kept(parts, t, i, B.settle(i, B.Moved{B.Smelt{c, s, made, p, turn}, _}))
      kept_oven(c, s, made, p, turn, w, parts, t, d, i, on, gain, full, near, en, hw, ep, hm, eq_nat0(made, M.left(Nat.is_eq(made, 0n), H.seated(2n+t, p), f)), M.right(Nat.is_eq(made, 0n), H.seated(2n+t, p), f))
    case B.Moved{B.Belt{+z0, +z1, +z2}, +v}:
      Empty.absurd(Kept(parts, t, i, B.settle(i, B.Moved{B.Belt{z0, z1, z2}, v})), h)
    case B.Moved{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}, +v}:
      Empty.absurd(Kept(parts, t, i, B.settle(i, B.Moved{B.Held{z0, z1, z2, z3, z4, z5, z6}, v})), h)
    case B.Moved{B.Lanes{+z0, +z1, +z2, +z3, +z4}, +v}:
      Empty.absurd(Kept(parts, t, i, B.settle(i, B.Moved{B.Lanes{z0, z1, z2, z3, z4}, v})), h)
    case B.Moved{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}, +v}:
      Empty.absurd(Kept(parts, t, i, B.settle(i, B.Moved{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, v})), h)
    case B.Moved{B.Flips{+z0, +z1, +z2, +z3}, +v}:
      Empty.absurd(Kept(parts, t, i, B.settle(i, B.Moved{B.Flips{z0, z1, z2, z3}, v})), h)
    case B.Moved{B.Lift{+z0, +z1, +z2}, +v}:
      Empty.absurd(Kept(parts, t, i, B.settle(i, B.Moved{B.Lift{z0, z1, z2}, v})), h)
    case B.Moved{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}, +v}:
      Empty.absurd(Kept(parts, t, i, B.settle(i, B.Moved{B.Tray{z0, z1, z2, z3, z4, z5}, v})), h)
    case B.Moved{B.Still{}, +v}:
      Empty.absurd(Kept(parts, t, i, B.settle(i, B.Moved{B.Still{}, v})), h)

# One smelter's own update.
def young_visit(cell: Maybe<&2, B.Cell>, part: Maybe<&2, B.Part>, +w: B.Work, +parts: +List<B.Part>, +tk: B.Tick, +t: Nat, +d: Nat, +i: Nat, +en: {Nat.add(d, 2n+t) == 40n : Nat}, +st: M.Yes(steps(1n+t)),
  +hw: M.Yes(H.sane(parts, raws(parts), w)), +ep: {List.get(&2, B.Part, parts, i) == part : Maybe<&2, B.Part>}, +tm: M.Yes(even_at(part)), +f: M.Yes(H.fits(part, some_part(part), cell, i, parts, raws(parts))),
  +hm: M.Yes(V.placed(V.Midway{}, V.Young{t}, i, w)), +hy: M.Yes(V.eye(V.Young{t}, cell))) -> Kept(parts, t, i, B.visit(cell, part, parts, tk, i, w)):
  match cell part:
    case Some{B.Smelt{+c, +s, +made, +p, +turn}} Some{B.Oven{+on, +gain, +full, +near}}:
      +tc = H.imp(H.timed(B.Oven{on, gain, full, near}), H.seated(40n, p))
      kept_still(B.update(Some{B.Oven{on, gain, full, near}}, B.Smelt{c, s, made, p, turn}, parts, tk, i, w), w, parts, t, d, i, on, gain, full, near, en, hw, ep, hm,
        still_update(1n+t, on, gain, full, near, c, s, made, p, turn, parts, tk, i, w, tm, made_none(made, c, s, M.left(H.store_ok(rawk(), c, s, made), tc, f)), st, hy))
    case Some{B.Belt{+z0, +z1, +z2}} +part:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Belt{z0, z1, z2}}, part, parts, tk, i, w)), hy)
    case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}} +part:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, part, parts, tk, i, w)), hy)
    case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}} +part:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Lanes{z0, z1, z2, z3, z4}}, part, parts, tk, i, w)), hy)
    case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}} +part:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}, part, parts, tk, i, w)), hy)
    case Some{B.Flips{+z0, +z1, +z2, +z3}} +part:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Flips{z0, z1, z2, z3}}, part, parts, tk, i, w)), hy)
    case Some{B.Lift{+z0, +z1, +z2}} +part:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Lift{z0, z1, z2}}, part, parts, tk, i, w)), hy)
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}} +part:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Tray{z0, z1, z2, z3, z4, z5}}, part, parts, tk, i, w)), hy)
    case Some{B.Still{}} +part:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Still{}}, part, parts, tk, i, w)), hy)
    case None{} +part:
      H.no_yes(Kept(parts, t, i, B.visit(None{}, part, parts, tk, i, w)), hy)
    case Some{B.Smelt{+c, +s, +made, +p, +turn}} None{}:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Smelt{c, s, made, p, turn}}, None{}, parts, tk, i, w)), f)
    case Some{B.Smelt{+c, +s, +made, +p, +turn}} Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Smelt{c, s, made, p, turn}}, Some{B.Track{q0, q1, q2, q3, q4}}, parts, tk, i, w)), f)
    case Some{B.Smelt{+c, +s, +made, +p, +turn}} Some{B.Hub{+q0}}:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Smelt{c, s, made, p, turn}}, Some{B.Hub{q0}}, parts, tk, i, w)), f)
    case Some{B.Smelt{+c, +s, +made, +p, +turn}} Some{B.Cross{+q0}}:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Smelt{c, s, made, p, turn}}, Some{B.Cross{q0}}, parts, tk, i, w)), f)
    case Some{B.Smelt{+c, +s, +made, +p, +turn}} Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Smelt{c, s, made, p, turn}}, Some{B.Span{q0, q1, q2, q3, q4}}, parts, tk, i, w)), f)
    case Some{B.Smelt{+c, +s, +made, +p, +turn}} Some{B.Gate{+q0, +q1, +q2}}:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Smelt{c, s, made, p, turn}}, Some{B.Gate{q0, q1, q2}}, parts, tk, i, w)), f)
    case Some{B.Smelt{+c, +s, +made, +p, +turn}} Some{B.Lifter{+q0, +q1, +q2}}:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Smelt{c, s, made, p, turn}}, Some{B.Lifter{q0, q1, q2}}, parts, tk, i, w)), f)
    case Some{B.Smelt{+c, +s, +made, +p, +turn}} Some{B.Stack{+q0, +q1, +q2}}:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Smelt{c, s, made, p, turn}}, Some{B.Stack{q0, q1, q2}}, parts, tk, i, w)), f)
    case Some{B.Smelt{+c, +s, +made, +p, +turn}} Some{B.Sink{}}:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Smelt{c, s, made, p, turn}}, Some{B.Sink{}}, parts, tk, i, w)), f)
    case Some{B.Smelt{+c, +s, +made, +p, +turn}} Some{B.Fixed{}}:
      H.no_yes(Kept(parts, t, i, B.visit(Some{B.Smelt{c, s, made, p, turn}}, Some{B.Fixed{}}, parts, tk, i, w)), f)

