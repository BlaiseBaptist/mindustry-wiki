
# ---- The lead's own visit ----

def not_same(b: Bool, +r: Bool, +e: M.Yes(Bool.not(b || r))) -> {b == False{} : Bool}:
  match b:
    case True{}:
      H.no_yes({True{} == False{} : Bool}, e)
    case False{}:
      {==}

def eq_flip(a: Nat, b: Nat) -> {Nat.is_eq(a, b) == Nat.is_eq(b, a) : Bool}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+b:
      {==}
    case 1n+a 0n:
      {==}
    case 1n+a 1n+b:
      eq_flip(a, b)

def apart(+i: Nat, +j: Nat, +r: +List<Nat>, +h: M.Yes(S.distinct(i <> (j <> r)))) -> {Nat.is_eq(i, j) == False{} : Bool}:
  %eq_flip(j, i) : {_ == False{} : Bool}
  not_same(Nat.is_eq(j, i), B.has_nat(r, i), M.left(Bool.not(B.has_nat(j <> r, i)), S.distinct(j <> r), h))

def time_next(aw: Bool, +k: Nat, +b: Nat, +d: Nat, +h: M.Yes(in_time(aw, 1n+Nat.add(k, b), d))) -> M.Yes(Nat.is_le(1n+b, d)):
  match aw:
    case True{}:
      less_time(k, b, d, h)
    case False{}:
      less_time(1n+k, b, d, h)

def time_less(aw: Bool, +k: Nat, +b: Nat, +d: Nat, +h: M.Yes(in_time(aw, 1n+Nat.add(1n+k, b), d))) -> M.Yes(in_time(False{}, 1n+Nat.add(k, b), d)):
  match aw:
    case True{}:
      h
    case False{}:
      less_time(1n, 1n+Nat.add(k, b), d, h)

def time_same(aw: Bool, warm: Bool, +n: Nat, +d: Nat, +c: M.Yes(Bool.not(aw) || warm), +w: M.Yes(Bool.not(warm)), +h: M.Yes(in_time(aw, n, d))) -> M.Yes(in_time(False{}, n, d)):
  match aw warm:
    case False{} warm:
      h
    case True{} True{}:
      H.no_yes(M.Yes(in_time(False{}, n, d)), w)
    case True{} False{}:
      H.no_yes(M.Yes(in_time(False{}, n, d)), c)

# What is known of the lead i and of the block j after it, but for the lead's own cell.
def Behind(+i: Nat, +j: Nat, +r: +List<Nat>, +far: Nat, +parts: +List<B.Part>, +w: B.Work) -> Data:
  M.Both(M.Yes(later(j <> r, far, parts, w)), M.Both(M.Yes(S.leads(i <> (j <> r), far, parts)), M.Yes(S.distinct(i <> (j <> r)))))

def lead_less(k: Nat, +aw: Bool, +c: B.Cell, +v: B.Work, +i: Nat, +j: Nat, +r: +List<Nat>, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +y0: V.Eye,
  +x: M.Yes(X.less(k, parts, part_of(parts, i), i, c)), +mid: M.Yes(V.placed(V.Midway{}, y0, i, v)), +b: Behind(i, j, r, far, parts, B.settle(i, B.Moved{c, v})), +ti: M.Yes(in_time(aw, cost(k, j <> r, far, parts), d))) ->
    Somehow(path, far, d, hope, warm, parts, B.settle(i, B.Moved{c, v})):
  match k:
    case 0n:
      (Gone{}, Empty.absurd(M.Yes(W.broken(B.settle(i, B.Moved{c, v}))), M.clash(x)))
    case 1n++n:
      (+la, b2) = b
      (+le, +di) = b2
      (Leads{False{}, i, n, j <> r}, (own_place(B.cell_asleep(c), c, i, v, y0, X.full(parts, part_of(parts, i), i, n), {==}, mid, x), (la, (le, (di, (time_less(aw, n, S.waits(j <> r, far, parts), d, ti), ({==}, {==})))))))

def lead_same(+k: Nat, +aw: Bool, +c: B.Cell, +v: B.Work, +i: Nat, +j: Nat, +r: +List<Nat>, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +y0: V.Eye,
  +x: M.Yes(Bool.not(warm) && V.eye(X.full(parts, part_of(parts, i), i, k), Some{c})), +mid: M.Yes(V.placed(V.Midway{}, y0, i, v)), +b: Behind(i, j, r, far, parts, B.settle(i, B.Moved{c, v})), +ti: M.Yes(in_time(aw, cost(k, j <> r, far, parts), d)), +cw: M.Yes(Bool.not(aw) || warm)) ->
    Somehow(path, far, d, hope, warm, parts, B.settle(i, B.Moved{c, v})):
  (+la, b2) = b
  (+le, +di) = b2
  +e = V.eye(X.full(parts, part_of(parts, i), i, k), Some{c})
  (Leads{False{}, i, k, j <> r}, (own_place(B.cell_asleep(c), c, i, v, y0, X.full(parts, part_of(parts, i), i, k), {==}, mid, M.right(Bool.not(warm), e, x)), (la, (le, (di, (time_same(aw, warm, cost(k, j <> r, far, parts), d, cw, M.left(Bool.not(warm), e, x), ti), ({==}, {==})))))))

