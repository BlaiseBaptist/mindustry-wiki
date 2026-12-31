import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Machine.bend as M
import ./Timing.bend as T
import ./KilnFourOrder.bend as Od
import ./KilnTrioOven.bend as Ov3
import ./KilnTrioBelt.bend as Bt
import ./KilnPairOven.bend as Ov1
import ./KilnTrio.bend as Tr
import ./TwoRuns.bend as Two
import ./KilnClock.bend as K

# A kiln's update in the 6x4 with four kilns: what it uses and makes, and that the metaglass is
# out before the next craft ends. Each titanium outlet belt has two kilns, one at its side and
# one behind it; to is the belt's number. The rest is in model/KilnTrioOven.bend.
# Written by explore/metaglass/four/kiln.py.

# After a kiln's update: a, s, mi, c, b, no, todo were its lead, sand, metaglass and ticks to go, and its belt and the order.
def Baked_b(+to: Nat, +t: M.Timing, +warm: Bool, +due: Bool, +q: Nat, +k: Nat, +d: Nat, +my: Nat, +yy: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, v: Tr.Kv) -> Data:
  match v:
    case Tr.Kv{+a1, +s1, Tr.Kl{+m1, +p1, tn}, Tr.Bl{+b1, +lo1, +no1}, +todo1}:
      Sigma<&2, &2, Nat, +k1 => Sigma<&2, &2, Nat, +t1 => Sigma<&2, &2, Nat, +c1 => Sigma<&2, &2, Nat, +w => Sigma<&2, &2, Nat, +r =>
        M.Both(Ov3.Work(t, warm, a, s, Nat.add(mi, Two.size(b)), c, a1, s1, Nat.add(m1, Two.size(b1)), p1, c1, w, r), M.Both(Bt.Far_s(t1, b1, lo1), M.Both(Ov3.Reach_b(t1, d, q, k1),
          M.Both(Ov3.Room_b(q, Nat.add(k1, Nat.mul(2n, Nat.add(m1, my))), Nat.add(c1, 1n), yy), M.Both(T.Le(k, k1), M.Both(Ov3.Due(due, m1, k1), Od.Woken(to, b, no, todo, b1, no1, todo1)))))))>>>>>

def crafted_b_in(+to: Nat, +t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +my: Nat, +yy: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +p1: U32, +i: Nat, +b1: Two.Pos, +cl: K.Clk(t, 29n, p1), +c1: T.Le(c, 1n), +q4: T.Le(q, 4n), +y30: T.Le(yy, 30n), +room: Ov3.Room_b(q, Nat.add(k, Nat.mul(2n, Nat.add(mi, my))), c, yy), +ps: Ov3.Pushed_b(q, k, d, Two.size(b), b1, lo)) ->
    Baked_b(to, t, warm, False{}, q, k, d, my, yy, 1n+a, 1n+s, mi, c, b, no, todo, Tr.Kv{a, s, Tr.Kl{mi, p1, 1n+i}, Tr.Bl{b1, lo, 0n}, M.wake(Nat.is_eq(no, 60n), to, todo)}):
  (+t1, +j1) = ps
  (+far, +j2) = j1
  (+reach, +sz) = j2
  (+s1, +s2) = sz
  (2n+k, (t1, (29n, (1n+c, (1n, ((cl, (c1, (Ov3.one_same(a), (Ov3.one_same(s), ((T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.Plus{T.V{0n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [mi, Two.size(b), Two.size(b1)], (s2, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.K{1n}}}, [T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}], [mi, Two.size(b1), Two.size(b)], (s1, Unit{}), {==})), (Ov3.craft_same(c), Inl{A.zero_le(c)})))))),
    (far, (reach, (Ov3.room_b_new(q, Nat.add(k, Nat.mul(2n, Nat.add(mi, my))), c, yy, Nat.add(2n+k, Nat.mul(2n, Nat.add(mi, my))), q4, y30, c1, A.le_refl(2n+Nat.add(k, Nat.mul(2n, Nat.add(mi, my)))), room), (A.le_add_l(2n, k), (Unit{}, Inr{({==}, {==})})))))))))))

