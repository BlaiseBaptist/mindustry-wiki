
# ---- All visits of a tick ----

def tight_lead(s: Spot, +aw: Bool, +i: Nat, +k: Nat, +j: Nat, +r: +List<Nat>, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work, +st: Stage(Leads{aw, i, k, j <> r}, path, far, d, hope, warm, parts, w), +x: Tight(s, j <> r, far, d, True{}, warm, parts, w)) ->
    Tightly(path, far, d, hope, warm, parts, w):
  match s:
    case Gone{}:
      (Gone{}, x)
    case Leads{+aw2, +m, +k2, +more}:
      (Leads{aw2, m, k2, more}, x)
    case Hopes{}:
      (Leads{aw, i, k, j <> r}, (st, T.second(Stage(Hopes{}, j <> r, far, d, True{}, warm, parts, w), M.Yes(spare(j <> r, parts, w)), x)))

def tight_leads(+aw: Bool, +i: Nat, +k: Nat, +j: Nat, +r: +List<Nat>, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work, +st: Stage(Leads{aw, i, k, j <> r}, path, far, d, hope, warm, parts, w), g: Tightly(j <> r, far, d, True{}, warm, parts, w)) ->
    Tightly(path, far, d, hope, warm, parts, w):
  (+s, x) = g
  tight_lead(s, aw, i, k, j, r, path, far, d, hope, warm, parts, w, st, x)

def tight_spot(s: Spot, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work, +st: Stage(s, path, far, d, hope, warm, parts, w), +hw: M.Yes(H.sane(parts, Q.raws(parts), w))) -> Tightly(path, far, d, hope, warm, parts, w):
  match s:
    case Gone{}:
      (Gone{}, (st, {==}))
    case Hopes{}:
      (+la, s1) = st
      (+le, s2) = s1
      (+di, s3) = s2
      (+ti, +ho) = s3
      tighten(path, far, d, hope, warm, parts, w, la, le, di, ti, ho, hw)
    case Leads{+aw, +i, +k, Nil{}}:
      (Leads{aw, i, k, Nil{}}, (st, {==}))
    case Leads{+aw, +i, +k, Con{+j, +r}}:
      (+pl, s1) = st
      (+la, s2) = s1
      (+le, s3) = s2
      (+di, s4) = s3
      (+ti, +s5) = s4
      tight_leads(aw, i, k, j, r, path, far, d, hope, warm, parts, w, st, tighten(j <> r, far, d, True{}, warm, parts, w, la, M.right(S.hands(far, parts, part_of(parts, i), i, j), S.leads(j <> r, far, parts), le),
        M.right(Bool.not(B.has_nat(j <> r, i)), S.distinct(j <> r), di), time_next(aw, k, S.waits(j <> r, far, parts), d, ti), {==}, hw))

def tight_some(+path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work, +hw: M.Yes(H.sane(parts, Q.raws(parts), w)), g: Somehow(path, far, d, hope, warm, parts, w)) -> Tightly(path, far, d, hope, warm, parts, w):
  (+s, st) = g
  tight_spot(s, path, far, d, hope, warm, parts, w, st, hw)

def visit_tight(+path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +parts: +List<B.Part>, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +hw: M.Yes(H.sane(parts, Q.raws(parts), B.Work{cells, done, i <> rest, sold, wrong, lost})), +ga: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, B.Work{cells, done, i <> rest, sold, wrong, lost})), +d1: M.Yes(Nat.is_le(1n, d)),
  g: Tightly(path, far, d, hope, B.warm_of(t), parts, B.Work{cells, done, i <> rest, sold, wrong, lost})) ->
    Somehow(path, far, d, hope, B.warm_of(t), parts, B.visit(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})):
  (+s, x) = g
  visit_spot(s, path, far, d, hope, parts, t, cells, done, i, rest, sold, wrong, lost, x, hw, ga, d1)

def no_todo(w: B.Work) -> Bool:
  match w:
    case B.Work{cells, done, Nil{}, sold, wrong, lost}:
      True{}
    case o:
      False{}

