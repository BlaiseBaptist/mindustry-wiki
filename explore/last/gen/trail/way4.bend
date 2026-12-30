
# ---- The last belt ----

def nears_more(load: M.Load, +n: Nat, +speed: U32, +h: M.Yes(V.nears(load, n, speed))) -> M.Yes(V.nears(load, 1n+n, speed)):
  match load:
    case M.Empty{}:
      h
    case M.One{a, +p}:
      Last.soon_more(n, speed, p, h)
    case M.Two{a, +p, b, q}:
      Last.soon_more(n, speed, p, h)
    case M.Three{a, +p, b, q, c, r}:
      Last.soon_more(n, speed, p, h)

def bear_more(c: B.Cell, +n: Nat, +speed: U32, +skip: Nat, +h: M.Yes(V.eye(V.Bearing{0n, n, speed, skip}, Some{c}))) -> M.Yes(V.eye(V.Bearing{0n, 1n+n, speed, skip}, Some{c})):
  match c:
    case B.Belt{+load, +low, +nap}:
      +a = Nat.is_eq(nap, 0n)
      M.joined(a, V.nears(load, 1n+n, speed), M.left(a, V.nears(load, n, speed), h), nears_more(load, n, speed, M.right(a, V.nears(load, n, speed), h)))
BEARS
def less_last(k: Nat, +parts: +List<B.Part>, +speed: U32, +arm: Bool, +rot: Game.Rot, +to: Nat, +i: Nat, +c: B.Cell, +h: M.Yes(X.less(k, parts, X.belt_part(speed, arm, rot, to), i, c))) -> M.Yes(V.eye(X.full(parts, X.belt_part(speed, arm, rot, to), i, k), Some{c})):
  match k:
    case 0n:
      H.no_yes(M.Yes(V.eye(X.full(parts, X.belt_part(speed, arm, rot, to), i, 0n), Some{c})), h)
    case 1n++n:
      bear_more(c, n, speed, i, h)

# The outside holds nothing.
def none_sunk(c: Maybe<&2, B.Cell>, +k: Nat, +speed: U32, +skip: Nat, +h: M.Yes(V.eye(V.Bearing{3n, k, speed, skip}, c))) -> Empty:
  match c:
    case None{}:
      M.clash(h)
SUNKS
def sink_lit(p: Maybe<&2, B.Part>, +parts: +List<B.Part>, +last: S.Pace, +v: Nat, +w: B.Work, +s: M.Yes(S.is_sink(p)), +h: M.Yes(X.lit(parts, last, p, v, w))) -> M.Yes(W.broken(w)):
  match p:
    case Some{B.Sink{}}:
      +y = X.full(parts, Some{B.Sink{}}, v, X.count(parts, last, Some{B.Sink{}}))
      W.or_else(W.broken(w), V.placed(V.Somewhere{}, y, v, w), M.Yes(W.broken(w)), h, a => a,
        +a => Empty.absurd(M.Yes(W.broken(w)), none_sunk(cell_of(w, v), 7n, M.one(), v, V.placed_eye(w, V.Somewhere{}, y, v, a))))
NOTLIT
def sink_lands(p: Maybe<&2, B.Part>, +parts: +List<B.Part>, +v: Nat, +dir: Game.Rot, +f: B.From, +s: M.Yes(S.is_sink(p))) -> M.Yes(S.lands(3n, parts, Some{v}, p, dir, f, v)):
  match p:
    case Some{B.Sink{}}:
      M.joined(Nat.is_eq(v, v), True{}, A.is_eq_refl(v), {==})
NOTLAND
def last_stays(m: B.Moved, +k: Nat, +i: Nat, +v: Nat, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +y0: V.Eye, +speed: U32, +arm: Bool, +rot: Game.Rot,
  +ep: {part_of(parts, i) == X.belt_part(speed, arm, rot, v) : Maybe<&2, B.Part>}, +sv: M.Yes(S.is_sink(part_of(parts, v))), x: X.Stepped(parts, S.Pace{True{}, far}, v, X.belt_part(speed, arm, rot, v), i, k, warm, m), mid: V.Moved_seen(m, V.Sits{V.Midway{}}, y0, i),
  +le: M.Yes(S.leads([i], far, parts)), +di: M.Yes(S.distinct([i])), +lc: M.Yes(last_count(Nil{}, k, X.count(parts, S.Pace{True{}, far}, part_of(parts, i)))), +d1: M.Yes(Nat.is_le(1n, d))) ->
    Somehow(path, far, d, hope, warm, parts, B.settle(i, m)):
  match m:
    case B.Moved{+c, +w}:
      +t = {B.settle(i, B.Moved{c, w}) : B.Work}
      +p = X.belt_part(speed, arm, rot, v)
      +ey = V.eye(X.full(parts, p, i, k), Some{c})
      +e2 = {Bool.not(warm) && ey : Bool}
      +mi = {mid : M.Yes(V.placed(V.Midway{}, y0, i, w))}
      or_type(X.lit(parts, S.Pace{True{}, far}, part_of(parts, v), v, w), X.less(k, parts, p, i, c) || e2, Somehow(path, far, d, hope, warm, parts, t), x,
        +z => (Gone{}, W.requeue_broken(B.cell_asleep(c), c, i, w, sink_lit(part_of(parts, v), parts, S.Pace{True{}, far}, v, w, sv, z))),
        +z => +e = {W.or_else(X.less(k, parts, p, i, c), e2, M.Yes(ey), z, +a => less_last(k, parts, speed, arm, rot, v, i, c, a), +a => M.right(Bool.not(warm), ey, a)) : M.Yes(ey)}
          (Leads{False{}, i, k, Nil{}}, (own_place(B.cell_asleep(c), c, i, w, y0, X.full(parts, part_of(parts, i), i, k), {==}, mi, (%Equal.sym(Maybe<&2, B.Part>, part_of(parts, i), p, ep) : M.Yes(V.eye(X.full(parts, _, i, k), Some{c}))
            e)), ({==}, (le, (di, (d1, (lc, {==}))))))))

