
# ---- What is seen of one block at the start ----

def empty_get(ps: +List<B.Tile>, xs: +List<B.Part>, cs: +List<B.Cell>, i: Nat, +h: M.Yes(started(ps, xs, cs))) -> M.Yes(empty_in(in_order(List.get(&2, B.Tile, ps, i)), List.get(&2, B.Part, xs, i), List.get(&2, B.Cell, cs, i))):
  match ps xs cs i:
    case Nil{} Nil{} Nil{} i:
      {==}
    case Con{+t, +r} Con{+x, +s} Con{+c, +u} 0n:
      M.left(empty_in(B.updates(B.block_of(t)), Some{x}, Some{c}), started(r, s, u), h)
    case Con{+t, +r} Con{+x, +s} Con{+c, +u} 1n+j:
      empty_get(r, s, u, j, M.right(empty_in(B.updates(B.block_of(t)), Some{x}, Some{c}), started(r, s, u), h))
    case Nil{} Nil{} Con{+c, +u} +i:
      H.no_yes(M.Yes(empty_in(False{}, None{}, List.get(&2, B.Cell, c <> u, i))), h)
    case Nil{} Con{+x, +s} +cs +i:
      H.no_yes(M.Yes(empty_in(False{}, List.get(&2, B.Part, x <> s, i), List.get(&2, B.Cell, cs, i))), h)
    case Con{+t, +r} Nil{} +cs +i:
      H.no_yes(M.Yes(empty_in(in_order(List.get(&2, B.Tile, t <> r, i)), None{}, List.get(&2, B.Cell, cs, i))), h)
    case Con{+t, +r} Con{+x, +s} Nil{} +i:
      H.no_yes(M.Yes(empty_in(in_order(List.get(&2, B.Tile, t <> r, i)), List.get(&2, B.Part, x <> s, i), None{})), h)

# The place in the order of a block that is in it (u), or not.
def sits(l: V.Line, +y: V.Eye, +c: Maybe<&2, B.Cell>, +u: Bool) -> Bool:
  V.eye(y, c) && V.lined(l, B.asleep(c), 0n, M.ones(u))

def once(u: Bool, +h: M.Yes(u)) -> {True{} == u : Bool}:
  match u:
    case True{}:
      {==}
    case False{}:
      H.no_yes({True{} == False{} : Bool}, h)

def never(u: Bool, +h: M.Yes(Bool.not(u))) -> {False{} == u : Bool}:
  match u:
    case False{}:
      {==}
    case True{}:
      H.no_yes({False{} == True{} : Bool}, h)

def young_start(x: Maybe<&2, B.Part>, c: Maybe<&2, B.Cell>, +u: Bool, +h: M.Yes(empty_in(u, x, c))) -> M.Yes(Q.no_young(x, sits(V.Awaits{}, V.Young{0n}, c, u))):
  match x c:
    case None{} +c:
      {==}
    case Some{B.Oven{+on, +gain, +full, +near}} Some{B.Smelt{+coal, +sand, +made, +progress, +turn}}:
      +z = {(U32.is_eq(gain, 1) && U32.is_eq(full, 40)) && H.seated(1n, progress) : Bool}
      %once(u, M.left(u, z, h)) : M.Yes(sits(V.Awaits{}, V.Young{0n}, Some{B.Smelt{coal, sand, made, progress, turn}}, _))
      M.joined(H.seated(1n, progress), True{}, M.right(U32.is_eq(gain, 1) && U32.is_eq(full, 40), H.seated(1n, progress), M.right(u, z, h)), {==})
YOUNGS

def turns_start(x: Maybe<&2, B.Part>, c: Maybe<&2, B.Cell>, +u: Bool, +h: M.Yes(empty_in(u, x, c))) -> M.Yes(Bool.not(X.is_gate(x)) || sits(V.Midway{}, V.Turns{}, c, u)):
  match x c:
    case None{} +c:
      {==}
    case Some{B.Gate{+kind, +item, +near}} Some{B.Flips{+e, +n, +w, +s}}:
      %never(u, h) : M.Yes(sits(V.Midway{}, V.Turns{}, Some{B.Flips{e, n, w, s}}, _))
      {==}
