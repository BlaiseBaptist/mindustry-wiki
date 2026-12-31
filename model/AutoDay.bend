import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./AutoBooks.bend as Bk
import ./AutoCaps.bend as Ca
import ./AutoFed.bend as Fe
import ./AutoInlet.bend as In
import ./AutoLine.bend as Li
import ./AutoMorn.bend as Mr
import ./AutoNight.bend as Ni
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoScene.bend as Sc
import ./AutoSell.bend as Sl
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoTall.bend as Tl
import ./AutoTally.bend as Ta
import ./AutoTie.bend as Ti
import ./AutoTurn.bend as Tu
import ./AutoWake.bend as Wa
import ./AutoWork.bend as Wk
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Law.bend as Lw
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Ports.bend as P
import ./Rate.bend as R
import ./Stock.bend as St
import ./ThreeDebt.bend as Dt
import ./Timing.bend as T

# One tick of a checked print, whatever comes in: the law day_is.

# a: the line before the tick, b: after it.
def Kept(+a: Nat, +b: Nat, +owed: Nat, +done: Nat, +full: Nat) -> Data:
  St.OneOf(T.Le(Nat.add(a, owed), Nat.add(b, done)), T.Le(full, b))

# Why less was done than is owed: a line was short, or it is the first tick.
def Cold(+warm: Bool, +owed: Nat, +done: Nat, +coal: Nat, +cf: Nat, +sand: Nat, +sf: Nat) -> Data:
  St.OneOf(T.Le(owed, done), St.OneOf({warm == False{} : Bool}, St.OneOf(T.Le(1n+coal, cf), T.Le(1n+sand, sf))))

# nx: the machine after the tick. work, si: the work done and the silicon that
# left. lv1, lv2: the items that are left at the inlets.
def Night(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +top: Nat, +now: Nat, +warm: Bool, +ca: Bool, +n1: Nat, +p1: Nat, +l1: Nat, +d1: Nat, +sa: Bool, +n2: Nat, +p2: Nat, +l2: Nat, +d2: Nat, +xs: +List<Sp.Spot>, +nx: B.State, +work: Nat, +si: Nat, +lv1: Nat, +lv2: Nat) -> Data:
  Sigma<&2, &2, +List<B.Cell>, +cells2 => Sigma<&2, &2, +List<Nat>, +order2 => Sigma<&2, &2, +List<Sp.Spot>, +ys => Sigma<&2, &2, Nat, +g1 => Sigma<&2, &2, Nat, +g2 => M.Both({nx == B.State{cells2, order2, [Nat.min(lv1, 5n), Nat.min(lv2, 5n)], now, True{}, False{}} : B.State}, M.Both(Mr.Morn(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, 1n+top, B.later(now), cells2, order2, ys, g1, g2), M.Both(Arr.Covered(g1, Nat.mul(m, 40n), 1n+p1, Nat.add(Nat.mul(Nat.min(lv1, 5n), 1n+p1), Dt.debt(lv1, n1, p1, ca, d1))), M.Both(Arr.Covered(g2, Nat.mul(m, 20n), 1n+p2, Nat.add(Nat.mul(Nat.min(lv2, 5n), 1n+p2), Dt.debt(lv2, n2, p2, sa, d2))), M.Both(Kept(Ta.sum(xs, Ta.InLine{M.Coal{}, m}), Ta.sum(ys, Ta.InLine{M.Coal{}, m}), owed, Nat.mul(m, work), Nat.mul(m, Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{})))), M.Both(Kept(Ta.sum(xs, Ta.InLine{M.Sand{}, m}), Ta.sum(ys, Ta.InLine{M.Sand{}, m}), owed, Nat.mul(m, work), Nat.mul(m, Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{})))), M.Both(Cold(warm, owed, Nat.mul(m, work), Ta.sum(ys, Ta.InLine{M.Coal{}, m}), Nat.mul(m, Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{}))), Ta.sum(ys, Ta.InLine{M.Sand{}, m}), Nat.mul(m, Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{})))), Bk.Honest(ts, Nat.add(work, Ta.sum(xs, Ta.Worth{})), Nat.add(Nat.mul(40n, si), Ta.sum(ys, Ta.Worth{}))))))))))>>>>>

# ---- The machine's tick in parts ----

def count_of(f: B.Fill) -> Nat:
  match f:
    case B.Fill{rest, k, w}:
      k

def split_two(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +enc: Maybe<&2, Nat>, +dic: Game.Rot, +bac: Nat, +ens: Maybe<&2, Nat>, +dis: Game.Rot, +bas: Nat, +now: Nat, +warm: Bool, +r1: Nat, +k1: Nat, +w1: B.Work, f: B.Fill) ->
    {B.close(B.ran(parts, B.tick_of(now, warm), B.absorb(B.capped(1n, f), B.Pour{[Nat.min(r1, 5n)], P.plus(k1, 0n), 0n, w1}, M.Sand{})), now, False{}) == B.close(B.Pour{[Nat.min(r1, 5n), Nat.min(In.rest_of(f), 5n)], P.plus(k1, 0n), P.plus(count_of(f), 0n), B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, B.tick_of(now, warm), Fe.work_of(f))}, now, False{}) : B.After}:
  match f:
    case B.Fill{+r, +k, +w}:
      {==}

def split_one(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +enc: Maybe<&2, Nat>, +dic: Game.Rot, +bac: Nat, +ens: Maybe<&2, Nat>, +dis: Game.Rot, +bas: Nat, +now: Nat, +warm: Bool, +sa: Bool, +l2: Nat, +w0: B.Work, f: B.Fill) ->
    {B.close(B.ran(parts, B.tick_of(now, warm), B.pour([B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}], parts, B.tick_of(now, warm), [l2], B.absorb(B.capped(1n, f), B.Pour{Nil{}, 0n, 0n, w0}, M.Coal{}))), now, False{}) ==
      B.close(B.Pour{[Nat.min(In.rest_of(f), 5n), Nat.min(In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, Fe.work_of(f)})), 5n)], P.plus(count_of(f), 0n), P.plus(count_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, Fe.work_of(f)})), 0n), B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, B.tick_of(now, warm), Fe.work_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, Fe.work_of(f)})))}, now, False{}) : B.After}:
  match f:
    case B.Fill{+r, +k, +w}:
      split_two(p, parts, ts, o, g, vq, vs, m, owed, enc, dic, bac, ens, dis, bas, now, warm, r, k, w, B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, w}))

