
# ---- Gates and sorters keep their flip bits ----

def gate_one(+parts: +List<B.Part>, +j: Nat, +w: B.Work) -> Bool:
  Bool.not(X.is_gate(part_of(parts, j))) || V.placed(V.Midway{}, V.Turns{}, j, w)

# What is never updated is not in the list.
def no_head(+cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +y: V.Eye, +h: M.Yes(V.placed(V.Midway{}, y, i, B.Work{cells, done, i <> rest, sold, wrong, lost}))) -> Empty:
  +s = B.asleep(List.get(&2, B.Cell, cells, i))
  +e = V.eye(y, List.get(&2, B.Cell, cells, i))
  +a = V.tally(done, i)
  +b = V.tally(rest, i)
  +g = {(%A.is_eq_refl(i) : M.Yes(e && Nat.is_eq(Nat.add(M.ones(s), Nat.add(a, Nat.add(M.ones(_), b))), 0n))
    h) : M.Yes(e && Nat.is_eq(Nat.add(M.ones(s), Nat.add(a, 1n+b)), 0n))}
  full_sum(s, a, b, M.right(e, Nat.is_eq(Nat.add(M.ones(s), Nat.add(a, 1n+b)), 0n), g))

def full_sum(s: Bool, a: Nat, +b: Nat, +h: M.Yes(Nat.is_eq(Nat.add(M.ones(s), Nat.add(a, 1n+b)), 0n))) -> Empty:
  match s a:
    case False{} 0n:
      M.clash(h)
    case False{} 1n+a:
      M.clash(h)
    case True{} a:
      M.clash(h)

def gate_pop(same: Bool, +j: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +e: {Nat.is_eq(i, j) == same : Bool}, +h: M.Yes(V.placed(V.Midway{}, V.Turns{}, j, B.Work{cells, done, i <> rest, sold, wrong, lost}))) -> M.Both({same == False{} : Bool}, M.Yes(V.placed(V.Midway{}, V.Turns{}, j, B.Work{cells, done, rest, sold, wrong, lost}))):
  match same:
    case False{}:
      ({==}, Q.pop_other(V.Midway{}, V.Turns{}, j, cells, done, i, rest, sold, wrong, lost, e, h))
    case True{}:
      Empty.absurd(M.Both({True{} == False{} : Bool}, M.Yes(V.placed(V.Midway{}, V.Turns{}, j, B.Work{cells, done, rest, sold, wrong, lost}))), no_head(cells, done, i, rest, sold, wrong, lost, V.Turns{},
        (%Equal.sym(Nat, i, j, M.nat_sound(i, j, e)) : M.Yes(V.placed(V.Midway{}, V.Turns{}, _, B.Work{cells, done, i <> rest, sold, wrong, lost}))
          h)))

def gated_pop(n: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +h: M.Yes(X.gated(n, parts, B.Work{cells, done, i <> rest, sold, wrong, lost}))) -> M.Yes(X.gated(n, parts, B.Work{cells, done, rest, sold, wrong, lost})):
  match n:
    case 0n:
      {==}
    case 1n++j:
      +w = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
      +v = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      +g = Bool.not(X.is_gate(part_of(parts, j)))
      +p = V.placed(V.Midway{}, V.Turns{}, j, v)
      M.joined(gate_one(parts, j, v), X.gated(j, parts, v), W.or_else(g, V.placed(V.Midway{}, V.Turns{}, j, w), M.Yes(g || p), M.left(gate_one(parts, j, w), X.gated(j, parts, w), h), a => W.or_left(g, p, a),
        +a => W.or_right(g, p, T.second({Nat.is_eq(i, j) == False{} : Bool}, M.Yes(p), gate_pop(Nat.is_eq(i, j), j, parts, cells, done, i, rest, sold, wrong, lost, {==}, a)))),
        gated_pop(j, parts, cells, done, i, rest, sold, wrong, lost, M.right(gate_one(parts, j, w), X.gated(j, parts, w), h)))

