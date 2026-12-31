import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorKind.bend as KD
import ./FloorRoom.bend as R
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./AnySupply.bend as S

# A carrying block that no item reaches, and the two machines beside it that only it
# could feed (GenBlocks). Such a zone k has the block's place, those of the machines,
# and of the blocks outside beside it. g: the item that all machines of the print make.
#
# good: the block and the two machines hold nothing at all, and no unloader elsewhere
# has one of the three among its partners. `run_good` and `pour_good` prove that a tick
# keeps this true if no block outside the zone hands to it. Other machines may stand
# beside the two: whatever they offer is the product, which a machine refuses.
#
# Written by explore/pulver/proof/dry.py from FloorStill (claude/bend2-floor 16ff6b50),
# which has the same for one machine that nothing hands to.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- Parts that leave the zone alone ----

type Zone is Data:
  Zone{hub: Nat, left: Nat, right: Nat, beside: +List<Nat>}

def hub_of(k: Zone) -> Nat:
  match k:
    case Zone{h, p, q, bs}:
      h

def left_of(k: Zone) -> Nat:
  match k:
    case Zone{h, p, q, bs}:
      p

def right_of(k: Zone) -> Nat:
  match k:
    case Zone{h, p, q, bs}:
      q

def beside_of(k: Zone) -> +List<Nat>:
  match k:
    case Zone{h, p, q, bs}:
      bs

def off_hub(+k: Zone, m: Maybe<&2, Nat>) -> Bool:
  Bool.not(B.is_place(m, hub_of(k)))

def off_two(+k: Zone, +m: Maybe<&2, Nat>) -> Bool:
  Bool.and(Bool.not(B.is_place(m, left_of(k))), Bool.not(B.is_place(m, right_of(k))))

def off(+k: Zone, +m: Maybe<&2, Nat>) -> Bool:
  Bool.and(off_two(k, m), off_hub(k, m))

def off_ways(ws: +List<B.Way>, +k: Zone) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{B.Way{to, dir}, r}:
      Bool.and(off(k, Some{to}), off_ways(r, k))

def off_hubs(ws: +List<B.Way>, +k: Zone) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{B.Way{to, dir}, r}:
      Bool.and(off_hub(k, Some{to}), off_hubs(r, k))

def off_four(f: B.Four, +k: Zone) -> Bool:
  match f:
    case B.Four{e, n, w, s}:
      Bool.and(Bool.and(off(k, e), off(k, n)), Bool.and(off(k, w), off(k, s)))

def off_link(to: Maybe<&2, B.Way>, near: +List<B.Way>, +k: Zone) -> Bool:
  match to:
    case None{}:
      off_ways(near, k)
    case Some{B.Way{j, dir}}:
      off(k, Some{j})

def avoids(p: G.Part, +k: Zone) -> Bool:
  match p:
    case G.Track{speed, armored, rot, front, aligned}:
      off(k, front)
    case G.Oven{powered, late, gain, full, near}:
      off_hubs(near, k)
    case G.Hub{near}:
      off_ways(near, k)
    case G.Cross{near}:
      off_four(near, k)
    case G.Gate{kind, item, near}:
      off_four(near, k)
    case G.Span{phase, powered, to, open, near}:
      off_link(to, near, k)
    case G.Stack{dock, front, near}:
      Bool.and(off(k, front), off_ways(near, k))
    case o:
      True{}

def avoids_at(p: Maybe<&2, G.Part>, +k: Zone) -> Bool:
  match p:
    case None{}:
      True{}
    case Some{q}:
      avoids(q, k)

# The part p at i is of the zone or leaves it alone.
def at(+i: Maybe<&2, Nat>, p: Maybe<&2, G.Part>, +k: Zone) -> Bool:
  Bool.or(Bool.not(off(k, i)), avoids_at(p, k))

def lone_from(ps: +List<G.Part>, +j: Nat, +k: Zone) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, r}:
      Bool.and(at(Some{j}, Some{p}, k), lone_from(r, 1n+j, k))

def lone(+ps: +List<G.Part>, +k: Zone) -> Bool:
  lone_from(ps, 0n, k)

def off_feeds(fs: +List<G.Feed>, +k: Zone) -> Bool:
  match fs:
    case Nil{}:
      True{}
    case Con{G.Feed{entry, dir, back, item, rate}, r}:
      Bool.and(off(k, entry), off_feeds(r, k))

# ---- Cells ----

def off_partners(ps: +List<B.Partner>, +k: Zone) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{B.Partner{to, dir, used}, r}:
      Bool.and(off(k, Some{to}), off_partners(r, k))

def listed(xs: +List<Nat>, +i: Nat) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{x, r}:
      Bool.or(Nat.is_eq(i, x), listed(r, i))

# A place that has nothing to give: a machine of the zone or a block beside the hub.
def poor(+k: Zone, +to: Nat) -> Bool:
  Bool.or(Bool.not(off_two(k, Some{to})), listed(beside_of(k), to))

def poor_partners(ps: +List<B.Partner>, +k: Zone) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{B.Partner{to, dir, used}, r}:
      Bool.and(poor(k, to), poor_partners(r, k))

def fine(+i: Maybe<&2, Nat>, c: G.Cell, +k: Zone, +g: Nat) -> Bool:
  match c:
    case G.Craft{m, held, p, turn}:
      Nat.is_eq(G.makes_of(m), g)
    case G.Lift{timer, last, ps}:
      Bool.or(Bool.not(off_hub(k, i)), off_partners(ps, k))
    case o:
      True{}

def all_fine(cs: +List<G.Cell>, +j: Nat, +k: Zone, +g: Nat) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{c, r}:
      Bool.and(fine(Some{j}, c, k, g), all_fine(r, 1n+j, k, g))

# The craft hasn't begun, and a full step from there would show.
def unmoved(m: G.Maker, p: U32) -> Bool:
  match m:
    case +m:
      Bool.and(U32.is_eq(p, 0), Bool.not(U32.is_eq(0, L.paced(G.gain_of(m), G.whole_of(m), 0))))

def zero(held: +List<Nat>) -> Bool:
  match held:
    case Nil{}:
      True{}
    case Con{h, r}:
      Bool.and(Nat.is_eq(h, 0n), zero(r))

# A machine of the zone: empty, and it refuses the product.
def idle(c: G.Cell, +g: Nat) -> Bool:
  match c:
    case G.Craft{+m, +held, p, turn}:
      Bool.and(zero(held), Bool.and(Bool.and(Bool.not(G.needed(G.nth0(G.needs_of(m), g))), Bool.not(G.affords(held, G.needs_of(m)))), unmoved(m, p)))
    case o:
      False{}

def no_load(l: G.Load) -> Bool:
  match l:
    case G.Empty{}:
      True{}
    case o:
      False{}

def no_item(h: Maybe<&2, Nat>) -> Bool:
  match h:
    case None{}:
      True{}
    case Some{i}:
      False{}

def no_parcel(q: +List<G.Parcel>) -> Bool:
  match q:
    case Nil{}:
      True{}
    case Con{x, r}:
      False{}

# The hub's cell: empty.
def blank(c: G.Cell, +k: Zone) -> Bool:
  match c:
    case G.Belt{load, low, nap}:
      no_load(load)
    case G.Craft{m, held, p, turn}:
      False{}
    case G.Held{held, from, gate, age, turns}:
      no_item(held)
    case G.Lanes{seen, e, n, w, s}:
      Bool.and(Bool.and(no_parcel(e), no_parcel(n)), Bool.and(no_parcel(w), no_parcel(s)))
    case G.Stock{held, take, turn, buffer, count, had}:
      Bool.and(zero(held), no_parcel(buffer))
    case G.Flips{e, n, w, s}:
      True{}
    case G.Lift{timer, last, ps}:
      poor_partners(ps, k)
    case G.Tray{last, count, full, cool, warm, turn}:
      Bool.and(Nat.is_eq(count, 0n), Bool.not(full))
    case G.Still{}:
      True{}

def idle_at(c: Maybe<&2, G.Cell>, +g: Nat) -> Bool:
  match c:
    case None{}:
      False{}
    case Some{d}:
      idle(d, g)

def blank_at(c: Maybe<&2, G.Cell>, +k: Zone) -> Bool:
  match c:
    case None{}:
      False{}
    case Some{d}:
      blank(d, k)

def good(+cs: +List<G.Cell>, +k: Zone, +g: Nat) -> Bool:
  Bool.and(all_fine(cs, 0n, k, g), Bool.and(blank_at(List.get(&2, G.Cell, cs, hub_of(k)), k),
    Bool.and(idle_at(List.get(&2, G.Cell, cs, left_of(k)), g), idle_at(List.get(&2, G.Cell, cs, right_of(k)), g))))

def Fit(+w: G.Work, +k: Zone, +g: Nat) -> Data:
  Yes(good(G.cells_of(w), k, g))

# A cell that may stand at place i.
def own(+i: Maybe<&2, Nat>, +c: G.Cell, +k: Zone, +g: Nat) -> Bool:
  Bool.and(Bool.or(Bool.not(B.is_place(i, hub_of(k))), blank(c, k)),
    Bool.and(Bool.or(Bool.not(B.is_place(i, left_of(k))), idle(c, g)), Bool.or(Bool.not(B.is_place(i, right_of(k))), idle(c, g))))

def fits(+i: Maybe<&2, Nat>, +c: G.Cell, +k: Zone, +g: Nat) -> Bool:
  Bool.and(fine(i, c, k, g), own(i, c, k, g))

def fits_at(+i: Maybe<&2, Nat>, c: Maybe<&2, G.Cell>, +k: Zone, +g: Nat) -> Bool:
  match c:
    case None{}:
      True{}
    case Some{+d}:
      fits(i, d, k, g)

# ---- Small facts ----

def off_eq(+i: Nat, +k: Nat, +y: Yes(Nat.is_eq(i, k))) -> {k == i : Nat}:
  Equal.sym(Nat, i, k, A.eq_of_is_eq(i, k, y))

# n: the place i counted from j on.
def lone_go(ps: +List<G.Part>, i: Nat, +j: Nat, +n: Nat, +k: Zone, +s: {Nat.add(i, j) == n : Nat}, +y: Yes(lone_from(ps, j, k))) -> Yes(at(Some{n}, List.get(&2, G.Part, ps, i), k)):
  match ps i:
    case Nil{} i:
      T.or_r(Bool.not(off(k, Some{n})), True{}, {==})
    case Con{+p, +r} 0n:
      %s : Yes(at(Some{_}, Some{p}, k))
      R.and_l(at(Some{j}, Some{p}, k), lone_from(r, 1n+j, k), y)
    case Con{+p, +r} 1n++i2:
      lone_go(r, i2, 1n+j, n, k, Equal.trans(Nat, Nat.add(i2, 1n+j), 1n+Nat.add(i2, j), n, A.add_succ(i2, j), s), R.and_r(at(Some{j}, Some{p}, k), lone_from(r, 1n+j, k), y))

def lone_at(+ps: +List<G.Part>, +i: Nat, +k: Zone, +y: Yes(lone(ps, k))) -> Yes(at(Some{i}, List.get(&2, G.Part, ps, i), k)):
  lone_go(ps, i, 0n, i, k, A.add_zero(i), y)

def lone_part(+ps: +List<G.Part>, i: Maybe<&2, Nat>, +k: Zone, +y: Yes(lone(ps, k))) -> Yes(at(i, G.part_at(ps, i), k)):
  match i:
    case None{}:
      {==}
    case Some{+j}:
      lone_at(ps, j, k, y)

def cell_or(m: Maybe<&2, G.Cell>, a: G.Cell) -> G.Cell:
  match m:
    case None{}:
      a
    case Some{c}:
      c