TURNS

# The blocks a trail can have.
def carries(p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case Some{B.Track{speed, armored, rot, front, aligned}}:
      True{}
    case Some{B.Hub{near}}:
      True{}
    case Some{B.Span{phase, powered, to, open, near}}:
      True{}
    case Some{B.Sink{}}:
      True{}
    case o:
      False{}

def hands_carries(p: Maybe<&2, B.Part>, +far: Nat, +parts: +List<B.Part>, +i: Nat, +j: Nat, +h: M.Yes(S.hands(far, parts, p, i, j))) -> M.Yes(carries(p)):
  match p:
CARRIES
def out_carries(p: Maybe<&2, B.Part>, +far: Nat, +parts: +List<B.Part>, +h: M.Yes(S.way_out(far, parts, p))) -> M.Yes(carries(p)):
  match p:
CARRIES
def open_start(x: Maybe<&2, B.Part>, c: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +last: S.Pace, +i: Nat, +u: Bool, +h: M.Yes(empty_in(u, x, c)), +ca: M.Yes(carries(x))) ->
    M.Yes(S.is_sink(x) || sits(V.Somewhere{}, X.ready(parts, last, x, i), c, u)):
  match x c:
    case None{} +c:
      H.no_yes(M.Yes(False{} || sits(V.Somewhere{}, X.ready(parts, last, None{}, i), c, u)), ca)
    case Some{B.Sink{}} +c:
      {==}
    case Some{B.Track{+speed, +arm, +rot, +front, +al}} Some{B.Belt{+load, +low, +nap}}:
      +z = {V.bare(load, low) && Nat.is_eq(nap, 0n) : Bool}
      +p = {Some{B.Track{speed, arm, rot, front, al}} : Maybe<&2, B.Part>}
      +k = X.count(parts, last, p)
      %once(u, M.left(u, z, h)) : M.Yes(sits(V.Somewhere{}, X.ready(parts, last, p, i), Some{B.Belt{load, low, nap}}, _))
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, Y.zero_eq(nap, M.right(V.bare(load, low), Nat.is_eq(nap, 0n), M.right(u, z, h)))) : M.Yes((V.bare(load, low) || (Nat.is_eq(nap, 0n) && V.nears(load, k, speed))) && V.lined(V.Somewhere{}, _, 0n, 1n))
      M.joined(V.bare(load, low) || (Nat.is_eq(nap, 0n) && V.nears(load, k, speed)), True{}, W.or_left(V.bare(load, low), Nat.is_eq(nap, 0n) && V.nears(load, k, speed), M.left(V.bare(load, low), Nat.is_eq(nap, 0n), M.right(u, z, h))), {==})
    case Some{B.Hub{+near}} Some{B.Held{+held, +from, +gate, +age, +sand, +coal, +silicon}}:
      +b = {Nat.is_eq(sand, 0n) && Nat.is_eq(coal, 0n) : Bool}
      +p = {Some{B.Hub{near}} : Maybe<&2, B.Part>}
      +at = Nat.is_eq(from, X.skip_part(p, i))
      %once(u, M.left(u, b && Bool.not(gate), h)) : M.Yes(sits(V.Somewhere{}, X.ready(parts, last, p, i), Some{B.Held{held, from, gate, age, sand, coal, silicon}}, _))
      M.joined(b && Bool.not(gate && at), True{}, M.joined(b, Bool.not(gate && at), M.left(b, Bool.not(gate), M.right(u, b && Bool.not(gate), h)), shut(gate, at, M.right(b, Bool.not(gate), M.right(u, b && Bool.not(gate), h)))), {==})
    case Some{B.Span{+phase, +on, +to, +open, +near}} Some{B.Stock{+sand, +coal, +silicon, +take, +turn, +buffer, +count, +had}}:
      +p = {Some{B.Span{phase, on, to, open, near}} : Maybe<&2, B.Part>}
      %once(u, M.left(u, Nat.is_eq(turn, 0n), h)) : M.Yes(sits(V.Somewhere{}, X.ready(parts, last, p, i), Some{B.Stock{sand, coal, silicon, take, turn, buffer, count, had}}, _))
      M.joined(Nat.is_eq(turn, 0n), True{}, M.right(u, Nat.is_eq(turn, 0n), h), {==})
