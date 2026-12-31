p='/home/user/mindustry-wiki/model/AutoSell.bend'
s=open(p).read()
i=s.find("\n# ---- The whole update ----")
if i>0: s=s[:i]+"\n"
SITE="Dr.Site{S.h_parts(e), t, i, front, rot, M.Silicon{}}"
cells={"Smelt":5,"Held":7,"Lanes":5,"Stock":8,"Flips":4,"Lift":3,"Tray":6,"Still":0}
r=""
for c,n in cells.items():
    a=f"B.{c}{{{', '.join('+y%d'%k for k in range(n))}}}"; b=a.replace("+","")
    r+=f"    case B.Moved{{{a}, +w}}:\n      Empty.absurd(Sold(e, i, quick, side, s, xs, n, top, had, B.settle(i, B.Moved{{{b}, w}})), l)\n"
s=s.rstrip()+f'''

# ---- The whole update ----

def room_some(quick: Bool, side: Bool, +s: Nat) -> T.Le(1n, Nat.add(Sp.room(quick, side), s)):
  match quick side:
    case True{{}} True{{}}:
      A.le_add_r(1n, 2n+s)
    case True{{}} False{{}}:
      A.le_add_r(1n, 6n+s)
    case False{{}} True{{}}:
      A.le_add_r(1n, 7n+s)
    case False{{}} False{{}}:
      A.le_add_r(1n, 16n+s)

def sell_found(+e: S.Hall, +i: Nat, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +xs: +List<Sp.Spot>, +n: Nat, +top: Nat, +had: Nat, +w: B.Work, +load: M.Load, +d: Dr.Due, +some: T.Le(1n, Dr.many(due)), +st: Pu.Stand(e, Some{{i}}, xs, w), +fu: Pu.Fuel(n, top, w), +so: {{Nat.add(sold_of(w), Dr.many(d)) == had : Nat}},
  +get: {{List.get(&2, Sp.Spot, xs, i) == Some{{Sp.Drain{{True{{}}, quick, side, due, s}}}} : Maybe<&2, Sp.Spot>}}, +row: Dr.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), M.Silicon{{}}, d, load), +tall: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), Sp.whole(quick), Sp.apart(quick))), +le: T.Le(Dr.rear(d), A.pred(Dr.rear(due))),
  fo: Sp.Found(S.h_r(e), Pu.before(Some{{i}}, Se.todo_of(w)), Se.done_of(w), i, i, Sp.Drain{{True{{}}, quick, side, due, s}}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Sold(e, i, quick, side, s, xs, n, top, had, B.settle(i, B.Moved{{B.Belt{{load, Dr.lowest(load), 0n}}, w}})):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (+fit, q) = r4
  +ru = {{De.drain_runs(S.h_r(e), p, c, c0, True{{}}, quick, side, due, s, fit) : Sp.Runs(S.h_r(e), M.Silicon{{}}, quick, p, c, due)}}
  +dd = {{B.Belt{{load, Dr.lowest(load), 0n}} : B.Cell}}
  (d, (Ed.stand_end(e, xs, w, i, p, c, c0, Sp.Drain{{True{{}}, quick, side, due, s}}, Sp.Drain{{False{{}}, quick, side, d, s}}, dd, get, g1, g3, De.track_plain(quick, p, De.part_is(S.h_r(e), M.Silicon{{}}, quick, p, c, due, ru)), {{==}}, {{==}}, {{==}}, {{==}},
      sell_fit(S.h_r(e), quick, side, due, d, s, p, c, c0, load, row, tall, le, room_some(quick, side, s), fit), q, st),
    (Ed.fuel_end(n, top, w, i, c, dd, g2, Rl.awake_belt(S.h_r(e), M.Silicon{{}}, quick, p, c, due, some, ru), fu),
      (%Equal.sym(Nat, sold_of(B.requeue(False{{}}, dd, i, w)), sold_of(w), sold_settle(False{{}}, dd, i, w)) : {{Nat.add(_, Dr.many(d)) == had : Nat}}
        so))))

def not_held(+es: +List<Mo.Door>, +w: B.Work, +d: Dr.Due, +c: Nat, +j: Nat, +last: Nat, +x: Dr.Site, +con: M.Yes(Pl.is_con(Dr.doors(x))), +ev: M.Yes(Pl.every(Pl.Sells{{}}, Dr.doors(x))), +it: {{Dr.item_of(x) == M.Silicon{{}} : M.Item}}, k: M.Both(T.Le(Dr.rear(d), last), Dr.Alive(d)) | Dr.Held(x, c, j, d, w)) -> T.Le(Dr.rear(d), last):
  match k:
    case Inl{{a}}:
      (b, c2) = a
      b
    case Inr{{a}}:
      (ja, a1) = a
      (so, no) = a1
      Empty.absurd(T.Le(Dr.rear(d), last), never_stuck(Dr.doors(x), B.cells_of(w), con, ev, (%it : {{Mo.any(Dr.doors(x), B.cells_of(w), _) == False{{}} : Bool}}
        no)))

def sell_left(+e: S.Hall, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +xs: +List<Sp.Spot>, +n: Nat, +top: Nat, +had: Nat, +some: T.Le(1n, Dr.many(due)), +con: M.Yes(Pl.is_con(Dr.doors({SITE}))),
  +get: {{List.get(&2, Sp.Spot, xs, i) == Some{{Sp.Drain{{True{{}}, quick, side, due, s}}}} : Maybe<&2, Sp.Spot>}}, +w: B.Work, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +row: Dr.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), M.Silicon{{}}, d, load), +el: {{low == Dr.lowest(load) : U32}}, +ez: {{nap == 0n : Nat}},
  h: Selling(Shop{{e, t, i, front, rot, xs, n, top, had}}, Dr.many(d), w), +tall: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), Sp.whole(quick), Sp.apart(quick))), k: M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(due))), Dr.Alive(d)) | Dr.Held({SITE}, Sp.apart(quick), Sp.whole(quick), d, w)) ->
    Sold(e, i, quick, side, s, xs, n, top, had, B.settle(i, B.Moved{{B.Belt{{load, low, nap}}, w}})):
  (+ev, r) = h
  (+st, r1) = r
  (fu, so) = r1
  %Equal.sym(U32, low, Dr.lowest(load), el) : Sold(e, i, quick, side, s, xs, n, top, had, B.settle(i, B.Moved{{B.Belt{{load, _, nap}}, w}}))
  %Equal.sym(Nat, nap, 0n, ez) : Sold(e, i, quick, side, s, xs, n, top, had, B.settle(i, B.Moved{{B.Belt{{load, Dr.lowest(load), _}}, w}}))
  sell_found(e, i, quick, side, due, s, xs, n, top, had, w, load, d, some, st, fu, so, get, row, tall, not_held(Dr.doors({SITE}), w, d, Sp.apart(quick), Sp.whole(quick), A.pred(Dr.rear(due)), {SITE}, con, ev, {{==}}, k),
    Fi.found(e, Some{{i}}, xs, w, i, Sp.Drain{{True{{}}, quick, side, due, s}}, get, st))

def sell_after(r: B.Moved, +e: S.Hall, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +xs: +List<Sp.Spot>, +n: Nat, +top: Nat, +had: Nat, +some: T.Le(1n, Dr.many(due)), +con: M.Yes(Pl.is_con(Dr.doors({SITE}))),
  +get: {{List.get(&2, Sp.Spot, xs, i) == Some{{Sp.Drain{{True{{}}, quick, side, due, s}}}} : Maybe<&2, Sp.Spot>}},
  l: Dr.Left(~Shop, ~u => k => w => Selling(u, k, w), ~site, Shop{{e, t, i, front, rot, xs, n, top, had}}, Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), Sp.whole(quick), A.pred(Dr.rear(due)), r)) -> Sold(e, i, quick, side, s, xs, n, top, had, B.settle(i, r)):
  match r:
    case B.Moved{{B.Belt{{+load, +low, +nap}}, +w}}:
      (+d, l1) = l
      (+row, l2) = l1
      (el, l3) = l2
      (ez, l4) = l3
      (go, l5) = l4
      (tall, k) = l5
      sell_left(e, t, i, front, rot, quick, side, due, s, xs, n, top, had, some, con, get, w, load, low, nap, d, row, el, ez, go, tall, k)
{r}
law sell_rolls:
  for +e: S.Hall
  for +t: B.Tick
  for +i: Nat
  for +front: Maybe<&2, Nat>
  for +rot: Game.Rot
  for +quick: Bool
  for +side: Bool
  for +due: Dr.Due
  for +s: Nat
  for +xs: +List<Sp.Spot>
  for +n: Nat
  for +top: Nat
  for +w: B.Work
  for +load: M.Load
  for +nap: Nat
  for +z: Pu.Sizes
  for +gears: Pu.Gears(S.h_r(e), z)
  for +some: T.Le(1n, Dr.many(due))
  for +con: M.Yes(Pl.is_con(Dr.doors({SITE})))
  for +ev: M.Yes(Pl.every(Pl.Sells{{}}, Dr.doors({SITE})))
  for +row: Dr.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), M.Silicon{{}}, due, load)
  for +tall: T.Le(Dr.rear(due), 1n+Dr.roof(Dr.many(due), Sp.whole(quick), Sp.apart(quick)))
  for +get: {{List.get(&2, Sp.Spot, xs, i) == Some{{Sp.Drain{{True{{}}, quick, side, due, s}}}} : Maybe<&2, Sp.Spot>}}
  for +st: Pu.Stand(e, Some{{i}}, xs, w)
  for +fu: Pu.Fuel(n, top, w)
  Sold(e, i, quick, side, s, xs, n, top, Nat.add(sold_of(w), Dr.many(due)), B.settle(i, B.roll(load, nap, Sp.speed(quick), M.one(), S.h_parts(e), t, B.Lane{{i, front, rot}}, w)))

def sell_rolls(e, t, i, front, rot, quick, side, due, s, xs, n, top, w, load, nap, z, gears, some, con, ev, row, tall, get, st, fu):
  +had = {{Nat.add(sold_of(w), Dr.many(due)) : Nat}}
  +be = {{Pu.belt_at(quick, S.h_r(e), z, Pu.gear_at(quick, S.h_r(e), z, gears)) : Fe.Belt(Sp.r_o(S.h_r(e)), Sp.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), Sp.whole(quick))}}
  %Equal.sym(U32, Sp.speed(quick), Pu.z_speed(z, quick), Pu.speed_at(quick, S.h_r(e), z, gears)) : Sold(e, i, quick, side, s, xs, n, top, had, B.settle(i, B.roll(load, nap, _, M.one(), S.h_parts(e), t, B.Lane{{i, front, rot}}, w)))
  sell_after(B.roll(load, nap, Pu.z_speed(z, quick), M.one(), S.h_parts(e), t, B.Lane{{i, front, rot}}, w), e, t, i, front, rot, quick, side, due, s, xs, n, top, had, some, con, get,
    Dr.roll_is(~Shop, ~u => k => w => Selling(u, k, w), ~site, ~+u => +k => +w => +h => selling_valves(u, k, w, h), ~+u => +k => +w => +v => +h => l => selling_pass(u, k, w, v, h, l),
      load, due, Sp.r_o(S.h_r(e)), Sp.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), Sp.whole(quick), M.fst(SPEED, WIDE, be), M.snd(SPEED, WIDE, be), Shop{{e, t, i, front, rot, xs, n, top, had}}, nap, w, some, row, tall,
      (ev, (st, (fu, {{==}})))))
'''.replace("SPEED","Dr.Speed(Sp.r_o(S.h_r(e)), Sp.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), Sp.apart(quick))").replace("WIDE","Dr.Wide(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), Sp.whole(quick))")
open(p,'w').write(s)
