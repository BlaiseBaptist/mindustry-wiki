import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./NetLand.bend as L
import ./NetPut.bend as Pu
import ./NetSeam.bend as N
import ./NetState.bend as S
import ./PhaseEnd.bend as En
import ./Timing.bend as T

# What it means that nobody takes an item, for any print: every smelter that the
# block can hand it to is full, or every belt has no room behind.

# ---- What the plan says ----

def is_behind(e: M.Exit) -> Bool:
  match e:
    case M.Into{k, False{}}:
      True{}
    case o:
      False{}

# A belt counts if it is reached from behind, an end if it is over its link.
def side_ok(a: L.Aim, dir: Game.Rot, f: B.From, part: Maybe<&2, B.Part>) -> Bool:
  match a part:
    case L.Belts{} Some{p}:
      is_behind(M.meet(0n, dir, S.rot_of(p)))
    case L.Belts{} None{}:
      False{}
    case L.Ends{o} p:
      B.link_of(f)
    case L.Smelters{} p:
      True{}

def leads(+a: L.Aim, +k: Nat, e: Mo.Door) -> Bool:
  match e:
    case Mo.Door{to, dir, f, part}:
      B.is_place(to, k) && side_ok(a, dir, f, part)

# An item given this way can end in block k.
def reaches(+a: L.Aim, +k: Nat, es: +List<Mo.Door>) -> Bool:
  match es:
    case Nil{}:
      False{}
    case Con{e, r}:
      leads(a, k, e) || reaches(a, k, r)

def some_way(+parts: +List<B.Part>, +f: B.From, +item: M.Item, +a: L.Aim, +k: Nat, ws: +List<B.Way>) -> Bool:
  match ws:
    case Nil{}:
      False{}
    case Con{+w, r}:
      reaches(a, k, Mo.beyond(parts, f, item, w)) || some_way(parts, f, item, a, k, r)

# Every block of the rope can get the item from here.
def cover(+parts: +List<B.Part>, +f: B.From, +item: M.Item, +a: L.Aim, +ks: +List<S.Role>, +ws: +List<B.Way>, rope: +List<Nat>) -> Bool:
  match rope:
    case Nil{}:
      True{}
    case Con{+k, r}:
      (L.hits(a, List.get(&2, S.Role, ks, k)) && some_way(parts, f, item, a, k, ws)) && cover(parts, f, item, a, ks, ws, r)

# The same for a list of doors.
def cover_doors(+a: L.Aim, +ks: +List<S.Role>, +es: +List<Mo.Door>, rope: +List<Nat>) -> Bool:
  match rope:
    case Nil{}:
      True{}
    case Con{+k, r}:
      (L.hits(a, List.get(&2, S.Role, ks, k)) && reaches(a, k, es)) && cover_doors(a, ks, es, r)

# ---- A door that is asked refuses ----

def or_no_l(a: Bool, b: Bool, e: {(a || b) == False{} : Bool}) -> {a == False{} : Bool}:
  match a:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.true_false(e))

def or_no_r(a: Bool, b: Bool, e: {(a || b) == False{} : Bool}) -> {b == False{} : Bool}:
  match a:
    case False{}:
      e
    case True{}:
      Empty.absurd({b == False{} : Bool}, A.true_false(e))

def place_is(to: Maybe<&2, Nat>, +k: Nat, e: M.Yes(B.is_place(to, k))) -> {to == Some{k} : Maybe<&2, Nat>}:
  match to:
    case None{}:
      Empty.absurd({None{} == Some{k} : Maybe<&2, Nat>}, A.false_true(e))
    case Some{+x}:
      Equal.cong(Nat, Maybe<&2, Nat>, z => Some{z}, x, k, A.eq_of_is_eq(x, k, e))

def Refuses(+ps: +List<B.Part>, +cells: +List<B.Cell>, +item: M.Item, +a: L.Aim, +k: Nat) -> Data:
  Sigma<&2, &2, Maybe<&2, B.Part>, +part => Sigma<&2, &2, Game.Rot, +dir => Sigma<&2, &2, B.From, +f =>
    M.Both({List.get(&2, B.Part, ps, k) == part : Maybe<&2, B.Part>}, M.Both(M.Yes(side_ok(a, dir, f, part)), {Mo.taker(part, List.get(&2, B.Cell, cells, k), dir, f, item) == False{} : Bool}))>>>

