
# ---- Where the item is, and whether the time suffices ----

# Gone: something other than silicon got out, or the update loop failed. Hopes: no block of the trail is known
# to hold an item, and hope says that its inlet is not due yet. Leads: block i holds one and hands it on within 1 + k updates; more are the blocks after it.
# waits: its update of this tick is still to come.
type Spot is Data:
  Gone{}
  Hopes{}
  Leads{waits: Bool, i: Nat, k: Nat, more: +List<Nat>}

def line_of(aw: Bool) -> V.Line:
  match aw:
    case True{}:
      V.Awaits{}
    case False{}:
      V.Somewhere{}

# How many updates it takes at most until the last block has the item.
def cost(k: Nat, more: +List<Nat>, +far: Nat, +parts: +List<B.Part>) -> Nat:
  match more:
    case Nil{}:
      0n
    case Con{j, r}:
      1n+Nat.add(k, S.waits(j <> r, far, parts))

# n updates, one a tick, in d ticks with the present one; without it if this tick's is done.
def in_time(aw: Bool, n: Nat, d: Nat) -> Bool:
  match aw:
    case True{}:
      Nat.is_le(n, d)
    case False{}:
      Nat.is_le(1n+n, d)

def last_count(more: +List<Nat>, k: Nat, n: Nat) -> Bool:
  match more:
    case Nil{}:
      Nat.is_eq(k, n)
    case Con{j, r}:
      True{}

def pace(more: +List<Nat>, far: Nat) -> S.Pace:
  S.Pace{is_nil(more), far}

def Stage(s: Spot, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work) -> Data:
  match s:
    case Gone{}:
      M.Yes(W.broken(w))
    case Hopes{}:
      M.Both(M.Yes(later(path, far, parts, w)), M.Both(M.Yes(S.leads(path, far, parts)), M.Both(M.Yes(S.distinct(path)), M.Both(M.Yes(Nat.is_le(1n+S.waits(path, far, parts), d)), M.Yes(hope)))))
    case Leads{+aw, +i, +k, +more}:
      M.Both(M.Yes(V.placed(line_of(aw), X.full(parts, part_of(parts, i), i, k), i, w)), M.Both(M.Yes(later(more, far, parts, w)), M.Both(M.Yes(S.leads(i <> more, far, parts)), M.Both(M.Yes(S.distinct(i <> more)),
        M.Both(M.Yes(in_time(aw, cost(k, more, far, parts), d)), M.Both(M.Yes(last_count(more, k, X.count(parts, pace(more, far), part_of(parts, i)))), M.Yes(Bool.not(aw) || warm)))))))

# No later block holds anything.
def bare_spot(s: Spot, +path: +List<Nat>, +parts: +List<B.Part>, +w: B.Work) -> Bool:
  match s:
    case Gone{}:
      True{}
    case Hopes{}:
      spare(path, parts, w)
    case Leads{aw, i, k, more}:
      spare(more, parts, w)

def Tight(+s: Spot, +path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work) -> Data:
  M.Both(Stage(s, path, far, d, hope, warm, parts, w), M.Yes(bare_spot(s, path, parts, w)))

def Somehow(+path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work) -> Type:
  &s:Spot -> Stage(s, path, far, d, hope, warm, parts, w)

def Tightly(+path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work) -> Type:
  &s:Spot -> Tight(s, path, far, d, hope, warm, parts, w)

# ---- The lead is the furthest block that holds something ----

def or_type(a: Bool, -b: Bool, -P: Type, e: M.Yes(a || b), f: M.Yes(a) -> P, g: M.Yes(b) -> P) -> P:
  match a:
    case True{}:
      f({==})
    case False{}:
      g(e)

def eight_succ(b: Bool) -> {S.eight(b) == 1n+A.pred(S.eight(b)) : Nat}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def wait_succ(p: Maybe<&2, B.Part>, +far: Nat, +parts: +List<B.Part>) -> {S.wait(far, parts, p) == 1n+A.pred(S.wait(far, parts, p)) : Nat}:
  match p:
    case Some{B.Track{speed, armored, rot, front, aligned}}:
      {==}
    case Some{B.Hub{Nil{}}}:
      {==}
    case Some{B.Hub{Con{B.Way{+to, dir}, more}}}:
      eight_succ(B.slow(List.get(&2, B.Part, parts, to)))
    case Some{B.Span{phase, powered, Some{w}, open, near}}:
      {==}
    case Some{B.Span{phase, powered, None{}, open, near}}:
      {==}
    case Some{B.Oven{a, b, c, d}}:
      {==}
    case Some{B.Cross{a}}:
      {==}
    case Some{B.Gate{a, b, c}}:
      {==}
    case Some{B.Lifter{a, b, c}}:
      {==}
    case Some{B.Stack{a, b, c}}:
      {==}
    case Some{B.Sink{}}:
      {==}
    case Some{B.Fixed{}}:
      {==}
    case None{}:
      {==}