def crafted_b(x: Maybe<&2, Nat>, +to: Nat, +t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +my: Nat, +yy: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +tt: Nat, +lo: U32, +open: Bool, +y: U32, +ty: T.Below(y, M.one()), +p1: U32, +tn: Nat, +cl: K.Clk(t, 29n, p1), +c1: T.Le(c, 1n), +hd: T.Le(d, 1n), +q4: T.Le(q, 4n), +y30: T.Le(yy, 30n), +far: Bt.Far_s(tt, b, lo), +reach: Ov3.Reach_b(tt, d, q, k), +room: Ov3.Room_b(q, Nat.add(k, Nat.mul(2n, Nat.add(mi, my))), c, yy), +ch: Ov3.Got(Two.can(open, b), x)) ->
    Baked_b(to, t, warm, False{}, q, k, d, my, yy, 1n+a, 1n+s, mi, c, b, no, todo, Tr.mcraft(x, a, s, mi, p1, tn, Tr.Bl{b, lo, no}, todo, y, to)):
  match x:
    case None{}:
      (k, (tt, (29n, (1n+c, (1n, ((cl, (c1, (Ov3.one_same(a), (Ov3.one_same(s), ((T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}}, [], [mi, Two.size(b)], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}}, [], [mi, Two.size(b)], Unit{}, {==})), (Ov3.craft_same(c), Inl{A.zero_le(c)})))))),
        (far, (reach, (Ov3.room_b_new(q, Nat.add(k, Nat.mul(2n, Nat.add(mi, my))), c, yy, Nat.add(k, Nat.mul(2n, Nat.add(1n+mi, my))), q4, y30, c1, T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}}, T.Plus{T.K{2n}, T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.V{1n}, T.V{2n}}}}}}, [], [k, mi, my], Unit{}, {==}), room), (A.le_refl(k), (Unit{}, Inl{({==}, ({==}, {==}))})))))))))))
    case Some{+i}:
      crafted_b_in(to, t, warm, q, k, d, my, yy, a, s, mi, c, b, no, todo, lo, p1, i, Two.pushed(b, y), cl, c1, q4, y30, room, Ov3.push_b(open, b, y, ty, tt, lo, ch, q, k, d, hd, far, reach))

# No craft ends.
def same_b(+to: Nat, +t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +my: Nat, +yy: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +tt: Nat, +lo: U32, +p1: U32, +tn: Nat, +c1: Nat, +w: Nat, +cl: K.Clk(t, c1, p1), +w2: T.Le(w, 2n), +cw: Two.Same(Nat.add(Nat.mul(30n, 0n), c), Nat.add(w, c1)), +less: T.Le(c, Nat.add(c1, 1n)), +hd: T.Le(d, 1n), +q4: T.Le(q, 4n), +y30: T.Le(yy, 30n), +far: Bt.Far_s(tt, b, lo), +reach: Ov3.Reach_b(tt, d, q, k), +room: Ov3.Room_b(q, Nat.add(k, Nat.mul(2n, Nat.add(mi, my))), c, yy), +why: Ov3.Why(warm, a, s, w)) ->
    Baked_b(to, t, warm, False{}, q, k, d, my, yy, a, s, mi, c, b, no, todo, Tr.Kv{a, s, Tr.Kl{mi, p1, tn}, Tr.Bl{b, lo, no}, todo}):
  (k, (tt, (c1, (w, (0n, ((cl, (w2, (Ov3.none_same(a), (Ov3.none_same(s), (Ov3.none_same(Nat.add(mi, Two.size(b))), (cw, why)))))),
    (far, (reach, (Ov3.room_b_to(q, Nat.add(k, Nat.mul(2n, Nat.add(mi, my))), c, yy, Nat.add(k, Nat.mul(2n, Nat.add(mi, my))), Nat.add(c1, 1n), yy, A.le_refl(Nat.add(k, Nat.mul(2n, Nat.add(mi, my)))), less, A.le_refl(yy), room), (A.le_refl(k), (Unit{}, Inl{({==}, ({==}, {==}))})))))))))))