def door_no(+ps: +List<B.Part>, +cells: +List<B.Cell>, +item: M.Item, +a: L.Aim, +k: Nat, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +part: Maybe<&2, B.Part>, +q: {B.part_at(ps, to) == part : Maybe<&2, B.Part>}, +e: {to == Some{k} : Maybe<&2, Nat>},
  +s: M.Yes(side_ok(a, dir, f, part)), +no: {Mo.taker(part, B.cell_at(cells, to), dir, f, item) == False{} : Bool}) -> Refuses(ps, cells, item, a, k):
  (part, (dir, (f, ((%e : {B.part_at(ps, _) == part : Maybe<&2, B.Part>}
    q), (s, (%e : {Mo.taker(part, B.cell_at(cells, _), dir, f, item) == False{} : Bool}
    no))))))

def any_or(b: Bool, +ps: +List<B.Part>, +cells: +List<B.Cell>, +item: M.Item, +a: L.Aim, +k: Nat, e: Mo.Door, +r: +List<Mo.Door>, +real: Mo.Real(ps, Con{e, r}), +no: {(Mo.takes(cells, item, e) || Mo.any(r, cells, item)) == False{} : Bool},
  +h: M.Yes(b || reaches(a, k, r)), +q: {leads(a, k, e) == b : Bool}, then: @+h:M.Yes(reaches(a, k, r)) -> Refuses(ps, cells, item, a, k)) -> Refuses(ps, cells, item, a, k):
  match b e:
    case False{} e:
      then(h)
    case True{} Mo.Door{+to, +dir, +f, +part}:
      door_no(ps, cells, item, a, k, to, dir, f, part, L.real_in(ps, Con{Mo.Door{to, dir, f, part}, r}, to, dir, f, part, Inl{{==}}, real), place_is(to, k, L.and_l(B.is_place(to, k), side_ok(a, dir, f, part), q)), L.and_r(B.is_place(to, k), side_ok(a, dir, f, part), q),
        or_no_l(Mo.taker(part, B.cell_at(cells, to), dir, f, item), Mo.any(r, cells, item), no))

def real_rest(+ps: +List<B.Part>, e: Mo.Door, +r: +List<Mo.Door>, +h: Mo.Real(ps, Con{e, r})) -> Mo.Real(ps, r):
  match e:
    case Mo.Door{+to, dir, f, +part}:
      M.snd(Mo.Here(ps, to, part), Mo.Real(ps, r), h)

law any_no:
  for es: +List<Mo.Door>
  for +ps: +List<B.Part>
  for +cells: +List<B.Cell>
  for +item: M.Item
  for +a: L.Aim
  for +k: Nat
  for +real: Mo.Real(ps, es)
  for +no: {Mo.any(es, cells, item) == False{} : Bool}
  for +h: M.Yes(reaches(a, k, es))
  Refuses(ps, cells, item, a, k)

def any_no(es, ps, cells, item, a, k, real, no, h):
  match es:
    case Nil{}:
      Empty.absurd(Refuses(ps, cells, item, a, k), A.false_true(h))
    case Con{+e, +r}:
      any_or(leads(a, k, e), ps, cells, item, a, k, e, r, real, no, h, {==},
        g => any_no(r, ps, cells, item, a, k, real_rest(ps, e, r, real), or_no_r(Mo.takes(cells, item, e), Mo.any(r, cells, item), no), g))

# ---- Nobody beside it takes it ----

# Whether a neighbour takes the item, by the doors beyond it.
def would_is(+parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +item: M.Item, y: B.Way, +v: Mo.Valves(parts, cells)) -> {Mo.would(parts, cells, f, item, y) == Mo.any(Mo.beyond(parts, f, item, y), cells, item) : Bool}:
  match y:
    case B.Way{+to, +dir}:
      Mo.accepts_is(3n, B.part_at(parts, Some{to}), B.cell_at(cells, Some{to}), parts, cells, Some{to}, dir, f, item, v, Mo.sound_at(parts, cells, Some{to}, v), {==})

def real_beyond(+parts: +List<B.Part>, +f: B.From, +item: M.Item, y: B.Way) -> Mo.Real(parts, Mo.beyond(parts, f, item, y)):
  match y:
    case B.Way{+to, +dir}:
      Mo.outs_real(3n, B.part_at(parts, Some{to}), parts, Some{to}, dir, f, item, {==})

