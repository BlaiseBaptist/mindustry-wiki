
# ---- The first neighbour gets the item ----

def lead_item(s: Bool) -> M.Item:
  match s:
    case True{}:
      M.Sand{}
    case False{}:
      M.Coal{}

def lead_raw(s: Bool) -> M.Yes(H.raw(lead_item(s))):
  match s:
    case True{}:
      {==}
    case False{}:
      {==}

def first_is(ok: Bool, s: Bool, c: Bool, a: Bool, b: Bool, +z: Bool, +ho: M.Yes(ok), +sc: M.Yes(s || c), +ha: M.Yes(H.imp(s, a)), +hb: M.Yes(s || b)) ->
    {B.first3(ok && (s && a), ok && (c && b), z) == Some{lead_item(s)} : Maybe<&2, M.Item>}:
  match ok s c a b:
    case False{} s c a b:
      H.no_yes({B.first3(False{}, False{}, z) == Some{lead_item(s)} : Maybe<&2, M.Item>}, ho)
    case True{} True{} c True{} b:
      {==}
    case True{} True{} +c False{} +b:
      H.no_yes({B.first3(False{}, c && b, z) == Some{M.Sand{}} : Maybe<&2, M.Item>}, ha)
    case True{} False{} True{} a True{}:
      {==}
    case True{} False{} True{} a False{}:
      H.no_yes({B.first3(False{}, False{}, z) == Some{M.Coal{}} : Maybe<&2, M.Item>}, hb)
    case True{} False{} False{} a b:
      H.no_yes({B.first3(False{}, False{}, z) == Some{M.Coal{}} : Maybe<&2, M.Item>}, sc)

def lets_in(+parts: +List<B.Part>, +w: B.Work, +f: B.From, +to: Nat, +dir: Game.Rot, +it: M.Item) -> Bool:
  B.accepts(3n, parts, B.cells_of(w), Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, f, it)

def sand_in(s: Bool, +parts: +List<B.Part>, +w: B.Work, +f: B.From, +to: Nat, +dir: Game.Rot, +h: M.Yes(lets_in(parts, w, f, to, dir, lead_item(s)))) -> M.Yes(H.imp(s, lets_in(parts, w, f, to, dir, M.Sand{}))):
  match s:
    case True{}:
      h
    case False{}:
      {==}

def coal_in(s: Bool, +parts: +List<B.Part>, +w: B.Work, +f: B.From, +to: Nat, +dir: Game.Rot, +h: M.Yes(lets_in(parts, w, f, to, dir, lead_item(s)))) -> M.Yes(s || lets_in(parts, w, f, to, dir, M.Coal{})):
  match s:
    case True{}:
      {==}
    case False{}:
      h

def scan_first(+to: Nat, +dir: Game.Rot, +more: +List<B.Way>, +parts: +List<B.Part>, +w: B.Work, +f: B.From, +s: Bool, +c: Bool, +z: Bool, +open: B.Sides, +skip: Maybe<&2, Nat>,
  +ho: M.Yes(B.bit(open, dir) && Bool.not(B.skipped(skip, to))), +sc: M.Yes(s || c), +h: M.Yes(lets_in(parts, w, f, to, dir, lead_item(s)))) ->
    {B.scan(B.Way{to, dir} <> more, 0n, parts, B.cells_of(w), f, B.Offer{s, c, z, open, skip}) == Some{B.Found{0n, to, dir, lead_item(s)}} : Maybe<&2, B.Found>}:
  +ok = B.bit(open, dir) && Bool.not(B.skipped(skip, to))
  +m = B.first3(ok && (s && lets_in(parts, w, f, to, dir, M.Sand{})), ok && (c && lets_in(parts, w, f, to, dir, M.Coal{})), ok && (z && lets_in(parts, w, f, to, dir, M.Silicon{})))
  %Equal.sym(Maybe<&2, M.Item>, m, Some{lead_item(s)}, first_is(ok, s, c, lets_in(parts, w, f, to, dir, M.Sand{}), lets_in(parts, w, f, to, dir, M.Coal{}), ok && (z && lets_in(parts, w, f, to, dir, M.Silicon{})), ho, sc,
    sand_in(s, parts, w, f, to, dir, h), coal_in(s, parts, w, f, to, dir, h))) :
    {B.or_early(B.found(_, B.Way{to, dir}, 0n, u => B.seek(more, 1n, 0n, True{}, parts, B.cells_of(w), f, B.Offer{s, c, z, open, skip})), B.Way{to, dir} <> more, 0n, parts, B.cells_of(w), f, B.Offer{s, c, z, open, skip})
      == Some{B.Found{0n, to, dir, lead_item(s)}} : Maybe<&2, B.Found>}
  {==}