def pred_b(c: Nat) -> T.Le(c, Nat.add(A.pred(c), 1n)):
  match c:
    case 0n:
      {==}
    case 1n+(+c):
      T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [c], Unit{}, {==})

def heat_b(b1: Bool, +to: Nat, +t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +my: Nat, +yy: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +tt: Nat, +lo: U32, +p: U32, +tn: Nat, +cs: +List<Nat>, +side: Bool, +y: U32, +ty: T.Below(y, M.one()), +h0: M.Yes(Ov3.has0(cs)), +st: Ov3.Stepped(t, c, p, b1), +hd: T.Le(d, 1n), +q4: T.Le(q, 4n), +y30: T.Le(yy, 30n), +far: Bt.Far_s(tt, b, lo), +reach: Ov3.Reach_b(tt, d, q, k), +room: Ov3.Room_b(q, Nat.add(k, Nat.mul(2n, Nat.add(mi, my))), c, yy)) ->
    Baked_b(to, t, warm, False{}, q, k, d, my, yy, 1n+a, 1n+s, mi, c, b, no, todo, Tr.mheat(b1, a, s, mi, K.step_of(t, p), K.full_of(t), tn, cs, side, Tr.Bl{b, lo, no}, todo, y, to)):
  match b1:
    case True{}:
      (+cl, +one_) = st
      same_b(to, t, warm, q, k, d, my, yy, 1n+a, 1n+s, mi, c, b, no, todo, tt, lo, M.within(K.step_of(t, p)), tn, A.pred(c), 1n, cl, {==}, Ov3.pred_same(c, one_), pred_b(c), hd, q4, y30, far, reach, room, Inl{{==}})
    case False{}:
      (+cl, +c1) = st
      crafted_b(Tr.offer(cs, tn, side, Tr.Bl{b, lo, no}), to, t, warm, q, k, d, my, yy, a, s, mi, c, b, no, todo, tt, lo, Tr.open_at(side, lo), y, ty, M.within((K.step_of(t, p) - K.full_of(t) : U32)), tn, cl, c1, hd, q4, y30, far, reach, room, Ov3.got(Two.can(Tr.open_at(side, lo), b), cs, tn, h0))

def cook_b(r: Bool, a: Nat, s: Nat, +to: Nat, +t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +my: Nat, +yy: Nat, +mi: Nat, +c: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +tt: Nat, +lo: U32, +p: U32, +tn: Nat, +cs: +List<Nat>, +side: Bool, +y: U32, +ty: T.Below(y, M.one()), +h0: M.Yes(Ov3.has0(cs)),
  +cl: K.Clk(t, c, p), +e: {(warm && Nat.is_lt(mi, 10n)) == r : Bool}, +m10: M.Yes(Nat.is_lt(mi, 10n)), +hd: T.Le(d, 1n), +q4: T.Le(q, 4n), +y30: T.Le(yy, 30n), +far: Bt.Far_s(tt, b, lo), +reach: Ov3.Reach_b(tt, d, q, k), +room: Ov3.Room_b(q, Nat.add(k, Nat.mul(2n, Nat.add(mi, my))), c, yy)) ->
    Baked_b(to, t, warm, False{}, q, k, d, my, yy, a, s, mi, c, b, no, todo, Tr.mcook(r, a, s, Tr.Kl{mi, p, tn}, K.gain_of(t), K.full_of(t), cs, side, Tr.Bl{b, lo, no}, todo, y, to)):
  match r a s:
    case True{} 1n+(+a) 1n+(+s):
      heat_b(U32.is_lt(K.step_of(t, p), K.full_of(t)), to, t, warm, q, k, d, my, yy, a, s, mi, c, b, no, todo, tt, lo, p, tn, cs, side, y, ty, h0, Ov3.stepped(U32.is_lt(K.step_of(t, p), K.full_of(t)), t, c, p, cl, {==}), hd, q4, y30, far, reach, room)
    case True{} 0n +s:
      same_b(to, t, warm, q, k, d, my, yy, 0n, s, mi, c, b, no, todo, tt, lo, p, tn, c, 0n, cl, {==}, Ov3.no_same(c), A.le_add_r(c, 1n), hd, q4, y30, far, reach, room, Inr{Inr{Inl{{==}}}})
    case True{} 1n+(+a) 0n:
      same_b(to, t, warm, q, k, d, my, yy, 1n+a, 0n, mi, c, b, no, todo, tt, lo, p, tn, c, 0n, cl, {==}, Ov3.no_same(c), A.le_add_r(c, 1n), hd, q4, y30, far, reach, room, Inr{Inr{Inr{{==}}}})
    case False{} +a +s:
      same_b(to, t, warm, q, k, d, my, yy, a, s, mi, c, b, no, todo, tt, lo, p, tn, c, 0n, cl, {==}, Ov3.no_same(c), A.le_add_r(c, 1n), hd, q4, y30, far, reach, room, Inr{Inl{Ov3.not_ready(warm, Nat.is_lt(mi, 10n), m10, e)}})