# The neighbours in the plan's order, near: in the order that luck gives.
def Mixed(+near: +List<B.Way>, +ws: +List<B.Way>) -> Data:
  Sigma<&2, &2, +List<Nat>, +cs => {near == B.permute(cs, ws) : +List<B.Way>}>

def mixed_in(+near: +List<B.Way>, +ws: +List<B.Way>, h: Mixed(near, ws), +y: B.Way, i: Mo.Near(y, near)) -> Mo.Near(y, ws):
  (+cs, +e) = h
  Lu.from_order(y, cs, ws, (%e : Mo.Near(y, _)
    i))

def mixed_out(+near: +List<B.Way>, +ws: +List<B.Way>, h: Mixed(near, ws), +y: B.Way, i: Mo.Near(y, ws)) -> Mo.Near(y, near):
  (+cs, +e) = h
  %Equal.sym(+List<B.Way>, near, B.permute(cs, ws), e) : Mo.Near(y, _)
  Lu.in_order(y, cs, ws, i)

def Finds(+ps: +List<B.Part>, +f: B.From, +item: M.Item, +a: L.Aim, +k: Nat, +ws: +List<B.Way>) -> Type:
  &w:B.Way -> (Mo.Near(w, ws) & M.Yes(reaches(a, k, Mo.beyond(ps, f, item, w))))

def finds_more(+ps: +List<B.Part>, +f: B.From, +item: M.Item, +a: L.Aim, +k: Nat, +w: B.Way, +r: +List<B.Way>, x: Finds(ps, f, item, a, k, r)) -> Finds(ps, f, item, a, k, Con{w, r}):
  (y, (i, h)) = x
  (y, (Inr{i}, h))

def find_or(b: Bool, +ps: +List<B.Part>, +f: B.From, +item: M.Item, +a: L.Aim, +k: Nat, +w: B.Way, +r: +List<B.Way>, +q: {reaches(a, k, Mo.beyond(ps, f, item, w)) == b : Bool}, +h: M.Yes(b || some_way(ps, f, item, a, k, r)),
  then: @+h:M.Yes(some_way(ps, f, item, a, k, r)) -> Finds(ps, f, item, a, k, r)) -> Finds(ps, f, item, a, k, Con{w, r}):
  match b:
    case False{}:
      finds_more(ps, f, item, a, k, w, r, then(h))
    case True{}:
      (w, (Inl{{==}}, q))

def find(ws: +List<B.Way>, +ps: +List<B.Part>, +f: B.From, +item: M.Item, +a: L.Aim, +k: Nat, +h: M.Yes(some_way(ps, f, item, a, k, ws))) -> Finds(ps, f, item, a, k, ws):
  match ws:
    case Nil{}:
      Empty.absurd(Finds(ps, f, item, a, k, Nil{}), A.false_true(h))
    case Con{+w, +r}:
      find_or(reaches(a, k, Mo.beyond(ps, f, item, w)), ps, f, item, a, k, w, r, {==}, h, g => find(r, ps, f, item, a, k, g))

def found_no(+near: +List<B.Way>, +ws: +List<B.Way>, +ps: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +item: M.Item, +a: L.Aim, +k: Nat, +v: Mo.Valves(ps, cells), +mix: Mixed(near, ws), +no: Mo.Nobody(near, ps, cells, f, item), x: Finds(ps, f, item, a, k, ws)) -> Refuses(ps, cells, item, a, k):
  (+w, (i, h)) = x
  any_no(Mo.beyond(ps, f, item, w), ps, cells, item, a, k, real_beyond(ps, f, item, w), (%would_is(ps, cells, f, item, w, v) : {_ == False{} : Bool}
    Lu.not_one(w, near, ps, cells, f, item, mixed_out(near, ws, mix, w, i), no)), h)

# ---- What that says about the blocks ----

# Smelter k has 10 of the ore.
def Full(+o: En.Ore, +zs: +List<S.Spot>, +k: Nat) -> Data:
  Sigma<&2, &2, S.Stove, +x => M.Both({S.get(zs, k) == Some{S.OnStove{x}} : Maybe<&2, S.Spot>}, T.Le(10n, Pu.ore(o, x)))>