# What else holds after the last visit, as long as nothing went wrong.
def Calm(s: Spot, +n: Nat, +parts: +List<B.Part>, +w: B.Work) -> Data:
  match s:
    case Gone{}:
      Unit
    case o:
      M.Both(M.Yes(Q.quiet(n, parts, w)), M.Both(M.Yes(X.gated(List.length(&2, B.Part, parts), parts, w)), M.Yes(no_todo(w))))

def Ran(+path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +n: Nat, +parts: +List<B.Part>, +w: B.Work) -> Type:
  &s:Spot -> M.Both(Stage(s, path, far, d, hope, warm, parts, w), Calm(s, n, parts, w))

def calm_of(s: Spot, +n: Nat, +parts: +List<B.Part>, +w: B.Work, +a: M.Yes(Q.quiet(n, parts, w)), +b: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, w)), +c: M.Yes(no_todo(w))) -> Calm(s, n, parts, w):
  match s:
    case Gone{}:
      Unit{}
    case Hopes{}:
      (a, (b, c))
    case Leads{aw, i, k, more}:
      (a, (b, c))

def ran_out(+path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +n: Nat, +parts: +List<B.Part>, +w: B.Work, +a: M.Yes(Q.quiet(n, parts, w)), +b: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, w)), +c: M.Yes(no_todo(w)), g: Somehow(path, far, d, hope, warm, parts, w)) ->
    Ran(path, far, d, hope, warm, n, parts, w):
  (+s, st) = g
  (s, (st, calm_of(s, n, parts, w, a, b, c)))

def from_zero(q: Nat) -> M.Yes(Nat.is_le(1n, 1n+q)):
  match q:
    case 0n:
      {==}
    case 1n+q:
      {==}

def run_spot(fuel: Nat, w: B.Work, +path: +List<Nat>, +far: Nat, +q: Nat, +hope: Bool, +n: Nat, +parts: +List<B.Part>, +t: B.Tick, +en: {Nat.add(q, 2n+n) == 40n : Nat}, +sn: M.Yes(Q.steps(1n+n)), +ev: M.Yes(Q.evens(parts)),
  +hq: M.Yes(Q.quiet(n, parts, w)), +ga: M.Yes(X.gated(List.length(&2, B.Part, parts), parts, w)), g: Somehow(path, far, 1n+q, hope, B.warm_of(t), parts, w)) -> Ran(path, far, 1n+q, hope, B.warm_of(t), n, parts, B.run(fuel, parts, t, w)):
  match fuel w:
    case 0n B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      ran_out(path, far, 1n+q, hope, B.warm_of(t), n, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}, hq, ga, {==}, g)
    case 0n B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      (Gone{}, ({==}, Unit{}))
    case 1n+f B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      ran_out(path, far, 1n+q, hope, B.warm_of(t), n, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}, hq, ga, {==}, g)
    case 1n+f B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      +w0 = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
      +len = List.length(&2, B.Part, parts)
      +hw = {M.left(H.sane(parts, Q.raws(parts), w0), Q.calms(len, n, parts, w0), hq) : M.Yes(H.sane(parts, Q.raws(parts), w0))}
      run_spot(f, B.visit(List.get(&2, B.Cell, cells, i), part_of(parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}), path, far, q, hope, n, parts, t, en, sn, ev,
        Q.quiet_visit(parts, n, q, t, cells, done, i, rest, sold, wrong, lost, en, sn, ev, hq), gated_visit(len, parts, t, cells, done, i, rest, sold, wrong, lost, ga),
        visit_tight(path, far, 1n+q, hope, parts, t, cells, done, i, rest, sold, wrong, lost, hw, ga, from_zero(q), tight_some(path, far, 1n+q, hope, B.warm_of(t), parts, w0, hw, g)))

# ---- From one tick to the next ----

def rev_tally(+done: +List<Nat>, +j: Nat) -> {V.tally(List.reverse.go(&2, Nat, done, Nil{}), j) == Nat.add(V.tally(done, j), 0n) : Nat}:
  V.tally_rev(done, Nil{}, j)

