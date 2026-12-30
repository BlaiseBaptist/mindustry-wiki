
# ---- An item lands in the next block, behind at most two gates ----

def some_rot(m: Maybe<&2, Game.Rot>, d: Game.Rot) -> Game.Rot:
  match m:
    case Some{x}:
      x
    case None{}:
      d

def same_turn(+a: Game.Rot, +d: Game.Rot, +e: {Some{a} == Some{d} : Maybe<&2, Game.Rot>}) -> {a == d : Game.Rot}:
  Equal.cong(Maybe<&2, Game.Rot>, Game.Rot, m => some_rot(m, a), Some{a}, Some{d}, e)

def yes_to(b: Bool, +h: M.Yes(b)) -> {b == True{} : Bool}:
  h

def rot_eq(a: Game.Rot, b: Game.Rot, +h: M.Yes(P.same_rot(a, b))) -> {b == a : Game.Rot}:
  match a b:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      H.no_yes({Game.North{} == Game.East{} : Game.Rot}, h)
    case Game.East{} Game.West{}:
      H.no_yes({Game.West{} == Game.East{} : Game.Rot}, h)
    case Game.East{} Game.South{}:
      H.no_yes({Game.South{} == Game.East{} : Game.Rot}, h)
    case Game.North{} Game.East{}:
      H.no_yes({Game.East{} == Game.North{} : Game.Rot}, h)
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      H.no_yes({Game.West{} == Game.North{} : Game.Rot}, h)
    case Game.North{} Game.South{}:
      H.no_yes({Game.South{} == Game.North{} : Game.Rot}, h)
    case Game.West{} Game.East{}:
      H.no_yes({Game.East{} == Game.West{} : Game.Rot}, h)
    case Game.West{} Game.North{}:
      H.no_yes({Game.North{} == Game.West{} : Game.Rot}, h)
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      H.no_yes({Game.South{} == Game.West{} : Game.Rot}, h)
    case Game.South{} Game.East{}:
      H.no_yes({Game.East{} == Game.South{} : Game.Rot}, h)
    case Game.South{} Game.North{}:
      H.no_yes({Game.North{} == Game.South{} : Game.Rot}, h)
    case Game.South{} Game.West{}:
      H.no_yes({Game.West{} == Game.South{} : Game.Rot}, h)
    case Game.South{} Game.South{}:
      {==}

def rot_self(a: Game.Rot) -> M.Yes(P.same_rot(a, a)):
  match a:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def not_yes(a: Bool, +h: M.Yes(Bool.not(a))) -> {a == False{} : Bool}:
  match a:
    case True{}:
      H.no_yes({True{} == False{} : Bool}, h)
    case False{}:
      {==}

def asked(+z: Game.Rot, +d: Game.Rot, +a: Bool, +q: {z == d : Game.Rot}, +h: M.Yes(H.imp(P.same_rot(z, d), a))) -> {a == True{} : Bool}:
  H.imp_get(P.same_rot(z, d), a, h, (%q : M.Yes(P.same_rot(z, _))
    rot_self(z)))

# The side a gate has to take, when only one of the two can.
def side_under(r: Bool, l: Bool, +dir: Game.Rot, +d: Game.Rot, +a: Bool, +b: Bool, +okf: Bool, +at: Bool, +e: {S.side(r, l, dir) == Some{d} : Maybe<&2, Game.Rot>},
  +na: M.Yes(H.imp(r, Bool.not(a))), +nb: M.Yes(H.imp(l, Bool.not(b))), +ya: M.Yes(H.imp(P.same_rot(B.right(dir), d), a)), +yb: M.Yes(H.imp(P.same_rot(B.left(dir), d), b))) ->
    {B.or_front(B.split(B.left(dir), b, B.right(dir), a, B.back(dir), at), okf, dir) == B.Go{d, None{}} : B.Pick}:
  match r l:
    case True{} l:
      +q = same_turn(B.left(dir), d, e)
      %Equal.sym(Bool, a, False{}, not_yes(a, na)) : {B.or_front(B.split(B.left(dir), b, B.right(dir), _, B.back(dir), at), okf, dir) == B.Go{d, None{}} : B.Pick}
      %Equal.sym(Bool, b, True{}, asked(B.left(dir), d, b, q, yb)) : {B.or_front(B.split(B.left(dir), _, B.right(dir), False{}, B.back(dir), at), okf, dir) == B.Go{d, None{}} : B.Pick}
      Equal.cong(Game.Rot, B.Pick, z => B.Go{z, None{}}, B.left(dir), d, q)
    case False{} True{}:
      +q = same_turn(B.right(dir), d, e)
      %Equal.sym(Bool, b, False{}, not_yes(b, nb)) : {B.or_front(B.split(B.left(dir), _, B.right(dir), a, B.back(dir), at), okf, dir) == B.Go{d, None{}} : B.Pick}
      %Equal.sym(Bool, a, True{}, asked(B.right(dir), d, a, q, ya)) : {B.or_front(B.split(B.left(dir), False{}, B.right(dir), _, B.back(dir), at), okf, dir) == B.Go{d, None{}} : B.Pick}
      Equal.cong(Game.Rot, B.Pick, z => B.Go{z, None{}}, B.right(dir), d, q)
    case False{} False{}:
      Empty.absurd({B.or_front(B.split(B.left(dir), b, B.right(dir), a, B.back(dir), at), okf, dir) == B.Go{d, None{}} : B.Pick}, no_turn(d, e))