OPENS
def shut(g: Bool, +at: Bool, +h: M.Yes(Bool.not(g))) -> M.Yes(Bool.not(g && at)):
  match g:
    case False{}:
      {==}
    case True{}:
      H.no_yes(M.Yes(Bool.not(True{} && at)), h)

# ---- The whole print at the start ----

def work0(+places: +List<B.Tile>, +cells: +List<B.Cell>) -> B.Work:
  B.Work{cells, Nil{}, B.order(places, 0n), 0n, False{}, False{}}

def tally_start(+places: +List<B.Tile>, +i: Nat) -> {M.ones(in_order(List.get(&2, B.Tile, places, i))) == V.tally(B.order(places, 0n), i) : Nat}:
  Equal.sym(Nat, V.tally(B.order(places, 0n), i), M.ones(in_order(List.get(&2, B.Tile, places, i))), (%A.add_zero(i) : {V.tally(B.order(places, 0n), _) == M.ones(in_order(List.get(&2, B.Tile, places, i))) : Nat}
    order_get(places, 0n, i)))

def sits_placed(+l: V.Line, +y: V.Eye, +i: Nat, +places: +List<B.Tile>, +cells: +List<B.Cell>) -> {sits(l, y, List.get(&2, B.Cell, cells, i), in_order(List.get(&2, B.Tile, places, i))) == V.placed(l, y, i, work0(places, cells)) : Bool}:
  +c = List.get(&2, B.Cell, cells, i)
  %tally_start(places, i) : {(V.eye(y, c) && V.lined(l, B.asleep(c), 0n, M.ones(in_order(List.get(&2, B.Tile, places, i))))) == (V.eye(y, c) && V.lined(l, B.asleep(c), 0n, _)) : Bool}
  {==}

def calms_start(n: Nat, +places: +List<B.Tile>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +h: M.Yes(started(places, parts, cells))) -> M.Yes(Q.calms(n, 0n, parts, work0(places, cells))):
  match n:
    case 0n:
      {==}
    case 1n++j:
      +w = work0(places, cells)
      +u = in_order(List.get(&2, B.Tile, places, j))
      +c = List.get(&2, B.Cell, cells, j)
      M.joined(Q.no_young(List.get(&2, B.Part, parts, j), Q.phased(0n, j, w)), Q.calms(j, 0n, parts, w), Q.young_map(List.get(&2, B.Part, parts, j), sits(V.Awaits{}, V.Young{0n}, c, u), Q.phased(0n, j, w), young_start(List.get(&2, B.Part, parts, j), c, u, empty_get(places, parts, cells, j, h)),
        +x => W.or_left(V.placed(V.Awaits{}, V.Young{0n}, j, w), V.placed(V.Updated{}, V.Young{1n}, j, w), (%sits_placed(V.Awaits{}, V.Young{0n}, j, places, cells) : M.Yes(_)
          x))), calms_start(j, places, parts, cells, h))

def gated_start(n: Nat, +places: +List<B.Tile>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +h: M.Yes(started(places, parts, cells))) -> M.Yes(X.gated(n, parts, work0(places, cells))):
  match n:
    case 0n:
      {==}
    case 1n++j:
      +g = Bool.not(X.is_gate(Y.part_of(parts, j)))
      M.joined(Y.gate_one(parts, j, work0(places, cells)), X.gated(j, parts, work0(places, cells)), (%sits_placed(V.Midway{}, V.Turns{}, j, places, cells) : M.Yes(g || _)
        turns_start(Y.part_of(parts, j), List.get(&2, B.Cell, cells, j), in_order(List.get(&2, B.Tile, places, j)), empty_get(places, parts, cells, j, h))), gated_start(j, places, parts, cells, h))

