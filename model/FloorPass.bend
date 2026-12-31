import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorFine.bend as FF
import ./FloorFlow.bend as O
import ./FloorHand.bend as H
import ./FloorMade.bend as D
import ./FloorRoom.bend as R
import ./FloorSums.bend as U
import ./FloorTake.bend as K
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M

# As FloorFlow, for routers, junctions, bridges and phase conveyors.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# ---- An offer finds only what is offered ----

type Goods is Data:
  Store{held: +List<Nat>}
  Just{item: Nat}

def is_good(q: Goods, item: Nat) -> Bool:
  match q:
    case Store{held}:
      G.needed(G.nth0(held, item))
    case Just{i}:
      Nat.is_eq(item, i)

def all_good(items: +List<Nat>, +q: Goods) -> Bool:
  match items:
    case Nil{}:
      True{}
    case Con{i, r}:
      Bool.and(is_good(q, i), all_good(r, q))

def good_item(i: Maybe<&2, Nat>, +q: Goods) -> Bool:
  match i:
    case None{}:
      True{}
    case Some{j}:
      is_good(q, j)

def good_found(x: Maybe<&2, G.Found>, +q: Goods) -> Bool:
  match x:
    case None{}:
      True{}
    case Some{G.Found{n, to, dir, item}}:
      is_good(q, item)

def good_sent(x: Maybe<&2, G.Sent>, +q: Goods) -> Bool:
  match x:
    case None{}:
      True{}
    case Some{G.Sent{turn, item, v}}:
      is_good(q, item)

def items_of(o: G.Offer) -> +List<Nat>:
  match o:
    case G.Offer{items, open, skip}:
      items

def first_good(yes: Bool, +i: Nat, more: Unit -> Maybe<&2, Nat>, +q: Goods, y: Yes(is_good(q, i)), z: Yes(good_item(more(Unit{}), q))) -> Yes(good_item(G.first_taken(yes, i, more), q)):
  match yes:
    case True{}:
      y
    case False{}:
      z

def one_good(items: +List<Nat>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot, +q: Goods, +y: Yes(all_good(items, q))) -> Yes(good_item(G.wanted_one(items, parts, cells, f, to, dir), q)):
  match items:
    case Nil{}:
      {==}
    case Con{+i, +r}:
      first_good(G.accepts(3n, parts, cells, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), dir, f, i), i, u => G.wanted_one(r, parts, cells, f, to, dir), q,
        R.and_l(is_good(q, i), all_good(r, q), y), one_good(r, parts, cells, f, to, dir, q, R.and_r(is_good(q, i), all_good(r, q), y)))

def wants_if_good(yes: Bool, +items: +List<Nat>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot, +q: Goods, y: Yes(all_good(items, q))) -> Yes(good_item(G.wants_if(yes, items, parts, cells, f, to, dir), q)):
  match yes:
    case True{}:
      one_good(items, parts, cells, f, to, dir, q, y)
    case False{}:
      {==}

def wants_good(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, o: G.Offer, way: B.Way, +q: Goods, y: Yes(all_good(items_of(o), q))) -> Yes(good_item(G.wants(parts, cells, f, o, way), q)):
  match o way:
    case G.Offer{+items, +open, +skip} B.Way{+to, +dir}:
      wants_if_good(Bool.and(B.bit(open, dir), Bool.not(B.skipped(skip, to))), items, parts, cells, f, to, dir, q, y)

def due_good(now: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +way: B.Way, +q: Goods, y: Yes(all_good(items_of(o), q))) -> Yes(good_item(G.due(now, parts, cells, f, o, way), q)):
  match now:
    case True{}:
      wants_good(parts, cells, f, o, way, q, y)
    case False{}:
      {==}

def found_good(i: Maybe<&2, Nat>, way: B.Way, n: Nat, more: Unit -> Maybe<&2, G.Found>, +q: Goods, y: Yes(good_item(i, q)), z: Yes(good_found(more(Unit{}), q))) -> Yes(good_found(G.found(i, way, n, more), q)):
  match i way:
    case Some{j} B.Way{to, dir}:
      y
    case None{} way:
      z

def seek_good(ways: +List<B.Way>, +n: Nat, +turn: Nat, +late: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +q: Goods, +y: Yes(all_good(items_of(o), q))) -> Yes(good_found(G.seek(ways, n, turn, late, parts, cells, f, o), q)):
  match ways:
    case Nil{}:
      {==}
    case Con{+way, +r}:
      +now = {Bool.not(Bool.xor(Nat.is_le(turn, n), late)) : Bool}
      found_good(G.due(now, parts, cells, f, o, way), way, n, u => G.seek(r, 1n+n, turn, late, parts, cells, f, o), q, due_good(now, parts, cells, f, o, way, q, y), seek_good(r, 1n+n, turn, late, parts, cells, f, o, q, y))

def early_good(got: Maybe<&2, G.Found>, +ways: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +q: Goods, z: Yes(good_found(got, q)), +y: Yes(all_good(items_of(o), q))) -> Yes(good_found(G.or_early(got, ways, turn, parts, cells, f, o), q)):
  match got:
    case Some{x}:
      z
    case None{}:
      seek_good(ways, 0n, turn, False{}, parts, cells, f, o, q, y)