def side_sort(r: Bool, l: Bool, +dir: Game.Rot, +d: Game.Rot, +a: Bool, +b: Bool, +at: Bool, +e: {S.side(r, l, dir) == Some{d} : Maybe<&2, Game.Rot>},
  +na: M.Yes(H.imp(r, Bool.not(a))), +nb: M.Yes(H.imp(l, Bool.not(b))), +ya: M.Yes(H.imp(P.same_rot(B.right(dir), d), a)), +yb: M.Yes(H.imp(P.same_rot(B.left(dir), d), b))) ->
    {B.split(B.right(dir), a, B.left(dir), b, dir, at) == B.Go{d, None{}} : B.Pick}:
  match r l:
    case True{} l:
      +q = same_turn(B.left(dir), d, e)
      %Equal.sym(Bool, a, False{}, not_yes(a, na)) : {B.split(B.right(dir), _, B.left(dir), b, dir, at) == B.Go{d, None{}} : B.Pick}
      %Equal.sym(Bool, b, True{}, asked(B.left(dir), d, b, q, yb)) : {B.split(B.right(dir), False{}, B.left(dir), _, dir, at) == B.Go{d, None{}} : B.Pick}
      Equal.cong(Game.Rot, B.Pick, z => B.Go{z, None{}}, B.left(dir), d, q)
    case False{} True{}:
      +q = same_turn(B.right(dir), d, e)
      %Equal.sym(Bool, b, False{}, not_yes(b, nb)) : {B.split(B.right(dir), a, B.left(dir), _, dir, at) == B.Go{d, None{}} : B.Pick}
      %Equal.sym(Bool, a, True{}, asked(B.right(dir), d, a, q, ya)) : {B.split(B.right(dir), _, B.left(dir), False{}, dir, at) == B.Go{d, None{}} : B.Pick}
      Equal.cong(Game.Rot, B.Pick, z => B.Go{z, None{}}, B.right(dir), d, q)
    case False{} False{}:
      Empty.absurd({B.split(B.right(dir), a, B.left(dir), b, dir, at) == B.Go{d, None{}} : B.Pick}, no_turn(d, e))

def is_turn(m: Maybe<&2, Game.Rot>) -> Bool:
  match m:
    case Some{x}:
      True{}
    case None{}:
      False{}

def no_turn(+d: Game.Rot, +e: {None{} == Some{d} : Maybe<&2, Game.Rot>}) -> Empty:
  M.clash(Equal.cong(Maybe<&2, Game.Rot>, Bool, m => is_turn(m), None{}, Some{d}, e))

def ahead_go(+dir: Game.Rot, +d: Game.Rot, +e: {Some{dir} == Some{d} : Maybe<&2, Game.Rot>}) -> {B.Go{dir, None{}} == B.Go{d, None{}} : B.Pick}:
  Equal.cong(Game.Rot, B.Pick, z => B.Go{z, None{}}, dir, d, same_turn(dir, d, e))

