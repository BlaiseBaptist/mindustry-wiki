import Base
import ./Arith.bend as A
import ./AutoBoard.bend as Bo
import ./AutoCount.bend as Co
import ./AutoDrop.bend as De
import ./AutoEnd.bend as Ed
import ./AutoFire.bend as Fi
import ./AutoFlow.bend as Fw
import ./AutoFull.bend as Fl
import ./AutoHead.bend as He
import ./AutoLine.bend as Li
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Stock.bend as St
import ./ThreeFeed.bend as Fe
import ./Timing.bend as T

# The head of a line has items and is updated.

def full_set(xs: +List<Sp.Spot>, i: Nat, +y: Sp.Spot, +item: M.Item, +h: Fl.Full(xs, item), +a: Fl.full_at(y, item)) -> Fl.Full(List.set(&2, Sp.Spot, xs, i, y), item):
  match xs i:
    case Nil{} +i:
      Unit{}
    case Con{+x, +r} 0n:
      (b, c) = h
      (a, c)
    case Con{+x, +r} 1n++j:
      (b, c) = h
      (b, full_set(r, j, y, item, c, a))

# The credit stays, or the line is stuck and it is cut to what the line can take:
# then every smelter is full.
def Credit(+r: Sp.Rule, +item: M.Item, +quick: Bool, +g: Nat, +g2: Nat, +d: Dr.Due, +zs: +List<Sp.Spot>) -> Data:
  St.OneOf({g2 == g : Nat}, M.Both(T.Le(g2, g), M.Both(T.Le(Nat.mul(5n, Nat.mul(Sp.r_m(r), Sp.worth(item))), Nat.add(g2, Nat.mul(Li.wait(Dr.rear(d), Sp.room(quick, False{})), Sp.r_owed(r)))),
    M.Both(T.Le(1n, Dr.many(d)), M.Both({d == Dr.jam(d, Sp.apart(quick), Sp.whole(quick)) : Dr.Due}, Fl.Full(zs, item))))))

# What the update leaves. zs: the spots after it.
def Headed(+e: S.Hall, +i: Nat, +item: M.Item, +quick: Bool, +g: Nat, +xs: +List<Sp.Spot>, +n: Nat, +top: Nat, +out: B.Work) -> Data:
  Sigma<&2, &2, +List<Sp.Spot>, +zs => Sigma<&2, &2, Dr.Due, +d => Sigma<&2, &2, Nat, +g2 =>
    M.Both(Pu.Stand(e, None{}, zs, out), M.Both({Co.more_here(g, Co.five(zs, item, Sp.r_m(S.h_r(e)))) == Co.more_here(g2, Co.five(xs, item, Sp.r_m(S.h_r(e)))) : Co.Five},
      M.Both({List.get(&2, Sp.Spot, zs, i) == Some{Sp.Head{False{}, item, quick, d, g2}} : Maybe<&2, Sp.Spot>}, M.Both(Ta.Outlets(Pl.p_outs(S.h_p(e)), zs, 0n, 0n),
        M.Both(Pu.Fuel(n, 1n+top, out), Credit(S.h_r(e), item, quick, g, g2, d, zs))))))>>>

def Cutting(+r: Sp.Rule, +item: M.Item, +quick: Bool, +g: Nat, +d: Dr.Due, +ys: +List<Sp.Spot>) -> Data:
  Sigma<&2, &2, Nat, +g2 => M.Both(Li.Calm(g2, Sp.r_owed(r), Nat.mul(Sp.r_m(r), Sp.worth(item)), Sp.room(quick, False{}), 0n, Dr.rear(d)), Credit(r, item, quick, g, g2, d, ys))>

def cut_credit(+r: Sp.Rule, +item: M.Item, +quick: Bool, +g: Nat, +d: Dr.Due, +ys: +List<Sp.Spot>, +so: T.Le(1n, Dr.many(d)), +ja: {d == Dr.jam(d, Sp.apart(quick), Sp.whole(quick)) : Dr.Due}, +fu: Fl.Full(ys, item),
  c: Sigma<&2, &2, Nat, +n => Li.Cut(g, Sp.r_owed(r), Nat.mul(Sp.r_m(r), Sp.worth(item)), Sp.room(quick, False{}), Dr.rear(d), n)>) -> Cutting(r, item, quick, g, d, ys):
  (+g2, c1) = c
  (le, c2) = c1
  (calm, ei) = c2
  match ei:
    case Inl{e}:
      (g2, (calm, Inl{e}))
    case Inr{h}:
      (g2, (calm, Inr{(le, (h, (so, (ja, fu))))}))

