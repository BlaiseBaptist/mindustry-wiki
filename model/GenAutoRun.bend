import Base
import ./Arith.bend as A
import ./GenAutoHead.bend as He
import ./GenAutoRefuse.bend as Rf
import ./GenAutoCert.bend as C
import ./GenAutoRead.bend as Rd
import ./GenAutoBoard.bend as Bo
import ./GenAutoCount.bend as Co
import ./GenAutoDrop.bend as De
import ./GenAutoEnd.bend as Ed
import ./GenAutoFlow.bend as Fw
import ./GenAutoFull.bend as Fl
import ./AutoLine.bend as Li
import ./GenAutoPut.bend as Pu
import ./GenAutoSpot.bend as Sp
import ./GenAutoState.bend as S
import ./GenAutoStep.bend as Se
import ./GenAutoTally.bend as Ta
import ./Drift.bend as Dr
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The head of a line has items and is updated.

def full_set(xs: +List<C.Spot>, i: Nat, +y: C.Spot, +mk: G.Maker, +item: Nat, +h: Fl.Full(xs, mk, item), +a: Fl.full_at(y, mk, item)) -> Fl.Full(List.set(&2, C.Spot, xs, i, y), mk, item):
  match xs i:
    case Nil{} +i:
      Unit{}
    case Con{+x, +r} 0n:
      (b, c) = h
      (a, c)
    case Con{+x, +r} 1n++j:
      (b, c) = h
      (b, full_set(r, j, y, mk, item, c, a))

# The credit stays, or the line is stuck and it is cut to what the line can take:
# then every smelter is full.
def Credit(+r: Sp.Rule, +item: Nat, +quick: Bool, +g: Nat, +g2: Nat, +d: Dr.Due, +zs: +List<C.Spot>) -> Data:
  St.OneOf({g2 == g : Nat}, M.Both(T.Le(g2, g), M.Both(T.Le(Nat.mul(5n, Sp.item_worth(r)), Nat.add(g2, Nat.mul(Li.wait(Dr.rear(d), C.room(quick, False{})), Sp.item_owed(r, item)))),
    M.Both(T.Le(1n, Dr.many(d)), M.Both({d == Dr.jam(d, C.apart(quick), C.whole(quick)) : Dr.Due}, Fl.Full(zs, Sp.r_mk(r), item))))))

# What the update leaves. zs: the spots after it.
def Headed(+e: S.Hall, +i: Nat, +item: Nat, +quick: Bool, +g: Nat, +xs: +List<C.Spot>, +n: Nat, +top: Nat, +out: G.Work) -> Data:
  Sigma<&2, &2, +List<C.Spot>, +zs => Sigma<&2, &2, Dr.Due, +d => Sigma<&2, &2, Nat, +g2 =>
    M.Both(Pu.Stand(e, None{}, zs, out), M.Both({Co.more_here(g, Co.five(S.h_q(e), zs, item, Sp.r_m(S.h_r(e)))) == Co.more_here(g2, Co.five(S.h_q(e), xs, item, Sp.r_m(S.h_r(e)))) : Co.Five},
      M.Both({List.get(&2, C.Spot, zs, i) == Some{C.Head{False{}, item, quick, d, g2}} : Maybe<&2, C.Spot>}, M.Both(Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), zs, 0n, 0n),
        M.Both(Pu.Fuel(n, 1n+top, out), Credit(S.h_r(e), item, quick, g, g2, d, zs))))))>>>

def Cutting(+r: Sp.Rule, +item: Nat, +quick: Bool, +g: Nat, +d: Dr.Due, +ys: +List<C.Spot>) -> Data:
  Sigma<&2, &2, Nat, +g2 => M.Both(Li.Calm(g2, Sp.item_owed(r, item), Sp.item_worth(r), C.room(quick, False{}), 0n, Dr.rear(d)), Credit(r, item, quick, g, g2, d, ys))>

def cut_credit(+r: Sp.Rule, +item: Nat, +quick: Bool, +g: Nat, +d: Dr.Due, +ys: +List<C.Spot>, +so: T.Le(1n, Dr.many(d)), +ja: {d == Dr.jam(d, C.apart(quick), C.whole(quick)) : Dr.Due}, +fu: Fl.Full(ys, Sp.r_mk(r), item),
  c: Sigma<&2, &2, Nat, +n => Li.Cut(g, Sp.item_owed(r, item), Sp.item_worth(r), C.room(quick, False{}), Dr.rear(d), n)>) -> Cutting(r, item, quick, g, d, ys):
  (+g2, c1) = c
  (le, c2) = c1
  (calm, ei) = c2
  match ei:
    case Inl{e}:
      (g2, (calm, Inl{e}))
    case Inr{h}:
      (g2, (calm, Inr{(le, (h, (so, (ja, fu))))}))