def scan_good(+ways: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +q: Goods, +y: Yes(all_good(items_of(o), q))) -> Yes(good_found(G.scan(ways, turn, parts, cells, f, o), q)):
  early_good(G.seek(ways, 0n, turn, True{}, parts, cells, f, o), ways, turn, parts, cells, f, o, q, seek_good(ways, 0n, turn, True{}, parts, cells, f, o, q, y), y)

def emit_good(got: Maybe<&2, G.Found>, +parts: +List<G.Part>, +t: B.Tick, +f: B.From, +w: G.Work, +q: Goods, z: Yes(good_found(got, q))) -> Yes(good_sent(G.emit(got, parts, t, f, w), q)):
  match got:
    case None{}:
      {==}
    case Some{G.Found{n, to, dir, item}}:
      z

# ---- What a store holds ----

def skip(k: Nat, h: +List<Nat>) -> +List<Nat>:
  match k h:
    case 0n h:
      h
    case 1n+p Nil{}:
      Nil{}
    case 1n+p Con{x, r}:
      skip(p, r)

def skip_nth(k: Nat, h: +List<Nat>) -> {G.nth0(h, k) == G.nth0(skip(k, h), 0n) : Nat}:
  match k h:
    case 0n h:
      {==}
    case 1n+p Nil{}:
      {==}
    case 1n+p Con{x, r}:
      skip_nth(p, r)

def rest(h: +List<Nat>) -> +List<Nat>:
  match h:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      r

def skip_rest(k: Nat, h: +List<Nat>) -> {skip(1n+k, h) == rest(skip(k, h)) : +List<Nat>}:
  match k h:
    case 0n Nil{}:
      {==}
    case 0n Con{x, r}:
      {==}
    case 1n+p Nil{}:
      {==}
    case 1n+p Con{x, r}:
      skip_rest(p, r)

def skip_next(+k: Nat, +h: +List<Nat>, +x: Nat, +r: +List<Nat>, e: {skip(k, h) == x <> r : +List<Nat>}) -> {skip(1n+k, h) == r : +List<Nat>}:
  Equal.trans(+List<Nat>, skip(1n+k, h), rest(skip(k, h)), r, skip_rest(k, h), Equal.cong(+List<Nat>, +List<Nat>, z => rest(z), skip(k, h), x <> r, e))

def skip_here(+k: Nat, +h: +List<Nat>, +x: Nat, +r: +List<Nat>, e: {skip(k, h) == x <> r : +List<Nat>}) -> {G.nth0(h, k) == x : Nat}:
  Equal.trans(Nat, G.nth0(h, k), G.nth0(skip(k, h), 0n), x, skip_nth(k, h), Equal.cong(+List<Nat>, Nat, z => G.nth0(z, 0n), skip(k, h), x <> r, e))

def or_good(yes: Bool, +now: Bool, +k: Nat, more: Unit -> Maybe<&2, Nat>, +q: Goods, y: Yes(yes) -> Yes(is_good(q, k)), z: Yes(good_item(more(Unit{}), q))) -> Yes(good_item(G.held_or(Bool.and(yes, now), k, more), q)):
  match yes now:
    case True{} True{}:
      y({==})
    case True{} False{}:
      z
    case False{} now:
      z

def next_good(h: +List<Nat>, +k: Nat, +start: Nat, +late: Bool, +all: +List<Nat>, +e: {skip(k, all) == h : +List<Nat>}) -> Yes(good_item(G.next_held(h, k, start, late), Store{all})):
  match h:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      or_good(G.needed(x), Bool.not(Bool.xor(Nat.is_le(start, k), late)), k, u => G.next_held(r, 1n+k, start, late), Store{all},
        z => %Equal.sym(Nat, G.nth0(all, k), x, skip_here(k, all, x, r, e)) : Yes(G.needed(_))
          z,
        next_good(r, 1n+k, start, late, all, skip_next(k, all, x, r, e)))

def before_good(got: Maybe<&2, Nat>, +h: +List<Nat>, +start: Nat, y: Yes(good_item(got, Store{h}))) -> Yes(good_item(G.or_before(got, h, start), Store{h})):
  match got:
    case Some{i}:
      y
    case None{}:
      next_good(h, 0n, start, False{}, h, {==})

# What was taken and what is left are no more than there was.
def fair(x: G.Taken, +k: FF.Orb, +h: +List<Nat>) -> Bool:
  match x:
    case G.Taken{item, held, take}:
      Nat.is_le(Nat.add(D.wts(k, item), D.in_store(k, held)), D.in_store(k, h))

def taken_fair(got: Maybe<&2, Nat>, +k: FF.Orb, +h: +List<Nat>, +take: Nat, y: Yes(good_item(got, Store{h}))) -> Yes(fair(G.taken_at(got, h, take), k, h)):
  match got:
    case None{}:
      A.le_refl(D.in_store(k, h))
    case Some{+i}:
      %A.add_comm(D.in_store(k, G.less_at(h, i)), D.wt(k, i)) : Le(_, D.in_store(k, h))
      K.less(k, h, i, y)