def lead_on(+k: Nat, +aw: Bool, +c: B.Cell, +v: B.Work, +i: Nat, +j: Nat, +r: +List<Nat>, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>,
  +x: M.Yes(V.placed(V.Somewhere{}, X.full(parts, part_of(parts, j), j, X.count(parts, pace(r, far), part_of(parts, j))), j, v)), +b: Behind(i, j, r, far, parts, B.settle(i, B.Moved{c, v})), +ti: M.Yes(in_time(aw, cost(k, j <> r, far, parts), d))) ->
    Somehow(path, far, d, hope, warm, parts, B.settle(i, B.Moved{c, v})):
  (+la, b2) = b
  (+le, +di) = b2
  +p = part_of(parts, j)
  +n = X.count(parts, pace(r, far), p)
  +w = B.settle(i, B.Moved{c, v})
  (Leads{False{}, j, n, r}, (V.requeue_seen(B.cell_asleep(c), c, i, v, V.Sits{V.Somewhere{}}, X.full(parts, p, j, n), j, apart(i, j, r, di), x),
    (M.right(open_one(parts, pace(r, far), p, j, w), later(r, far, parts, w), la), (M.right(S.hands(far, parts, part_of(parts, i), i, j), S.leads(j <> r, far, parts), le),
      (M.right(Bool.not(B.has_nat(j <> r, i)), S.distinct(j <> r), di), ((%cost_waits(r, j, far, parts) : M.Yes(Nat.is_le(1n+_, d))
        time_next(aw, k, S.waits(j <> r, far, parts), d, ti)), (count_kept(r, n), {==})))))))

def lead_done(m: B.Moved, +k: Nat, +aw: Bool, +i: Nat, +j: Nat, +r: +List<Nat>, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +y0: V.Eye,
  x: X.Stepped(parts, pace(r, far), j, part_of(parts, i), i, k, warm, m), mid: V.Moved_seen(m, V.Sits{V.Midway{}}, y0, i), +b: Behind(i, j, r, far, parts, B.settle(i, m)), +ti: M.Yes(in_time(aw, cost(k, j <> r, far, parts), d)), +cw: M.Yes(Bool.not(aw) || warm)) ->
    Somehow(path, far, d, hope, warm, parts, B.settle(i, m)):
  match m:
    case B.Moved{+c, +v}:
      +t = {B.settle(i, B.Moved{c, v}) : B.Work}
      +p = part_of(parts, i)
      +y1 = X.full(parts, part_of(parts, j), j, X.count(parts, pace(r, far), part_of(parts, j)))
      +e2 = {Bool.not(warm) && V.eye(X.full(parts, p, i, k), Some{c}) : Bool}
      +mi = {mid : M.Yes(V.placed(V.Midway{}, y0, i, v))}
      or_type(X.lit(parts, pace(r, far), part_of(parts, j), j, v), X.less(k, parts, p, i, c) || e2, Somehow(path, far, d, hope, warm, parts, t), x,
        +z => or_type(W.broken(v), V.placed(V.Somewhere{}, y1, j, v), Somehow(path, far, d, hope, warm, parts, t), z,
          +q => (Gone{}, W.requeue_broken(B.cell_asleep(c), c, i, v, q)),
          +q => lead_on(k, aw, c, v, i, j, r, path, far, d, hope, warm, parts, q, b, ti)),
        +z => or_type(X.less(k, parts, p, i, c), e2, Somehow(path, far, d, hope, warm, parts, t), z,
          +q => lead_less(k, aw, c, v, i, j, r, path, far, d, hope, warm, parts, y0, q, mi, b, ti),
          +q => lead_same(k, aw, c, v, i, j, r, path, far, d, hope, warm, parts, y0, q, mi, b, ti, cw)))

# The next block can take the item.
def sink_clear(p: Maybe<&2, B.Part>, +parts: +List<B.Part>, +last: S.Pace, +j: Nat, +ep: {part_of(parts, j) == p : Maybe<&2, B.Part>}, +h: M.Yes(S.is_sink(p))) -> M.Yes(V.clear(parts, X.ready(parts, last, p, j))):
  match p:
    case Some{B.Sink{}}:
      M.joined(Bool.not(V.overflow(part_of(parts, j))), True{}, no_gate(parts, j, Some{B.Sink{}}, ep, {==}), {==})