# ---- A router that leads ----

def min_eight(age: Nat, +n: {Nat.is_le(8n, Nat.min(8n, 1n+age)) == False{} : Bool}) -> {Nat.min(8n, 1n+age) == 1n+age : Nat}:
  match age:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n+a:
      Empty.absurd({Nat.min(8n, 8n+a) == 8n+a : Nat}, M.clash(Equal.sym(Bool, True{}, False{}, n)))

def younger(age: Nat, +n: {Nat.is_le(8n, 1n+age) == False{} : Bool}, +h: M.Yes(Nat.is_le(7n, age))) -> Empty:
  match age:
    case 0n:
      M.clash(h)
    case 1n:
      M.clash(h)
    case 2n:
      M.clash(h)
    case 3n:
      M.clash(h)
    case 4n:
      M.clash(h)
    case 5n:
      M.clash(h)
    case 6n:
      M.clash(h)
    case 7n+a:
      M.clash(Equal.trans(Bool, False{}, Nat.is_le(8n, 8n+a), True{}, Equal.sym(Bool, Nat.is_le(8n, 8n+a), False{}, n), h))

def hub_part(to: Nat, dir: Game.Rot, more: +List<B.Way>) -> Maybe<&2, B.Part>:
  Some{B.Hub{B.Way{to, dir} <> more}}

def bit_all(d: Game.Rot) -> M.Yes(B.bit(B.all_sides(), d)):
  match d:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def not_skipped(gate: Bool, +from: Nat, +to: Nat, +h: M.Yes(Bool.not(gate && Nat.is_eq(from, to)))) -> M.Yes(Bool.not(B.skipped(B.skip_if(gate, from), to))):
  match gate:
    case True{}:
      h
    case False{}:
      {==}

def less_hub(k: Nat, slow: Bool, +parts: +List<B.Part>, +to: Nat, +dir: Game.Rot, +more: +List<B.Way>, +i: Nat, +it: M.Item, +from: Nat, +gate: Bool, +age: Nat, +silicon: Nat,
  +es: {B.slow(List.get(&2, B.Part, parts, to)) == slow : Bool}, +no: {(Nat.is_le(8n, Nat.min(8n, 1n+age)) || Bool.not(slow)) == False{} : Bool}, +h: M.Yes(Nat.is_le(7n, Nat.add(or_seven(slow, k), age))), +g: M.Yes(Bool.not(gate && Nat.is_eq(from, to)))) ->
    M.Yes(less(k, parts, hub_part(to, dir, more), i, B.Held{Some{it}, from, gate, Nat.min(8n, 1n+age), 0n, 0n, silicon})):
  match k slow:
    case +k False{}:
      Empty.absurd(M.Yes(less(k, parts, hub_part(to, dir, more), i, B.Held{Some{it}, from, gate, Nat.min(8n, 1n+age), 0n, 0n, silicon})), M.clash(Equal.trans(Bool, False{}, Nat.is_le(8n, Nat.min(8n, 1n+age)) || True{}, True{}, Equal.sym(Bool, Nat.is_le(8n, Nat.min(8n, 1n+age)) || True{}, False{}, no), Q.or_true(Nat.is_le(8n, Nat.min(8n, 1n+age))))))
    case 0n True{}:
      +n = {or_no(Nat.is_le(8n, Nat.min(8n, 1n+age)), no) : {Nat.is_le(8n, Nat.min(8n, 1n+age)) == False{} : Bool}}
      Empty.absurd(M.Yes(False{}), younger(age, (%min_eight(age, n) : {Nat.is_le(8n, _) == False{} : Bool}
        n), h))
    case 1n++n2 True{}:
      +n = {or_no(Nat.is_le(8n, Nat.min(8n, 1n+age)), no) : {Nat.is_le(8n, Nat.min(8n, 1n+age)) == False{} : Bool}}
      %Equal.sym(Bool, B.slow(List.get(&2, B.Part, parts, to)), True{}, es) : M.Yes(Bool.not(gate && Nat.is_eq(from, to)) && Nat.is_le(7n, Nat.add(or_seven(_, n2), Nat.min(8n, 1n+age))))
      %Equal.sym(Nat, Nat.min(8n, 1n+age), 1n+age, min_eight(age, n)) : M.Yes(Bool.not(gate && Nat.is_eq(from, to)) && Nat.is_le(7n, Nat.add(n2, _)))
      %Equal.sym(Nat, Nat.add(n2, 1n+age), 1n+Nat.add(n2, age), A.add_succ(n2, age)) : M.Yes(Bool.not(gate && Nat.is_eq(from, to)) && Nat.is_le(7n, _))
      M.joined(Bool.not(gate && Nat.is_eq(from, to)), Nat.is_le(7n, 1n+Nat.add(n2, age)), g, h)