# The belt is shut: the last item is far, so a tick or more may pass in vain.
def due_b(+tt: Nat, +d: Nat, +q: Nat, +k: Nat, +q0: T.Le(q, 0n), +far: T.Le(4n, tt), +r: Ov3.Reach_b(tt, d, q, k)) -> T.Le(1n, k):
  match r:
    case Inl{+z}:
      Two.is_clash(T.Le(1n, k), A.le_trans(4n, tt, 0n, far, z))
    case Inr{+z}:
      Ov1.due_shut.of(k, T.lin(T.Claim{T.K{1n}, T.Times{5n, T.V{0n}}}, [T.Claim{T.K{4n}, T.V{1n}}, T.Claim{T.V{2n}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.V{3n}}, T.Plus{T.K{3n}, T.Plus{T.V{2n}, T.Times{5n, T.V{0n}}}}}], [k, tt, q, d], (far, (q0, (z, Unit{}))), {==}))

# A second item in the same update: the belt is awake already if the first one came.
def woken_on(+to: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +b1: Two.Pos, +no1: Nat, +todo1: +List<Nat>, +b2: Two.Pos, +w: Od.Woken(to, b, no, todo, b1, no1, todo1)) -> Od.Woken(to, b, no, todo, b2, 0n, M.wake(Nat.is_eq(no1, 60n), to, todo1)):
  match w:
    case Inl{(+e0, (+e1, +e2))}:
      %Equal.sym(Nat, no1, no, e1) : Od.Woken(to, b, no, todo, b2, 0n, M.wake(Nat.is_eq(_, 60n), to, todo1))
      %Equal.sym(+List<Nat>, todo1, todo, e2) : Od.Woken(to, b, no, todo, b2, 0n, M.wake(Nat.is_eq(no, 60n), to, _))
      Inr{({==}, {==})}
    case Inr{(+e1, +e2)}:
      %Equal.sym(Bool, Nat.is_eq(no1, 60n), False{}, Ov3.eq_60(no1, False{}, e1)) : Od.Woken(to, b, no, todo, b2, 0n, M.wake(_, to, todo1))
      Inr{({==}, e2)}