def next_fair(+k: FF.Orb, +take: Nat, +h: +List<Nat>) -> Yes(fair(G.take_next(take, h), k, h)):
  taken_fair(G.or_before(G.next_held(h, 0n, take, True{}), h, take), k, h, take, before_good(G.next_held(h, 0n, take, True{}), h, take, next_good(h, 0n, take, True{}, h, {==})))

def room_fair(+k: FF.Orb, room: Bool, +take: Nat, +h: +List<Nat>) -> Yes(fair(G.room_take(room, take, h), k, h)):
  match room:
    case True{}:
      next_fair(k, take, h)
    case False{}:
      A.le_refl(D.in_store(k, h))

def item_if_good(yes: Bool, +k: Nat, +r: +List<Nat>, +q: Goods, y: Yes(yes) -> Yes(is_good(q, k)), +z: Yes(all_good(r, q))) -> Yes(all_good(G.item_if(yes, k, r), q)):
  match yes:
    case True{}:
      R.and_i(is_good(q, k), all_good(r, q), y({==}), z)
    case False{}:
      z

def has_needed(n: Nat, y: Yes(B.has(n))) -> Yes(G.needed(n)):
  match n:
    case 0n:
      y
    case 1n+p:
      {==}

def items_good(h: +List<Nat>, +k: Nat, +all: +List<Nat>, +e: {skip(k, all) == h : +List<Nat>}) -> Yes(all_good(G.held_items(h, k), Store{all})):
  match h:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      item_if_good(B.has(x), k, G.held_items(r, 1n+k), Store{all},
        z => %Equal.sym(Nat, G.nth0(all, k), x, skip_here(k, all, x, r, e)) : Yes(G.needed(_))
          has_needed(x, z),
        items_good(r, 1n+k, all, skip_next(k, all, x, r, e)))

# ---- Routers ----

def hub_send_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, go: Bool, +i: Nat, +item: Nat, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +n: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(D.wt(D.orb(o), item), a))) ->
    O.Ok(G.hub_send(go, D.parts_of(D.crew(o)), t, i, item, from, gate, age, turns, n, to, dir, w), o, a):
  match go:
    case True{}:
      +v = {G.hand(3n, D.parts_of(D.crew(o)), t, Some{to}, List.get(&2, G.Part, D.parts_of(D.crew(o)), to), List.get(&2, G.Cell, G.cells_of(w), to), dir, B.plain(i), item, w) : G.Work}
      D.on(o, w, v, D.wt(D.orb(o), item), a, y, H.to_step(D.orb(o), D.crew(o), D.left_out(o), tm, t, to, dir, B.plain(i), item, w))
    case False{}:
      y

def hub_go_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, got: Maybe<&2, G.Found>, +i: Nat, +item: Nat, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(D.wt(D.orb(o), item), a))) -> O.Ok(G.hub_go(got, D.parts_of(D.crew(o)), t, i, item, from, gate, age, turns, w), o, a):
  match got:
    case None{}:
      y
    case Some{G.Found{+n, +to, +dir, it}}:
      hub_send_ok(o, tm, t, Bool.or(Nat.is_le(8n, age), Bool.not(G.slow(List.get(&2, G.Part, D.parts_of(D.crew(o)), to)))), i, item, from, gate, age, turns, n, to, dir, w, a, y)

def hub_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, held: Maybe<&2, Nat>, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +i: Nat, +near: +List<B.Way>, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(D.wts(D.orb(o), held), a))) -> O.Ok(G.hub(held, from, gate, age, turns, D.parts_of(D.crew(o)), t, i, near, w), o, a):
  match held:
    case None{}:
      y
    case Some{+it}:
      hub_go_ok(o, tm, t, G.scan(near, G.nth0(turns, it), D.parts_of(D.crew(o)), G.cells_of(w), B.plain(i), G.only(it, B.skip_if(gate, from))), i, it, from, gate, Nat.min(8n, 1n+age), turns, w, a, y)

# ---- Junctions ----

def OkP(x: G.Passed, +o: D.Box, +a: Nat) -> Data:
  match x:
    case G.Passed{q, +v}:
      D.Fits(o, v, Nat.add(D.in_queue(D.orb(o), q), a))

def easeP(x: G.Passed, +o: D.Box, +a: Nat, +c: Nat, y: OkP(x, o, a), +l: Le(c, a)) -> OkP(x, o, c):
  match x:
    case G.Passed{+q, +v}:
      D.shift(o, v, Nat.add(D.in_queue(D.orb(o), q), a), Nat.add(D.in_queue(D.orb(o), q), c), y, A.add_le_add_l(D.in_queue(D.orb(o), q), c, a, l))