def pick_way(kind: B.Valve, set: Maybe<&2, M.Item>, +parts: +List<B.Part>, +near: B.Four, +dir: Game.Rot, +d: Game.Rot, +it: M.Item, +okf: Bool, +oka: Bool, +okb: Bool, +flips: B.Sides,
  +e: {S.way(kind, set, parts, near, dir) == Some{d} : Maybe<&2, Game.Rot>},
  +na: M.Yes(H.imp(S.shut_at(parts, near, B.right(dir)), Bool.not(oka))), +nb: M.Yes(H.imp(S.shut_at(parts, near, B.left(dir)), Bool.not(okb))),
  +yf: M.Yes(H.imp(P.same_rot(dir, d), okf)), +ya: M.Yes(H.imp(P.same_rot(B.right(dir), d), oka)), +yb: M.Yes(H.imp(P.same_rot(B.left(dir), d), okb))) ->
    {B.plan(kind, B.straight(kind, set, it), dir, okf, oka, okb, flips) == B.Go{d, None{}} : B.Pick}:
  match kind set:
    case B.Over{} +i:
      %Equal.sym(Bool, okf, True{}, asked(dir, d, okf, same_turn(dir, d, e), yf)) : {B.plan(B.Over{}, False{}, dir, _, oka, okb, flips) == B.Go{d, None{}} : B.Pick}
      ahead_go(dir, d, e)
    case B.Invert{} None{}:
      %Equal.sym(Bool, okf, True{}, asked(dir, d, okf, same_turn(dir, d, e), yf)) : {B.plan(B.Invert{}, True{}, dir, _, oka, okb, flips) == B.Go{d, None{}} : B.Pick}
      ahead_go(dir, d, e)
    case B.Under{} +i:
      side_under(S.shut_at(parts, near, B.right(dir)), S.shut_at(parts, near, B.left(dir)), dir, d, oka, okb, okf, B.bit(flips, B.back(dir)), e, na, nb, ya, yb)
    case B.Sort{} None{}:
      side_sort(S.shut_at(parts, near, B.right(dir)), S.shut_at(parts, near, B.left(dir)), dir, d, oka, okb, B.bit(flips, dir), e, na, nb, ya, yb)
    case B.Invert{} Some{+i}:
      Empty.absurd({B.plan(B.Invert{}, B.straight(B.Invert{}, Some{i}, it), dir, okf, oka, okb, flips) == B.Go{d, None{}} : B.Pick}, no_turn(d, e))
    case B.Sort{} Some{+i}:
      Empty.absurd({B.plan(B.Sort{}, B.straight(B.Sort{}, Some{i}, it), dir, okf, oka, okb, flips) == B.Go{d, None{}} : B.Pick}, no_turn(d, e))

def Landed(+fuel: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +to: Maybe<&2, Nat>, +p: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +end: Nat, +w: B.Work) -> Data:
  M.Both(M.Yes(B.accepts(fuel, parts, B.cells_of(w), to, p, cell, dir, f, it)),
    M.Yes(lit(parts, last, List.get(&2, B.Part, parts, end), end, B.hand(fuel, parts, t, to, p, cell, dir, f, it, w))))

def ship_out(it: M.Item, w: B.Work, +r: M.Yes(H.raw(it))) -> M.Yes(W.broken(B.ship(it, w))):
  match it w:
    case M.Sand{} B.Work{cells, done, todo, sold, wrong, lost}:
      Q.or_true(lost)
    case M.Coal{} B.Work{cells, done, todo, sold, wrong, lost}:
      Q.or_true(lost)
    case M.Silicon{} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      H.no_yes(M.Yes(W.broken(B.ship(M.Silicon{}, B.Work{cells, done, todo, sold, wrong, lost}))), r)

def not_sink(b: Bool, +c: Bool, +n: M.Yes(Bool.not(b)), +h: M.Yes(b || c)) -> M.Yes(c):
  match b:
    case True{}:
      H.no_yes(M.Yes(c), n)
    case False{}:
      h

# The block that keeps the item, seen from outside.
def stop_at(p: Maybe<&2, B.Part>, +n: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +end: Nat, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +w: B.Work, +pe: Maybe<&2, B.Part>,
  +o: M.Yes(holder(p)), x: M.Both(M.Yes(B.taken(B.take(p, cell, dir, f, it, False{}))), M.Yes(lit(parts, last, pe, end, B.stored(B.take(p, cell, dir, f, it, B.tock_of(t)), B.asleep(cell), Some{end}, w))))) ->
    M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, p, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, p, cell, dir, f, it, w)))):
  match p:
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
      x
    case Some{B.Oven{+q0, +q1, +q2, +q3}}:
      x
    case Some{B.Hub{+q0}}:
      x
    case Some{B.Cross{+q0}}:
      x
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
      x
    case Some{B.Gate{+q0, +q1, +q2}}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, Some{B.Gate{q0, q1, q2}}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, Some{B.Gate{q0, q1, q2}}, cell, dir, f, it, w)))), o)
    case Some{B.Lifter{+q0, +q1, +q2}}:
      x
    case Some{B.Stack{+q0, +q1, +q2}}:
      x
    case Some{B.Sink{}}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, Some{B.Sink{}}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, Some{B.Sink{}}, cell, dir, f, it, w)))), o)
    case Some{B.Fixed{}}:
      x
    case None{}:
      x