def has_cell(m: Maybe<&2, G.Cell>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{c}:
      True{}

def some_cell(+a: G.Cell, +b: G.Cell, e: {Some{a} == Some{b} : Maybe<&2, G.Cell>}) -> {a == b : G.Cell}:
  Equal.cong(Maybe<&2, G.Cell>, G.Cell, m => cell_or(m, a), Some{a}, Some{b}, e)

def fine_go(cs: +List<G.Cell>, i: Nat, +j: Nat, +n: Nat, +k: Zone, +g: Nat, +s: {Nat.add(i, j) == n : Nat}, +c: G.Cell, +e: {List.get(&2, G.Cell, cs, i) == Some{c} : Maybe<&2, G.Cell>}, +y: Yes(all_fine(cs, j, k, g))) -> Yes(fine(Some{n}, c, k, g)):
  match cs i:
    case Nil{} i:
      Empty.absurd(Yes(fine(Some{n}, c, k, g)), M.clash(Equal.cong(Maybe<&2, G.Cell>, Bool, m => has_cell(m), None{}, Some{c}, e)))
    case Con{+d, +r} 0n:
      %some_cell(d, c, e) : Yes(fine(Some{n}, _, k, g))
      %s : Yes(fine(Some{_}, d, k, g))
      R.and_l(fine(Some{j}, d, k, g), all_fine(r, 1n+j, k, g), y)
    case Con{+d, +r} 1n++i2:
      fine_go(r, i2, 1n+j, n, k, g, Equal.trans(Nat, Nat.add(i2, 1n+j), 1n+Nat.add(i2, j), n, A.add_succ(i2, j), s), c, e, R.and_r(fine(Some{j}, d, k, g), all_fine(r, 1n+j, k, g), y))

# What the place x says of the cell c at j.
def at_hub(b: Bool, +j: Nat, +x: Nat, +k: Zone, +cs: +List<G.Cell>, +c: G.Cell, +ec: {List.get(&2, G.Cell, cs, j) == Some{c} : Maybe<&2, G.Cell>}, e: {Nat.is_eq(j, x) == b : Bool}, y: Yes(blank_at(List.get(&2, G.Cell, cs, x), k))) -> Yes(Bool.or(Bool.not(b), blank(c, k))):
  match b:
    case True{}:
      %ec : Yes(blank_at(_, k))
      %off_eq(j, x, e) : Yes(blank_at(List.get(&2, G.Cell, cs, _), k))
      y
    case False{}:
      {==}

def at_two(b: Bool, +j: Nat, +x: Nat, +g: Nat, +cs: +List<G.Cell>, +c: G.Cell, +ec: {List.get(&2, G.Cell, cs, j) == Some{c} : Maybe<&2, G.Cell>}, e: {Nat.is_eq(j, x) == b : Bool}, y: Yes(idle_at(List.get(&2, G.Cell, cs, x), g))) -> Yes(Bool.or(Bool.not(b), idle(c, g))):
  match b:
    case True{}:
      %ec : Yes(idle_at(_, g))
      %off_eq(j, x, e) : Yes(idle_at(List.get(&2, G.Cell, cs, _), g))
      y
    case False{}:
      {==}


def seen_go(c: Maybe<&2, G.Cell>, +cs: +List<G.Cell>, +j: Nat, +k: Zone, +g: Nat, +e: {List.get(&2, G.Cell, cs, j) == c : Maybe<&2, G.Cell>}, +y: Yes(good(cs, k, g))) -> Yes(fits_at(Some{j}, c, k, g)):
  match c:
    case None{}:
      {==}
    case Some{+d}:
      +g1 = {all_fine(cs, 0n, k, g) : Bool}
      +g2 = {blank_at(List.get(&2, G.Cell, cs, hub_of(k)), k) : Bool}
      +g3 = {idle_at(List.get(&2, G.Cell, cs, left_of(k)), g) : Bool}
      +g4 = {idle_at(List.get(&2, G.Cell, cs, right_of(k)), g) : Bool}
      +y2 = {R.and_r(g1, Bool.and(g2, Bool.and(g3, g4)), y) : Yes(Bool.and(g2, Bool.and(g3, g4)))}
      +y3 = {R.and_r(g2, Bool.and(g3, g4), y2) : Yes(Bool.and(g3, g4))}
      +i = {Some{j} : Maybe<&2, Nat>}
      +o2 = {Bool.or(Bool.not(B.is_place(i, left_of(k))), idle(d, g)) : Bool}
      +o3 = {Bool.or(Bool.not(B.is_place(i, right_of(k))), idle(d, g)) : Bool}
      R.and_i(fine(i, d, k, g), own(i, d, k, g), fine_go(cs, j, 0n, j, k, g, A.add_zero(j), d, e, R.and_l(g1, Bool.and(g2, Bool.and(g3, g4)), y)),
        R.and_i(Bool.or(Bool.not(B.is_place(i, hub_of(k))), blank(d, k)), Bool.and(o2, o3), at_hub(Nat.is_eq(j, hub_of(k)), j, hub_of(k), k, cs, d, e, {==}, R.and_l(g2, Bool.and(g3, g4), y2)),
          R.and_i(o2, o3, at_two(Nat.is_eq(j, left_of(k)), j, left_of(k), g, cs, d, e, {==}, R.and_l(g3, g4, y3)), at_two(Nat.is_eq(j, right_of(k)), j, right_of(k), g, cs, d, e, {==}, R.and_r(g3, g4, y3)))))

def seen_at(+cs: +List<G.Cell>, +j: Nat, +k: Zone, +g: Nat, +y: Yes(good(cs, k, g))) -> Yes(fits_at(Some{j}, List.get(&2, G.Cell, cs, j), k, g)):
  seen_go(List.get(&2, G.Cell, cs, j), cs, j, k, g, {==}, y)

# What stands at i in a good state.
def seen(+cs: +List<G.Cell>, i: Maybe<&2, Nat>, +k: Zone, +g: Nat, +y: Yes(good(cs, k, g))) -> Yes(fits_at(i, G.cell_at(cs, i), k, g)):
  match i:
    case None{}:
      {==}
    case Some{+j}:
      seen_at(cs, j, k, g, y)

def fine_set(cs: +List<G.Cell>, i: Nat, +j: Nat, +n: Nat, +c: G.Cell, +k: Zone, +g: Nat, +s: {Nat.add(i, j) == n : Nat}, +y: Yes(all_fine(cs, j, k, g)), +f: Yes(fine(Some{n}, c, k, g))) -> Yes(all_fine(List.set(&2, G.Cell, cs, i, c), j, k, g)):
  match cs i:
    case Nil{} i:
      {==}
    case Con{+d, +r} 0n:
      R.and_i(fine(Some{j}, c, k, g), all_fine(r, 1n+j, k, g), (%Equal.sym(Nat, j, n, s) : Yes(fine(Some{_}, c, k, g)); f), R.and_r(fine(Some{j}, d, k, g), all_fine(r, 1n+j, k, g), y))
    case Con{+d, +r} 1n++p:
      R.and_i(fine(Some{j}, d, k, g), all_fine(List.set(&2, G.Cell, r, p, c), 1n+j, k, g), R.and_l(fine(Some{j}, d, k, g), all_fine(r, 1n+j, k, g), y),
        fine_set(r, p, 1n+j, n, c, k, g, Equal.trans(Nat, Nat.add(p, 1n+j), 1n+Nat.add(p, j), n, A.add_succ(p, j), s), R.and_r(fine(Some{j}, d, k, g), all_fine(r, 1n+j, k, g), y), f))

def blank_set(cs: +List<G.Cell>, i: Nat, x: Nat, +c: G.Cell, +v: Zone, y: Yes(blank_at(List.get(&2, G.Cell, cs, x), v)), +o: Yes(Bool.or(Bool.not(Nat.is_eq(i, x)), blank(c, v)))) ->
    Yes(blank_at(List.get(&2, G.Cell, List.set(&2, G.Cell, cs, i, c), x), v)):
  match cs i x:
    case Nil{} i x:
      y
    case Con{+d, +r} 0n 0n:
      o
    case Con{+d, +r} 0n 1n+q:
      y
    case Con{+d, +r} 1n+p 0n:
      y
    case Con{+d, +r} 1n+p 1n+q:
      blank_set(r, p, q, c, v, y, o)

def idle_set(cs: +List<G.Cell>, i: Nat, x: Nat, +c: G.Cell, +v: Nat, y: Yes(idle_at(List.get(&2, G.Cell, cs, x), v)), +o: Yes(Bool.or(Bool.not(Nat.is_eq(i, x)), idle(c, v)))) ->
    Yes(idle_at(List.get(&2, G.Cell, List.set(&2, G.Cell, cs, i, c), x), v)):
  match cs i x:
    case Nil{} i x:
      y
    case Con{+d, +r} 0n 0n:
      o
    case Con{+d, +r} 0n 1n+q:
      y
    case Con{+d, +r} 1n+p 0n:
      y
    case Con{+d, +r} 1n+p 1n+q:
      idle_set(r, p, q, c, v, y, o)

def good_set(+cs: +List<G.Cell>, +i: Nat, +c: G.Cell, +k: Zone, +g: Nat, +y: Yes(good(cs, k, g)), +f: Yes(fits(Some{i}, c, k, g))) -> Yes(good(List.set(&2, G.Cell, cs, i, c), k, g)):
  +g1 = {all_fine(cs, 0n, k, g) : Bool}
  +g2 = {blank_at(List.get(&2, G.Cell, cs, hub_of(k)), k) : Bool}
  +g3 = {idle_at(List.get(&2, G.Cell, cs, left_of(k)), g) : Bool}
  +g4 = {idle_at(List.get(&2, G.Cell, cs, right_of(k)), g) : Bool}
  +y2 = {R.and_r(g1, Bool.and(g2, Bool.and(g3, g4)), y) : Yes(Bool.and(g2, Bool.and(g3, g4)))}
  +y3 = {R.and_r(g2, Bool.and(g3, g4), y2) : Yes(Bool.and(g3, g4))}
  +fi = {fine(Some{i}, c, k, g) : Bool}
  +o1 = {Bool.or(Bool.not(B.is_place(Some{i}, hub_of(k))), blank(c, k)) : Bool}
  +o2 = {Bool.or(Bool.not(B.is_place(Some{i}, left_of(k))), idle(c, g)) : Bool}
  +o3 = {Bool.or(Bool.not(B.is_place(Some{i}, right_of(k))), idle(c, g)) : Bool}
  +f2 = {R.and_r(fi, Bool.and(o1, Bool.and(o2, o3)), f) : Yes(Bool.and(o1, Bool.and(o2, o3)))}
  +f3 = {R.and_r(o1, Bool.and(o2, o3), f2) : Yes(Bool.and(o2, o3))}
  +ds = {List.set(&2, G.Cell, cs, i, c) : +List<G.Cell>}
  +d3 = {idle_at(List.get(&2, G.Cell, ds, left_of(k)), g) : Bool}
  +d4 = {idle_at(List.get(&2, G.Cell, ds, right_of(k)), g) : Bool}
  R.and_i(all_fine(ds, 0n, k, g), Bool.and(blank_at(List.get(&2, G.Cell, ds, hub_of(k)), k), Bool.and(d3, d4)),
    fine_set(cs, i, 0n, i, c, k, g, A.add_zero(i), R.and_l(g1, Bool.and(g2, Bool.and(g3, g4)), y), R.and_l(fi, Bool.and(o1, Bool.and(o2, o3)), f)),
    R.and_i(blank_at(List.get(&2, G.Cell, ds, hub_of(k)), k), Bool.and(d3, d4), blank_set(cs, i, hub_of(k), c, k, R.and_l(g2, Bool.and(g3, g4), y2), R.and_l(o1, Bool.and(o2, o3), f2)),
      R.and_i(d3, d4, idle_set(cs, i, left_of(k), c, g, R.and_l(g3, g4, y3), R.and_l(o2, o3, f3)), idle_set(cs, i, right_of(k), c, g, R.and_r(g3, g4, y3), R.and_r(o2, o3, f3)))))

# ---- Outside the zone any cell may stand ----

def own_off(+i: Maybe<&2, Nat>, +c: G.Cell, +k: Zone, +g: Nat, +o: Yes(off(k, i))) -> Yes(own(i, c, k, g)):
  +nl = {Bool.not(B.is_place(i, left_of(k))) : Bool}
  +nr = {Bool.not(B.is_place(i, right_of(k))) : Bool}
  +nh = {Bool.not(B.is_place(i, hub_of(k))) : Bool}
  +two = {R.and_l(Bool.and(nl, nr), nh, o) : Yes(Bool.and(nl, nr))}
  R.and_i(Bool.or(nh, blank(c, k)), Bool.and(Bool.or(nl, idle(c, g)), Bool.or(nr, idle(c, g))), T.or_l(nh, blank(c, k), R.and_r(Bool.and(nl, nr), nh, o)),
    R.and_i(Bool.or(nl, idle(c, g)), Bool.or(nr, idle(c, g)), T.or_l(nl, idle(c, g), R.and_l(nl, nr, two)), T.or_l(nr, idle(c, g), R.and_r(nl, nr, two))))

# Neither a machine nor an unloader.
def smooth(c: G.Cell) -> Bool:
  match c:
    case G.Craft{m, held, p, turn}:
      False{}
    case G.Lift{timer, last, ps}:
      False{}
    case o:
      True{}

def smooth_at(c: Maybe<&2, G.Cell>) -> Bool:
  match c:
    case None{}:
      True{}
    case Some{d}:
      smooth(d)

def smooth_fine(c: G.Cell, +i: Maybe<&2, Nat>, +k: Zone, +g: Nat, e: Yes(smooth(c))) -> Yes(fine(i, c, k, g)):
  match c:
    case G.Craft{+m, +held, +p, +turn}:
      Empty.absurd(Yes(fine(i, G.Craft{m, held, p, turn}, k, g)), M.clash(e))
    case G.Lift{+tm, +ls, +pp}:
      Empty.absurd(Yes(fine(i, G.Lift{tm, ls, pp}, k, g)), M.clash(e))
    case G.Belt{+load, +low, +nap}:
      {==}
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      {==}
    case G.Still{}:
      {==}

def fit_off(+i: Maybe<&2, Nat>, +c: G.Cell, +k: Zone, +g: Nat, +o: Yes(off(k, i)), e: Yes(smooth(c))) -> Yes(fits(i, c, k, g)):
  R.and_i(fine(i, c, k, g), own(i, c, k, g), smooth_fine(c, i, k, g, e), own_off(i, c, k, g, o))

def got_off(+i: Maybe<&2, Nat>, c: Maybe<&2, G.Cell>, +k: Zone, +g: Nat, +o: Yes(off(k, i)), e: Yes(smooth_at(c))) -> Yes(fits_at(i, c, k, g)):
  match c:
    case None{}:
      {==}
    case Some{+d}:
      fit_off(i, d, k, g, o, e)

def only_off(a: Bool, y: Yes(Bool.or(a, False{}))) -> Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      y

# Something may be handed to block `me`: it isn't of the zone, or what comes is the product and it isn't the hub.
def safe(+me: Maybe<&2, Nat>, +item: Nat, +k: Zone, +g: Nat) -> Bool:
  Bool.and(Bool.or(off_two(k, me), Nat.is_eq(item, g)), off_hub(k, me))

# What may be handed to me goes elsewhere than to the zone if no machine stands there.
def away(+me: Maybe<&2, Nat>, +c: G.Cell, +item: Nat, +k: Zone, +g: Nat, +h: Yes(fits(me, c, k, g)), +s: Yes(safe(me, item, k, g)), +e: {idle(c, g) == False{} : Bool}) -> Yes(off(k, me)):
  +nl = {Bool.not(B.is_place(me, left_of(k))) : Bool}
  +nr = {Bool.not(B.is_place(me, right_of(k))) : Bool}
  +o1 = {Bool.or(Bool.not(B.is_place(me, hub_of(k))), blank(c, k)) : Bool}
  +o2 = {Bool.or(nl, idle(c, g)) : Bool}
  +o3 = {Bool.or(nr, idle(c, g)) : Bool}
  +t = {R.and_r(o1, Bool.and(o2, o3), R.and_r(fine(me, c, k, g), Bool.and(o1, Bool.and(o2, o3)), h)) : Yes(Bool.and(o2, o3))}
  R.and_i(off_two(k, me), off_hub(k, me), R.and_i(nl, nr, only_off(nl, (%e : Yes(Bool.or(nl, _)); R.and_l(o2, o3, t))), only_off(nr, (%e : Yes(Bool.or(nr, _)); R.and_r(o2, o3, t)))),
    R.and_r(Bool.or(off_two(k, me), Nat.is_eq(item, g)), off_hub(k, me), s))

# ---- One block's cell changes ----

def lose_good(w: G.Work, +k: Zone, +g: Nat, y: Fit(w, k, g)) -> Fit(G.lose(w), k, g):
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      y

def put_good(+i: Nat, +c: G.Cell, +woke: Bool, w: G.Work, +k: Zone, +g: Nat, +y: Fit(w, k, g), +f: Yes(fits(Some{i}, c, k, g))) -> Fit(G.put(i, c, woke, w), k, g):
  match w:
    case G.Work{+cells, done, todo, sold, wrong, lost}:
      good_set(cells, i, c, k, g, y, f)

def stored_good(got: Maybe<&2, G.Cell>, +woke: Bool, me: Maybe<&2, Nat>, +w: G.Work, +k: Zone, +g: Nat, +y: Fit(w, k, g), +f: Yes(fits_at(me, got, k, g))) -> Fit(G.stored(got, woke, me, w), k, g):
  match got me:
    case None{} me:
      lose_good(w, k, g, y)
    case Some{c} None{}:
      lose_good(w, k, g, y)
    case Some{+c} Some{+i}:
      put_good(i, c, woke, w, k, g, y, f)

def ship_good(goal: Bool, w: G.Work, +k: Zone, +g: Nat, y: Fit(w, k, g)) -> Fit(G.ship(goal, w), k, g):
  match goal w:
    case True{} G.Work{cells, done, todo, sold, wrong, lost}:
      y
    case False{} G.Work{cells, done, todo, sold, wrong, lost}:
      y

# ---- Taking an item in ----

def guard_fits(ok: Bool, +me: Maybe<&2, Nat>, +c: G.Cell, +k: Zone, +g: Nat, f: Yes(ok) -> Yes(fits(me, c, k, g))) -> Yes(fits_at(me, G.guard(ok, c), k, g)):
  match ok:
    case True{}:
      f({==})
    case False{}:
      {==}

def belt_fits(l: Maybe<&2, G.Load>, +low: U32, +me: Maybe<&2, Nat>, +k: Zone, +g: Nat, +o: Yes(off(k, me))) -> Yes(fits_at(me, G.belted(l, low), k, g)):
  match l:
    case None{}:
      {==}
    case Some{+v}:
      fit_off(me, G.Belt{v, low, 0n}, k, g, o, {==})

def belt_in_fits(free: Bool, +load: G.Load, +item: Nat, +y: U32, +low: U32, +me: Maybe<&2, Nat>, +k: Zone, +g: Nat, o: Yes(off(k, me))) -> Yes(fits_at(me, G.belt_in(free, load, item, y, low), k, g)):
  match free:
    case False{}:
      {==}
    case True{}:
      belt_fits(G.push(load, item, y), low, me, k, g, o)

def belt_take_fits(e: M.Exit, +armored: Bool, +belt: Bool, +load: G.Load, +item: Nat, +low: U32, +me: Maybe<&2, Nat>, +k: Zone, +g: Nat, o: Yes(off(k, me))) ->
    Yes(fits_at(me, G.belt_take(e, armored, belt, load, item, low), k, g)):
  match e:
    case M.Into{i, +side}:
      belt_in_fits(Bool.and(M.open(low, side), Bool.or(Bool.not(armored), Bool.or(belt, Bool.not(side)))), load, item, M.entry(side), low, me, k, g, o)
    case M.Wall{}:
      {==}
    case M.Sink{}:
      {==}

def hub_take_fits(held: Maybe<&2, Nat>, +f: B.From, +item: Nat, +turns: +List<Nat>, +me: Maybe<&2, Nat>, +k: Zone, +g: Nat, o: Yes(off(k, me))) -> Yes(fits_at(me, G.hub_take(held, f, item, turns), k, g)):
  match held:
    case None{}:
      got_off(me, G.hub_take(None{}, f, item, turns), k, g, o, {==})
    case Some{i}:
      {==}

def cross_take_fits(+near: B.Four, +seen: Bool, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, dir: Game.Rot, +item: Nat, +tock: Bool, +me: Maybe<&2, Nat>, +k: Zone, +g: Nat,
    +o: Yes(off(k, me))) -> Yes(fits_at(me, G.cross_take(near, seen, e, n, w, s, dir, item, tock), k, g)):
  match dir:
    case Game.East{}:
      guard_fits(G.lane_ok(e, B.pick4(near, Game.East{})), me, G.Lanes{seen, G.add(e, item, B.fresh_age(seen, tock)), n, w, s}, k, g, y => fit_off(me, G.Lanes{seen, G.add(e, item, B.fresh_age(seen, tock)), n, w, s}, k, g, o, {==}))
    case Game.North{}:
      guard_fits(G.lane_ok(n, B.pick4(near, Game.North{})), me, G.Lanes{seen, e, G.add(n, item, B.fresh_age(seen, tock)), w, s}, k, g, y => fit_off(me, G.Lanes{seen, e, G.add(n, item, B.fresh_age(seen, tock)), w, s}, k, g, o, {==}))
    case Game.West{}:
      guard_fits(G.lane_ok(w, B.pick4(near, Game.West{})), me, G.Lanes{seen, e, n, G.add(w, item, B.fresh_age(seen, tock)), s}, k, g, y => fit_off(me, G.Lanes{seen, e, n, G.add(w, item, B.fresh_age(seen, tock)), s}, k, g, o, {==}))
    case Game.South{}:
      guard_fits(G.lane_ok(s, B.pick4(near, Game.South{})), me, G.Lanes{seen, e, n, w, G.add(s, item, B.fresh_age(seen, tock))}, k, g, y => fit_off(me, G.Lanes{seen, e, n, w, G.add(s, item, B.fresh_age(seen, tock))}, k, g, o, {==}))

def tray_fits(ok: Bool, +item: Nat, +count: Nat, +cool: Nat, +warm: Nat, +turn: Nat, +me: Maybe<&2, Nat>, +k: Zone, +g: Nat, o: Yes(off(k, me))) -> Yes(fits_at(me, G.tray_in(ok, item, count, cool, warm, turn), k, g)):
  match ok:
    case True{}:
      got_off(me, G.tray_in(True{}, item, count, cool, warm, turn), k, g, o, {==})
    case False{}:
      {==}

# A machine of the zone refuses the product; elsewhere an item more does no harm.
def more_two(a: Bool, +b: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +item: Nat, +g: Nat, +h: Yes(Bool.or(a, idle(G.Craft{m, held, p, turn}, g))), s: Yes(Bool.or(a, Nat.is_eq(item, g))),
    n: Yes(Bool.and(G.needed(G.nth0(G.needs_of(m), item)), b))) -> Yes(Bool.or(a, idle(G.Craft{m, G.more_at(held, item), p, turn}, g))):
  match a:
    case True{}:
      {==}
    case False{}:
      +x = {G.needed(G.nth0(G.needs_of(m), g)) : Bool}
      +y = {Bool.not(G.affords(held, G.needs_of(m))) : Bool}
      Empty.absurd(Yes(idle(G.Craft{m, G.more_at(held, item), p, turn}, g)),
        R.not_both(x, (%A.eq_of_is_eq(item, g, s) : Yes(G.needed(G.nth0(G.needs_of(m), _))) R.and_l(G.needed(G.nth0(G.needs_of(m), item)), b, n)),
          R.and_l(Bool.not(x), y, R.and_l(Bool.and(Bool.not(x), y), unmoved(m, p), R.and_r(zero(held), Bool.and(Bool.and(Bool.not(x), y), unmoved(m, p)), h)))))

def first_or(a: Bool, b: Bool, -c: Bool, y: Yes(Bool.or(Bool.and(a, b), c))) -> Yes(Bool.or(a, c)):
  match a b:
    case True{} b:
      {==}
    case False{} b:
      y

def second_or(a: Bool, b: Bool, -c: Bool, y: Yes(Bool.or(Bool.and(a, b), c))) -> Yes(Bool.or(b, c)):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      y
    case False{} True{}:
      {==}
    case False{} False{}:
      y

# me isn't the hub.
def more_own(+me: Maybe<&2, Nat>, +b: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +item: Nat, +k: Zone, +g: Nat, +h: Yes(own(me, G.Craft{m, held, p, turn}, k, g)), +s: Yes(safe(me, item, k, g)),
    +n: Yes(Bool.and(G.needed(G.nth0(G.needs_of(m), item)), b))) -> Yes(own(me, G.Craft{m, G.more_at(held, item), p, turn}, k, g)):
  +nl = {Bool.not(B.is_place(me, left_of(k))) : Bool}
  +nr = {Bool.not(B.is_place(me, right_of(k))) : Bool}
  +nh = {Bool.not(B.is_place(me, hub_of(k))) : Bool}
  +c = {G.Craft{m, held, p, turn} : G.Cell}
  +c2 = {G.Craft{m, G.more_at(held, item), p, turn} : G.Cell}
  +s1 = {R.and_l(Bool.or(Bool.and(nl, nr), Nat.is_eq(item, g)), nh, s) : Yes(Bool.or(Bool.and(nl, nr), Nat.is_eq(item, g)))}
  +h2 = {R.and_r(Bool.or(nh, False{}), Bool.and(Bool.or(nl, idle(c, g)), Bool.or(nr, idle(c, g))), h) : Yes(Bool.and(Bool.or(nl, idle(c, g)), Bool.or(nr, idle(c, g))))}
  R.and_i(Bool.or(nh, False{}), Bool.and(Bool.or(nl, idle(c2, g)), Bool.or(nr, idle(c2, g))), T.or_l(nh, False{}, R.and_r(Bool.or(Bool.and(nl, nr), Nat.is_eq(item, g)), nh, s)),
    R.and_i(Bool.or(nl, idle(c2, g)), Bool.or(nr, idle(c2, g)),
      more_two(nl, b, m, held, p, turn, item, g, R.and_l(Bool.or(nl, idle(c, g)), Bool.or(nr, idle(c, g)), h2), first_or(nl, nr, Nat.is_eq(item, g), s1), n),
      more_two(nr, b, m, held, p, turn, item, g, R.and_r(Bool.or(nl, idle(c, g)), Bool.or(nr, idle(c, g)), h2), second_or(nl, nr, Nat.is_eq(item, g), s1), n)))

def take_fits(part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool, +me: Maybe<&2, Nat>, +k: Zone, +g: Nat, +h: Yes(fits_at(me, cell, k, g)), +s: Yes(safe(me, item, k, g))) ->
    Yes(fits_at(me, G.take(part, cell, dir, f, item, tock), k, g)):
  match part:
    case Some{G.Track{speed, +armored, +rot, front, aligned}}:
      match cell:
        case Some{G.Belt{+load, +low, +nap}}:
          belt_take_fits(M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low, me, k, g, away(me, G.Belt{load, low, nap}, item, k, g, h, s, {==}))
        case None{}:
          {==}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          {==}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          {==}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          {==}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Lift{+tm, +ls, +pp}}:
          {==}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          {==}
        case Some{G.Still{}}:
          {==}
    case Some{G.Oven{powered, late, gain, full, near}}:
      match cell:
        case Some{G.Craft{+m, +held, +progress, +turn}}:
          +a = {fine(me, G.Craft{m, held, progress, turn}, k, g) : Bool}
          +b = {own(me, G.Craft{m, held, progress, turn}, k, g) : Bool}
          +c = {G.Craft{m, G.more_at(held, item), progress, turn} : G.Cell}
          guard_fits(Bool.and(G.needed(G.nth0(G.needs_of(m), item)), Nat.is_lt(G.nth0(held, item), G.cap_of(m))), me, c, k, g,
            +n => R.and_i(fine(me, c, k, g), own(me, c, k, g), R.and_l(a, b, h),
              more_own(me, Nat.is_lt(G.nth0(held, item), G.cap_of(m)), m, held, progress, turn, item, k, g, R.and_r(a, b, h), s, n)))
        case None{}:
          {==}
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          {==}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          {==}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Lift{+tm, +ls, +pp}}:
          {==}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          {==}
        case Some{G.Still{}}:
          {==}
    case Some{G.Hub{near}}:
      match cell:
        case Some{G.Held{+held, +from, +gate, +age, +turns}}:
          hub_take_fits(held, f, item, turns, me, k, g, away(me, G.Held{held, from, gate, age, turns}, item, k, g, h, s, {==}))
        case None{}:
          {==}
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          {==}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          {==}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Lift{+tm, +ls, +pp}}:
          {==}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          {==}
        case Some{G.Still{}}:
          {==}
    case Some{G.Cross{+near}}:
      match cell:
        case Some{G.Lanes{+sn, +e, +n, +w, +s2}}:
          cross_take_fits(near, sn, e, n, w, s2, dir, item, tock, me, k, g, away(me, G.Lanes{sn, e, n, w, s2}, item, k, g, h, s, {==}))
        case None{}:
          {==}
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          {==}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          {==}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          {==}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Lift{+tm, +ls, +pp}}:
          {==}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          {==}
        case Some{G.Still{}}:
          {==}
    case Some{G.Span{phase, powered, +to, open, near}}:
      match cell:
        case Some{G.Stock{+held, +tk, +turn, +buffer, +count, +had}}:
          guard_fits(Bool.and(Nat.is_lt(G.sum(held), 10n), Bool.or(B.link_of(f), B.not_ahead(to, dir))), me, G.Stock{G.more_at(held, item), tk, turn, buffer, count, had}, k, g, y => fit_off(me, G.Stock{G.more_at(held, item), tk, turn, buffer, count, had}, k, g, away(me, G.Stock{held, tk, turn, buffer, count, had}, item, k, g, h, s, {==}), {==}))
        case None{}:
          {==}
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          {==}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          {==}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Lift{+tm, +ls, +pp}}:
          {==}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          {==}
        case Some{G.Still{}}:
          {==}
    case Some{G.Stack{+dock, +front, near}}:
      match cell:
        case Some{G.Tray{+last, +count, +full, +cool, +warm, +turn}}:
          tray_fits(Bool.and(B.loads(dock), Bool.and(Nat.is_eq(warm, 0n), Bool.and(Bool.or(Nat.is_eq(count, 0n), G.is_item(last, item)), Bool.and(Nat.is_lt(count, 10n), Bool.not(B.is_place(front, B.index_of(f))))))),
            item, count, cool, warm, turn, me, k, g, away(me, G.Tray{last, count, full, cool, warm, turn}, item, k, g, h, s, {==}))
        case None{}:
          {==}
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          {==}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          {==}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          {==}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Lift{+tm, +ls, +pp}}:
          {==}
        case Some{G.Still{}}:
          {==}
    case None{}:
      {==}
    case Some{G.Gate{+kd, +it, +nr}}:
      {==}
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
      {==}
    case Some{G.Sink{+gl}}:
      {==}
    case Some{G.Fixed{}}:
      {==}

# ---- Handing over ----

def off_pick(near: B.Four, d: Game.Rot, +k: Zone, +y: Yes(off_four(near, k))) -> Yes(off(k, B.pick4(near, d))):
  match near d:
    case B.Four{+e, +n, +w, +s} Game.East{}:
      R.and_l(off(k, e), off(k, n), R.and_l(Bool.and(off(k, e), off(k, n)), Bool.and(off(k, w), off(k, s)), y))
    case B.Four{+e, +n, +w, +s} Game.North{}:
      R.and_r(off(k, e), off(k, n), R.and_l(Bool.and(off(k, e), off(k, n)), Bool.and(off(k, w), off(k, s)), y))
    case B.Four{+e, +n, +w, +s} Game.West{}:
      R.and_l(off(k, w), off(k, s), R.and_r(Bool.and(off(k, e), off(k, n)), Bool.and(off(k, w), off(k, s)), y))
    case B.Four{+e, +n, +w, +s} Game.South{}:
      R.and_r(off(k, w), off(k, s), R.and_r(Bool.and(off(k, e), off(k, n)), Bool.and(off(k, w), off(k, s)), y))

def off_target(+near: B.Four, p: B.Pick, +k: Zone, +y: Yes(off_four(near, k))) -> Yes(off(k, B.target(near, p))):
  match p:
    case B.Stay{}:
      {==}
    case B.Go{turn, flip}:
      off_pick(near, turn, k, y)

def toggle_fits(f: B.Sides, d: Game.Rot, +me: Maybe<&2, Nat>, +k: Zone, +g: Nat, +o: Yes(off(k, me))) -> Yes(fits(me, G.toggle(f, d), k, g)):
  match f:
    case B.Sides{+e, +n, +w, +s}:
      match d:
        case Game.East{}:
          fit_off(me, G.toggle(B.Sides{e, n, w, s}, Game.East{}), k, g, o, {==})
        case Game.North{}:
          fit_off(me, G.toggle(B.Sides{e, n, w, s}, Game.North{}), k, g, o, {==})
        case Game.West{}:
          fit_off(me, G.toggle(B.Sides{e, n, w, s}, Game.West{}), k, g, o, {==})
        case Game.South{}:
          fit_off(me, G.toggle(B.Sides{e, n, w, s}, Game.South{}), k, g, o, {==})

def flip_good(+me: Maybe<&2, Nat>, p: B.Pick, +f: B.Sides, +w: G.Work, +k: Zone, +g: Nat, +o: Yes(off(k, me)), +y: Fit(w, k, g)) -> Fit(G.flip(me, p, f, w), k, g):
  match p:
    case B.Go{turn, Some{+d}}:
      stored_good(Some{G.toggle(f, d)}, False{}, me, w, k, g, y, toggle_fits(f, d, me, k, g, o))
    case B.Go{turn, None{}}:
      y
    case B.Stay{}:
      y

def safe_off(+me: Maybe<&2, Nat>, +item: Nat, +k: Zone, +g: Nat, +o: Yes(off(k, me))) -> Yes(safe(me, item, k, g)):
  R.and_i(Bool.or(off_two(k, me), Nat.is_eq(item, g)), off_hub(k, me), T.or_l(off_two(k, me), Nat.is_eq(item, g), R.and_l(off_two(k, me), off_hub(k, me), o)), R.and_r(off_two(k, me), off_hub(k, me), o))

# A part that is not of the zone leaves it alone.
def leaves(b: Bool, -c: Bool, a: Yes(Bool.or(Bool.not(b), c)), o: Yes(b)) -> Yes(c):
  match b:
    case True{}:
      a
    case False{}:
      Empty.absurd(Yes(c), M.clash(o))