def lane_go_ok(+o: D.Box, got: Maybe<&2, G.Work>, +item: Nat, +age: Nat, +q: +List<G.Parcel>, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(Nat.add(D.wt(D.orb(o), item), D.in_queue(D.orb(o), q)), a)), z: Yes(H.gone(D.orb(o), D.crew(o), D.left_out(o), got, w, D.wt(D.orb(o), item)))) -> OkP(G.lane_go(got, item, age, q, w), o, a):
  match got:
    case Some{+v}:
      O.pass(o, w, v, D.wt(D.orb(o), item), Nat.add(D.in_queue(D.orb(o), q), a), Nat.add(Nat.add(D.wt(D.orb(o), item), D.in_queue(D.orb(o), q)), a), y,
        U.plain([D.wt(D.orb(o), item), D.in_queue(D.orb(o), q), a], U.P{U.V{0n}, U.P{U.V{1n}, U.V{2n}}}, U.P{U.P{U.V{0n}, U.V{1n}}, U.V{2n}}, {==}), z)
    case None{}:
      y

def lane_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, q: +List<G.Parcel>, +wait: Nat, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(D.in_queue(D.orb(o), q), a))) -> OkP(G.lane(q, wait, D.parts_of(D.crew(o)), t, to, dir, f, w), o, a):
  match q:
    case Nil{}:
      y
    case Con{G.Parcel{+item, +age}, +r}:
      lane_go_ok(o, G.ripe_give(Nat.is_le(wait, age), D.parts_of(D.crew(o)), t, to, dir, f, item, w), item, age, r, w, a, y, H.ripe_step(D.orb(o), D.crew(o), D.left_out(o), tm, Nat.is_le(wait, age), t, to, dir, f, item, w))

def older_le(+k: FF.Orb, q: +List<G.Parcel>, +cap: Nat) -> Le(D.in_queue(k, G.older(q, cap)), D.in_queue(k, q)):
  match q:
    case Nil{}:
      {==}
    case Con{G.Parcel{+item, +age}, +r}:
      A.add_le_add_l(D.wt(k, item), D.in_queue(k, G.older(r, cap)), D.in_queue(k, r), older_le(k, r, cap))

def four_le(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +f: Nat, +g: Nat, +h: Nat, +x: Le(a, e), +y: Le(b, f), +z: Le(c, g), +w: Le(d, h)) -> Le(Nat.add(Nat.add(a, b), Nat.add(c, d)), Nat.add(Nat.add(e, f), Nat.add(g, h))):
  A.add_le_add(Nat.add(a, b), Nat.add(e, f), Nat.add(c, d), Nat.add(g, h), A.add_le_add(a, e, b, f, x, y), A.add_le_add(c, g, d, h, z, w))

def cross_s_ok(+o: D.Box, x: G.Passed, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +t: B.Tick, +a: Nat, y: OkP(x, o, Nat.add(D.in_queue(D.orb(o), e), Nat.add(D.in_queue(D.orb(o), n), Nat.add(D.in_queue(D.orb(o), w), a))))) -> O.Ok(G.cross_s(x, e, n, w, t), o, a):
  match x:
    case G.Passed{+s, +v}:
      +qe = {D.in_queue(D.orb(o), e) : Nat}
      +qn = {D.in_queue(D.orb(o), n) : Nat}
      +qw = {D.in_queue(D.orb(o), w) : Nat}
      +qs = {D.in_queue(D.orb(o), s) : Nat}
      +new = {D.mass(D.orb(o), G.Lanes{B.tock_of(t), G.older(e, 26n), G.older(n, 26n), G.older(w, 26n), G.older(s, 26n)}) : Nat}
      D.shift(o, v, Nat.add(qs, Nat.add(qe, Nat.add(qn, Nat.add(qw, a)))), Nat.add(new, a), y,
        U.by([qe, qn, qw, qs, a, new], U.P{U.V{5n}, U.V{4n}}, U.P{U.V{3n}, U.P{U.V{0n}, U.P{U.V{1n}, U.P{U.V{2n}, U.V{4n}}}}}, U.V{5n}, U.P{U.P{U.V{0n}, U.V{1n}}, U.P{U.V{2n}, U.V{3n}}}, {==},
          four_le(D.in_queue(D.orb(o), G.older(e, 26n)), D.in_queue(D.orb(o), G.older(n, 26n)), D.in_queue(D.orb(o), G.older(w, 26n)), D.in_queue(D.orb(o), G.older(s, 26n)), qe, qn, qw, qs,
            older_le(D.orb(o), e, 26n), older_le(D.orb(o), n, 26n), older_le(D.orb(o), w, 26n), older_le(D.orb(o), s, 26n))))