def cost_waits(more: +List<Nat>, +i: Nat, +far: Nat, +parts: +List<B.Part>) -> {S.waits(i <> more, far, parts) == cost(X.count(parts, pace(more, far), part_of(parts, i)), more, far, parts) : Nat}:
  match more:
    case Nil{}:
      {==}
    case Con{+j, +r}:
      Equal.cong(Nat, Nat, z => Nat.add(z, S.waits(j <> r, far, parts)), S.wait(far, parts, part_of(parts, i)), 1n+A.pred(S.wait(far, parts, part_of(parts, i))), wait_succ(part_of(parts, i), far, parts))

def count_kept(more: +List<Nat>, +n: Nat) -> M.Yes(last_count(more, n, n)):
  match more:
    case Nil{}:
      A.is_eq_refl(n)
    case Con{j, r}:
      {==}

def none_left(a: Bool, +b: Bool, +e: {(a || b) == False{} : Bool}) -> M.Yes(Bool.not(a)):
  match a:
    case True{}:
      H.no_yes(M.Yes(False{}), Equal.sym(Bool, True{}, False{}, e))
    case False{}:
      {==}

def none_right(a: Bool, b: Bool, +e: {(a || b) == False{} : Bool}) -> M.Yes(Bool.not(b)):
  match a b:
    case True{} +b:
      H.no_yes(M.Yes(Bool.not(b)), Equal.sym(Bool, True{}, False{}, e))
    case False{} True{}:
      H.no_yes(M.Yes(False{}), Equal.sym(Bool, True{}, False{}, e))
    case False{} False{}:
      {==}

def fits_none(p: Maybe<&2, B.Part>, c: Maybe<&2, B.Cell>, +i: Nat, +parts: +List<B.Part>, +h: M.Yes(H.fits(p, Q.some_part(p), c, i, parts, Q.raws(parts)))) -> M.Yes(X.no_silicon(c)):
  match p c:
    case Some{+p} Some{B.Stock{+sand, +coal, +silicon, +take, +turn, +buffer, +count, +had}}:
      X.no_sil(coal, sand, silicon, M.left(H.store_ok(Q.rawk(), coal, sand, silicon), H.queue_ok(Q.rawk(), buffer), h))
    case p None{}:
      {==}
    case None{} Some{B.Stock{+sand, +coal, +silicon, +take, +turn, +buffer, +count, +had}}:
      H.no_yes(M.Yes(X.no_silicon(Some{B.Stock{sand, coal, silicon, take, turn, buffer, count, had}})), h)
NOSTOCK
# The same place in the order, seen with another eye.
def new_eye(w: B.Work, +l: V.Line, +y: V.Eye, +z: V.Eye, +j: Nat, +h: M.Yes(V.placed(l, y, j, w)), +e: M.Yes(V.eye(z, cell_of(w, j)))) -> M.Yes(V.placed(l, z, j, w)):
  match w:
    case B.Work{+cells, +done, +todo, sold, wrong, lost}:
      +c = List.get(&2, B.Cell, cells, j)
      +n = V.lined(l, B.asleep(c), V.tally(done, j), V.tally(todo, j))
      M.joined(V.eye(z, c), n, e, M.right(V.eye(y, c), n, h))

def first_bare(b: Bool, +i: Nat, +more: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work, +e: {bare_one(part_of(parts, i), cell_of(w, i)) == b : Bool}, +h: M.Yes(later(i <> more, far, parts, w)), +sp: M.Yes(spare(more, parts, w)),
  +l: M.Yes(S.leads(i <> more, far, parts)), +di: M.Yes(S.distinct(i <> more)), +ti: M.Yes(Nat.is_le(1n+S.waits(i <> more, far, parts), d)), +ho: M.Yes(hope), +hw: M.Yes(H.sane(parts, Q.raws(parts), w))) -> Tightly(i <> more, far, d, hope, warm, parts, w):
  match b:
    case True{}:
      (Hopes{}, ((h, (l, (di, (ti, ho)))), M.joined(bare_one(part_of(parts, i), cell_of(w, i)), spare(more, parts, w), e, sp)))
    case False{}:
      +p = part_of(parts, i)
      +pc = pace(more, far)
      +sk = S.is_sink(p)
      +va = X.vacant(cell_of(w, i))
      +n = X.count(parts, pc, p)
      +y = X.ready(parts, pc, p, i)
      +pl = {X.not_sink(sk, V.placed(V.Somewhere{}, y, i, w), none_left(sk, va, e), M.left(open_one(parts, pc, p, i, w), later(more, far, parts, w), h)) : M.Yes(V.placed(V.Somewhere{}, y, i, w))}
      (Leads{False{}, i, n, more}, ((new_eye(w, V.Somewhere{}, y, X.full(parts, p, i, n), i, pl,
          X.filled(cell_of(w, i), X.kind_part(p), X.width(parts, p, n), X.speed_part(p), X.skip_part(p, i), X.wide_ready(p, pc, parts), none_right(sk, va, e), fits_none(p, cell_of(w, i), i, parts, Q.fits_at(parts, i, p, w, {==}, hw)), V.placed_eye(w, V.Somewhere{}, y, i, pl))),
        (M.right(open_one(parts, pc, p, i, w), later(more, far, parts, w), h), (l, (di, ((%cost_waits(more, i, far, parts) : M.Yes(Nat.is_le(1n+_, d))
          ti), (count_kept(more, n), {==})))))), sp))