def or_no(b: Bool, +n: {(b || False{}) == False{} : Bool}) -> {b == False{} : Bool}:
  match b:
    case True{}:
      n
    case False{}:
      {==}

def hub_step(go: Bool, +it: M.Item, +from: Nat, +gate: Bool, +age: Nat, +silicon: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +to: Nat, +dir: Game.Rot, +more: +List<B.Way>, +k: Nat, +warm: Bool,
  +e: {(Nat.is_le(8n, Nat.min(8n, 1n+age)) || Bool.not(B.slow(List.get(&2, B.Part, parts, to)))) == go : Bool}, +h: M.Yes(Nat.is_le(7n, Nat.add(width(parts, hub_part(to, dir, more), k), age))), +g: M.Yes(Bool.not(gate && Nat.is_eq(from, to))),
  +li: M.Yes(lit(parts, last, List.get(&2, B.Part, parts, j), j, B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(i), it, w)))) ->
    Stepped(parts, last, j, hub_part(to, dir, more), i, k, warm, B.hub_send(go, parts, t, i, it, from, gate, Nat.min(8n, 1n+age), 0n, 0n, silicon, 0n, to, dir, w)):
  match go:
    case True{}:
      step_lit(B.Moved{B.emptied(it, 1n, 0n, 0n, silicon), B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(i), it, w)}, parts, last, j, hub_part(to, dir, more), i, k, warm, li)
    case False{}:
      step_less(B.Held{Some{it}, from, gate, Nat.min(8n, 1n+age), 0n, 0n, silicon}, w, parts, last, j, hub_part(to, dir, more), i, k, warm,
        less_hub(k, B.slow(List.get(&2, B.Part, parts, to)), parts, to, dir, more, i, it, from, gate, age, silicon, {==}, e, h, g))

