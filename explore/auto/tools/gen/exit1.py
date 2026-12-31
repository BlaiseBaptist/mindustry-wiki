f='/home/user/mindustry-wiki/model/AutoExit.bend'
SET=lambda l,i,y:"List.set(&2, Sp.Spot, %s, %s, %s)"%(l,i,y)
GET=lambda l,i,y:"{List.get(&2, Sp.Spot, %s, %s) == Some{%s} : Maybe<&2, Sp.Spot>}"%(l,i,y)
hop=open('/home/user/mindustry-wiki/model/AutoHop.bend').read()
imps=hop[:hop.index("\n\n")]
imps=imps.replace("import ./AutoCount.bend as Co\n","import ./AutoBooks.bend as Bk\nimport ./AutoCaps.bend as Ca\nimport ./AutoCount.bend as Co\n").replace("import ./AutoFuel.bend as Fu\n","import ./AutoFlow.bend as Fw\nimport ./AutoFull.bend as Fl\nimport ./AutoGauge.bend as Ga\n").replace("import ./AutoLevel.bend as Le\n","import ./AutoHop.bend as Ho\nimport ./AutoLand.bend as La\nimport ./AutoLevel.bend as Le\nimport ./AutoOpen.bend as Op\n").replace("import ./PhaseLink.bend as Ln\n","").replace("import ./Timing.bend as T","import ./Stock.bend as St\nimport ./Timing.bend as T")
o=imps+f'''

# The end of a phase conveyor is updated: it hands an item to a smelter, or every smelter is full.

# ---- All full ----

def full_spot(x: Sp.Spot, +k: Nat, +i: Nat, +ru: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +parts: +List<B.Part>, +cells: +List<B.Cell>, +item: M.Item, +ws: +List<B.Way>, +va: Mo.Valves(parts, cells), +get: {{List.get(&2, B.Cell, cells, k) == Some{{c}} : Maybe<&2, B.Cell>}}, +fit: Sp.Fit(ru, p, x, c, c0),
  +so: M.Yes(Bool.not(Pl.is_melt(Some{{Pl.kind(x)}})) || Pl.some_way(ws, Pl.Into{{k, item}}, parts, i)), +no: Mo.Nobody(ws, parts, cells, B.plain(i), item)) -> Fl.full_at(x, item):
  match x:
    case Sp.Melt{{+fresh, +did, +out, +g, +coal, +sand, +made, +steps, +rest}}:
      full_melt(k, cells, item, coal, sand, made, Sp.clock_of(c), Sp.turn_of(c), parts,
        Equal.trans(Maybe<&2, B.Cell>, List.get(&2, B.Cell, cells, k), Some{{c}}, Some{{B.Smelt{{coal, sand, made, Sp.clock_of(c), Sp.turn_of(c)}}}}, get,
          Equal.cong(B.Cell, Maybe<&2, B.Cell>, z => Some{{z}}, c, B.Smelt{{coal, sand, made, Sp.clock_of(c), Sp.turn_of(c)}}, Fi.melt_cell(ru, p, c, c0, fresh, did, coal, sand, made, steps, rest, fit))),
        Op.shuts_ways(ws, i, Pl.Into{{k, item}}, parts, cells, va, so, no))
    case Sp.Head{{fresh, it, quick, due, h}}:
      Unit{{}}
    case Sp.Drain{{fresh, quick, side, due, s}}:
      Unit{{}}
    case Sp.Idle{{fresh}}:
      Unit{{}}
    case Sp.Link{{fresh, lit, lk, odd, had, far}}:
      Unit{{}}
    case Sp.Tail{{fresh, lit, lk, lr, lh, from}}:
      Unit{{}}
    case Sp.Rest{{}}:
      Unit{{}}

def full_all(parts: +List<B.Part>, xs: +List<Sp.Spot>, cs: +List<B.Cell>, os: +List<B.Cell>, +ru: Sp.Rule, +todo: +List<Nat>, +done: +List<Nat>, +k: Nat, +i: Nat, +all: +List<B.Part>, +cells: +List<B.Cell>, +item: M.Item, +ws: +List<B.Way>, +va: Mo.Valves(all, cells),
  +good: Sp.Good(parts, xs, cs, os, ru, todo, done, k), +su: Fl.Sub(cs, cells, k), +so: M.Yes(Pl.reaches_by(Pl.kinds_of(xs), k, ws, all, i, item)), +no: Mo.Nobody(ws, all, cells, B.plain(i), item)) -> Fl.Full(xs, item):
  match parts xs cs os:
    case +parts Nil{{}} +cs +os:
      Unit{{}}
    case Con{{+p, +ps}} Con{{+x, +r}} Con{{+c, +cr}} Con{{+c0, +or}}:
      (g1, g2) = good
      (fit, q) = g1
      (get, su2) = su
      (full_spot(x, k, i, ru, p, c, c0, all, cells, item, ws, va, get, fit, M.left(Bool.not(Pl.is_melt(Some{{Pl.kind(x)}})) || Pl.some_way(ws, Pl.Into{{k, item}}, all, i), Pl.reaches_by(Pl.kinds_of(r), 1n+k, ws, all, i, item), so), no),
        full_all(ps, r, cr, or, ru, todo, done, 1n+k, i, all, cells, item, ws, va, g2, su2, M.right(Bool.not(Pl.is_melt(Some{{Pl.kind(x)}})) || Pl.some_way(ws, Pl.Into{{k, item}}, all, i), Pl.reaches_by(Pl.kinds_of(r), 1n+k, ws, all, i, item), so), no))
    case Nil{{}} Con{{+x, +r}} +cs +os:
      Empty.absurd(Fl.Full(x <> r, item), good)
    case Con{{+p, +ps}} Con{{+x, +r}} Nil{{}} +os:
      Empty.absurd(Fl.Full(x <> r, item), good)
    case Con{{+p, +ps}} Con{{+x, +r}} Con{{+c, +cr}} Nil{{}}:
      Empty.absurd(Fl.Full(x <> r, item), good)

def full_is(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +ws: +List<B.Way>, +st: Pu.Stand(e, v, xs, w), +so: M.Yes(Pl.reaches_by(Pl.p_kinds(S.h_p(e)), 0n, ws, S.h_parts(e), i, item)), +no: Mo.Nobody(ws, S.h_parts(e), B.cells_of(w), B.plain(i), item)) -> Fl.Full(xs, item):
  full_all(S.h_parts(e), xs, B.cells_of(w), S.h_olds(e), S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), 0n, i, S.h_parts(e), B.cells_of(w), item, ws,
    S.b_valves(e, xs, B.cells_of(w), Pu.before(v, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, v, xs, w, st)),
    S.b_good(e, xs, B.cells_of(w), Pu.before(v, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, v, xs, w, st)), Fl.sub_self(B.cells_of(w)),
    (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(xs), Pl.p_kinds(S.h_p(e)), S.b_kinds(e, xs, B.cells_of(w), Pu.before(v, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, v, xs, w, st))) : M.Yes(Pl.reaches_by(_, 0n, ws, S.h_parts(e), i, item))
      so), no)

# ---- Two spots on top of the full smelters ----

def full_set(xs: +List<Sp.Spot>, j: Nat, +item: M.Item, +y: Sp.Spot, +fy: Fl.full_at(y, item), +h: Fl.Full(xs, item)) -> Fl.Full({SET("xs","j","y")}, item):
  match xs j:
    case Nil{{}} j:
      Unit{{}}
    case Con{{+x, +r}} 0n:
      (a, b) = h
      (fy, b)
    case Con{{+x, +r}} 1n+j:
      (a, b) = h
      (a, full_set(r, j, item, y, fy, b))

def melts_set(xs: +List<Sp.Spot>, j: Nat, +x: Sp.Spot, +y: Sp.Spot, +nx: M.No(Pl.is_melt(Some{{Pl.kind(x)}})), +ny: M.No(Pl.is_melt(Some{{Pl.kind(y)}})), +e: {GET("xs","j","x")}) -> {{Ca.melts(Pl.kinds_of({SET("xs","j","y")})) == Ca.melts(Pl.kinds_of(xs)) : Nat}}:
  match xs j:
    case Nil{{}} j:
      {{==}}
    case Con{{+a, +r}} 0n:
      %Equal.sym(Sp.Spot, a, x, Su.some_is(~Sp.Spot, a, x, e)) : {{Nat.add(M.ones(Pl.is_melt(Some{{Pl.kind(y)}})), Ca.melts(Pl.kinds_of(r))) == Nat.add(M.ones(Pl.is_melt(Some{{Pl.kind(_)}})), Ca.melts(Pl.kinds_of(r))) : Nat}}
      %Equal.sym(Bool, Pl.is_melt(Some{{Pl.kind(x)}}), False{{}}, nx) : {{Nat.add(M.ones(Pl.is_melt(Some{{Pl.kind(y)}})), Ca.melts(Pl.kinds_of(r))) == Nat.add(M.ones(_), Ca.melts(Pl.kinds_of(r))) : Nat}}
      %Equal.sym(Bool, Pl.is_melt(Some{{Pl.kind(y)}}), False{{}}, ny) : {{Nat.add(M.ones(_), Ca.melts(Pl.kinds_of(r))) == Ca.melts(Pl.kinds_of(r)) : Nat}}
      {{==}}
    case Con{{+a, +r}} 1n+j:
      Equal.cong(Nat, Nat, z => Nat.add(M.ones(Pl.is_melt(Some{{Pl.kind(a)}})), z), Ca.melts(Pl.kinds_of({SET("r","j","y")})), Ca.melts(Pl.kinds_of(r)), melts_set(r, j, x, y, nx, ny, e))

def two_on(+a: Nat, +v: Nat, +u: Nat, +s: Nat, +s2: Nat, +h: T.Le(Nat.add(a, v), s2), +e: {{Nat.add(s2, u) == Nat.add(s, 0n) : Nat}}) -> T.Le(Nat.add(a, Nat.add(v, u)), s):
  T.lin(T.Claim{{T.Plus{{T.V{{0n}}, T.Plus{{T.V{{1n}}, T.V{{2n}}}}}}, T.V{{3n}}}}, [T.Claim{{T.Plus{{T.V{{0n}}, T.V{{1n}}}}, T.V{{4n}}}}, T.Claim{{T.Plus{{T.V{{4n}}, T.V{{2n}}}}, T.Plus{{T.V{{3n}}, T.K{{0n}}}}}}], [a, v, u, s, s2], (h, (A.le_of_eq(Nat.add(s2, u), Nat.add(s, 0n), e), Unit{{}})), {{==}})

def full_two(+zs: +List<Sp.Spot>, +i: Nat, +j: Nat, +item: M.Item, +m: Nat, +x: Sp.Spot, +y: Sp.Spot, +nx: M.No(Pl.is_melt(Some{{Pl.kind(x)}})), +ny: M.No(Pl.is_melt(Some{{Pl.kind(y)}})), +vx: {{Ta.val(Ta.Yet{{}}, x) == 0n : Nat}}, +vy: {{Ta.val(Ta.Yet{{}}, y) == 0n : Nat}}, +ne: M.No(Nat.is_eq(j, i)),
  +gx: {GET("zs","i","x")}, +gy: {GET("zs","j","y")}, +h: Fl.Full(zs, item)) -> Ca.Fills(m, item, zs, Nat.add(Ta.val(Ta.InLine{{item, m}}, x), Ta.val(Ta.InLine{{item, m}}, y))):
  +o = {{Sp.Idle{{False{{}}}} : Sp.Spot}}
  +ys = {{{SET("zs","j","o")} : +List<Sp.Spot>}}
  +a = {{Ca.full_one(ys, i, item, m, x, nx, vx, Ho.far_gone(zs, j, i, o, x, ne, gx), full_set(zs, j, item, o, Unit{{}}, h)) : Ca.Fills(m, item, ys, Ta.val(Ta.InLine{{item, m}}, x))}}
  two_on(Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), Ca.melts(Pl.kinds_of(zs))), Ta.sum(zs, Ta.Yet{{}}))), Ta.val(Ta.InLine{{item, m}}, x), Ta.val(Ta.InLine{{item, m}}, y), Ta.sum(zs, Ta.InLine{{item, m}}), Ta.sum(ys, Ta.InLine{{item, m}}),
    (%melts_set(zs, j, y, o, ny, {{==}}, gy) : T.Le(Nat.add(Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), _), Ta.sum(zs, Ta.Yet{{}}))), Ta.val(Ta.InLine{{item, m}}, x)), Ta.sum(ys, Ta.InLine{{item, m}}))
      %Ta.sum_same(zs, j, Ta.Yet{{}}, y, o, gy, vy) : T.Le(Nat.add(Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), Ca.melts(Pl.kinds_of(ys))), _)), Ta.val(Ta.InLine{{item, m}}, x)), Ta.sum(ys, Ta.InLine{{item, m}}))
      a), Ta.sum_set(zs, j, Ta.InLine{{item, m}}, y, o, gy))
'''
o=o.replace("# The spot","").replace("def full_spot(",'''def full_melt(+k: Nat, +cells: +List<B.Cell>, +item: M.Item, +coal: Nat, +sand: Nat, +made: Nat, +p: U32, +turn: Nat, +parts: +List<B.Part>, +get: {List.get(&2, B.Cell, cells, k) == Some{B.Smelt{coal, sand, made, p, turn}} : Maybe<&2, B.Cell>}, r: Op.Shuts(Pl.Into{k, item}, parts, cells)) -> T.Le(10n, La.amount(item, coal, sand)):
  (+d, r1) = r
  (re, r2) = r1
  (pa, no) = r2
  full_into(d, k, cells, item, coal, sand, made, p, turn, get, pa, no)

def full_spot(''',1).replace("def full_melt(",'''def full_into(d: Mo.Door, +k: Nat, +cells: +List<B.Cell>, +item: M.Item, +coal: Nat, +sand: Nat, +made: Nat, +p: U32, +turn: Nat, +get: {List.get(&2, B.Cell, cells, k) == Some{B.Smelt{coal, sand, made, p, turn}} : Maybe<&2, B.Cell>}, +pa: M.Yes(Pl.passes(Pl.Into{k, item}, d)), +no: M.No(Mo.takes(cells, item, d))) -> T.Le(10n, La.amount(item, coal, sand)):
  match d:
    case Mo.Door{+to, +dir, +f, +part}:
      Fl.full_door(Mo.Door{to, dir, f, part}, k, cells, item, coal, sand, made, p, turn, get, pa, no)

def full_melt(''',1)
if __name__=="__main__" or True: open(f,'w').write(o)
