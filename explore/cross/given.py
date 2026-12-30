me=src=open("explore/cross/spots.py").read()
exec(src.split("\no=hd+")[0])
i=me.index("_fin=fin"); exec(me[i:me.index("\nif __name__",i)])
hd=hd.replace("import ./LeakGroup.bend as G\n","import ./LeakFeeds.bend as Fe\nimport ./LeakGroup.bend as G\n").replace("import ./LeakStill.bend as R\n","import ./LeakSpots.bend as X\nimport ./LeakStill.bend as R\n").replace("import ./Law.bend as Lw\n","")
hd=hd.replace("import ./LeakFeeds.bend as Fe\n","import ./Law.bend as Law\nimport ./LeakFeeds.bend as Fe\n").replace("import ./Timing.bend as T\n","import ./Rate.bend as Rate\nimport ./SharedSize.bend as S\nimport ./Timing.bend as T\n").replace("import ./Slope","import ./Slope")
U="X.rows(k, X.marks(TS_, 0n, o, tk))"
ALX="X.raws(TS_, 0n, o, tk)"
SP="Se.Spots{i, o, S0, A.pred(B.below(ALX_, 1n)), v, k, B.ranks(ALX_), JS_, XS_}"
CE="B.cells(TS_, 0n, TS_, Nil{}, US_)"
OR="B.order(TS_, 0n)"
OO=OO.replace("Y, S}","Y, S0}").replace("+S:","+S0:").replace("X, Y, S)","X, Y, S0)"); oo=oo.replace("S,","S0,"); OT=OT.replace("S}","S0}")
II="+i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +al: Yes(W.alone(TS_, 0n, N_, ti, k)), +le: Yes(Ti.lean(B.shift(T), TS_, 0n, N_, i, tk)), +hu: Yes(W.hush(TS_, 0n, N_, tk)), +ht: Yes(W.touched(B.touching(tk, ti))), +sn: {B.set_of(tk) == None{} : Maybe<&2, M.Item>}"
ii="i, ti, ei, si, al, le, hu, ht, sn"
o=hd+'''# From a print whose unloader leaks as Tight says: the luck and the places that LeakSetup asks for.
# The timing is the nominal one. The luck keeps the file's order of the blocks and only sets the
# unloader's counters, so that it looks at the belt outside its outlet last.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- Small facts ----

def side_touched(m: Maybe<&2, Game.Rot>, +h: Yes(B.is_side(m))) -> Yes(W.touched(m)):
  match m:
    case None{}:
      h
    case Some{d}:
      h

def free_set(m: Maybe<&2, M.Item>, +a: Yes(H.lets(m, M.Coal{})), +b: Yes(H.lets(m, M.Sand{}))) -> {m == None{} : Maybe<&2, M.Item>}:
  match m:
    case None{}:
      {==}
    case Some{x}:
      match x:
FRS
def spurn_oven(+P: +List<B.Part>, +i: Nat, h: Q.Oven(i, P)) -> Yes(V.spurns(List.get(&2, B.Part, P, i), M.Silicon{})):
  (+on, h1) = h
  (+near, +e) = h1
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, P, i), Some{B.Oven{on, 1, 40, near}}, e) : Yes(V.spurns(_, M.Silicon{}))
  {==}

def port_side(tk: B.Tile, +X: Nat, +Y: Nat, +S0: Game.Rot, +uk: Yes(W.is_unl(B.block_of(tk))), +ck: Yes(C.over_link(tk, C.port_cell(X, Y)))) -> Yes(B.is_side(B.touching(tk, OT_))):
  match tk:
    case B.Tile{+b, +x, +y, +r, +it, +to, +ls}:
      +one = {Ti.unl_one(b, uk) : {B.size(b) == 1n : Nat}}
      +c = {(%one : Yes(M.inside(4n+X, x, _) && M.inside(4n+Y, y, _))
        ck) : Yes(M.inside(4n+X, x, 1n) && M.inside(4n+Y, y, 1n))}
      %PF.only(x, 4n+X, M.left(M.inside(4n+X, x, 1n), M.inside(4n+Y, y, 1n), c)) : Yes(B.is_side(B.touching(B.Tile{b, _, y, r, it, to, ls}, OT_)))
      %PF.only(y, 4n+Y, M.right(M.inside(4n+X, x, 1n), M.inside(4n+Y, y, 1n), c)) : Yes(B.is_side(B.touching(B.Tile{b, 4n+X, _, r, it, to, ls}, OT_)))
      Mo.unl_belt(S0, b, X, Y, r, it, to, ls, one)

def out_dir(G_, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), +X: Nat, +Y: Nat, +S0: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S0))) -> {B.touching(tk, OT_) == Some{S0} : Maybe<&2, Game.Rot>}:
  Mo.side_is(B.touching(tk, OT_), S0, side_touched(B.touching(tk, OT_), port_side(tk, X, Y, S0, uk, ck)), +d => +e =>
    Sl.same_rot_e(d, S0, M.left(P.same_rot(d, S0), True{}, edge_side(tk, X, Y, S0, d, C.edge(T, k, tk, ek, X, Y, S0, C.G1{}, d, B.Conveyor{}, S0, {==}, lo, L.on_some(B.touching(tk, OT_), d, e))))))

def lift_none(+P: +List<B.Part>, +k: Nat, +s: Maybe<&2, M.Item>, +e: {s == None{} : Maybe<&2, M.Item>}, +h: {List.get(&2, B.Part, P, k) == Some{B.Lifter{s, 11, 60}} : Maybe<&2, B.Part>}) -> {List.get(&2, B.Part, P, k) == Some{B.Lifter{None{}, 11, 60}} : Maybe<&2, B.Part>}:
  (%e : {List.get(&2, B.Part, P, k) == Some{B.Lifter{_, 11, 60}} : Maybe<&2, B.Part>}
    h)

def belt_cell(+l: Game.Link, +s: Game.Rot, +ts: +List<B.Tile>, +used: +List<B.Row>, +o: Nat, +eo: C.At(ts, o, B.outside(B.Conveyor{}, l, s, None{}))) -> Se.First(o, B.Belt{M.Empty{}, M.one(), 0n}, B.cells(ts, 0n, ts, Nil{}, used), B.order(ts, 0n)):
  match l:
    case Game.Link{+x, +y}:
      Wh.first(ts, used, o, B.outside(B.Conveyor{}, Game.Link{x, y}, s, None{}), eo, {==})

# ---- The parts of Setup ----

def fed(D_, II_, OO_) -> Se.Fed(i, o, S0, A.pred(B.below(ALX_, 1n)), v, PS_, C.feeds_here(T, I, Os)):
  +ov = {Z.oven_at(TS_, on, i, ti, C.in_site(T, I, Os, i, ti, ei), si) : Q.Oven(i, PS_)}
  (((Wh.hidden(TS_, on, i, X.safes_i(TS_, d_, i, ti, ei, si, al, PS_, spurn_oven(PS_, i, ov), 0n, {==})), Wh.hidden(TS_, on, o, X.safes_o(TS_, d_, oo_, PS_, 0n, {==}))),
    (Fe.unfed_i(C.back_leads(T, I), g_, i, ti, ei, si, 0n, C.low(T, I, Os), {==}), Fe.unfed_o(C.back_leads(T, I), g_, k, tk, ek, X, Y, S0, ck, o, eo, no, 0n, C.low(T, I, Os), {==}))),
   (ov, (Mo.mouth(g_, on, X, Y, S0, o, eo, v, ev), Mo.sink(TS_, on, C.spot_out(X, Y, S0, C.G2{}), S0, v, ev))))

def ringed(D_, II_, OO_) -> Se.Ringed(i, o, S0, A.pred(B.below(ALX_, 1n)), k, B.ranks(ALX_), JS_, XS_, PS_):
  +gk = {C.in_site(T, I, Os, k, tk, ek) : C.At(TS_, k, tk)}
  +gi = {C.in_site(T, I, Os, i, ti, ei) : C.At(TS_, i, ti)}
  +tt = {out_dir(g_, k, tk, ek, uk, X, Y, S0, ck, lo) : {B.touching(tk, OT_) == Some{S0} : Maybe<&2, Game.Rot>}}
  +pa = {X.one_low(TS_, i, 0n, o, tk, ti, gi, (%Equal.sym(Nat, Nat.add(i, 0n), i, A.add_zero(i)) : No(Nat.is_eq(_, o))
    N.lt_no2(i, o, A.lt_le_trans(i, N_, o, C.at_short(B.shift(T), i, ti, ei), no), Nat.is_eq(i, o), {==})), ht) : Yes(Nat.is_lt(0n, B.below(ALX_, 1n)))}
  +lg = {X.long(TS_, o, 0n, o, tk, OT_, ALX_, eo, (%Equal.sym(Nat, Nat.add(o, 0n), o, A.add_zero(o)) : Yes(Nat.is_eq(_, o))
    M.nat_same(o)), (%Equal.sym(Maybe<&2, Game.Rot>, B.touching(tk, OT_), Some{S0}, tt) : Yes(W.touched(_))
    {==})) : Yes(Nat.is_le(1n+B.below(ALX_, 1n), X.plen(B.ranks(ALX_))))}
  ((lift_none(PS_, k, B.set_of(tk), sn, Z.lift_at(TS_, on, k, tk, gk, uk)), (Ri.pins(TS_, d_, i, le, 0n, {==}), X.places_all(TS_, o, d_, i, hu, o, OT_, S0, tt, pa, 0n, {==}, eo, A.add_zero(o)))),
   ((X.all_in(TS_, TS_, N_, i, k, tk, o, 0n, {==}), X.two_up(B.below(ALX_, 1n), X.plen(B.ranks(ALX_)), pa, lg)),
    (Pl.refute(Nat.is_eq(k, i), +y => Z.sm_no_unl(B.block_of(ti), si, (%L.same_at(TS_, k, i, tk, ti, M.nat_sound(k, i, y), gk, gi) : Yes(W.is_unl(B.block_of(_)))
      uk))), N.lt_no2(k, o, A.lt_le_trans(k, N_, o, C.at_short(B.shift(T), k, tk, ek), no), Nat.is_eq(k, o), {==}))))

def began(D_, II_, OO_) -> Se.Began(i, o, k, B.ranks(ALX_), JS_, XS_, PS_, CE_, OR_):
  +n = {List.length(&2, B.Part, PS_) : Nat}
  (((%X.rows_at(k, X.marks(TS_, 0n, o, tk)) : Se.First(k, B.Lift{0, M.Silicon{}, B.ranks(B.partners(B.near(TS_, 0n, tk), _))}, CE_, OR_)
      Ri.lift_first(TS_, US_, k, tk, C.in_site(T, I, Os, k, tk, ek), uk)),
     (Ri.smelt_first(TS_, US_, i, ti, C.in_site(T, I, Os, i, ti, ei), si), belt_cell(C.spot_out(X, Y, S0, C.G1{}), S0, TS_, US_, o, eo))),
   ((Wh.avoids(n, TS_, on, US_, [k], i, X.shy_i(TS_, g_, k, i, ti, C.in_site(T, I, Os, i, ti, ei), al, 0n, {==})), Wh.avoids(n, TS_, on, US_, [k], o, X.shy_o(TS_, g_, k, tk, ek, oo_, 0n, {==}))),
    (Ri.ovens(TS_, d_, US_, i, 0n, {==}), Ri.hollows(TS_, TS_, US_, o, tk, 0n, {==}))))

def given(D_, II_, OO_, +levels: +List<Nat>, +clock: Nat, +warm: Bool, +fault: Bool) -> Se.Given(A.pred(B.smelters(T)), SP_, B.Live{B.Plant{PS_, C.feeds_here(T, I, Os)}, B.State{CE_, OR_, levels, clock, warm, fault}}):
  ((fed(d_, ii_, oo_), ringed(d_, ii_, oo_)), (Fe.spare(T, I, Os, on, i, ti, ei, si), began(d_, ii_, oo_)))

# ---- Finding them ----

def Ready(+d: B.Design) -> Type:
  &l: B.Luck -> (&s: Se.Spots -> Se.Setup(d, l, s))

def power_here(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +grid: +List<Game.Link>) -> +List<Bool>:
  B.power(TS_, B.grid_nodes(grid, B.shift(T)), B.grid_of(B.leads(I, B.shift(T), N_)))

def ready(+w0: Nat, +h0: Nat, +grid: +List<Game.Link>, G_, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), II_, OO_) -> Ready(B.Design{B.Layout{w0, h0, T}, I, Os, grid}):
  +l = {B.Luck{Nil{}, US_} : B.Luck}
  (l, (SP_, given(T, I, Os, w, power_here(T, I, Os, grid), k, tk, ek, uk, ii_, oo_, B.zeros(C.feeds_here(T, I, Os)), 0n, False{},
    Bool.not(B.placed(B.Design{B.Layout{w0, h0, T}, I, Os, grid})) || B.dock_short(B.site(B.Design{B.Layout{w0, h0, T}, I, Os, grid}), l))))

def put_2(+w0: Nat, +h0: Nat, +grid: +List<Game.Link>, G_, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), II_, +X: Nat, +Y: Nat, +S0: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +lo: Yes(B.looks_out(B.bounds(T), X, Y, S0)), h: Mo.Put(B.drains(Os, B.shift(T)), X, Y, S0)) -> Ready(B.Design{B.Layout{w0, h0, T}, I, Os, grid}):
  (p, q) = h
  (+a, ea0) = p
  (+b, eb0) = q
  +ea = {ea0 : C.At(C.drawn_out(T, Os), a, OT_)}
  +eb = {eb0 : C.At(C.sinks(T, Os), b, C.void_tile(P.Outlet{X, Y, S0}, C.G2{}))}
  +xs = {C.extras(T, I) : +List<B.Tile>}
  +ds = {C.drawn_out(T, Os) : +List<B.Tile>}
  +bs = {B.backs(C.back_leads(T, I)) : +List<B.Tile>}
  +ks = {C.sinks(T, Os) : +List<B.Tile>}
  +r3 = {List.append(&2, B.Tile, bs, ks) : +List<B.Tile>}
  +r2 = {List.append(&2, B.Tile, ds, r3) : +List<B.Tile>}
  +r1 = {List.append(&2, B.Tile, xs, r2) : +List<B.Tile>}
  ready(w0, h0, grid, g_, k, tk, ek, uk, ii_, X, Y, S0, ck, lo, Nat.add(N_, Nat.add(B.tlen(xs), a)),
    C.at_right(B.shift(T), r1, Nat.add(B.tlen(xs), a), OT_, C.at_right(xs, r2, a, OT_, C.at_left(ds, a, r3, OT_, ea))), A.le_add_r(N_, Nat.add(B.tlen(xs), a)),
    Nat.add(N_, Nat.add(B.tlen(xs), Nat.add(B.tlen(ds), Nat.add(B.tlen(bs), b)))),
    C.at_right(B.shift(T), r1, Nat.add(B.tlen(xs), Nat.add(B.tlen(ds), Nat.add(B.tlen(bs), b))), VT_, C.at_right(xs, r2, Nat.add(B.tlen(ds), Nat.add(B.tlen(bs), b)), VT_, C.at_right(ds, r3, Nat.add(B.tlen(bs), b), VT_, C.at_right(bs, ks, b, VT_, eb)))))

def way_2(+w0: Nat, +h0: Nat, +grid: +List<Game.Link>, G_, +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +uk: Yes(W.is_unl(B.block_of(tk))), II_, +X: Nat, +Y: Nat, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), h: Mo.Way(Os, X, Y)) -> Ready(B.Design{B.Layout{w0, h0, T}, I, Os, grid}):
  (+m, h1) = h
  (+S0, e0) = h1
  +em = {e0 : C.OutAt(Os, m, P.Outlet{X, Y, S0})}
  put_2(w0, h0, grid, g_, k, tk, ek, uk, ii_, X, Y, S0, ck, L.looks_of(T, X, Y, S0, C.out_port(Os, m, T, B.bounds(T), P.Outlet{X, Y, S0}, em, outs_good(g_))),
    Mo.put_at(Os, m, B.shift(T), X, Y, S0, em, Mo.unl_faces(B.find(B.shift(T), 0n, 4n+X, 4n+Y), Nat.add(k, 0n), tk, S0,
      C.found_is(B.shift(T), k, 0n, tk, C.port_cell(X, Y), ek, ck, PF.apart_pre(B.shift(T), PF.outer(I, Os, B.shift(T)), C.world_apart(g_))), uk)))

def outs_good(G_) -> Yes(B.outlets_ok(Os, T, B.bounds(T))):
  (a, r1) = w
  (b, r2) = r1
  (c, d) = r2
  d

def leaks_2(+w0: Nat, +h0: Nat, +grid: +List<Game.Link>, G_, +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +al: Yes(W.alone(TS_, 0n, N_, ti, k)), +le: Yes(Ti.lean(B.shift(T), TS_, 0n, N_, i, tk)), +hu: Yes(W.hush(TS_, 0n, N_, tk)), +ht: Yes(W.touched(B.touching(tk, ti))), h: W.Leaks(T, I, Os, tk)) -> Ready(B.Design{B.Layout{w0, h0, T}, I, Os, grid}):
  (h1, h2) = h
  (uk0, la0) = h1
  (h3, h4) = h2
  (u2, lb0) = h3
  (+X, h5) = h4
  (+Y, h6) = h5
  (ck0, h7) = h6
  (of, ou0) = h7
  +uk = {uk0 : Yes(W.is_unl(B.block_of(tk)))}
  +la = {la0 : Yes(H.lets(B.set_of(tk), M.Coal{}))}
  +lb = {lb0 : Yes(H.lets(B.set_of(tk), M.Sand{}))}
  +ck = {ck0 : Yes(C.over_link(tk, C.port_cell(X, Y)))}
  +ou = {ou0 : Yes(Nat.is_le(1n, S.outs_at(Os, X, Y)))}
  way_2(w0, h0, grid, g_, k, tk, ek, uk, i, ti, ei, si, al, le, hu, ht, free_set(B.set_of(tk), la, lb), X, Y, ck, Mo.way_of(Os, X, Y, ou))

def tight_2(+w0: Nat, +h0: Nat, +grid: +List<Game.Link>, G_, h: Ti.Tight(T, I, Os)) -> Ready(B.Design{B.Layout{w0, h0, T}, I, Os, grid}):
  (+i, h1) = h
  (+ti, h2) = h1
  (+k, h3) = h2
  (+tk, h4) = h3
  (a, b) = h4
  (a1, a2) = a
  (ei0, si0) = a1
  (a3, lk) = a2
  (ek0, al0) = a3
  (le0, b1) = b
  (hu0, ht0) = b1
  +ei = {ei0 : C.At(B.shift(T), i, ti)}
  +si = {si0 : Yes(PF.sm(ti))}
  +ek = {ek0 : C.At(B.shift(T), k, tk)}
  +al = {al0 : Yes(W.alone(TS_, 0n, N_, ti, k))}
  +le = {le0 : Yes(Ti.lean(B.shift(T), TS_, 0n, N_, i, tk))}
  +hu = {hu0 : Yes(W.hush(TS_, 0n, N_, tk))}
  +ht = {ht0 : Yes(W.touched(B.touching(tk, ti)))}
  leaks_2(w0, h0, grid, g_, i, ti, ei, si, k, tk, ek, al, le, hu, ht, lk)

law set_up:
  for +d: B.Design
  for +q: Rate.Request
  for +lg: Yes(B.legal(d, q))
  for h: Ti.Tighten(d)
  Ready(d)

def set_up(d, q, lg, h):
  match d:
    case B.Design{B.Layout{+w0, +h0, +T}, +I, +Os, +grid}:
      tight_2(w0, h0, grid, T, I, Os, C.world_of(w0, h0, T, I, Os, grid, q, lg), h)
'''
j0=o.index("def outs_good("); j1=o.index("def leaks_2("); j2=o.index("def way_2(")
o=o[:j2]+o[j0:j1]+o[j2:j0]+o[j1:]
o=o.replace("def lift_none(",'''def lift_none(''').replace("def out_dir(",'''def edge_side(+p: B.Tile, +x: Nat, +y: Nat, +s: Game.Rot, +d: Game.Rot, h: C.Edge(p, x, y, s, C.G1{}, d)) -> Yes(P.same_rot(d, s) && True{}):
  (a, b) = h
  a

def out_dir(''')
o=o.replace("FRS\n","".join(f"        case M.{x}{{}}:\n          Empty.absurd({{Some{{M.{x}{{}}}} == None{{}} : Maybe<&2, M.Item>}}, M.clash({'b' if x=='Coal' else 'a'}))\n" for x in ("Coal","Sand","Silicon"))+"\n")
def fin2(o):
    for a,b in (("II_",II),("ii_",ii),("SP_",SP),("US_",U),("CE_",CE),("OR_",OR),("ALX_",ALX),("VT_","C.void_tile(P.Outlet{X, Y, S0}, C.G2{})")):
        o=re.sub(r"(?<![A-Za-z0-9_])"+a+r"(?![A-Za-z0-9_])",lambda m:b,o)
    o=re.sub(r"(?<![A-Za-z0-9_])US_(?![A-Za-z0-9_])",lambda m:U,o); o=re.sub(r"(?<![A-Za-z0-9_])ALX_(?![A-Za-z0-9_])",lambda m:ALX,o)
    return fin(o)
open("model/LeakGiven.bend","w").write(fin2(o))