def hub_lead(s: Bool, +from: Nat, +gate: Bool, +age: Nat, +silicon: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +to: Nat, +dir: Game.Rot, +more: +List<B.Way>, +k: Nat, +warm: Bool,
  +h: M.Yes(Nat.is_le(7n, Nat.add(width(parts, hub_part(to, dir, more), k), age))), +g: M.Yes(Bool.not(gate && Nat.is_eq(from, to))),
  x: Landed(3n, parts, last, t, Some{to}, B.part_at(parts, Some{to}), B.cell_at(B.cells_of(w), Some{to}), dir, B.plain(i), lead_item(s), j, w)) ->
    Stepped(parts, last, j, hub_part(to, dir, more), i, k, warm, B.hub(Some{lead_item(s)}, from, gate, age, 0n, 0n, silicon, parts, t, i, B.Way{to, dir} <> more, w)):
  match s:
    case True{}:
      (+a, +b) = x
      +sk = B.skip_if(gate, from)
      %Equal.sym(Maybe<&2, B.Found>, B.scan(B.Way{to, dir} <> more, 0n, parts, B.cells_of(w), B.plain(i), B.Offer{True{}, False{}, False{}, B.all_sides(), sk}), Some{B.Found{0n, to, dir, M.Sand{}}},
        scan_first(to, dir, more, parts, w, B.plain(i), True{}, False{}, False{}, B.all_sides(), sk, M.joined(B.bit(B.all_sides(), dir), Bool.not(B.skipped(sk, to)), bit_all(dir), not_skipped(gate, from, to, g)), {==}, a)) :
        Stepped(parts, last, j, hub_part(to, dir, more), i, k, warm, B.hub_go(_, parts, t, i, M.Sand{}, from, gate, Nat.min(8n, 1n+age), 0n, 0n, silicon, w))
      hub_step(Nat.is_le(8n, Nat.min(8n, 1n+age)) || Bool.not(B.slow(List.get(&2, B.Part, parts, to))), M.Sand{}, from, gate, age, silicon, parts, last, t, i, j, w, to, dir, more, k, warm, {==}, h, g, b)
    case False{}:
      (+a, +b) = x
      +sk = B.skip_if(gate, from)
      %Equal.sym(Maybe<&2, B.Found>, B.scan(B.Way{to, dir} <> more, 0n, parts, B.cells_of(w), B.plain(i), B.Offer{False{}, True{}, False{}, B.all_sides(), sk}), Some{B.Found{0n, to, dir, M.Coal{}}},
        scan_first(to, dir, more, parts, w, B.plain(i), False{}, True{}, False{}, B.all_sides(), sk, M.joined(B.bit(B.all_sides(), dir), Bool.not(B.skipped(sk, to)), bit_all(dir), not_skipped(gate, from, to, g)), {==}, a)) :
        Stepped(parts, last, j, hub_part(to, dir, more), i, k, warm, B.hub_go(_, parts, t, i, M.Coal{}, from, gate, Nat.min(8n, 1n+age), 0n, 0n, silicon, w))
      hub_step(Nat.is_le(8n, Nat.min(8n, 1n+age)) || Bool.not(B.slow(List.get(&2, B.Part, parts, to))), M.Coal{}, from, gate, age, silicon, parts, last, t, i, j, w, to, dir, more, k, warm, {==}, h, g, b)

def hub_all(held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, +age: Nat, sand: Nat, coal: Nat, +silicon: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +to: Nat, +dir: Game.Rot, +more: +List<B.Way>, +k: Nat, +warm: Bool,
  +h: M.Yes(V.unturned(from, gate, sand, coal, to) && (V.held_some(held) && Nat.is_le(7n, Nat.add(width(parts, hub_part(to, dir, more), k), age)))), +rw: M.Yes(H.held_ok(Q.rawk(), held)),
  +l: M.Yes(S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.plain(i), j)),
  +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, j), j, w))) ->
    Stepped(parts, last, j, hub_part(to, dir, more), i, k, warm, B.hub(held, from, gate, age, sand, coal, silicon, parts, t, i, B.Way{to, dir} <> more, w)):
  match held sand coal:
    case Some{M.Sand{}} 0n 0n:
      +u = Bool.not(gate && Nat.is_eq(from, to))
      +v = Nat.is_le(7n, Nat.add(width(parts, hub_part(to, dir, more), k), age))
      hub_lead(True{}, from, gate, age, silicon, parts, last, t, i, j, w, to, dir, more, k, warm, M.right(u, v, h), M.left(u, v, h),
        give_on(parts, last, t, Some{to}, dir, B.plain(i), M.Sand{}, j, w, l, ga, {==}, np, {==}, fr))
    case Some{M.Coal{}} 0n 0n:
      +u = Bool.not(gate && Nat.is_eq(from, to))
      +v = Nat.is_le(7n, Nat.add(width(parts, hub_part(to, dir, more), k), age))
      hub_lead(False{}, from, gate, age, silicon, parts, last, t, i, j, w, to, dir, more, k, warm, M.right(u, v, h), M.left(u, v, h),
        give_on(parts, last, t, Some{to}, dir, B.plain(i), M.Coal{}, j, w, l, ga, {==}, np, {==}, fr))
    case Some{M.Silicon{}} 0n 0n:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, warm, B.hub(Some{M.Silicon{}}, from, gate, age, 0n, 0n, silicon, parts, t, i, B.Way{to, dir} <> more, w)), rw)
    case None{} 0n 0n:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, warm, B.hub(None{}, from, gate, age, 0n, 0n, silicon, parts, t, i, B.Way{to, dir} <> more, w)), M.right(V.unturned(from, gate, 0n, 0n, to), False{}, h))
    case +held 1n++a +c:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, warm, B.hub(held, from, gate, age, 1n+a, c, silicon, parts, t, i, B.Way{to, dir} <> more, w)), h)
    case +held 0n 1n++c:
      H.no_yes(Stepped(parts, last, j, hub_part(to, dir, more), i, k, warm, B.hub(held, from, gate, age, 0n, 1n+c, silicon, parts, t, i, B.Way{to, dir} <> more, w)), h)

