
# The update of any block but a smelter keeps the marks.
def dull_visit(cell: Maybe<&2, B.Cell>, w: B.Work, +p: B.Part, +parts: +List<B.Part>, +tk: B.Tick, +i: Nat, +hw: M.Yes(H.sane(parts, raws(parts), w)), +o: M.Yes(dull(p)),
  +ep: {List.get(&2, B.Part, parts, i) == Some{p} : Maybe<&2, B.Part>}, +ec: {List.get(&2, B.Cell, B.cells_of(w), i) == cell : Maybe<&2, B.Cell>}, +f: M.Yes(H.fits(Some{p}, Some{rawm()}, cell, i, parts, raws(parts)))) ->
    M.Yes(H.sane(parts, raws(parts), B.visit(cell, Some{p}, parts, tk, i, w))):
  match cell w:
    case None{} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      hw
    case Some{+c} +w:
      +ms = raws(parts)
      +m = rawm()
      +em = marks_at(parts, i, Some{p}, ep)
      +z = {(%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, i), Some{p}, ep) : {H.old_mass(_, List.get(&2, H.Mark, ms, i), List.get(&2, B.Cell, B.cells_of(w), i)) == H.mass(p, m, c) : Nat}
        %Equal.sym(Maybe<&2, H.Mark>, List.get(&2, H.Mark, ms, i), Some{m}, em) : {H.old_mass(Some{p}, _, List.get(&2, B.Cell, B.cells_of(w), i)) == H.mass(p, m, c) : Nat}
        %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(w), i), Some{c}, ec) : {H.old_mass(Some{p}, Some{m}, _) == H.mass(p, m, c) : Nat}
        {==}) : {H.mass_at(parts, ms, B.cells_of(w), i) == H.mass(p, m, c) : Nat}}
      H.turn_sane(parts, ms, w, H.pay(p, m), B.settle(i, B.update(Some{p}, c, parts, tk, i, w)),
        H.settle_ok(B.update(Some{p}, c, parts, tk, i, w), parts, ms, i, p, m, w, H.mass(p, m, c), ep, em, z, H.update_ok(p, m, c, parts, ms, tk, i, w, hw, f, sends_raw(p, parts, i, o), z)))

def fits_at(+parts: +List<B.Part>, +i: Nat, +p: Maybe<&2, B.Part>, +w: B.Work, +ep: {List.get(&2, B.Part, parts, i) == p : Maybe<&2, B.Part>}, +hw: M.Yes(H.sane(parts, raws(parts), w))) ->
    M.Yes(H.fits(p, some_part(p), List.get(&2, B.Cell, B.cells_of(w), i), i, parts, raws(parts))):
  %marks_at(parts, i, p, ep) : M.Yes(H.fits(p, _, List.get(&2, B.Cell, B.cells_of(w), i), i, parts, raws(parts)))
  %ep : M.Yes(H.fits(_, List.get(&2, H.Mark, raws(parts), i), List.get(&2, B.Cell, B.cells_of(w), i), i, parts, raws(parts)))
  H.fine_in(parts, raws(parts), w, i, hw)

# No silicon anywhere, and every smelter in its first craft.
def quiet(+t: Nat, +parts: +List<B.Part>, +w: B.Work) -> Bool:
  H.sane(parts, raws(parts), w) && calms(List.length(&2, B.Part, parts), t, parts, w)

def none_visit(+cell: Maybe<&2, B.Cell>, w: B.Work, +parts: +List<B.Part>, +tk: B.Tick, +i: Nat, +hw: M.Yes(H.sane(parts, raws(parts), w)), +f: M.Yes(H.fits(None{}, None{}, cell, i, parts, raws(parts)))) ->
    M.Yes(H.sane(parts, raws(parts), B.visit(cell, None{}, parts, tk, i, w))):
  none_go(cell, w, parts, tk, i, hw, f)

def none_go(cell: Maybe<&2, B.Cell>, w: B.Work, +parts: +List<B.Part>, +tk: B.Tick, +i: Nat, +hw: M.Yes(H.sane(parts, raws(parts), w)), +f: M.Yes(H.fits(None{}, None{}, cell, i, parts, raws(parts)))) ->
    M.Yes(H.sane(parts, raws(parts), B.visit(cell, None{}, parts, tk, i, w))):
  match cell w:
    case None{} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      hw
    case Some{+c} +w:
      H.no_yes(M.Yes(H.sane(parts, raws(parts), B.visit(Some{c}, None{}, parts, tk, i, w))), f)