def land_keep(+p: Maybe<&2, B.Part>, +n: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +end: Nat, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +w: B.Work,
  +o: M.Yes(holder(p)), +rs: M.Yes(S.rests(p, dir, f)), +r: M.Yes(H.raw(it)), +np: M.Yes(V.clear(parts, ready(parts, last, p, end))), +cf: M.Yes(V.fair(ready(parts, last, p, end), f)),
  +fr: M.Yes(free(parts, last, p, end, w)), +ec: {List.get(&2, B.Cell, B.cells_of(w), end) == cell : Maybe<&2, B.Cell>}) ->
    M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, p, cell, dir, f, it)), M.Yes(lit(parts, last, p, end, B.hand(1n+n, parts, t, Some{end}, p, cell, dir, f, it, w)))):
  +a = V.placed(V.Somewhere{}, ready(parts, last, p, end), end, w)
  +b = vacant(List.get(&2, B.Cell, B.cells_of(w), end))
  +ab = not_sink(S.is_sink(p), a && b, M.right(Bool.not(is_gate(p)), Bool.not(S.is_sink(p)), o), fr)
  stop_at(p, n, parts, last, t, end, cell, dir, f, it, w, p, o,
    rest_end(parts, last, p, end, cell, dir, f, it, B.tock_of(t), w, o, rs, r, np, cf, ec, M.left(a, b, ab), (%ec : M.Yes(vacant(_))
      M.right(a, b, ab))))

def land_sink(p: Maybe<&2, B.Part>, +n: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +end: Nat, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +w: B.Work, +pe: Maybe<&2, B.Part>,
  +o: M.Yes(S.is_sink(p)), +r: M.Yes(H.raw(it))) ->
    M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, p, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, p, cell, dir, f, it, w)))):
  match p:
    case Some{B.Sink{}}:
      ({==}, W.or_left(W.broken(B.ship(it, w)), V.placed(V.Somewhere{}, full(parts, pe, end, count(parts, last, pe)), end, B.ship(it, w)), ship_out(it, w, r)))
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, Some{B.Track{q0, q1, q2, q3, q4}}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, Some{B.Track{q0, q1, q2, q3, q4}}, cell, dir, f, it, w)))), o)
    case Some{B.Oven{+q0, +q1, +q2, +q3}}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, Some{B.Oven{q0, q1, q2, q3}}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, Some{B.Oven{q0, q1, q2, q3}}, cell, dir, f, it, w)))), o)
    case Some{B.Hub{+q0}}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, Some{B.Hub{q0}}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, Some{B.Hub{q0}}, cell, dir, f, it, w)))), o)
    case Some{B.Cross{+q0}}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, Some{B.Cross{q0}}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, Some{B.Cross{q0}}, cell, dir, f, it, w)))), o)
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, Some{B.Span{q0, q1, q2, q3, q4}}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, Some{B.Span{q0, q1, q2, q3, q4}}, cell, dir, f, it, w)))), o)
    case Some{B.Gate{+q0, +q1, +q2}}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, Some{B.Gate{q0, q1, q2}}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, Some{B.Gate{q0, q1, q2}}, cell, dir, f, it, w)))), o)
    case Some{B.Lifter{+q0, +q1, +q2}}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, Some{B.Lifter{q0, q1, q2}}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, Some{B.Lifter{q0, q1, q2}}, cell, dir, f, it, w)))), o)
    case Some{B.Stack{+q0, +q1, +q2}}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, Some{B.Stack{q0, q1, q2}}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, Some{B.Stack{q0, q1, q2}}, cell, dir, f, it, w)))), o)
    case Some{B.Fixed{}}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, Some{B.Fixed{}}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, Some{B.Fixed{}}, cell, dir, f, it, w)))), o)
    case None{}:
      H.no_yes(M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, None{}, cell, dir, f, it)), M.Yes(lit(parts, last, pe, end, B.hand(1n+n, parts, t, Some{end}, None{}, cell, dir, f, it, w)))), o)

def land_stop(sink: Bool, +p: Maybe<&2, B.Part>, +n: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +end: Nat, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +w: B.Work,
  +es: {S.is_sink(p) == sink : Bool}, +g: M.Yes(Bool.not(is_gate(p))), +rs: M.Yes(S.rests(p, dir, f)), +r: M.Yes(H.raw(it)), +np: M.Yes(V.clear(parts, ready(parts, last, p, end))), +cf: M.Yes(V.fair(ready(parts, last, p, end), f)),
  +fr: M.Yes(free(parts, last, p, end, w)), +ec: {List.get(&2, B.Cell, B.cells_of(w), end) == cell : Maybe<&2, B.Cell>}) ->
    M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{end}, p, cell, dir, f, it)), M.Yes(lit(parts, last, p, end, B.hand(1n+n, parts, t, Some{end}, p, cell, dir, f, it, w)))):
  match sink:
    case True{}:
      land_sink(p, n, parts, last, t, end, cell, dir, f, it, w, p, es, r)
    case False{}:
      land_keep(p, n, parts, last, t, end, cell, dir, f, it, w, M.joined(Bool.not(is_gate(p)), Bool.not(S.is_sink(p)), g, (%Equal.sym(Bool, S.is_sink(p), False{}, es) : M.Yes(Bool.not(_))
        {==})), rs, r, np, cf, fr, ec)