def split_is(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +enc: Maybe<&2, Nat>, +dic: Game.Rot, +bac: Nat, +ens: Maybe<&2, Nat>, +dis: Game.Rot, +bas: Nat, +clock: Nat, +now: Nat, +en: {B.later(clock) == now : Nat}, +warm: Bool, +cells: +List<B.Cell>, +order: +List<Nat>, +ca: Bool, +l1: Nat, +sa: Bool, +l2: Nat) ->
    {B.tick(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}) == B.close(B.Pour{[Nat.min(In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), 5n), Nat.min(In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), 5n)], P.plus(count_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), 0n), P.plus(count_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), 0n), B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, B.tick_of(now, warm), Fe.work_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})))}, now, False{}) : B.After}:
  %en : {B.tick(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}) == B.close(B.Pour{[Nat.min(In.rest_of(B.fill.go(6n, parts, B.tick_of(_, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), 5n), Nat.min(In.rest_of(B.fill.go(6n, parts, B.tick_of(_, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(_, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), 5n)], P.plus(count_of(B.fill.go(6n, parts, B.tick_of(_, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), 0n), P.plus(count_of(B.fill.go(6n, parts, B.tick_of(_, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(_, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), 0n), B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, B.tick_of(_, warm), Fe.work_of(B.fill.go(6n, parts, B.tick_of(_, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(_, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})))}, _, False{}) : B.After}
  split_one(p, parts, ts, o, g, vq, vs, m, owed, enc, dic, bac, ens, dis, bas, B.later(clock), warm, sa, l2, B.Work{cells, Nil{}, order, 0n, False{}, False{}}, B.fill.go(6n, parts, B.tick_of(B.later(clock), warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))

# ---- The books of the run ----

def cold_go(+m: Nat, +k: Nat, +warm: Bool, +bc: Nat, +bs: Nat, +c: Nat, +s: Nat, +owed: Nat, +did: Nat, +work: Nat, +hw: T.Le(owed, Nat.mul(m, k)), +dw: T.Le(did, work), h: Tl.Why(m, k, warm, bc, bs, c, s, 0n, did)) -> Cold(warm, owed, Nat.mul(m, work), c, Nat.mul(m, bc), s, Nat.mul(m, bs)):
  match h:
    case Inl{+e}:
      Inl{A.le_trans(owed, Nat.mul(m, k), Nat.mul(m, work), hw, A.mul_le_mul_l(m, k, work, (%Equal.trans(Nat, did, Nat.add(did, 0n), k, Equal.sym(Nat, Nat.add(did, 0n), did, A.add_zero(did)), e) : T.Le(_, work)
        dw)))}
    case Inr{Inl{+x}}:
      Inr{Inl{x}}
    case Inr{Inr{Inl{+x}}}:
      Inr{Inr{Inl{x}}}
    case Inr{Inr{Inr{+x}}}:
      Inr{Inr{Inr{x}}}

# wx: what the print held before the tick, w: what was sold in the feeds.
def honest_end(t: M.Timing, +wx: Nat, +wy: Nat, +w: Nat, +did: Nat, +work: Nat, +wz: Nat, +wn: Nat, +sold: Nat, +e: {wy == wx : Nat}, +en: {wn == wz : Nat}, +le: Bk.Honest(t, work, did), +h: Bk.Honest(t, Nat.add(Nat.add(wy, w), did), Nat.add(wz, Nat.mul(40n, sold)))) -> Bk.Honest(t, Nat.add(work, wx), Nat.add(Nat.mul(40n, sold), wn)):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      %e : T.Le(Nat.add(work, _), Nat.add(Nat.mul(40n, sold), wn))
      %Equal.sym(Nat, wn, wz, en) : T.Le(Nat.add(work, wy), Nat.add(Nat.mul(40n, sold), _))
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{5n}, T.V{4n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}], [work, wy, w, did, wz, Nat.mul(40n, sold)], (le, (h, Unit{})), {==})

# ---- The evening ----

def deliver_good(+wrong: Bool, +lost: Bool, +a: M.No(wrong), +b: M.No(lost)) -> {False{} || (lost || wrong) == False{} : Bool}:
  %Equal.sym(Bool, wrong, False{}, a) : {False{} || (lost || _) == False{} : Bool}
  %Equal.sym(Bool, lost, False{}, b) : {False{} || (_ || False{}) == False{} : Bool}
  {==}

def work_eq(+t: M.Timing, +fault: Bool, +cells: +List<B.Cell>, +cells2: +List<B.Cell>, +did: Nat, +ef: {fault == False{} : Bool}, +h: Wk.Paces(t, did, cells, cells2)) -> Wk.Counts(t, did, M.deliver(fault, T.paced(t, Lw.clocks(cells), Lw.clocks(cells2)))):
  %Equal.sym(Bool, fault, False{}, ef) : Wk.Counts(t, did, M.deliver(_, T.paced(t, Lw.clocks(cells), Lw.clocks(cells2))))
  h

def oks(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +cells: +List<B.Cell>, +now: Nat, +cap: Sp.Caps, +zs: +List<Sp.Spot>, +c2: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, h: Pu.Stand(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}}, None{}, zs, B.Work{c2, done, Nil{}, sold, wrong, lost})) -> M.Both(M.No(wrong), M.No(lost)):
  (bl, ok) = h
  ok

def kept_go(+m: Nat, +b: Nat, +a: Nat, +s0: Nat, +s: Nat, +owed: Nat, +did: Nat, +work: Nat, +in: T.Le(Nat.add(a, owed), s0), +dw: T.Le(did, work), h: Tl.Shown(m, b, s0, s, 0n, did)) -> Kept(a, s, owed, Nat.mul(m, work), Nat.mul(m, b)):
  match h:
    case Inl{x}:
      Inl{A.le_trans(Nat.add(a, owed), s0, Nat.add(s, Nat.mul(m, work)), in, A.le_trans(s0, Nat.add(s, Nat.mul(m, did)), Nat.add(s, Nat.mul(m, work)), x, A.add_le_add_l(s, Nat.mul(m, did), Nat.mul(m, work), A.mul_le_mul_l(m, did, work, dw))))}
    case Inr{x}:
      Inr{A.le_trans(Nat.mul(m, b), Nat.add(Nat.mul(m, b), Nat.mul(m, 0n)), s, A.le_add_r(Nat.mul(m, b), Nat.mul(m, 0n)), x)}

def tall_now(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +warm: Bool, +c0: Nat, +s0: Nat, +w0: Nat, +c: Nat, +s: Nat, +y: Nat, +d: Nat, +w: Nat, +e: {y == 0n : Nat}, +h: Tl.Tall(ts, m, Pl.p_k(p), warm, Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{})), Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{})), c0, s0, w0, c, s, y, d, w)) -> Tl.Tall(ts, m, Pl.p_k(p), warm, Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{})), Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{})), c0, s0, w0, c, s, 0n, d, w):
  %e : Tl.Tall(ts, m, Pl.p_k(p), warm, Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{})), Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{})), c0, s0, w0, c, s, _, d, w)
  h

def kept_end(+m: Nat, +b: Nat, +a: Nat, +s0: Nat, +s: Nat, +s2: Nat, +owed: Nat, +did: Nat, +work: Nat, +e2: {s2 == s : Nat}, +in: T.Le(Nat.add(a, owed), s0), +dw: T.Le(did, work), h: Tl.Shown(m, b, s0, s, 0n, did)) -> Kept(a, s2, owed, Nat.mul(m, work), Nat.mul(m, b)):
  %Equal.sym(Nat, s2, s, e2) : Kept(a, _, owed, Nat.mul(m, work), Nat.mul(m, b))
  kept_go(m, b, a, s0, s, owed, did, work, in, dw, h)

def cold_as(+m: Nat, +k: Nat, +warm: Bool, +bc: Nat, +bs: Nat, +c: Nat, +s: Nat, +c2: Nat, +s2: Nat, +owed: Nat, +did: Nat, +work: Nat, +hw: T.Le(owed, Nat.mul(m, k)), +dw: T.Le(did, work), +ec: {c2 == c : Nat}, +es: {s2 == s : Nat}, h: Tl.Why(m, k, warm, bc, bs, c, s, 0n, did)) -> Cold(warm, owed, Nat.mul(m, work), c2, Nat.mul(m, bc), s2, Nat.mul(m, bs)):
  %Equal.sym(Nat, c2, c, ec) : Cold(warm, owed, Nat.mul(m, work), _, Nat.mul(m, bc), s2, Nat.mul(m, bs))
  %Equal.sym(Nat, s2, s, es) : Cold(warm, owed, Nat.mul(m, work), c, Nat.mul(m, bc), _, Nat.mul(m, bs))
  cold_go(m, k, warm, bc, bs, c, s, owed, did, work, hw, dw, h)

