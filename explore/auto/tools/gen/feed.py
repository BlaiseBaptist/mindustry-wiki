import sys; sys.path.insert(0,'/tmp/gen')
import scene
R="S.h_r(e)"
ES="Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item)"
Q="Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))"
DF=[("e","S.Hall"),("t","B.Tick"),("xs","+List<Sp.Spot>"),("x","Sp.Spot"),("j","Nat"),("p","B.Part"),("item","M.Item"),("quick","Bool"),("entry","Maybe<&2, Nat>"),("dir","Game.Rot"),("back","Nat"),("z","Pu.Sizes"),("g","Nat"),("top","Nat")]
NM=", ".join(a for a,_ in DF); PNM=", ".join("+"+a for a,_ in DF); PAR=", ".join(f"+{a}: {b}" for a,b in DF)
D="Dock{"+NM+"}"; PD="Dock{"+PNM+"}"
YS=lambda f,d:f"List.set(&2, Sp.Spot, xs, j, Sp.Head{{{f}, item, quick, {d}, 0n}})"
MB="Maybe<&2, B.Work>"
SETUP=[("gears","Pu.Gears(S.h_r(e), z)"),("long","Bo.Long(S.h_r(e), item, quick)"),
 ("gx","{List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}"),("gp","{List.get(&2, B.Part, S.h_parts(e), j) == Some{p} : Maybe<&2, B.Part>}"),
 ("ev",f"M.Yes(Pl.every(Pl.Feeds{{j, item}}, {ES}))"),("so",f"M.Yes(Pl.some(Pl.Opens{{j, False{{}}}}, {ES}))"),
 ("most",f"T.Le(g, Nat.mul(5n, {Q}))"),("gap",f"T.Le(Nat.mul(Sp.apart(quick), Sp.r_owed(S.h_r(e))), {Q})"),
 ("way",f"T.Le(Nat.mul(Li.wait(1n+Pu.path(False{{}}, quick), Sp.room(quick, False{{}})), Sp.r_owed(S.h_r(e))), {Q})")]
def both(l):
    return l[0] if len(l)==1 else f"M.Both({l[0]}, {both(l[1:])})"
def tup(l): return l[0] if len(l)==1 else f"({l[0]}, {tup(l[1:])})"
SN=[a for a,_ in SETUP]
SH=", ".join(f"+{a}: {b}" for a,b in SETUP)
ST_=lambda f,d,w:f"Pu.Stand(e, None{{}}, {YS(f,d)}, {w})"
CALM=lambda k,d:f"Li.Calm(g, Sp.r_owed(S.h_r(e)), {Q}, Sp.room(quick, False{{}}), {k}, Dr.rear({d}))"
FED=lambda k,w:both([ST_("fresh","due",w),CALM(k,"due"),f"{{Dr.many(due) == Nat.add({k}, many_of(x)) : Nat}}",f"{{Se.done_of({w}) == Nil{{}} : +List<Nat>}}",f"Pu.Fuel(Nat.mul(3n, top), top, {w})"])
FH="+st: "+ST_("fresh","due","w")+", +ca: "+CALM("k","due")+", +ma: {Dr.many(due) == Nat.add(k, many_of(x)) : Nat}, +dn: {Se.done_of(w) == Nil{} : +List<Nat>}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w)"
def destr(names,src,plus=True):
    # nested pair patterns; last name without + 
    out=[]; cur=src
    for i,n in enumerate(names[:-2]):
        out.append(f"  (+{n}, {src}{i}) = {cur}"); cur=f"{src}{i}"
    out.append(f"  (+{names[-2]}, {names[-1]}) = {cur}")
    return "\n".join(out)