def dull_true(b: Bool, +c: Bool, +h: M.Yes(b)) -> M.Yes(b || c):
  W.or_left(b, c, h)

def dull_go(+p: B.Part, +parts: +List<B.Part>, +t: Nat, +tk: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +o: M.Yes(dull(p)),
  +ep: {List.get(&2, B.Part, parts, i) == Some{p} : Maybe<&2, B.Part>}, +h: M.Yes(quiet(t, parts, B.Work{cells, done, i <> rest, sold, wrong, lost}))) ->
    M.Yes(quiet(t, parts, B.visit(List.get(&2, B.Cell, cells, i), Some{p}, parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost}))):
  +w = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
  +w0 = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
  +n = List.length(&2, B.Part, parts)
  +cell = List.get(&2, B.Cell, cells, i)
  +hw = {M.left(H.sane(parts, raws(parts), w0), calms(n, t, parts, w0), h) : M.Yes(H.sane(parts, raws(parts), w))}
  +v = B.visit(cell, Some{p}, parts, tk, i, w)
  M.joined(H.sane(parts, raws(parts), v), calms(n, t, parts, v), dull_visit(cell, w, p, parts, tk, i, hw, o, ep, {==}, fits_at(parts, i, Some{p}, w, ep, hw)),
    calm_visit(n, t, parts, tk, cells, done, i, rest, sold, wrong, lost, cell, Some{p}, M.right(H.sane(parts, raws(parts), w0), calms(n, t, parts, w0), h),
      (%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, i), Some{p}, ep) : M.Yes(no_young(_, phased(t, i, v)))
      W.or_left(dull(p), phased(t, i, v), o))))

def quiet_go(part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: Nat, +d: Nat, +tk: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +en: {Nat.add(d, 2n+t) == 40n : Nat}, +st: M.Yes(steps(1n+t)), +ev: M.Yes(evens(parts)), +ep: {List.get(&2, B.Part, parts, i) == part : Maybe<&2, B.Part>},
  +h: M.Yes(quiet(t, parts, B.Work{cells, done, i <> rest, sold, wrong, lost}))) -> M.Yes(quiet(t, parts, B.visit(List.get(&2, B.Cell, cells, i), part, parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost}))):
  match part:
    case None{}:
      +w = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      +w0 = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
      +n = List.length(&2, B.Part, parts)
      +cell = List.get(&2, B.Cell, cells, i)
      +hw = {M.left(H.sane(parts, raws(parts), w0), calms(n, t, parts, w0), h) : M.Yes(H.sane(parts, raws(parts), w))}
      +v = B.visit(cell, None{}, parts, tk, i, w)
      M.joined(H.sane(parts, raws(parts), v), calms(n, t, parts, v), none_visit(cell, w, parts, tk, i, hw, fits_at(parts, i, None{}, w, ep, hw)),
        calm_visit(n, t, parts, tk, cells, done, i, rest, sold, wrong, lost, cell, None{}, M.right(H.sane(parts, raws(parts), w0), calms(n, t, parts, w0), h),
          (%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, i), None{}, ep) : M.Yes(no_young(_, phased(t, i, v)))
          {==})))
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
      dull_go(B.Track{q0, q1, q2, q3, q4}, parts, t, tk, cells, done, i, rest, sold, wrong, lost, {==}, ep, h)
    case Some{B.Hub{+q0}}:
      dull_go(B.Hub{q0}, parts, t, tk, cells, done, i, rest, sold, wrong, lost, {==}, ep, h)
    case Some{B.Cross{+q0}}:
      dull_go(B.Cross{q0}, parts, t, tk, cells, done, i, rest, sold, wrong, lost, {==}, ep, h)
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
      dull_go(B.Span{q0, q1, q2, q3, q4}, parts, t, tk, cells, done, i, rest, sold, wrong, lost, {==}, ep, h)
    case Some{B.Gate{+q0, +q1, +q2}}:
      dull_go(B.Gate{q0, q1, q2}, parts, t, tk, cells, done, i, rest, sold, wrong, lost, {==}, ep, h)
    case Some{B.Lifter{+q0, +q1, +q2}}:
      dull_go(B.Lifter{q0, q1, q2}, parts, t, tk, cells, done, i, rest, sold, wrong, lost, {==}, ep, h)
    case Some{B.Stack{+q0, +q1, +q2}}:
      dull_go(B.Stack{q0, q1, q2}, parts, t, tk, cells, done, i, rest, sold, wrong, lost, {==}, ep, h)
    case Some{B.Sink{}}:
      dull_go(B.Sink{}, parts, t, tk, cells, done, i, rest, sold, wrong, lost, {==}, ep, h)
    case Some{B.Fixed{}}:
      dull_go(B.Fixed{}, parts, t, tk, cells, done, i, rest, sold, wrong, lost, {==}, ep, h)
    case Some{B.Oven{+on, +gain, +full, +near}}:
      +p = {B.Oven{on, gain, full, near} : B.Part}
      +w = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      +w0 = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
      +n = List.length(&2, B.Part, parts)
      +cell = List.get(&2, B.Cell, cells, i)
      +hw = {M.left(H.sane(parts, raws(parts), w0), calms(n, t, parts, w0), h) : M.Yes(H.sane(parts, raws(parts), w))}
      +hc = {M.right(H.sane(parts, raws(parts), w0), calms(n, t, parts, w0), h) : M.Yes(calms(n, t, parts, w0))}
      +v = B.visit(cell, Some{p}, parts, tk, i, w)
      +ph = {(%ep : M.Yes(no_young(_, phased(t, i, w0)))
        calms_get(n, i, t, parts, w0, hc, in_list(parts, i, p, ep))) : M.Yes(phased(t, i, w0))}
      +k = {own_young(on, gain, full, near, parts, t, d, tk, cells, done, i, rest, sold, wrong, lost, en, st, ev, ep, hw, ph) : Kept(parts, t, i, v)}
      M.joined(H.sane(parts, raws(parts), v), calms(n, t, parts, v), T.second(M.Yes(V.placed(V.Updated{}, V.Young{1n+t}, i, v)), M.Yes(H.sane(parts, raws(parts), v)), k),
        calm_visit(n, t, parts, tk, cells, done, i, rest, sold, wrong, lost, cell, Some{p}, hc,
          (%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, i), Some{p}, ep) : M.Yes(no_young(_, phased(t, i, v)))
          W.or_right(V.placed(V.Awaits{}, V.Young{t}, i, v), V.placed(V.Updated{}, V.Young{1n+t}, i, v), T.first(M.Yes(V.placed(V.Updated{}, V.Young{1n+t}, i, v)), M.Yes(H.sane(parts, raws(parts), v)), k)))))

