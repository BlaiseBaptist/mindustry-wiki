p='/home/user/mindustry-wiki/model/AutoSell.bend'
s=open(p).read()
i=s.find("\n# ---- An item that"); 
if i>0: s=s[:i]
parts={"Track":5,"Oven":4,"Hub":1,"Cross":1,"Gate":3,"Span":5,"Lifter":3,"Stack":3,"Fixed":0}
def cases(goal):
    r=f"    case None{{}}:\n      Empty.absurd({goal('None{}')}, M.clash(h))\n"
    for c,n in parts.items():
        a=", ".join("y%d"%k for k in range(n)); pa=", ".join("+y%d"%k for k in range(n))
        r+=f"    case Some{{B.{c}{{{pa}}}}}:\n      Empty.absurd({goal('Some{B.%s{%s}}'%(c,a))}, M.clash(h))\n"
    return r
s+='''
# ---- An item that leaves ----

def into_sink(part: Maybe<&2, B.Part>, +h: M.Yes(Pl.is_sink(part))) -> {part == Some{B.Sink{}} : Maybe<&2, B.Part>}:
  match part:
    case Some{B.Sink{}}:
      {==}
'''+cases(lambda x:"{%s == Some{B.Sink{}} : Maybe<&2, B.Part>}"%x)+'''
def sink_land(d: Mo.Door, +t: B.Tick, +w: B.Work, +h: M.Yes(Pl.passes(Pl.Sells{}, d))) -> {Mo.land(d, M.Silicon{}, t, w) == B.ship(M.Silicon{}, w) : B.Work}:
  match d:
    case Mo.Door{+to, +dir, +f, +part}:
      %Equal.sym(Maybe<&2, B.Part>, part, Some{B.Sink{}}, into_sink(part, h)) : {Mo.land(Mo.Door{to, dir, f, _}, M.Silicon{}, t, w) == B.ship(M.Silicon{}, w) : B.Work}
      {==}

def sink_takes(d: Mo.Door, +cells: +List<B.Cell>, +h: M.Yes(Pl.passes(Pl.Sells{}, d))) -> M.Yes(Mo.takes(cells, M.Silicon{}, d)):
  match d:
    case Mo.Door{+to, +dir, +f, +part}:
      %Equal.sym(Maybe<&2, B.Part>, part, Some{B.Sink{}}, into_sink(part, h)) : M.Yes(Mo.taker(_, B.cell_at(cells, to), dir, f, M.Silicon{}))
      {==}

# An outlet is never stuck.
def never_stuck(es: +List<Mo.Door>, +cells: +List<B.Cell>, +some: M.Yes(Pl.is_con(es)), +h: M.Yes(Pl.every(Pl.Sells{}, es)), +no: {Mo.any(es, cells, M.Silicon{}) == False{} : Bool}) -> Empty:
  match es:
    case Nil{}:
      M.clash(some)
    case Con{+d, +r}:
      A.true_false((%no : {True{} == _ : Bool}
        %Equal.sym(Bool, Mo.takes(cells, M.Silicon{}, d), True{}, sink_takes(d, cells, M.left(Pl.passes(Pl.Sells{}, d), Pl.every(Pl.Sells{}, r), h))) : {True{} == (_ || Mo.any(r, cells, M.Silicon{})) : Bool}
        {==}))

def every_door(+q: Pl.Test, es: +List<Mo.Door>, +d: Mo.Door, +h: M.Yes(Pl.every(q, es)), i: Mo.In(d, es)) -> M.Yes(Pl.passes(q, d)):
  Pl.every_in(q, es, d, h, i)

def sold_same(w: B.Work, +ds: +List<B.Cell>) -> {sold_of(Mo.recell(w, ds)) == sold_of(w) : Nat}:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def selling_on(+e: S.Hall, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +xs: +List<Sp.Spot>, +n: Nat, +top: Nat, +had: Nat, +k: Nat, +w: B.Work, +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door,
  +ev: M.Yes(Pl.every(Pl.Sells{}, Dr.doors(Dr.Site{S.h_parts(e), t, i, front, rot, M.Silicon{}}))), +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w), +s: {Nat.add(sold_of(w), 1n+k) == had : Nat},
  +fl: Mo.Flipped(S.h_parts(e), B.cells_of(w), ds), +pa: M.Yes(Pl.passes(Pl.Sells{}, d)), +eq: {v == Mo.land(d, M.Silicon{}, t, Mo.recell(w, ds)) : B.Work}) -> Selling(Shop{e, t, i, front, rot, xs, n, top, had}, k, v):
  (ev, (%Equal.sym(B.Work, v, B.ship(M.Silicon{}, Mo.recell(w, ds)), Equal.trans(B.Work, v, Mo.land(d, M.Silicon{}, t, Mo.recell(w, ds)), B.ship(M.Silicon{}, Mo.recell(w, ds)), eq, sink_land(d, t, Mo.recell(w, ds), pa))) :
      M.Both(Pu.Stand(e, Some{i}, xs, _), M.Both(Pu.Fuel(n, top, _), {Nat.add(sold_of(_), k) == had : Nat}))
    shipped(e, i, xs, n, top, had, k, Mo.recell(w, ds), Fu.stand_flip(e, Some{i}, xs, w, ds, fl, st), Fu.fuel_flip(n, top, S.h_parts(e), w, ds, fl, fu),
      (%Equal.sym(Nat, sold_of(Mo.recell(w, ds)), sold_of(w), sold_same(w, ds)) : {Nat.add(_, 1n+k) == had : Nat}
        s))))

def selling_pass(+u: Shop, +k: Nat, +w: B.Work, +v: B.Work, +h: Selling(u, 1n+k, w), l: Dr.Passes(site(u), w, v)) -> Selling(u, k, v):
  match u:
    case Shop{+e, +t, +i, +front, +rot, +xs, +n, +top, +had}:
      (+ev, r) = h
      (st, r1) = r
      (fu, s) = r1
      (+ds, l1) = l
      (+d, l2) = l1
      (fl, l3) = l2
      (in, l4) = l3
      (tk, eq) = l4
      selling_on(e, t, i, front, rot, xs, n, top, had, k, w, v, ds, d, ev, st, fu, s, fl,
        Pl.every_in(Pl.Sells{}, Dr.doors(Dr.Site{S.h_parts(e), t, i, front, rot, M.Silicon{}}), d, ev, in), eq)

# ---- The update ends ----

# d: what is on the belt after it.
def Sold(+e: S.Hall, +i: Nat, +quick: Bool, +side: Bool, +s: Nat, +xs: +List<Sp.Spot>, +n: Nat, +top: Nat, +had: Nat, +out: B.Work) -> Data:
  Sigma<&2, &2, Dr.Due, +d => M.Both(Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, i, Sp.Drain{False{}, quick, side, d, s}), out), M.Both(Pu.Fuel(n, 1n+top, out), {Nat.add(sold_of(out), Dr.many(d)) == had : Nat}))>

def sold_settle(b: Bool, +d: B.Cell, +i: Nat, w: B.Work) -> {sold_of(B.requeue(b, d, i, w)) == sold_of(w) : Nat}:
  match b w:
    case True{} B.Work{cells, done, todo, sold, wrong, lost}:
      {==}
    case False{} B.Work{cells, done, todo, sold, wrong, lost}:
      {==}

# r: how far its last item had to go.
def sooner(+rear: Nat, +now: Nat, +r: Nat, +s: Nat, +some: T.Le(1n, Nat.add(r, s)), +h: T.Le(1n+rear, Nat.add(Nat.add(r, s), 1n)), +le: T.Le(now, A.pred(rear))) -> T.Le(1n+now, Nat.add(Nat.add(r, s), 0n)):
  sooner_go(rear, now, r, s, some, h, le)

def sell_fit(+r: Sp.Rule, +quick: Bool, +side: Bool, +due: Dr.Due, +d: Dr.Due, +s: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +load: M.Load, +row: Dr.Row(Sp.r_o(r), Sp.r_v(r, quick), Sp.apart(quick), M.Silicon{}, d, load), +tall: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), Sp.whole(quick), Sp.apart(quick))),
  +le: T.Le(Dr.rear(d), A.pred(Dr.rear(due))), +rp: T.Le(1n, Nat.add(Sp.room(quick, side), s)), h: Sp.Fit(r, p, Sp.Drain{True{}, quick, side, due, s}, c, c0)) -> Sp.Fit(r, p, Sp.Drain{False{}, quick, side, d, s}, B.Belt{load, Dr.lowest(load), 0n}, c0):
  (nm, h1) = h
  (ru, h2) = h1
  (ti, re) = h2
  +rf = {Dr.roof(Dr.many(d), Sp.whole(quick), Sp.apart(quick)) : Nat}
  (nm, ((De.part_is(r, M.Silicon{}, quick, p, c, due, ru), ({==}, (row, (A.le_trans(Dr.rear(d), rf, 1n+rf, tall, A.le_succ(rf)), (A.le_refl(T.val(Dr.lowest(load))), Inl{{==}}))))),
    (sooner(Dr.rear(due), Dr.rear(d), Sp.room(quick, side), s, rp, ti, le), re)))
'''
s=s.replace("def sooner(",'''def sooner_go(rear: Nat, +now: Nat, +r: Nat, +s: Nat, +some: T.Le(1n, Nat.add(r, s)), +h: T.Le(1n+rear, Nat.add(Nat.add(r, s), 1n)), +le: T.Le(now, A.pred(rear))) -> T.Le(1n+now, Nat.add(Nat.add(r, s), 0n)):
  match rear:
    case 0n:
      T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{0n}}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.K{1n}, T.Plus{T.V{1n}, T.V{2n}}}], [now, r, s], (le, (some, Unit{})), {==})
    case 1n++k:
      T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{0n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.Plus{T.K{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{1n}}}], [now, r, s, k], (le, (h, Unit{})), {==})

# r: how far its last item had to go.
def sooner(''',1).replace("# r: how far its last item had to go.\n","# rear: how far its last item had to go, now: after the update.\n",1)
s=s.replace("# r: how far its last item had to go.\ndef sooner(","def sooner(")
open(p,'w').write(s)