# Belt k has no room behind.
def shuts(+x: S.Slab) -> Bool:
  Bool.not(B.taken(B.belt_in(M.open(S.s_low(x), False{}) && True{}, S.s_load(x), M.Silicon{}, M.entry(False{}), S.s_low(x))))

def Jam(+zs: +List<S.Spot>, +k: Nat) -> Data:
  Sigma<&2, &2, S.Slab, +x => M.Both({S.get(zs, k) == Some{S.OnSlab{x}} : Maybe<&2, S.Spot>}, M.Yes(shuts(x)))>

def EndFull(+zs: +List<S.Spot>, +k: Nat) -> Data:
  Sigma<&2, &2, S.Vat, +x => M.Both({S.get(zs, k) == Some{S.OnEnd{x}} : Maybe<&2, S.Spot>}, T.Le(10n, S.k_n(x)))>

def Fulls(+o: En.Ore, +zs: +List<S.Spot>, rope: +List<Nat>) -> Data:
  match rope:
    case Nil{}:
      Unit
    case Con{+k, r}:
      M.Both(Full(o, zs, k), Fulls(o, zs, r))

def Jams(+zs: +List<S.Spot>, rope: +List<Nat>) -> Data:
  match rope:
    case Nil{}:
      Unit
    case Con{+k, r}:
      M.Both(Jam(zs, k), Jams(zs, r))

# The part and the spot of a block that refuses.
def Meets(+t: M.Timing, +b: N.Beat, +zs: +List<S.Spot>, +item: M.Item, +a: L.Aim, +k: Nat) -> Data:
  Sigma<&2, &2, S.Spot, +s => Sigma<&2, &2, B.Part, +p => Sigma<&2, &2, Game.Rot, +dir => Sigma<&2, &2, B.From, +f =>
    M.Both({S.get(zs, k) == Some{s} : Maybe<&2, S.Spot>}, M.Both({S.kind(s) == L.role_of(a) : S.Role}, M.Both(S.Fit(t, L.role_of(a), p),
      M.Both(M.Yes(side_ok(a, dir, f, Some{p})), {Mo.taker(Some{p}, Some{S.cell(b, s)}, dir, f, item) == False{} : Bool}))))>>>>

def meets_go(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +item: M.Item, +a: L.Aim, +k: Nat, r: Refuses(ps, S.cells(b, zs), item, a, k), y: Pu.Seen(zs, k, L.role_of(a)), z: S.Fitted(t, L.role_of(a), List.get(&2, B.Part, ps, k))) -> Meets(t, b, zs, item, a, k):
  (+part, (+dir, (+f, (+q, (+sd, no))))) = r
  (+s, (+g, ks)) = y
  (+p, (+g1, ft)) = z
  +e = {Equal.trans(Maybe<&2, B.Part>, part, List.get(&2, B.Part, ps, k), Some{p}, Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, ps, k), part, q), g1) : {part == Some{p} : Maybe<&2, B.Part>}}
  (s, (p, (dir, (f, (g, (ks, (ft, ((%e : M.Yes(side_ok(a, dir, f, _))
    sd), (%e : {Mo.taker(_, Some{S.cell(b, s)}, dir, f, item) == False{} : Bool}
      %S.get_cell(b, zs, k, s, g) : {Mo.taker(part, _, dir, f, item) == False{} : Bool}
      no)))))))))

def meets(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +item: M.Item, +a: L.Aim, +k: Nat, +fits: S.Fits(t, S.kinds(zs), ps), +h: M.Yes(L.hits(a, List.get(&2, S.Role, S.kinds(zs), k))), r: Refuses(ps, S.cells(b, zs), item, a, k)) -> Meets(t, b, zs, item, a, k):
  +hk = {L.hits_is(a, List.get(&2, S.Role, S.kinds(zs), k), h) : {List.get(&2, S.Role, S.kinds(zs), k) == Some{L.role_of(a)} : Maybe<&2, S.Role>}}
  meets_go(t, ps, b, zs, item, a, k, r, Pu.seen(zs, k, L.role_of(a), hk), S.fit_get(t, S.kinds(zs), ps, k, L.role_of(a), fits, hk))