# ---- A phase conveyor that leads ----

def span_part(to: Nat, dir: Game.Rot, open: B.Sides, near: +List<B.Way>) -> Maybe<&2, B.Part>:
  Some{B.Span{True{}, True{}, Some{B.Way{to, dir}}, open, near}}

def Raws(tk: B.Taken) -> Data:
  match tk:
    case B.Taken{None{}, a, b, c, d}:
      Empty
    case B.Taken{Some{+it}, a, b, c, d}:
      M.Yes(H.raw(it))

def take_raw(take: M.Item, sand: Nat, coal: Nat, silicon: Nat, +h: M.Yes(V.loaded(sand, coal)), +z: M.Yes(H.imp(H.some(silicon), False{}))) -> Raws(B.take3(take, sand, coal, silicon)):
  match take sand coal silicon:
    case M.Sand{} 1n+a b 0n:
      {==}
    case M.Sand{} 0n 1n+b 0n:
      {==}
    case M.Coal{} a 1n+b 0n:
      {==}
    case M.Coal{} 1n+a 0n 0n:
      {==}
    case M.Silicon{} 1n+a b 0n:
      {==}
    case M.Silicon{} 0n 1n+b 0n:
      {==}
    case +it 0n 0n 0n:
      H.no_yes(Raws(B.take3(it, 0n, 0n, 0n)), h)
    case +it +a +b 1n++c:
      H.no_yes(Raws(B.take3(it, a, b, 1n+c)), z)

def back_lit(got: Maybe<&2, B.Work>, +it: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +count: Nat, +w: B.Work, +parts: +List<B.Part>, +last: S.Pace, +j: Nat, g: Got(got, parts, last, j)) ->
    Litm(parts, last, j, B.phase_back(got, it, sand, coal, silicon, take, turn, count, w)):
  match got:
    case None{}:
      Empty.absurd(Litm(parts, last, j, B.phase_back(None{}, it, sand, coal, silicon, take, turn, count, w)), g)
    case Some{+v}:
      g

def sent_lit(tk: B.Taken, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +to: Nat, +dir: Game.Rot, +r: Raws(tk), +l: M.Yes(S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.linked(i), j)),
  +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, j), j, w))) ->
    Litm(parts, last, j, B.phase_sent(tk, count, turn, parts, t, i, to, dir, w)):
  match tk:
    case B.Taken{None{}, +a, +b, +c, +d}:
      Empty.absurd(Litm(parts, last, j, B.phase_sent(B.Taken{None{}, a, b, c, d}, count, turn, parts, t, i, to, dir, w)), r)
    case B.Taken{Some{+it}, +a, +b, +c, +d}:
      back_lit(B.give(parts, t, Some{to}, dir, B.linked(i), it, w), it, a, b, c, d, turn, count, w, parts, last, j,
        give_got(parts, last, t, Some{to}, dir, B.linked(i), it, j, w, give_on(parts, last, t, Some{to}, dir, B.linked(i), it, j, w, l, ga, r, np, {==}, fr)))