def hand_good(fuel: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, G.Part>, +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Zone, +g: Nat,
    +lo: Yes(lone(parts, k)), +a: Yes(at(me, part, k)), +h: Yes(fits_at(me, cell, k, g)), +s: Yes(safe(me, item, k, g)), +y: Fit(w, k, g)) -> Fit(G.hand(fuel, parts, t, me, part, cell, dir, f, item, w), k, g):
  match fuel:
    case 0n:
      lose_good(w, k, g, y)
    case 1n++p:
      match part:
        case Some{G.Gate{+kind, +set, +near}}:
          match cell:
            case Some{G.Flips{+e, +n, +w2, +s2}}:
              +o = {away(me, G.Flips{e, n, w2, s2}, item, k, g, h, s, {==}) : Yes(off(k, me))}
              +cs = {G.cells_of(w) : +List<G.Cell>}
              +on = {B.onward(me, kind, f) : B.From}
              +pick = {B.plan(kind, G.straight(kind, set, item), dir,
                G.accepts(p, parts, cs, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(cs, B.pick4(near, dir)), dir, on, item),
                G.accepts(p, parts, cs, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(cs, B.pick4(near, B.right(dir))), B.right(dir), on, item),
                G.accepts(p, parts, cs, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(cs, B.pick4(near, B.left(dir))), B.left(dir), on, item),
                B.Sides{e, n, w2, s2}) : B.Pick}
              +v = {G.flip(me, pick, B.Sides{e, n, w2, s2}, w) : G.Work}
              +to = {B.target(near, pick) : Maybe<&2, Nat>}
              +z = {flip_good(me, pick, B.Sides{e, n, w2, s2}, w, k, g, o, y) : Fit(v, k, g)}
              hand_good(p, parts, t, to, G.part_at(parts, to), G.cell_at(G.cells_of(v), to), B.heading(pick, dir), on, item, v, k, g, lo,
                lone_part(parts, to, k, lo), seen(G.cells_of(v), to, k, g, z), safe_off(to, item, k, g, off_target(near, pick, k, leaves(off(k, me), off_four(near, k), a, o))), z)
            case None{}:
              lose_good(w, k, g, y)
            case Some{G.Belt{+load, +low, +nap}}:
              lose_good(w, k, g, y)
            case Some{G.Craft{+mk, +hd, +pg, +tn}}:
              lose_good(w, k, g, y)
            case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
              lose_good(w, k, g, y)
            case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
              lose_good(w, k, g, y)
            case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
              lose_good(w, k, g, y)
            case Some{G.Lift{+tm, +ls, +pp}}:
              lose_good(w, k, g, y)
            case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
              lose_good(w, k, g, y)
            case Some{G.Still{}}:
              lose_good(w, k, g, y)
        case Some{G.Sink{goal}}:
          ship_good(Nat.is_eq(item, goal), w, k, g, y)
        case None{}:
          stored_good(G.take(None{}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, g, y, take_fits(None{}, cell, dir, f, item, B.tock_of(t), me, k, g, h, s))
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          stored_good(G.take(Some{G.Track{sp, ar, ro, fr, al}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, g, y, take_fits(Some{G.Track{sp, ar, ro, fr, al}}, cell, dir, f, item, B.tock_of(t), me, k, g, h, s))
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          stored_good(G.take(Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, g, y, take_fits(Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, B.tock_of(t), me, k, g, h, s))
        case Some{G.Hub{+nr}}:
          stored_good(G.take(Some{G.Hub{nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, g, y, take_fits(Some{G.Hub{nr}}, cell, dir, f, item, B.tock_of(t), me, k, g, h, s))
        case Some{G.Cross{+nr}}:
          stored_good(G.take(Some{G.Cross{nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, g, y, take_fits(Some{G.Cross{nr}}, cell, dir, f, item, B.tock_of(t), me, k, g, h, s))
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          stored_good(G.take(Some{G.Span{ph, pw, tt, op, nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, g, y, take_fits(Some{G.Span{ph, pw, tt, op, nr}}, cell, dir, f, item, B.tock_of(t), me, k, g, h, s))
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          stored_good(G.take(Some{G.Lifter{it, ks, gr, un, fu}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, g, y, take_fits(Some{G.Lifter{it, ks, gr, un, fu}}, cell, dir, f, item, B.tock_of(t), me, k, g, h, s))
        case Some{G.Stack{+dk, +fr, +nr}}:
          stored_good(G.take(Some{G.Stack{dk, fr, nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, g, y, take_fits(Some{G.Stack{dk, fr, nr}}, cell, dir, f, item, B.tock_of(t), me, k, g, h, s))
        case Some{G.Fixed{}}:
          stored_good(G.take(Some{G.Fixed{}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, g, y, take_fits(Some{G.Fixed{}}, cell, dir, f, item, B.tock_of(t), me, k, g, h, s))

# ---- What an update gives back ----

def ok_work(w: Maybe<&2, G.Work>, +k: Zone, +g: Nat) -> Bool:
  match w:
    case None{}:
      True{}
    case Some{v}:
      good(G.cells_of(v), k, g)

def ok_sent(x: Maybe<&2, G.Sent>, +k: Zone, +g: Nat) -> Bool:
  match x:
    case None{}:
      True{}
    case Some{G.Sent{turn, item, v}}:
      good(G.cells_of(v), k, g)

def ok_passed(x: G.Passed, +k: Zone, +g: Nat) -> Bool:
  match x:
    case G.Passed{rest, v}:
      good(G.cells_of(v), k, g)

def ok_found(x: Maybe<&2, G.Found>, +k: Zone, +g: Nat) -> Bool:
  match x:
    case None{}:
      True{}
    case Some{G.Found{n, to, dir, item}}:
      safe(Some{to}, item, k, g)

# r: what the update of block i gives.
def ok(r: G.Moved, +i: Nat, +k: Zone, +g: Nat) -> Bool:
  match r:
    case G.Moved{c, v}:
      Bool.and(good(G.cells_of(v), k, g), fits(Some{i}, c, k, g))

def moved(+c: G.Cell, +v: G.Work, +i: Nat, +k: Zone, +g: Nat, y: Fit(v, k, g), f: Yes(fits(Some{i}, c, k, g))) -> Yes(ok(G.Moved{c, v}, i, k, g)):
  R.and_i(good(G.cells_of(v), k, g), fits(Some{i}, c, k, g), y, f)

# A block outside the zone gets a cell that is neither a machine nor an unloader.
def moved_off(+c: G.Cell, +v: G.Work, +i: Nat, +k: Zone, +g: Nat, y: Fit(v, k, g), +o: Yes(off(k, Some{i})), e: Yes(smooth(c))) -> Yes(ok(G.Moved{c, v}, i, k, g)):
  moved(c, v, i, k, g, y, fit_off(Some{i}, c, k, g, o, e))

def sent_good(yes: Bool, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +s: Yes(safe(to, item, k, g)), +y: Fit(w, k, g)) ->
    Yes(ok_work(G.sent(yes, parts, t, to, dir, f, item, w), k, g)):
  match yes:
    case True{}:
      hand_good(3n, parts, t, to, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), dir, f, item, w, k, g, lo, lone_part(parts, to, k, lo), seen(G.cells_of(w), to, k, g, y), s, y)
    case False{}:
      {==}

def give_good(+parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +s: Yes(safe(to, item, k, g)), +y: Fit(w, k, g)) ->
    Yes(ok_work(G.give(parts, t, to, dir, f, item, w), k, g)):
  sent_good(G.accepts(3n, parts, G.cells_of(w), to, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), dir, f, item), parts, t, to, dir, f, item, w, k, g, lo, s, y)

# ---- Belts ----

def ahead(ln: B.Lane) -> Maybe<&2, Nat>:
  match ln:
    case B.Lane{me, front, rot}:
      front

def exits_good(end: Bool, +parts: +List<G.Part>, +t: B.Tick, ln: B.Lane, +item: Nat, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, ahead(ln))), +y: Fit(w, k, g)) ->
    Yes(ok_work(G.exits(end, parts, t, ln, item, w), k, g)):
  match end:
    case True{}:
      match ln:
        case B.Lane{+me, +front, +rot}:
          give_good(parts, t, front, rot, B.From{me, True{}, False{}, False{}, False{}, False{}}, item, w, k, g, lo, safe_off(front, item, k, g, o), y)
    case False{}:
      {==}

def leave_good(+p: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +item: Nat, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, ahead(ln))), +y: Fit(w, k, g)) ->
    Yes(ok_work(G.leave(p, parts, t, ln, item, w), k, g)):
  exits_good(U32.is_le(M.one(), p), parts, t, ln, item, w, k, g, lo, o, y)

def one_good(gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +w: G.Work, +i: Nat, +k: Zone, +g: Nat, +n: Yes(off(k, Some{i})), +y: Fit(w, k, g), z: Yes(ok_work(gone, k, g))) -> Yes(ok(G.one.go(gone, a, p, w), i, k, g)):
  match gone:
    case Some{+v}:
      moved_off(G.Belt{G.Empty{}, M.one(), 0n}, v, i, k, g, z, n, {==})
    case None{}:
      moved_off(G.Belt{G.One{a, p}, p, 0n}, w, i, k, g, y, n, {==})

def move1_good(+a: Nat, +p: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Zone, +g: Nat, +n: Yes(off(k, Some{i})), +lo: Yes(lone(parts, k)), +o: Yes(off(k, ahead(ln))), +y: Fit(w, k, g)) ->
    Yes(ok(G.move1(a, p, parts, t, ln, w), i, k, g)):
  one_good(G.leave(p, parts, t, ln, a, w), a, p, w, i, k, g, n, y, leave_good(p, parts, t, ln, a, w, k, g, lo, o, y))

def two_good(gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +b: Nat, +q: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Zone, +g: Nat, +n: Yes(off(k, Some{i})), +lo: Yes(lone(parts, k)),
    +o: Yes(off(k, ahead(ln))), +y: Fit(w, k, g), +z: Yes(ok_work(gone, k, g))) -> Yes(ok(G.two.go(gone, a, p, b, q, speed, lim, parts, t, ln, w), i, k, g)):
  match gone:
    case Some{+v}:
      move1_good(b, M.lead(q, speed, lim), parts, t, ln, v, i, k, g, n, lo, o, z)
    case None{}:
      moved_off(G.Belt{G.Two{a, p, b, M.follow(q, p, speed, lim)}, M.lower(p, M.follow(q, p, speed, lim)), 0n}, w, i, k, g, y, n, {==})

def move2_good(+a: Nat, +p: U32, +b: Nat, +q: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Zone, +g: Nat, +n: Yes(off(k, Some{i})), +lo: Yes(lone(parts, k)),
    +o: Yes(off(k, ahead(ln))), +y: Fit(w, k, g)) -> Yes(ok(G.move2(a, p, b, q, speed, lim, parts, t, ln, w), i, k, g)):
  two_good(G.leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w, i, k, g, n, lo, o, y, leave_good(p, parts, t, ln, a, w, k, g, lo, o, y))

def three_good(gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +b: Nat, +q: U32, +c: Nat, +r: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Zone, +g: Nat, +n: Yes(off(k, Some{i})), +lo: Yes(lone(parts, k)),
    +o: Yes(off(k, ahead(ln))), +y: Fit(w, k, g), +z: Yes(ok_work(gone, k, g))) -> Yes(ok(G.three.go(gone, a, p, b, q, c, r, speed, lim, parts, t, ln, w), i, k, g)):
  match gone:
    case Some{+v}:
      move2_good(b, M.lead(q, speed, lim), c, r, speed, lim, parts, t, ln, v, i, k, g, n, lo, o, z)
    case None{}:
      +q1 = {M.follow(q, p, speed, lim) : U32}
      +r1 = {M.follow(r, q1, speed, lim) : U32}
      moved_off(G.Belt{G.Three{a, p, b, q1, c, r1}, M.lower(M.lower(p, q1), r1), 0n}, w, i, k, g, y, n, {==})

def move3_good(+a: Nat, +p: U32, +b: Nat, +q: U32, +c: Nat, +r: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Zone, +g: Nat, +n: Yes(off(k, Some{i})), +lo: Yes(lone(parts, k)),
    +o: Yes(off(k, ahead(ln))), +y: Fit(w, k, g)) -> Yes(ok(G.move3(a, p, b, q, c, r, speed, lim, parts, t, ln, w), i, k, g)):
  three_good(G.leave(p, parts, t, ln, a, w), a, p, b, q, c, r, speed, lim, parts, t, ln, w, i, k, g, n, lo, o, y, leave_good(p, parts, t, ln, a, w, k, g, lo, o, y))

def roll_good(load: G.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Zone, +g: Nat, +n: Yes(off(k, Some{i})), +lo: Yes(lone(parts, k)),
    +o: Yes(off(k, ahead(ln))), +y: Fit(w, k, g)) -> Yes(ok(G.roll(load, nap, speed, lim, parts, t, ln, w), i, k, g)):
  match load:
    case G.Empty{}:
      moved_off(G.Belt{G.Empty{}, M.one(), M.doze(Nat.is_lt(nap, 60n), nap)}, w, i, k, g, y, n, {==})
    case G.One{+a, +p}:
      move1_good(a, M.lead(p, speed, lim), parts, t, ln, w, i, k, g, n, lo, o, y)
    case G.Two{+a, +p, +b, +q}:
      move2_good(a, M.lead(p, speed, lim), b, q, speed, lim, parts, t, ln, w, i, k, g, n, lo, o, y)
    case G.Three{+a, +p, +b, +q, +c, +r}:
      move3_good(a, M.lead(p, speed, lim), b, q, c, r, speed, lim, parts, t, ln, w, i, k, g, n, lo, o, y)

# ---- Offering to the neighbours ----

def all_g(items: +List<Nat>, +g: Nat) -> Bool:
  match items:
    case Nil{}:
      True{}
    case Con{i, r}:
      Bool.and(Nat.is_eq(i, g), all_g(r, g))

def items_of(o: G.Offer) -> +List<Nat>:
  match o:
    case G.Offer{items, open, skip}:
      items

# Either k isn't among the neighbours, or only the product is on offer.
def fair(+ws: +List<B.Way>, +o: G.Offer, +k: Zone, +g: Nat) -> Bool:
  Bool.or(off_ways(ws, k), Bool.and(off_hubs(ws, k), all_g(items_of(o), g)))

def got_g(m: Maybe<&2, Nat>, +g: Nat) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{i}:
      Nat.is_eq(i, g)

def first_g(yes: Bool, +item: Nat, rest: Unit -> Maybe<&2, Nat>, +g: Nat, a: Yes(Nat.is_eq(item, g)), b: Yes(got_g(rest(Unit{}), g))) -> Yes(got_g(G.first_taken(yes, item, rest), g)):
  match yes:
    case True{}:
      a
    case False{}:
      b

def wanted_g(items: +List<Nat>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot, +g: Nat, +y: Yes(all_g(items, g))) -> Yes(got_g(G.wanted_one(items, parts, cells, f, to, dir), g)):
  match items:
    case Nil{}:
      {==}
    case Con{+i, +r}:
      first_g(G.accepts(3n, parts, cells, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), dir, f, i), i, u => G.wanted_one(r, parts, cells, f, to, dir), g,
        R.and_l(Nat.is_eq(i, g), all_g(r, g), y), wanted_g(r, parts, cells, f, to, dir, g, R.and_r(Nat.is_eq(i, g), all_g(r, g), y)))

def wants_if_g(yes: Bool, +items: +List<Nat>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot, +g: Nat, +y: Yes(all_g(items, g))) -> Yes(got_g(G.wants_if(yes, items, parts, cells, f, to, dir), g)):
  match yes:
    case True{}:
      wanted_g(items, parts, cells, f, to, dir, g, y)
    case False{}:
      {==}

def wants_g(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, o: G.Offer, way: B.Way, +g: Nat, +y: Yes(all_g(items_of(o), g))) -> Yes(got_g(G.wants(parts, cells, f, o, way), g)):
  match o way:
    case G.Offer{+items, +open, +skip} B.Way{+to, +dir}:
      wants_if_g(Bool.and(B.bit(open, dir), Bool.not(B.skipped(skip, to))), items, parts, cells, f, to, dir, g, y)

def due_g(now: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +way: B.Way, +g: Nat, +y: Yes(all_g(items_of(o), g))) -> Yes(got_g(G.due(now, parts, cells, f, o, way), g)):
  match now:
    case True{}:
      wants_g(parts, cells, f, o, way, g, y)
    case False{}:
      {==}

def found_off(item: Maybe<&2, Nat>, way: B.Way, +n: Nat, rest: Unit -> Maybe<&2, G.Found>, +ws: +List<B.Way>, +k: Zone, +g: Nat, +y: Yes(off_ways(way <> ws, k)), z: Yes(ok_found(rest(Unit{}), k, g))) ->
    Yes(ok_found(G.found(item, way, n, rest), k, g)):
  match item way:
    case Some{+i} B.Way{+to, dir}:
      safe_off(Some{to}, i, k, g, R.and_l(off(k, Some{to}), off_ways(ws, k), y))
    case None{} way:
      z

def rest_off(way: B.Way, +ws: +List<B.Way>, +k: Zone, +y: Yes(off_ways(way <> ws, k))) -> Yes(off_ways(ws, k)):
  match way:
    case B.Way{+to, dir}:
      R.and_r(off(k, Some{to}), off_ways(ws, k), y)

def hubs_first(way: B.Way, +ws: +List<B.Way>, +k: Zone) -> Bool:
  match way:
    case B.Way{to, dir}:
      off_hub(k, Some{to})

def hubs_one(way: B.Way, +ws: +List<B.Way>, +k: Zone, +y: Yes(off_hubs(way <> ws, k))) -> M.Both(Yes(hubs_first(way, ws, k)), Yes(off_hubs(ws, k))):
  match way:
    case B.Way{+to, +dir}:
      (R.and_l(off_hub(k, Some{to}), off_hubs(ws, k), y), R.and_r(off_hub(k, Some{to}), off_hubs(ws, k), y))

def found_g(item: Maybe<&2, Nat>, way: B.Way, +n: Nat, rest: Unit -> Maybe<&2, G.Found>, +ws: +List<B.Way>, +k: Zone, +g: Nat, a: Yes(hubs_first(way, ws, k)), y: Yes(got_g(item, g)), z: Yes(ok_found(rest(Unit{}), k, g))) -> Yes(ok_found(G.found(item, way, n, rest), k, g)):
  match item way:
    case Some{+i} B.Way{+to, dir}:
      R.and_i(Bool.or(off_two(k, Some{to}), Nat.is_eq(i, g)), off_hub(k, Some{to}), T.or_r(off_two(k, Some{to}), Nat.is_eq(i, g), y), a)
    case None{} way:
      z

def seek_off(ws: +List<B.Way>, +n: Nat, +turn: Nat, +late: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +k: Zone, +g: Nat, +y: Yes(off_ways(ws, k))) -> Yes(ok_found(G.seek(ws, n, turn, late, parts, cells, f, o), k, g)):
  match ws:
    case Nil{}:
      {==}
    case Con{+way, +r}:
      found_off(G.due(Bool.not(Bool.xor(Nat.is_le(turn, n), late)), parts, cells, f, o, way), way, n, u => G.seek(r, 1n+n, turn, late, parts, cells, f, o), r, k, g, y,
        seek_off(r, 1n+n, turn, late, parts, cells, f, o, k, g, rest_off(way, r, k, y)))

def seek_g(ws: +List<B.Way>, +n: Nat, +turn: Nat, +late: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +k: Zone, +g: Nat, +hs: Yes(off_hubs(ws, k)), +y: Yes(all_g(items_of(o), g))) -> Yes(ok_found(G.seek(ws, n, turn, late, parts, cells, f, o), k, g)):
  match ws:
    case Nil{}:
      {==}
    case Con{+way, +r}:
      +h2 = {hubs_one(way, r, k, hs) : M.Both(Yes(hubs_first(way, r, k)), Yes(off_hubs(r, k)))}
      +b = {Bool.not(Bool.xor(Nat.is_le(turn, n), late)) : Bool}
      found_g(G.due(b, parts, cells, f, o, way), way, n, u => G.seek(r, 1n+n, turn, late, parts, cells, f, o), r, k, g, M.fst(Yes(hubs_first(way, r, k)), Yes(off_hubs(r, k)), h2), due_g(b, parts, cells, f, o, way, g, y),
        seek_g(r, 1n+n, turn, late, parts, cells, f, o, k, g, M.snd(Yes(hubs_first(way, r, k)), Yes(off_hubs(r, k)), h2), y))

def seek_fair(+ws: +List<B.Way>, +n: Nat, +turn: Nat, +late: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +k: Zone, +g: Nat, +y: Yes(fair(ws, o, k, g))) -> Yes(ok_found(G.seek(ws, n, turn, late, parts, cells, f, o), k, g)):
  T.either(off_ways(ws, k), Bool.and(off_hubs(ws, k), all_g(items_of(o), g)), Yes(ok_found(G.seek(ws, n, turn, late, parts, cells, f, o), k, g)), y,
    z => seek_off(ws, n, turn, late, parts, cells, f, o, k, g, z), +z => seek_g(ws, n, turn, late, parts, cells, f, o, k, g, R.and_l(off_hubs(ws, k), all_g(items_of(o), g), z), R.and_r(off_hubs(ws, k), all_g(items_of(o), g), z)))

def early_fair(got: Maybe<&2, G.Found>, +ws: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +k: Zone, +g: Nat, +y: Yes(fair(ws, o, k, g)), z: Yes(ok_found(got, k, g))) ->
    Yes(ok_found(G.or_early(got, ws, turn, parts, cells, f, o), k, g)):
  match got:
    case Some{x}:
      z
    case None{}:
      seek_fair(ws, 0n, turn, False{}, parts, cells, f, o, k, g, y)

def scan_fair(+ws: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +k: Zone, +g: Nat, +y: Yes(fair(ws, o, k, g))) -> Yes(ok_found(G.scan(ws, turn, parts, cells, f, o), k, g)):
  early_fair(G.seek(ws, 0n, turn, True{}, parts, cells, f, o), ws, turn, parts, cells, f, o, k, g, y, seek_fair(ws, 0n, turn, True{}, parts, cells, f, o, k, g, y))

# Something is handed to the neighbour that was found.
def to_found(+parts: +List<G.Part>, +t: B.Tick, +to: Nat, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +s: Yes(safe(Some{to}, item, k, g)), +y: Fit(w, k, g)) ->
    Fit(G.hand(3n, parts, t, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, f, item, w), k, g):
  hand_good(3n, parts, t, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, f, item, w, k, g, lo, lone_at(parts, to, k, lo), seen_at(G.cells_of(w), to, k, g, y), s, y)

def emit_good(got: Maybe<&2, G.Found>, +parts: +List<G.Part>, +t: B.Tick, +f: B.From, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +y: Fit(w, k, g), +z: Yes(ok_found(got, k, g))) -> Yes(ok_sent(G.emit(got, parts, t, f, w), k, g)):
  match got:
    case None{}:
      {==}
    case Some{G.Found{n, +to, +dir, +item}}:
      to_found(parts, t, to, dir, f, item, w, k, g, lo, z, y)

def unload_good(+parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: G.Offer, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +y: Fit(w, k, g), +z: Yes(fair(near, o, k, g))) ->
    Yes(ok_sent(G.unload(parts, t, me, near, turn, o, w), k, g)):
  emit_good(G.scan(near, turn, parts, G.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w, k, g, lo, y, scan_fair(near, turn, parts, G.cells_of(w), B.plain(me), o, k, g, z))

# ---- Machines ----

def makes_g(+near: +List<B.Way>, +m: G.Maker, +k: Zone, +g: Nat, +nh: Yes(off_hubs(near, k)), +y: Yes(Nat.is_eq(G.makes_of(m), g))) -> Yes(fair(near, G.only(G.makes_of(m), None{}), k, g)):
  +a = {Bool.and(Nat.is_eq(G.makes_of(m), g), True{}) : Bool}
  T.or_r(off_ways(near, k), Bool.and(off_hubs(near, k), a), R.and_i(off_hubs(near, k), a, nh, R.and_i(Nat.is_eq(G.makes_of(m), g), True{}, y, {==})))

# Another machine's cell: whatever it holds.
def other(+m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +i: Nat, +k: Zone, +g: Nat, +n: Yes(off(k, Some{i})), +e: Yes(Nat.is_eq(G.makes_of(m), g))) -> Yes(fits(Some{i}, G.Craft{m, held, p, turn}, k, g)):
  R.and_i(Nat.is_eq(G.makes_of(m), g), own(Some{i}, G.Craft{m, held, p, turn}, k, g), e, own_off(Some{i}, G.Craft{m, held, p, turn}, k, g, n))

def crafted_good(out: Maybe<&2, G.Sent>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +i: Nat, +k: Zone, +g: Nat, +n: Yes(off(k, Some{i})), +e: Yes(Nat.is_eq(G.makes_of(m), g)), +y: Fit(w, k, g), +z: Yes(ok_sent(out, k, g))) ->
    Yes(ok(G.crafted(out, m, held, p, turn, w), i, k, g)):
  match out:
    case Some{G.Sent{+j, item, +v}}:
      moved(G.Craft{m, held, p, j}, v, i, k, g, z, other(m, held, p, j, i, k, g, n, e))
    case None{}:
      moved(G.Craft{m, G.more_at(held, G.makes_of(m)), p, turn}, w, i, k, g, y, other(m, G.more_at(held, G.makes_of(m)), p, turn, i, k, g, n, e))

def offload_one_good(+parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, r: G.Moved, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +nh: Yes(off_hubs(near, k)), +n: Yes(off(k, Some{i})), +z: Yes(ok(r, i, k, g))) -> Yes(ok(G.offload_one(parts, t, i, near, r), i, k, g)):
  match r:
    case G.Moved{G.Craft{+m, +held, +p, +turn}, +w}:
      +c = {G.Craft{m, held, p, turn} : G.Cell}
      +y = {R.and_l(good(G.cells_of(w), k, g), fits(Some{i}, c, k, g), z) : Fit(w, k, g)}
      +e = {R.and_l(Nat.is_eq(G.makes_of(m), g), own(Some{i}, c, k, g), R.and_r(good(G.cells_of(w), k, g), fits(Some{i}, c, k, g), z)) : Yes(Nat.is_eq(G.makes_of(m), g))}
      crafted_good(G.unload(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w), m, held, p, turn, w, i, k, g, n, e, y,
        unload_good(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w, k, g, lo, y, makes_g(near, m, k, g, nh, e)))
    case G.Moved{G.Belt{+load, +low, +nap} w}:
      z
    case G.Moved{G.Held{+it, +fr, +gt, +ag, +ts} w}:
      z
    case G.Moved{G.Lanes{+sn, +e1, +n1, +w1, +s1} w}:
      z
    case G.Moved{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} w}:
      z
    case G.Moved{G.Flips{+e1, +n1, +w1, +s1} w}:
      z
    case G.Moved{G.Lift{+tm, +ls, +pp} w}:
      z
    case G.Moved{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} w}:
      z
    case G.Moved{G.Still{} w}:
      z

def offload_good(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +r: G.Moved, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +nh: Yes(off_hubs(near, k)), +o: Yes(off(k, Some{i})), +z: Yes(ok(r, i, k, g))) -> Yes(ok(G.offload(n, parts, t, i, near, r), i, k, g)):
  match n:
    case 0n:
      z
    case 1n+m:
      offload_good(m, parts, t, i, near, G.offload_one(parts, t, i, near, r), k, g, lo, nh, o, offload_one_good(parts, t, i, near, r, k, g, lo, nh, o, z))

def heat_good(unfinished: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +full: U32, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +nh: Yes(off_hubs(near, k)), +o: Yes(off(k, Some{i})),
    +e: Yes(Nat.is_eq(G.makes_of(m), g)), +y: Fit(w, k, g)) -> Yes(ok(G.heat(unfinished, m, held, p, full, turn, parts, t, i, near, w), i, k, g)):
  match unfinished:
    case True{}:
      moved(G.Craft{m, held, M.lower(p, G.whole_of(m)), turn}, w, i, k, g, y, other(m, held, M.lower(p, G.whole_of(m)), turn, i, k, g, o, e))
    case False{}:
      +c = {G.Craft{m, G.paid(held, G.needs_of(m)), M.lower((p - full : U32), G.whole_of(m)), turn} : G.Cell}
      offload_good(G.count_of(m), parts, t, i, near, G.Moved{c, w}, k, g, lo, nh, o, moved(c, w, i, k, g, y, other(m, G.paid(held, G.needs_of(m)), M.lower((p - full : U32), G.whole_of(m)), turn, i, k, g, o, e)))

def cook_good(ready: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +gain: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +nh: Yes(off_hubs(near, k)),
    +c: Yes(fits(Some{i}, G.Craft{m, held, p, turn}, k, g)), +y: Fit(w, k, g), +o: Yes(off(k, Some{i}))) -> Yes(ok(G.cook(ready, m, held, p, turn, gain, full, parts, t, i, near, w), i, k, g)):
  match ready:
    case True{}:
      +q = {M.rounded((p + gain : U32)) : U32}
      heat_good(U32.is_lt(q, full), m, held, q, full, turn, parts, t, i, near, w, k, g, lo, nh, o,
        R.and_l(Nat.is_eq(G.makes_of(m), g), own(Some{i}, G.Craft{m, held, p, turn}, k, g), c), y)
    case False{}:
      moved(G.Craft{m, held, p, turn}, w, i, k, g, y, c)

def dumped_good(out: Maybe<&2, G.Sent>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +i: Nat, +k: Zone, +g: Nat, +nk: Yes(off(k, Some{i})), +c: Yes(fits(Some{i}, G.Craft{m, held, p, turn}, k, g)), +y: Fit(w, k, g), +z: Yes(ok_sent(out, k, g))) ->
    Yes(ok(G.dumped(out, m, held, p, turn, w), i, k, g)):
  match out:
    case Some{G.Sent{+j, item, +v}}:
      moved(G.Craft{m, G.less_at(held, G.makes_of(m)), p, j}, v, i, k, g, z, other(m, G.less_at(held, G.makes_of(m)), p, j, i, k, g, nk, R.and_l(Nat.is_eq(G.makes_of(m), g), own(Some{i}, G.Craft{m, held, p, turn}, k, g), c)))
    case None{}:
      moved(G.Craft{m, held, p, turn}, w, i, k, g, y, c)

def dump_if_good(some: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +nk: Yes(off(k, Some{i})), +nh: Yes(off_hubs(near, k)),
    +c: Yes(fits(Some{i}, G.Craft{m, held, p, turn}, k, g)), +y: Fit(w, k, g)) -> Yes(ok(G.dump_if(some, m, held, p, turn, parts, t, i, near, w), i, k, g)):
  match some:
    case True{}:
      dumped_good(G.unload(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w), m, held, p, turn, w, i, k, g, nk, c, y,
        unload_good(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w, k, g, lo, y, makes_g(near, m, k, g, nh, R.and_l(Nat.is_eq(G.makes_of(m), g), own(Some{i}, G.Craft{m, held, p, turn}, k, g), c))))
    case False{}:
      moved(G.Craft{m, held, p, turn}, w, i, k, g, y, c)

def dump_one_good(+parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, r: G.Moved, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +nk: Yes(off(k, Some{i})), +nh: Yes(off_hubs(near, k)), +z: Yes(ok(r, i, k, g))) -> Yes(ok(G.dump_one(parts, t, i, near, r), i, k, g)):
  match r:
    case G.Moved{G.Craft{+m, +held, +p, +turn}, +w}:
      +c = {G.Craft{m, held, p, turn} : G.Cell}
      dump_if_good(G.needed(G.nth0(held, G.makes_of(m))), m, held, p, turn, parts, t, i, near, w, k, g, lo, nk, nh, R.and_r(good(G.cells_of(w), k, g), fits(Some{i}, c, k, g), z), R.and_l(good(G.cells_of(w), k, g), fits(Some{i}, c, k, g), z))
    case G.Moved{G.Belt{+load, +low, +nap} w}:
      z
    case G.Moved{G.Held{+it, +fr, +gt, +ag, +ts} w}:
      z
    case G.Moved{G.Lanes{+sn, +e1, +n1, +w1, +s1} w}:
      z
    case G.Moved{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} w}:
      z
    case G.Moved{G.Flips{+e1, +n1, +w1, +s1} w}:
      z
    case G.Moved{G.Lift{+tm, +ls, +pp} w}:
      z
    case G.Moved{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} w}:
      z
    case G.Moved{G.Still{} w}:
      z

def dump_all_good(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +r: G.Moved, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +nk: Yes(off(k, Some{i})), +nh: Yes(off_hubs(near, k)), +z: Yes(ok(r, i, k, g))) -> Yes(ok(G.dump_all(n, parts, t, i, near, r), i, k, g)):
  match n:
    case 0n:
      z
    case 1n+m:
      dump_all_good(m, parts, t, i, near, G.dump_one(parts, t, i, near, r), k, g, lo, nk, nh, dump_one_good(parts, t, i, near, r, k, g, lo, nk, nh, z))

def dump_good(fire: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +r: G.Moved, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +nk: Yes(off(k, Some{i})), +nh: Yes(off_hubs(near, k)), +z: Yes(ok(r, i, k, g))) -> Yes(ok(G.dump(fire, parts, t, i, near, r), i, k, g)):
  match fire:
    case False{}:
      z
    case True{}:
      dump_all_good(G.moved_count(r), parts, t, i, near, r, k, g, lo, nk, nh, z)

# ---- Routers and distributors ----

def fair_off(+ws: +List<B.Way>, +o: G.Offer, +k: Zone, +g: Nat, y: Yes(off_ways(ws, k))) -> Yes(fair(ws, o, k, g)):
  T.or_l(off_ways(ws, k), Bool.and(off_hubs(ws, k), all_g(items_of(o), g)), y)

def hub_send_good(go: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +item: Nat, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +j: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})),
    +s: Yes(safe(Some{to}, item, k, g)), +y: Fit(w, k, g)) -> Yes(ok(G.hub_send(go, parts, t, i, item, from, gate, age, turns, j, to, dir, w), i, k, g)):
  match go:
    case True{}:
      moved_off(G.emptied(item, 1n+j, turns), G.hand(3n, parts, t, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, B.plain(i), item, w), i, k, g,
        to_found(parts, t, to, dir, B.plain(i), item, w, k, g, lo, s, y), o, {==})
    case False{}:
      moved_off(G.Held{Some{item}, from, gate, age, turns}, w, i, k, g, y, o, {==})

# What a hub hands on goes to a neighbour, whatever it is.
def off_found(x: Maybe<&2, G.Found>, +k: Zone) -> Bool:
  match x:
    case None{}:
      True{}
    case Some{G.Found{n, to, dir, item}}:
      off(k, Some{to})

def find_off(item: Maybe<&2, Nat>, way: B.Way, +n: Nat, rest: Unit -> Maybe<&2, G.Found>, +ws: +List<B.Way>, +k: Zone, +y: Yes(off_ways(way <> ws, k)), z: Yes(off_found(rest(Unit{}), k))) -> Yes(off_found(G.found(item, way, n, rest), k)):
  match item way:
    case Some{+i} B.Way{+to, dir}:
      R.and_l(off(k, Some{to}), off_ways(ws, k), y)
    case None{} way:
      z

def look_off(ws: +List<B.Way>, +n: Nat, +turn: Nat, +late: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +k: Zone, +y: Yes(off_ways(ws, k))) -> Yes(off_found(G.seek(ws, n, turn, late, parts, cells, f, o), k)):
  match ws:
    case Nil{}:
      {==}
    case Con{+way, +r}:
      find_off(G.due(Bool.not(Bool.xor(Nat.is_le(turn, n), late)), parts, cells, f, o, way), way, n, u => G.seek(r, 1n+n, turn, late, parts, cells, f, o), r, k, y,
        look_off(r, 1n+n, turn, late, parts, cells, f, o, k, rest_off(way, r, k, y)))

def early_off(got: Maybe<&2, G.Found>, +ws: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +k: Zone, +y: Yes(off_ways(ws, k)), z: Yes(off_found(got, k))) ->
    Yes(off_found(G.or_early(got, ws, turn, parts, cells, f, o), k)):
  match got:
    case Some{x}:
      z
    case None{}:
      look_off(ws, 0n, turn, False{}, parts, cells, f, o, k, y)

def scan_off(+ws: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +k: Zone, +y: Yes(off_ways(ws, k))) -> Yes(off_found(G.scan(ws, turn, parts, cells, f, o), k)):
  early_off(G.seek(ws, 0n, turn, True{}, parts, cells, f, o), ws, turn, parts, cells, f, o, k, y, look_off(ws, 0n, turn, True{}, parts, cells, f, o, k, y))

def hub_go_good(got: Maybe<&2, G.Found>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +item: Nat, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +y: Fit(w, k, g),
    +z: Yes(off_found(got, k))) -> Yes(ok(G.hub_go(got, parts, t, i, item, from, gate, age, turns, w), i, k, g)):
  match got:
    case None{}:
      moved_off(G.Held{Some{item}, from, gate, age, turns}, w, i, k, g, y, o, {==})
    case Some{G.Found{+j, +to, +dir, it}}:
      hub_send_good(Bool.or(Nat.is_le(8n, age), Bool.not(G.slow(List.get(&2, G.Part, parts, to)))), parts, t, i, item, from, gate, age, turns, j, to, dir, w, k, g, lo, o, safe_off(Some{to}, item, k, g, z), y)

def hub_good(held: Maybe<&2, Nat>, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})),
    +a: Yes(off_ways(near, k)), +y: Fit(w, k, g)) -> Yes(ok(G.hub(held, from, gate, age, turns, parts, t, i, near, w), i, k, g)):
  match held:
    case None{}:
      moved_off(G.Held{None{}, from, gate, age, turns}, w, i, k, g, y, o, {==})
    case Some{+it}:
      +of = {G.only(it, B.skip_if(gate, from)) : G.Offer}
      hub_go_good(G.scan(near, G.nth0(turns, it), parts, G.cells_of(w), B.plain(i), of), parts, t, i, it, from, gate, Nat.min(8n, 1n+age), turns, w, k, g, lo, o, y,
        scan_off(near, G.nth0(turns, it), parts, G.cells_of(w), B.plain(i), of, k, a))

# ---- Junctions ----

def ripe_good(ripe: Bool, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +s: Yes(safe(to, item, k, g)), +y: Fit(w, k, g)) ->
    Yes(ok_work(G.ripe_give(ripe, parts, t, to, dir, f, item, w), k, g)):
  match ripe:
    case True{}:
      give_good(parts, t, to, dir, f, item, w, k, g, lo, s, y)
    case False{}:
      {==}

def lane_go_good(got: Maybe<&2, G.Work>, +item: Nat, +age: Nat, +rest: +List<G.Parcel>, +w: G.Work, +k: Zone, +g: Nat, y: Fit(w, k, g), z: Yes(ok_work(got, k, g))) -> Yes(ok_passed(G.lane_go(got, item, age, rest, w), k, g)):
  match got:
    case Some{v}:
      z
    case None{}:
      y

def lane_good(q: +List<G.Parcel>, +wait: Nat, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, to)), +y: Fit(w, k, g)) ->
    Yes(ok_passed(G.lane(q, wait, parts, t, to, dir, f, w), k, g)):
  match q:
    case Nil{}:
      y
    case Con{G.Parcel{+item, +age}, +rest}:
      lane_go_good(G.ripe_give(Nat.is_le(wait, age), parts, t, to, dir, f, item, w), item, age, rest, w, k, g, y,
        ripe_good(Nat.is_le(wait, age), parts, t, to, dir, f, item, w, k, g, lo, safe_off(to, item, k, g, o), y))

def cross_s_good(x: G.Passed, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +t: B.Tick, +i: Nat, +k: Zone, +g: Nat, +o: Yes(off(k, Some{i})), y: Yes(ok_passed(x, k, g))) -> Yes(ok(G.cross_s(x, e, n, w, t), i, k, g)):
  match x:
    case G.Passed{+s, +v}:
      moved_off(G.Lanes{B.tock_of(t), G.older(e, 26n), G.older(n, 26n), G.older(w, 26n), G.older(s, 26n)}, v, i, k, g, y, o, {==})

def cross_w_good(x: G.Passed, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +a: Yes(off_four(near, k)),
    +y: Yes(ok_passed(x, k, g))) -> Yes(ok(G.cross_w(x, e, n, s, parts, t, i, near), i, k, g)):
  match x:
    case G.Passed{+w, +v}:
      cross_s_good(G.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(i), v), e, n, w, t, i, k, g, o,
        lane_good(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(i), v, k, g, lo, off_pick(near, Game.South{}, k, a), y))

def cross_n_good(x: G.Passed, +e: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +a: Yes(off_four(near, k)),
    +y: Yes(ok_passed(x, k, g))) -> Yes(ok(G.cross_n(x, e, w, s, parts, t, i, near), i, k, g)):
  match x:
    case G.Passed{+n, +v}:
      cross_w_good(G.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(i), v), e, n, s, parts, t, i, near, k, g, lo, o, a,
        lane_good(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(i), v, k, g, lo, off_pick(near, Game.West{}, k, a), y))