def rear_top(+quick: Bool, +d: Dr.Due, +h: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), C.whole(quick), C.apart(quick)))) -> T.Le(Dr.rear(d), Bo.top(quick)):
  A.le_trans(Dr.rear(d), Dr.roof(Dr.many(d), C.whole(quick), C.apart(quick)), Bo.top(quick), h,
    A.le_trans(Dr.roof(Dr.many(d), C.whole(quick), C.apart(quick)), Dr.roof(3n, C.whole(quick), C.apart(quick)), Bo.top(quick), Bo.roof_top(d, C.whole(quick), C.apart(quick)), A.le_succ(Dr.roof(3n, C.whole(quick), C.apart(quick)))))

def long_cut(+r: Sp.Rule, +item: Nat, +quick: Bool, +d: Dr.Due, +long: Bo.Long(r, item, quick), +h: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), C.whole(quick), C.apart(quick)))) ->
    T.Le(Nat.mul(Li.wait(Dr.rear(d), C.room(quick, False{})), Sp.item_owed(r, item)), Nat.mul(5n, Sp.item_worth(r))):
  +z = {C.room(quick, False{}) : Nat}
  A.le_trans(Nat.mul(Li.wait(Dr.rear(d), z), Sp.item_owed(r, item)), Nat.mul(Li.wait(Bo.top(quick), z), Sp.item_owed(r, item)), Nat.mul(5n, Sp.item_worth(r)),
    A.mul_le_mul_r(Li.wait(Dr.rear(d), z), Li.wait(Bo.top(quick), z), Sp.item_owed(r, item), Li.sub_mono(z, Dr.rear(d), Bo.top(quick), rear_top(quick, d, h))), long)

# rear: how far the last item had to go before the update.
def credit_now(+r: Sp.Rule, +item: Nat, +quick: Bool, +g: Nat, +d: Dr.Due, +rear: Nat, +ys: +List<C.Spot>, +calm: Li.Calm(g, Sp.item_owed(r, item), Sp.item_worth(r), C.room(quick, False{}), 0n, A.pred(rear)), +long: Bo.Long(r, item, quick),
  +h: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), C.whole(quick), C.apart(quick))), k: St.OneOf(T.Le(Dr.rear(d), A.pred(rear)), M.Both(T.Le(1n, Dr.many(d)), M.Both({d == Dr.jam(d, C.apart(quick), C.whole(quick)) : Dr.Due}, Fl.Full(ys, Sp.r_mk(r), item))))) -> Cutting(r, item, quick, g, d, ys):
  match k:
    case Inl{+le}:
      +z = {C.room(quick, False{}) : Nat}
      +q = {Sp.item_worth(r) : Nat}
      (g, (A.le_trans(Nat.add(g, Nat.mul(Li.wait(Dr.rear(d), z), Sp.item_owed(r, item))), Nat.add(g, Nat.mul(Li.wait(A.pred(rear), z), Sp.item_owed(r, item))), Nat.add(Nat.mul(5n, q), Nat.mul(0n, q)),
        A.add_le_add_l(g, Nat.mul(Li.wait(Dr.rear(d), z), Sp.item_owed(r, item)), Nat.mul(Li.wait(A.pred(rear), z), Sp.item_owed(r, item)), A.mul_le_mul_r(Li.wait(Dr.rear(d), z), Li.wait(A.pred(rear), z), Sp.item_owed(r, item), Li.sub_mono(z, Dr.rear(d), A.pred(rear), le))), calm), Inl{{==}}))
    case Inr{x}:
      (so, x1) = x
      (ja, fu) = x1
      cut_credit(r, item, quick, g, d, ys, so, ja, fu, Li.line_cut(g, Sp.item_owed(r, item), Sp.item_worth(r), C.room(quick, False{}), Dr.rear(d), long_cut(r, item, quick, d, long, h)))

def credit_set(+r: Sp.Rule, +item: Nat, +quick: Bool, +g: Nat, +g2: Nat, +d: Dr.Due, +ys: +List<C.Spot>, +i: Nat, c: Credit(r, item, quick, g, g2, d, ys)) -> Credit(r, item, quick, g, g2, d, List.set(&2, C.Spot, ys, i, C.Head{False{}, item, quick, d, g2})):
  match c:
    case Inl{e}:
      Inl{e}
    case Inr{x}:
      (a, x1) = x
      (b, x2) = x1
      (o, x3) = x2
      (ja, fu) = x3
      Inr{(a, (b, (o, (ja, full_set(ys, i, C.Head{False{}, item, quick, d, g2}, Sp.r_mk(r), item, fu, Unit{})))))}