GIV="B.supply(back)"
H=f'''# One item from outside goes on the head of its line, or the head says no
# because its last item is still near the start.

def many_of(x: Sp.Spot) -> Nat:
  match x:
    case Sp.Head{{fresh, item, quick, due, h}}:
      Dr.many(due)
    case o:
      0n

# The print before the feed: its blocks xs, the head x at j, its credit g.
type Dock is Data:
  Dock{{{", ".join(f"{a}: {b}" for a,b in DF)}}}

def site(d: Dock) -> Dr.Site:
  match d:
    case {PD}:
      Dr.Site{{S.h_parts(e), t, back, entry, dir, item}}

# What is checked of the way in, and of the line.
def Way(d: Dock) -> Data:
  match d:
    case {PD}:
      {both([b for _,b in SETUP])}

# After k items. The head's own entry holds no credit; the true one is beside it.
def Fed(d: Dock, +k: Nat, +w: B.Work) -> Data:
  match d:
    case {PD}:
      M.Both(Way({D}), Sigma<&2, &2, Dr.Due, +due => Sigma<&2, &2, Bool, +fresh => {FED("k","w")}>>)

def due_few(due: Dr.Due) -> T.Le(Dr.many(due), 3n):
  match due:
    case Dr.D0{{}}:
      {{==}}
    case Dr.D1{{a}}:
      {{==}}
    case Dr.D2{{a, b}}:
      {{==}}
    case Dr.D3{{a, b, c}}:
      {{==}}

def fed_few(d: Dock, +k: Nat, +w: B.Work, h: Fed(d, k, w)) -> T.Le(k, 3n):
  match d:
    case {PD}:
      (a, h1) = h
      (+due, h2) = h1
      (+fresh, h3) = h2
      (st, h4) = h3
      (ca, h5) = h4
      (ma, h6) = h5
      A.le_trans(k, Dr.many(due), 3n, (%Equal.sym(Nat, Dr.many(due), Nat.add(k, many_of(x)), ma) : T.Le(k, _)
        A.le_add_r(k, many_of(x))), due_few(due))

# ---- Lists ----

def get_set(xs: +List<Sp.Spot>, j: Nat, +x: Sp.Spot, +y: Sp.Spot, +h: {{List.get(&2, Sp.Spot, xs, j) == Some{{x}} : Maybe<&2, Sp.Spot>}}) -> {{List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, j, y), j) == Some{{y}} : Maybe<&2, Sp.Spot>}}:
  match xs j:
    case Nil{{}} j2:
      Empty.absurd({{List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, Nil{{}}, j2, y), j2) == Some{{y}} : Maybe<&2, Sp.Spot>}}, Su.none_no(~Sp.Spot, x, h))
    case Con{{+a, +r}} 0n:
      {{==}}
    case Con{{+a, +r}} 1n++m:
      get_set(r, m, x, y, h)

def set_set(xs: +List<Sp.Spot>, j: Nat, +x: Sp.Spot, +y: Sp.Spot) -> {{List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, j, x), j, y) == List.set(&2, Sp.Spot, xs, j, y) : +List<Sp.Spot>}}:
  match xs j:
    case Nil{{}} j2:
      {{==}}
    case Con{{+a, +r}} 0n:
      {{==}}
    case Con{{+a, +r}} 1n++m:
      Equal.cong(+List<Sp.Spot>, +List<Sp.Spot>, s => a <> s, List.set(&2, Sp.Spot, List.set(&2, Sp.Spot, r, m, x), m, y), List.set(&2, Sp.Spot, r, m, y), set_set(r, m, x, y))

# ---- The updates left ----

def fuel_all(+n: Nat, +top: Nat, w: B.Work, h: Pu.Fuel(n, top, w)) -> Pu.Fuel(Nat.mul(3n, top), top, w):
  match w:
    case B.Work{{+cells, +done, +todo, sold, wrong, lost}}:
      (+a, b) = h
      fuel_go(top, M.len(todo), M.len(done), S.naps(cells), b)

def fuel_go(+top: Nat, +t: Nat, +d: Nat, +x: Nat, +b: T.Le(Nat.add(Nat.add(t, d), x), top)) -> M.Both(T.Le(Nat.add(Nat.mul(3n, t), Nat.mul(2n, x)), Nat.mul(3n, top)), T.Le(Nat.add(Nat.add(t, d), x), top)):
  (T.lin(T.Claim{{T.Plus{{T.Times{{3n, T.V{{1n}}}}, T.Times{{2n, T.V{{3n}}}}}}, T.Times{{3n, T.V{{0n}}}}}}, [T.Claim{{T.Plus{{T.Plus{{T.V{{1n}}, T.V{{2n}}}}, T.V{{3n}}}}, T.V{{0n}}}}, T.Claim{{T.Plus{{T.Plus{{T.V{{1n}}, T.V{{2n}}}}, T.V{{3n}}}}, T.V{{0n}}}}, T.Claim{{T.Plus{{T.Plus{{T.V{{1n}}, T.V{{2n}}}}, T.V{{3n}}}}, T.V{{0n}}}}], [top, t, d, x], (b, (b, (b, Unit{{}}))), {{==}}), b)

def done_put(+j: Nat, +c: B.Cell, +woke: Bool, w: B.Work) -> {{Se.done_of(B.put(j, c, woke, w)) == Se.done_of(w) : +List<Nat>}}:
  match w:
    case B.Work{{cells, done, todo, sold, wrong, lost}}:
      {{==}}

def done_cells(+ds: +List<B.Cell>, w: B.Work) -> {{Se.done_of(Mo.recell(w, ds)) == Se.done_of(w) : +List<Nat>}}:
  match w:
    case B.Work{{cells, done, todo, sold, wrong, lost}}:
      {{==}}

# Nothing is done yet, so a belt that isn't due sleeps.
def awake_go(fresh: Bool, nap: Bool, +h: {{0n == M.ones(True{{}} && (Bool.not(fresh) && Bool.not(nap))) : Nat}}) -> {{fresh || nap == True{{}} : Bool}}:
  match fresh nap:
    case True{{}} n:
      {{==}}
    case False{{}} True{{}}:
      {{==}}
    case False{{}} False{{}}:
      Empty.absurd({{False{{}} == True{{}} : Bool}}, A.false_true(A.le_of_eq(1n, 0n, Equal.sym(Nat, 0n, 1n, h))))

def awake(+j: Nat, +fresh: Bool, +item: M.Item, +quick: Bool, +due: Dr.Due, +g: Nat, +c: B.Cell, +todo: +List<Nat>, +done: +List<Nat>, +dn: {{done == Nil{{}} : +List<Nat>}}, h: Sp.Queue(j, Sp.Head{{fresh, item, quick, due, g}}, c, todo, done)) -> {{fresh || B.cell_asleep(c) == True{{}} : Bool}}:
  (a, h1) = h
  (+b, n) = h1
  awake_go(fresh, B.cell_asleep(c), (%dn : {{L.count(_, j) == M.ones(True{{}} && (Bool.not(fresh) && Bool.not(B.cell_asleep(c)))) : Nat}}
    b))

# ---- An item gets in ----

def behind_is(w: Maybe<&2, Bool>, +h: M.Yes(Pl.behind(w))) -> {{w == Some{{False{{}}}} : Maybe<&2, Bool>}}:
  match w:
    case None{{}}:
      Empty.absurd({{None{{}} == Some{{False{{}}}} : Maybe<&2, Bool>}}, M.clash(h))
    case Some{{False{{}}}}:
      {{==}}
    case Some{{True{{}}}}:
      Empty.absurd({{Some{{True{{}}}} == Some{{False{{}}}} : Maybe<&2, Bool>}}, M.clash(h))

def in_make({PAR}, +k: Nat, +w: B.Work, +set: Way({D}), +due: Dr.Due, +fresh: Bool, +c: B.Cell, +du: Dr.Due, +out: B.Work,
  +st: Pu.Stand(e, None{{}}, List.set(&2, Sp.Spot, {YS("fresh","due")}, j, Sp.Head{{fresh || B.cell_asleep(c), item, quick, du, 0n}}), out), +ca: {CALM("1n+k","du")}, +ma: {{Dr.many(due) == Nat.add(k, many_of(x)) : Nat}}, +mn: {{Dr.many(du) == 1n+Dr.many(due) : Nat}}, +dn: {{Se.done_of(out) == Nil{{}} : +List<Nat>}}, +fu: Pu.Fuel(Nat.mul(3n, top), top, out)) -> Fed({D}, 1n+k, out):
  (set, (du, (fresh || B.cell_asleep(c), ((%set_set(xs, j, Sp.Head{{fresh, item, quick, due, 0n}}, Sp.Head{{fresh || B.cell_asleep(c), item, quick, du, 0n}}) : Pu.Stand(e, None{{}}, _, out)
    st), (ca, (Equal.trans(Nat, Dr.many(du), 1n+Dr.many(due), 1n+Nat.add(k, many_of(x)), mn, Equal.cong(Nat, Nat, y => 1n+y, Dr.many(due), Nat.add(k, many_of(x)), ma)), (dn, fu)))))))

def in_seen({PAR}, +k: Nat, +w: B.Work, +f: B.From, +way0: Game.Rot, +set: Way({D}), +due: Dr.Due, +fresh: Bool, +c: B.Cell, +c0: B.Cell, {SH}, {FH},
  +gc: {{List.get(&2, B.Cell, B.cells_of(w), j) == Some{{c}} : Maybe<&2, B.Cell>}}, +go: M.Yes(Mo.taker(Some{{p}}, Some{{c}}, way0, f, item)), +wy: {{Pl.door_way(Mo.Door{{Some{{j}}, way0, f, Some{{p}}}}) == Some{{False{{}}}} : Maybe<&2, Bool>}},
  +fit: Sp.Fit(S.h_r(e), p, Sp.Head{{fresh, item, quick, due, 0n}}, c, c0), he: Bo.Headed(e, None{{}}, {YS("fresh","due")}, j, item, quick, fresh, due, c, Mo.land(Mo.Door{{Some{{j}}, way0, f, Some{{p}}}}, item, t, w)),
  bo: De.Boarded(S.h_r(e), w, j, way0, f, item, t, quick, p, c, due, False{{}})) -> Fed({D}, 1n+k, Mo.land(Mo.Door{{Some{{j}}, way0, f, Some{{p}}}}, item, t, w)):
  (+s1, he1) = he
  (+mn, gr) = he1
  (+next, b1) = bo
  (+land, grew) = b1
  +du = {{En.added(due, Sp.apart(quick), Pu.path(False{{}}, quick)) : Dr.Due}}
  +out = {{Mo.land(Mo.Door{{Some{{j}}, way0, f, Some{{p}}}}, item, t, w) : B.Work}}
  +d = {{B.Belt{{next, Sp.low_of(c), 0n}} : B.Cell}}
  in_make({NM}, k, w, set, due, fresh, c, du, out, s1,
    Li.calm_in(g, Sp.r_owed(S.h_r(e)), {Q}, Sp.room(quick, False{{}}), k, Sp.apart(quick), Pu.path(False{{}}, quick), Dr.rear(due), Dr.rear(du), most, gap, way, ca, gr), ma, mn,
    (%Equal.sym(B.Work, out, B.put(j, d, B.cell_asleep(c), w), land) : {{Se.done_of(_) == Nil{{}} : +List<Nat>}}
      Equal.trans(+List<Nat>, Se.done_of(B.put(j, d, B.cell_asleep(c), w)), Se.done_of(w), Nil{{}}, done_put(j, d, B.cell_asleep(c), w), dn)),
    (%Equal.sym(B.Work, out, B.put(j, d, B.cell_asleep(c), w), land) : Pu.Fuel(Nat.mul(3n, top), top, _)
      fuel_all(1n+Nat.mul(3n, top), top, B.put(j, d, B.cell_asleep(c), w), Fu.fuel_put(Nat.mul(3n, top), top, w, j, c, d, gc, {{==}}, fu))))

def in_found({PAR}, +k: Nat, +w: B.Work, +f: B.From, +way0: Game.Rot, +part: Maybe<&2, B.Part>, +set: Way({D}), +due: Dr.Due, +fresh: Bool, {SH}, {FH},
  +he: {{List.get(&2, B.Part, S.h_parts(e), j) == part : Maybe<&2, B.Part>}}, +go: M.Yes(Mo.taker(part, List.get(&2, B.Cell, B.cells_of(w), j), way0, f, item)), +wy: {{Pl.door_way(Mo.Door{{Some{{j}}, way0, f, part}}) == Some{{False{{}}}} : Maybe<&2, Bool>}},
  fo: Sp.Found(S.h_r(e), Pu.before(None{{}}, Se.todo_of(w)), Se.done_of(w), j, j, Sp.Head{{fresh, item, quick, due, 0n}}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Fed({D}, 1n+k, Mo.land(Mo.Door{{Some{{j}}, way0, f, part}}, item, t, w)):
  (+p1, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (+g1, g23) = gs
  (+g2, g3) = g23
  (+fit1, q) = r4
  +fit = {{(%De.same_part(S.h_parts(e), j, p1, p, g1, gp) : Sp.Fit(S.h_r(e), _, Sp.Head{{fresh, item, quick, due, 0n}}, c, c0)
    fit1) : Sp.Fit(S.h_r(e), p, Sp.Head{{fresh, item, quick, due, 0n}}, c, c0)}}
  +hp = {{Equal.trans(Maybe<&2, B.Part>, part, List.get(&2, B.Part, S.h_parts(e), j), Some{{p}}, Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, S.h_parts(e), j), part, he), gp) : {{part == Some{{p}} : Maybe<&2, B.Part>}}}}
  +wy2 = {{(%hp : {{Pl.door_way(Mo.Door{{Some{{j}}, way0, f, _}}) == Some{{False{{}}}} : Maybe<&2, Bool>}}
    wy) : {{Pl.door_way(Mo.Door{{Some{{j}}, way0, f, Some{{p}}}}) == Some{{False{{}}}} : Maybe<&2, Bool>}}}}
  +go2 = {{(%g2 : M.Yes(Mo.taker(Some{{p}}, _, way0, f, item))
    %hp : M.Yes(Mo.taker(_, List.get(&2, B.Cell, B.cells_of(w), j), way0, f, item))
    go) : M.Yes(Mo.taker(Some{{p}}, Some{{c}}, way0, f, item))}}
  %Equal.sym(Maybe<&2, B.Part>, part, Some{{p}}, hp) : Fed({D}, 1n+k, Mo.land(Mo.Door{{Some{{j}}, way0, f, _}}, item, t, w))
  in_seen({NM}, k, w, f, way0, set, due, fresh, c, c0, {", ".join(SN)}, st, ca, ma, dn, fu, g2, go2, wy2, fit,
    Bo.head_is(e, None{{}}, {YS("fresh","due")}, w, j, way0, f, item, t, p, c, fresh, quick, due, 0n, z, gears, long, get_set(xs, j, x, Sp.Head{{fresh, item, quick, due, 0n}}, gx), gp, g2, wy2, go2, st),
    De.boarded_is(S.h_r(e), w, j, way0, f, item, t, quick, p, c, due, False{{}}, z, gears, Bo.head_runs(S.h_r(e), p, c, c0, fresh, item, quick, due, 0n, fit), wy2, g2, go2))

def in_door(to: Maybe<&2, Nat>, {PAR}, +k: Nat, +w: B.Work, +f: B.From, +way0: Game.Rot, +part: Maybe<&2, B.Part>, +set: Way({D}), +due: Dr.Due, +fresh: Bool, {SH}, {FH},
  +he: {{B.part_at(S.h_parts(e), to) == part : Maybe<&2, B.Part>}}, +go: M.Yes(Mo.taker(part, B.cell_at(B.cells_of(w), to), way0, f, item)), +pa: M.Yes(B.is_place(to, j) && Pl.behind(Pl.door_way(Mo.Door{{to, way0, f, part}})))) -> Fed({D}, 1n+k, Mo.land(Mo.Door{{to, way0, f, part}}, item, t, w)):
  match to:
    case None{{}}:
      Empty.absurd(Fed({D}, 1n+k, Mo.land(Mo.Door{{None{{}}, way0, f, part}}, item, t, w)), M.clash(pa))
    case Some{{+i}}:
      +ij = {{A.eq_of_is_eq(i, j, M.left(Nat.is_eq(i, j), Pl.behind(Pl.door_way(Mo.Door{{Some{{i}}, way0, f, part}})), pa)) : {{i == j : Nat}}}}
      %Equal.sym(Nat, i, j, ij) : Fed({D}, 1n+k, Mo.land(Mo.Door{{Some{{_}}, way0, f, part}}, item, t, w))
      in_found({NM}, k, w, f, way0, part, set, due, fresh, {", ".join(SN)}, st, ca, ma, dn, fu,
        (%ij : {{List.get(&2, B.Part, S.h_parts(e), _) == part : Maybe<&2, B.Part>}}
          he), (%ij : M.Yes(Mo.taker(part, List.get(&2, B.Cell, B.cells_of(w), _), way0, f, item))
          go), behind_is(Pl.door_way(Mo.Door{{Some{{j}}, way0, f, part}}), (%ij : M.Yes(Pl.behind(Pl.door_way(Mo.Door{{Some{{_}}, way0, f, part}})))
          M.right(Nat.is_eq(i, j), Pl.behind(Pl.door_way(Mo.Door{{Some{{i}}, way0, f, part}})), pa))),
        Fi.found(e, None{{}}, {YS("fresh","due")}, w, j, Sp.Head{{fresh, item, quick, due, 0n}}, get_set(xs, j, x, Sp.Head{{fresh, item, quick, due, 0n}}, gx), st))

def in_new(d: Mo.Door, {PAR}, +k: Nat, +w: B.Work, +ds: +List<B.Cell>, +set: Way({D}), +due: Dr.Due, +fresh: Bool, {SH}, {FH.replace("w)","Mo.recell(w, ds))")},
  +re: Mo.Real(S.h_parts(e), [d]), +tk: M.Yes(Mo.takes(B.cells_of(Mo.recell(w, ds)), item, d)), +pa: M.Yes(Pl.passes(Pl.Feeds{{j, item}}, d))) -> Fed({D}, 1n+k, Mo.land(d, item, t, Mo.recell(w, ds))):
  match d:
    case Mo.Door{{+to, +way0, +f, +part}}:
      +o = {{M.fst(Mo.Here(S.h_parts(e), to, part), Unit, re) : Mo.Here(S.h_parts(e), to, part)}}
      +he = {{M.fst({{B.part_at(S.h_parts(e), to) == part : Maybe<&2, B.Part>}}, M.Yes(Mo.plain(part)), o) : {{B.part_at(S.h_parts(e), to) == part : Maybe<&2, B.Part>}}}}
      in_door(to, {NM}, k, Mo.recell(w, ds), f, way0, part, set, due, fresh, {", ".join(SN)}, st, ca, ma, dn, fu, he, tk,
        Go.not_dead(D.dead_part(part, way0, f, item), B.is_place(to, j) && Pl.behind(Pl.door_way(Mo.Door{{to, way0, f, part}})), pa,
          q => A.true_false(Equal.trans(Bool, True{{}}, Mo.taker(part, B.cell_at(B.cells_of(Mo.recell(w, ds)), to), way0, f, item), False{{}}, Equal.sym(Bool, Mo.taker(part, B.cell_at(B.cells_of(Mo.recell(w, ds)), to), way0, f, item), True{{}}, tk), D.dead_shut(part, B.cell_at(B.cells_of(Mo.recell(w, ds)), to), way0, f, item, q)))))

def in_go({PAR}, +k: Nat, +w: B.Work, +ds: +List<B.Cell>, +d: Mo.Door, +out: B.Work, +set: Way({D}), +due: Dr.Due, +fresh: Bool, {SH}, {FH},
  +fl: Mo.Flipped(S.h_parts(e), B.cells_of(w), ds), +tk: M.Yes(Mo.takes(B.cells_of(w), item, d)), +eq: {{out == Mo.land(d, item, t, Mo.recell(w, ds)) : B.Work}},
  both: M.Both(Mo.Real(S.h_parts(e), [d]), M.Yes(Pl.passes(Pl.Feeds{{j, item}}, d)))) -> Fed({D}, 1n+k, out):
  (+r1, +pa) = both
  %Equal.sym(B.Work, out, Mo.land(d, item, t, Mo.recell(w, ds)), eq) : Fed({D}, 1n+k, _)
  in_new(d, {NM}, k, w, ds, set, due, fresh, {", ".join(SN)}, Fu.stand_flip(e, None{{}}, {YS("fresh","due")}, w, ds, fl, st), ca, ma,
    Equal.trans(+List<Nat>, Se.done_of(Mo.recell(w, ds)), Se.done_of(w), Nil{{}}, done_cells(ds, w), dn), Fu.fuel_flip(Nat.mul(3n, top), top, S.h_parts(e), w, ds, fl, fu), r1,
    (%Equal.sym(+List<B.Cell>, B.cells_of(Mo.recell(w, ds)), ds, Mo.cells_new(w, ds)) : M.Yes(Mo.takes(_, item, d))
      Go.door_in(d, S.h_parts(e), B.cells_of(w), ds, item, fl, r1, tk)), pa)

def in_got({PAR}, +k: Nat, +w: B.Work, +got: {MB}, +set: Way({D}), +due: Dr.Due, +fresh: Bool, {SH}, {FH},
  gv: Mo.Given(S.h_parts(e), t, item, {ES}, w, got)) -> Fl.Took(~Dock, ~(d => k => w => Fed(d, k, w)), ~(d => site(d)), {D}, k, got):
  match gv:
    case Inl{{h}}:
      (none, any) = h
      Inl{{none}}
    case Inr{{h}}:
      (+out, h1) = h
      (some, l) = h1
      (+ds, l1) = l
      (+d, l2) = l1
      (+fl, l3) = l2
      (in, l4) = l3
      (tk, eq) = l4
      Inr{{(out, (some, in_go({NM}, k, w, ds, d, out, set, due, fresh, {", ".join(SN)}, st, ca, ma, dn, fu, fl, tk, eq,
        Go.in_both(Pl.Feeds{{j, item}}, S.h_parts(e), {ES}, d, Mo.outs_real(3n, B.part_at(S.h_parts(e), entry), S.h_parts(e), entry, dir, B.supply(back), item, {{==}}), ev, in))))}}

def enter_by({PAR}, +k: Nat, +w: B.Work, +set: Way({D}), +due: Dr.Due, +fresh: Bool, {SH}, {FH}) ->
    Fl.Took(~Dock, ~(d => k => w => Fed(d, k, w)), ~(d => site(d)), {D}, k, B.give(S.h_parts(e), t, entry, dir, B.supply(back), item, w)):
  in_got({NM}, k, w, B.give(S.h_parts(e), t, entry, dir, B.supply(back), item, w), set, due, fresh, {", ".join(SN)}, st, ca, ma, dn, fu,
    Mo.give_is(S.h_parts(e), t, entry, dir, B.supply(back), item, w, S.b_valves(e, {YS("fresh","due")}, B.cells_of(w), Pu.before(None{{}}, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, None{{}}, {YS("fresh","due")}, w, st))))

def enter_own({PAR}, +k: Nat, +w: B.Work, +set: Way({D}), +due: Dr.Due, +fresh: Bool, {FH}, own: Way({D})) -> Fl.Took(~Dock, ~(d => k => w => Fed(d, k, w)), ~(d => site(d)), {D}, k, B.give(S.h_parts(e), t, entry, dir, B.supply(back), item, w)):
  (+gears, s1) = own
  (+long, s2) = s1
  (+gx, s3) = s2
  (+gp, s4) = s3
  (+ev, s5) = s4
  (+so, s6) = s5
  (+most, s7) = s6
  (+gap, way) = s7
  enter_by({NM}, k, w, set, due, fresh, {", ".join(SN)}, st, ca, ma, dn, fu)

def enter_set({PAR}, +k: Nat, +w: B.Work, +set: Way({D}), +due: Dr.Due, +fresh: Bool, {FH}) -> Fl.Took(~Dock, ~(d => k => w => Fed(d, k, w)), ~(d => site(d)), {D}, k, B.give(S.h_parts(e), t, entry, dir, B.supply(back), item, w)):
  enter_own({NM}, k, w, set, due, fresh, st, ca, ma, dn, fu, set)

def enter_at(d: Dock) -> Unit -> Unit:
  match d:
    case o:
      u => u

def enter_in(d: Dock, +k: Nat, +w: B.Work, h: Fed(d, k, w)) -> Fl.Took(~Dock, ~(d => k => w => Fed(d, k, w)), ~(d => site(d)), d, k, B.give(Dr.parts_of(site(d)), Dr.tick_of(site(d)), Dr.front_of(site(d)), Dr.rot_of(site(d)), Dr.giver(site(d)), Dr.item_of(site(d)), w)):
  match d:
    case {PD}:
      (+set, h1) = h
      (+due, h2) = h1
      (+fresh, h3) = h2
      (+st, h4) = h3
      (+ca, h5) = h4
      (+ma, h6) = h5
      (+dn, fu) = h6
      enter_set({NM}, k, w, set, due, fresh, st, ca, ma, dn, fu)

def enter(+d: Dock, +k: Nat, +w: B.Work, +h: Fed(d, k, w)) -> M.Both(T.Le(k, 3n), Fl.Took(~Dock, ~(d => k => w => Fed(d, k, w)), ~(d => site(d)), d, k, B.give(Dr.parts_of(site(d)), Dr.tick_of(site(d)), Dr.front_of(site(d)), Dr.rot_of(site(d)), Dr.giver(site(d)), Dr.item_of(site(d)), w))):
  (fed_few(d, k, w, h), enter_in(d, k, w, h))

# All that an inlet gives in one tick, level units waiting.
law feed_is:
  for +d: Dock
  for +unit: Nat
  for +level: Nat
  for +w: B.Work
  for +h: Fed(d, 0n, w)
  Fl.Filled(~Dock, ~(d => k => w => Fed(d, k, w)), ~(d => site(d)), d, unit, level,
    B.fill.go(6n, Dr.parts_of(site(d)), Dr.tick_of(site(d)), Dr.front_of(site(d)), Dr.rot_of(site(d)), Dr.me_of(site(d)), unit, Dr.item_of(site(d)), B.Fill{{level, 0n, w}}))

def feed_is(d, unit, level, w, h):
  Fl.fill_is(~Dock, ~(d => k => w => Fed(d, k, w)), ~(d => site(d)), ~enter, 6n, d, unit, level, level, 0n, w, h, A.add_zero(level), {{==}})
'''
H=H.replace('''def enter_at(d: Dock) -> Unit -> Unit:
  match d:
    case o:
      u => u

''','')
# helper order: fuel_go before fuel_all
a=H.index("def fuel_all("); b=H.index("def fuel_go("); c=H.index("def done_put(")
H=H[:a]+H[b:c]+H[a:b]+H[c:]
def imports(H,extra):
    t=scene.imports(H).rstrip("\n").split("\n")
    have={x.split()[-1] for x in t}
    import re
    for l in extra:
        n=l.split()[-1]
        if n not in have and re.search(r"(?<![\w.])"+n+r"\.",H): t.append(l); have.add(n)
    return "import Base\n"+"\n".join(sorted({x.replace("../Game","./Game") for x in t if x and x!="import Base"}))+"\n\n"
EX=[f"import ./{f}.bend as {n}" for f,n in [("AutoFill","Fl"),("Arrive","Arr"),("AutoLine","Li"),("AutoBoard","Bo"),("AutoDrop","De"),("Enter","En"),("AutoFuel","Fu"),("AutoGoes","Go"),("AutoFire","Fi"),("AutoDoor","D"),("AutoStep","Se"),("AutoLand","La"),("Law","L"),("AutoSums","Su"),("Game","Game"),("AutoOpen","Op"),("Moves","Mo"),("AutoPlan","Pl"),("AutoPut","Pu"),("AutoSpot","Sp"),("AutoState","S"),("Drift","Dr"),("Machine","M"),("Stock","St"),("Timing","T")]]
if __name__=="__main__":
    open('/home/user/mindustry-wiki/model/AutoFeed.bend','w').write(imports(H,EX)+H)