def full_go(+t: M.Timing, +b: N.Beat, +zs: +List<S.Spot>, +o: En.Ore, +k: Nat, +s: S.Spot, +p: B.Part, +dir: Game.Rot, +f: B.From, +g: {S.get(zs, k) == Some{s} : Maybe<&2, S.Spot>}, +ft: S.Fit(t, S.AStove{}, p), +no: {Mo.taker(Some{p}, Some{S.cell(b, s)}, dir, f, En.item(o)) == False{} : Bool}, i: Pu.Is_stove(s)) -> Full(o, zs, k):
  (+x, +q) = i
  (x, ((%q : {S.get(zs, k) == Some{_} : Maybe<&2, S.Spot>}
    g), Pu.nlt_le(Pu.ore(o, x), 10n, (%Pu.put_stove(t, S.near_of(p), b, dir, f, o, x) : {_ == False{} : Bool}
      %ft : {Mo.taker(Some{_}, Some{S.cell(b, S.OnStove{x})}, dir, f, En.item(o)) == False{} : Bool}
      %q : {Mo.taker(Some{p}, Some{S.cell(b, _)}, dir, f, En.item(o)) == False{} : Bool}
      no))))

def full_is(+t: M.Timing, +b: N.Beat, +zs: +List<S.Spot>, +o: En.Ore, +k: Nat, h: Meets(t, b, zs, En.item(o), L.Smelters{}, k)) -> Full(o, zs, k):
  (+s, (+p, (+dir, (+f, (+g, (+ks, (+ft, (sd, no)))))))) = h
  full_go(t, b, zs, o, k, s, p, dir, f, g, ft, no, Pu.is_stove(s, ks))

def jam_at(x: M.Exit, +belt: Bool, +s: S.Slab, +e: M.Yes(is_behind(x)), +no: {B.taken(B.belt_take(x, False{}, belt, S.s_load(s), M.Silicon{}, S.s_low(s))) == False{} : Bool}) -> M.Yes(shuts(s)):
  match x:
    case M.Wall{}:
      Empty.absurd(M.Yes(shuts(s)), A.false_true(e))
    case M.Sink{}:
      Empty.absurd(M.Yes(shuts(s)), A.false_true(e))
    case M.Into{k, True{}}:
      Empty.absurd(M.Yes(shuts(s)), A.false_true(e))
    case M.Into{k, False{}}:
      %Equal.sym(Bool, B.taken(B.belt_in(M.open(S.s_low(s), False{}) && True{}, S.s_load(s), M.Silicon{}, M.entry(False{}), S.s_low(s))), False{}, no) : M.Yes(Bool.not(_))
      {==}

def jam_go(+t: M.Timing, +b: N.Beat, +zs: +List<S.Spot>, +k: Nat, +s: S.Spot, +p: B.Part, +dir: Game.Rot, +f: B.From, +g: {S.get(zs, k) == Some{s} : Maybe<&2, S.Spot>}, +ft: S.Fit(t, S.ASlab{}, p), +sd: M.Yes(is_behind(M.meet(0n, dir, S.rot_of(p)))),
  +no: {Mo.taker(Some{p}, Some{S.cell(b, s)}, dir, f, M.Silicon{}) == False{} : Bool}, i: Pu.Is_slab(s)) -> Jam(zs, k):
  (+x, +q) = i
  (x, ((%q : {S.get(zs, k) == Some{_} : Maybe<&2, S.Spot>}
    g), jam_at(M.meet(0n, dir, S.rot_of(p)), B.belt_of(f), x, sd,
      (%ft : {Mo.taker(Some{_}, Some{S.cell(b, S.OnSlab{x})}, dir, f, M.Silicon{}) == False{} : Bool}
       %q : {Mo.taker(Some{p}, Some{S.cell(b, _)}, dir, f, M.Silicon{}) == False{} : Bool}
       no))))

def jam_is(+t: M.Timing, +b: N.Beat, +zs: +List<S.Spot>, +k: Nat, h: Meets(t, b, zs, M.Silicon{}, L.Belts{}, k)) -> Jam(zs, k):
  (+s, (+p, (+dir, (+f, (+g, (+ks, (+ft, (sd, no)))))))) = h
  jam_go(t, b, zs, k, s, p, dir, f, g, ft, sd, no, Pu.is_slab(s, ks))

# ---- An end, over its link ----

def and_yes_no(a: Bool, b: Bool, +h: M.Yes(b), e: {(a && b) == False{} : Bool}) -> {a == False{} : Bool}:
  match a:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.true_false((%h : {_ == False{} : Bool}
        e)))

def or_left(a: Bool, b: Bool, h: M.Yes(a)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(b), A.false_true(h))