def own_young(+on: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +parts: +List<B.Part>, +t: Nat, +d: Nat, +tk: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +en: {Nat.add(d, 2n+t) == 40n : Nat}, +st: M.Yes(steps(1n+t)), +ev: M.Yes(evens(parts)), +ep: {List.get(&2, B.Part, parts, i) == Some{B.Oven{on, gain, full, near}} : Maybe<&2, B.Part>},
  +hw: M.Yes(H.sane(parts, raws(parts), B.Work{cells, done, rest, sold, wrong, lost})), +ph: M.Yes(phased(t, i, B.Work{cells, done, i <> rest, sold, wrong, lost}))) ->
    Kept(parts, t, i, B.visit(List.get(&2, B.Cell, cells, i), Some{B.Oven{on, gain, full, near}}, parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost})):
  +w = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
  +w0 = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
  +cell = List.get(&2, B.Cell, cells, i)
  +pt = {Some{B.Oven{on, gain, full, near}} : Maybe<&2, B.Part>}
  W.or_else(V.placed(V.Awaits{}, V.Young{t}, i, w0), V.placed(V.Updated{}, V.Young{1n+t}, i, w0), Kept(parts, t, i, B.visit(cell, pt, parts, tk, i, w)), ph,
    +a =>
      +hm = pop_own(V.Young{t}, cells, done, i, rest, sold, wrong, lost, a)
      young_visit(cell, pt, w, parts, tk, t, d, i, en, st, hw, ep, (%ep : M.Yes(even_at(_))
        evens_get(parts, i, ev)), fits_at(parts, i, pt, w, ep, hw), hm, V.placed_eye(w, V.Midway{}, V.Young{t}, i, hm)),
    b => Empty.absurd(Kept(parts, t, i, B.visit(cell, pt, parts, tk, i, w)), not_done(V.Young{1n+t}, cells, done, i, rest, sold, wrong, lost, b)))