def land_there(+k: Nat, +p: Maybe<&2, B.Part>, +n: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +end: Nat, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +w: B.Work,
  +l: M.Yes(Nat.is_eq(k, end) && S.rests(p, dir, f)), +g: M.Yes(Bool.not(is_gate(p))), +r: M.Yes(H.raw(it)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, end), end))),
  +cf: M.Yes(V.fair(ready(parts, last, List.get(&2, B.Part, parts, end), end), f)), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, end), end, w)),
  +ep: {List.get(&2, B.Part, parts, k) == p : Maybe<&2, B.Part>}, +ec: {List.get(&2, B.Cell, B.cells_of(w), k) == cell : Maybe<&2, B.Cell>}) -> Landed(1n+n, parts, last, t, Some{k}, p, cell, dir, f, it, end, w):
  +q = M.nat_sound(k, end, M.left(Nat.is_eq(k, end), S.rests(p, dir, f), l))
  %q : Landed(1n+n, parts, last, t, Some{k}, p, cell, dir, f, it, _, w)
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, k), p, ep) : M.Both(M.Yes(B.accepts(1n+n, parts, B.cells_of(w), Some{k}, p, cell, dir, f, it)), M.Yes(lit(parts, last, _, k, B.hand(1n+n, parts, t, Some{k}, p, cell, dir, f, it, w))))
  +qs = Equal.sym(Nat, k, end, q)
  land_stop(S.is_sink(p), p, n, parts, last, t, k, cell, dir, f, it, w, {==}, g, M.right(Nat.is_eq(k, end), S.rests(p, dir, f), l), r,
    (%ep : M.Yes(V.clear(parts, ready(parts, last, _, k)))
      %qs : M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, _), _)))
      np),
    (%ep : M.Yes(V.fair(ready(parts, last, _, k), f))
      %qs : M.Yes(V.fair(ready(parts, last, List.get(&2, B.Part, parts, _), _), f))
      cf),
    (%ep : M.Yes(free(parts, last, _, k, w))
      %qs : M.Yes(free(parts, last, List.get(&2, B.Part, parts, _), _, w))
      fr), ec)

# What a gate or sorter asks of the block on one of its sides.
def asks(+n: Nat, +parts: +List<B.Part>, +w: B.Work, +near: B.Four, +x: Game.Rot, +g: B.From, +it: M.Item) -> Bool:
  B.accepts(n, parts, B.cells_of(w), B.pick4(near, x), B.part_at(parts, B.pick4(near, x)), B.cell_at(B.cells_of(w), B.pick4(near, x)), x, g, it)

def land_turn(m: Maybe<&2, Game.Rot>, +n: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +k: Nat, +kind: B.Valve, +set: Maybe<&2, M.Item>, +near: B.Four, +e: Bool, +no: Bool, +we: Bool, +s: Bool,
  +dir: Game.Rot, +f: B.From, +it: M.Item, +end: Nat, +w: B.Work, +em: {S.way(kind, set, parts, near, dir) == m : Maybe<&2, Game.Rot>}, +th: M.Yes(Bool.not(B.third_of(f))),
  +l: M.Yes(S.turns(m, +d => S.lands(n, parts, B.pick4(near, d), B.part_at(parts, B.pick4(near, d)), d, B.onward(Some{k}, kind, f), end))),
  go: @+d:Game.Rot -> M.Yes(S.lands(n, parts, B.pick4(near, d), B.part_at(parts, B.pick4(near, d)), d, B.onward(Some{k}, kind, f), end)) ->
    Landed(n, parts, last, t, B.pick4(near, d), B.part_at(parts, B.pick4(near, d)), B.cell_at(B.cells_of(w), B.pick4(near, d)), d, B.onward(Some{k}, kind, f), it, end, w)) ->
    Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, Some{B.Flips{e, no, we, s}}, dir, f, it, end, w):
  match m:
    case None{}:
      Empty.absurd(Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, Some{B.Flips{e, no, we, s}}, dir, f, it, end, w), M.clash(l))
    case Some{+d}:
      +g = B.onward(Some{k}, kind, f)
      turned(n, parts, last, t, k, kind, set, near, e, no, we, s, dir, d, f, it, end, w, em, th, go(d, l))