def cross_w_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, x: G.Passed, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +s: +List<G.Parcel>, +i: Nat, +near: B.Four, +a: Nat, y: OkP(x, o, Nat.add(D.in_queue(D.orb(o), e), Nat.add(D.in_queue(D.orb(o), n), Nat.add(D.in_queue(D.orb(o), s), a))))) -> O.Ok(G.cross_w(x, e, n, s, D.parts_of(D.crew(o)), t, i, near), o, a):
  match x:
    case G.Passed{+w, +v}:
      cross_s_ok(o, G.lane(s, 26n, D.parts_of(D.crew(o)), t, B.pick4(near, Game.South{}), Game.South{}, B.plain(i), v), e, n, w, t, a,
        lane_ok(o, tm, t, s, 26n, B.pick4(near, Game.South{}), Game.South{}, B.plain(i), v, Nat.add(D.in_queue(D.orb(o), e), Nat.add(D.in_queue(D.orb(o), n), Nat.add(D.in_queue(D.orb(o), w), a))),
          D.shift(o, v, Nat.add(D.in_queue(D.orb(o), w), Nat.add(D.in_queue(D.orb(o), e), Nat.add(D.in_queue(D.orb(o), n), Nat.add(D.in_queue(D.orb(o), s), a)))), Nat.add(D.in_queue(D.orb(o), s), Nat.add(D.in_queue(D.orb(o), e), Nat.add(D.in_queue(D.orb(o), n), Nat.add(D.in_queue(D.orb(o), w), a)))), y,
            U.plain([D.in_queue(D.orb(o), w), D.in_queue(D.orb(o), e), D.in_queue(D.orb(o), n), D.in_queue(D.orb(o), s), a], U.P{U.V{3n}, U.P{U.V{1n}, U.P{U.V{2n}, U.P{U.V{0n}, U.V{4n}}}}}, U.P{U.V{0n}, U.P{U.V{1n}, U.P{U.V{2n}, U.P{U.V{3n}, U.V{4n}}}}}, {==}))))

def cross_n_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, x: G.Passed, +e: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +i: Nat, +near: B.Four, +a: Nat, y: OkP(x, o, Nat.add(D.in_queue(D.orb(o), e), Nat.add(D.in_queue(D.orb(o), w), Nat.add(D.in_queue(D.orb(o), s), a))))) -> O.Ok(G.cross_n(x, e, w, s, D.parts_of(D.crew(o)), t, i, near), o, a):
  match x:
    case G.Passed{+n, +v}:
      cross_w_ok(o, tm, t, G.lane(w, 26n, D.parts_of(D.crew(o)), t, B.pick4(near, Game.West{}), Game.West{}, B.plain(i), v), e, n, s, i, near, a,
        lane_ok(o, tm, t, w, 26n, B.pick4(near, Game.West{}), Game.West{}, B.plain(i), v, Nat.add(D.in_queue(D.orb(o), e), Nat.add(D.in_queue(D.orb(o), n), Nat.add(D.in_queue(D.orb(o), s), a))),
          D.shift(o, v, Nat.add(D.in_queue(D.orb(o), n), Nat.add(D.in_queue(D.orb(o), e), Nat.add(D.in_queue(D.orb(o), w), Nat.add(D.in_queue(D.orb(o), s), a)))), Nat.add(D.in_queue(D.orb(o), w), Nat.add(D.in_queue(D.orb(o), e), Nat.add(D.in_queue(D.orb(o), n), Nat.add(D.in_queue(D.orb(o), s), a)))), y,
            U.plain([D.in_queue(D.orb(o), n), D.in_queue(D.orb(o), e), D.in_queue(D.orb(o), w), D.in_queue(D.orb(o), s), a], U.P{U.V{2n}, U.P{U.V{1n}, U.P{U.V{0n}, U.P{U.V{3n}, U.V{4n}}}}}, U.P{U.V{0n}, U.P{U.V{1n}, U.P{U.V{2n}, U.P{U.V{3n}, U.V{4n}}}}}, {==}))))

def cross_e_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, x: G.Passed, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +i: Nat, +near: B.Four, +a: Nat, y: OkP(x, o, Nat.add(D.in_queue(D.orb(o), n), Nat.add(D.in_queue(D.orb(o), w), Nat.add(D.in_queue(D.orb(o), s), a))))) -> O.Ok(G.cross_e(x, n, w, s, D.parts_of(D.crew(o)), t, i, near), o, a):
  match x:
    case G.Passed{+e, +v}:
      cross_n_ok(o, tm, t, G.lane(n, 26n, D.parts_of(D.crew(o)), t, B.pick4(near, Game.North{}), Game.North{}, B.plain(i), v), e, w, s, i, near, a,
        lane_ok(o, tm, t, n, 26n, B.pick4(near, Game.North{}), Game.North{}, B.plain(i), v, Nat.add(D.in_queue(D.orb(o), e), Nat.add(D.in_queue(D.orb(o), w), Nat.add(D.in_queue(D.orb(o), s), a))),
          D.shift(o, v, Nat.add(D.in_queue(D.orb(o), e), Nat.add(D.in_queue(D.orb(o), n), Nat.add(D.in_queue(D.orb(o), w), Nat.add(D.in_queue(D.orb(o), s), a)))), Nat.add(D.in_queue(D.orb(o), n), Nat.add(D.in_queue(D.orb(o), e), Nat.add(D.in_queue(D.orb(o), w), Nat.add(D.in_queue(D.orb(o), s), a)))), y,
            U.plain([D.in_queue(D.orb(o), e), D.in_queue(D.orb(o), n), D.in_queue(D.orb(o), w), D.in_queue(D.orb(o), s), a], U.P{U.V{1n}, U.P{U.V{0n}, U.P{U.V{2n}, U.P{U.V{3n}, U.V{4n}}}}}, U.P{U.V{0n}, U.P{U.V{1n}, U.P{U.V{2n}, U.P{U.V{3n}, U.V{4n}}}}}, {==}))))