# One more visit counted.
def one_on(k: Nat, +c: Nat, +n: {Nat.is_le(2n, c) == False{} : Bool}, +h: M.Yes(Nat.is_le(2n, Nat.add(k, c)))) -> M.Yes(counted(k, c)):
  match k:
    case 0n:
      %n : M.Yes(_)
      h
    case 1n++n2:
      %Equal.sym(Nat, Nat.add(n2, Nat.add(c, 1n)), 1n+Nat.add(n2, c), Equal.trans(Nat, Nat.add(n2, Nat.add(c, 1n)), Nat.add(n2, 1n+c), 1n+Nat.add(n2, c), Equal.cong(Nat, Nat, z => Nat.add(n2, z), Nat.add(c, 1n), 1n+c, A.add_comm(c, 1n)), A.add_succ(n2, c))) : M.Yes(Nat.is_le(2n, _))
      h

def counted(k: Nat, +c: Nat) -> Bool:
  match k:
    case 0n:
      False{}
    case 1n+n:
      Nat.is_le(2n, Nat.add(n, Nat.add(c, 1n)))

def less_span(k: Nat, +parts: +List<B.Part>, +to: Nat, +dir: Game.Rot, +open: B.Sides, +near: +List<B.Way>, +i: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +c: Nat, +ld: M.Yes(V.loaded(sand, coal)), +h: M.Yes(counted(k, c))) ->
    M.Yes(less(k, parts, span_part(to, dir, open, near), i, B.Stock{sand, coal, silicon, take, 0n, Nil{}, c, True{}})):
  match k:
    case 0n:
      h
    case 1n++n:
      M.joined(V.loaded(sand, coal), Nat.is_le(2n, Nat.add(n, Nat.add(c, 1n))), ld, h)

def one_more(+k: Nat, +c: Nat, had: Bool, +h: M.Yes(Nat.is_le(2n, Nat.add(k, Nat.add(c, M.ones(had)))))) -> M.Yes(Nat.is_le(2n, Nat.add(k, Nat.add(Nat.add(c, 0n), 1n)))):
  match had:
    case True{}:
      %Equal.sym(Nat, Nat.add(c, 0n), c, A.add_zero(c)) : M.Yes(Nat.is_le(2n, Nat.add(k, Nat.add(_, 1n))))
      h
    case False{}:
      %A.add_assoc(k, Nat.add(c, 0n), 1n) : M.Yes(Nat.is_le(2n, _))
      A.le_trans(2n, Nat.add(k, Nat.add(c, 0n)), Nat.add(Nat.add(k, Nat.add(c, 0n)), 1n), h, A.le_add_r(Nat.add(k, Nat.add(c, 0n)), 1n))