def last_goes(part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +k: Nat, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work,
  +ep: {part_of(parts, i) == part : Maybe<&2, B.Part>}, +ec: {cell_of(w, i) == cell : Maybe<&2, B.Cell>},
  +ro: M.Yes(S.way_out(far, parts, part)), +fi: M.Yes(H.fits(part, Q.some_part(part), cell, i, parts, Q.raws(parts))), +mid: M.Yes(V.placed(V.Midway{}, X.full(parts, part, i, k), i, w)),
  +np: M.Yes(V.clear(parts, X.full(parts, part, i, k))),
  +ga: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, w)), +le: M.Yes(S.leads([i], far, parts)), +di: M.Yes(S.distinct([i])), +lc: M.Yes(last_count(Nil{}, k, X.count(parts, S.Pace{True{}, far}, part_of(parts, i)))), +d1: M.Yes(Nat.is_le(1n, d))) ->
    Somehow(path, far, d, hope, B.warm_of(t), parts, B.visit(cell, part, parts, t, i, w)):
  match part cell:
    case +part None{}:
      (Gone{}, Empty.absurd(M.Yes(W.broken(B.visit(None{}, part, parts, t, i, w))), no_cell(X.full(parts, part, i, k), (%ec : M.Yes(V.eye(X.full(parts, part, i, k), _))
        V.placed_eye(w, V.Midway{}, X.full(parts, part, i, k), i, mid)))))
    case Some{B.Track{+speed, +arm, +rot, Some{+v}, False{}}} Some{+c}:
      +p = X.belt_part(speed, arm, rot, v)
      +last = {S.Pace{True{}, far} : S.Pace}
      +y = X.full(parts, p, i, k)
      +sv = {M.right(S.quick(far, speed), S.is_sink(part_of(parts, v)), ro) : M.Yes(S.is_sink(part_of(parts, v)))}
      last_stays(B.update(p, c, parts, t, i, w), k, i, v, path, far, d, hope, B.warm_of(t), parts, y, speed, arm, rot, ep, sv,
        X.lead_belt(c, speed, arm, rot, v, parts, last, t, i, v, w, k, (%ec : M.Yes(V.eye(y, _))
          V.placed_eye(w, V.Midway{}, y, i, mid)), fi, sink_lands(part_of(parts, v), parts, v, rot, B.supply(i), sv), ga, sink_clear(part_of(parts, v), parts, last, v, {==}, sv),
          W.or_left(S.is_sink(part_of(parts, v)), V.placed(V.Somewhere{}, X.ready(parts, last, part_of(parts, v), v), v, w) && X.vacant(cell_of(w, v)), sv)),
        V.update_seen(p, c, parts, t, i, w, V.Sits{V.Midway{}}, y, i, np, mid), le, di, lc, d1)
    case Some{B.Sink{}} Some{+c}:
      +y = X.full(parts, Some{B.Sink{}}, i, k)
      (Gone{}, Empty.absurd(M.Yes(W.broken(B.visit(Some{c}, Some{B.Sink{}}, parts, t, i, w))), none_sunk(cell_of(w, i), 7n, M.one(), i, V.placed_eye(w, V.Midway{}, y, i, mid))))
NOWAY
def no_cell(y: V.Eye, +h: M.Yes(V.eye(y, None{}))) -> Empty:
  match y:
    case V.Unused{+n, k, speed, skip}:
      X.and_no(Nat.is_eq(n, 3n), h)
    case V.Bearing{+n, k, speed, skip}:
      X.and_no(Nat.is_eq(n, 3n), h)
    case V.Young{n}:
      M.clash(h)
    case V.Turns{}:
      M.clash(h)