def cross_e_good(x: G.Passed, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +a: Yes(off_four(near, k)),
    +y: Yes(ok_passed(x, k, g))) -> Yes(ok(G.cross_e(x, n, w, s, parts, t, i, near), i, k, g)):
  match x:
    case G.Passed{+e, +v}:
      cross_n_good(G.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(i), v), e, w, s, parts, t, i, near, k, g, lo, o, a,
        lane_good(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(i), v, k, g, lo, off_pick(near, Game.North{}, k, a), y))

def cross_good(+e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +v: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +a: Yes(off_four(near, k)),
    +y: Fit(v, k, g)) -> Yes(ok(G.cross(e, n, w, s, parts, t, i, near, v), i, k, g)):
  cross_e_good(G.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(i), v), n, w, s, parts, t, i, near, k, g, lo, o, a,
    lane_good(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(i), v, k, g, lo, off_pick(near, Game.East{}, k, a), y))

# ---- Bridges and phase conveyors ----

def bridge_out_good(beat: Bool, +q: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +a: Yes(off(k, Some{to})), +y: Fit(w, k, g)) ->
    Yes(ok_passed(G.bridge_out(beat, q, parts, t, i, to, dir, w), k, g)):
  match beat:
    case True{}:
      lane_good(q, 74n, parts, t, Some{to}, dir, B.linked(i), w, k, g, lo, a, y)
    case False{}:
      y

def bridge_done_good(x: G.Passed, +held: +List<Nat>, +take: Nat, +turn: Nat, +i: Nat, +k: Zone, +g: Nat, +o: Yes(off(k, Some{i})), y: Yes(ok_passed(x, k, g))) -> Yes(ok(G.bridge_done(x, held, take, turn), i, k, g)):
  match x:
    case G.Passed{+rest, +v}:
      moved_off(G.Stock{held, take, turn, rest, 0n, False{}}, v, i, k, g, y, o, {==})

def bridge_good(tk: G.Taken, +buffer: +List<G.Parcel>, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +a: Yes(off(k, Some{to})),
    +y: Fit(w, k, g)) -> Yes(ok(G.bridge(tk, buffer, turn, parts, t, i, to, dir, w), i, k, g)):
  match tk:
    case G.Taken{+item, +held, +take}:
      bridge_done_good(G.bridge_out(B.beat_of(t), G.pushed(item, buffer), parts, t, i, to, dir, w), held, take, turn, i, k, g, o,
        bridge_out_good(B.beat_of(t), G.pushed(item, buffer), parts, t, i, to, dir, w, k, g, lo, a, y))

def phase_back_good(got: Maybe<&2, G.Work>, +it: Nat, +held: +List<Nat>, +take: Nat, +turn: Nat, +count: Nat, +w: G.Work, +i: Nat, +k: Zone, +g: Nat, +o: Yes(off(k, Some{i})), +y: Fit(w, k, g), z: Yes(ok_work(got, k, g))) ->
    Yes(ok(G.phase_back(got, it, held, take, turn, count, w), i, k, g)):
  match got:
    case Some{+v}:
      moved_off(G.Stock{held, take, turn, Nil{}, count, True{}}, v, i, k, g, z, o, {==})
    case None{}:
      moved_off(G.Stock{G.more_at(held, it), take, turn, Nil{}, count, True{}}, w, i, k, g, y, o, {==})

def phase_sent_good(tk: G.Taken, +count: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +a: Yes(off(k, Some{to})), +y: Fit(w, k, g)) ->
    Yes(ok(G.phase_sent(tk, count, turn, parts, t, i, to, dir, w), i, k, g)):
  match tk:
    case G.Taken{None{}, +held, +take}:
      moved_off(G.Stock{held, take, turn, Nil{}, count, True{}}, w, i, k, g, y, o, {==})
    case G.Taken{Some{+it}, +held, +take}:
      phase_back_good(G.give(parts, t, Some{to}, dir, B.linked(i), it, w), it, held, take, turn, count, w, i, k, g, o, y, give_good(parts, t, Some{to}, dir, B.linked(i), it, w, k, g, lo, safe_off(Some{to}, it, k, g, a), y))

def phase_go_good(now: Bool, +count: Nat, +take: Nat, +held: +List<Nat>, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})),
    +a: Yes(off(k, Some{to})), +y: Fit(w, k, g)) -> Yes(ok(G.phase_go(now, count, take, held, turn, parts, t, i, to, dir, w), i, k, g)):
  match now:
    case False{}:
      moved_off(G.Stock{held, take, turn, Nil{}, count, True{}}, w, i, k, g, y, o, {==})
    case True{}:
      phase_sent_good(G.take_next(take, held), Nat.sub(count, 2n), turn, parts, t, i, to, dir, w, k, g, lo, o, a, y)

def out_go_good(x: Maybe<&2, G.Sent>, +held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +w: G.Work, +i: Nat, +k: Zone, +g: Nat, +o: Yes(off(k, Some{i})), +y: Fit(w, k, g), z: Yes(ok_sent(x, k, g))) ->
    Yes(ok(G.out_go(x, held, take, turn, buffer, count, w), i, k, g)):
  match x:
    case None{}:
      moved_off(G.Stock{held, take, turn, buffer, count, False{}}, w, i, k, g, y, o, {==})
    case Some{G.Sent{+j, +item, +v}}:
      moved_off(G.stock_less(item, held, take, j, buffer, count), v, i, k, g, z, o, {==})

def hand_out_good(+held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +open: B.Sides, +near: +List<B.Way>, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})),
    +a: Yes(off_ways(near, k)), +y: Fit(w, k, g)) -> Yes(ok(G.hand_out(held, take, turn, buffer, count, parts, t, i, open, near, w), i, k, g)):
  +of = {G.Offer{G.held_items(held, 0n), open, None{}} : G.Offer}
  +got = {G.scan(near, turn, parts, G.cells_of(w), B.plain(i), of) : Maybe<&2, G.Found>}
  out_go_good(G.emit(got, parts, t, B.plain(i), w), held, take, turn, buffer, count, w, i, k, g, o, y,
    emit_good(got, parts, t, B.plain(i), w, k, g, lo, y, scan_fair(near, turn, parts, G.cells_of(w), B.plain(i), of, k, g, fair_off(near, of, k, g, a))))

def span_good(to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +had: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Zone, +g: Nat,
    +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +a: Yes(off_link(to, near, k)), +y: Fit(w, k, g)) -> Yes(ok(G.span(to, phase, powered, open, near, held, take, turn, buffer, count, had, parts, t, i, w), i, k, g)):
  match to phase:
    case None{} phase:
      hand_out_good(held, take, turn, buffer, count, parts, t, i, open, near, w, k, g, lo, o, a, y)
    case Some{B.Way{+j, +d}} False{}:
      bridge_good(G.room_take(Nat.is_lt(G.qlen(buffer), 14n), take, held), G.older(buffer, 74n), turn, parts, t, i, j, d, w, k, g, lo, o, a, y)
    case Some{B.Way{+j, +d}} True{}:
      +c = {Nat.add(count, M.ones(Bool.and(B.warm_of(t), Bool.and(powered, had)))) : Nat}
      phase_go_good(Nat.is_le(2n, c), c, take, held, turn, parts, t, i, j, d, w, k, g, lo, o, a, y)

# ---- Unloaders ----

def off_stats(ss: +List<B.Stat>, +k: Zone) -> Bool:
  match ss:
    case Nil{}:
      True{}
    case Con{B.Stat{to, dir, used, load, gives, takes}, r}:
      Bool.and(off(k, Some{to}), off_stats(r, k))

def off_stat(s: B.Stat, +k: Zone) -> Bool:
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      off(k, Some{to})

def off_maybe(s: Maybe<&2, B.Stat>, +k: Zone) -> Bool:
  match s:
    case None{}:
      True{}
    case Some{x}:
      off_stat(x, k)

def stat_first(s: B.Stat, +r: +List<B.Stat>, +k: Zone, +y: Yes(off_stats(s <> r, k))) -> Yes(off_stat(s, k)):
  match s:
    case B.Stat{+to, dir, used, load, gives, takes}:
      R.and_l(off(k, Some{to}), off_stats(r, k), y)

def stat_rest(s: B.Stat, +r: +List<B.Stat>, +k: Zone, +y: Yes(off_stats(s <> r, k))) -> Yes(off_stats(r, k)):
  match s:
    case B.Stat{+to, dir, used, load, gives, takes}:
      R.and_r(off(k, Some{to}), off_stats(r, k), y)