def end_no(o: En.Ore, n: Nat, +take: M.Item, +turn: Nat, +open: B.Sides, +near: +List<B.Way>, +dir: Game.Rot, +f: B.From, +l: M.Yes(B.link_of(f)),
  +no: {Mo.taker(Some{S.end_part(open, near)}, Some{En.stock(o, n, take, turn, 0n, False{})}, dir, f, En.item(o)) == False{} : Bool}) -> T.Le(10n, n):
  match o n:
    case En.Coal{} +n:
      %A.add_zero(n) : T.Le(10n, _)
      Pu.nlt_le(Nat.add(n, 0n), 10n, and_yes_no(Nat.is_lt(Nat.add(n, 0n), 10n), B.link_of(f) || False{}, or_left(B.link_of(f), False{}, l),
        (%Pu.guard_is(Nat.is_lt(Nat.add(n, 0n), 10n) && (B.link_of(f) || False{}), B.Stock{0n, 1n+n, 0n, take, turn, Nil{}, 0n, False{}}) : {_ == False{} : Bool}
          no)))
    case En.Sand{} +n:
      %A.add_zero(n) : T.Le(10n, _)
      Pu.nlt_le(Nat.add(n, 0n), 10n, and_yes_no(Nat.is_lt(Nat.add(n, 0n), 10n), B.link_of(f) || False{}, or_left(B.link_of(f), False{}, l),
        (%Pu.guard_is(Nat.is_lt(Nat.add(n, 0n), 10n) && (B.link_of(f) || False{}), B.Stock{1n+n, 0n, 0n, take, turn, Nil{}, 0n, False{}}) : {_ == False{} : Bool}
          no)))

def end_go(+t: M.Timing, +b: N.Beat, +zs: +List<S.Spot>, +o: En.Ore, +k: Nat, +s: S.Spot, +p: B.Part, +dir: Game.Rot, +f: B.From, +g: {S.get(zs, k) == Some{s} : Maybe<&2, S.Spot>}, +ft: S.Fit(t, S.AnEnd{o}, p), +sd: M.Yes(B.link_of(f)),
  +no: {Mo.taker(Some{p}, Some{S.cell(b, s)}, dir, f, En.item(o)) == False{} : Bool}, i: Pu.Is_end(o, s)) -> EndFull(zs, k):
  (+x, (+q, +oo)) = i
  (x, ((%q : {S.get(zs, k) == Some{_} : Maybe<&2, S.Spot>}
    g), end_no(o, S.k_n(x), S.k_take(x), S.k_turn(x), S.open_of(p), S.near_of(p), dir, f, sd,
      (%oo : {Mo.taker(Some{S.end_part(S.open_of(p), S.near_of(p))}, Some{En.stock(_, S.k_n(x), S.k_take(x), S.k_turn(x), 0n, False{})}, dir, f, En.item(o)) == False{} : Bool}
       %ft : {Mo.taker(Some{_}, Some{S.cell(b, S.OnEnd{x})}, dir, f, En.item(o)) == False{} : Bool}
       %q : {Mo.taker(Some{p}, Some{S.cell(b, _)}, dir, f, En.item(o)) == False{} : Bool}
       no))))

def end_is(+t: M.Timing, +b: N.Beat, +zs: +List<S.Spot>, +o: En.Ore, +k: Nat, h: Meets(t, b, zs, En.item(o), L.Ends{o}, k)) -> EndFull(zs, k):
  (+s, (+p, (+dir, (+f, (+g, (+ks, (+ft, (sd, no)))))))) = h
  end_go(t, b, zs, o, k, s, p, dir, f, g, ft, sd, no, Pu.is_end(o, s, ks))

# ---- All of a rope ----

law fulls:
  for rope: +List<Nat>
  for +t: M.Timing
  for +ps: +List<B.Part>
  for +b: N.Beat
  for +zs: +List<S.Spot>
  for +o: En.Ore
  for +f: B.From
  for +near: +List<B.Way>
  for +ws: +List<B.Way>
  for +fits: S.Fits(t, S.kinds(zs), ps)
  for +mix: Mixed(near, ws)
  for +c: M.Yes(cover(ps, f, En.item(o), L.Smelters{}, S.kinds(zs), ws, rope))
  for +no: Mo.Nobody(near, ps, S.cells(b, zs), f, En.item(o))
  Fulls(o, zs, rope)