def yet_one(x: Sp.Spot, +h: {Sp.fresh_of(x) == False{} : Bool}) -> {Ta.val(Ta.Yet{}, x) == 0n : Nat}:
  match x:
    case Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}:
      Equal.cong(Bool, Nat, y => M.ones(y), fresh, False{}, h)
    case Sp.Head{+fresh, +item, +quick, +due, +hh}:
      {==}
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      {==}
    case Sp.Idle{+fresh}:
      {==}
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      {==}
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      {==}
    case Sp.Rest{}:
      {==}

def is_nil(xs: +List<Nat>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      False{}

# No block is due any more.
def none_yet(xs: +List<Sp.Spot>, parts: +List<B.Part>, cells: +List<B.Cell>, olds: +List<B.Cell>, +r: Sp.Rule, +done: +List<Nat>, +k: Nat, h: Sp.Good(parts, xs, cells, olds, r, Nil{}, done, k)) -> {Ta.sum(xs, Ta.Yet{}) == 0n : Nat}:
  match xs parts cells olds:
    case Nil{} Nil{} Nil{} Nil{}:
      {==}
    case Nil{} Nil{} Nil{} Con{+c0, +os}:
      Empty.absurd({Ta.sum(Nil{}, Ta.Yet{}) == 0n : Nat}, h)
    case Nil{} Nil{} Con{+c, +cs} Nil{}:
      Empty.absurd({Ta.sum(Nil{}, Ta.Yet{}) == 0n : Nat}, h)
    case Nil{} Nil{} Con{+c, +cs} Con{+c0, +os}:
      Empty.absurd({Ta.sum(Nil{}, Ta.Yet{}) == 0n : Nat}, h)
    case Nil{} Con{+p, +ps} Nil{} Nil{}:
      Empty.absurd({Ta.sum(Nil{}, Ta.Yet{}) == 0n : Nat}, h)
    case Nil{} Con{+p, +ps} Nil{} Con{+c0, +os}:
      Empty.absurd({Ta.sum(Nil{}, Ta.Yet{}) == 0n : Nat}, h)
    case Nil{} Con{+p, +ps} Con{+c, +cs} Nil{}:
      Empty.absurd({Ta.sum(Nil{}, Ta.Yet{}) == 0n : Nat}, h)
    case Nil{} Con{+p, +ps} Con{+c, +cs} Con{+c0, +os}:
      Empty.absurd({Ta.sum(Nil{}, Ta.Yet{}) == 0n : Nat}, h)
    case Con{+x, +xr} Nil{} Nil{} Nil{}:
      Empty.absurd({Ta.sum(x <> xr, Ta.Yet{}) == 0n : Nat}, h)
    case Con{+x, +xr} Nil{} Nil{} Con{+c0, +os}:
      Empty.absurd({Ta.sum(x <> xr, Ta.Yet{}) == 0n : Nat}, h)
    case Con{+x, +xr} Nil{} Con{+c, +cs} Nil{}:
      Empty.absurd({Ta.sum(x <> xr, Ta.Yet{}) == 0n : Nat}, h)
    case Con{+x, +xr} Nil{} Con{+c, +cs} Con{+c0, +os}:
      Empty.absurd({Ta.sum(x <> xr, Ta.Yet{}) == 0n : Nat}, h)
    case Con{+x, +xr} Con{+p, +ps} Nil{} Nil{}:
      Empty.absurd({Ta.sum(x <> xr, Ta.Yet{}) == 0n : Nat}, h)
    case Con{+x, +xr} Con{+p, +ps} Nil{} Con{+c0, +os}:
      Empty.absurd({Ta.sum(x <> xr, Ta.Yet{}) == 0n : Nat}, h)
    case Con{+x, +xr} Con{+p, +ps} Con{+c, +cs} Nil{}:
      Empty.absurd({Ta.sum(x <> xr, Ta.Yet{}) == 0n : Nat}, h)
    case Con{+x, +xr} Con{+p, +ps} Con{+c, +cs} Con{+c0, +os}:
      (hd, tl) = h
      (fit, q) = hd
      (q1, q2) = q
      Ni.two(Ta.val(Ta.Yet{}, x), 0n, Ta.sum(xr, Ta.Yet{}), 0n, yet_one(x, Mr.none_due(Sp.fresh_of(x), q1)), none_yet(xr, ps, cs, os, r, done, 1n+k, tl))
def covered_low(+g: Nat, +h: Nat, +q: Nat, +u: Nat, +lv: Nat, +le: T.Le(g, h), +c: Arr.Covered(h, q, u, lv)) -> Arr.Covered(g, q, u, lv):
  A.le_trans(Nat.mul(g, u), Nat.mul(h, u), Nat.mul(q, lv), A.mul_le_mul_r(g, h, u, le), c)

def books(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +enc: Maybe<&2, Nat>, +dic: Game.Rot, +bac: Nat, +ens: Maybe<&2, Nat>, +dis: Game.Rot, +bas: Nat, +z: Pu.Sizes, +top: Nat, +now: Nat, +warm: Bool, +cells: +List<B.Cell>, +order: +List<Nat>, +xs: +List<Sp.Spot>, +gc: Nat, +gs: Nat, +ca: Bool, +n1: Nat, +p1: Nat, +l1: Nat, +d1: Nat, +sa: Bool, +n2: Nat, +p2: Nat, +l2: Nat, +d2: Nat, +fix: Mr.Fixed(p, parts, ts, o, g, vq, vs, m, owed, z), +kc: {List.get(&2, Sp.Spot, Pl.p_kinds(p), jc) == Some{Sp.Head{False{}, M.Coal{}, qc, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +ks: {List.get(&2, Sp.Spot, Pl.p_kinds(p), js) == Some{Sp.Head{False{}, M.Sand{}, qs, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +lc: M.Yes(Ti.solo(Pl.p_kinds(p), jc, M.Coal{})), +ls: M.Yes(Ti.solo(Pl.p_kinds(p), js, M.Sand{})), +oc: M.Yes(Pl.line_ok(Pl.p_k(p), M.Coal{}, qc)), +os: M.Yes(Pl.line_ok(Pl.p_k(p), M.Sand{}, qs)), +vc: M.Yes(Pl.every(Pl.Feeds{jc, M.Coal{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +vs2: M.Yes(Pl.every(Pl.Feeds{js, M.Sand{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +wc: M.Yes(Pl.some(Pl.Opens{jc, False{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +ws: M.Yes(Pl.some(Pl.Opens{js, False{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +few: Ni.Few(Pl.p_outs(p), Pl.p_kinds(p)), +big: T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, parts))), +mk: {Ca.melts(Pl.p_kinds(p)) == Pl.p_k(p) : Nat}, +some: T.Le(1n, m), +hw: T.Le(owed, Nat.mul(m, Pl.p_k(p))), +gears: Pu.Gears(Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}, z), +lv1: Nat, +k1: Nat, +lv2: Nat, +k2: Nat, +h1: Nat, +h2: Nat, +ys: +List<Sp.Spot>, +w: B.Work, +wo: {Ta.sum(ys, Ta.Worth{}) == Ta.sum(xs, Ta.Worth{}) : Nat}, +s1: T.Le(Nat.add(Ta.sum(xs, Ta.InLine{M.Coal{}, m}), owed), Ta.sum(ys, Ta.InLine{M.Coal{}, m})), +s2: T.Le(Nat.add(Ta.sum(xs, Ta.InLine{M.Sand{}, m}), owed), Ta.sum(ys, Ta.InLine{M.Sand{}, m})), +c1: Arr.Covered(h1, Nat.mul(m, 40n), 1n+p1, Nat.add(Nat.mul(Nat.min(lv1, 5n), 1n+p1), Dt.debt(lv1, n1, p1, ca, d1))), +c2: Arr.Covered(h2, Nat.mul(m, 20n), 1n+p2, Nat.add(Nat.mul(Nat.min(lv2, 5n), 1n+p2), Dt.debt(lv2, n2, p2, sa, d2))), +zs: +List<Sp.Spot>, +c2x: +List<B.Cell>, +done: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +ok: {False{} || (lost || wrong) == False{} : Bool},
  +wk: Wk.Counts(ts, Ta.sum(zs, Ta.Did{}), T.between(ts, T.Dial{False{}, Lw.clocks(cells)}, Lw.dial(B.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, B.close(B.Pour{[Nat.min(lv1, 5n), Nat.min(lv2, 5n)], P.plus(k1, 0n), P.plus(k2, 0n), B.Work{c2x, done, Nil{}, sold, wrong, lost}}, now, False{}))))), +ta: Tl.Tall(ts, m, Pl.p_k(p), warm, Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{})), Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{})), Ta.sum(ys, Ta.InLine{M.Coal{}, m}), Ta.sum(ys, Ta.InLine{M.Sand{}, m}), Nat.add(Ta.sum(ys, Ta.Worth{}), Nat.mul(40n, Sl.sold_of(w))), Ta.sum(zs, Ta.InLine{M.Coal{}, m}), Ta.sum(zs, Ta.InLine{M.Sand{}, m}), 0n, Ta.sum(zs, Ta.Did{}), Nat.add(Ta.sum(zs, Ta.Worth{}), Nat.mul(40n, sold))),
  nx: Mr.Next(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, 1n+top, B.later(now), c2x, Wa.rev(done), Wa.wake_all(zs, c2x), h1, h2)) -> Night(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, top, now, warm, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, xs, B.live_state(B.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, B.close(B.Pour{[Nat.min(lv1, 5n), Nat.min(lv2, 5n)], P.plus(k1, 0n), P.plus(k2, 0n), B.Work{c2x, done, Nil{}, sold, wrong, lost}}, now, False{}))), T.between(ts, T.Dial{False{}, Lw.clocks(cells)}, Lw.dial(B.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, B.close(B.Pour{[Nat.min(lv1, 5n), Nat.min(lv2, 5n)], P.plus(k1, 0n), P.plus(k2, 0n), B.Work{c2x, done, Nil{}, sold, wrong, lost}}, now, False{})))), M.silicon_in(B.report_of(B.close(B.Pour{[Nat.min(lv1, 5n), Nat.min(lv2, 5n)], P.plus(k1, 0n), P.plus(k2, 0n), B.Work{c2x, done, Nil{}, sold, wrong, lost}}, now, False{}))), lv1, lv2):
  (dw, hon) = wk
  (t1, t2) = ta
  (tc, ts2) = t1
  (wy, ho) = t2
  (+gc2, m1) = nx
  (+gs2, m2) = m1
  (lows, mo) = m2
  (lc2, ls2) = lows
  +ys2 = {Wa.wake_all(zs, c2x) : +List<Sp.Spot>}
  +work = {T.between(ts, T.Dial{False{}, Lw.clocks(cells)}, Lw.dial(B.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, B.close(B.Pour{[Nat.min(lv1, 5n), Nat.min(lv2, 5n)], P.plus(k1, 0n), P.plus(k2, 0n), B.Work{c2x, done, Nil{}, sold, wrong, lost}}, now, False{})))) : Nat}
  +did = {Ta.sum(zs, Ta.Did{}) : Nat}
  (c2x, (Wa.rev(done), (ys2, (gc2, (gs2, ((%Equal.sym(Bool, False{} || (lost || wrong), False{}, ok) : {B.State{c2x, Wa.rev(done), [Nat.min(lv1, 5n), Nat.min(lv2, 5n)], now, True{}, _} == B.State{c2x, Wa.rev(done), [Nat.min(lv1, 5n), Nat.min(lv2, 5n)], now, True{}, False{}} : B.State}
      {==}), (mo, (covered_low(gc2, h1, Nat.mul(m, 40n), 1n+p1, Nat.add(Nat.mul(Nat.min(lv1, 5n), 1n+p1), Dt.debt(lv1, n1, p1, ca, d1)), lc2, c1), (covered_low(gs2, h2, Nat.mul(m, 20n), 1n+p2, Nat.add(Nat.mul(Nat.min(lv2, 5n), 1n+p2), Dt.debt(lv2, n2, p2, sa, d2)), ls2, c2),
    (kept_end(m, Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{})), Ta.sum(xs, Ta.InLine{M.Coal{}, m}), Ta.sum(ys, Ta.InLine{M.Coal{}, m}), Ta.sum(zs, Ta.InLine{M.Coal{}, m}), Ta.sum(ys2, Ta.InLine{M.Coal{}, m}), owed, did, work, Ni.line_wake(zs, c2x, M.Coal{}, m), s1, dw, tc),
    (kept_end(m, Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{})), Ta.sum(xs, Ta.InLine{M.Sand{}, m}), Ta.sum(ys, Ta.InLine{M.Sand{}, m}), Ta.sum(zs, Ta.InLine{M.Sand{}, m}), Ta.sum(ys2, Ta.InLine{M.Sand{}, m}), owed, did, work, Ni.line_wake(zs, c2x, M.Sand{}, m), s2, dw, ts2),
    (cold_as(m, Pl.p_k(p), warm, Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{})), Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{})), Ta.sum(zs, Ta.InLine{M.Coal{}, m}), Ta.sum(zs, Ta.InLine{M.Sand{}, m}), Ta.sum(ys2, Ta.InLine{M.Coal{}, m}), Ta.sum(ys2, Ta.InLine{M.Sand{}, m}), owed, did, work, hw, dw, Ni.line_wake(zs, c2x, M.Coal{}, m), Ni.line_wake(zs, c2x, M.Sand{}, m), wy),
      (%Equal.sym(Bool, False{} || (lost || wrong), False{}, ok) : Bk.Honest(ts, Nat.add(work, Ta.sum(xs, Ta.Worth{})), Nat.add(Nat.mul(40n, M.deliver(_, sold)), Ta.sum(ys2, Ta.Worth{})))
        honest_end(ts, Ta.sum(xs, Ta.Worth{}), Ta.sum(ys, Ta.Worth{}), Nat.mul(40n, Sl.sold_of(w)), did, work, Ta.sum(zs, Ta.Worth{}), Ta.sum(ys2, Ta.Worth{}), sold, wo, Ni.worth_wake(zs, c2x), hon, ho))))))))))))))

# out: the work at the end of the run.
def evening(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +enc: Maybe<&2, Nat>, +dic: Game.Rot, +bac: Nat, +ens: Maybe<&2, Nat>, +dis: Game.Rot, +bas: Nat, +z: Pu.Sizes, +top: Nat, +now: Nat, +warm: Bool, +cells: +List<B.Cell>, +order: +List<Nat>, +xs: +List<Sp.Spot>, +gc: Nat, +gs: Nat, +ca: Bool, +n1: Nat, +p1: Nat, +l1: Nat, +d1: Nat, +sa: Bool, +n2: Nat, +p2: Nat, +l2: Nat, +d2: Nat, +fix: Mr.Fixed(p, parts, ts, o, g, vq, vs, m, owed, z), +kc: {List.get(&2, Sp.Spot, Pl.p_kinds(p), jc) == Some{Sp.Head{False{}, M.Coal{}, qc, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +ks: {List.get(&2, Sp.Spot, Pl.p_kinds(p), js) == Some{Sp.Head{False{}, M.Sand{}, qs, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +lc: M.Yes(Ti.solo(Pl.p_kinds(p), jc, M.Coal{})), +ls: M.Yes(Ti.solo(Pl.p_kinds(p), js, M.Sand{})), +oc: M.Yes(Pl.line_ok(Pl.p_k(p), M.Coal{}, qc)), +os: M.Yes(Pl.line_ok(Pl.p_k(p), M.Sand{}, qs)), +vc: M.Yes(Pl.every(Pl.Feeds{jc, M.Coal{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +vs2: M.Yes(Pl.every(Pl.Feeds{js, M.Sand{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +wc: M.Yes(Pl.some(Pl.Opens{jc, False{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +ws: M.Yes(Pl.some(Pl.Opens{js, False{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +few: Ni.Few(Pl.p_outs(p), Pl.p_kinds(p)), +big: T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, parts))), +mk: {Ca.melts(Pl.p_kinds(p)) == Pl.p_k(p) : Nat}, +some: T.Le(1n, m), +hw: T.Le(owed, Nat.mul(m, Pl.p_k(p))), +gears: Pu.Gears(Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}, z), +lv1: Nat, +k1: Nat, +lv2: Nat, +k2: Nat, +h1: Nat, +h2: Nat, +ys: +List<Sp.Spot>, +w: B.Work, +wo: {Ta.sum(ys, Ta.Worth{}) == Ta.sum(xs, Ta.Worth{}) : Nat}, +s1: T.Le(Nat.add(Ta.sum(xs, Ta.InLine{M.Coal{}, m}), owed), Ta.sum(ys, Ta.InLine{M.Coal{}, m})), +s2: T.Le(Nat.add(Ta.sum(xs, Ta.InLine{M.Sand{}, m}), owed), Ta.sum(ys, Ta.InLine{M.Sand{}, m})), +c1: Arr.Covered(h1, Nat.mul(m, 40n), 1n+p1, Nat.add(Nat.mul(Nat.min(lv1, 5n), 1n+p1), Dt.debt(lv1, n1, p1, ca, d1))), +c2: Arr.Covered(h2, Nat.mul(m, 20n), 1n+p2, Nat.add(Nat.mul(Nat.min(lv2, 5n), 1n+p2), Dt.debt(lv2, n2, p2, sa, d2))), +le: T.Le(now, 19n), +zs: +List<Sp.Spot>, +n: Nat, out: B.Work, +nil: {Se.todo_of(out) == Nil{} : +List<Nat>}, +st: Pu.Stand(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Tied{h1, h2}}}, None{}, zs, out), +ou: Ta.Outlets(Pl.p_outs(p), zs, 0n, 0n), +fu: Pu.Fuel(n, 1n+top, out), +lev: Sc.Level(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Tied{h1, h2}}}, warm, Sc.Eve{Ta.sum(ys, Ta.InLine{M.Coal{}, m}), Ta.sum(ys, Ta.InLine{M.Sand{}, m}), Nat.add(Ta.sum(ys, Ta.Worth{}), Nat.mul(40n, Sl.sold_of(w)))}, zs, out)) -> Night(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, top, now, warm, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, xs, B.live_state(B.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, B.close(B.Pour{[Nat.min(lv1, 5n), Nat.min(lv2, 5n)], P.plus(k1, 0n), P.plus(k2, 0n), out}, now, False{}))), T.between(ts, T.Dial{False{}, Lw.clocks(cells)}, Lw.dial(B.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, B.close(B.Pour{[Nat.min(lv1, 5n), Nat.min(lv2, 5n)], P.plus(k1, 0n), P.plus(k2, 0n), out}, now, False{})))), M.silicon_in(B.report_of(B.close(B.Pour{[Nat.min(lv1, 5n), Nat.min(lv2, 5n)], P.plus(k1, 0n), P.plus(k2, 0n), out}, now, False{}))), lv1, lv2):
  match out:
    case B.Work{+c2x, +done, Nil{}, +sold, +wrong, +lost}:
      +oo = {oks(p, parts, ts, o, g, vq, vs, m, owed, cells, now, Sp.Tied{h1, h2}, zs, c2x, done, sold, wrong, lost, st) : M.Both(M.No(wrong), M.No(lost))}
      +ok = {deliver_good(wrong, lost, M.fst(M.No(wrong), M.No(lost), oo), M.snd(M.No(wrong), M.No(lost), oo)) : {False{} || (lost || wrong) == False{} : Bool}}
      +go = {Mr.good_in(p, parts, ts, o, g, vq, vs, m, owed, cells, now, Sp.Tied{h1, h2}, zs, c2x, done, sold, wrong, lost, st) : Sp.Good(parts, zs, c2x, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Tied{h1, h2}}, Nil{}, done, 0n)}
      books(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, fix, kc, ks, lc, ls, oc, os, vc, vs2, wc, ws, few, big, mk, some, hw, gears, lv1, k1, lv2, k2, h1, h2, ys, w, wo, s1, s2, c1, c2, zs, c2x, done, sold, wrong, lost, ok, work_eq(ts, False{} || (lost || wrong), cells, c2x, Ta.sum(zs, Ta.Did{}), ok, Wk.work_is(parts, zs, c2x, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Tied{h1, h2}}, Nil{}, done, 0n, go)),
        tall_now(p, parts, ts, o, g, vq, vs, m, owed, warm, Ta.sum(ys, Ta.InLine{M.Coal{}, m}), Ta.sum(ys, Ta.InLine{M.Sand{}, m}), Nat.add(Ta.sum(ys, Ta.Worth{}), Nat.mul(40n, Sl.sold_of(w))), Ta.sum(zs, Ta.InLine{M.Coal{}, m}), Ta.sum(zs, Ta.InLine{M.Sand{}, m}), Ta.sum(zs, Ta.Yet{}), Ta.sum(zs, Ta.Did{}), Nat.add(Ta.sum(zs, Ta.Worth{}), Nat.mul(40n, sold)), none_yet(zs, parts, c2x, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Tied{h1, h2}}, done, 0n, go), lev),
        Mr.morn_next(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, n, 1n+top, cells, now, h1, h2, zs, c2x, done, sold, wrong, lost, le, kc, ks, mk, few, st, ou, fu))
    case B.Work{+c2x, +done, Con{+i, +rr}, +sold, +wrong, +lost}:
      Empty.absurd(Night(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, top, now, warm, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, xs, B.live_state(B.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, B.close(B.Pour{[Nat.min(lv1, 5n), Nat.min(lv2, 5n)], P.plus(k1, 0n), P.plus(k2, 0n), B.Work{c2x, done, i <> rr, sold, wrong, lost}}, now, False{}))), T.between(ts, T.Dial{False{}, Lw.clocks(cells)}, Lw.dial(B.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, B.close(B.Pour{[Nat.min(lv1, 5n), Nat.min(lv2, 5n)], P.plus(k1, 0n), P.plus(k2, 0n), B.Work{c2x, done, i <> rr, sold, wrong, lost}}, now, False{})))), M.silicon_in(B.report_of(B.close(B.Pour{[Nat.min(lv1, 5n), Nat.min(lv2, 5n)], P.plus(k1, 0n), P.plus(k2, 0n), B.Work{c2x, done, i <> rr, sold, wrong, lost}}, now, False{}))), lv1, lv2), M.clash(Equal.cong(+List<Nat>, Bool, y => is_nil(y), i <> rr, Nil{}, nil)))

def over_open(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +enc: Maybe<&2, Nat>, +dic: Game.Rot, +bac: Nat, +ens: Maybe<&2, Nat>, +dis: Game.Rot, +bas: Nat, +z: Pu.Sizes, +top: Nat, +now: Nat, +warm: Bool, +cells: +List<B.Cell>, +order: +List<Nat>, +xs: +List<Sp.Spot>, +gc: Nat, +gs: Nat, +ca: Bool, +n1: Nat, +p1: Nat, +l1: Nat, +d1: Nat, +sa: Bool, +n2: Nat, +p2: Nat, +l2: Nat, +d2: Nat, +fix: Mr.Fixed(p, parts, ts, o, g, vq, vs, m, owed, z), +kc: {List.get(&2, Sp.Spot, Pl.p_kinds(p), jc) == Some{Sp.Head{False{}, M.Coal{}, qc, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +ks: {List.get(&2, Sp.Spot, Pl.p_kinds(p), js) == Some{Sp.Head{False{}, M.Sand{}, qs, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +lc: M.Yes(Ti.solo(Pl.p_kinds(p), jc, M.Coal{})), +ls: M.Yes(Ti.solo(Pl.p_kinds(p), js, M.Sand{})), +oc: M.Yes(Pl.line_ok(Pl.p_k(p), M.Coal{}, qc)), +os: M.Yes(Pl.line_ok(Pl.p_k(p), M.Sand{}, qs)), +vc: M.Yes(Pl.every(Pl.Feeds{jc, M.Coal{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +vs2: M.Yes(Pl.every(Pl.Feeds{js, M.Sand{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +wc: M.Yes(Pl.some(Pl.Opens{jc, False{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +ws: M.Yes(Pl.some(Pl.Opens{js, False{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +few: Ni.Few(Pl.p_outs(p), Pl.p_kinds(p)), +big: T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, parts))), +mk: {Ca.melts(Pl.p_kinds(p)) == Pl.p_k(p) : Nat}, +some: T.Le(1n, m), +hw: T.Le(owed, Nat.mul(m, Pl.p_k(p))), +gears: Pu.Gears(Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}, z), +lv1: Nat, +k1: Nat, +lv2: Nat, +k2: Nat, +h1: Nat, +h2: Nat, +ys: +List<Sp.Spot>, +w: B.Work, +wo: {Ta.sum(ys, Ta.Worth{}) == Ta.sum(xs, Ta.Worth{}) : Nat}, +s1: T.Le(Nat.add(Ta.sum(xs, Ta.InLine{M.Coal{}, m}), owed), Ta.sum(ys, Ta.InLine{M.Coal{}, m})), +s2: T.Le(Nat.add(Ta.sum(xs, Ta.InLine{M.Sand{}, m}), owed), Ta.sum(ys, Ta.InLine{M.Sand{}, m})), +c1: Arr.Covered(h1, Nat.mul(m, 40n), 1n+p1, Nat.add(Nat.mul(Nat.min(lv1, 5n), 1n+p1), Dt.debt(lv1, n1, p1, ca, d1))), +c2: Arr.Covered(h2, Nat.mul(m, 20n), 1n+p2, Nat.add(Nat.mul(Nat.min(lv2, 5n), 1n+p2), Dt.debt(lv2, n2, p2, sa, d2))), +le: T.Le(now, 19n), +out: B.Work, h: Tu.Over(Tu.Scene{S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Tied{h1, h2}}}, B.tick_of(now, warm), z, Sc.Eve{Ta.sum(ys, Ta.InLine{M.Coal{}, m}), Ta.sum(ys, Ta.InLine{M.Sand{}, m}), Nat.add(Ta.sum(ys, Ta.Worth{}), Nat.mul(40n, Sl.sold_of(w)))}, top}, out)) -> Night(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, top, now, warm, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, xs, B.live_state(B.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, B.close(B.Pour{[Nat.min(lv1, 5n), Nat.min(lv2, 5n)], P.plus(k1, 0n), P.plus(k2, 0n), out}, now, False{}))), T.between(ts, T.Dial{False{}, Lw.clocks(cells)}, Lw.dial(B.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, B.close(B.Pour{[Nat.min(lv1, 5n), Nat.min(lv2, 5n)], P.plus(k1, 0n), P.plus(k2, 0n), out}, now, False{})))), M.silicon_in(B.report_of(B.close(B.Pour{[Nat.min(lv1, 5n), Nat.min(lv2, 5n)], P.plus(k1, 0n), P.plus(k2, 0n), out}, now, False{}))), lv1, lv2):
  (nil, h1x) = h
  (+n, h2x) = h1x
  (+zs, h3x) = h2x
  (st, h4x) = h3x
  (ou, h5x) = h4x
  (fu, lev) = h5x
  evening(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, fix, kc, ks, lc, ls, oc, os, vc, vs2, wc, ws, few, big, mk, some, hw, gears, lv1, k1, lv2, k2, h1, h2, ys, w, wo, s1, s2, c1, c2, le, zs, n, out, nil, st, ou, fu, lev)

# ---- The run ----

def fuel_run(+a: Nat, +b: Nat, +top: Nat, w: B.Work, +le: T.Le(a, b), h: Pu.Fuel(a, top, w)) -> Pu.Fuel(b, top, w):
  match w:
    case B.Work{+cells, +done, +todo, sold, wrong, lost}:
      (x, y) = h
      (A.le_trans(Nat.add(Nat.mul(3n, M.len(todo)), Nat.mul(2n, S.naps(cells))), a, b, x, le), y)

def tall_start(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +warm: Bool, +c0: Nat, +s0: Nat, +w0: Nat, +y: Nat, +d: Nat, +ey: {y == Pl.p_k(p) : Nat}, +ed: {d == 0n : Nat}) -> Tl.Tall(ts, m, Pl.p_k(p), warm, Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{})), Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{})), c0, s0, w0, c0, s0, y, d, w0):
  %Equal.sym(Nat, y, Pl.p_k(p), ey) : Tl.Tall(ts, m, Pl.p_k(p), warm, Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{})), Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{})), c0, s0, w0, c0, s0, _, d, w0)
  %Equal.sym(Nat, d, 0n, ed) : Tl.Tall(ts, m, Pl.p_k(p), warm, Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{})), Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{})), c0, s0, w0, c0, s0, Pl.p_k(p), _, w0)
  Tl.tall_new(ts, m, Pl.p_k(p), warm, Pl.brim(Pl.p_k(p), M.Coal{}, Pl.by_link(p, M.Coal{})), Pl.brim(Pl.p_k(p), M.Sand{}, Pl.by_link(p, M.Sand{})), c0, s0, w0)

def day_run(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +enc: Maybe<&2, Nat>, +dic: Game.Rot, +bac: Nat, +ens: Maybe<&2, Nat>, +dis: Game.Rot, +bas: Nat, +z: Pu.Sizes, +top: Nat, +now: Nat, +warm: Bool, +cells: +List<B.Cell>, +order: +List<Nat>, +xs: +List<Sp.Spot>, +gc: Nat, +gs: Nat, +ca: Bool, +n1: Nat, +p1: Nat, +l1: Nat, +d1: Nat, +sa: Bool, +n2: Nat, +p2: Nat, +l2: Nat, +d2: Nat, +fix: Mr.Fixed(p, parts, ts, o, g, vq, vs, m, owed, z), +kc: {List.get(&2, Sp.Spot, Pl.p_kinds(p), jc) == Some{Sp.Head{False{}, M.Coal{}, qc, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +ks: {List.get(&2, Sp.Spot, Pl.p_kinds(p), js) == Some{Sp.Head{False{}, M.Sand{}, qs, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}, +lc: M.Yes(Ti.solo(Pl.p_kinds(p), jc, M.Coal{})), +ls: M.Yes(Ti.solo(Pl.p_kinds(p), js, M.Sand{})), +oc: M.Yes(Pl.line_ok(Pl.p_k(p), M.Coal{}, qc)), +os: M.Yes(Pl.line_ok(Pl.p_k(p), M.Sand{}, qs)), +vc: M.Yes(Pl.every(Pl.Feeds{jc, M.Coal{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +vs2: M.Yes(Pl.every(Pl.Feeds{js, M.Sand{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +wc: M.Yes(Pl.some(Pl.Opens{jc, False{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{}))), +ws: M.Yes(Pl.some(Pl.Opens{js, False{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{}))), +few: Ni.Few(Pl.p_outs(p), Pl.p_kinds(p)), +big: T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, parts))), +mk: {Ca.melts(Pl.p_kinds(p)) == Pl.p_k(p) : Nat}, +some: T.Le(1n, m), +hw: T.Le(owed, Nat.mul(m, Pl.p_k(p))), +gears: Pu.Gears(Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}, z), +le: T.Le(now, 19n), +lv1: Nat, +k1: Nat, +lv2: Nat, +k2: Nat, +w: B.Work, h: Fe.Pour2(p, parts, ts, o, g, vq, vs, m, owed, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, lv1, lv2, w)) -> Night(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, top, now, warm, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, xs, B.live_state(B.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, B.close(B.Pour{[Nat.min(lv1, 5n), Nat.min(lv2, 5n)], P.plus(k1, 0n), P.plus(k2, 0n), B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, B.tick_of(now, warm), w)}, now, False{}))), T.between(ts, T.Dial{False{}, Lw.clocks(cells)}, Lw.dial(B.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, B.close(B.Pour{[Nat.min(lv1, 5n), Nat.min(lv2, 5n)], P.plus(k1, 0n), P.plus(k2, 0n), B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, B.tick_of(now, warm), w)}, now, False{})))), M.silicon_in(B.report_of(B.close(B.Pour{[Nat.min(lv1, 5n), Nat.min(lv2, 5n)], P.plus(k1, 0n), P.plus(k2, 0n), B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, B.tick_of(now, warm), w)}, now, False{}))), lv1, lv2):
  (+h1, y1) = h
  (+h2, y2) = y1
  (+ys, y3) = y2
  (st, y4) = y3
  (ou, y5) = y4
  (fu, y6) = y5
  (ye, y7) = y6
  (di, y8) = y7
  (wo, y9) = y8
  (s1, y10) = y9
  (s2, y11) = y10
  (c1, c2) = y11
  over_open(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, fix, kc, ks, lc, ls, oc, os, vc, vs2, wc, ws, few, big, mk, some, hw, gears, lv1, k1, lv2, k2, h1, h2, ys, w, wo, s1, s2, c1, c2, le, B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, B.tick_of(now, warm), w), Tu.runs_is(Nat.mul(4n, List.length(&2, B.Part, parts)), Tu.Scene{S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Tied{h1, h2}}}, B.tick_of(now, warm), z, Sc.Eve{Ta.sum(ys, Ta.InLine{M.Coal{}, m}), Ta.sum(ys, Ta.InLine{M.Sand{}, m}), Nat.add(Ta.sum(ys, Ta.Worth{}), Nat.mul(40n, Sl.sold_of(w)))}, top}, w,
    (Mr.firm_now(p, parts, ts, o, g, vq, vs, m, owed, z, cells, now, Sp.Tied{h1, h2}, warm, fix), (ys, (st, (ou, (fuel_run(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, parts)), 1n+top, w, big, fu),
      tall_start(p, parts, ts, o, g, vq, vs, m, owed, warm, Ta.sum(ys, Ta.InLine{M.Coal{}, m}), Ta.sum(ys, Ta.InLine{M.Sand{}, m}), Nat.add(Ta.sum(ys, Ta.Worth{}), Nat.mul(40n, Sl.sold_of(w))), Ta.sum(ys, Ta.Yet{}), Ta.sum(ys, Ta.Did{}), ye, di))))))))

# ---- The tick ----

def day_as(+p: Pl.Plan, +parts: +List<B.Part>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +jc: Nat, +qc: Bool, +js: Nat, +qs: Bool, +enc: Maybe<&2, Nat>, +dic: Game.Rot, +bac: Nat, +ens: Maybe<&2, Nat>, +dis: Game.Rot, +bas: Nat, +top: Nat, +now: Nat, +warm: Bool, +ca: Bool, +n1: Nat, +p1: Nat, +l1: Nat, +d1: Nat, +sa: Bool, +n2: Nat, +p2: Nat, +l2: Nat, +d2: Nat, +xs: +List<Sp.Spot>, +cells: +List<B.Cell>, +lv1: Nat, +lv2: Nat, +a: B.After, +b: B.After, +e: {a == b : B.After},
  +h: Night(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, top, now, warm, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, xs, B.live_state(B.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, b)), T.between(ts, T.Dial{False{}, Lw.clocks(cells)}, Lw.dial(B.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, b))), M.silicon_in(B.report_of(b)), lv1, lv2)) -> Night(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, top, now, warm, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, xs, B.live_state(B.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, a)), T.between(ts, T.Dial{False{}, Lw.clocks(cells)}, Lw.dial(B.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, a))), M.silicon_in(B.report_of(a)), lv1, lv2):
  %Equal.sym(B.After, a, b, e) : Night(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, top, now, warm, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, xs, B.live_state(B.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, _)), T.between(ts, T.Dial{False{}, Lw.clocks(cells)}, Lw.dial(B.after(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, _))), M.silicon_in(B.report_of(_)), lv1, lv2)
  h

law day_is:
  for +p: Pl.Plan
  for +parts: +List<B.Part>
  for +ts: M.Timing
  for +o: U32
  for +g: U32
  for +vq: Nat
  for +vs: Nat
  for +m: Nat
  for +owed: Nat
  for +jc: Nat
  for +qc: Bool
  for +js: Nat
  for +qs: Bool
  for +enc: Maybe<&2, Nat>
  for +dic: Game.Rot
  for +bac: Nat
  for +ens: Maybe<&2, Nat>
  for +dis: Game.Rot
  for +bas: Nat
  for +z: Pu.Sizes
  for +top: Nat
  for +now: Nat
  for +warm: Bool
  for +cells: +List<B.Cell>
  for +order: +List<Nat>
  for +xs: +List<Sp.Spot>
  for +gc: Nat
  for +gs: Nat
  for +ca: Bool
  for +n1: Nat
  for +p1: Nat
  for +l1: Nat
  for +d1: Nat
  for +sa: Bool
  for +n2: Nat
  for +p2: Nat
  for +l2: Nat
  for +d2: Nat
  for +fix: Mr.Fixed(p, parts, ts, o, g, vq, vs, m, owed, z)
  for +kc: {List.get(&2, Sp.Spot, Pl.p_kinds(p), jc) == Some{Sp.Head{False{}, M.Coal{}, qc, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}
  for +ks: {List.get(&2, Sp.Spot, Pl.p_kinds(p), js) == Some{Sp.Head{False{}, M.Sand{}, qs, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}
  for +lc: M.Yes(Ti.solo(Pl.p_kinds(p), jc, M.Coal{}))
  for +ls: M.Yes(Ti.solo(Pl.p_kinds(p), js, M.Sand{}))
  for +oc: M.Yes(Pl.line_ok(Pl.p_k(p), M.Coal{}, qc))
  for +os: M.Yes(Pl.line_ok(Pl.p_k(p), M.Sand{}, qs))
  for +vc: M.Yes(Pl.every(Pl.Feeds{jc, M.Coal{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{})))
  for +vs2: M.Yes(Pl.every(Pl.Feeds{js, M.Sand{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{})))
  for +wc: M.Yes(Pl.some(Pl.Opens{jc, False{}}, Mo.outs(3n, parts, enc, B.part_at(parts, enc), dic, B.supply(bac), M.Coal{})))
  for +ws: M.Yes(Pl.some(Pl.Opens{js, False{}}, Mo.outs(3n, parts, ens, B.part_at(parts, ens), dis, B.supply(bas), M.Sand{})))
  for +few: Ni.Few(Pl.p_outs(p), Pl.p_kinds(p))
  for +big: T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, parts)))
  for +mk: {Ca.melts(Pl.p_kinds(p)) == Pl.p_k(p) : Nat}
  for +some: T.Le(1n, m)
  for +hw: T.Le(owed, Nat.mul(m, Pl.p_k(p)))
  for +gears: Pu.Gears(Sp.Rule{ts, o, g, vq, vs, m, owed, 0n, Sp.Free{}}, z)
  for +st0: Pu.Stand(S.Hall{p, parts, cells, Sp.Rule{ts, o, g, vq, vs, m, owed, now, Sp.Free{}}}, None{}, xs, B.Work{cells, Nil{}, order, 0n, False{}, False{}})
  for +ou0: Ta.Outlets(Pl.p_outs(p), xs, 0n, 0n)
  for +fu0: Pu.Fuel(Nat.mul(3n, 1n+top), 1n+top, B.Work{cells, Nil{}, order, 0n, False{}, False{}})
  for +ye0: {Ta.sum(xs, Ta.Yet{}) == Pl.p_k(p) : Nat}
  for +di0: {Ta.sum(xs, Ta.Did{}) == 0n : Nat}
  for +frc: Bool
  for +duc: Dr.Due
  for +getc: {List.get(&2, Sp.Spot, xs, jc) == Some{Sp.Head{frc, M.Coal{}, qc, duc, gc}} : Maybe<&2, Sp.Spot>}
  for +cac: Li.Calm(gc, owed, Nat.mul(m, 40n), Sp.room(qc, False{}), 0n, Dr.rear(duc))
  for +frs: Bool
  for +dus: Dr.Due
  for +gets: {List.get(&2, Sp.Spot, xs, js) == Some{Sp.Head{frs, M.Sand{}, qs, dus, gs}} : Maybe<&2, Sp.Spot>}
  for +cas: Li.Calm(gs, owed, Nat.mul(m, 20n), Sp.room(qs, False{}), 0n, Dr.rear(dus))
  for +v1: Arr.Covered(gc, Nat.mul(m, 40n), 1n+p1, Nat.add(Nat.mul(l1, 1n+p1), d1))
  for +u1: T.Le(Nat.mul(owed, 1n+p1), Nat.mul(Nat.mul(m, 40n), n1))
  for +w1: T.Le(d1, p1)
  for +v2: Arr.Covered(gs, Nat.mul(m, 20n), 1n+p2, Nat.add(Nat.mul(l2, 1n+p2), d2))
  for +u2: T.Le(Nat.mul(owed, 1n+p2), Nat.mul(Nat.mul(m, 20n), n2))
  for +w2: T.Le(d2, p2)
  for +clock: Nat
  for +en: {B.later(clock) == now : Nat}
  for +le: T.Le(now, 19n)
  for +low1: T.Le(Dt.debt(In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), n1, p1, ca, d1), p1)
  for +low2: T.Le(Dt.debt(In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), n2, p2, sa, d2), p2)
  Night(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, top, now, warm, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, xs, B.live_state(B.step(B.Live{B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}})), T.between(ts, Lw.dial(B.Live{B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}}), Lw.dial(B.step(B.Live{B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}}))), B.silicon(B.Live{B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}}), In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})))

def day_is(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, fix, kc, ks, lc, ls, oc, os, vc, vs2, wc, ws, few, big, mk, some, hw, gears, st0, ou0, fu0, ye0, di0, frc, duc, getc, cac, frs, dus, gets, cas, v1, u1, w1, v2, u2, w2, clock, en, le, low1, low2):
  day_as(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, top, now, warm, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, xs, cells, In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), B.tick(B.Plant{parts, [B.Feed{enc, dic, bac, M.Coal{}, R.Rate{M.ones(ca), 0n}}, B.Feed{ens, dis, bas, M.Sand{}, R.Rate{M.ones(sa), 0n}}]}, B.State{cells, order, [l1, l2], clock, warm, False{}}), B.close(B.Pour{[Nat.min(In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), 5n), Nat.min(In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), 5n)], P.plus(count_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), 0n), P.plus(count_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), 0n), B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, B.tick_of(now, warm), Fe.work_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})))}, now, False{}),
    split_is(p, parts, ts, o, g, vq, vs, m, owed, enc, dic, bac, ens, dis, bas, clock, now, en, warm, cells, order, ca, l1, sa, l2),
    day_run(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, fix, kc, ks, lc, ls, oc, os, vc, vs2, wc, ws, few, big, mk, some, hw, gears, le, In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), count_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})), In.rest_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), count_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), Fe.work_of(B.fill.go(6n, parts, B.tick_of(now, warm), ens, dis, bas, 1n, M.Sand{}, B.Fill{Nat.add(M.ones(sa), l2), 0n, Fe.work_of(B.fill.go(6n, parts, B.tick_of(now, warm), enc, dic, bac, 1n, M.Coal{}, B.Fill{Nat.add(M.ones(ca), l1), 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))})), Fe.pour_is(p, parts, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, enc, dic, bac, ens, dis, bas, z, top, now, warm, cells, order, xs, gc, gs, ca, n1, p1, l1, d1, sa, n2, p2, l2, d2, fix, kc, ks, lc, ls, oc, os, vc, vs2, wc, ws, few, big, mk, some, hw, gears, st0, ou0, fu0, ye0, di0, frc, duc, getc, cac, frs, dus, gets, cas, v1, u1, w1, v2, u2, w2, low1, low2)))