def next_line(l: V.Line, s: Bool, +a: Nat, +h: M.Yes(V.lined(l, s, a, 0n))) -> M.Yes(next_ok(l, s, Nat.add(a, 0n))):
  match l s:
    case V.Awaits{} +s:
      H.no_yes(M.Yes(next_ok(V.Awaits{}, s, Nat.add(a, 0n))), h)
    case V.Updated{} s:
      {==}
    case V.Midway{} s:
      h
    case V.Somewhere{} s:
      h

# The line it has in the next tick.
def next_ok(l: V.Line, s: Bool, b: Nat) -> Bool:
  match l:
    case V.Awaits{}:
      False{}
    case V.Updated{}:
      True{}
    case V.Midway{}:
      V.lined(V.Midway{}, s, 0n, b)
    case V.Somewhere{}:
      V.lined(V.Somewhere{}, s, 0n, b)

def next_some(+y: V.Eye, +j: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +h: M.Yes(V.placed(V.Somewhere{}, y, j, B.Work{cells, done, Nil{}, sold, wrong, lost}))) ->
    M.Yes(V.placed(V.Somewhere{}, y, j, Q.next_work(B.Work{cells, done, Nil{}, sold, wrong, lost}))):
  +c = List.get(&2, B.Cell, cells, j)
  +s = B.asleep(c)
  +a = V.tally(done, j)
  %Equal.sym(Nat, V.tally(List.reverse.go(&2, Nat, done, Nil{}), j), Nat.add(a, 0n), rev_tally(done, j)) : M.Yes(V.eye(y, c) && V.lined(V.Somewhere{}, s, 0n, _))
  M.joined(V.eye(y, c), V.lined(V.Somewhere{}, s, 0n, Nat.add(a, 0n)), M.left(V.eye(y, c), V.lined(V.Somewhere{}, s, a, 0n), h), next_line(V.Somewhere{}, s, a, M.right(V.eye(y, c), V.lined(V.Somewhere{}, s, a, 0n), h)))

def next_mid(+y: V.Eye, +j: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +h: M.Yes(V.placed(V.Midway{}, y, j, B.Work{cells, done, Nil{}, sold, wrong, lost}))) ->
    M.Yes(V.placed(V.Midway{}, y, j, Q.next_work(B.Work{cells, done, Nil{}, sold, wrong, lost}))):
  +c = List.get(&2, B.Cell, cells, j)
  +s = B.asleep(c)
  +a = V.tally(done, j)
  %Equal.sym(Nat, V.tally(List.reverse.go(&2, Nat, done, Nil{}), j), Nat.add(a, 0n), rev_tally(done, j)) : M.Yes(V.eye(y, c) && V.lined(V.Midway{}, s, 0n, _))
  M.joined(V.eye(y, c), V.lined(V.Midway{}, s, 0n, Nat.add(a, 0n)), M.left(V.eye(y, c), V.lined(V.Midway{}, s, a, 0n), h), next_line(V.Midway{}, s, a, M.right(V.eye(y, c), V.lined(V.Midway{}, s, a, 0n), h)))

def awake_line(s: Bool, +b: Nat, +n: {s == False{} : Bool}, +h: M.Yes(V.lined(V.Somewhere{}, s, 0n, b))) -> M.Yes(V.lined(V.Awaits{}, s, 0n, b)):
  match s:
    case False{}:
      M.joined(Nat.is_eq(b, 1n), True{}, h, {==})
    case True{}:
      H.no_yes(M.Yes(V.lined(V.Awaits{}, True{}, 0n, b)), Equal.sym(Bool, True{}, False{}, n))

def zero_eq(n: Nat, +h: M.Yes(Nat.is_eq(n, 0n))) -> {Nat.is_eq(n, 60n) == False{} : Bool}:
  match n:
    case 0n:
      {==}
    case 1n+n:
      H.no_yes({Nat.is_eq(1n+n, 60n) == False{} : Bool}, h)

