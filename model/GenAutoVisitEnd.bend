import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenAutoCert.bend as C
import ./GenAutoExit.bend as Ex
import ./GenAutoFirm.bend as Fm
import ./GenAutoGoes.bend as Go
import ./GenAutoHop.bend as Ho
import ./GenAutoPut.bend as Pu
import ./GenAutoScene.bend as Sc
import ./GenAutoSpot.bend as Sp
import ./GenAutoState.bend as S
import ./GenAutoStep.bend as Se
import ./GenAutoTally.bend as Ta
import ./GenAutoVisit.bend as Vi
import ./GenBlocks.bend as G

# An end of a phase conveyor is updated: the print stands as before.

def visit_link(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +item: Nat, +k: Nat, +odd: Bool, +had: Bool, +far: Nat, +fi: Fm.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +get: {List.get(&2, C.Spot, xs, i) == Some{C.Link{True{}, item, k, odd, had, far}} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}, +gc: {List.get(&2, G.Cell, G.cells_of(w), i) == Some{c} : Maybe<&2, G.Cell>}, +go: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, C.Link{True{}, item, k, odd, had, far}, c, c0),
  +q: Sp.Queue(i, C.Link{True{}, item, k, odd, had, far}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w))) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{p}, c, S.h_parts(e), t, i, w))):
  Vi.after_more(e, B.warm_of(t), v, top, n, G.settle(i, G.update(Some{p}, c, S.h_parts(e), t, i, w)),
    Ho.hop_is(e, t, v, top, n, xs, w, i, p, c, c0, item, odd, had, far, k, get, gp, gc, go, fit, q, st, ou, fu, le, Fm.firm_lit(e, t, z, fi)))

def visit_tail(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n: Nat, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +item: Nat, +k: Nat, +r: Nat, +h: Nat, +from: Nat, +side: Game.Rot, +fi: Fm.Firm(e, t, z), +st: Pu.Stand(e, Some{i}, xs, w), +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n, top, w), +le: Sc.Level(e, B.warm_of(t), v, xs, w),
  +get: {List.get(&2, C.Spot, xs, i) == Some{C.Tail{True{}, item, k, r, h, from, side}} : Maybe<&2, C.Spot>}, +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}, +gc: {List.get(&2, G.Cell, G.cells_of(w), i) == Some{c} : Maybe<&2, G.Cell>}, +go: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>},
  +fit: Sp.Fit(S.h_r(e), p, C.Tail{True{}, item, k, r, h, from, side}, c, c0),
  +free: Go.Free(Sp.r_mk(S.h_r(e))), +si: Fm.SiteTail(e, i, Sp.near_of(p), item, side)) -> Sc.After(e, B.warm_of(t), v, 2n+n, top, G.settle(i, G.update(Some{p}, c, S.h_parts(e), t, i, w))):
  Vi.after_more(e, B.warm_of(t), v, top, n, G.settle(i, G.update(Some{p}, c, S.h_parts(e), t, i, w)),
    Ex.exit_is(e, t, z, v, top, n, xs, w, i, p, c, c0, item, k, r, h, from, side, fi, get, free, si, fit, st, ou, fu, le))