def stat_cons(s: B.Stat, +r: +List<B.Stat>, +k: Zone, x: Yes(off_stat(s, k)), y: Yes(off_stats(r, k))) -> Yes(off_stats(s <> r, k)):
  match s:
    case B.Stat{+to, dir, used, load, gives, takes}:
      R.and_i(off(k, Some{to}), off_stats(r, k), x, y)

def stats_off(ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +item: Nat, +gr: G.Grain, +k: Zone, +y: Yes(off_partners(ps, k))) -> Yes(off_stats(G.stats(ps, parts, cells, me, item, gr), k)):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, used}, +r}:
      R.and_i(off(k, Some{to}), off_stats(G.stats(r, parts, cells, me, item, gr), k), R.and_l(off(k, Some{to}), off_partners(r, k), y), stats_off(r, parts, cells, me, item, gr, k, R.and_r(off(k, Some{to}), off_partners(r, k), y)))

def off_chosen(c: Maybe<&2, G.Chosen>, +k: Zone) -> Bool:
  match c:
    case None{}:
      True{}
    case Some{G.Chosen{item, ss}}:
      off_stats(ss, k)

def chosen_off(yes: Bool, +item: Nat, +ss: +List<B.Stat>, +k: Zone, y: Yes(off_stats(ss, k))) -> Yes(off_chosen(G.chosen(yes, item, ss), k)):
  match yes:
    case True{}:
      y
    case False{}:
      {==}

def try_off(+ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +item: Nat, +gr: G.Grain, +k: Zone, +y: Yes(off_partners(ps, k))) -> Yes(off_chosen(G.try(ps, parts, cells, me, item, gr), k)):
  chosen_off(B.distinct(G.stats(ps, parts, cells, me, item, gr), False{}, False{}), item, G.stats(ps, parts, cells, me, item, gr), k, stats_off(ps, parts, cells, me, item, gr, k, y))

def or_try_off(a: Maybe<&2, G.Chosen>, b: Unit -> Maybe<&2, G.Chosen>, +k: Zone, x: Yes(off_chosen(a, k)), y: Yes(off_chosen(b(Unit{}), k))) -> Yes(off_chosen(G.or_try(a, b), k)):
  match a:
    case Some{c}:
      x
    case None{}:
      y

def seek_item_off(n: Nat, +i: Nat, +kinds: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +gr: G.Grain, +k: Zone, +y: Yes(off_partners(ps, k))) -> Yes(off_chosen(G.seek_item(n, i, kinds, ps, parts, cells, me, gr), k)):
  match n:
    case 0n:
      {==}
    case 1n++m:
      or_try_off(G.try(ps, parts, cells, me, i, gr), u => G.seek_item(m, G.wrapped(i, kinds), kinds, ps, parts, cells, me, gr), k, try_off(ps, parts, cells, me, i, gr, k, y), seek_item_off(m, G.wrapped(i, kinds), kinds, ps, parts, cells, me, gr, k, y))

def choose_off(set: Maybe<&2, Nat>, +last: Nat, +kinds: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +gr: G.Grain, +k: Zone, +y: Yes(off_partners(ps, k))) -> Yes(off_chosen(G.choose(set, last, kinds, ps, parts, cells, me, gr), k)):
  match set:
    case Some{+item}:
      try_off(ps, parts, cells, me, item, gr, k, y)
    case None{}:
      seek_item_off(kinds, G.wrapped(last, kinds), kinds, ps, parts, cells, me, gr, k, y)

def bump_off(ss: +List<B.Stat>, +k: Zone, +y: Yes(off_stats(ss, k))) -> Yes(off_stats(B.bump(ss), k)):
  match ss:
    case Nil{}:
      {==}
    case Con{B.Stat{+to, dir, used, load, gives, takes}, +r}:
      R.and_i(off(k, Some{to}), off_stats(B.bump(r), k), R.and_l(off(k, Some{to}), off_stats(r, k), y), bump_off(r, k, R.and_r(off(k, Some{to}), off_stats(r, k), y)))

def ins_off(yes: Bool, +x: B.Stat, +e: B.Stat, +rest: +List<B.Stat>, more: Unit -> +List<B.Stat>, +k: Zone, +a: Yes(off_stat(x, k)), +y: Yes(off_stats(e <> rest, k)), z: Yes(off_stats(more(Unit{}), k))) -> Yes(off_stats(B.ins(yes, x, e, rest, more), k)):
  match yes:
    case True{}:
      stat_cons(x, e <> rest, k, a, y)
    case False{}:
      +m = {more(Unit{}) : +List<B.Stat>}
      stat_cons(e, m, k, stat_first(e, rest, k, y), z)

def insert_off(+full: Nat, +x: B.Stat, ss: +List<B.Stat>, +k: Zone, +a: Yes(off_stat(x, k)), +y: Yes(off_stats(ss, k))) -> Yes(off_stats(G.insert(full, x, ss), k)):
  match ss:
    case Nil{}:
      stat_cons(x, Nil{}, k, a, {==})
    case Con{+e, +r}:
      ins_off(G.before(full, x, e), x, e, r, u => G.insert(full, x, r), k, a, y, insert_off(full, x, r, k, a, stat_rest(e, r, k, y)))

def sort_off(+full: Nat, ss: +List<B.Stat>, +acc: +List<B.Stat>, +k: Zone, +y: Yes(off_stats(ss, k)), +z: Yes(off_stats(acc, k))) -> Yes(off_stats(G.sort(full, ss, acc), k)):
  match ss:
    case Nil{}:
      z
    case Con{+s, +r}:
      sort_off(full, r, G.insert(full, s, acc), k, stat_rest(s, r, k, y), insert_off(full, s, acc, k, stat_first(s, r, k, y), z))

def first_off(yes: Bool, +s: B.Stat, rest: Unit -> Maybe<&2, B.Stat>, +k: Zone, x: Yes(off_stat(s, k)), y: Yes(off_maybe(rest(Unit{}), k))) -> Yes(off_maybe(B.first_if(yes, s, rest), k)):
  match yes:
    case True{}:
      x
    case False{}:
      y

def taker_off(ss: +List<B.Stat>, +k: Zone, +y: Yes(off_stats(ss, k))) -> Yes(off_maybe(B.first_taker(ss), k)):
  match ss:
    case Nil{}:
      {==}
    case Con{+s, +r}:
      first_off(B.takes_of(s), s, u => B.first_taker(r), k, stat_first(s, r, k, y), taker_off(r, k, stat_rest(s, r, k, y)))

def last_off(later: Maybe<&2, B.Stat>, yes: Bool, +s: B.Stat, +k: Zone, x: Yes(off_stat(s, k)), y: Yes(off_maybe(later, k))) -> Yes(off_maybe(B.last_if(later, yes, s), k)):
  match later yes:
    case Some{v} yes:
      y
    case None{} True{}:
      x
    case None{} False{}:
      {==}

def giver_off(ss: +List<B.Stat>, +k: Zone, +y: Yes(off_stats(ss, k))) -> Yes(off_maybe(B.last_giver(ss), k)):
  match ss:
    case Nil{}:
      {==}
    case Con{+s, +r}:
      last_off(B.last_giver(r), B.gives_of(s), s, k, stat_first(s, r, k, y), giver_off(r, k, stat_rest(s, r, k, y)))

def kept_off(ss: +List<B.Stat>, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +k: Zone, +y: Yes(off_stats(ss, k))) -> Yes(off_partners(B.kept(ss, a, b), k)):
  match ss:
    case Nil{}:
      {==}
    case Con{B.Stat{+to, dir, used, load, gives, takes}, +r}:
      R.and_i(off(k, Some{to}), off_partners(B.kept(r, a, b), k), R.and_l(off(k, Some{to}), off_stats(r, k), y), kept_off(r, a, b, k, R.and_r(off(k, Some{to}), off_stats(r, k), y)))

def ranks_go_off(ps: +List<B.Partner>, +all: +List<B.Partner>, +k: Zone, +y: Yes(off_partners(ps, k))) -> Yes(off_partners(B.ranks.go(ps, all), k)):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, dir, used}, +r}:
      R.and_i(off(k, Some{to}), off_partners(B.ranks.go(r, all), k), R.and_l(off(k, Some{to}), off_partners(r, k), y), ranks_go_off(r, all, k, R.and_r(off(k, Some{to}), off_partners(r, k), y)))

def lift_fits(+timer: U32, +item: Nat, +ps: +List<B.Partner>, +i: Nat, +k: Zone, +g: Nat, +o: Yes(off(k, Some{i})), y: Yes(off_partners(ps, k))) -> Yes(fits(Some{i}, G.Lift{timer, item, ps}, k, g)):
  R.and_i(Bool.or(Bool.not(off_hub(k, Some{i})), off_partners(ps, k)), own(Some{i}, G.Lift{timer, item, ps}, k, g), T.or_r(Bool.not(off_hub(k, Some{i})), off_partners(ps, k), y), own_off(Some{i}, G.Lift{timer, item, ps}, k, g, o))

def kept_fits(+timer: U32, +item: Nat, +ss: +List<B.Stat>, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +i: Nat, +k: Zone, +g: Nat, +o: Yes(off(k, Some{i})), +y: Yes(off_stats(ss, k))) -> Yes(fits(Some{i}, G.Lift{timer, item, B.ranks(B.kept(ss, a, b))}, k, g)):
  lift_fits(timer, item, B.ranks(B.kept(ss, a, b)), i, k, g, o, ranks_go_off(B.kept(ss, a, b), B.kept(ss, a, b), k, kept_off(ss, a, b, k, y)))

# A block other than k gives an item to an unloader.
def less_one_fits(c: Maybe<&2, G.Cell>, +item: Nat, +from: Nat, +k: Zone, +g: Nat, +o: Yes(off(k, Some{from})), +y: Yes(fits_at(Some{from}, c, k, g))) -> Yes(fits_at(Some{from}, G.less_one(c, item), k, g)):
  match c:
    case Some{G.Craft{+m, +held, +p, +turn}}:
      other(m, G.less_at(held, item), p, turn, from, k, g, o, R.and_l(Nat.is_eq(G.makes_of(m), g), own(Some{from}, G.Craft{m, held, p, turn}, k, g), y))
    case Some{G.Tray{+last, +count, +full, +cool, +warm, +turn}}:
      fit_off(Some{from}, G.Tray{last, Nat.sub(count, 1n), Nat.is_lt(1n, count), cool, warm, turn}, k, g, o, {==})
    case None{}:
      {==}
    case Some{G.Belt{+load, +low, +nap}}:
      {==}
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      {==}
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      {==}
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      {==}
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      {==}
    case Some{G.Lift{+tm, +ls, +pp}}:
      {==}
    case Some{G.Still{}}:
      {==}

def lifted_good(got: Maybe<&2, G.Work>, +from: Nat, +to: Nat, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +w: G.Work, +i: Nat, +k: Zone, +g: Nat, +o: Yes(off(k, Some{i})), +a: Yes(off(k, Some{from})), +b: Yes(off_stats(ss, k)), +y: Fit(w, k, g),
    +z: Yes(ok_work(got, k, g))) -> Yes(ok(G.lifted(got, from, to, item, ss, now, full, w), i, k, g)):
  match got:
    case None{}:
      moved(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, G.lose(w), i, k, g, lose_good(w, k, g, y), kept_fits(M.lower(now, full), item, ss, None{}, None{}, i, k, g, o, b))
    case Some{+v}:
      +c = {G.less_one(G.cell_at(G.cells_of(v), Some{from}), item) : Maybe<&2, G.Cell>}
      moved(G.Lift{(now - full : U32), item, B.ranks(B.kept(ss, Some{from}, Some{to}))}, G.stored(c, False{}, Some{from}, v), i, k, g,
        stored_good(c, False{}, Some{from}, v, k, g, z, less_one_fits(G.cell_at(G.cells_of(v), Some{from}), item, from, k, g, a, seen(G.cells_of(v), Some{from}, k, g, z))),
        kept_fits((now - full : U32), item, ss, Some{from}, Some{to}, i, k, g, o, b))

def moving_good(yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +c: Yes(off(k, Some{to})),
    +a: Yes(off(k, Some{from})), +b: Yes(off_stats(ss, k)), +y: Fit(w, k, g)) -> Yes(ok(G.moving(yes, to, dir, from, item, ss, now, full, parts, t, i, w), i, k, g)):
  match yes:
    case True{}:
      lifted_good(G.give(parts, t, Some{to}, dir, B.plain(i), item, w), from, to, item, ss, now, full, w, i, k, g, o, a, b, y, give_good(parts, t, Some{to}, dir, B.plain(i), item, w, k, g, lo, safe_off(Some{to}, item, k, g, c), y))
    case False{}:
      moved(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, w, i, k, g, y, kept_fits(M.lower(now, full), item, ss, None{}, None{}, i, k, g, o, b))

def move_good(to: Maybe<&2, B.Stat>, from: Maybe<&2, B.Stat>, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +c: Yes(off_maybe(to, k)),
    +a: Yes(off_maybe(from, k)), +b: Yes(off_stats(ss, k)), +y: Fit(w, k, g)) -> Yes(ok(G.move(to, from, item, ss, now, full, parts, t, i, w), i, k, g)):
  match to from:
    case Some{B.Stat{+tk, +td, tu, +tl, tg, tt}} Some{B.Stat{+fk, fd, fu, +fl, fg, +ft}}:
      moving_good(Bool.or(Bool.not(Nat.is_eq(fl, tl)), Bool.not(ft)), tk, td, fk, item, ss, now, full, parts, t, i, w, k, g, lo, o, c, a, b, y)
    case None{} from:
      moved(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, w, i, k, g, y, kept_fits(M.lower(now, full), item, ss, None{}, None{}, i, k, g, o, b))
    case Some{B.Stat{tk, td, tu, tl, tg, tt}} None{}:
      moved(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, w, i, k, g, y, kept_fits(M.lower(now, full), item, ss, None{}, None{}, i, k, g, o, b))

def act_good(c: Maybe<&2, G.Chosen>, +gr: G.Grain, +now: U32, +full: U32, +last: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +a: Yes(off_partners(ps, k)),
    +b: Yes(off_chosen(c, k)), +y: Fit(w, k, g)) -> Yes(ok(G.act(c, gr, now, full, last, ps, parts, t, i, w), i, k, g)):
  match c:
    case None{}:
      moved(G.Lift{M.lower(now, full), last, ps}, w, i, k, g, y, lift_fits(M.lower(now, full), last, ps, i, k, g, o, a))
    case Some{G.Chosen{+item, +ss}}:
      +so = {G.sort(G.full_of(gr), B.bump(ss), Nil{}) : +List<B.Stat>}
      +z = {sort_off(G.full_of(gr), B.bump(ss), Nil{}, k, bump_off(ss, k, b), {==}) : Yes(off_stats(so, k))}
      move_good(B.first_taker(so), B.last_giver(so), item, so, now, full, parts, t, i, w, k, g, lo, o, taker_off(so, k, z), giver_off(so, k, z), z, y)

def lifting_good(few: Bool, wait: Bool, +set: Maybe<&2, Nat>, +kinds: Nat, +gr: G.Grain, +timer: U32, +now: U32, +full: U32, +last: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)),
    +o: Yes(off(k, Some{i})), +a: Yes(off_partners(ps, k)), +y: Fit(w, k, g)) -> Yes(ok(G.lifting(few, wait, set, kinds, gr, timer, now, full, last, ps, parts, t, i, w), i, k, g)):
  match few wait:
    case True{} wait:
      moved(G.Lift{timer, last, ps}, w, i, k, g, y, lift_fits(timer, last, ps, i, k, g, o, a))
    case False{} True{}:
      moved(G.Lift{now, last, ps}, w, i, k, g, y, lift_fits(now, last, ps, i, k, g, o, a))
    case False{} False{}:
      act_good(G.choose(set, last, kinds, ps, parts, G.cells_of(w), i, gr), gr, now, full, last, ps, parts, t, i, w, k, g, lo, o, a, choose_off(set, last, kinds, ps, parts, G.cells_of(w), i, gr, k, a), y)

# ---- Plastanium conveyors ----

def tray_plain(+last: Maybe<&2, Nat>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +w: G.Work, +i: Nat, +k: Zone, +g: Nat, +o: Yes(off(k, Some{i})), +y: Fit(w, k, g)) -> Yes(ok(G.Moved{G.Tray{last, count, full, cool, warm, turn}, w}, i, k, g)):
  moved_off(G.Tray{last, count, full, cool, warm, turn}, w, i, k, g, y, o, {==})

def tray_done_good(done: Bool, +j: Nat, +v: G.Work, more: Nat -> G.Work -> G.Moved, +i: Nat, +k: Zone, +g: Nat, +o: Yes(off(k, Some{i})), +y: Fit(v, k, g), z: Yes(ok(more(j, v), i, k, g))) -> Yes(ok(G.tray_done(done, j, v, more), i, k, g)):
  match done:
    case True{}:
      tray_plain(None{}, 0n, False{}, 0n, 0n, j, v, i, k, g, o, y)
    case False{}:
      z

def poured_good(out: Maybe<&2, G.Sent>, +last: Maybe<&2, Nat>, +count: Nat, +turn: Nat, +w: G.Work, more: Nat -> G.Work -> G.Moved, +i: Nat, +k: Zone, +g: Nat, +o: Yes(off(k, Some{i})), +y: Fit(w, k, g), +z: Yes(ok_sent(out, k, g)),
    f: @+j:Nat -> @+v:G.Work -> Fit(v, k, g) -> Yes(ok(more(j, v), i, k, g))) -> Yes(ok(G.poured(out, last, count, turn, w, more), i, k, g)):
  match out:
    case None{}:
      tray_plain(last, count, True{}, 0n, 0n, turn, w, i, k, g, o, y)
    case Some{G.Sent{+j, item, +v}}:
      tray_done_good(Nat.is_eq(count, 1n), j, v, more, i, k, g, o, z, f(j, v, z))

def pour_out_good(fuel: Nat, +last: Maybe<&2, Nat>, +count: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +a: Yes(off_ways(near, k)),
    +y: Fit(w, k, g)) -> Yes(ok(G.pour_out(fuel, last, count, turn, parts, t, i, near, w), i, k, g)):
  match fuel:
    case 0n:
      tray_plain(last, count, True{}, 0n, 0n, turn, w, i, k, g, o, y)
    case 1n++p:
      poured_good(G.unload(parts, t, i, near, turn, G.tray_offer(last), w), last, count, turn, w, j => v => G.pour_out(p, last, Nat.sub(count, 1n), j, parts, t, i, near, v), i, k, g, o, y,
        unload_good(parts, t, i, near, turn, G.tray_offer(last), w, k, g, lo, y, fair_off(near, G.tray_offer(last), k, g, a)),
        +j => +v => +z => pour_out_good(p, last, Nat.sub(count, 1n), j, parts, t, i, near, v, k, g, lo, o, a, z))

def pass_to_good(front: Maybe<&2, Nat>, part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, +last: Maybe<&2, Nat>, +count: Nat, +warm: Nat, +turn: Nat, +w: G.Work, +i: Nat, +k: Zone, +g: Nat, +o: Yes(off(k, Some{i})), +a: Yes(off(k, front)), +y: Fit(w, k, g)) ->
    Yes(ok(G.pass_to(front, part, cell, last, count, warm, turn, w), i, k, g)):
  match front:
    case None{}:
      tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
    case Some{+j}:
      match part:
        case Some{G.Stack{d2, f2, n2}}:
          match cell:
            case Some{G.Tray{l2, +c2, True{}, cool2, warm2, +t2}}:
              tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
            case Some{G.Tray{l2, +c2, False{}, cool2, warm2, +t2}}:
              +c = {G.Tray{last, Nat.add(c2, count), True{}, 16n, 0n, t2} : G.Cell}
              tray_plain(last, 0n, False{}, 30n, 15n, turn, G.put(j, c, False{}, w), i, k, g, o, put_good(j, c, False{}, w, k, g, y, fit_off(Some{j}, c, k, g, a, {==})))
            case None{}:
              tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
            case Some{G.Belt{+load, +low, +nap}}:
              tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
            case Some{G.Craft{+mk, +hd, +pg, +tn}}:
              tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
            case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
              tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
            case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
              tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
            case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
              tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
            case Some{G.Flips{+e1, +n1, +w1, +s1}}:
              tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
            case Some{G.Lift{+tm, +ls, +pp}}:
              tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
            case Some{G.Still{}}:
              tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
        case None{}:
          tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
        case Some{G.Hub{+nr}}:
          tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
        case Some{G.Cross{+nr}}:
          tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
        case Some{G.Gate{+kd, +it, +nr}}:
          tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
        case Some{G.Sink{+gl}}:
          tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
        case Some{G.Fixed{}}:
          tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)

def pass_on_good(go: Bool, +front: Maybe<&2, Nat>, +last: Maybe<&2, Nat>, +count: Nat, +warm: Nat, +turn: Nat, +parts: +List<G.Part>, +w: G.Work, +i: Nat, +k: Zone, +g: Nat, +o: Yes(off(k, Some{i})), +a: Yes(off(k, front)), +y: Fit(w, k, g)) ->
    Yes(ok(G.pass_on(go, front, last, count, warm, turn, parts, w), i, k, g)):
  match go:
    case False{}:
      tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
    case True{}:
      pass_to_good(front, G.part_at(parts, front), G.cell_at(G.cells_of(w), front), last, count, warm, turn, w, i, k, g, o, a, y)

def hauling_good(go: Bool, dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, Nat>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)),
    +o: Yes(off(k, Some{i})), +a: Yes(off(k, front)), +b: Yes(off_ways(near, k)), +y: Fit(w, k, g)) -> Yes(ok(G.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w), i, k, g)):
  match go dock:
    case False{} dock:
      tray_plain(last, count, full, cool, warm, turn, w, i, k, g, o, y)
    case True{} B.Unloads{}:
      pour_out_good(count, last, count, turn, parts, t, i, near, w, k, g, lo, o, b, y)
    case True{} B.Loads{}:
      pass_on_good(Nat.is_lt(9n, count), front, last, count, warm, turn, parts, w, i, k, g, o, a, y)
    case True{} B.Hauls{}:
      pass_on_good(True{}, front, last, count, warm, turn, parts, w, i, k, g, o, a, y)

# ---- One update of any block ----

def partners_off(+timer: U32, +last: Nat, +ps: +List<B.Partner>, +i: Nat, +k: Zone, +g: Nat, +o: Yes(off(k, Some{i})), +h: Yes(fits(Some{i}, G.Lift{timer, last, ps}, k, g))) -> Yes(off_partners(ps, k)):
  leaves(off_hub(k, Some{i}), off_partners(ps, k), R.and_l(fine(Some{i}, G.Lift{timer, last, ps}, k, g), own(Some{i}, G.Lift{timer, last, ps}, k, g), h), R.and_r(off_two(k, Some{i}), off_hub(k, Some{i}), o))