# A block that holds an item is awake.
def bear_awake(c: Maybe<&2, B.Cell>, +kd: Nat, +k: Nat, +speed: U32, +skip: Nat, +h: M.Yes(V.eye(V.Bearing{kd, k, speed, skip}, c))) -> {B.asleep(c) == False{} : Bool}:
  match c:
    case None{}:
      {==}
    case Some{B.Belt{+load, +low, +nap}}:
      +v = {Nat.is_eq(nap, 0n) && V.nears(load, k, speed) : Bool}
      zero_eq(nap, M.left(Nat.is_eq(nap, 0n), V.nears(load, k, speed), M.right(Nat.is_eq(kd, 0n), v, h)))
AWAKES
def later_next(path: +List<Nat>, +far: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +h: M.Yes(later(path, far, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}))) ->
    M.Yes(later(path, far, parts, Q.next_work(B.Work{cells, done, Nil{}, sold, wrong, lost}))):
  match path:
    case Nil{}:
      {==}
    case Con{+j, +r}:
      +w = {B.Work{cells, done, Nil{}, sold, wrong, lost} : B.Work}
      +v = Q.next_work(w)
      +l = {S.Pace{is_nil(r), far} : S.Pace}
      +p = part_of(parts, j)
      +y = X.ready(parts, l, p, j)
      +sk = S.is_sink(p)
      M.joined(open_one(parts, l, p, j, v), later(r, far, parts, v), W.or_else(sk, V.placed(V.Somewhere{}, y, j, w), M.Yes(sk || V.placed(V.Somewhere{}, y, j, v)), M.left(open_one(parts, l, p, j, w), later(r, far, parts, w), h), a => W.or_left(sk, V.placed(V.Somewhere{}, y, j, v), a),
        +a => W.or_right(sk, V.placed(V.Somewhere{}, y, j, v), next_some(y, j, cells, done, sold, wrong, lost, a))), later_next(r, far, parts, cells, done, sold, wrong, lost, M.right(open_one(parts, l, p, j, w), later(r, far, parts, w), h)))

def gated_next(n: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +h: M.Yes(X.gated(n, parts, B.Work{cells, done, Nil{}, sold, wrong, lost}))) ->
    M.Yes(X.gated(n, parts, Q.next_work(B.Work{cells, done, Nil{}, sold, wrong, lost}))):
  match n:
    case 0n:
      {==}
    case 1n++j:
      +w = {B.Work{cells, done, Nil{}, sold, wrong, lost} : B.Work}
      +v = Q.next_work(w)
      +g = Bool.not(X.is_gate(part_of(parts, j)))
      +p = V.placed(V.Midway{}, V.Turns{}, j, v)
      M.joined(gate_one(parts, j, v), X.gated(j, parts, v), W.or_else(g, V.placed(V.Midway{}, V.Turns{}, j, w), M.Yes(g || p), M.left(gate_one(parts, j, w), X.gated(j, parts, w), h), a => W.or_left(g, p, a),
        +a => W.or_right(g, p, next_mid(V.Turns{}, j, cells, done, sold, wrong, lost, a))), gated_next(j, parts, cells, done, sold, wrong, lost, M.right(gate_one(parts, j, w), X.gated(j, parts, w), h)))

# The lead waits for its update of the new tick.
def lead_next(+y: V.Eye, +j: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +n: {B.asleep(List.get(&2, B.Cell, cells, j)) == False{} : Bool}, +h: M.Yes(V.placed(V.Somewhere{}, y, j, B.Work{cells, done, Nil{}, sold, wrong, lost}))) ->
    M.Yes(V.placed(V.Awaits{}, y, j, Q.next_work(B.Work{cells, done, Nil{}, sold, wrong, lost}))):
  +c = List.get(&2, B.Cell, cells, j)
  +s = B.asleep(c)
  +g = {next_some(y, j, cells, done, sold, wrong, lost, h) : M.Yes(V.placed(V.Somewhere{}, y, j, Q.next_work(B.Work{cells, done, Nil{}, sold, wrong, lost})))}
  +b = V.tally(List.reverse.go(&2, Nat, done, Nil{}), j)
  M.joined(V.eye(y, c), V.lined(V.Awaits{}, s, 0n, b), M.left(V.eye(y, c), V.lined(V.Somewhere{}, s, 0n, b), g), awake_line(s, b, n, M.right(V.eye(y, c), V.lined(V.Somewhere{}, s, 0n, b), g)))