def one_open(+j: Nat, +last: S.Pace, +places: +List<B.Tile>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +h: M.Yes(started(places, parts, cells)), +ca: M.Yes(carries(Y.part_of(parts, j)))) ->
    M.Yes(Y.open_one(parts, last, Y.part_of(parts, j), j, work0(places, cells))):
  %sits_placed(V.Somewhere{}, X.ready(parts, last, Y.part_of(parts, j), j), j, places, cells) : M.Yes(S.is_sink(Y.part_of(parts, j)) || _)
  open_start(Y.part_of(parts, j), List.get(&2, B.Cell, cells, j), parts, last, j, in_order(List.get(&2, B.Tile, places, j)), empty_get(places, parts, cells, j, h), ca)

def later_start(path: +List<Nat>, +far: Nat, +places: +List<B.Tile>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +h: M.Yes(started(places, parts, cells)), +le: M.Yes(S.leads(path, far, parts))) -> M.Yes(Y.later(path, far, parts, work0(places, cells))):
  match path:
    case Nil{}:
      {==}
    case Con{+i, Nil{}}:
      M.joined(Y.open_one(parts, Y.pace(Nil{}, far), Y.part_of(parts, i), i, work0(places, cells)), True{}, one_open(i, Y.pace(Nil{}, far), places, parts, cells, h, out_carries(Y.part_of(parts, i), far, parts, le)), {==})
    case Con{+i, Con{+j, +r}}:
      +a = S.hands(far, parts, Y.part_of(parts, i), i, j)
      +b = S.leads(j <> r, far, parts)
      M.joined(Y.open_one(parts, Y.pace(j <> r, far), Y.part_of(parts, i), i, work0(places, cells)), Y.later(j <> r, far, parts, work0(places, cells)),
        one_open(i, Y.pace(j <> r, far), places, parts, cells, h, hands_carries(Y.part_of(parts, i), far, parts, i, j, M.left(a, b, le))), later_start(j <> r, far, places, parts, cells, h, M.right(a, b, le)))

def evens_start(ps: +List<B.Tile>, xs: +List<B.Part>, cs: +List<B.Cell>, +h: M.Yes(started(ps, xs, cs))) -> M.Yes(Q.evens(xs)):
  match ps xs cs:
    case Nil{} Nil{} Nil{}:
      {==}
    case Con{+t, +r} Con{+x, +s} Con{+c, +u}:
      +a = empty_in(B.updates(B.block_of(t)), Some{x}, Some{c})
      M.joined(Q.even(x), Q.evens(s), even_start(x, c, B.updates(B.block_of(t)), M.left(a, started(r, s, u), h)), evens_start(r, s, u, M.right(a, started(r, s, u), h)))
    case Nil{} Nil{} Con{+c, +u}:
      H.no_yes(M.Yes(True{}), h)
    case Nil{} Con{+x, +s} +cs:
      H.no_yes(M.Yes(Q.evens(x <> s)), h)
    case Con{+t, +r} Nil{} +cs:
      H.no_yes(M.Yes(True{}), h)
    case Con{+t, +r} Con{+x, +s} Nil{}:
      H.no_yes(M.Yes(Q.evens(x <> s)), h)

def even_start(x: B.Part, c: B.Cell, +u: Bool, +h: M.Yes(empty_in(u, Some{x}, Some{c}))) -> M.Yes(Q.even(x)):
  match x c:
    case B.Oven{+on, +gain, +full, +near} B.Smelt{+coal, +sand, +made, +progress, +turn}:
      +a = {U32.is_eq(gain, 1) && U32.is_eq(full, 40) : Bool}
      M.left(a, H.seated(1n, progress), M.right(u, a && H.seated(1n, progress), h))
EVENS