def dump_b_in(+to: Nat, +t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +my: Nat, +yy: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +a1: Nat, +s1: Nat, +j: Nat, +p1: U32, +i: Nat, +b1: Two.Pos, +no1: Nat, +todo1: +List<Nat>, +b2: Two.Pos, +k1: Nat, +c1: Nat, +w: Nat, +r: Nat,
  +wk: Ov3.Work(t, warm, a, s, Nat.add(mi, Two.size(b)), c, a1, s1, Nat.add(1n+j, Two.size(b1)), p1, c1, w, r), +room: Ov3.Room_b(q, Nat.add(k1, Nat.mul(2n, Nat.add(1n+j, my))), Nat.add(c1, 1n), yy), +more: T.Le(k, k1), +wok: Od.Woken(to, b, no, todo, b1, no1, todo1), +ps: Ov3.Pushed_b(q, k1, d, Two.size(b1), b2, lo)) ->
    Baked_b(to, t, warm, True{}, q, k, d, my, yy, a, s, mi, c, b, no, todo, Tr.Kv{a1, s1, Tr.Kl{j, p1, 1n+i}, Tr.Bl{b2, lo, 0n}, M.wake(Nat.is_eq(no1, 60n), to, todo1)}):
  (+t2, +j1) = ps
  (+far, +j2) = j1
  (+reach, +sz) = j2
  (+z1, +z2) = sz
  (2n+k1, (t2, (c1, (w, (r, (Ov3.work_push(t, warm, a, s, Nat.add(mi, Two.size(b)), c, a1, s1, Nat.add(1n+j, Two.size(b1)), Nat.add(j, Two.size(b2)), p1, c1, w, r,
        (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.V{0n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [j, Two.size(b1), Two.size(b2)], (z2, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}}, [T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}], [j, Two.size(b2), Two.size(b1)], (z1, Unit{}), {==})), wk),
      (far, (reach, (Ov3.room_b_to(q, Nat.add(k1, Nat.mul(2n, Nat.add(1n+j, my))), Nat.add(c1, 1n), yy, Nat.add(2n+k1, Nat.mul(2n, Nat.add(j, my))), Nat.add(c1, 1n), yy, T.lin(T.Claim{T.Plus{T.Plus{T.K{2n}, T.V{0n}}, T.Times{2n, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}}}, [], [k1, j, my], Unit{}, {==}), A.le_refl(Nat.add(c1, 1n)), A.le_refl(yy), room),
        (A.le_trans(k, k1, 2n+k1, more, A.le_add_l(2n, k1)), (Inl{A.zero_le(1n+k1)}, woken_on(to, b, no, todo, b1, no1, todo1, b2, wok))))))))))))

def dump_b_at(x: Maybe<&2, Nat>, +to: Nat, +t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +my: Nat, +yy: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +side: Bool, +y: U32, +ty: T.Below(y, M.one()), +a1: Nat, +s1: Nat, +j: Nat, +p1: U32, +tn: Nat, +b1: Two.Pos, +no1: Nat, +todo1: +List<Nat>, +k1: Nat, +t1: Nat, +c1: Nat, +w: Nat, +r: Nat,
  +hd: T.Le(d, 1n), +q0: T.Le(q, 0n), +ch: Ov3.Got(Two.can(Tr.open_at(side, lo), b1), x), +wk: Ov3.Work(t, warm, a, s, Nat.add(mi, Two.size(b)), c, a1, s1, Nat.add(1n+j, Two.size(b1)), p1, c1, w, r), +far: Bt.Far_s(t1, b1, lo), +reach: Ov3.Reach_b(t1, d, q, k1), +room: Ov3.Room_b(q, Nat.add(k1, Nat.mul(2n, Nat.add(1n+j, my))), Nat.add(c1, 1n), yy), +more: T.Le(k, k1), +wok: Od.Woken(to, b, no, todo, b1, no1, todo1)) ->
    Baked_b(to, t, warm, True{}, q, k, d, my, yy, a, s, mi, c, b, no, todo, Tr.mcraft(x, a1, s1, j, p1, tn, Tr.Bl{b1, lo, no1}, todo1, y, to)):
  match x:
    case None{}:
      (k1, (t1, (c1, (w, (r, (wk, (far, (reach, (room, (more, (Inl{due_b(t1, d, q, k1, q0, Ov3.shut_b.if(Nat.is_le(t1, 3n), side, b1, t1, lo, {==}, ch, far), reach)}, wok)))))))))))
    case Some{+i}:
      dump_b_in(to, t, warm, q, k, d, my, yy, a, s, mi, c, b, no, todo, lo, a1, s1, j, p1, i, b1, no1, todo1, Two.pushed(b1, y), k1, c1, w, r, wk, room, more, wok, Ov3.push_b(Tr.open_at(side, lo), b1, y, ty, t1, lo, ch, q, k1, d, hd, far, reach))