def cross_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, +sn: Bool, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +i: Nat, +near: B.Four, +v: G.Work, +a: Nat, y: D.Fits(o, v, Nat.add(D.mass(D.orb(o), G.Lanes{sn, e, n, w, s}), a))) -> O.Ok(G.cross(e, n, w, s, D.parts_of(D.crew(o)), t, i, near, v), o, a):
  cross_e_ok(o, tm, t, G.lane(e, 26n, D.parts_of(D.crew(o)), t, B.pick4(near, Game.East{}), Game.East{}, B.plain(i), v), n, w, s, i, near, a,
    lane_ok(o, tm, t, e, 26n, B.pick4(near, Game.East{}), Game.East{}, B.plain(i), v, Nat.add(D.in_queue(D.orb(o), n), Nat.add(D.in_queue(D.orb(o), w), Nat.add(D.in_queue(D.orb(o), s), a))),
      D.shift(o, v, Nat.add(D.mass(D.orb(o), G.Lanes{sn, e, n, w, s}), a), Nat.add(D.in_queue(D.orb(o), e), Nat.add(D.in_queue(D.orb(o), n), Nat.add(D.in_queue(D.orb(o), w), Nat.add(D.in_queue(D.orb(o), s), a)))), y,
        U.plain([D.in_queue(D.orb(o), e), D.in_queue(D.orb(o), n), D.in_queue(D.orb(o), w), D.in_queue(D.orb(o), s), a], U.P{U.V{0n}, U.P{U.V{1n}, U.P{U.V{2n}, U.P{U.V{3n}, U.V{4n}}}}}, U.P{U.P{U.P{U.V{0n}, U.V{1n}}, U.P{U.V{2n}, U.V{3n}}}, U.V{4n}}, {==}))))

# ---- Bridges ----

def out_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, beat: Bool, +q: +List<G.Parcel>, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(D.in_queue(D.orb(o), q), a))) -> OkP(G.bridge_out(beat, q, D.parts_of(D.crew(o)), t, i, to, dir, w), o, a):
  match beat:
    case True{}:
      lane_ok(o, tm, t, q, 74n, Some{to}, dir, B.linked(i), w, a, y)
    case False{}:
      y

def done_ok(+o: D.Box, x: G.Passed, +held: +List<Nat>, +take: Nat, +turn: Nat, +a: Nat, y: OkP(x, o, Nat.add(D.in_store(D.orb(o), held), a))) -> O.Ok(G.bridge_done(x, held, take, turn), o, a):
  match x:
    case G.Passed{+q, +v}:
      D.shift(o, v, Nat.add(D.in_queue(D.orb(o), q), Nat.add(D.in_store(D.orb(o), held), a)), Nat.add(Nat.add(D.in_store(D.orb(o), held), D.in_queue(D.orb(o), q)), a), y,
        U.plain([D.in_queue(D.orb(o), q), D.in_store(D.orb(o), held), a], U.P{U.P{U.V{1n}, U.V{0n}}, U.V{2n}}, U.P{U.V{0n}, U.P{U.V{1n}, U.V{2n}}}, {==}))

def pushed_le(+k: FF.Orb, item: Maybe<&2, Nat>, +q: +List<G.Parcel>) -> Le(D.in_queue(k, G.pushed(item, q)), Nat.add(D.in_queue(k, q), D.wts(k, item))):
  match item:
    case Some{+i}:
      K.queue_app(k, q, i, 0n)
    case None{}:
      A.le_add_r(D.in_queue(k, q), 0n)

def bridge_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, tk: G.Taken, +buffer: +List<G.Parcel>, +turn: Nat, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +h: +List<Nat>, +a: Nat, y: D.Fits(o, w, Nat.add(Nat.add(D.in_store(D.orb(o), h), D.in_queue(D.orb(o), buffer)), a)), +z: Yes(fair(tk, D.orb(o), h))) ->
    O.Ok(G.bridge(tk, buffer, turn, D.parts_of(D.crew(o)), t, i, to, dir, w), o, a):
  match tk:
    case G.Taken{+item, +held, +take}:
      +q = {G.pushed(item, buffer) : +List<G.Parcel>}
      +xs = {[D.in_store(D.orb(o), h), D.in_queue(D.orb(o), buffer), a, D.wts(D.orb(o), item), D.in_store(D.orb(o), held), D.in_queue(D.orb(o), q)] : +List<Nat>}
      done_ok(o, G.bridge_out(B.beat_of(t), q, D.parts_of(D.crew(o)), t, i, to, dir, w), held, take, turn, a,
        out_ok(o, tm, t, B.beat_of(t), q, i, to, dir, w, Nat.add(D.in_store(D.orb(o), held), a),
          D.shift(o, w, Nat.add(Nat.add(D.in_store(D.orb(o), h), D.in_queue(D.orb(o), buffer)), a), Nat.add(D.in_queue(D.orb(o), q), Nat.add(D.in_store(D.orb(o), held), a)), y,
            A.le_trans(Nat.add(D.in_queue(D.orb(o), q), Nat.add(D.in_store(D.orb(o), held), a)), Nat.add(Nat.add(D.in_queue(D.orb(o), buffer), D.wts(D.orb(o), item)), Nat.add(D.in_store(D.orb(o), held), a)), Nat.add(Nat.add(D.in_store(D.orb(o), h), D.in_queue(D.orb(o), buffer)), a),
              A.add_le_add_r(D.in_queue(D.orb(o), q), Nat.add(D.in_queue(D.orb(o), buffer), D.wts(D.orb(o), item)), Nat.add(D.in_store(D.orb(o), held), a), pushed_le(D.orb(o), item, buffer)),
              U.by(xs, U.P{U.P{U.V{1n}, U.V{3n}}, U.P{U.V{4n}, U.V{2n}}}, U.P{U.P{U.V{0n}, U.V{1n}}, U.V{2n}}, U.P{U.V{3n}, U.V{4n}}, U.V{0n}, {==}, z)))))

