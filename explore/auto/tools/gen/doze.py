p='/home/user/mindustry-wiki/model/AutoDoze.bend'
s=open(p).read()
i=s.find("\n# ---- From the game's update ----")
if i>0: s=s[:i]+"\n"
kinds={
 "head":("Sp.Head{True{}, item, quick, Dr.D0{}, g}","Sp.Head{False{}, item, quick, Dr.D0{}, g}","+item: M.Item, +quick: Bool, +g: Nat, ","item, quick, g, ","De.track_plain(quick, p, De.part_is(S.h_r(e), item, quick, p, c, Dr.D0{}, Bo.head_runs(S.h_r(e), p, c, c0, True{}, item, quick, Dr.D0{}, g, fit)))","empty_head(S.h_r(e), item, quick, g, p, c, c0, M.Empty{}, M.one(), nap, {==}, Unit{}, fit)"),
 "drain":("Sp.Drain{True{}, quick, side, Dr.D0{}, s}","Sp.Drain{False{}, quick, side, Dr.D0{}, s}","+quick: Bool, +side: Bool, +s: Nat, ","quick, side, s, ","De.track_plain(quick, p, De.part_is(S.h_r(e), M.Silicon{}, quick, p, c, Dr.D0{}, De.drain_runs(S.h_r(e), p, c, c0, True{}, quick, side, Dr.D0{}, s, fit)))","empty_drain(S.h_r(e), quick, side, s, p, c, c0, M.Empty{}, M.one(), nap, {==}, Unit{}, fit)"),
 "idle":("Sp.Idle{True{}}","Sp.Idle{False{}}","","","idle_plain(S.h_r(e), p, c, c0, fit)","empty_idle(S.h_r(e), p, c, c0, nap, fit)"),
}
parts={"Oven":4,"Hub":1,"Cross":1,"Gate":3,"Span":5,"Lifter":3,"Stack":3,"Sink":0,"Fixed":0}
s=s.rstrip()+"\n\n# ---- From the game's update ----\n\ndef track_goes(p: B.Part, +h: M.Yes(Sp.is_track(p))) -> M.Yes(Mo.plain(Some{p})):\n  match p:\n    case B.Track{speed, armored, rot, front, aligned}:\n      {==}\n"
for c,n in parts.items():
    a=", ".join("+y%d"%k for k in range(n))
    s+=f"    case B.{c}{{{a}}}:\n      Empty.absurd(M.Yes(Mo.plain(Some{{B.{c}{{{a.replace('+','')}}}}})), M.clash(h))\n"
s+='''
def idle_plain(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, h: Sp.Fit(r, p, Sp.Idle{True{}}, c, c0)) -> M.Yes(Mo.plain(Some{p})):
  (nm, h1) = h
  (tr, e) = h1
  track_goes(p, tr)
'''
for k,(x,y,ps,as_,pl,fit) in kinds.items():
    s+=f'''
def {k}_dozes_go(+e: S.Hall, +i: Nat, {ps}+xs: +List<Sp.Spot>, +w: B.Work, +n: Nat, +top: Nat, +nap: Nat, +get: {{List.get(&2, Sp.Spot, xs, i) == Some{{{x}}} : Maybe<&2, Sp.Spot>}}, +st: Pu.Stand(e, Some{{i}}, xs, w), +fu: Pu.Fuel(n, top, w),
  fo: Sp.Found(S.h_r(e), Pu.before(Some{{i}}, Se.todo_of(w)), Se.done_of(w), i, i, {x}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Dozed(e, i, {y}, xs, n, top, Sl.sold_of(w), B.settle(i, B.Moved{{B.Belt{{M.Empty{{}}, M.one(), nap}}, w}})):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (+fit, q) = r4
  doze_end(e, i, xs, w, n, top, p, c, c0, {x}, {y}, B.Belt{{M.Empty{{}}, M.one(), nap}}, get, g1, g2, g3, {pl}, {{==}}, {{==}}, {{==}}, {{==}}, {{==}}, {fit}, q, st, fu)

# nap: how long it dozed before.
def {k}_dozes(+e: S.Hall, +t: B.Tick, +i: Nat, +speed: U32, +lim: U32, +ln: B.Lane, {ps}+xs: +List<Sp.Spot>, +w: B.Work, +n: Nat, +top: Nat, +nap: Nat, +get: {{List.get(&2, Sp.Spot, xs, i) == Some{{{x}}} : Maybe<&2, Sp.Spot>}}, +st: Pu.Stand(e, Some{{i}}, xs, w), +fu: Pu.Fuel(n, top, w)) ->
    Dozed(e, i, {y}, xs, n, top, Sl.sold_of(w), B.settle(i, B.roll(M.Empty{{}}, nap, speed, lim, S.h_parts(e), t, ln, w))):
  {k}_dozes_go(e, i, {as_}xs, w, n, top, M.doze(Nat.is_lt(nap, 60n), nap), get, st, fu, Fi.found(e, Some{{i}}, xs, w, i, {x}, get, st))
'''
open(p,'w').write(s)
