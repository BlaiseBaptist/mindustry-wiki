exec(open('gen3.py').read().split("\nS='''")[0])
S='''
# ---- While nothing goes wrong ----

def no_true(b: Bool, +c: Bool, +e: {c == False{} : Bool}, f: M.Yes(b) -> M.Yes(c)) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(Equal.trans(Bool, False{}, c, True{}, Equal.sym(Bool, c, False{}, e), f({==}))))
    case False{}:
      {==}

def both_ways(+b: Bool, +e: {b == False{} : Bool}, +h: M.Yes(b)) -> Empty:
  M.clash(Equal.trans(Bool, False{}, b, True{}, Equal.sym(Bool, b, False{}, e), h))

# The unmarked belt o at its own turn stays empty.
def quiet_turn(cell: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +ms: +List<H.Mark>, +o: Nat, +v: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +mo: H.Mark, +t: B.Tick, +w: B.Work,
  +eo: {List.get(&2, B.Part, parts, o) == Some{TRK} : Maybe<&2, B.Part>}, +ko: {List.get(&2, H.Mark, ms, o) == Some{mo} : Maybe<&2, H.Mark>}, +qo: M.Yes(quiet(H.main_of(mo))),
  +hw: M.Yes(H.sane(parts, ms, w)), +ec: {List.get(&2, B.Cell, B.cells_of(w), o) == cell : Maybe<&2, B.Cell>}, +h: M.Yes(W.eye(W.Room{}, cell))) ->
    M.Yes(W.placed(False{}, W.Room{}, o, B.visit(cell, Some{TRK}, parts, t, o, w))):
  match cell:
    case Some{B.Belt{+load, +low, +nap}}:
      +l = {quiet_load(load, H.main_of(mo), M.right(Bool.not(H.is_oven(TRK)), H.load_ok(H.main_of(mo), load), holds_at(parts, ms, w, o, TRK, mo, B.Belt{load, low, nap}, eo, ko, ec, hw)), qo) : {load == M.Empty{} : M.Load}}
      %Equal.sym(M.Load, load, M.Empty{}, l) : M.Yes(W.placed(False{}, W.Room{}, o, B.visit(Some{B.Belt{_, low, nap}}, Some{TRK}, parts, t, o, w)))
      own_seen(B.Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(nap, 60n), nap)}, o, w, W.Room{}, B.Belt{load, low, nap}, ec, {==})
OTHERS1

# ---- The bridge end's own turn ----

# The belt o is empty with room, whatever cell it has.
def with_belt(cell: Maybe<&2, B.Cell>, -G: Data, +parts: +List<B.Part>, +ms: +List<H.Mark>, +o: Nat, +v: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +mo: H.Mark, +w: B.Work,
  +eo: {List.get(&2, B.Part, parts, o) == Some{TRK} : Maybe<&2, B.Part>}, +ko: {List.get(&2, H.Mark, ms, o) == Some{mo} : Maybe<&2, H.Mark>}, +qo: M.Yes(quiet(H.main_of(mo))),
  +hw: M.Yes(H.sane(parts, ms, w)), +ec: {List.get(&2, B.Cell, B.cells_of(w), o) == cell : Maybe<&2, B.Cell>}, +h: M.Yes(W.eye(W.Room{}, cell)),
  g: @low:U32 -> @nap:Nat -> {List.get(&2, B.Cell, B.cells_of(w), o) == Some{B.Belt{M.Empty{}, low, nap}} : Maybe<&2, B.Cell>} -> M.Yes(M.open(low, False{}) && M.open(low, True{})) -> G) -> G:
  match cell:
    case Some{B.Belt{+load, +low, +nap}}:
      +l = {quiet_load(load, H.main_of(mo), M.right(Bool.not(H.is_oven(TRK)), H.load_ok(H.main_of(mo), load), holds_at(parts, ms, w, o, TRK, mo, B.Belt{load, low, nap}, eo, ko, ec, hw)), qo) : {load == M.Empty{} : M.Load}}
      g(low, nap, (%l : {List.get(&2, B.Cell, B.cells_of(w), o) == Some{B.Belt{_, low, nap}} : Maybe<&2, B.Cell>}
        ec), (%l : M.Yes(W.roomy(_, low))
        h))
OTHERS2

def wants_sand(+parts: +List<B.Part>, +cells: +List<B.Cell>, +o: Nat, +e: Nat, +dir: Game.Rot, +open: B.Sides, +cl: Bool, +si: Bool, +op: M.Yes(B.bit(open, dir)),
  +a: M.Yes(B.accepts(3n, parts, cells, Some{o}, List.get(&2, B.Part, parts, o), List.get(&2, B.Cell, cells, o), dir, B.plain(e), M.Sand{}))) ->
    {B.wants(parts, cells, B.plain(e), B.Offer{True{}, cl, si, open, None{}}, B.Way{o, dir}) == Some{M.Sand{}} : Maybe<&2, M.Item>}:
  +ok = B.bit(open, dir) && True{}
  +c = {ok && (cl && B.accepts(3n, parts, cells, Some{o}, List.get(&2, B.Part, parts, o), List.get(&2, B.Cell, cells, o), dir, B.plain(e), M.Coal{})) : Bool}
  +i = {ok && (si && B.accepts(3n, parts, cells, Some{o}, List.get(&2, B.Part, parts, o), List.get(&2, B.Cell, cells, o), dir, B.plain(e), M.Silicon{})) : Bool}
  +acc = B.accepts(3n, parts, cells, Some{o}, List.get(&2, B.Part, parts, o), List.get(&2, B.Cell, cells, o), dir, B.plain(e), M.Sand{})
  %Equal.sym(Bool, B.bit(open, dir), True{}, op) : {B.first3((_ && True{}) && acc, c, i) == Some{M.Sand{}} : Maybe<&2, M.Item>}
  %Equal.sym(Bool, acc, True{}, a) : {B.first3(_, c, i) == Some{M.Sand{}} : Maybe<&2, M.Item>}
  {==}

def wants_coal(+parts: +List<B.Part>, +cells: +List<B.Cell>, +o: Nat, +e: Nat, +dir: Game.Rot, +open: B.Sides, +si: Bool, +op: M.Yes(B.bit(open, dir)),
  +a: M.Yes(B.accepts(3n, parts, cells, Some{o}, List.get(&2, B.Part, parts, o), List.get(&2, B.Cell, cells, o), dir, B.plain(e), M.Coal{}))) ->
    {B.wants(parts, cells, B.plain(e), B.Offer{False{}, True{}, si, open, None{}}, B.Way{o, dir}) == Some{M.Coal{}} : Maybe<&2, M.Item>}:
  +ok = B.bit(open, dir) && True{}
  +i = {ok && (si && B.accepts(3n, parts, cells, Some{o}, List.get(&2, B.Part, parts, o), List.get(&2, B.Cell, cells, o), dir, B.plain(e), M.Silicon{})) : Bool}
  +acc = B.accepts(3n, parts, cells, Some{o}, List.get(&2, B.Part, parts, o), List.get(&2, B.Cell, cells, o), dir, B.plain(e), M.Coal{})
  %and_no(ok) : {B.first3(_, ok && acc, i) == Some{M.Coal{}} : Maybe<&2, M.Item>}
  %Equal.sym(Bool, B.bit(open, dir), True{}, op) : {B.first3(False{}, (_ && True{}) && acc, i) == Some{M.Coal{}} : Maybe<&2, M.Item>}
  %Equal.sym(Bool, acc, True{}, a) : {B.first3(False{}, _, i) == Some{M.Coal{}} : Maybe<&2, M.Item>}
  {==}

def end_goes(DD, +t: B.Tick, +w: B.Work, turn: Nat, sand: Nat, coal: Nat, silicon: Nat, +tk: M.Item, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +low: U32, +nap: Nat,
  +hw: M.Yes(H.sane(parts, ms, w)), +ec: {List.get(&2, B.Cell, B.cells_of(w), e) == Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}} : Maybe<&2, B.Cell>}, +ht: M.Yes(Nat.is_eq(turn, 0n)),
  +eb: {List.get(&2, B.Cell, B.cells_of(w), o) == Some{B.Belt{M.Empty{}, low, nap}} : Maybe<&2, B.Cell>}, +room: M.Yes(M.open(low, False{}) && M.open(low, True{})), +po: M.Yes(W.placed(False{}, W.Room{}, o, w)),
  +nb: {bad(k, speed, o, B.visit(Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}, Some{PART}, parts, t, e, w)) == False{} : Bool}) ->
    M.Both(H.Turn(parts, ms, w, H.due_of(Some{PART}, Some{me}), B.visit(Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}, Some{PART}, parts, t, e, w)),
      M.Yes(W.placed(False{}, W.Turn{}, e, B.visit(Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}, Some{PART}, parts, t, e, w)))):
  match turn sand coal silicon:
    case 1n++z +sand +coal +silicon:
      Empty.absurd(M.Both(H.Turn(parts, ms, w, H.due_of(Some{PART}, Some{me}), B.visit(Some{B.Stock{sand, coal, silicon, tk, 1n+z, buffer, count, had}}, Some{PART}, parts, t, e, w)),
        M.Yes(W.placed(False{}, W.Turn{}, e, B.visit(Some{B.Stock{sand, coal, silicon, tk, 1n+z, buffer, count, had}}, Some{PART}, parts, t, e, w)))), M.clash(ht))
    case 0n 1n++z +coal +silicon:
      +u = B.visit(Some{B.Stock{1n+z, coal, silicon, tk, 0n, buffer, count, had}}, Some{PART}, parts, t, e, w)
      Empty.absurd(M.Both(H.Turn(parts, ms, w, H.due_of(Some{PART}, Some{me}), u), M.Yes(W.placed(False{}, W.Turn{}, e, u))),
        both_ways(bad(k, speed, o, u), nb, W.or_right(W.broken(u), W.placed(False{}, W.Lead{k, speed}, o, u),
          first_goes(parts, t, o, v, k, speed, armored, rot, dir, e, M.Sand{}, w, low, nap, eo, eb, en, room, {==}, placed_line(w, W.Room{}, o, po), ne, more, B.Offer{True{}, B.has(coal), B.has(silicon), open, None{}},
            wants_sand(parts, B.cells_of(w), o, e, dir, open, B.has(coal), B.has(silicon), op, takes_it(parts, B.cells_of(w), o, v, k, speed, armored, rot, dir, e, M.Sand{}, low, nap, eo, eb, en, room)),
            1n+z, coal, silicon, tk, buffer, count))))
    case 0n 0n 1n++z +silicon:
      +u = B.visit(Some{B.Stock{0n, 1n+z, silicon, tk, 0n, buffer, count, had}}, Some{PART}, parts, t, e, w)
      Empty.absurd(M.Both(H.Turn(parts, ms, w, H.due_of(Some{PART}, Some{me}), u), M.Yes(W.placed(False{}, W.Turn{}, e, u))),
        both_ways(bad(k, speed, o, u), nb, W.or_right(W.broken(u), W.placed(False{}, W.Lead{k, speed}, o, u),
          first_goes(parts, t, o, v, k, speed, armored, rot, dir, e, M.Coal{}, w, low, nap, eo, eb, en, room, {==}, placed_line(w, W.Room{}, o, po), ne, more, B.Offer{False{}, True{}, B.has(silicon), open, None{}},
            wants_coal(parts, B.cells_of(w), o, e, dir, open, B.has(silicon), op, takes_it(parts, B.cells_of(w), o, v, k, speed, armored, rot, dir, e, M.Coal{}, low, nap, eo, eb, en, room)),
            0n, 1n+z, silicon, tk, buffer, count))))
    case 0n 0n 0n 1n++z:
      +u = B.visit(Some{B.Stock{0n, 0n, 1n+z, tk, 0n, buffer, count, had}}, Some{PART}, parts, t, e, w)
      +hc = holds_at(parts, ms, w, e, PART, me, B.Stock{0n, 0n, 1n+z, tk, 0n, buffer, count, had}, ee, ke, ec, hw)
      Empty.absurd(M.Both(H.Turn(parts, ms, w, H.due_of(Some{PART}, Some{me}), u), M.Yes(W.placed(False{}, W.Turn{}, e, u))),
        both_ways(H.allow(H.main_of(me), M.Silicon{}), qe, M.left(H.allow(H.main_of(me), M.Silicon{}), H.queue_ok(H.main_of(me), buffer), hc)))
    case 0n 0n 0n 0n:
      +c = {B.Stock{0n, 0n, 0n, tk, 0n, buffer, count, had} : B.Cell}
      +d = {B.Stock{0n, 0n, 0n, tk, 0n, buffer, count, False{}} : B.Cell}
      +hc = {holds_at(parts, ms, w, e, PART, me, c, ee, ke, ec, hw) : M.Yes(H.hold(parts, ms, e, PART, me, c))}
      %Equal.sym(B.Moved, B.out_go(B.unload(parts, t, e, B.Way{o, dir} <> more, 0n, B.Offer{False{}, False{}, False{}, open, None{}}, w), 0n, 0n, 0n, tk, 0n, buffer, count, w), B.Moved{d, w},
        none_goes(parts, t, e, B.Way{o, dir} <> more, open, w, tk, buffer, count)) :
        M.Both(H.Turn(parts, ms, w, H.due_of(Some{PART}, Some{me}), B.settle(e, _)), M.Yes(W.placed(False{}, W.Turn{}, e, B.settle(e, _))))
      (H.settle_ok(B.Moved{d, w}, parts, ms, e, PART, me, w, H.mass(PART, me, c), ee, ke, weighs(parts, ms, w, e, PART, me, c, ee, ke, ec),
          H.kept_same(parts, ms, e, PART, me, w, Nat.add(H.mass(PART, me, c), H.pay(PART, me)), d, hw, hc, A.le_add_r(H.mass(PART, me, c), H.pay(PART, me)))),
        own_seen(d, e, w, W.Turn{}, c, ec, {==}))

def end_turn(cell: Maybe<&2, B.Cell>, DD, +t: B.Tick, +w: B.Work,
  +hw: M.Yes(H.sane(parts, ms, w)), +ec: {List.get(&2, B.Cell, B.cells_of(w), e) == cell : Maybe<&2, B.Cell>}, +h: M.Yes(W.eye(W.Turn{}, cell)), +po: M.Yes(W.placed(False{}, W.Room{}, o, w)),
  +nb: {bad(k, speed, o, B.visit(cell, Some{PART}, parts, t, e, w)) == False{} : Bool}) ->
    M.Both(H.Turn(parts, ms, w, H.due_of(Some{PART}, Some{me}), B.visit(cell, Some{PART}, parts, t, e, w)), M.Yes(W.placed(False{}, W.Turn{}, e, B.visit(cell, Some{PART}, parts, t, e, w)))):
  match cell:
    case Some{B.Stock{+sand, +coal, +silicon, +tk, +turn, +buffer, +count, +had}}:
      +c = {B.Stock{sand, coal, silicon, tk, turn, buffer, count, had} : B.Cell}
      with_belt(List.get(&2, B.Cell, B.cells_of(w), o), M.Both(H.Turn(parts, ms, w, H.due_of(Some{PART}, Some{me}), B.visit(Some{c}, Some{PART}, parts, t, e, w)), M.Yes(W.placed(False{}, W.Turn{}, e, B.visit(Some{c}, Some{PART}, parts, t, e, w)))),
        parts, ms, o, v, speed, armored, rot, mo, w, eo, ko, qo, hw, {==}, W.placed_eye(w, False{}, W.Room{}, o, po),
        +low => +nap => +eb => +room => end_goes(UU, t, w, turn, sand, coal, silicon, tk, buffer, count, had, low, nap, hw, ec, h, eb, room, po, nb))
OTHERS3

# ---- Any turn ----

# What one update does while nothing went wrong.
def Good(+parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +w: B.Work, +i: Nat, +u: B.Work) -> Data:
  M.Both(H.Turn(parts, ms, w, H.due_at(parts, ms, i), u), M.Both(M.Yes(W.placed(False{}, W.Turn{}, e, u)), M.Yes(W.placed(False{}, W.Room{}, o, u))))

def see(+parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) -> B.Work:
  B.visit(List.get(&2, B.Cell, B.cells_of(w), i), List.get(&2, B.Part, parts, i), parts, t, i, w)

def end_good(DD, +t: B.Tick, +w: B.Work, +hw: M.Yes(H.sane(parts, ms, w)), +he: M.Yes(W.eye(W.Turn{}, List.get(&2, B.Cell, B.cells_of(w), e))), +po: M.Yes(W.placed(False{}, W.Room{}, o, w)),
  +nb: {bad(k, speed, o, see(parts, t, e, w)) == False{} : Bool}) -> Good(parts, ms, e, o, w, e, see(parts, t, e, w)):
  +cell = List.get(&2, B.Cell, B.cells_of(w), e)
  +part = {Some{PART} : Maybe<&2, B.Part>}
  +sp = {Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, e), part, ee) : {part == List.get(&2, B.Part, parts, e) : Maybe<&2, B.Part>}}
  +a = {end_turn(cell, UU, t, w, hw, {==}, he, po,
      (%ee : {bad(k, speed, o, B.visit(cell, _, parts, t, e, w)) == False{} : Bool}
      nb)) : M.Both(H.Turn(parts, ms, w, H.due_of(part, Some{me}), B.visit(cell, part, parts, t, e, w)), M.Yes(W.placed(False{}, W.Turn{}, e, B.visit(cell, part, parts, t, e, w))))}
  end_parts(parts, ms, e, o, w, see(parts, t, e, w), H.due_of(List.get(&2, B.Part, parts, e), Some{me}),
    (%Equal.sym(Maybe<&2, H.Mark>, List.get(&2, H.Mark, ms, e), Some{me}, ke) : {H.due_of(List.get(&2, B.Part, parts, e), Some{me}) == H.due_of(List.get(&2, B.Part, parts, e), _) : Nat}
      {==}),
    (%sp : M.Both(H.Turn(parts, ms, w, H.due_of(_, Some{me}), B.visit(cell, _, parts, t, e, w)), M.Yes(W.placed(False{}, W.Turn{}, e, B.visit(cell, _, parts, t, e, w))))
      a),
    W.visit_seen(cell, List.get(&2, B.Part, parts, e), parts, t, e, w, W.Place{False{}}, W.Room{}, o, ne, po))

def end_parts(+parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +w: B.Work, +u: B.Work, +d: Nat, +ed: {d == H.due_at(parts, ms, e) : Nat},
  a: M.Both(H.Turn(parts, ms, w, d, u), M.Yes(W.placed(False{}, W.Turn{}, e, u))), +po: M.Yes(W.placed(False{}, W.Room{}, o, u))) -> Good(parts, ms, e, o, w, e, u):
  (t1, p1) = a
  ((%ed : H.Turn(parts, ms, w, _, u)
    t1), (p1, po))

def other_turn(DD, +t: B.Tick, +w: B.Work, +i: Nat, +hw: M.Yes(H.sane(parts, ms, w)), +ni: {Nat.is_eq(i, e) == False{} : Bool}) -> H.Turn(parts, ms, w, H.due_at(parts, ms, i), see(parts, t, i, w)):
  visit_kept(List.get(&2, B.Cell, B.cells_of(w), i), List.get(&2, B.Part, parts, i), List.get(&2, H.Mark, ms, i), w, parts, ms, t, i, hw, {==}, {==}, {==}, H.fine_in(parts, ms, w, i, hw),
    (%A.add_zero(i) : M.Yes(H.send1(List.get(&2, B.Part, parts, i), List.get(&2, H.Mark, ms, i), _, parts, ms))
    send_but(parts, ms, i, 0n, e, parts, ms, (%Equal.sym(Nat, Nat.add(i, 0n), i, A.add_zero(i)) : {Nat.is_eq(_, e) == False{} : Bool}
      ni), sb)))

def belt_good(DD, +t: B.Tick, +w: B.Work, +hw: M.Yes(H.sane(parts, ms, w)), +ho: M.Yes(W.eye(W.Room{}, List.get(&2, B.Cell, B.cells_of(w), o)))) -> M.Yes(W.placed(False{}, W.Room{}, o, see(parts, t, o, w))):
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, o), Some{TRK}, eo) : M.Yes(W.placed(False{}, W.Room{}, o, B.visit(List.get(&2, B.Cell, B.cells_of(w), o), _, parts, t, o, w)))
  quiet_turn(List.get(&2, B.Cell, B.cells_of(w), o), parts, ms, o, v, speed, armored, rot, mo, t, w, eo, ko, qo, hw, {==}, ho)

def belt_part(same: Bool, DD, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +eq: {Nat.is_eq(i, o) == same : Bool},
  +hw: M.Yes(H.sane(parts, ms, B.Work{cells, done, rest, sold, wrong, lost})), +po: M.Yes(W.placed(False{}, W.Room{}, o, B.Work{cells, done, Con{i, rest}, sold, wrong, lost}))) ->
    M.Yes(W.placed(False{}, W.Room{}, o, see(parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}))):
  match same:
    case True{}:
      +w1 = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      %Equal.sym(Nat, i, o, M.nat_sound(i, o, eq)) : M.Yes(W.placed(False{}, W.Room{}, o, see(parts, t, _, w1)))
      belt_good(UU, t, w1, hw, W.placed_eye(B.Work{cells, done, Con{i, rest}, sold, wrong, lost}, False{}, W.Room{}, o, po))
    case False{}:
      W.visit_seen(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost}, W.Place{False{}}, W.Room{}, o, eq, popped(False{}, cells, done, i, rest, sold, wrong, lost, W.Room{}, o, eq, po))

def good_turn(same: Bool, DD, +t: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +eq: {Nat.is_eq(i, e) == same : Bool},
  +hw: M.Yes(H.sane(parts, ms, B.Work{cells, done, rest, sold, wrong, lost})), +pe: M.Yes(W.placed(False{}, W.Turn{}, e, B.Work{cells, done, Con{i, rest}, sold, wrong, lost})),
  +po: M.Yes(W.placed(False{}, W.Room{}, o, B.Work{cells, done, Con{i, rest}, sold, wrong, lost})),
  +nb: {bad(k, speed, o, see(parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})) == False{} : Bool}) ->
    Good(parts, ms, e, o, B.Work{cells, done, rest, sold, wrong, lost}, i, see(parts, t, i, B.Work{cells, done, rest, sold, wrong, lost})):
  match same:
    case True{}:
      +w0 = {B.Work{cells, done, Con{i, rest}, sold, wrong, lost} : B.Work}
      +w1 = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      +ie = {M.nat_sound(i, e, eq) : {i == e : Nat}}
      +po1 = {popped(False{}, cells, done, i, rest, sold, wrong, lost, W.Room{}, o, (%Equal.sym(Nat, i, e, ie) : {Nat.is_eq(_, o) == False{} : Bool}
        ne), po) : M.Yes(W.placed(False{}, W.Room{}, o, w1))}
      %Equal.sym(Nat, i, e, ie) : Good(parts, ms, e, o, w1, _, see(parts, t, _, w1))
      end_good(UU, t, w1, hw, W.placed_eye(w0, False{}, W.Turn{}, e, pe), po1, (%ie : {bad(k, speed, o, see(parts, t, _, w1)) == False{} : Bool}
        nb))
    case False{}:
      +w1 = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      (other_turn(UU, t, w1, i, hw, eq),
        (W.visit_seen(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, w1, W.Place{False{}}, W.Turn{}, e, eq, popped(False{}, cells, done, i, rest, sold, wrong, lost, W.Turn{}, e, eq, pe)),
          belt_part(Nat.is_eq(i, o), UU, t, cells, done, i, rest, sold, wrong, lost, {==}, hw, po)))

# ---- A pass, a tick ----

def Fine(+parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +w: B.Work, +u: B.Work) -> Data:
  M.Both(H.Pass(parts, ms, w, u), M.Both(M.Yes(W.placed(False{}, W.Turn{}, e, u)), M.Yes(W.placed(False{}, W.Room{}, o, u))))

def fine_more(+parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +v: B.Work, +u: B.Work,
  g: Good(parts, ms, e, o, B.Work{cells, done, rest, sold, wrong, lost}, i, v),
  more: M.Yes(H.sane(parts, ms, v)) -> M.Yes(W.placed(False{}, W.Turn{}, e, v)) -> M.Yes(W.placed(False{}, W.Room{}, o, v)) -> Fine(parts, ms, e, o, v, u)) ->
    Fine(parts, ms, e, o, B.Work{cells, done, Con{i, rest}, sold, wrong, lost}, u):
  (+a, r) = g
  (pe, po) = r
  fine_join(parts, ms, e, o, cells, done, i, rest, sold, wrong, lost, v, u, a, more(H.turn_sane(parts, ms, B.Work{cells, done, rest, sold, wrong, lost}, H.due_at(parts, ms, i), v, a), pe, po))

def fine_join(+parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +v: B.Work, +u: B.Work,
  a: H.Turn(parts, ms, B.Work{cells, done, rest, sold, wrong, lost}, H.due_at(parts, ms, i), v), r: Fine(parts, ms, e, o, v, u)) -> Fine(parts, ms, e, o, B.Work{cells, done, Con{i, rest}, sold, wrong, lost}, u):
  (b, s) = r
  (H.pass_turn(parts, ms, cells, done, rest, i, sold, wrong, lost, v, u, a, b), s)

def fine_then(+parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +w: B.Work, +v: B.Work, +u: B.Work, a: H.Pass(parts, ms, w, v), r: Fine(parts, ms, e, o, v, u)) -> Fine(parts, ms, e, o, w, u):
  (b, s) = r
  (H.pass_then(parts, ms, w, v, u, a, b), s)

def run_good(fuel: Nat, w: B.Work, DD, +t: B.Tick, +hw: M.Yes(H.sane(parts, ms, w)), +pe: M.Yes(W.placed(False{}, W.Turn{}, e, w)), +po: M.Yes(W.placed(False{}, W.Room{}, o, w)),
  +nb: {bad(k, speed, o, B.run(fuel, parts, t, w)) == False{} : Bool}) -> Fine(parts, ms, e, o, w, B.run(fuel, parts, t, w)):
  match fuel w:
    case 0n B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      (H.pass_none(parts, ms, B.Work{cells, done, Nil{}, sold, wrong, lost}, hw), (pe, po))
    case 0n B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      Empty.absurd(Fine(parts, ms, e, o, B.Work{cells, done, Con{i, rest}, sold, wrong, lost}, B.Work{cells, done, Con{i, rest}, sold, wrong, True{}}), M.clash(Equal.sym(Bool, True{}, False{}, nb)))
    case 1n+f B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      (H.pass_none(parts, ms, B.Work{cells, done, Nil{}, sold, wrong, lost}, hw), (pe, po))
    case 1n++f B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      +w1 = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      +u = see(parts, t, i, w1)
      +nu = {no_true(bad(k, speed, o, u), bad(k, speed, o, B.run(f, parts, t, u)), nb, +b => run_bad(f, u, k, U2, t, b)) : {bad(k, speed, o, u) == False{} : Bool}}
      fine_more(parts, ms, e, o, cells, done, i, rest, sold, wrong, lost, u, B.run(f, parts, t, u),
        good_turn(Nat.is_eq(i, e), UU, t, cells, done, i, rest, sold, wrong, lost, {==}, hw, pe, po, nu),
        +a => +b => +c => run_good(f, u, UU, t, a, b, c, nb))

def ran_good(p: B.Pour, DD, +t: B.Tick, +w0: B.Work, +a: H.Pass(parts, ms, w0, B.work_of(p)), +pe: M.Yes(W.placed(False{}, W.Turn{}, e, B.work_of(p))), +po: M.Yes(W.placed(False{}, W.Room{}, o, B.work_of(p))),
  +nb: {bad(k, speed, o, B.work_of(B.ran(parts, t, p))) == False{} : Bool}) -> Fine(parts, ms, e, o, w0, B.work_of(B.ran(parts, t, p))):
  match p:
    case B.Pour{levels, coal, sand, +w}:
      +n = Nat.mul(4n, List.length(&2, B.Part, parts))
      fine_then(parts, ms, e, o, w0, w, B.run(n, parts, t, w), a, run_good(n, w, UU, t, H.pass_sane(parts, ms, w0, w, a), pe, po, nb))

def begins(s: B.State) -> B.Work:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      B.Work{cells, Nil{}, order, 0n, False{}, False{}}

def After_seen(r: B.After, +y: W.Eye, +j: Nat) -> Data:
  match r:
    case B.After{+s, rep}:
      M.Yes(W.placed(False{}, y, j, begins(s)))

def close_seen(p: B.Pour, +clock: Nat, +fault: Bool, +y: W.Eye, +j: Nat, +h: M.Yes(W.placed(False{}, y, j, B.work_of(p)))) -> After_seen(B.close(p, clock, fault), y, j):
  match p:
    case B.Pour{levels, coal, sand, B.Work{+cells, +done, +todo, +sold, +wrong, +lost}}:
      reorder(cells, done, todo, sold, wrong, lost, y, j, h)

def Told(+parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +have: Nat, +makers: Nat, +r: B.After) -> Data:
  M.Both(H.Ticked(parts, ms, have, makers, r), M.Both(After_seen(r, W.Turn{}, e), After_seen(r, W.Room{}, o)))

def tick_good(s: B.State, DD, +feeds: +List<B.Feed>, +fd: M.Yes(H.feeds_in(feeds, parts, ms)), +n: Nat, +h: M.Yes(H.holds(parts, ms, H.cells_in(s), 0n, parts, ms)),
  +pe: M.Yes(W.placed(False{}, W.Turn{}, e, begins(s))), +po: M.Yes(W.placed(False{}, W.Room{}, o, begins(s))),
  +cl: {faulted(C.run(~B.Live, ~B.step, Nat.add(n, 1n+k), B.after(B.Plant{parts, feeds}, B.tick(B.Plant{parts, feeds}, s)))) == False{} : Bool}) ->
    Told(parts, ms, e, o, H.weight(parts, ms, H.cells_in(s), None{}), H.tally(H.order_in(s), parts, ms), B.tick(B.Plant{parts, feeds}, s)):
  match s:
    case B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +m = {B.Plant{parts, feeds} : B.Plant}
      +now = B.later(clock)
      +t = B.tick_of(now, warm)
      +w0 = {B.Work{cells, Nil{}, order, 0n, False{}, False{}} : B.Work}
      +p0 = {B.Pour{Nil{}, 0n, 0n, w0} : B.Pour}
      +p1 = B.pour(feeds, parts, t, levels, p0)
      +p2 = B.ran(parts, t, p1)
      +nb = {no_true(bad(k, speed, o, B.work_of(p2)), faulted(C.run(~B.Live, ~B.step, Nat.add(n, 1n+k), B.after(m, B.close(p2, now, fault)))), cl,
        +b => after_with(B.close(p2, now, fault), m, Nat.add(n, 1n+k), k, speed, o, close_bad(p2, k, speed, o, now, fault, m, b), bad_faults(n, k, U2, feeds))) : {bad(k, speed, o, B.work_of(p2)) == False{} : Bool}}
      close_told(p2, parts, ms, e, o, cells, order, now, fault, ran_good(p1, UU, t, w0, H.pour_ok(feeds, parts, ms, t, levels, p0, w0, fd, H.pass_none(parts, ms, w0, h)),
        pour_seen(feeds, parts, t, levels, p0, W.Place{False{}}, W.Turn{}, e, pe), pour_seen(feeds, parts, t, levels, p0, W.Place{False{}}, W.Room{}, o, po), nb))

def close_told(+p: B.Pour, +parts: +List<B.Part>, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +cells: +List<B.Cell>, +order: +List<Nat>, +clock: Nat, +fault: Bool,
  r: Fine(parts, ms, e, o, B.Work{cells, Nil{}, order, 0n, False{}, False{}}, B.work_of(p))) -> Told(parts, ms, e, o, H.weight(parts, ms, cells, None{}), H.tally(order, parts, ms), B.close(p, clock, fault)):
  (a, q) = r
  (pe, po) = q
  (H.close_ok(p, parts, ms, cells, order, clock, fault, a), (close_seen(p, clock, fault, W.Turn{}, e, pe), close_seen(p, clock, fault, W.Room{}, o, po)))

# ---- Through time ----

def told_paid(r: B.After, +m: B.Plant, +ms: +List<H.Mark>, +e: Nat, +o: Nat, +u: Nat, +p: Nat, +n: Nat, +have: Nat, +makers: Nat, +le: T.Le(makers, u),
  a: Told(H.parts_of(m), ms, e, o, have, makers, r), +cl: {faulted(C.run(~B.Live, ~B.step, n, B.after(m, r))) == False{} : Bool},
  ih: @s:B.State -> M.Yes(H.holds(H.parts_of(m), ms, H.cells_in(s), 0n, H.parts_of(m), ms)) -> M.Yes(W.placed(False{}, W.Turn{}, e, begins(s))) -> M.Yes(W.placed(False{}, W.Room{}, o, begins(s))) ->
    T.Le(H.tally(H.order_in(s), H.parts_of(m), ms), u) -> {faulted(C.run(~B.Live, ~B.step, n, B.Live{m, s})) == False{} : Bool} -> H.Paid(m, ms, u, p, s)) ->
    T.Le(Nat.mul(40n, Nat.add(M.silicon_in(B.report_of(r)), C.made(~B.Live, ~B.step, ~B.silicon, p, B.after(m, r)))), Nat.add(have, Nat.add(u, Nat.mul(p, u)))):
  match r:
    case B.After{B.State{+cells, +order, +levels, +clock, +warm, +fault}, M.Report{+silicon, +coal, +sand}}:
      (+tk, b) = a
      (pe, po) = b
      H.next_paid(B.After{B.State{cells, order, levels, clock, warm, fault}, M.Report{silicon, coal, sand}}, m, ms, u, p, have, makers, le, tk,
        s => h => l => stop(s, h, l))

def paid_good(t: Nat, DD, +feeds: +List<B.Feed>, +fd: M.Yes(H.feeds_in(feeds, parts, ms)), +u: Nat) ->
    @s:B.State -> M.Yes(H.holds(parts, ms, H.cells_in(s), 0n, parts, ms)) -> M.Yes(W.placed(False{}, W.Turn{}, e, begins(s))) -> M.Yes(W.placed(False{}, W.Room{}, o, begins(s))) ->
      T.Le(H.tally(H.order_in(s), parts, ms), u) -> {faulted(C.run(~B.Live, ~B.step, Nat.add(t, 1n+k), B.Live{B.Plant{parts, feeds}, s})) == False{} : Bool} -> H.Paid(B.Plant{parts, feeds}, ms, u, t, s):
  match t:
    case 0n:
      s => h => pe => po => l => cl => A.zero_le(Nat.add(H.weight(parts, ms, H.cells_in(s), None{}), 0n))
    case 1n++p:
      +s => +h => +pe => +po => +l => +cl => told_paid(B.tick(B.Plant{parts, feeds}, s), B.Plant{parts, feeds}, ms, e, o, u, p, Nat.add(p, 1n+k), H.weight(parts, ms, H.cells_in(s), None{}), H.tally(H.order_in(s), parts, ms), l,
        tick_good(s, UU, feeds, fd, p, h, pe, po, cl), cl, paid_good(p, UU, feeds, fd, u))
'''
# told_paid body: redo next_paid's arithmetic
old=S[S.index("      (+tk, b) = a\n"):S.index("def paid_good(")]
new='''      (tk, b) = a
      (h, a2) = tk
      (+e1, o1) = a2
      (pe, po) = b
      +s = {B.State{cells, order, levels, clock, warm, fault} : B.State}
      +rest = {ih(s, h, pe, po, A.le_trans(H.tally(order, H.parts_of(m), ms), makers, u, o1, le), cl) : H.Paid(m, ms, u, p, s)}
      T.lin(T.Claim{T.Times{40n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}},
        [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{5n}}, T.Plus{T.V{2n}, T.V{6n}}}, T.Claim{T.Times{40n, T.V{1n}}, T.Plus{T.V{5n}, T.V{4n}}}, T.Claim{T.V{6n}, T.V{3n}}],
        [silicon, C.made(~B.Live, ~B.step, ~B.silicon, p, B.Live{m, s}), have, u, Nat.mul(p, u), H.weight(H.parts_of(m), ms, cells, None{}), makers],
        (e1, (rest, (le, Unit{}))), {==})

'''
S=S.replace(old,new)
S=S.replace('OTHERS1\n',others('Belt','M.Yes(W.placed(False{}, W.Room{}, o, B.visit(CELL, Some{TRK}, parts, t, o, w)))','h'))
S=S.replace('OTHERS2\n',others('Belt','G','h'))
S=S.replace('OTHERS3\n',others('Stock','M.Both(H.Turn(parts, ms, w, H.due_of(Some{PART}, Some{me}), B.visit(CELL, Some{PART}, parts, t, e, w)), M.Yes(W.placed(False{}, W.Turn{}, e, B.visit(CELL, Some{PART}, parts, t, e, w))))','h'))
S=S.replace('(DD,','('+D+',').replace(' DD,',' '+D+',').replace('UU',U).replace('U2',U2).replace('TRK',TRK).replace('PART',PART)
open('last4.bend','w').write(S)