def back_ok(+o: D.Box, got: Maybe<&2, G.Work>, +it: Nat, +held: +List<Nat>, +take: Nat, +turn: Nat, +ct: Nat, +w: G.Work, +h: +List<Nat>, +a: Nat, y: D.Fits(o, w, Nat.add(D.in_store(D.orb(o), h), a)), z: Yes(H.gone(D.orb(o), D.crew(o), D.left_out(o), got, w, D.wt(D.orb(o), it))),
  +l: Le(Nat.add(D.wt(D.orb(o), it), D.in_store(D.orb(o), held)), D.in_store(D.orb(o), h))) -> O.Ok(G.phase_back(got, it, held, take, turn, ct, w), o, a):
  match got:
    case Some{+v}:
      O.pass(o, w, v, D.wt(D.orb(o), it), Nat.add(Nat.add(D.in_store(D.orb(o), held), 0n), a), Nat.add(D.in_store(D.orb(o), h), a), y,
        U.by([D.wt(D.orb(o), it), D.in_store(D.orb(o), held), D.in_store(D.orb(o), h), a], U.P{U.V{0n}, U.P{U.P{U.V{1n}, U.O{}}, U.V{3n}}}, U.P{U.V{2n}, U.V{3n}}, U.P{U.V{0n}, U.V{1n}}, U.V{2n}, {==}, l), z)
    case None{}:
      +m = {D.in_store(D.orb(o), G.more_at(held, it)) : Nat}
      D.shift(o, w, Nat.add(D.in_store(D.orb(o), h), a), Nat.add(Nat.add(m, 0n), a), y,
        U.by([m, D.in_store(D.orb(o), h), a], U.P{U.P{U.V{0n}, U.O{}}, U.V{2n}}, U.P{U.V{1n}, U.V{2n}}, U.V{0n}, U.V{1n}, {==},
          A.le_trans(m, Nat.add(D.in_store(D.orb(o), held), D.wt(D.orb(o), it)), D.in_store(D.orb(o), h), K.more(D.orb(o), held, it),
            (%A.add_comm(D.wt(D.orb(o), it), D.in_store(D.orb(o), held)) : Le(_, D.in_store(D.orb(o), h)); l))))

def phase_sent_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, tk: G.Taken, +ct: Nat, +turn: Nat, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +h: +List<Nat>, +a: Nat, y: D.Fits(o, w, Nat.add(D.in_store(D.orb(o), h), a)), +z: Yes(fair(tk, D.orb(o), h))) -> O.Ok(G.phase_sent(tk, ct, turn, D.parts_of(D.crew(o)), t, i, to, dir, w), o, a):
  match tk:
    case G.Taken{None{}, +held, +take}:
      D.shift(o, w, Nat.add(D.in_store(D.orb(o), h), a), Nat.add(Nat.add(D.in_store(D.orb(o), held), 0n), a), y,
        U.by([D.in_store(D.orb(o), held), D.in_store(D.orb(o), h), a], U.P{U.P{U.V{0n}, U.O{}}, U.V{2n}}, U.P{U.V{1n}, U.V{2n}}, U.V{0n}, U.V{1n}, {==}, z))
    case G.Taken{Some{+it}, +held, +take}:
      back_ok(o, G.give(D.parts_of(D.crew(o)), t, Some{to}, dir, B.linked(i), it, w), it, held, take, turn, ct, w, h, a, y, H.give_step(D.orb(o), D.crew(o), D.left_out(o), tm, t, Some{to}, dir, B.linked(i), it, w), z)

def phase_go_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, now: Bool, +ct: Nat, +take: Nat, +held: +List<Nat>, +turn: Nat, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(D.in_store(D.orb(o), held), a))) -> O.Ok(G.phase_go(now, ct, take, held, turn, D.parts_of(D.crew(o)), t, i, to, dir, w), o, a):
  match now:
    case False{}:
      D.shift(o, w, Nat.add(D.in_store(D.orb(o), held), a), Nat.add(Nat.add(D.in_store(D.orb(o), held), 0n), a), y, U.plain([D.in_store(D.orb(o), held), a], U.P{U.P{U.V{0n}, U.O{}}, U.V{1n}}, U.P{U.V{0n}, U.V{1n}}, {==}))
    case True{}:
      phase_sent_ok(o, tm, t, G.take_next(take, held), Nat.sub(ct, 2n), turn, i, to, dir, w, held, a, y, next_fair(D.orb(o), take, held))