def rear_top(+quick: Bool, +d: Dr.Due, +h: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), Sp.whole(quick), Sp.apart(quick)))) -> T.Le(Dr.rear(d), Bo.top(quick)):
  A.le_trans(Dr.rear(d), Dr.roof(Dr.many(d), Sp.whole(quick), Sp.apart(quick)), Bo.top(quick), h,
    A.le_trans(Dr.roof(Dr.many(d), Sp.whole(quick), Sp.apart(quick)), Dr.roof(3n, Sp.whole(quick), Sp.apart(quick)), Bo.top(quick), Bo.roof_top(d, Sp.whole(quick), Sp.apart(quick)), A.le_succ(Dr.roof(3n, Sp.whole(quick), Sp.apart(quick)))))

def long_cut(+r: Sp.Rule, +item: M.Item, +quick: Bool, +d: Dr.Due, +long: Bo.Long(r, item, quick), +h: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), Sp.whole(quick), Sp.apart(quick)))) ->
    T.Le(Nat.mul(Li.wait(Dr.rear(d), Sp.room(quick, False{})), Sp.r_owed(r)), Nat.mul(5n, Nat.mul(Sp.r_m(r), Sp.worth(item)))):
  +z = {Sp.room(quick, False{}) : Nat}
  A.le_trans(Nat.mul(Li.wait(Dr.rear(d), z), Sp.r_owed(r)), Nat.mul(Li.wait(Bo.top(quick), z), Sp.r_owed(r)), Nat.mul(5n, Nat.mul(Sp.r_m(r), Sp.worth(item))),
    A.mul_le_mul_r(Li.wait(Dr.rear(d), z), Li.wait(Bo.top(quick), z), Sp.r_owed(r), Li.sub_mono(z, Dr.rear(d), Bo.top(quick), rear_top(quick, d, h))), long)

# rear: how far the last item had to go before the update.
def credit_now(+r: Sp.Rule, +item: M.Item, +quick: Bool, +g: Nat, +d: Dr.Due, +rear: Nat, +ys: +List<Sp.Spot>, +calm: Li.Calm(g, Sp.r_owed(r), Nat.mul(Sp.r_m(r), Sp.worth(item)), Sp.room(quick, False{}), 0n, A.pred(rear)), +long: Bo.Long(r, item, quick),
  +h: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), Sp.whole(quick), Sp.apart(quick))), k: St.OneOf(T.Le(Dr.rear(d), A.pred(rear)), M.Both(T.Le(1n, Dr.many(d)), M.Both({d == Dr.jam(d, Sp.apart(quick), Sp.whole(quick)) : Dr.Due}, Fl.Full(ys, item))))) -> Cutting(r, item, quick, g, d, ys):
  match k:
    case Inl{+le}:
      +z = {Sp.room(quick, False{}) : Nat}
      +q = {Nat.mul(Sp.r_m(r), Sp.worth(item)) : Nat}
      (g, (A.le_trans(Nat.add(g, Nat.mul(Li.wait(Dr.rear(d), z), Sp.r_owed(r))), Nat.add(g, Nat.mul(Li.wait(A.pred(rear), z), Sp.r_owed(r))), Nat.add(Nat.mul(5n, q), Nat.mul(0n, q)),
        A.add_le_add_l(g, Nat.mul(Li.wait(Dr.rear(d), z), Sp.r_owed(r)), Nat.mul(Li.wait(A.pred(rear), z), Sp.r_owed(r)), A.mul_le_mul_r(Li.wait(Dr.rear(d), z), Li.wait(A.pred(rear), z), Sp.r_owed(r), Li.sub_mono(z, Dr.rear(d), A.pred(rear), le))), calm), Inl{{==}}))
    case Inr{x}:
      (so, x1) = x
      (ja, fu) = x1
      cut_credit(r, item, quick, g, d, ys, so, ja, fu, Li.line_cut(g, Sp.r_owed(r), Nat.mul(Sp.r_m(r), Sp.worth(item)), Sp.room(quick, False{}), Dr.rear(d), long_cut(r, item, quick, d, long, h)))