def update_good(part: Maybe<&2, G.Part>, c: G.Cell, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +a: Yes(avoids_at(part, k)), +h: Yes(fits(Some{i}, c, k, g)), +y: Fit(w, k, g)) ->
    Yes(ok(G.update(part, c, parts, t, i, w), i, k, g)):
  match part:
    case None{}:
      moved(c, w, i, k, g, y, h)
    case Some{G.Track{+speed, armored, +rot, +front, +aligned}}:
      match c:
        case G.Belt{+load, +low, +nap}:
          roll_good(load, nap, speed, G.limit(aligned, front, G.cells_of(w)), parts, t, B.Lane{i, front, rot}, w, i, k, g, o, lo, a, y)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, g, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, g, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, g, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, g, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, g, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, g, y, h)
    case Some{G.Oven{+powered, +late, +gain, +full, +near}}:
      match c:
        case G.Craft{+m, +held, +p, +turn}:
          +b = {Bool.and(powered, Bool.and(Bool.or(Bool.not(late), B.warm_of(t)), G.has_room(m, G.nth0(held, G.makes_of(m))))) : Bool}
          +r = {Bool.and(b, G.affords(held, G.needs_of(m))) : Bool}
          dump_good(B.fire_of(t), parts, t, i, near, G.cook(r, m, held, p, turn, gain, full, parts, t, i, near, w), k, g, lo, o, a,
            cook_good(r, m, held, p, turn, gain, full, parts, t, i, near, w, k, g, lo, a, h, y, o))
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, g, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, g, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, g, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, g, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, g, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, g, y, h)
    case Some{G.Hub{+near}}:
      match c:
        case G.Held{+held, +from, +gate, +age, +turns}:
          hub_good(held, from, gate, age, turns, parts, t, i, near, w, k, g, lo, o, a, y)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, g, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, g, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, g, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, g, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, g, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, g, y, h)
    case Some{G.Cross{+near}}:
      match c:
        case G.Lanes{+sn, +e, +n, +w2, +s}:
          cross_good(e, n, w2, s, parts, t, i, near, w, k, g, lo, o, a, y)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, g, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, g, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, g, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, g, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, g, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, g, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, g, y, h)
    case Some{G.Span{+phase, +powered, +to, +open, +near}}:
      match c:
        case G.Stock{+held, +take, +turn, +buffer, +count, +had}:
          span_good(to, phase, powered, open, near, held, take, turn, buffer, count, had, parts, t, i, w, k, g, lo, o, a, y)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, g, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, g, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, g, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, g, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, g, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, g, y, h)
    case Some{G.Lifter{+set, +kinds, +grain, +unit, +full}}:
      match c:
        case G.Lift{+timer, +last, +ps}:
          +now = {(timer + unit : U32) : U32}
          lifting_good(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt(now, full), set, kinds, grain, timer, now, full, last, ps, parts, t, i, w, k, g, lo, o,
            partners_off(timer, last, ps, i, k, g, o, h), y)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, g, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, g, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, g, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, g, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, g, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, g, y, h)
    case Some{G.Stack{+dock, +front, +near}}:
      match c:
        case G.Tray{+last, +count, +full, +cool, +warm, +turn}:
          hauling_good(Bool.and(full, Nat.is_eq(Nat.sub(cool, 1n), 0n)), dock, front, near, last, count, full, Nat.sub(cool, 1n), Nat.sub(warm, 1n), turn, parts, t, i, w, k, g, lo, o,
            R.and_l(off(k, front), off_ways(near, k), a), R.and_r(off(k, front), off_ways(near, k), a), y)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, g, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, g, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, g, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, g, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, g, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, g, y, h)
    case None{}:
      moved(c, w, i, k, g, y, h)
    case Some{G.Gate{+kd, +it, +nr}}:
      moved(c, w, i, k, g, y, h)
    case Some{G.Sink{+gl}}:
      moved(c, w, i, k, g, y, h)
    case Some{G.Fixed{}}:
      moved(c, w, i, k, g, y, h)

# ---- In the zone nothing moves ----

def is_stack(p: Maybe<&2, G.Part>) -> Bool:
  match p:
    case Some{G.Stack{dock, front, near}}:
      True{}
    case o:
      False{}

# None of the blocks beside the hub is a plastanium conveyor.
def flat(bs: +List<Nat>, +parts: +List<G.Part>) -> Bool:
  match bs:
    case Nil{}:
      True{}
    case Con{b, r}:
      Bool.and(Bool.not(is_stack(List.get(&2, G.Part, parts, b))), flat(r, parts))

# None of them is a machine.
def all_clean(bs: +List<Nat>, +cs: +List<G.Cell>) -> Bool:
  match bs:
    case Nil{}:
      True{}
    case Con{b, r}:
      Bool.and(KD.clean(cs, b), all_clean(r, cs))

def zero_nth(held: +List<Nat>, i: Nat, +y: Yes(zero(held))) -> {G.nth0(held, i) == 0n : Nat}:
  match held i:
    case Nil{} i:
      {==}
    case Con{+h, +r} 0n:
      A.eq_of_is_eq(h, 0n, R.and_l(Nat.is_eq(h, 0n), zero(r), y))
    case Con{+h, +r} 1n+j:
      zero_nth(r, j, R.and_r(Nat.is_eq(h, 0n), zero(r), y))

def dump_same(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +e: {G.needed(G.nth0(held, G.makes_of(m))) == False{} : Bool}) ->
    {G.dump_all(n, parts, t, i, near, G.Moved{G.Craft{m, held, p, turn}, w}) == G.Moved{G.Craft{m, held, p, turn}, w} : G.Moved}:
  match n:
    case 0n:
      {==}
    case 1n+q:
      %Equal.sym(Bool, G.needed(G.nth0(held, G.makes_of(m))), False{}, e) : {G.dump_all(q, parts, t, i, near, G.dump_if(_, m, held, p, turn, parts, t, i, near, w)) == G.Moved{G.Craft{m, held, p, turn}, w} : G.Moved}
      dump_same(q, parts, t, i, near, m, held, p, turn, w, e)

def fire_same(fire: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +e: {G.needed(G.nth0(held, G.makes_of(m))) == False{} : Bool}) ->
    {G.dump(fire, parts, t, i, near, G.Moved{G.Craft{m, held, p, turn}, w}) == G.Moved{G.Craft{m, held, p, turn}, w} : G.Moved}:
  match fire:
    case False{}:
      {==}
    case True{}:
      dump_same(G.count_of(m), parts, t, i, near, m, held, p, turn, w, e)

def and_false(a: Bool, b: Bool, y: Yes(Bool.not(b))) -> {Bool.and(a, b) == False{} : Bool}:
  match a b:
    case True{} True{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(y))
    case True{} False{}:
      {==}
    case False{} b:
      {==}

def oven_same(+b: Bool, +gain: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +g: Nat, +y: Yes(idle(G.Craft{m, held, p, turn}, g))) ->
    {G.dump(B.fire_of(t), parts, t, i, near, G.cook(Bool.and(b, G.affords(held, G.needs_of(m))), m, held, p, turn, gain, full, parts, t, i, near, w)) == G.Moved{G.Craft{m, held, p, turn}, w} : G.Moved}:
  +n = {Bool.not(G.needed(G.nth0(G.needs_of(m), g))) : Bool}
  +na = {Bool.not(G.affords(held, G.needs_of(m))) : Bool}
  +z = {R.and_l(zero(held), Bool.and(Bool.and(n, na), unmoved(m, p)), y) : Yes(zero(held))}
  +a = {R.and_r(n, na, R.and_l(Bool.and(n, na), unmoved(m, p), R.and_r(zero(held), Bool.and(Bool.and(n, na), unmoved(m, p)), y))) : Yes(na)}
  +c = {Bool.and(b, G.affords(held, G.needs_of(m))) : Bool}
  %Equal.sym(Bool, c, False{}, and_false(b, G.affords(held, G.needs_of(m)), a)) : {G.dump(B.fire_of(t), parts, t, i, near, G.cook(_, m, held, p, turn, gain, full, parts, t, i, near, w)) == G.Moved{G.Craft{m, held, p, turn}, w} : G.Moved}
  fire_same(B.fire_of(t), parts, t, i, near, m, held, p, turn, w, Equal.cong(Nat, Bool, x => G.needed(x), G.nth0(held, G.makes_of(m)), 0n, zero_nth(held, G.makes_of(m), z)))

# An empty machine whose inputs are missing stays as it is.
def idle_same(c: G.Cell, part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +g: Nat, +y: Yes(idle(c, g))) -> {G.update(part, c, parts, t, i, w) == G.Moved{c, w} : G.Moved}:
  match c:
    case G.Belt{+load, +low, +nap}:
      Empty.absurd({G.update(part, G.Belt{load, low, nap}, parts, t, i, w) == G.Moved{G.Belt{load, low, nap}, w} : G.Moved}, M.clash(y))
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      Empty.absurd({G.update(part, G.Held{it, fr, gt, ag, ts}, parts, t, i, w) == G.Moved{G.Held{it, fr, gt, ag, ts}, w} : G.Moved}, M.clash(y))
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      Empty.absurd({G.update(part, G.Lanes{sn, e1, n1, w1, s1}, parts, t, i, w) == G.Moved{G.Lanes{sn, e1, n1, w1, s1}, w} : G.Moved}, M.clash(y))
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      Empty.absurd({G.update(part, G.Stock{hd, tk, tn, bf, ct, hh}, parts, t, i, w) == G.Moved{G.Stock{hd, tk, tn, bf, ct, hh}, w} : G.Moved}, M.clash(y))
    case G.Flips{+e1, +n1, +w1, +s1}:
      Empty.absurd({G.update(part, G.Flips{e1, n1, w1, s1}, parts, t, i, w) == G.Moved{G.Flips{e1, n1, w1, s1}, w} : G.Moved}, M.clash(y))
    case G.Lift{+tm, +ls, +pp}:
      Empty.absurd({G.update(part, G.Lift{tm, ls, pp}, parts, t, i, w) == G.Moved{G.Lift{tm, ls, pp}, w} : G.Moved}, M.clash(y))
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      Empty.absurd({G.update(part, G.Tray{ls, ct, fl, cl, wm, tn}, parts, t, i, w) == G.Moved{G.Tray{ls, ct, fl, cl, wm, tn}, w} : G.Moved}, M.clash(y))
    case G.Still{}:
      Empty.absurd({G.update(part, G.Still{}, parts, t, i, w) == G.Moved{G.Still{}, w} : G.Moved}, M.clash(y))
    case G.Craft{+m, +held, +p, +turn}:
      match part:
        case Some{G.Oven{+powered, +late, +gain, +full, +near}}:
          oven_same(Bool.and(powered, Bool.and(Bool.or(Bool.not(late), B.warm_of(t)), G.has_room(m, G.nth0(held, G.makes_of(m))))), gain, full, parts, t, i, near, m, held, p, turn, w, g, y)
        case None{}:
          {==}
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          {==}
        case Some{G.Hub{+nr}}:
          {==}
        case Some{G.Cross{+nr}}:
          {==}
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          {==}
        case Some{G.Gate{+kd, +it, +nr}}:
          {==}
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          {==}
        case Some{G.Stack{+dk, +fr, +nr}}:
          {==}
        case Some{G.Sink{+gl}}:
          {==}
        case Some{G.Fixed{}}:
          {==}

# The hub's update leaves an empty cell and the rest as it was.
def Quiet(r: G.Moved, +w: G.Work, +k: Zone) -> Type:
  match r:
    case G.Moved{c, v}:
      M.Both(Yes(blank(c, k)), {v == w : G.Work})

def no_kept(held: +List<Nat>, +j: Nat, +start: Nat, +late: Bool, +y: Yes(zero(held))) -> {G.next_held(held, j, start, late) == None{} : Maybe<&2, Nat>}:
  match held:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      %Equal.sym(Nat, h, 0n, A.eq_of_is_eq(h, 0n, R.and_l(Nat.is_eq(h, 0n), zero(r), y))) : {G.held_or(Bool.and(G.needed(_), Bool.not(Bool.xor(Nat.is_le(start, j), late))), j, u => G.next_held(r, 1n+j, start, late)) == None{} : Maybe<&2, Nat>}
      no_kept(r, 1n+j, start, late, R.and_r(Nat.is_eq(h, 0n), zero(r), y))

def none_taken(+take: Nat, +held: +List<Nat>, +y: Yes(zero(held))) -> {G.take_next(take, held) == G.Taken{None{}, held, take} : G.Taken}:
  %Equal.sym(Maybe<&2, Nat>, G.next_held(held, 0n, take, True{}), None{}, no_kept(held, 0n, take, True{}, y)) : {G.taken_at(G.or_before(_, held, take), held, take) == G.Taken{None{}, held, take} : G.Taken}
  %Equal.sym(Maybe<&2, Nat>, G.next_held(held, 0n, take, False{}), None{}, no_kept(held, 0n, take, False{}, y)) : {G.taken_at(_, held, take) == G.Taken{None{}, held, take} : G.Taken}
  {==}

def no_items(held: +List<Nat>, +j: Nat, +y: Yes(zero(held))) -> {G.held_items(held, j) == Nil{} : +List<Nat>}:
  match held:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      %Equal.sym(Nat, h, 0n, A.eq_of_is_eq(h, 0n, R.and_l(Nat.is_eq(h, 0n), zero(r), y))) : {G.item_if(B.has(_), j, G.held_items(r, 1n+j)) == Nil{} : +List<Nat>}
      no_items(r, 1n+j, R.and_r(Nat.is_eq(h, 0n), zero(r), y))

def not_wanted(b: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot) -> {G.wants_if(b, Nil{}, parts, cells, f, to, dir) == None{} : Maybe<&2, Nat>}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def not_due(b: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +open: B.Sides, way: B.Way) -> {G.due(b, parts, cells, f, G.Offer{Nil{}, open, None{}}, way) == None{} : Maybe<&2, Nat>}:
  match b way:
    case True{} B.Way{+to, +dir}:
      not_wanted(Bool.and(B.bit(open, dir), Bool.not(B.skipped(None{}, to))), parts, cells, f, to, dir)
    case False{} way:
      {==}

def none_found(item: Maybe<&2, Nat>, +way: B.Way, +n: Nat, rest: Unit -> Maybe<&2, G.Found>, y: {item == None{} : Maybe<&2, Nat>}, z: {rest(Unit{}) == None{} : Maybe<&2, G.Found>}) -> {G.found(item, way, n, rest) == None{} : Maybe<&2, G.Found>}:
  match item:
    case None{}:
      z
    case Some{+i}:
      Empty.absurd({G.found(Some{i}, way, n, rest) == None{} : Maybe<&2, G.Found>}, M.clash(Equal.cong(Maybe<&2, Nat>, Bool, x => no_item(x), Some{i}, None{}, y)))

def no_seek(ws: +List<B.Way>, +n: Nat, +turn: Nat, +late: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +open: B.Sides) -> {G.seek(ws, n, turn, late, parts, cells, f, G.Offer{Nil{}, open, None{}}) == None{} : Maybe<&2, G.Found>}:
  match ws:
    case Nil{}:
      {==}
    case Con{+way, +r}:
      +o = {G.Offer{Nil{}, open, None{}} : G.Offer}
      +b = {Bool.not(Bool.xor(Nat.is_le(turn, n), late)) : Bool}
      none_found(G.due(b, parts, cells, f, o, way), way, n, u => G.seek(r, 1n+n, turn, late, parts, cells, f, o), not_due(b, parts, cells, f, open, way), no_seek(r, 1n+n, turn, late, parts, cells, f, open))

def no_scan(+ws: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +open: B.Sides) -> {G.scan(ws, turn, parts, cells, f, G.Offer{Nil{}, open, None{}}) == None{} : Maybe<&2, G.Found>}:
  +o = {G.Offer{Nil{}, open, None{}} : G.Offer}
  %Equal.sym(Maybe<&2, G.Found>, G.seek(ws, 0n, turn, True{}, parts, cells, f, o), None{}, no_seek(ws, 0n, turn, True{}, parts, cells, f, open)) : {G.or_early(_, ws, turn, parts, cells, f, o) == None{} : Maybe<&2, G.Found>}
  no_seek(ws, 0n, turn, False{}, parts, cells, f, open)

# An end that holds nothing, with a stock that stays empty.
def Stays(+held: +List<Nat>, +w: G.Work, +k: Zone, r: G.Moved) -> Type:
  Quiet(r, w, k)

def stock_blank(+held: +List<Nat>, +k: Zone, +take: Nat, +turn: Nat, +count: Nat, +had: Bool, +y: Yes(zero(held))) -> Yes(blank(G.Stock{held, take, turn, Nil{}, count, had}, k)):
  R.and_i(zero(held), True{}, y, {==})

def end_quiet(+held: +List<Nat>, +take: Nat, +turn: Nat, +count: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +open: B.Sides, +near: +List<B.Way>, +w: G.Work, +k: Zone, +y: Yes(zero(held))) -> Quiet(G.hand_out(held, take, turn, Nil{}, count, parts, t, i, open, near, w), w, k):
  %Equal.sym(+List<Nat>, G.held_items(held, 0n), Nil{}, no_items(held, 0n, y)) : Quiet(G.out_go(G.emit(G.scan(near, turn, parts, G.cells_of(w), B.plain(i), G.Offer{_, open, None{}}), parts, t, B.plain(i), w), held, take, turn, Nil{}, count, w), w, k)
  %Equal.sym(Maybe<&2, G.Found>, G.scan(near, turn, parts, G.cells_of(w), B.plain(i), G.Offer{Nil{}, open, None{}}), None{}, no_scan(near, turn, parts, G.cells_of(w), B.plain(i), open)) :
    Quiet(G.out_go(G.emit(_, parts, t, B.plain(i), w), held, take, turn, Nil{}, count, w), w, k)
  (stock_blank(held, k, take, turn, count, False{}, y), {==})

def beat_quiet(beat: Bool, +held: +List<Nat>, +take: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Zone, +y: Yes(zero(held))) ->
    Quiet(G.bridge_done(G.bridge_out(beat, Nil{}, parts, t, i, to, dir, w), held, take, turn), w, k):
  match beat:
    case True{}:
      (stock_blank(held, k, take, turn, 0n, False{}, y), {==})
    case False{}:
      (stock_blank(held, k, take, turn, 0n, False{}, y), {==})

def bridge_quiet(+held: +List<Nat>, +take: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Zone, +y: Yes(zero(held))) ->
    Quiet(G.bridge(G.take_next(take, held), Nil{}, turn, parts, t, i, to, dir, w), w, k):
  %Equal.sym(G.Taken, G.take_next(take, held), G.Taken{None{}, held, take}, none_taken(take, held, y)) : Quiet(G.bridge(_, Nil{}, turn, parts, t, i, to, dir, w), w, k)
  beat_quiet(B.beat_of(t), held, take, turn, parts, t, i, to, dir, w, k, y)

def phase_quiet(now: Bool, +count: Nat, +take: Nat, +held: +List<Nat>, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Zone, +y: Yes(zero(held))) ->
    Quiet(G.phase_go(now, count, take, held, turn, parts, t, i, to, dir, w), w, k):
  match now:
    case False{}:
      (stock_blank(held, k, take, turn, count, True{}, y), {==})
    case True{}:
      %Equal.sym(G.Taken, G.take_next(take, held), G.Taken{None{}, held, take}, none_taken(take, held, y)) : Quiet(G.phase_sent(_, Nat.sub(count, 2n), turn, parts, t, i, to, dir, w), w, k)
      (stock_blank(held, k, take, turn, Nat.sub(count, 2n), True{}, y), {==})

def span_quiet(to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +held: +List<Nat>, +take: Nat, +turn: Nat, +count: Nat, +had: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Zone, +y: Yes(zero(held))) ->
    Quiet(G.span(to, phase, powered, open, near, held, take, turn, Nil{}, count, had, parts, t, i, w), w, k):
  match to phase:
    case None{} phase:
      end_quiet(held, take, turn, count, parts, t, i, open, near, w, k, y)
    case Some{B.Way{+j, +d}} False{}:
      bridge_quiet(held, take, turn, parts, t, i, j, d, w, k, y)
    case Some{B.Way{+j, +d}} True{}:
      +c = {Nat.add(count, M.ones(Bool.and(B.warm_of(t), Bool.and(powered, had)))) : Nat}
      phase_quiet(Nat.is_le(2n, c), c, take, held, turn, parts, t, i, j, d, w, k, y)

# ---- An unloader in the zone finds nothing ----

def idle_gives(c: Maybe<&2, G.Cell>, +item: Nat, +g: Nat, +y: Yes(idle_at(c, g))) -> {G.gives(c, item) == False{} : Bool}:
  match c:
    case None{}:
      {==}
    case Some{G.Craft{+m, +held, +p, +turn}}:
      %Equal.sym(Nat, G.nth0(held, item), 0n, zero_nth(held, item, R.and_l(zero(held), Bool.and(Bool.and(Bool.not(G.needed(G.nth0(G.needs_of(m), g))), Bool.not(G.affords(held, G.needs_of(m)))), unmoved(m, p)), y))) : {Bool.not(Nat.is_eq(_, 0n)) == False{} : Bool}
      {==}
    case Some{G.Belt{+load, +low, +nap}}:
      {==}
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      {==}
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      {==}
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      {==}
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      {==}
    case Some{G.Lift{+tm, +ls, +pp}}:
      {==}
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      {==}
    case Some{G.Still{}}:
      {==}

def idle_stack(+dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, c: Maybe<&2, G.Cell>, +item: Nat, +g: Nat, +y: Yes(idle_at(c, g))) -> {G.gives_at(Some{G.Stack{dock, front, near}}, c, item) == False{} : Bool}:
  match c:
    case None{}:
      {==}
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      Empty.absurd({G.gives_at(Some{G.Stack{dock, front, near}}, Some{G.Tray{ls, ct, fl, cl, wm, tn}}, item) == False{} : Bool}, M.clash(y))
    case Some{G.Belt{+load, +low, +nap}}:
      {==}
    case Some{G.Craft{+mk, +hd, +pg, +tn}}:
      {==}
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      {==}
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      {==}
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      {==}
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      {==}
    case Some{G.Lift{+tm, +ls, +pp}}:
      {==}
    case Some{G.Still{}}:
      {==}

def bare_gives(c: Maybe<&2, G.Cell>, +item: Nat, y: Yes(KD.bare_at(c))) -> {G.gives(c, item) == False{} : Bool}:
  match c:
    case None{}:
      {==}
    case Some{G.Craft{+m, +held, +p, +turn}}:
      Empty.absurd({G.gives(Some{G.Craft{m, held, p, turn}}, item) == False{} : Bool}, M.clash(y))
    case Some{G.Belt{+load, +low, +nap}}:
      {==}
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      {==}
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      {==}
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      {==}
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      {==}
    case Some{G.Lift{+tm, +ls, +pp}}:
      {==}
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      {==}
    case Some{G.Still{}}:
      {==}

# x: what holds for the cell of a machine of the zone, or of a block beside the hub.
def part_gives(part: Maybe<&2, G.Part>, +c: Maybe<&2, G.Cell>, +item: Nat, +g: Nat, x: Yes(idle_at(c, g)) | M.Both(Yes(KD.bare_at(c)), Yes(Bool.not(is_stack(part))))) -> {G.gives_at(part, c, item) == False{} : Bool}:
  match part x:
    case Some{G.Stack{+dk, +fr, +nr}} Inl{y}:
      idle_stack(dk, fr, nr, c, item, g, y)
    case Some{G.Stack{+dk, +fr, +nr}} Inr{b}:
      (z, n) = b
      Empty.absurd({G.gives_at(Some{G.Stack{dk, fr, nr}}, c, item) == False{} : Bool}, M.clash(n))
    case None{} Inl{y}:
      idle_gives(c, item, g, y)
    case None{} Inr{b}:
      (z, n) = b
      bare_gives(c, item, z)
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}} Inl{y}:
      idle_gives(c, item, g, y)
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}} Inr{b}:
      (z, n) = b
      bare_gives(c, item, z)
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}} Inl{y}:
      idle_gives(c, item, g, y)
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}} Inr{b}:
      (z, n) = b
      bare_gives(c, item, z)
    case Some{G.Hub{+nr}} Inl{y}:
      idle_gives(c, item, g, y)
    case Some{G.Hub{+nr}} Inr{b}:
      (z, n) = b
      bare_gives(c, item, z)
    case Some{G.Cross{+nr}} Inl{y}:
      idle_gives(c, item, g, y)
    case Some{G.Cross{+nr}} Inr{b}:
      (z, n) = b
      bare_gives(c, item, z)
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}} Inl{y}:
      idle_gives(c, item, g, y)
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}} Inr{b}:
      (z, n) = b
      bare_gives(c, item, z)
    case Some{G.Gate{+kd, +it, +nr}} Inl{y}:
      idle_gives(c, item, g, y)
    case Some{G.Gate{+kd, +it, +nr}} Inr{b}:
      (z, n) = b
      bare_gives(c, item, z)
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}} Inl{y}:
      idle_gives(c, item, g, y)
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}} Inr{b}:
      (z, n) = b
      bare_gives(c, item, z)
    case Some{G.Sink{+gl}} Inl{y}:
      idle_gives(c, item, g, y)
    case Some{G.Sink{+gl}} Inr{b}:
      (z, n) = b
      bare_gives(c, item, z)
    case Some{G.Fixed{}} Inl{y}:
      idle_gives(c, item, g, y)
    case Some{G.Fixed{}} Inr{b}:
      (z, n) = b
      bare_gives(c, item, z)