def gated_visit(n: Nat, +parts: +List<B.Part>, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +h: M.Yes(X.gated(n, parts, B.Work{cells, done, i <> rest, sold, wrong, lost}))) -> M.Yes(X.gated(n, parts, B.visit(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}))):
  match n:
    case 0n:
      {==}
    case 1n++j:
      +w = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
      +u = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      +v = B.visit(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, u)
      +g = Bool.not(X.is_gate(part_of(parts, j)))
      +p = V.placed(V.Midway{}, V.Turns{}, j, v)
      M.joined(gate_one(parts, j, v), X.gated(j, parts, v), W.or_else(g, V.placed(V.Midway{}, V.Turns{}, j, w), M.Yes(g || p), M.left(gate_one(parts, j, w), X.gated(j, parts, w), h), a => W.or_left(g, p, a),
        +a => +z = {gate_pop(Nat.is_eq(i, j), j, parts, cells, done, i, rest, sold, wrong, lost, {==}, a) : M.Both({Nat.is_eq(i, j) == False{} : Bool}, M.Yes(V.placed(V.Midway{}, V.Turns{}, j, u)))}
          W.or_right(g, p, V.visit_seen(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, u, V.Sits{V.Midway{}}, V.Turns{}, j, {==},
            T.first({Nat.is_eq(i, j) == False{} : Bool}, M.Yes(V.placed(V.Midway{}, V.Turns{}, j, u)), z), T.second({Nat.is_eq(i, j) == False{} : Bool}, M.Yes(V.placed(V.Midway{}, V.Turns{}, j, u)), z)))),
        gated_visit(j, parts, t, cells, done, i, rest, sold, wrong, lost, M.right(gate_one(parts, j, w), X.gated(j, parts, w), h)))

# ---- One visit ----

def lead_clear(+parts: +List<B.Part>, +i: Nat, +k: Nat, +more: +List<Nat>, +far: Nat, +le: M.Yes(S.leads(i <> more, far, parts))) -> M.Yes(V.clear(parts, X.full(parts, part_of(parts, i), i, k))):
  +last = pace(more, far)
  X.bear_clear(parts, last, part_of(parts, i), i, k, next_clear(parts, last, i, M.left(good_one(parts, last, part_of(parts, i), i), good(more, far, parts), leads_good(i <> more, far, parts, le))))

def lead_self(more: +List<Nat>, +aw: Bool, +k: Nat, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +parts: +List<B.Part>, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +st: Stage(Leads{aw, i, k, more}, path, far, d, hope, B.warm_of(t), parts, B.Work{cells, done, i <> rest, sold, wrong, lost}), +sp: M.Yes(spare(more, parts, B.Work{cells, done, i <> rest, sold, wrong, lost})),
  +hw: M.Yes(H.sane(parts, Q.raws(parts), B.Work{cells, done, i <> rest, sold, wrong, lost})), +ga: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, B.Work{cells, done, i <> rest, sold, wrong, lost})), +d1: M.Yes(Nat.is_le(1n, d))) ->
    Somehow(path, far, d, hope, B.warm_of(t), parts, B.visit(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})):
  match more:
    case Nil{}:
      (+pl, s1) = st
      (+la, s2) = s1
      (+le, s3) = s2
      (+di, s4) = s3
      (+ti, s5) = s4
      (+lc, +cw) = s5
      +p = part_of(parts, i)
      +w0 = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
      last_goes(p, List.get(&2, B.Cell, cells, i), k, path, far, d, hope, parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}, {==}, {==}, le, Q.fits_at(parts, i, p, w0, {==}, hw), pop_line(aw, X.full(parts, p, i, k), cells, done, i, rest, sold, wrong, lost, pl),
        lead_clear(parts, i, k, Nil{}, far, le), gated_pop(List.length(&2, B.Part, parts), parts, cells, done, i, rest, sold, wrong, lost, ga), le, di, lc, d1)
    case Con{+j, +r}:
      (+pl, s1) = st
      (+la, s2) = s1
      (+le, s3) = s2
      (+di, s4) = s3
      (+ti, s5) = s4
      (+lc, +cw) = s5
      +p = part_of(parts, i)
      +pj = part_of(parts, j)
      +w0 = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
      +last = pace(r, far)
      +hd = S.hands(far, parts, p, i, j)
      +tl = S.leads(j <> r, far, parts)
      +go = {leads_good(j <> r, far, parts, M.right(hd, tl, le)) : M.Yes(good(j <> r, far, parts))}
      lead_goes(p, List.get(&2, B.Cell, cells, i), aw, k, j, r, path, far, d, hope, parts, t, cells, done, i, rest, sold, wrong, lost, {==}, {==}, M.left(hd, tl, le), Q.fits_at(parts, i, p, w0, {==}, hw), pop_line(aw, X.full(parts, p, i, k), cells, done, i, rest, sold, wrong, lost, pl),
        lead_clear(parts, i, k, j <> r, far, le), gated_pop(List.length(&2, B.Part, parts), parts, cells, done, i, rest, sold, wrong, lost, ga),
        next_clear(parts, last, j, M.left(good_one(parts, last, pj, j), good(r, far, parts), go)),
        next_free(parts, last, j, cells, done, i, rest, sold, wrong, lost, apart(i, j, r, di), M.left(open_one(parts, last, pj, j, w0), later(r, far, parts, w0), la), M.left(bare_one(pj, List.get(&2, B.Cell, cells, j)), spare(r, parts, w0), sp)),
        (later_visit(j <> r, far, parts, t, cells, done, i, rest, sold, wrong, lost, la, go, sp), (le, di)), ti, cw)