# After this visit's count: whether it sends, and if not, how it stands.
def phase_step(now: Bool, warm: Bool, +had: Bool, +count: Nat, +take: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work, +to: Nat, +dir: Game.Rot, +open: B.Sides, +near: +List<B.Way>, +k: Nat,
  +e: {Nat.is_le(2n, Nat.add(count, M.ones(warm && had))) == now : Bool}, +ld: M.Yes(V.loaded(sand, coal)), +h: M.Yes(Nat.is_le(2n, Nat.add(k, Nat.add(count, M.ones(had))))), +z: M.Yes(H.imp(H.some(silicon), False{})),
  +l: M.Yes(S.lands(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.linked(i), j)),
  +ga: M.Yes(gated(List.length(&2, B.Part, parts), parts, w)), +np: M.Yes(V.clear(parts, ready(parts, last, List.get(&2, B.Part, parts, j), j))), +fr: M.Yes(free(parts, last, List.get(&2, B.Part, parts, j), j, w))) ->
    Stepped(parts, last, j, span_part(to, dir, open, near), i, k, warm, B.phase_go(now, Nat.add(count, M.ones(warm && had)), take, sand, coal, silicon, 0n, parts, t, i, to, dir, w)):
  match now warm:
    case True{} +warm:
      +r = B.phase_sent(B.take3(take, sand, coal, silicon), Nat.sub(Nat.add(count, M.ones(warm && had)), 2n), 0n, parts, t, i, to, dir, w)
      step_lit(r, parts, last, j, span_part(to, dir, open, near), i, k, warm, sent_lit(B.take3(take, sand, coal, silicon), Nat.sub(Nat.add(count, M.ones(warm && had)), 2n), 0n, parts, last, t, i, j, w, to, dir, take_raw(take, sand, coal, silicon, ld, z), l, ga, np, fr))
    case False{} True{}:
      +c = Nat.add(count, M.ones(had))
      step_less(B.Stock{sand, coal, silicon, take, 0n, Nil{}, c, True{}}, w, parts, last, j, span_part(to, dir, open, near), i, k, True{}, less_span(k, parts, to, dir, open, near, i, sand, coal, silicon, take, c, ld, one_on(k, c, e, h)))
    case False{} False{}:
      +c = Nat.add(count, 0n)
      step_same(B.Stock{sand, coal, silicon, take, 0n, Nil{}, c, True{}}, w, parts, last, j, span_part(to, dir, open, near), i, k,
        M.joined(V.loaded(sand, coal), Nat.is_le(2n, Nat.add(k, Nat.add(c, 1n))), ld, one_more(k, count, had, h)))

# ---- The end of a bridge or phase conveyor that leads ----

def end_part(phase: Bool, powered: Bool, open: B.Sides, to: Nat, dir: Game.Rot, more: +List<B.Way>) -> Maybe<&2, B.Part>:
  Some{B.Span{phase, powered, None{}, open, B.Way{to, dir} <> more}}

def loaded_has(a: Nat, b: Nat, +h: M.Yes(V.loaded(a, b))) -> M.Yes(B.has(a) || B.has(b)):
  match a b:
    case 1n+a b:
      {==}
    case 0n 1n+b:
      {==}
    case 0n 0n:
      h

def end_step(+phase: Bool, +powered: Bool, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +buffer: +List<B.Parcel>, +count: Nat, +parts: +List<B.Part>, +last: S.Pace, +t: B.Tick, +i: Nat, +j: Nat, +w: B.Work,
  +to: Nat, +dir: Game.Rot, +open: B.Sides, +more: +List<B.Way>, +k: Nat, +warm: Bool, +ld: M.Yes(V.loaded(sand, coal)), +op: M.Yes(B.bit(open, dir)),
  x: Landed(3n, parts, last, t, Some{to}, B.part_at(parts, Some{to}), B.cell_at(B.cells_of(w), Some{to}), dir, B.plain(i), lead_item(B.has(sand)), j, w)) ->
    Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, warm, B.hand_out(sand, coal, silicon, take, 0n, buffer, count, parts, t, i, open, B.Way{to, dir} <> more, w)):
  (+a, +b) = x
  +s = B.has(sand)
  +o = {B.Offer{s, B.has(coal), B.has(silicon), open, None{}} : B.Offer}
  %Equal.sym(Maybe<&2, B.Found>, B.scan(B.Way{to, dir} <> more, 0n, parts, B.cells_of(w), B.plain(i), o), Some{B.Found{0n, to, dir, lead_item(s)}},
    scan_first(to, dir, more, parts, w, B.plain(i), s, B.has(coal), B.has(silicon), open, None{}, M.joined(B.bit(open, dir), True{}, op, {==}), loaded_has(sand, coal, ld), a)) :
    Stepped(parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, warm, B.out_go(B.emit(_, parts, t, B.plain(i), w), sand, coal, silicon, take, 0n, buffer, count, w))
  step_lit(B.Moved{B.stock_less(lead_item(s), sand, coal, silicon, take, 1n, buffer, count), B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(i), lead_item(s), w)},
    parts, last, j, end_part(phase, powered, open, to, dir, more), i, k, warm, b)