def listed_poor(bs: +List<Nat>, +to: Nat, +parts: +List<G.Part>, +cs: +List<G.Cell>, +l: Yes(listed(bs, to)), +cl: Yes(all_clean(bs, cs)), +fl: Yes(flat(bs, parts))) ->
    M.Both(Yes(KD.bare_at(List.get(&2, G.Cell, cs, to))), Yes(Bool.not(is_stack(List.get(&2, G.Part, parts, to))))):
  match bs:
    case Nil{}:
      Empty.absurd(M.Both(Yes(KD.bare_at(List.get(&2, G.Cell, cs, to))), Yes(Bool.not(is_stack(List.get(&2, G.Part, parts, to))))), M.clash(l))
    case Con{+b, +r}:
      +nb = {Bool.not(is_stack(List.get(&2, G.Part, parts, b))) : Bool}
      T.either(Nat.is_eq(to, b), listed(r, to), M.Both(Yes(KD.bare_at(List.get(&2, G.Cell, cs, to))), Yes(Bool.not(is_stack(List.get(&2, G.Part, parts, to))))), l,
        +e => (%Equal.sym(Nat, to, b, A.eq_of_is_eq(to, b, e)) : M.Both(Yes(KD.bare_at(List.get(&2, G.Cell, cs, _))), Yes(Bool.not(is_stack(List.get(&2, G.Part, parts, _)))));
          (R.and_l(KD.clean(cs, b), all_clean(r, cs), cl), R.and_l(nb, flat(r, parts), fl))),
        +z => listed_poor(r, to, parts, cs, z, R.and_r(KD.clean(cs, b), all_clean(r, cs), cl), R.and_r(nb, flat(r, parts), fl)))

# A place that is not off the two machines is one of them.
def two_idle(a: Bool, b: Bool, +to: Nat, +p: Nat, +q: Nat, +cs: +List<G.Cell>, +g: Nat, +ea: {Nat.is_eq(to, p) == a : Bool}, +eb: {Nat.is_eq(to, q) == b : Bool}, y: Yes(Bool.not(Bool.and(Bool.not(a), Bool.not(b)))),
  x1: Yes(idle_at(List.get(&2, G.Cell, cs, p), g)), x2: Yes(idle_at(List.get(&2, G.Cell, cs, q), g))) -> Yes(idle_at(List.get(&2, G.Cell, cs, to), g)):
  match a b:
    case True{} b:
      %off_eq(to, p, ea) : Yes(idle_at(List.get(&2, G.Cell, cs, _), g))
      x1
    case False{} True{}:
      %off_eq(to, q, eb) : Yes(idle_at(List.get(&2, G.Cell, cs, _), g))
      x2
    case False{} False{}:
      Empty.absurd(Yes(idle_at(List.get(&2, G.Cell, cs, to), g)), M.clash(y))

def poor_gives(+to: Nat, +item: Nat, +parts: +List<G.Part>, +cs: +List<G.Cell>, +k: Zone, +g: Nat, +y: Yes(good(cs, k, g)), +cl: Yes(all_clean(beside_of(k), cs)), +fl: Yes(flat(beside_of(k), parts)), +z: Yes(poor(k, to))) ->
    {G.gives_at(List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cs, to), item) == False{} : Bool}:
  +g1 = {all_fine(cs, 0n, k, g) : Bool}
  +g2 = {blank_at(List.get(&2, G.Cell, cs, hub_of(k)), k) : Bool}
  +g3 = {idle_at(List.get(&2, G.Cell, cs, left_of(k)), g) : Bool}
  +g4 = {idle_at(List.get(&2, G.Cell, cs, right_of(k)), g) : Bool}
  +y3 = {R.and_r(g2, Bool.and(g3, g4), R.and_r(g1, Bool.and(g2, Bool.and(g3, g4)), y)) : Yes(Bool.and(g3, g4))}
  +part = {List.get(&2, G.Part, parts, to) : Maybe<&2, G.Part>}
  +c = {List.get(&2, G.Cell, cs, to) : Maybe<&2, G.Cell>}
  T.either(Bool.not(off_two(k, Some{to})), listed(beside_of(k), to), {G.gives_at(part, c, item) == False{} : Bool}, z,
    n => part_gives(part, c, item, g, Inl{two_idle(Nat.is_eq(to, left_of(k)), Nat.is_eq(to, right_of(k)), to, left_of(k), right_of(k), cs, g, {==}, {==}, n, R.and_l(g3, g4, y3), R.and_r(g3, g4, y3))}),
    l => part_gives(part, c, item, g, Inr{listed_poor(beside_of(k), to, parts, cs, l, cl, fl)}))

def one_giver(gv: Bool, +tk: Bool, +tk2: Bool, rest: Bool, e: {gv == False{} : Bool}, h: {rest == False{} : Bool}) -> {Bool.or(Bool.or(Bool.and(False{}, tk2), Bool.and(tk, gv)), rest) == False{} : Bool}:
  match gv tk rest:
    case False{} True{} False{}:
      {==}
    case False{} False{} False{}:
      {==}
    case False{} tk True{}:
      Empty.absurd({Bool.or(Bool.or(Bool.and(False{}, tk2), Bool.and(tk, False{})), True{}) == False{} : Bool}, M.clash(Equal.sym(Bool, True{}, False{}, h)))
    case True{} tk rest:
      Empty.absurd({Bool.or(Bool.or(Bool.and(False{}, tk2), Bool.and(tk, True{})), rest) == False{} : Bool}, M.clash(Equal.sym(Bool, True{}, False{}, e)))

def no_pair(ps: +List<B.Partner>, +tk: Bool, +parts: +List<G.Part>, +cs: +List<G.Cell>, +i: Nat, +item: Nat, +gr: G.Grain, +k: Zone, +g: Nat, +y: Yes(good(cs, k, g)), +cl: Yes(all_clean(beside_of(k), cs)), +fl: Yes(flat(beside_of(k), parts)), +z: Yes(poor_partners(ps, k))) ->
    {B.distinct(G.stats(ps, parts, cs, i, item, gr), False{}, tk) == False{} : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, +used}, +r}:
      +gv = {G.gives_at(List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cs, to), item) : Bool}
      +ac = {G.accepts(3n, parts, cs, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cs, to), dir, B.plain(i), item) : Bool}
      +ss = {G.stats(r, parts, cs, i, item, gr) : +List<B.Stat>}
      +e = {poor_gives(to, item, parts, cs, k, g, y, cl, fl, R.and_l(poor(k, to), poor_partners(r, k), z)) : {gv == False{} : Bool}}
      %Equal.sym(Bool, gv, False{}, e) : {Bool.or(Bool.or(Bool.and(False{}, ac), Bool.and(tk, _)), B.distinct(ss, Bool.or(False{}, _), Bool.or(tk, ac))) == False{} : Bool}
      one_giver(False{}, tk, ac, B.distinct(ss, False{}, Bool.or(tk, ac)), {==}, no_pair(r, Bool.or(tk, ac), parts, cs, i, item, gr, k, g, y, cl, fl, R.and_r(poor(k, to), poor_partners(r, k), z)))

def no_try(+ps: +List<B.Partner>, +parts: +List<G.Part>, +cs: +List<G.Cell>, +i: Nat, +item: Nat, +gr: G.Grain, +k: Zone, +g: Nat, +y: Yes(good(cs, k, g)), +cl: Yes(all_clean(beside_of(k), cs)), +fl: Yes(flat(beside_of(k), parts)), +z: Yes(poor_partners(ps, k))) ->
    {G.try(ps, parts, cs, i, item, gr) == None{} : Maybe<&2, G.Chosen>}:
  +ss = {G.stats(ps, parts, cs, i, item, gr) : +List<B.Stat>}
  %Equal.sym(Bool, B.distinct(ss, False{}, False{}), False{}, no_pair(ps, False{}, parts, cs, i, item, gr, k, g, y, cl, fl, z)) : {G.chosen(_, item, ss) == None{} : Maybe<&2, G.Chosen>}
  {==}

def no_item_to(n: Nat, +it: Nat, +kinds: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +cs: +List<G.Cell>, +i: Nat, +gr: G.Grain, +k: Zone, +g: Nat, +y: Yes(good(cs, k, g)), +cl: Yes(all_clean(beside_of(k), cs)), +fl: Yes(flat(beside_of(k), parts)), +z: Yes(poor_partners(ps, k))) ->
    {G.seek_item(n, it, kinds, ps, parts, cs, i, gr) == None{} : Maybe<&2, G.Chosen>}:
  match n:
    case 0n:
      {==}
    case 1n+m:
      %Equal.sym(Maybe<&2, G.Chosen>, G.try(ps, parts, cs, i, it, gr), None{}, no_try(ps, parts, cs, i, it, gr, k, g, y, cl, fl, z)) : {G.or_try(_, u => G.seek_item(m, G.wrapped(it, kinds), kinds, ps, parts, cs, i, gr)) == None{} : Maybe<&2, G.Chosen>}
      no_item_to(m, G.wrapped(it, kinds), kinds, ps, parts, cs, i, gr, k, g, y, cl, fl, z)

def no_choice(set: Maybe<&2, Nat>, +last: Nat, +kinds: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +cs: +List<G.Cell>, +i: Nat, +gr: G.Grain, +k: Zone, +g: Nat, +y: Yes(good(cs, k, g)), +cl: Yes(all_clean(beside_of(k), cs)), +fl: Yes(flat(beside_of(k), parts)), +z: Yes(poor_partners(ps, k))) ->
    {G.choose(set, last, kinds, ps, parts, cs, i, gr) == None{} : Maybe<&2, G.Chosen>}:
  match set:
    case Some{+item}:
      no_try(ps, parts, cs, i, item, gr, k, g, y, cl, fl, z)
    case None{}:
      no_item_to(kinds, G.wrapped(last, kinds), kinds, ps, parts, cs, i, gr, k, g, y, cl, fl, z)

def lift_quiet(few: Bool, wait: Bool, +set: Maybe<&2, Nat>, +kinds: Nat, +gr: G.Grain, +timer: U32, +now: U32, +full: U32, +last: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Zone, +g: Nat,
    +y: Yes(good(G.cells_of(w), k, g)), +cl: Yes(all_clean(beside_of(k), G.cells_of(w))), +fl: Yes(flat(beside_of(k), parts)), +z: Yes(poor_partners(ps, k))) -> Quiet(G.lifting(few, wait, set, kinds, gr, timer, now, full, last, ps, parts, t, i, w), w, k):
  match few wait:
    case True{} wait:
      (z, {==})
    case False{} True{}:
      (z, {==})
    case False{} False{}:
      %Equal.sym(Maybe<&2, G.Chosen>, G.choose(set, last, kinds, ps, parts, G.cells_of(w), i, gr), None{}, no_choice(set, last, kinds, ps, parts, G.cells_of(w), i, gr, k, g, y, cl, fl, z)) :
        Quiet(G.act(_, gr, now, full, last, ps, parts, t, i, w), w, k)
      (z, {==})

# ---- The hub's update ----

def cross_quiet(+sn: Bool, e: +List<G.Parcel>, n: +List<G.Parcel>, w: +List<G.Parcel>, s: +List<G.Parcel>, +nr: B.Four, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +v: G.Work, +k: Zone, z: Yes(blank(G.Lanes{sn, e, n, w, s}, k))) -> Quiet(G.update(Some{G.Cross{nr}}, G.Lanes{sn, e, n, w, s}, parts, t, i, v), v, k):
  match e n w s:
    case Nil{} Nil{} Nil{} Nil{}:
      ({==}, {==})
    case Con{+x, +r} +n +w +s:
      Empty.absurd(Quiet(G.update(Some{G.Cross{nr}}, G.Lanes{sn, x <> r, n, w, s}, parts, t, i, v), v, k), M.clash(z))
    case Nil{} Con{+x, +r} +w +s:
      Empty.absurd(Quiet(G.update(Some{G.Cross{nr}}, G.Lanes{sn, Nil{}, x <> r, w, s}, parts, t, i, v), v, k), M.clash(z))
    case Nil{} Nil{} Con{+x, +r} +s:
      Empty.absurd(Quiet(G.update(Some{G.Cross{nr}}, G.Lanes{sn, Nil{}, Nil{}, x <> r, s}, parts, t, i, v), v, k), M.clash(z))
    case Nil{} Nil{} Nil{} Con{+x, +r}:
      Empty.absurd(Quiet(G.update(Some{G.Cross{nr}}, G.Lanes{sn, Nil{}, Nil{}, Nil{}, x <> r}, parts, t, i, v), v, k), M.clash(z))

def hub_quiet(c: G.Cell, part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Zone, +g: Nat, +y: Fit(w, k, g), +cl: Yes(all_clean(beside_of(k), G.cells_of(w))), +fl: Yes(flat(beside_of(k), parts)), +z: Yes(blank(c, k))) ->
    Quiet(G.update(part, c, parts, t, i, w), w, k):
  match c:
    case G.Craft{+m, +held, +p, +turn}:
      Empty.absurd(Quiet(G.update(part, G.Craft{m, held, p, turn}, parts, t, i, w), w, k), M.clash(z))
    case G.Belt{G.One{+a, +p}, +low, +nap}:
      Empty.absurd(Quiet(G.update(part, G.Belt{G.One{a, p}, low, nap}, parts, t, i, w), w, k), M.clash(z))
    case G.Belt{G.Two{+a, +p, +b, +q}, +low, +nap}:
      Empty.absurd(Quiet(G.update(part, G.Belt{G.Two{a, p, b, q}, low, nap}, parts, t, i, w), w, k), M.clash(z))
    case G.Belt{G.Three{+a, +p, +b, +q, +c3, +r3}, +low, +nap}:
      Empty.absurd(Quiet(G.update(part, G.Belt{G.Three{a, p, b, q, c3, r3}, low, nap}, parts, t, i, w), w, k), M.clash(z))
    case G.Belt{G.Empty{}, +low, +nap}:
      match part:
        case None{}:
          (z, {==})
        case Some{G.Track{+sp, +ar, +ro, +ff, +al}}:
          (z, {==})
        case Some{G.Oven{+pw2, +lt, +gn2, +fu, +nr2}}:
          (z, {==})
        case Some{G.Hub{+nr2}}:
          (z, {==})
        case Some{G.Cross{+nr2}}:
          (z, {==})
        case Some{G.Span{+ph2, +pw2, +tt2, +op2, +nr2}}:
          (z, {==})
        case Some{G.Gate{+kd, +it2, +nr2}}:
          (z, {==})
        case Some{G.Lifter{+it2, +ks, +gr, +un, +fu}}:
          (z, {==})
        case Some{G.Stack{+dk, +ff, +nr2}}:
          (z, {==})
        case Some{G.Sink{+gl}}:
          (z, {==})
        case Some{G.Fixed{}}:
          (z, {==})
    case G.Held{Some{+it}, +fr, +gt, +ag, +ts}:
      Empty.absurd(Quiet(G.update(part, G.Held{Some{it}, fr, gt, ag, ts}, parts, t, i, w), w, k), M.clash(z))
    case G.Held{None{}, +fr, +gt, +ag, +ts}:
      match part:
        case None{}:
          (z, {==})
        case Some{G.Track{+sp, +ar, +ro, +ff, +al}}:
          (z, {==})
        case Some{G.Oven{+pw2, +lt, +gn2, +fu, +nr2}}:
          (z, {==})
        case Some{G.Hub{+nr2}}:
          (z, {==})
        case Some{G.Cross{+nr2}}:
          (z, {==})
        case Some{G.Span{+ph2, +pw2, +tt2, +op2, +nr2}}:
          (z, {==})
        case Some{G.Gate{+kd, +it2, +nr2}}:
          (z, {==})
        case Some{G.Lifter{+it2, +ks, +gr, +un, +fu}}:
          (z, {==})
        case Some{G.Stack{+dk, +ff, +nr2}}:
          (z, {==})
        case Some{G.Sink{+gl}}:
          (z, {==})
        case Some{G.Fixed{}}:
          (z, {==})
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      match part:
        case Some{G.Cross{+nr}}:
          cross_quiet(sn, e1, n1, w1, s1, nr, parts, t, i, w, k, z)
        case None{}:
          (z, {==})
        case Some{G.Track{+sp, +ar, +ro, +ff, +al}}:
          (z, {==})
        case Some{G.Oven{+pw2, +lt, +gn2, +fu, +nr2}}:
          (z, {==})
        case Some{G.Hub{+nr2}}:
          (z, {==})
        case Some{G.Span{+ph2, +pw2, +tt2, +op2, +nr2}}:
          (z, {==})
        case Some{G.Gate{+kd, +it2, +nr2}}:
          (z, {==})
        case Some{G.Lifter{+it2, +ks, +gr, +un, +fu}}:
          (z, {==})
        case Some{G.Stack{+dk, +ff, +nr2}}:
          (z, {==})
        case Some{G.Sink{+gl}}:
          (z, {==})
        case Some{G.Fixed{}}:
          (z, {==})
    case G.Stock{+hd, +tk, +tn, Con{+x, +r}, +ct, +hh}:
      Empty.absurd(Quiet(G.update(part, G.Stock{hd, tk, tn, x <> r, ct, hh}, parts, t, i, w), w, k), M.clash(R.and_r(zero(hd), False{}, z)))
    case G.Stock{+hd, +tk, +tn, Nil{}, +ct, +hh}:
      match part:
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          span_quiet(tt, ph, pw, op, nr, hd, tk, tn, ct, hh, parts, t, i, w, k, R.and_l(zero(hd), True{}, z))
        case None{}:
          (z, {==})
        case Some{G.Track{+sp, +ar, +ro, +ff, +al}}:
          (z, {==})
        case Some{G.Oven{+pw2, +lt, +gn2, +fu, +nr2}}:
          (z, {==})
        case Some{G.Hub{+nr2}}:
          (z, {==})
        case Some{G.Cross{+nr2}}:
          (z, {==})
        case Some{G.Gate{+kd, +it2, +nr2}}:
          (z, {==})
        case Some{G.Lifter{+it2, +ks, +gr, +un, +fu}}:
          (z, {==})
        case Some{G.Stack{+dk, +ff, +nr2}}:
          (z, {==})
        case Some{G.Sink{+gl}}:
          (z, {==})
        case Some{G.Fixed{}}:
          (z, {==})
    case G.Flips{+e1, +n1, +w1, +s1}:
      match part:
        case None{}:
          (z, {==})
        case Some{G.Track{+sp, +ar, +ro, +ff, +al}}:
          (z, {==})
        case Some{G.Oven{+pw2, +lt, +gn2, +fu, +nr2}}:
          (z, {==})
        case Some{G.Hub{+nr2}}:
          (z, {==})
        case Some{G.Cross{+nr2}}:
          (z, {==})
        case Some{G.Span{+ph2, +pw2, +tt2, +op2, +nr2}}:
          (z, {==})
        case Some{G.Gate{+kd, +it2, +nr2}}:
          (z, {==})
        case Some{G.Lifter{+it2, +ks, +gr, +un, +fu}}:
          (z, {==})
        case Some{G.Stack{+dk, +ff, +nr2}}:
          (z, {==})
        case Some{G.Sink{+gl}}:
          (z, {==})
        case Some{G.Fixed{}}:
          (z, {==})
    case G.Lift{+tm, +ls, +pp}:
      match part:
        case Some{G.Lifter{+set, +kinds, +grain, +unit, +full}}:
          +now = {(tm + unit : U32) : U32}
          lift_quiet(Nat.is_lt(List.length(&2, B.Partner, pp), 2n), U32.is_lt(now, full), set, kinds, grain, tm, now, full, ls, pp, parts, t, i, w, k, g, y, cl, fl, z)
        case None{}:
          (z, {==})
        case Some{G.Track{+sp, +ar, +ro, +ff, +al}}:
          (z, {==})
        case Some{G.Oven{+pw2, +lt, +gn2, +fu, +nr2}}:
          (z, {==})
        case Some{G.Hub{+nr2}}:
          (z, {==})
        case Some{G.Cross{+nr2}}:
          (z, {==})
        case Some{G.Span{+ph2, +pw2, +tt2, +op2, +nr2}}:
          (z, {==})
        case Some{G.Gate{+kd, +it2, +nr2}}:
          (z, {==})
        case Some{G.Stack{+dk, +ff, +nr2}}:
          (z, {==})
        case Some{G.Sink{+gl}}:
          (z, {==})
        case Some{G.Fixed{}}:
          (z, {==})
    case G.Tray{+ls, +ct, True{}, +cl2, +wm, +tn}:
      Empty.absurd(Quiet(G.update(part, G.Tray{ls, ct, True{}, cl2, wm, tn}, parts, t, i, w), w, k), M.clash(R.and_r(Nat.is_eq(ct, 0n), False{}, z)))
    case G.Tray{+ls, +ct, False{}, +cl2, +wm, +tn}:
      match part:
        case None{}:
          (z, {==})
        case Some{G.Track{+sp, +ar, +ro, +ff, +al}}:
          (z, {==})
        case Some{G.Oven{+pw2, +lt, +gn2, +fu, +nr2}}:
          (z, {==})
        case Some{G.Hub{+nr2}}:
          (z, {==})
        case Some{G.Cross{+nr2}}:
          (z, {==})
        case Some{G.Span{+ph2, +pw2, +tt2, +op2, +nr2}}:
          (z, {==})
        case Some{G.Gate{+kd, +it2, +nr2}}:
          (z, {==})
        case Some{G.Lifter{+it2, +ks, +gr, +un, +fu}}:
          (z, {==})
        case Some{G.Stack{+dk, +ff, +nr2}}:
          (z, {==})
        case Some{G.Sink{+gl}}:
          (z, {==})
        case Some{G.Fixed{}}:
          (z, {==})
    case G.Still{}:
      match part:
        case None{}:
          (z, {==})
        case Some{G.Track{+sp, +ar, +ro, +ff, +al}}:
          (z, {==})
        case Some{G.Oven{+pw2, +lt, +gn2, +fu, +nr2}}:
          (z, {==})
        case Some{G.Hub{+nr2}}:
          (z, {==})
        case Some{G.Cross{+nr2}}:
          (z, {==})
        case Some{G.Span{+ph2, +pw2, +tt2, +op2, +nr2}}:
          (z, {==})
        case Some{G.Gate{+kd, +it2, +nr2}}:
          (z, {==})
        case Some{G.Lifter{+it2, +ks, +gr, +un, +fu}}:
          (z, {==})
        case Some{G.Stack{+dk, +ff, +nr2}}:
          (z, {==})
        case Some{G.Sink{+gl}}:
          (z, {==})
        case Some{G.Fixed{}}:
          (z, {==})

# ---- What stays in the zone ----

def blank_fine(c: G.Cell, +i: Maybe<&2, Nat>, +k: Zone, +g: Nat, h: Yes(Bool.not(off_hub(k, i))), z: Yes(blank(c, k))) -> Yes(fine(i, c, k, g)):
  match c:
    case G.Craft{+m, +held, +p, +turn}:
      Empty.absurd(Yes(fine(i, G.Craft{m, held, p, turn}, k, g)), M.clash(z))
    case G.Lift{+tm, +ls, +pp}:
      T.or_l(Bool.not(off_hub(k, i)), off_partners(pp, k), h)
    case G.Belt{+load, +low, +nap}:
      {==}
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      {==}
    case G.Still{}:
      {==}

def not_idle(c: G.Cell, +k: Zone, +g: Nat, z: Yes(blank(c, k))) -> {idle(c, g) == False{} : Bool}:
  match c:
    case G.Craft{+m, +held, +p, +turn}:
      Empty.absurd({idle(G.Craft{m, held, p, turn}, g) == False{} : Bool}, M.clash(z))
    case G.Belt{+load, +low, +nap}:
      {==}
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case G.Lift{+tm, +ls, +pp}:
      {==}
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      {==}
    case G.Still{}:
      {==}