def shut_asks(+n: Nat, +parts: +List<B.Part>, +w: B.Work, +near: B.Four, +x: Game.Rot, +k: Nat, +kind: B.Valve, +f: B.From, +it: M.Item, +h: M.Yes(S.shut_at(parts, near, x))) -> {asks(n, parts, w, near, x, B.onward(Some{k}, kind, f), it) == False{} : Bool}:
  shut_no(B.part_at(parts, B.pick4(near, x)), B.cell_at(B.cells_of(w), B.pick4(near, x)), n, parts, B.cells_of(w), B.pick4(near, x), x, Some{k}, kind, f, it, h)

def shut_imp(b: Bool, +n: Nat, +parts: +List<B.Part>, +w: B.Work, +near: B.Four, +x: Game.Rot, +k: Nat, +kind: B.Valve, +f: B.From, +it: M.Item, +e: {S.shut_at(parts, near, x) == b : Bool}) ->
    M.Yes(H.imp(b, Bool.not(asks(n, parts, w, near, x, B.onward(Some{k}, kind, f), it)))):
  match b:
    case True{}:
      %Equal.sym(Bool, asks(n, parts, w, near, x, B.onward(Some{k}, kind, f), it), False{}, shut_asks(n, parts, w, near, x, k, kind, f, it, e)) : M.Yes(Bool.not(_))
      {==}
    case False{}:
      {==}

def turn_imp(b: Bool, +z: Game.Rot, +d: Game.Rot, +n: Nat, +parts: +List<B.Part>, +w: B.Work, +near: B.Four, +g: B.From, +it: M.Item, +ok: M.Yes(asks(n, parts, w, near, d, g, it)), +e: {P.same_rot(z, d) == b : Bool}) ->
    M.Yes(H.imp(b, asks(n, parts, w, near, z, g, it))):
  match b:
    case True{}:
      %rot_eq(z, d, e) : M.Yes(asks(n, parts, w, near, _, g, it))
      ok
    case False{}:
      {==}

def turned(+n: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +k: Nat, +kind: B.Valve, +set: Maybe<&2, M.Item>, +near: B.Four, +e: Bool, +no: Bool, +we: Bool, +s: Bool,
  +dir: Game.Rot, +d: Game.Rot, +f: B.From, +it: M.Item, +end: Nat, +w: B.Work, +em: {S.way(kind, set, parts, near, dir) == Some{d} : Maybe<&2, Game.Rot>}, +th: M.Yes(Bool.not(B.third_of(f))),
  x: Landed(n, parts, last, t, B.pick4(near, d), B.part_at(parts, B.pick4(near, d)), B.cell_at(B.cells_of(w), B.pick4(near, d)), d, B.onward(Some{k}, kind, f), it, end, w)) ->
    Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, Some{B.Flips{e, no, we, s}}, dir, f, it, end, w):
  (+ok, +li) = x
  +g = B.onward(Some{k}, kind, f)
  +si = {B.Sides{e, no, we, s} : B.Sides}
  +pk = pick_way(kind, set, parts, near, dir, d, it, asks(n, parts, w, near, dir, g, it), asks(n, parts, w, near, B.right(dir), g, it), asks(n, parts, w, near, B.left(dir), g, it), si, em,
    shut_imp(S.shut_at(parts, near, B.right(dir)), n, parts, w, near, B.right(dir), k, kind, f, it, {==}), shut_imp(S.shut_at(parts, near, B.left(dir)), n, parts, w, near, B.left(dir), k, kind, f, it, {==}),
    turn_imp(P.same_rot(dir, d), dir, d, n, parts, w, near, g, it, ok, {==}), turn_imp(P.same_rot(B.right(dir), d), B.right(dir), d, n, parts, w, near, g, it, ok, {==}), turn_imp(P.same_rot(B.left(dir), d), B.left(dir), d, n, parts, w, near, g, it, ok, {==}))
  +pick = B.plan(kind, B.straight(kind, set, it), dir, asks(n, parts, w, near, dir, g, it), asks(n, parts, w, near, B.right(dir), g, it), asks(n, parts, w, near, B.left(dir), g, it), si)
  %Equal.sym(B.Pick, pick, B.Go{d, None{}}, pk) :
    M.Both(M.Yes(Bool.not(B.third_of(f)) && B.going(_)), M.Yes(lit(parts, last, List.get(&2, B.Part, parts, end), end, B.hand(n, parts, t, B.target(near, _), B.part_at(parts, B.target(near, _)),
      B.cell_at(B.cells_of(B.flip(Some{k}, _, si, w)), B.target(near, _)), B.heading(_, dir), g, it, B.flip(Some{k}, _, si, w)))))
  (M.joined(Bool.not(B.third_of(f)), True{}, th, {==}), li)