def leads_more(+more: +List<Nat>, +i: Nat, +far: Nat, +parts: +List<B.Part>, +le: M.Yes(S.leads(i <> more, far, parts))) -> M.Yes(good(more, far, parts)):
  M.right(good_one(parts, pace(more, far), part_of(parts, i), i), good(more, far, parts), leads_good(i <> more, far, parts, le))

def lead_visit(same: Bool, +more: +List<Nat>, +aw: Bool, +m: Nat, +k: Nat, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +parts: +List<B.Part>, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +e: {Nat.is_eq(i, m) == same : Bool}, +st: Stage(Leads{aw, m, k, more}, path, far, d, hope, B.warm_of(t), parts, B.Work{cells, done, i <> rest, sold, wrong, lost}), +sp: M.Yes(spare(more, parts, B.Work{cells, done, i <> rest, sold, wrong, lost})),
  +hw: M.Yes(H.sane(parts, Q.raws(parts), B.Work{cells, done, i <> rest, sold, wrong, lost})), +ga: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, B.Work{cells, done, i <> rest, sold, wrong, lost})), +d1: M.Yes(Nat.is_le(1n, d))) ->
    Somehow(path, far, d, hope, B.warm_of(t), parts, B.visit(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})):
  match same:
    case True{}:
      lead_self(more, aw, k, path, far, d, hope, parts, t, cells, done, i, rest, sold, wrong, lost, (%Equal.sym(Nat, i, m, M.nat_sound(i, m, e)) : Stage(Leads{aw, _, k, more}, path, far, d, hope, B.warm_of(t), parts, B.Work{cells, done, i <> rest, sold, wrong, lost})
        st), sp, hw, ga, d1)
    case False{}:
      (+pl, s1) = st
      (+la, s2) = s1
      (+le, s3) = s2
      +y = X.full(parts, part_of(parts, m), m, k)
      (Leads{aw, m, k, more}, (V.visit_seen(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}, V.Sits{line_of(aw)}, y, m, lead_clear(parts, m, k, more, far, le), e,
          Q.pop_other(line_of(aw), y, m, cells, done, i, rest, sold, wrong, lost, e, pl)),
        (later_visit(more, far, parts, t, cells, done, i, rest, sold, wrong, lost, la, leads_more(more, m, far, parts, le), sp), (le, s3))))

def visit_spot(s: Spot, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +parts: +List<B.Part>, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +x: Tight(s, path, far, d, hope, B.warm_of(t), parts, B.Work{cells, done, i <> rest, sold, wrong, lost}),
  +hw: M.Yes(H.sane(parts, Q.raws(parts), B.Work{cells, done, i <> rest, sold, wrong, lost})), +ga: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, B.Work{cells, done, i <> rest, sold, wrong, lost})), +d1: M.Yes(Nat.is_le(1n, d))) ->
    Somehow(path, far, d, hope, B.warm_of(t), parts, B.visit(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})):
  match s:
    case Gone{}:
      (+br, +u) = x
      (Gone{}, Last.visit_broken(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}, br))
    case Hopes{}:
      (+st, +sp) = x
      (+la, s1) = st
      (+le, s2) = s1
      (Hopes{}, (later_visit(path, far, parts, t, cells, done, i, rest, sold, wrong, lost, la, leads_good(path, far, parts, le), sp), (le, s2)))
    case Leads{+aw, +m, +k, +more}:
      (+st, +sp) = x
      lead_visit(Nat.is_eq(i, m), more, aw, m, k, path, far, d, hope, parts, t, cells, done, i, rest, sold, wrong, lost, {==}, st, sp, hw, ga, d1)
