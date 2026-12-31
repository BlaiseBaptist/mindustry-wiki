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

#= G1 = {all_fine(cs, 0n, k, g) : Bool}
#= G2 = {blank_at(List.get(&2, G.Cell, cs, hub_of(k)), k) : Bool}
#= G3 = {idle_at(List.get(&2, G.Cell, cs, left_of(k)), g) : Bool}
#= G4 = {idle_at(List.get(&2, G.Cell, cs, right_of(k)), g) : Bool}

def seen_go(c: Maybe<&2, G.Cell>, +cs: +List<G.Cell>, +j: Nat, +k: Zone, +g: Nat, +e: {List.get(&2, G.Cell, cs, j) == c : Maybe<&2, G.Cell>}, +y: Yes(good(cs, k, g))) -> Yes(fits_at(Some{j}, c, k, g)):
  match c:
    case None{}:
      {==}
    case Some{+d}:
      +g1 = $G1
      +g2 = $G2
      +g3 = $G3
      +g4 = $G4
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

#for F=blank; T=Zone | F=idle; T=Nat
def <F>_set(cs: +List<G.Cell>, i: Nat, x: Nat, +c: G.Cell, +v: <T>, y: Yes(<F>_at(List.get(&2, G.Cell, cs, x), v)), +o: Yes(Bool.or(Bool.not(Nat.is_eq(i, x)), <F>(c, v)))) ->
    Yes(<F>_at(List.get(&2, G.Cell, List.set(&2, G.Cell, cs, i, c), x), v)):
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
      <F>_set(r, p, q, c, v, y, o)

#end
def good_set(+cs: +List<G.Cell>, +i: Nat, +c: G.Cell, +k: Zone, +g: Nat, +y: Yes(good(cs, k, g)), +f: Yes(fits(Some{i}, c, k, g))) -> Yes(good(List.set(&2, G.Cell, cs, i, c), k, g)):
  +g1 = $G1
  +g2 = $G2
  +g3 = $G3
  +g4 = $G4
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