def dump_b(due: Bool, v: Tr.Kv, +to: Nat, +t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +my: Nat, +yy: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +cs: +List<Nat>, +side: Bool, +y: U32, +ty: T.Below(y, M.one()), +h0: M.Yes(Ov3.has0(cs)), +hd: T.Le(d, 1n), +q0: Ov3.Zero(due, q), +h: Baked_b(to, t, warm, False{}, q, k, d, my, yy, a, s, mi, c, b, no, todo, v)) ->
    Baked_b(to, t, warm, due, q, k, d, my, yy, a, s, mi, c, b, no, todo, Tr.mdump(due, v, cs, side, y, to)):
  match due v:
    case True{} Tr.Kv{+a1, +s1, Tr.Kl{0n, +p1, +tn}, Tr.Bl{+b1, +lo1, +no1}, +todo1}:
      (+k1, +h1) = h
      (+t1, +h2) = h1
      (+c1, +h3) = h2
      (+w, +h4) = h3
      (+r, +h5) = h4
      (+wk, +h6) = h5
      (+far, +h7) = h6
      (+reach, +h8) = h7
      (+room, +h9) = h8
      (+more, +i1) = h9
      (+un, +wok) = i1
      (k1, (t1, (c1, (w, (r, (wk, (far, (reach, (room, (more, (Inr{{==}}, wok)))))))))))
    case True{} Tr.Kv{+a1, +s1, Tr.Kl{1n+(+j), +p1, +tn}, Tr.Bl{+b1, +lo1, +no1}, +todo1}:
      (+k1, +h1) = h
      (+t1, +h2) = h1
      (+c1, +h3) = h2
      (+w, +h4) = h3
      (+r, +h5) = h4
      (+wk, +h6) = h5
      (+far, +h7) = h6
      (+reach, +h8) = h7
      (+room, +h9) = h8
      (+more, +i1) = h9
      (+un, +wok) = i1
      dump_b_at(Tr.offer(cs, tn, side, Tr.Bl{b1, lo1, no1}), to, t, warm, q, k, d, my, yy, a, s, mi, c, b, no, todo, lo1, side, y, ty, a1, s1, j, p1, tn, b1, no1, todo1, k1, t1, c1, w, r, hd, q0, Ov3.got(Two.can(Tr.open_at(side, lo1), b1), cs, tn, h0), wk, far, reach, room, more, wok)
    case False{} v:
      h

# A kiln's whole update.
def kiln_b(+to: Nat, +tk: B.Tick, +t: M.Timing, +q: Nat, +k: Nat, +d: Nat, +my: Nat, +yy: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +tt: Nat, +lo: U32, +p: U32, +tn: Nat, +cs: +List<Nat>, +side: Bool, +y: U32, +ty: T.Below(y, M.one()), +h0: M.Yes(Ov3.has0(cs)),
  +cl: K.Clk(t, c, p), +q0: Ov3.Zero(B.fire_of(tk), q), +hd: T.Le(d, 1n), +q4: T.Le(q, 4n), +y30: T.Le(yy, 30n), +far: Bt.Far_s(tt, b, lo), +reach: Ov3.Reach_b(tt, d, q, k), +room: Ov3.Room_b(q, Nat.add(k, Nat.mul(2n, Nat.add(mi, my))), c, yy)) ->
    Baked_b(to, t, B.warm_of(tk), B.fire_of(tk), q, k, d, my, yy, a, s, mi, c, b, no, todo, Tr.mkiln(tk, a, s, Tr.Kl{mi, p, tn}, K.gain_of(t), K.full_of(t), cs, side, Tr.Bl{b, lo, no}, todo, y, to)):
  dump_b(B.fire_of(tk), Tr.mcook(Tr.ready(tk, mi), a, s, Tr.Kl{mi, p, tn}, K.gain_of(t), K.full_of(t), cs, side, Tr.Bl{b, lo, no}, todo, y, to), to, t, B.warm_of(tk), q, k, d, my, yy, a, s, mi, c, b, no, todo, cs, side, y, ty, h0, hd, q0,
    cook_b(Tr.ready(tk, mi), a, s, to, t, B.warm_of(tk), q, k, d, my, yy, mi, c, b, no, todo, tt, lo, p, tn, cs, side, y, ty, h0, cl, {==},
      Ov3.few_b(q, k, mi, my, c, yy, A.le_trans(c, 29n, 30n, K.clk_le(t, c, p, cl), {==}), y30, room), hd, q4, y30, far, reach, room))