def out_go_ok(+o: D.Box, x: Maybe<&2, G.Sent>, +held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +ct: Nat, +had: Bool, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(Nat.add(D.in_store(D.orb(o), held), D.in_queue(D.orb(o), buffer)), a)), z: Yes(H.off_to(D.orb(o), D.crew(o), D.left_out(o), x, w)), n: Yes(good_sent(x, Store{held}))) ->
    O.Ok(G.out_go(x, held, take, turn, buffer, ct, w), o, a):
  match x:
    case None{}:
      y
    case Some{G.Sent{j, +item, +v}}:
      +s2 = {D.in_store(D.orb(o), G.less_at(held, item)) : Nat}
      O.pass(o, w, v, D.wt(D.orb(o), item), Nat.add(Nat.add(s2, D.in_queue(D.orb(o), buffer)), a), Nat.add(Nat.add(D.in_store(D.orb(o), held), D.in_queue(D.orb(o), buffer)), a), y,
        U.by([D.wt(D.orb(o), item), s2, D.in_store(D.orb(o), held), D.in_queue(D.orb(o), buffer), a], U.P{U.V{0n}, U.P{U.P{U.V{1n}, U.V{3n}}, U.V{4n}}}, U.P{U.P{U.V{2n}, U.V{3n}}, U.V{4n}}, U.P{U.V{1n}, U.V{0n}}, U.V{2n}, {==}, K.less(D.orb(o), held, item, n)), z)

def hand_out_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, +held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +ct: Nat, +had: Bool, +i: Nat, +open: B.Sides, +near: +List<B.Way>, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(Nat.add(D.in_store(D.orb(o), held), D.in_queue(D.orb(o), buffer)), a))) ->
    O.Ok(G.hand_out(held, take, turn, buffer, ct, D.parts_of(D.crew(o)), t, i, open, near, w), o, a):
  +of = {G.Offer{G.held_items(held, 0n), open, None{}} : G.Offer}
  +got = {G.scan(near, turn, D.parts_of(D.crew(o)), G.cells_of(w), B.plain(i), of) : Maybe<&2, G.Found>}
  out_go_ok(o, G.emit(got, D.parts_of(D.crew(o)), t, B.plain(i), w), held, take, turn, buffer, ct, had, w, a, y, H.emit_step(D.orb(o), D.crew(o), D.left_out(o), tm, got, t, B.plain(i), w),
    emit_good(got, D.parts_of(D.crew(o)), t, B.plain(i), w, Store{held}, scan_good(near, turn, D.parts_of(D.crew(o)), G.cells_of(w), B.plain(i), of, Store{held}, items_good(held, 0n, held, {==}))))

def span_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +ct: Nat, +had: Bool, +i: Nat, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(Nat.add(D.in_store(D.orb(o), held), D.in_queue(D.orb(o), buffer)), a))) ->
    O.Ok(G.span(to, phase, powered, open, near, held, take, turn, buffer, ct, had, D.parts_of(D.crew(o)), t, i, w), o, a):
  match to phase:
    case None{} phase:
      hand_out_ok(o, tm, t, held, take, turn, buffer, ct, had, i, open, near, w, a, y)
    case Some{B.Way{+j, +d}} False{}:
      bridge_ok(o, tm, t, G.room_take(Nat.is_lt(G.qlen(buffer), 14n), take, held), G.older(buffer, 74n), turn, i, j, d, w, held, a,
        D.shift(o, w, Nat.add(Nat.add(D.in_store(D.orb(o), held), D.in_queue(D.orb(o), buffer)), a), Nat.add(Nat.add(D.in_store(D.orb(o), held), D.in_queue(D.orb(o), G.older(buffer, 74n))), a), y,
          U.by([D.in_store(D.orb(o), held), D.in_queue(D.orb(o), buffer), a, D.in_queue(D.orb(o), G.older(buffer, 74n))], U.P{U.P{U.V{0n}, U.V{3n}}, U.V{2n}}, U.P{U.P{U.V{0n}, U.V{1n}}, U.V{2n}}, U.V{3n}, U.V{1n}, {==}, older_le(D.orb(o), buffer, 74n))),
        room_fair(D.orb(o), Nat.is_lt(G.qlen(buffer), 14n), take, held))
    case Some{B.Way{+j, +d}} True{}:
      +c = {Nat.add(ct, M.ones(Bool.and(B.warm_of(t), Bool.and(powered, had)))) : Nat}
      phase_go_ok(o, tm, t, Nat.is_le(2n, c), c, take, held, turn, i, j, d, w, a,
        D.shift(o, w, Nat.add(Nat.add(D.in_store(D.orb(o), held), D.in_queue(D.orb(o), buffer)), a), Nat.add(D.in_store(D.orb(o), held), a), y,
          U.plain([D.in_store(D.orb(o), held), D.in_queue(D.orb(o), buffer), a], U.P{U.V{0n}, U.V{2n}}, U.P{U.P{U.V{0n}, U.V{1n}}, U.V{2n}}, {==})))