def less_time(+a: Nat, +b: Nat, +d: Nat, +h: M.Yes(Nat.is_le(1n+Nat.add(a, b), d))) -> M.Yes(Nat.is_le(1n+b, d)):
  A.le_trans(1n+b, 1n+Nat.add(a, b), d, A.le_add_l(a, b), h)

def tight_more(s: Spot, +i: Nat, +j: Nat, +r: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work, +h: M.Yes(later(i <> (j <> r), far, parts, w)),
  +l: M.Yes(S.leads(i <> (j <> r), far, parts)), +di: M.Yes(S.distinct(i <> (j <> r))), +ti: M.Yes(Nat.is_le(1n+S.waits(i <> (j <> r), far, parts), d)), +ho: M.Yes(hope), +hw: M.Yes(H.sane(parts, Q.raws(parts), w)), x: Tight(s, j <> r, far, d, hope, warm, parts, w)) ->
    Tightly(i <> (j <> r), far, d, hope, warm, parts, w):
  match s:
    case Gone{}:
      (Gone{}, x)
    case Leads{+aw, +m, +k, +more}:
      (Leads{aw, m, k, more}, x)
    case Hopes{}:
      first_bare(bare_one(part_of(parts, i), cell_of(w, i)), i, j <> r, far, d, hope, warm, parts, w, {==}, h, T.second(Stage(Hopes{}, j <> r, far, d, hope, warm, parts, w), M.Yes(spare(j <> r, parts, w)), x), l, di, ti, ho, hw)

def tight_with(+i: Nat, +j: Nat, +r: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work, +h: M.Yes(later(i <> (j <> r), far, parts, w)),
  +l: M.Yes(S.leads(i <> (j <> r), far, parts)), +di: M.Yes(S.distinct(i <> (j <> r))), +ti: M.Yes(Nat.is_le(1n+S.waits(i <> (j <> r), far, parts), d)), +ho: M.Yes(hope), +hw: M.Yes(H.sane(parts, Q.raws(parts), w)), g: Tightly(j <> r, far, d, hope, warm, parts, w)) ->
    Tightly(i <> (j <> r), far, d, hope, warm, parts, w):
  (+s, x) = g
  tight_more(s, i, j, r, far, d, hope, warm, parts, w, h, l, di, ti, ho, hw, x)

# From blocks that may hold something to a lead with only empty blocks after it.
def tighten(path: +List<Nat>, +far: Nat, +d: Nat, +hope: Bool, +warm: Bool, +parts: +List<B.Part>, +w: B.Work, +h: M.Yes(later(path, far, parts, w)),
  +l: M.Yes(S.leads(path, far, parts)), +di: M.Yes(S.distinct(path)), +ti: M.Yes(Nat.is_le(1n+S.waits(path, far, parts), d)), +ho: M.Yes(hope), +hw: M.Yes(H.sane(parts, Q.raws(parts), w))) -> Tightly(path, far, d, hope, warm, parts, w):
  match path:
    case Nil{}:
      (Gone{}, Empty.absurd(Tight(Gone{}, Nil{}, far, d, hope, warm, parts, w), M.clash(l)))
    case Con{+i, Nil{}}:
      first_bare(bare_one(part_of(parts, i), cell_of(w, i)), i, Nil{}, far, d, hope, warm, parts, w, {==}, h, {==}, l, di, ti, ho, hw)
    case Con{+i, Con{+j, +r}}:
      tight_with(i, j, r, far, d, hope, warm, parts, w, h, l, di, ti, ho, hw,
        tighten(j <> r, far, d, hope, warm, parts, w, M.right(open_one(parts, pace(j <> r, far), part_of(parts, i), i, w), later(j <> r, far, parts, w), h), M.right(S.hands(far, parts, part_of(parts, i), i, j), S.leads(j <> r, far, parts), l),
          M.right(Bool.not(B.has_nat(j <> r, i)), S.distinct(j <> r), di), less_time(S.wait(far, parts, part_of(parts, i)), S.waits(j <> r, far, parts), d, ti), ho, hw))