# One visit.
def quiet_visit(+parts: +List<B.Part>, +t: Nat, +d: Nat, +tk: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +en: {Nat.add(d, 2n+t) == 40n : Nat}, +st: M.Yes(steps(1n+t)), +ev: M.Yes(evens(parts)),
  +h: M.Yes(quiet(t, parts, B.Work{cells, done, i <> rest, sold, wrong, lost}))) ->
    M.Yes(quiet(t, parts, B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost}))):
  quiet_go(List.get(&2, B.Part, parts, i), parts, t, d, tk, cells, done, i, rest, sold, wrong, lost, en, st, ev, {==}, h)

# ---- The inlets, and the end of a tick ----

def calm_pour(n: Nat, +t: Nat, +parts: +List<B.Part>, +fs: +List<B.Feed>, +tk: B.Tick, +levels: +List<Nat>, +acc: B.Pour, +h: M.Yes(calms(n, t, parts, B.work_of(acc)))) ->
    M.Yes(calms(n, t, parts, B.work_of(B.pour(fs, parts, tk, levels, acc)))):
  match n:
    case 0n:
      {==}
    case 1n++j:
      +w = B.work_of(acc)
      +v = B.work_of(B.pour(fs, parts, tk, levels, acc))
      +a = no_young(List.get(&2, B.Part, parts, j), phased(t, j, w))
      +a2 = V.placed(V.Awaits{}, V.Young{t}, j, v)
      +b2 = V.placed(V.Updated{}, V.Young{1n+t}, j, v)
      M.joined(no_young(List.get(&2, B.Part, parts, j), phased(t, j, v)), calms(j, t, parts, v),
        young_map(List.get(&2, B.Part, parts, j), phased(t, j, w), phased(t, j, v), M.left(a, calms(j, t, parts, w), h),
          +x => W.or_else(V.placed(V.Awaits{}, V.Young{t}, j, w), V.placed(V.Updated{}, V.Young{1n+t}, j, w), M.Yes(a2 || b2), x,
            y => W.or_left(a2, b2, V.pour_seen(fs, parts, tk, levels, acc, V.Sits{V.Awaits{}}, V.Young{t}, j, {==}, y)),
            y => W.or_right(a2, b2, V.pour_seen(fs, parts, tk, levels, acc, V.Sits{V.Updated{}}, V.Young{1n+t}, j, {==}, y)))),
        calm_pour(j, t, parts, fs, tk, levels, acc, M.right(a, calms(j, t, parts, w), h)))

def quiet_pour(+t: Nat, +parts: +List<B.Part>, +fs: +List<B.Feed>, +tk: B.Tick, +levels: +List<Nat>, +acc: B.Pour, +raw: M.Yes(all_raw(fs)), +h: M.Yes(quiet(t, parts, B.work_of(acc)))) ->
    M.Yes(quiet(t, parts, B.work_of(B.pour(fs, parts, tk, levels, acc)))):
  +n = List.length(&2, B.Part, parts)
  +w = B.work_of(acc)
  +v = B.work_of(B.pour(fs, parts, tk, levels, acc))
  +hs = {M.left(H.sane(parts, raws(parts), w), calms(n, t, parts, w), h) : M.Yes(H.sane(parts, raws(parts), w))}
  M.joined(H.sane(parts, raws(parts), v), calms(n, t, parts, v),
    H.pass_sane(parts, raws(parts), w, v, H.pour_ok(fs, parts, raws(parts), tk, levels, acc, w, feeds_raw(fs, parts, raw), H.pass_none(parts, raws(parts), w, hs))),
    calm_pour(n, t, parts, fs, tk, levels, acc, M.right(H.sane(parts, raws(parts), w), calms(n, t, parts, w), h)))

# The list is empty after the last update, and the next tick starts with what was done.
def next_work(w: B.Work) -> B.Work:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      B.Work{cells, Nil{}, List.reverse.go(&2, Nat, done, todo), 0n, False{}, False{}}