def credit_set(+r: Sp.Rule, +item: M.Item, +quick: Bool, +g: Nat, +g2: Nat, +d: Dr.Due, +ys: +List<Sp.Spot>, +i: Nat, c: Credit(r, item, quick, g, g2, d, ys)) -> Credit(r, item, quick, g, g2, d, List.set(&2, Sp.Spot, ys, i, Sp.Head{False{}, item, quick, d, g2})):
  match c:
    case Inl{e}:
      Inl{e}
    case Inr{x}:
      (a, x1) = x
      (b, x2) = x1
      (o, x3) = x2
      (ja, fu) = x3
      Inr{(a, (b, (o, (ja, full_set(ys, i, Sp.Head{False{}, item, quick, d, g2}, item, fu, Unit{})))))}

def credit_low(+r: Sp.Rule, +item: M.Item, +quick: Bool, +g: Nat, +g2: Nat, +d: Dr.Due, +ys: +List<Sp.Spot>, c: Credit(r, item, quick, g, g2, d, ys)) -> T.Le(g2, g):
  match c:
    case Inl{e}:
      A.le_of_eq(g2, g, e)
    case Inr{x}:
      (a, x1) = x
      a

# w: the work at the end of the update, ys: its spots with the old one.
def head_close(+e: S.Hall, +i: Nat, +item: M.Item, +quick: Bool, +due: Dr.Due, +g: Nat, +xs: +List<Sp.Spot>, +n: Nat, +top: Nat, +w: B.Work, +ys: +List<Sp.Spot>, +p: B.Part, +c: B.Cell, +c0: B.Cell, +load: M.Load, +d: Dr.Due,
  +so: M.Yes(Co.solid(item)), +st: Pu.Stand(e, Some{i}, ys, w), +sum: {Co.more_here(Nat.mul(Dr.many(d), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), Co.five(ys, item, Sp.r_m(S.h_r(e)))) == Co.more_here(Nat.mul(Dr.many(due), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), Co.five(xs, item, Sp.r_m(S.h_r(e)))) : Co.Five},
  +get: {List.get(&2, Sp.Spot, ys, i) == Some{Sp.Head{True{}, item, quick, due, g}} : Maybe<&2, Sp.Spot>}, +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), ys, 0n, 0n), +fu: Pu.Fuel(n, top, w),
  +gp: {List.get(&2, B.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, B.Part>}, +gc: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}, +go: {List.get(&2, B.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, B.Cell>}, +ac: {B.cell_asleep(c) == False{} : Bool},
  +ep: {p == Sp.belt_part(quick, p) : B.Part}, +nm: M.No(Sp.is_melt(c0)), +un: Sp.Under(Sp.r_cap(S.h_r(e)), item, g), +q: Sp.Queue(i, Sp.Head{True{}, item, quick, due, g}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w)),
  +row: Dr.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), item, d, load), +tall: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), Sp.whole(quick), Sp.apart(quick))), cu: Cutting(S.h_r(e), item, quick, g, d, ys)) ->
    Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.Moved{B.Belt{load, Dr.lowest(load), 0n}, w})):
  (+g2, k) = cu
  (calm, +cr) = k
  +x = {Sp.Head{True{}, item, quick, due, g} : Sp.Spot}
  +y = {Sp.Head{False{}, item, quick, d, g2} : Sp.Spot}
  +dd = {B.Belt{load, Dr.lowest(load), 0n} : B.Cell}
  (List.set(&2, Sp.Spot, ys, i, y), (d, (g2, (Ed.stand_end(e, ys, w, i, p, c, c0, x, y, dd, get, gp, go, De.track_plain(quick, p, ep), {==}, {==}, {==}, {==},
      ((nm, Sp.under_low(Sp.r_cap(S.h_r(e)), item, g, g2, credit_low(S.h_r(e), item, quick, g, g2, d, ys, cr), un)), ((ep, ({==}, (row, (A.le_trans(Dr.rear(d), Dr.roof(Dr.many(d), Sp.whole(quick), Sp.apart(quick)), 1n+Dr.roof(Dr.many(d), Sp.whole(quick), Sp.apart(quick)), tall, A.le_succ(Dr.roof(Dr.many(d), Sp.whole(quick), Sp.apart(quick)))),
        (A.le_refl(T.val(Dr.lowest(load))), Inl{{==}}))))), calm)), q, st),
    (Fw.flow_set(xs, ys, i, item, quick, True{}, due, d, g, g2, Sp.r_m(S.h_r(e)), so, get, sum),
      (Ta.get_set(ys, i, x, y, get), (Ta.outlets_same(Pl.p_outs(S.h_p(e)), ys, 0n, 0n, i, x, y, get, {==}, ou),
        (Ed.fuel_end(n, top, w, i, c, dd, gc, ac, fu), credit_set(S.h_r(e), item, quick, g, g2, d, ys, i, cr)))))))))