def not_not(b: Bool, y: Yes(b)) -> Yes(Bool.not(Bool.not(b))):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), M.clash(y))

# The hub is neither of the two machines, so a new empty cell fits there too.
def hub_fits(+i: Nat, +c: G.Cell, +c2: G.Cell, +k: Zone, +g: Nat, +a: Yes(Nat.is_eq(i, hub_of(k))), +h: Yes(fits(Some{i}, c, k, g)), +z: Yes(blank(c, k)), +z2: Yes(blank(c2, k))) -> Yes(fits(Some{i}, c2, k, g)):
  +nh = {Bool.not(B.is_place(Some{i}, hub_of(k))) : Bool}
  +nl = {Bool.not(B.is_place(Some{i}, left_of(k))) : Bool}
  +nr = {Bool.not(B.is_place(Some{i}, right_of(k))) : Bool}
  +o1 = {Bool.or(nh, blank(c, k)) : Bool}
  +t = {R.and_r(o1, Bool.and(Bool.or(nl, idle(c, g)), Bool.or(nr, idle(c, g))), R.and_r(fine(Some{i}, c, k, g), Bool.and(o1, Bool.and(Bool.or(nl, idle(c, g)), Bool.or(nr, idle(c, g)))), h)) : Yes(Bool.and(Bool.or(nl, idle(c, g)), Bool.or(nr, idle(c, g))))}
  +e = {not_idle(c, k, g, z) : {idle(c, g) == False{} : Bool}}
  +l = {only_off(nl, (%e : Yes(Bool.or(nl, _)); R.and_l(Bool.or(nl, idle(c, g)), Bool.or(nr, idle(c, g)), t))) : Yes(nl)}
  +r = {only_off(nr, (%e : Yes(Bool.or(nr, _)); R.and_r(Bool.or(nl, idle(c, g)), Bool.or(nr, idle(c, g)), t))) : Yes(nr)}
  R.and_i(fine(Some{i}, c2, k, g), own(Some{i}, c2, k, g), blank_fine(c2, Some{i}, k, g, not_not(Nat.is_eq(i, hub_of(k)), a), z2),
    R.and_i(Bool.or(nh, blank(c2, k)), Bool.and(Bool.or(nl, idle(c2, g)), Bool.or(nr, idle(c2, g))), T.or_r(nh, blank(c2, k), z2),
      R.and_i(Bool.or(nl, idle(c2, g)), Bool.or(nr, idle(c2, g)), T.or_l(nl, idle(c2, g), l), T.or_l(nr, idle(c2, g), r))))

def quiet_good(r: G.Moved, +i: Nat, +c: G.Cell, +w: G.Work, +k: Zone, +g: Nat, q: Quiet(r, w, k), +a: Yes(Nat.is_eq(i, hub_of(k))), +h: Yes(fits(Some{i}, c, k, g)), +z: Yes(blank(c, k)), +y: Fit(w, k, g)) -> Yes(ok(r, i, k, g)):
  match r:
    case G.Moved{+c2, +v}:
      (+z2, +e) = q
      moved(c2, v, i, k, g, (%Equal.sym(G.Work, v, w, e) : Fit(_, k, g); y), hub_fits(i, c, c2, k, g, a, h, z, z2))

def two_of(a: Bool, b: Bool, h: Bool, +x: Bool, eh: {h == False{} : Bool}, n: Yes(Bool.not(Bool.and(Bool.and(Bool.not(a), Bool.not(b)), Bool.not(h)))), y: Yes(Bool.and(Bool.or(Bool.not(a), x), Bool.or(Bool.not(b), x)))) -> Yes(x):
  match a b h:
    case True{} True{} h:
      R.and_l(x, x, y)
    case True{} False{} h:
      R.and_l(x, True{}, y)
    case False{} True{} h:
      y
    case False{} False{} False{}:
      Empty.absurd(Yes(x), M.clash(n))
    case False{} False{} True{}:
      Empty.absurd(Yes(x), M.clash(Equal.sym(Bool, True{}, False{}, eh)))

# An update in the zone.
def inside(ih: Bool, +part: Maybe<&2, G.Part>, +c: G.Cell, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Zone, +g: Nat, +e: {Nat.is_eq(i, hub_of(k)) == ih : Bool}, +n: Yes(Bool.not(off(k, Some{i}))), +h: Yes(fits(Some{i}, c, k, g)), +y: Fit(w, k, g),
    +cl: Yes(all_clean(beside_of(k), G.cells_of(w))), +fl: Yes(flat(beside_of(k), parts))) -> Yes(ok(G.update(part, c, parts, t, i, w), i, k, g)):
  match ih:
    case True{}:
      +o1 = {Bool.or(Bool.not(B.is_place(Some{i}, hub_of(k))), blank(c, k)) : Bool}
      +o2 = {Bool.or(Bool.not(B.is_place(Some{i}, left_of(k))), idle(c, g)) : Bool}
      +o3 = {Bool.or(Bool.not(B.is_place(Some{i}, right_of(k))), idle(c, g)) : Bool}
      +ow = {R.and_r(fine(Some{i}, c, k, g), Bool.and(o1, Bool.and(o2, o3)), h) : Yes(Bool.and(o1, Bool.and(o2, o3)))}
      +z = {(%e : Yes(Bool.or(Bool.not(_), blank(c, k))); R.and_l(o1, Bool.and(o2, o3), ow)) : Yes(blank(c, k))}
      quiet_good(G.update(part, c, parts, t, i, w), i, c, w, k, g, hub_quiet(c, part, parts, t, i, w, k, g, y, cl, fl, z), e, h, z, y)
    case False{}:
      +o1 = {Bool.or(Bool.not(B.is_place(Some{i}, hub_of(k))), blank(c, k)) : Bool}
      +o2 = {Bool.or(Bool.not(B.is_place(Some{i}, left_of(k))), idle(c, g)) : Bool}
      +o3 = {Bool.or(Bool.not(B.is_place(Some{i}, right_of(k))), idle(c, g)) : Bool}
      +ow = {R.and_r(fine(Some{i}, c, k, g), Bool.and(o1, Bool.and(o2, o3)), h) : Yes(Bool.and(o1, Bool.and(o2, o3)))}
      +d = {two_of(Nat.is_eq(i, left_of(k)), Nat.is_eq(i, right_of(k)), Nat.is_eq(i, hub_of(k)), idle(c, g), e, n, R.and_r(o1, Bool.and(o2, o3), ow)) : Yes(idle(c, g))}
      %Equal.sym(G.Moved, G.update(part, c, parts, t, i, w), G.Moved{c, w}, idle_same(c, part, parts, t, i, w, g, d)) : Yes(ok(_, i, k, g))
      moved(c, w, i, k, g, y, h)

# Any update, in the zone or not.
def any_update(b: Bool, +part: Maybe<&2, G.Part>, +c: G.Cell, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Zone, +g: Nat, +e: {off(k, Some{i}) == b : Bool}, +lo: Yes(lone(parts, k)), +a: Yes(at(Some{i}, part, k)), +h: Yes(fits(Some{i}, c, k, g)), +y: Fit(w, k, g),
    +cl: Yes(all_clean(beside_of(k), G.cells_of(w))), +fl: Yes(flat(beside_of(k), parts))) -> Yes(ok(G.update(part, c, parts, t, i, w), i, k, g)):
  match b:
    case True{}:
      update_good(part, c, parts, t, i, w, k, g, lo, e, (%e : Yes(Bool.or(Bool.not(_), avoids_at(part, k))); a), h, y)
    case False{}:
      inside(Nat.is_eq(i, hub_of(k)), part, c, parts, t, i, w, k, g, {==}, (%Equal.sym(Bool, off(k, Some{i}), False{}, e) : Yes(Bool.not(_)); {==}), h, y, cl, fl)

# ---- A tick ----

def requeue_good(gone: Bool, +c: G.Cell, +i: Nat, w: G.Work, +k: Zone, +g: Nat, +h: Yes(fits(Some{i}, c, k, g)), +y: Fit(w, k, g)) -> Fit(G.requeue(gone, c, i, w), k, g):
  match gone w:
    case True{} G.Work{+cells, done, todo, sold, wrong, lost}:
      good_set(cells, i, c, k, g, y, h)
    case False{} G.Work{+cells, done, todo, sold, wrong, lost}:
      good_set(cells, i, c, k, g, y, h)

def settle_good(+i: Nat, r: G.Moved, +k: Zone, +g: Nat, +z: Yes(ok(r, i, k, g))) -> Fit(G.settle(i, r), k, g):
  match r:
    case G.Moved{+c, +w}:
      requeue_good(G.cell_asleep(c), c, i, w, k, g, R.and_r(good(G.cells_of(w), k, g), fits(Some{i}, c, k, g), z), R.and_l(good(G.cells_of(w), k, g), fits(Some{i}, c, k, g), z))

def visit_good(cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +a: Yes(at(Some{i}, part, k)), +h: Yes(fits_at(Some{i}, cell, k, g)), +y: Fit(w, k, g),
    +cl: Yes(all_clean(beside_of(k), G.cells_of(w))), +fl: Yes(flat(beside_of(k), parts))) ->
    Fit(G.visit(cell, part, parts, t, i, w), k, g):
  match cell w:
    case None{} G.Work{cells, done, todo, sold, wrong, lost}:
      y
    case Some{+c} +w:
      settle_good(i, G.update(part, c, parts, t, i, w), k, g, any_update(off(k, Some{i}), part, c, parts, t, i, w, k, g, {==}, lo, a, h, y, cl, fl))

# ---- With the blocks beside the hub ----

def keeps(+cs: +List<G.Cell>, +k: Zone, +g: Nat) -> Bool:
  Bool.and(good(cs, k, g), all_clean(beside_of(k), cs))

# What the parts must be like.
def quiet(+parts: +List<G.Part>, +k: Zone) -> Bool:
  Bool.and(lone(parts, k), flat(beside_of(k), parts))

def visit_clean(bs: +List<Nat>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +y: Yes(all_clean(bs, G.cells_of(w)))) ->
    Yes(all_clean(bs, G.cells_of(G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, parts, i), parts, t, i, w)))):
  match bs:
    case Nil{}:
      {==}
    case Con{+b, +r}:
      +cs = {G.cells_of(w) : +List<G.Cell>}
      +v = {G.visit(List.get(&2, G.Cell, cs, i), List.get(&2, G.Part, parts, i), parts, t, i, w) : G.Work}
      +a = {R.and_l(KD.clean(cs, b), all_clean(r, cs), y) : Yes(KD.clean(cs, b))}
      R.and_i(KD.clean(G.cells_of(v), b), all_clean(r, G.cells_of(v)), KD.visit_ok(List.get(&2, G.Cell, cs, i), List.get(&2, G.Part, parts, i), parts, t, i, w, b, KD.seen_at(cs, i, b, a), a),
        visit_clean(r, parts, t, i, w, R.and_r(KD.clean(cs, b), all_clean(r, cs), y)))

# A visit of any block.
def visit_keeps(+parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Zone, +g: Nat, +q: Yes(quiet(parts, k)), +y: Yes(keeps(G.cells_of(w), k, g))) ->
    Yes(keeps(G.cells_of(G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, parts, i), parts, t, i, w)), k, g)):
  +cs = {G.cells_of(w) : +List<G.Cell>}
  +v = {G.visit(List.get(&2, G.Cell, cs, i), List.get(&2, G.Part, parts, i), parts, t, i, w) : G.Work}
  +lo = {R.and_l(lone(parts, k), flat(beside_of(k), parts), q) : Yes(lone(parts, k))}
  +y1 = {R.and_l(good(cs, k, g), all_clean(beside_of(k), cs), y) : Yes(good(cs, k, g))}
  +y2 = {R.and_r(good(cs, k, g), all_clean(beside_of(k), cs), y) : Yes(all_clean(beside_of(k), cs))}
  R.and_i(good(G.cells_of(v), k, g), all_clean(beside_of(k), G.cells_of(v)),
    visit_good(List.get(&2, G.Cell, cs, i), List.get(&2, G.Part, parts, i), parts, t, i, w, k, g, lo, lone_at(parts, i, k, lo), seen_at(cs, i, k, g, y1), y1, y2, R.and_r(lone(parts, k), flat(beside_of(k), parts), q)),
    visit_clean(beside_of(k), parts, t, i, w, y2))

def run_good(fuel: Nat, +parts: +List<G.Part>, +t: B.Tick, w: G.Work, +k: Zone, +g: Nat, +q: Yes(quiet(parts, k)), +y: Yes(keeps(G.cells_of(w), k, g))) -> Yes(keeps(G.cells_of(G.run(fuel, parts, t, w)), k, g)):
  match fuel w:
    case 0n G.Work{cells, done, Nil{}, sold, wrong, lost}:
      y
    case 0n G.Work{cells, done, Con{i, r}, sold, wrong, lost}:
      y
    case 1n+f G.Work{cells, done, Nil{}, sold, wrong, lost}:
      y
    case 1n+f G.Work{+cells, +done, Con{+i, +r}, +sold, +wrong, +lost}:
      +v = {G.Work{cells, done, r, sold, wrong, lost} : G.Work}
      run_good(f, parts, t, G.visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, v), k, g, q, visit_keeps(parts, t, i, v, k, g, q, y))

def ok_fill(f: G.Fill, +k: Zone, +g: Nat) -> Bool:
  match f:
    case G.Fill{level, count, w}:
      good(G.cells_of(w), k, g)

def fed_good(took: Maybe<&2, G.Work>, +level: Nat, +unit: Nat, +count: Nat, +w: G.Work, +k: Zone, +g: Nat, y: Fit(w, k, g), z: Yes(ok_work(took, k, g))) -> Yes(ok_fill(G.fed(took, level, unit, count, w), k, g)):
  match took:
    case Some{v}:
      z
    case None{}:
      y

def fill_go_good(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: Nat, f: G.Fill, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, entry)), +y: Yes(ok_fill(f, k, g))) ->
    Yes(ok_fill(G.fill.go(n, parts, t, entry, dir, back, unit, item, f), k, g)):
  match n f:
    case 0n f:
      y
    case 1n+p G.Fill{+level, +count, +w}:
      +got = {G.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w) : Maybe<&2, G.Work>}
      fill_go_good(p, parts, t, entry, dir, back, unit, item, G.fed(got, level, unit, count, w), k, g, lo, o,
        fed_good(got, level, unit, count, w, k, g, y, ripe_good(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w, k, g, lo, safe_off(entry, item, k, g, o), y)))

def capped_good(+unit: Nat, f: G.Fill, +k: Zone, +g: Nat, y: Yes(ok_fill(f, k, g))) -> Yes(ok_fill(G.capped(unit, f), k, g)):
  match f:
    case G.Fill{level, count, w}:
      y

def entry_of(f: G.Feed) -> Maybe<&2, Nat>:
  match f:
    case G.Feed{entry, dir, back, item, rate}:
      entry

def fill_good(f: G.Feed, +parts: +List<G.Part>, +t: B.Tick, +level: Nat, +w: G.Work, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, entry_of(f))), +y: Fit(w, k, g)) -> Yes(ok_fill(G.fill(f, parts, t, level, w), k, g)):
  match f:
    case G.Feed{+entry, +dir, +back, +item, +rate}:
      +f0 = {G.Fill{Nat.add(Rate.num(rate), level), 0n, w} : G.Fill}
      capped_good(Rate.den(rate), G.fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, f0), k, g, fill_go_good(6n, parts, t, entry, dir, back, Rate.den(rate), item, f0, k, g, lo, o, y))

def absorb_good(f: G.Fill, acc: G.Pour, +k: Zone, +g: Nat, y: Yes(ok_fill(f, k, g))) -> Fit(G.work_of(G.absorb(f, acc)), k, g):
  match f acc:
    case G.Fill{level, count, w} G.Pour{levels, old}:
      y

def feed_first(f: G.Feed, +r: +List<G.Feed>, +k: Zone, +y: Yes(off_feeds(f <> r, k))) -> Yes(off(k, entry_of(f))):
  match f:
    case G.Feed{+entry, dir, back, item, rate}:
      R.and_l(off(k, entry), off_feeds(r, k), y)

def feed_rest(f: G.Feed, +r: +List<G.Feed>, +k: Zone, +y: Yes(off_feeds(f <> r, k))) -> Yes(off_feeds(r, k)):
  match f:
    case G.Feed{+entry, dir, back, item, rate}:
      R.and_r(off(k, entry), off_feeds(r, k), y)

def pour_good(fs: +List<G.Feed>, +parts: +List<G.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: G.Pour, +k: Zone, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off_feeds(fs, k)), +y: Fit(G.work_of(acc), k, g)) -> Fit(G.work_of(G.pour(fs, parts, t, levels, acc)), k, g):
  match fs:
    case Nil{}:
      y
    case Con{+f, +r}:
      +z = {G.fill(f, parts, t, P.head0(levels), G.work_of(acc)) : G.Fill}
      pour_good(r, parts, t, P.tail0(levels), G.absorb(z, acc), k, g, lo, feed_rest(f, r, k, o), absorb_good(z, acc, k, g, fill_good(f, parts, t, P.head0(levels), G.work_of(acc), k, g, lo, feed_first(f, r, k, o), y)))

def state_cells(s: G.State) -> +List<G.Cell>:
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      cells

def after_state(r: G.After) -> G.State:
  match r:
    case G.After{s, sold}:
      s

def close_good(p: G.Pour, +clock: Nat, +fault: Bool, +k: Zone, +g: Nat, y: Fit(G.work_of(p), k, g)) -> Yes(good(state_cells(after_state(G.close(p, clock, fault))), k, g)):
  match p:
    case G.Pour{levels, G.Work{cells, done, todo, sold, wrong, lost}}:
      y

def loaded_off(fs: +List<G.Feed>, +bs: +List<Bool>, +k: Zone, +y: Yes(off_feeds(fs, k))) -> Yes(off_feeds(L.loaded(fs, bs), k)):
  match fs:
    case Nil{}:
      {==}
    case Con{G.Feed{+entry, dir, back, item, rate}, +r}:
      R.and_i(off(k, entry), off_feeds(L.loaded(r, S.tail_bool(bs)), k), R.and_l(off(k, entry), off_feeds(r, k), y), loaded_off(r, S.tail_bool(bs), k, R.and_r(off(k, entry), off_feeds(r, k), y)))

def pour_clean(bs: +List<Nat>, +fs: +List<G.Feed>, +parts: +List<G.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: G.Pour, +y: Yes(all_clean(bs, G.cells_of(G.work_of(acc))))) -> Yes(all_clean(bs, G.cells_of(G.work_of(G.pour(fs, parts, t, levels, acc))))):
  match bs:
    case Nil{}:
      {==}
    case Con{+b, +r}:
      +cs = {G.cells_of(G.work_of(acc)) : +List<G.Cell>}
      +ds = {G.cells_of(G.work_of(G.pour(fs, parts, t, levels, acc))) : +List<G.Cell>}
      R.and_i(KD.clean(ds, b), all_clean(r, ds), KD.pour_ok(fs, parts, t, levels, acc, b, R.and_l(KD.clean(cs, b), all_clean(r, cs), y)), pour_clean(r, fs, parts, t, levels, acc, R.and_r(KD.clean(cs, b), all_clean(r, cs), y)))

# What the inlets bring in a tick.
def pour_keeps(+fs: +List<G.Feed>, +parts: +List<G.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: G.Pour, +k: Zone, +g: Nat, +q: Yes(quiet(parts, k)), +o: Yes(off_feeds(fs, k)), +y: Yes(keeps(G.cells_of(G.work_of(acc)), k, g))) ->
    Yes(keeps(G.cells_of(G.work_of(G.pour(fs, parts, t, levels, acc))), k, g)):
  +cs = {G.cells_of(G.work_of(acc)) : +List<G.Cell>}
  +ds = {G.cells_of(G.work_of(G.pour(fs, parts, t, levels, acc))) : +List<G.Cell>}
  R.and_i(good(ds, k, g), all_clean(beside_of(k), ds), pour_good(fs, parts, t, levels, acc, k, g, R.and_l(lone(parts, k), flat(beside_of(k), parts), q), o, R.and_l(good(cs, k, g), all_clean(beside_of(k), cs), y)),
    pour_clean(beside_of(k), fs, parts, t, levels, acc, R.and_r(good(cs, k, g), all_clean(beside_of(k), cs), y)))

def ran_keeps(+parts: +List<G.Part>, +t: B.Tick, p: G.Pour, +k: Zone, +g: Nat, +q: Yes(quiet(parts, k)), +y: Yes(keeps(G.cells_of(G.work_of(p)), k, g))) -> Yes(keeps(G.cells_of(G.work_of(G.ran(parts, t, p))), k, g)):
  match p:
    case G.Pour{levels, +w}:
      run_good(Nat.mul(4n, List.length(&2, G.Part, parts)), parts, t, w, k, g, q, y)

def close_keeps(p: G.Pour, +clock: Nat, +fault: Bool, +k: Zone, +g: Nat, y: Yes(keeps(G.cells_of(G.work_of(p)), k, g))) -> Yes(keeps(state_cells(after_state(G.close(p, clock, fault))), k, g)):
  match p:
    case G.Pour{levels, G.Work{cells, done, todo, sold, wrong, lost}}:
      y

# Nothing outside the zone hands to it, no feed goes there.
def alone(m: G.Plant, +k: Zone) -> Bool:
  match m:
    case G.Plant{+parts, +feeds, gauge}:
      Bool.and(quiet(parts, k), off_feeds(feeds, k))

def tick_keeps(m: G.Plant, s: G.State, +k: Zone, +g: Nat, +lo: Yes(alone(m, k)), +y: Yes(keeps(state_cells(s), k, g))) -> Yes(keeps(state_cells(after_state(G.tick(m, s))), k, g)):
  match m s:
    case G.Plant{+parts, +feeds, gauge} G.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +t = {B.tick_of(B.later(clock), warm) : B.Tick}
      +q = {R.and_l(quiet(parts, k), off_feeds(feeds, k), lo) : Yes(quiet(parts, k))}
      +p0 = {G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}} : G.Pour}
      +p = {G.pour(feeds, parts, t, levels, p0) : G.Pour}
      close_keeps(G.ran(parts, t, p), B.later(clock), fault, k, g, ran_keeps(parts, t, p, k, g, q, pour_keeps(feeds, parts, t, levels, p0, k, g, q, R.and_r(quiet(parts, k), off_feeds(feeds, k), lo), y)))

def after_good(+m: G.Plant, r: G.After, +k: Zone, +g: Nat, y: Yes(keeps(state_cells(after_state(r)), k, g))) -> Yes(keeps(state_cells(L.live_state(G.after(m, r))), k, g)):
  match r:
    case G.After{s, sold}:
      y

# THE ZONE THAT NOTHING REACHES. Whatever the inlets bring in a tick (h), the hub
# and its two machines hold nothing afterwards, and no craft has begun there.
law step_dry:
  for m: G.Plant
  for h: S.Haul
  for +s: G.State
  for +k: Zone
  for +g: Nat
  for +lo: Yes(alone(m, k))
  for +y: Yes(keeps(state_cells(s), k, g))
  Yes(keeps(state_cells(L.after(m, h, s)), k, g))

def step_dry(m, h, s, k, g, lo, y):
  match m h:
    case G.Plant{+parts, +feeds, +gauge} S.Haul{+bs}:
      +m2 = {G.Plant{parts, L.loaded(feeds, bs), gauge} : G.Plant}
      after_good(m2, G.tick(m2, s), k, g, tick_keeps(m2, s, k, g,
        R.and_i(quiet(parts, k), off_feeds(L.loaded(feeds, bs), k), R.and_l(quiet(parts, k), off_feeds(feeds, k), lo), loaded_off(feeds, bs, k, R.and_r(quiet(parts, k), off_feeds(feeds, k), lo))), y))