def fulls(rope, t, ps, b, zs, o, f, near, ws, fits, mix, c, no):
  match rope:
    case Nil{}:
      Unit{}
    case Con{+k, +r}:
      +c1 = {L.and_l(L.hits(L.Smelters{}, List.get(&2, S.Role, S.kinds(zs), k)) && some_way(ps, f, En.item(o), L.Smelters{}, k, ws), cover(ps, f, En.item(o), L.Smelters{}, S.kinds(zs), ws, r), c) : M.Yes(L.hits(L.Smelters{}, List.get(&2, S.Role, S.kinds(zs), k)) && some_way(ps, f, En.item(o), L.Smelters{}, k, ws))}
      (full_is(t, b, zs, o, k, meets(t, ps, b, zs, En.item(o), L.Smelters{}, k, fits, L.and_l(L.hits(L.Smelters{}, List.get(&2, S.Role, S.kinds(zs), k)), some_way(ps, f, En.item(o), L.Smelters{}, k, ws), c1),
          found_no(near, ws, ps, S.cells(b, zs), f, En.item(o), L.Smelters{}, k, S.valves_at(t, b, zs, ps, fits), mix, no, find(ws, ps, f, En.item(o), L.Smelters{}, k, L.and_r(L.hits(L.Smelters{}, List.get(&2, S.Role, S.kinds(zs), k)), some_way(ps, f, En.item(o), L.Smelters{}, k, ws), c1))))),
        fulls(r, t, ps, b, zs, o, f, near, ws, fits, mix, L.and_r(L.hits(L.Smelters{}, List.get(&2, S.Role, S.kinds(zs), k)) && some_way(ps, f, En.item(o), L.Smelters{}, k, ws), cover(ps, f, En.item(o), L.Smelters{}, S.kinds(zs), ws, r), c), no))

law jams:
  for rope: +List<Nat>
  for +t: M.Timing
  for +ps: +List<B.Part>
  for +b: N.Beat
  for +zs: +List<S.Spot>
  for +f: B.From
  for +near: +List<B.Way>
  for +ws: +List<B.Way>
  for +fits: S.Fits(t, S.kinds(zs), ps)
  for +mix: Mixed(near, ws)
  for +c: M.Yes(cover(ps, f, M.Silicon{}, L.Belts{}, S.kinds(zs), ws, rope))
  for +no: Mo.Nobody(near, ps, S.cells(b, zs), f, M.Silicon{})
  Jams(zs, rope)

def jams(rope, t, ps, b, zs, f, near, ws, fits, mix, c, no):
  match rope:
    case Nil{}:
      Unit{}
    case Con{+k, +r}:
      +c1 = {L.and_l(L.hits(L.Belts{}, List.get(&2, S.Role, S.kinds(zs), k)) && some_way(ps, f, M.Silicon{}, L.Belts{}, k, ws), cover(ps, f, M.Silicon{}, L.Belts{}, S.kinds(zs), ws, r), c) : M.Yes(L.hits(L.Belts{}, List.get(&2, S.Role, S.kinds(zs), k)) && some_way(ps, f, M.Silicon{}, L.Belts{}, k, ws))}
      (jam_is(t, b, zs, k, meets(t, ps, b, zs, M.Silicon{}, L.Belts{}, k, fits, L.and_l(L.hits(L.Belts{}, List.get(&2, S.Role, S.kinds(zs), k)), some_way(ps, f, M.Silicon{}, L.Belts{}, k, ws), c1),
          found_no(near, ws, ps, S.cells(b, zs), f, M.Silicon{}, L.Belts{}, k, S.valves_at(t, b, zs, ps, fits), mix, no, find(ws, ps, f, M.Silicon{}, L.Belts{}, k, L.and_r(L.hits(L.Belts{}, List.get(&2, S.Role, S.kinds(zs), k)), some_way(ps, f, M.Silicon{}, L.Belts{}, k, ws), c1))))),
        jams(r, t, ps, b, zs, f, near, ws, fits, mix, L.and_r(L.hits(L.Belts{}, List.get(&2, S.Role, S.kinds(zs), k)) && some_way(ps, f, M.Silicon{}, L.Belts{}, k, ws), cover(ps, f, M.Silicon{}, L.Belts{}, S.kinds(zs), ws, r), c), no))