def turn_line(+s: Bool, a: Nat, +h: M.Yes(Nat.is_eq(Nat.add(M.ones(s), 0n), 0n) && Nat.is_eq(a, 1n))) -> M.Yes(Nat.is_eq(Nat.add(a, 0n), 1n) && Nat.is_eq(Nat.add(M.ones(s), 0n), 0n)):
  match a:
    case 0n:
      H.no_yes(M.Yes(False{}), M.right(Nat.is_eq(Nat.add(M.ones(s), 0n), 0n), False{}, h))
    case 1n:
      M.left(Nat.is_eq(Nat.add(M.ones(s), 0n), 0n), True{}, h)
    case 2n+b:
      H.no_yes(M.Yes(Nat.is_eq(Nat.add(2n+b, 0n), 1n) && Nat.is_eq(Nat.add(M.ones(s), 0n), 0n)), M.right(Nat.is_eq(Nat.add(M.ones(s), 0n), 0n), False{}, h))

def next_young(+y: V.Eye, +j: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +h: M.Yes(V.placed(V.Updated{}, y, j, B.Work{cells, done, Nil{}, sold, wrong, lost}))) ->
    M.Yes(V.placed(V.Awaits{}, y, j, next_work(B.Work{cells, done, Nil{}, sold, wrong, lost}))):
  +c = List.get(&2, B.Cell, cells, j)
  +s = B.asleep(c)
  +a = V.tally(done, j)
  +l0 = {Nat.is_eq(Nat.add(M.ones(s), 0n), 0n) && Nat.is_eq(a, 1n) : Bool}
  M.joined(V.eye(y, c), Nat.is_eq(V.tally(List.reverse.go(&2, Nat, done, Nil{}), j), 1n) && Nat.is_eq(Nat.add(M.ones(s), 0n), 0n), M.left(V.eye(y, c), l0, h),
    (%Equal.sym(Nat, V.tally(List.reverse.go(&2, Nat, done, Nil{}), j), Nat.add(a, 0n), V.tally_rev(done, Nil{}, j)) : M.Yes(Nat.is_eq(_, 1n) && Nat.is_eq(Nat.add(M.ones(s), 0n), 0n))
    turn_line(s, a, M.right(V.eye(y, c), l0, h))))

def calm_next(n: Nat, +t: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +h: M.Yes(calms(n, t, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}))) ->
    M.Yes(calms(n, 1n+t, parts, next_work(B.Work{cells, done, Nil{}, sold, wrong, lost}))):
  match n:
    case 0n:
      {==}
    case 1n++j:
      +w = {B.Work{cells, done, Nil{}, sold, wrong, lost} : B.Work}
      +v = next_work(w)
      +a = no_young(List.get(&2, B.Part, parts, j), phased(t, j, w))
      +e = V.eye(V.Young{t}, List.get(&2, B.Cell, cells, j))
      +z = {Nat.is_eq(Nat.add(M.ones(B.asleep(List.get(&2, B.Cell, cells, j))), V.tally(done, j)), 0n) : Bool}
      M.joined(no_young(List.get(&2, B.Part, parts, j), phased(1n+t, j, v)), calms(j, 1n+t, parts, v),
        young_map(List.get(&2, B.Part, parts, j), phased(t, j, w), phased(1n+t, j, v), M.left(a, calms(j, t, parts, w), h),
          +x => W.or_else(V.placed(V.Awaits{}, V.Young{t}, j, w), V.placed(V.Updated{}, V.Young{1n+t}, j, w), M.Yes(phased(1n+t, j, v)), x,
            y => H.no_yes(M.Yes(phased(1n+t, j, v)), M.right(e, False{} && z, y)),
            y => W.or_left(V.placed(V.Awaits{}, V.Young{1n+t}, j, v), V.placed(V.Updated{}, V.Young{2n+t}, j, v), next_young(V.Young{1n+t}, j, cells, done, sold, wrong, lost, y)))),
        calm_next(j, t, parts, cells, done, sold, wrong, lost, M.right(a, calms(j, t, parts, w), h)))

def quiet_next(+t: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +h: M.Yes(quiet(t, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}))) ->
    M.Yes(quiet(1n+t, parts, next_work(B.Work{cells, done, Nil{}, sold, wrong, lost}))):
  +n = List.length(&2, B.Part, parts)
  +w = {B.Work{cells, done, Nil{}, sold, wrong, lost} : B.Work}
  M.joined(H.sane(parts, raws(parts), next_work(w)), calms(n, 1n+t, parts, next_work(w)), M.left(H.sane(parts, raws(parts), w), calms(n, t, parts, w), h),
    calm_next(n, t, parts, cells, done, sold, wrong, lost, M.right(H.sane(parts, raws(parts), w), calms(n, t, parts, w), h)))