def credit_low(+r: Sp.Rule, +item: Nat, +quick: Bool, +g: Nat, +g2: Nat, +d: Dr.Due, +ys: +List<C.Spot>, c: Credit(r, item, quick, g, g2, d, ys)) -> T.Le(g2, g):
  match c:
    case Inl{e}:
      A.le_of_eq(g2, g, e)
    case Inr{x}:
      (a, x1) = x
      a

# w: the work at the end of the update, ys: its spots with the old one.
def head_close(+e: S.Hall, +i: Nat, +item: Nat, +quick: Bool, +due: Dr.Due, +g: Nat, +xs: +List<C.Spot>, +n: Nat, +top: Nat, +w: G.Work, +ys: +List<C.Spot>, +p: G.Part, +c: G.Cell, +c0: G.Cell, +load: G.Load, +d: Dr.Due,
  +so: He.Use(S.h_r(e), item), +st: Pu.Stand(e, Some{i}, ys, w), +sum: {Co.more_here(Nat.mul(Dr.many(d), Sp.item_worth(S.h_r(e))), Co.five(S.h_q(e), ys, item, Sp.r_m(S.h_r(e)))) == Co.more_here(Nat.mul(Dr.many(due), Sp.item_worth(S.h_r(e))), Co.five(S.h_q(e), xs, item, Sp.r_m(S.h_r(e)))) : Co.Five},
  +get: {List.get(&2, C.Spot, ys, i) == Some{C.Head{True{}, item, quick, due, g}} : Maybe<&2, C.Spot>}, +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), ys, 0n, 0n), +fu: Pu.Fuel(n, top, w),
  +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}, +gc: {List.get(&2, G.Cell, G.cells_of(w), i) == Some{c} : Maybe<&2, G.Cell>}, +go: {List.get(&2, G.Cell, S.h_olds(e), i) == Some{c0} : Maybe<&2, G.Cell>}, +ac: {G.cell_asleep(c) == False{} : Bool},
  +ep: {p == Sp.belt_part(quick, p) : G.Part}, +nm: M.No(Sp.is_craft(c0)), +un: Sp.Under(Sp.r_cap(S.h_r(e)), item, g), +q: Sp.Queue(i, C.Head{True{}, item, quick, due, g}, c, Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w)),
  +row: Sp.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), C.apart(quick), item, d, load), +tall: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), C.whole(quick), C.apart(quick))), cu: Cutting(S.h_r(e), item, quick, g, d, ys)) ->
    Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.Moved{G.Belt{load, Sp.lowest(load), 0n}, w})):
  (+g2, k) = cu
  (calm, +cr) = k
  +x = {C.Head{True{}, item, quick, due, g} : C.Spot}
  +y = {C.Head{False{}, item, quick, d, g2} : C.Spot}
  +dd = {G.Belt{load, Sp.lowest(load), 0n} : G.Cell}
  (List.set(&2, C.Spot, ys, i, y), (d, (g2, (Ed.stand_end(e, ys, w, i, p, c, c0, x, y, dd, get, gp, go, De.track_plain(quick, p, ep), {==}, {==}, {==}, {==},
      ((nm, Rf.under_low(Sp.r_cap(S.h_r(e)), item, g, g2, credit_low(S.h_r(e), item, quick, g, g2, d, ys, cr), un)), ((ep, ({==}, (row, (A.le_trans(Dr.rear(d), Dr.roof(Dr.many(d), C.whole(quick), C.apart(quick)), 1n+Dr.roof(Dr.many(d), C.whole(quick), C.apart(quick)), tall, A.le_succ(Dr.roof(Dr.many(d), C.whole(quick), C.apart(quick)))),
        (A.le_refl(T.val(Sp.lowest(load))), Inl{{==}}))))), calm)), q, st),
    (Fw.flow_set(Sp.r_mk(S.h_r(e)), Sp.r_short(S.h_r(e)), xs, ys, i, item, quick, True{}, due, d, g, g2, Sp.r_m(S.h_r(e)), get, sum),
      (Ta.get_set(ys, i, x, y, get), (Ta.outlets_same(S.h_q(e), S.p_outs(S.h_p(e)), ys, 0n, 0n, i, x, y, get, {==}, ou),
        (Ed.fuel_end(n, top, w, i, c, dd, gc, ac, fu), credit_set(S.h_r(e), item, quick, g, g2, d, ys, i, cr)))))))))