NOTSINK
def next_clear(+parts: +List<B.Part>, +last: S.Pace, +j: Nat, +g: M.Yes(good_one(parts, last, part_of(parts, j), j))) -> M.Yes(V.clear(parts, X.ready(parts, last, part_of(parts, j), j))):
  +p = part_of(parts, j)
  +c = V.clear(parts, X.ready(parts, last, p, j))
  W.or_else(S.is_sink(p), X.plain_part(p) && c, M.Yes(c), g, +a => sink_clear(p, parts, last, j, {==}, a), +a => M.right(X.plain_part(p), c, a))

def next_free(+parts: +List<B.Part>, +last: S.Pace, +j: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +ne: {Nat.is_eq(i, j) == False{} : Bool},
  +h: M.Yes(open_one(parts, last, part_of(parts, j), j, B.Work{cells, done, i <> rest, sold, wrong, lost})), +b: M.Yes(bare_one(part_of(parts, j), List.get(&2, B.Cell, cells, j)))) -> M.Yes(X.free(parts, last, part_of(parts, j), j, B.Work{cells, done, rest, sold, wrong, lost})):
  +p = part_of(parts, j)
  +y = X.ready(parts, last, p, j)
  +sk = S.is_sink(p)
  +va = X.vacant(List.get(&2, B.Cell, cells, j))
  +o = V.placed(V.Somewhere{}, y, j, B.Work{cells, done, rest, sold, wrong, lost})
  W.or_else(sk, V.placed(V.Somewhere{}, y, j, B.Work{cells, done, i <> rest, sold, wrong, lost}), M.Yes(sk || (o && va)), h, a => W.or_left(sk, o && va, a),
    +q => W.or_else(sk, va, M.Yes(sk || (o && va)), b, a => W.or_left(sk, o && va, a),
      +z => W.or_right(sk, o && va, M.joined(o, va, Q.pop_other(V.Somewhere{}, y, j, cells, done, i, rest, sold, wrong, lost, ne, q), z))))

def pop_line(aw: Bool, +y: V.Eye, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +h: M.Yes(V.placed(line_of(aw), y, i, B.Work{cells, done, i <> rest, sold, wrong, lost}))) -> M.Yes(V.placed(V.Midway{}, y, i, B.Work{cells, done, rest, sold, wrong, lost})):
  match aw:
    case True{}:
      Q.pop_own(y, cells, done, i, rest, sold, wrong, lost, h)
    case False{}:
      pop_some(y, cells, done, i, rest, sold, wrong, lost, h)

def lead_goes(part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +aw: Bool, +k: Nat, +j: Nat, +r: +List<Nat>, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +parts: +List<B.Part>, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +ep: {part_of(parts, i) == part : Maybe<&2, B.Part>}, +ec: {List.get(&2, B.Cell, cells, i) == cell : Maybe<&2, B.Cell>},
  +ro: M.Yes(S.hands(far, parts, part, i, j)), +fi: M.Yes(H.fits(part, Q.some_part(part), cell, i, parts, Q.raws(parts))), +mid: M.Yes(V.placed(V.Midway{}, X.full(parts, part, i, k), i, B.Work{cells, done, rest, sold, wrong, lost})),
  +np: M.Yes(V.clear(parts, X.full(parts, part, i, k))),
  +ga: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, B.Work{cells, done, rest, sold, wrong, lost})), +nj: M.Yes(V.clear(parts, X.ready(parts, pace(r, far), part_of(parts, j), j))), +fr: M.Yes(X.free(parts, pace(r, far), part_of(parts, j), j, B.Work{cells, done, rest, sold, wrong, lost})),
  +b: Behind(i, j, r, far, parts, B.visit(cell, part, parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})), +ti: M.Yes(in_time(aw, cost(k, j <> r, far, parts), d)), +cw: M.Yes(Bool.not(aw) || B.warm_of(t))) ->
    Somehow(path, far, d, hope, B.warm_of(t), parts, B.visit(cell, part, parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})):
  match part cell:
    case None{} +cell:
      (Gone{}, Empty.absurd(M.Yes(W.broken(B.visit(cell, None{}, parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}))), M.clash(ro)))
    case Some{+p} None{}:
      (Gone{}, Empty.absurd(M.Yes(W.broken(B.visit(None{}, Some{p}, parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}))), M.clash(fi)))
    case Some{+p} Some{+c}:
      +w = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      +y = X.full(parts, Some{p}, i, k)
      +m = B.update(Some{p}, c, parts, t, i, w)
      lead_done(m, k, aw, i, j, r, path, far, d, hope, B.warm_of(t), parts, y,
        (%Equal.sym(Maybe<&2, B.Part>, part_of(parts, i), Some{p}, ep) : X.Stepped(parts, pace(r, far), j, _, i, k, B.warm_of(t), m)
          X.lead_step(p, far, c, parts, pace(r, far), t, i, j, w, k, ro, (%ec : M.Yes(V.eye(y, _))
            V.placed_eye(w, V.Midway{}, y, i, mid)), fi, ga, nj, fr)), V.update_seen(Some{p}, c, parts, t, i, w, V.Sits{V.Midway{}}, y, i, np, mid), b, ti, cw)