# Handing over to a trail's next block works.
def land(fuel: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, to: Maybe<&2, Nat>, p: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +end: Nat, +w: B.Work,
  +l: M.Yes(S.lands(fuel, parts, to, p, dir, f, end)), +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +r: M.Yes(H.raw(it)),
  +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, end), end))), +cf: M.Yes(V.fair(ready(parts, last, List.get(&2, B.Part, parts, end), end), f)),
  +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, end), end, w)), +ep: {B.part_at(parts, to) == p : Maybe<&2, B.Part>}, +ec: {B.cell_at(B.cells_of(w), to) == cell : Maybe<&2, B.Cell>}) -> Landed(fuel, parts, last, t, to, p, cell, dir, f, it, end, w):
  match fuel to p cell:
    case 0n +to +p +cell:
      Empty.absurd(Landed(0n, parts, last, t, to, p, cell, dir, f, it, end, w), M.clash(l))
    case 1n++n None{} +p +cell:
      Empty.absurd(Landed(1n+n, parts, last, t, None{}, p, cell, dir, f, it, end, w), M.clash(l))
    case 1n++n Some{+k} Some{B.Gate{+kind, +set, +near}} Some{B.Flips{+e, +no, +we, +s}}:
      +th = Bool.not(B.third_of(f))
      +tu = S.turns(S.way(kind, set, parts, near, dir), +d => S.lands(n, parts, B.pick4(near, d), B.part_at(parts, B.pick4(near, d)), d, B.onward(Some{k}, kind, f), end))
      land_turn(S.way(kind, set, parts, near, dir), n, parts, last, t, k, kind, set, near, e, no, we, s, dir, f, it, end, w, {==}, M.left(th, tu, l), M.right(th, tu, l),
        +d => +h => land(n, parts, last, t, B.pick4(near, d), B.part_at(parts, B.pick4(near, d)), B.cell_at(B.cells_of(w), B.pick4(near, d)), d, B.onward(Some{k}, kind, f), it, end, w, h, ga, r, np,
          V.fair_on(kind, Some{k}, parts, f, ready(parts, last, List.get(&2, B.Part, parts, end), end), set, near, Equal.sym(Maybe<&2, B.Part>, B.part_at(parts, Some{k}), Some{B.Gate{kind, set, near}}, ep), np), fr, {==}, {==}))
    case 1n++n Some{+k} Some{B.Gate{+kind, +set, +near}} Some{B.Belt{+z0, +z1, +z2}}:
      Empty.absurd(Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, Some{B.Belt{z0, z1, z2}}, dir, f, it, end, w), no_flips(Some{B.Belt{z0, z1, z2}}, k, kind, set, near, parts, w, ga, ep, ec, {==}))
    case 1n++n Some{+k} Some{B.Gate{+kind, +set, +near}} Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
      Empty.absurd(Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, Some{B.Smelt{z0, z1, z2, z3, z4}}, dir, f, it, end, w), no_flips(Some{B.Smelt{z0, z1, z2, z3, z4}}, k, kind, set, near, parts, w, ga, ep, ec, {==}))
    case 1n++n Some{+k} Some{B.Gate{+kind, +set, +near}} Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
      Empty.absurd(Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, dir, f, it, end, w), no_flips(Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, k, kind, set, near, parts, w, ga, ep, ec, {==}))
    case 1n++n Some{+k} Some{B.Gate{+kind, +set, +near}} Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
      Empty.absurd(Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, Some{B.Lanes{z0, z1, z2, z3, z4}}, dir, f, it, end, w), no_flips(Some{B.Lanes{z0, z1, z2, z3, z4}}, k, kind, set, near, parts, w, ga, ep, ec, {==}))
    case 1n++n Some{+k} Some{B.Gate{+kind, +set, +near}} Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
      Empty.absurd(Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}, dir, f, it, end, w), no_flips(Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}, k, kind, set, near, parts, w, ga, ep, ec, {==}))
    case 1n++n Some{+k} Some{B.Gate{+kind, +set, +near}} Some{B.Lift{+z0, +z1, +z2}}:
      Empty.absurd(Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, Some{B.Lift{z0, z1, z2}}, dir, f, it, end, w), no_flips(Some{B.Lift{z0, z1, z2}}, k, kind, set, near, parts, w, ga, ep, ec, {==}))
    case 1n++n Some{+k} Some{B.Gate{+kind, +set, +near}} Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
      Empty.absurd(Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, Some{B.Tray{z0, z1, z2, z3, z4, z5}}, dir, f, it, end, w), no_flips(Some{B.Tray{z0, z1, z2, z3, z4, z5}}, k, kind, set, near, parts, w, ga, ep, ec, {==}))
    case 1n++n Some{+k} Some{B.Gate{+kind, +set, +near}} Some{B.Still{}}:
      Empty.absurd(Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, Some{B.Still{}}, dir, f, it, end, w), no_flips(Some{B.Still{}}, k, kind, set, near, parts, w, ga, ep, ec, {==}))
    case 1n++n Some{+k} Some{B.Gate{+kind, +set, +near}} None{}:
      Empty.absurd(Landed(1n+n, parts, last, t, Some{k}, Some{B.Gate{kind, set, near}}, None{}, dir, f, it, end, w), no_flips(None{}, k, kind, set, near, parts, w, ga, ep, ec, {==}))
    case 1n++n Some{+k} Some{B.Track{+q0, +q1, +q2, +q3, +q4}} +cell:
      land_there(k, Some{B.Track{q0, q1, q2, q3, q4}}, n, parts, last, t, end, cell, dir, f, it, w, l, {==}, r, np, cf, fr, ep, ec)
    case 1n++n Some{+k} Some{B.Oven{+q0, +q1, +q2, +q3}} +cell:
      land_there(k, Some{B.Oven{q0, q1, q2, q3}}, n, parts, last, t, end, cell, dir, f, it, w, l, {==}, r, np, cf, fr, ep, ec)
    case 1n++n Some{+k} Some{B.Hub{+q0}} +cell:
      land_there(k, Some{B.Hub{q0}}, n, parts, last, t, end, cell, dir, f, it, w, l, {==}, r, np, cf, fr, ep, ec)
    case 1n++n Some{+k} Some{B.Cross{+q0}} +cell:
      land_there(k, Some{B.Cross{q0}}, n, parts, last, t, end, cell, dir, f, it, w, l, {==}, r, np, cf, fr, ep, ec)
    case 1n++n Some{+k} Some{B.Span{+q0, +q1, +q2, +q3, +q4}} +cell:
      land_there(k, Some{B.Span{q0, q1, q2, q3, q4}}, n, parts, last, t, end, cell, dir, f, it, w, l, {==}, r, np, cf, fr, ep, ec)
    case 1n++n Some{+k} Some{B.Lifter{+q0, +q1, +q2}} +cell:
      land_there(k, Some{B.Lifter{q0, q1, q2}}, n, parts, last, t, end, cell, dir, f, it, w, l, {==}, r, np, cf, fr, ep, ec)
    case 1n++n Some{+k} Some{B.Stack{+q0, +q1, +q2}} +cell:
      land_there(k, Some{B.Stack{q0, q1, q2}}, n, parts, last, t, end, cell, dir, f, it, w, l, {==}, r, np, cf, fr, ep, ec)
    case 1n++n Some{+k} Some{B.Sink{}} +cell:
      land_there(k, Some{B.Sink{}}, n, parts, last, t, end, cell, dir, f, it, w, l, {==}, r, np, cf, fr, ep, ec)
    case 1n++n Some{+k} Some{B.Fixed{}} +cell:
      land_there(k, Some{B.Fixed{}}, n, parts, last, t, end, cell, dir, f, it, w, l, {==}, r, np, cf, fr, ep, ec)
    case 1n++n Some{+k} None{} +cell:
      land_there(k, None{}, n, parts, last, t, end, cell, dir, f, it, w, l, {==}, r, np, cf, fr, ep, ec)

# A gate's cell is no other kind of cell.
def no_flips(+c: Maybe<&2, B.Cell>, +k: Nat, +kind: B.Valve, +set: Maybe<&2, M.Item>, +near: B.Four, +parts: +List<B.Part>, +w: B.Work, +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)),
  +ep: {List.get(&2, B.Part, parts, k) == Some{B.Gate{kind, set, near}} : Maybe<&2, B.Part>}, +ec: {List.get(&2, B.Cell, B.cells_of(w), k) == c : Maybe<&2, B.Cell>}, +no: {V.view(V.Turns{}, c) == False{} : Bool}) -> Empty:
  M.clash((%no : M.Yes(_)
    %ec : M.Yes(V.view(V.Turns{}, _))
    gate_cell(k, kind, set, near, parts, w, ga, ep)))
