import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Machine.bend as M
import ./Timing.bend as T
import ./Rate.bend as R
import ./KilnTrioLoop.bend as Lp
import ./KilnTrioOven.bend as Kn
import ./KilnTrioLine.bend as Ln
import ./KilnTrioOrder.bend as Od
import ./KilnTrioBelt.bend as Bt
import ./KilnPairFeed.bend as Fe
import ./KilnPairOven.bend as Ov1
import ./KilnPairTick.bend as Tk1
import ./KilnTrio.bend as Tr
import ./TwoRuns.bend as Two
import ./KilnClock.bend as K
import ./AnySupply.bend as S

# From tick to tick in the 6x3 with three kilns, for any arrivals of lead and sand that keep
# the guarantee: tick_ok. What the kilns owe is made, or held as items, but for a constant.
# Written by explore/metaglass/three/tick3.py.


# ---- The clock ----

def fires_zero(c: Nat) -> Kn.Zero(Tk1.fires(c), Tk1.until(B.later(c))):
  match c:
    case 0n:
      Unit{}
    case 1n:
      Unit{}
    case 2n:
      Unit{}
    case 3n:
      Unit{}
    case 4n:
      {==}
    case 5n:
      Unit{}
    case 6n:
      Unit{}
    case 7n:
      Unit{}
    case 8n:
      Unit{}
    case 9n:
      {==}
    case 10n:
      Unit{}
    case 11n:
      Unit{}
    case 12n:
      Unit{}
    case 13n:
      Unit{}
    case 14n:
      {==}
    case 15n:
      Unit{}
    case 16n:
      Unit{}
    case 17n:
      Unit{}
    case 18n:
      Unit{}
    case 19n+(+c):
      {==}

# ---- The feeds, for any arrivals ----

# b: whether an item comes. w, o: what waits and what is owed before. As in KilnPairFeed.
def feed_any(+m: Nat, +l: Nat, +n: Nat, +p: Nat, +b: Bool, +o: Nat, +w: Nat, +s: Nat, +c: Nat, +lo: U32, +k: Nat, +bb: Two.Pos, +i: Nat, +todo: +List<Nat>, +g: Nat, +e: Nat, +hn: T.Le(n, p), +calm: Fe.Calm(p, w, o), +hl: T.Le(l, Nat.mul(3n, m)),
  +ok: T.Le(Fe.due_of(Fe.lev(Two.mfill(k, U32.is_le(M.gap(), lo), M.ones(b), 1n, w, bb, i, todo)), n, p, b, o), p), +use: T.Le(Nat.mul(l, 1n+p), Nat.mul(Nat.mul(30n, m), n)), +hc: T.Le(Nat.mul(g, 1n+p), Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+p, w), o))),
  +hb: Two.Belt_f(e, bb, lo), +he: Two.Ends(bb, lo), +hg: T.Le(g, Nat.mul(150n, m)), +kk: Ln.K_k(m, l, Ln.held_k(Nat.add(s, Two.size(bb)), c), g, Two.len_f(e, bb), 6n, 1n), +pk: Fe.Pick(n, p, b, o, w)) ->
    Ln.Fed_k(m, l, 1n+p, s, c, lo, Ln.stock_k(m, Nat.add(s, Two.size(bb)), c, g), Fe.scaled(n, p, b, o, Two.mfill(k, U32.is_le(M.gap(), lo), M.ones(b), 1n, w, bb, i, todo))):
  (+num, +p1) = pk
  (+more, +sm) = p1
  +f = {Two.mfill(k, U32.is_le(M.gap(), lo), M.ones(b), 1n, w, bb, i, todo) : Two.Fd}
  +hy = {Fe.low_owed(Nat.is_le(5n, Fe.lev(f)), b, n, p, o, w, Fe.lev(f), {==}, hn, calm, Fe.lev_fill(k, U32.is_le(M.gap(), lo), M.ones(b), w, bb, i, todo), ok) : T.Le(S.owed(False{}, R.Rate{n, p}, b, o), p)}
  %Fe.fill_scaled(k, U32.is_le(M.gap(), lo), num, n, p, b, o, w, bb, i, todo, hy, sm) : Ln.Fed_k(m, l, 1n+p, s, c, lo, Ln.stock_k(m, Nat.add(s, Two.size(bb)), c, g), _)
  Ln.feed_k(m, l, num, 1n+p, s, c, lo, k, Nat.add(Nat.mul(1n+p, w), o), bb, i, todo, g, e, 6n, {==}, hl,
    A.le_trans(Nat.mul(l, 1n+p), Nat.mul(Nat.mul(30n, m), n), Nat.mul(Nat.mul(30n, m), num), use, Two.mul_up(Nat.mul(30n, m), n, num, more)), hc, hb, he, hg, kk)

# The feeds and the update order.
def Fedo8(+b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b9: Two.Pos, +n9: Nat, f: Two.Fd) -> Data:
  match f:
    case Two.Fd{level, count, +b8, +n8, +todo}:
      Od.Ord(1n, 56n, b3, n3, b4, n4, b8, n8, b9, n9, Nil{}, todo)

def fedo8_round(cond: Bool, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b9: Two.Pos, +n9: Nat, +v: Nat, +unit: Nat, +count: Nat, +b8: Two.Pos, +n8: Nat, +todo: +List<Nat>, +h: Fedo8(b3, n3, b4, n4, b9, n9, Two.Fd{v, count, b8, n8, todo})) -> Fedo8(b3, n3, b4, n4, b9, n9, Two.mfed(cond, 8n, v, unit, count, b8, n8, todo)):
  match cond:
    case True{}:
      Od.ord_in8(b8, n8, b3, n3, b4, n4, b9, n9, todo, Two.pushed(b8, 0), h)
    case False{}:
      h

def fedo8_go(r: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b9: Two.Pos, +n9: Nat, +open: Bool, +unit: Nat, f: Two.Fd, +h: Fedo8(b3, n3, b4, n4, b9, n9, f)) -> Fedo8(b3, n3, b4, n4, b9, n9, Two.mfill.go(r, 8n, open, unit, f)):
  match r f:
    case 0n f:
      h
    case 1n+(+p) Two.Fd{+v, +count, +b, +n, +todo}:
      fedo8_go(p, b3, n3, b4, n4, b9, n9, open, unit, Two.mfed(Nat.is_le(unit, v) && Two.can(open, b), 8n, v, unit, count, b, n, todo), fedo8_round(Nat.is_le(unit, v) && Two.can(open, b), b3, n3, b4, n4, b9, n9, v, unit, count, b, n, todo, h))

def fedo8_cap(+b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b9: Two.Pos, +n9: Nat, +unit: Nat, f: Two.Fd, +h: Fedo8(b3, n3, b4, n4, b9, n9, f)) -> Fedo8(b3, n3, b4, n4, b9, n9, Two.mcap(unit, f)):
  match f:
    case Two.Fd{+v, +count, +b, +n, +todo}:
      h

def fedo8_ok(+b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b9: Two.Pos, +n9: Nat, +open: Bool, +num: Nat, +unit: Nat, +v: Nat, +b8: Two.Pos, +n8: Nat, +todo: +List<Nat>, +h: Od.Ord(1n, 56n, b3, n3, b4, n4, b8, n8, b9, n9, Nil{}, todo)) -> Fedo8(b3, n3, b4, n4, b9, n9, Two.mfill(8n, open, num, unit, v, b8, n8, todo)):
  fedo8_cap(b3, n3, b4, n4, b9, n9, unit, Two.mfill.go(6n, 8n, open, unit, Two.Fd{Nat.add(num, v), 0n, b8, n8, todo}), fedo8_go(6n, b3, n3, b4, n4, b9, n9, open, unit, Two.Fd{Nat.add(num, v), 0n, b8, n8, todo}, h))

# The feeds and the update order.
def Fedo9(+b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, f: Two.Fd) -> Data:
  match f:
    case Two.Fd{level, count, +b9, +n9, +todo}:
      Od.Ord(1n, 56n, b3, n3, b4, n4, b8, n8, b9, n9, Nil{}, todo)

def fedo9_round(cond: Bool, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +v: Nat, +unit: Nat, +count: Nat, +b9: Two.Pos, +n9: Nat, +todo: +List<Nat>, +h: Fedo9(b3, n3, b4, n4, b8, n8, Two.Fd{v, count, b9, n9, todo})) -> Fedo9(b3, n3, b4, n4, b8, n8, Two.mfed(cond, 9n, v, unit, count, b9, n9, todo)):
  match cond:
    case True{}:
      Od.ord_in9(b9, n9, b3, n3, b4, n4, b8, n8, todo, Two.pushed(b9, 0), h)
    case False{}:
      h

def fedo9_go(r: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +open: Bool, +unit: Nat, f: Two.Fd, +h: Fedo9(b3, n3, b4, n4, b8, n8, f)) -> Fedo9(b3, n3, b4, n4, b8, n8, Two.mfill.go(r, 9n, open, unit, f)):
  match r f:
    case 0n f:
      h
    case 1n+(+p) Two.Fd{+v, +count, +b, +n, +todo}:
      fedo9_go(p, b3, n3, b4, n4, b8, n8, open, unit, Two.mfed(Nat.is_le(unit, v) && Two.can(open, b), 9n, v, unit, count, b, n, todo), fedo9_round(Nat.is_le(unit, v) && Two.can(open, b), b3, n3, b4, n4, b8, n8, v, unit, count, b, n, todo, h))

def fedo9_cap(+b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +unit: Nat, f: Two.Fd, +h: Fedo9(b3, n3, b4, n4, b8, n8, f)) -> Fedo9(b3, n3, b4, n4, b8, n8, Two.mcap(unit, f)):
  match f:
    case Two.Fd{+v, +count, +b, +n, +todo}:
      h

def fedo9_ok(+b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +open: Bool, +num: Nat, +unit: Nat, +v: Nat, +b9: Two.Pos, +n9: Nat, +todo: +List<Nat>, +h: Od.Ord(1n, 56n, b3, n3, b4, n4, b8, n8, b9, n9, Nil{}, todo)) -> Fedo9(b3, n3, b4, n4, b8, n8, Two.mfill(9n, open, num, unit, v, b9, n9, todo)):
  fedo9_cap(b3, n3, b4, n4, b8, n8, unit, Two.mfill.go(6n, 9n, open, unit, Two.Fd{Nat.add(num, v), 0n, b9, n9, todo}), fedo9_go(6n, b3, n3, b4, n4, b8, n8, open, unit, Two.Fd{Nat.add(num, v), 0n, b9, n9, todo}, h))

# ---- Between two ticks ----

# All they owe so far is made, or held as items (x: with all the metaglass), or credit of the feed.
def Ledger(+m: Nat, +dm: Nat, +x: Nat, +g: Nat) -> Data:
  T.Le(dm, Nat.add(Nat.mul(m, Nat.mul(30n, x)), g))

# A supply line. v: items that wait at the inlet; o: what it owes, in 1 / (1 + p) of an item.
def Store(+m: Nat, +l: Nat, +p: Nat, +o: Nat, +v: Nat, +g: Nat, +k: Tr.Pot, +b: Two.Pos, +lo: U32, +e: Nat, +c: Nat) -> Data:
  M.Both(Ln.Fits(k), M.Both(T.Le(Nat.mul(g, 1n+p), Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+p, v), o))), M.Both(T.Le(g, Nat.mul(150n, m)), M.Both(Two.Belt_f(e, b, lo), M.Both(Two.Ends(b, lo),
    Ln.K_k(m, l, Ln.held_k(Nat.add(Ln.stock(k), Two.size(b)), c), g, Two.len_f(e, b), 6n, 1n))))))

# dm / m: the ticks of work owed so far. da, db: an inlet guarantees a multiple of 1 / (1 + da) of an
# item a tick, and it owes oa of these parts. s0: the metaglass delivered so far. c1 to gs: see Loop.
def State(+t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +da: Nat, +db: Nat, +oa: Nat, +ob: Nat, +s0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ec: Nat, +es: Nat, +gc: Nat, +gs: Nat, u: Tr.U) -> Data:
  match u:
    case Tr.U{Tr.Z{Tr.Pot{+a1, +a2, +a3, +fl}, Tr.Pot{+s1, +s2, +s3, +fs}, Tr.Bl{+b8, +lo8, +n8}, Tr.Bl{+b9, +lo9, +n9}, Tr.Kl{+m1, +p1, +t1}, Tr.Kl{+m2, +p2, +t2}, Tr.Kl{+m3, +p3, +t3}, Tr.Bl{+b3, +lo3, +n3}, Tr.Bl{+b4, +lo4, +n4}, +n10, +n11}, +order, +v1, +v2, +clock, +warm, +fault}:
      M.Both(K.Clk(t, c1, p1), M.Both(K.Clk(t, c2, p2), M.Both(K.Clk(t, c3, p3), M.Both(Fe.Calm(da, v1, oa), M.Both(Fe.Calm(db, v2, ob), M.Both(Store(m, l, da, oa, v1, gc, Tr.Pot{a1, a2, a3, fl}, b8, lo8, ec, Nat.add(c1, Nat.add(c2, c3))), M.Both(Store(m, l, db, ob, v2, gs, Tr.Pot{s1, s2, s3, fs}, b9, lo9, es, Nat.add(c1, Nat.add(c2, c3))), M.Both(Ledger(m, dm, Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(s0, Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), gc), M.Both(Ledger(m, dm, Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9)), Nat.add(s0, Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), gs), M.Both(Either<&2, &2, M.Yes(warm), T.Le(Nat.add(Nat.add(a1, a2), a3), 0n)>, M.Both(Two.Far_o(ta, b3, lo3), M.Both(Kn.Reach_a(ta, 0n, Tk1.until(B.later(clock)), ka), M.Both(Kn.Room_a(Tk1.until(B.later(clock)), Nat.add(ka, Nat.mul(3n, m1)), c1), M.Both(Bt.Far_s(tb, b4, lo4), M.Both(Kn.Reach_b(tb, 0n, Tk1.until(B.later(clock)), kb), M.Both(Kn.Room_b(Tk1.until(B.later(clock)), Nat.add(kb, Nat.mul(2n, Nat.add(m2, m3))), c2, c3), M.Both(Ov1.Owe(m, dm, Nat.add(c1, Nat.add(c2, c3)), Nat.add(Nat.mul(30n, Nat.add(s0, Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), 927n)), M.Both({fault == False{} : Bool}, Od.Ord(1n, 56n, b3, n3, b4, n4, b8, n8, b9, n9, Nil{}, order)))))))))))))))))))

# After a tick. ga, gb: the guarantees; ba, bb: whether an item came.
def Ticked(+t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +s0: Nat, r: Tr.Tk) -> Data:
  match r:
    case Tr.Tk{Tr.U{+z, +order, +v1, +v2, +clock, +warm, +fault}, +sold}:
      Sigma<&2, &2, Nat, +c1 => Sigma<&2, &2, Nat, +c2 => Sigma<&2, &2, Nat, +c3 => Sigma<&2, &2, Nat, +ta => Sigma<&2, &2, Nat, +ka => Sigma<&2, &2, Nat, +tb => Sigma<&2, &2, Nat, +kb => Sigma<&2, &2, Nat, +ec => Sigma<&2, &2, Nat, +es => Sigma<&2, &2, Nat, +gc => Sigma<&2, &2, Nat, +gs => State(t, m, l, Nat.add(l, dm), da, db, Fe.due_of(v1, ga, da, ba, oa), Fe.due_of(v2, gb, db, bb, ob), Nat.add(sold, s0), c1, c2, c3, ta, ka, tb, kb, ec, es, gc, gs, Tr.U{z, order, v1, v2, clock, warm, fault})>>>>>>>>>>>

# One more tick is owed: l / m, at most 3.
def owe_add(+m: Nat, +l: Nat, +u: Nat, +a: Nat, +b: Nat, +a1: Nat, +b1: Nat, +hl: T.Le(l, Nat.mul(3n, m)), +le: T.Le(Nat.add(3n, Nat.add(a1, b)), Nat.add(b1, a)), +h: Ov1.Owe(m, u, a, b)) -> Ov1.Owe(m, Nat.add(l, u), a1, b1):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{4n}}, T.V{5n}}, T.Claim{T.V{5n}, T.Plus{T.V{3n}, T.V{4n}}}], [l, u, Nat.mul(m, a1), Nat.mul(m, b1), Nat.mul(m, a), Nat.mul(m, Nat.add(b1, a))], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}, T.Claim{T.Plus{T.V{2n}, T.V{6n}}, T.V{5n}}, T.Claim{T.V{7n}, T.V{4n}}], [l, u, Nat.mul(m, a1), Nat.mul(m, a), Nat.mul(m, Nat.add(b1, a)), Nat.mul(m, Nat.add(a1, b)), Nat.mul(m, b), Nat.mul(m, Nat.add(3n, Nat.add(a1, b)))], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}, [T.Claim{T.V{0n}, T.V{6n}}, T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{4n}}, T.Claim{T.Plus{T.V{6n}, T.V{3n}}, T.V{5n}}], [l, u, Nat.mul(m, a), Nat.mul(m, Nat.add(a1, b)), Nat.mul(m, b), Nat.mul(m, Nat.add(3n, Nat.add(a1, b))), Nat.mul(m, 3n)], (A.le_trans(l, Nat.mul(3n, m), Nat.mul(m, 3n), hl, Two.same_l(Nat.mul(3n, m), Nat.mul(m, 3n), Two.swap_mul(3n, m))), (h, (Two.same_r(Nat.mul(m, Nat.add(3n, Nat.add(a1, b))), Nat.add(Nat.mul(m, 3n), Nat.mul(m, Nat.add(a1, b))), Two.split_mul(m, 3n, Nat.add(a1, b))), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(l, u), Nat.mul(m, a)), Nat.mul(m, Nat.add(a1, b))), Nat.add(Nat.mul(m, b), Nat.mul(m, Nat.add(3n, Nat.add(a1, b)))))}, (Two.same_r(Nat.mul(m, Nat.add(a1, b)), Nat.add(Nat.mul(m, a1), Nat.mul(m, b)), Two.split_mul(m, a1, b)), (Two.mul_up(m, Nat.add(3n, Nat.add(a1, b)), Nat.add(b1, a), le), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(l, u), Nat.mul(m, a1)), Nat.mul(m, a)), Nat.mul(m, Nat.add(b1, a)))}, (Two.same_l(Nat.mul(m, Nat.add(b1, a)), Nat.add(Nat.mul(m, b1), Nat.mul(m, a)), Two.split_mul(m, b1, a)), Unit{})), {==})

# The feeds keep the ledger. n, n1: items of the line before and after; hh: all the metaglass.
def ledger_fed(+m: Nat, +l: Nat, +u: Nat, +n: Nat, +n1: Nat, +hh: Nat, +c: Nat, +g: Nat, +g1: Nat, +hl: T.Le(l, Nat.mul(3n, m)), +old: Ledger(m, u, Nat.add(n, hh), g), +debt: Ov1.Owe(m, u, c, Nat.add(Nat.mul(30n, hh), 927n)),
  kp: Ln.Kept_k(m, l, Ln.stock_k(m, n, c, g), Ln.held_k(n1, c), g1, 0n)) -> Ledger(m, Nat.add(l, u), Nat.add(n1, hh), g1):
  match kp:
    case Inl{+a}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.Plus{T.V{3n}, T.V{5n}}}, T.Claim{T.V{5n}, T.V{6n}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.V{4n}}}], [l, u, Nat.mul(m, Nat.mul(30n, Nat.add(n1, hh))), g1, Nat.mul(m, Ln.held_k(n, c)), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(n, hh)), Nat.add(Ln.held_k(n1, c), 0n))), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(n1, hh)), Ln.held_k(n, c)))], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.V{1n}, T.Plus{T.V{5n}, T.V{6n}}}, T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{6n}}, T.V{0n}}, T.Plus{T.V{7n}, T.V{3n}}}, T.Claim{T.Plus{T.V{5n}, T.V{7n}}, T.V{4n}}], [l, u, Nat.mul(m, Ln.held_k(n, c)), g1, Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(n, hh)), Nat.add(Ln.held_k(n1, c), 0n))), Nat.mul(m, Nat.mul(30n, Nat.add(n, hh))), g, Nat.mul(m, Nat.add(Ln.held_k(n1, c), 0n))], (old, (a, (Two.same_r(Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(n, hh)), Nat.add(Ln.held_k(n1, c), 0n))), Nat.add(Nat.mul(m, Nat.mul(30n, Nat.add(n, hh))), Nat.mul(m, Nat.add(Ln.held_k(n1, c), 0n))), Two.split_mul(m, Nat.mul(30n, Nat.add(n, hh)), Nat.add(Ln.held_k(n1, c), 0n))), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(l, u), Nat.mul(m, Ln.held_k(n, c))), Nat.add(g1, Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(n, hh)), Nat.add(Ln.held_k(n1, c), 0n)))))}, (Two.mul_up(m, Nat.add(Nat.mul(30n, Nat.add(n, hh)), Nat.add(Ln.held_k(n1, c), 0n)), Nat.add(Nat.mul(30n, Nat.add(n1, hh)), Ln.held_k(n, c)), T.lin(T.Claim{T.Plus{T.Times{30n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.Plus{T.Times{30n, T.V{2n}}, T.V{3n}}, T.K{0n}}}, T.Plus{T.Times{30n, T.Plus{T.V{2n}, T.V{1n}}}, T.Plus{T.Times{30n, T.V{0n}}, T.V{3n}}}}, [], [n, hh, n1, c], Unit{}, {==})), (Two.same_l(Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(n1, hh)), Ln.held_k(n, c))), Nat.add(Nat.mul(m, Nat.mul(30n, Nat.add(n1, hh))), Nat.mul(m, Ln.held_k(n, c))), Two.split_mul(m, Nat.mul(30n, Nat.add(n1, hh)), Ln.held_k(n, c))), Unit{}))), {==})
    case Inr{+a}:
      +d1 = {owe_add(m, l, u, c, Nat.add(Nat.mul(30n, hh), 927n), c, Nat.add(Nat.mul(30n, hh), 934n), hl, T.lin(T.Claim{T.Plus{T.K{3n}, T.Plus{T.V{0n}, T.Plus{T.Times{30n, T.V{1n}}, T.K{927n}}}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.K{934n}}, T.V{0n}}}, [], [c, hh], Unit{}, {==}), debt) : Ov1.Owe(m, Nat.add(l, u), c, Nat.add(Nat.mul(30n, hh), 934n))}
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{5n}}}, T.Claim{T.V{5n}, T.Plus{T.V{3n}, T.V{4n}}}], [Nat.add(l, u), Nat.mul(m, Nat.mul(30n, Nat.add(n1, hh))), g1, Nat.mul(m, 934n), Nat.mul(m, c), Nat.mul(m, Nat.add(934n, c))], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{4n}, T.V{6n}}}, T.Claim{T.V{6n}, T.V{7n}}, T.Claim{T.V{7n}, T.Plus{T.V{3n}, T.V{5n}}}], [Nat.add(l, u), Nat.mul(m, 934n), Nat.mul(m, c), Nat.mul(m, Nat.mul(30n, Nat.add(n1, hh))), g1, Nat.mul(m, Nat.add(934n, c)), Nat.mul(m, Nat.add(Nat.add(Nat.mul(30n, hh), 934n), Nat.add(Ln.held_k(n1, c), 0n))), Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(n1, hh)), Nat.add(934n, c)))], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.V{1n}, T.Plus{T.V{5n}, T.V{3n}}}, T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{6n}}, T.Claim{T.Plus{T.V{6n}, T.V{5n}}, T.V{4n}}], [Nat.add(l, u), Nat.mul(m, 934n), Nat.mul(m, c), g1, Nat.mul(m, Nat.add(Nat.add(Nat.mul(30n, hh), 934n), Nat.add(Ln.held_k(n1, c), 0n))), Nat.mul(m, Nat.add(Ln.held_k(n1, c), 0n)), Nat.mul(m, Nat.add(Nat.mul(30n, hh), 934n))], (a, (d1, (Two.same_r(Nat.mul(m, Nat.add(Nat.add(Nat.mul(30n, hh), 934n), Nat.add(Ln.held_k(n1, c), 0n))), Nat.add(Nat.mul(m, Nat.add(Nat.mul(30n, hh), 934n)), Nat.mul(m, Nat.add(Ln.held_k(n1, c), 0n))), Two.split_mul(m, Nat.add(Nat.mul(30n, hh), 934n), Nat.add(Ln.held_k(n1, c), 0n))), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(l, u), Nat.mul(m, 934n)), Nat.mul(m, c)), Nat.add(g1, Nat.mul(m, Nat.add(Nat.add(Nat.mul(30n, hh), 934n), Nat.add(Ln.held_k(n1, c), 0n)))))}, (Two.mul_up(m, Nat.add(Nat.add(Nat.mul(30n, hh), 934n), Nat.add(Ln.held_k(n1, c), 0n)), Nat.add(Nat.mul(30n, Nat.add(n1, hh)), Nat.add(934n, c)), T.lin(T.Claim{T.Plus{T.Plus{T.Times{30n, T.V{0n}}, T.K{934n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.V{2n}}, T.K{0n}}}, T.Plus{T.Times{30n, T.Plus{T.V{1n}, T.V{0n}}}, T.Plus{T.K{934n}, T.V{2n}}}}, [], [hh, n1, c], Unit{}, {==})), (Two.same_l(Nat.mul(m, Nat.add(Nat.mul(30n, Nat.add(n1, hh)), Nat.add(934n, c))), Nat.add(Nat.mul(m, Nat.mul(30n, Nat.add(n1, hh))), Nat.mul(m, Nat.add(934n, c))), Two.split_mul(m, Nat.mul(30n, Nat.add(n1, hh)), Nat.add(934n, c))), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(l, u), Nat.mul(m, 934n)), Nat.mul(m, c)), Nat.add(Nat.add(Nat.mul(m, Nat.mul(30n, Nat.add(n1, hh))), g1), Nat.mul(m, Nat.add(934n, c))))}, (Two.same_l(Nat.mul(m, Nat.add(934n, c)), Nat.add(Nat.mul(m, 934n), Nat.mul(m, c)), Two.split_mul(m, 934n, c)), Unit{})), {==})

def ledger_on(+m: Nat, +u: Nat, +x: Nat, +x1: Nat, +g: Nat, +le: T.Le(x, x1), +h: Ledger(m, u, x, g)) -> Ledger(m, u, x1, g):
  A.le_trans(u, Nat.add(Nat.mul(m, Nat.mul(30n, x)), g), Nat.add(Nat.mul(m, Nat.mul(30n, x1)), g), h, A.add_le_add_r(Nat.mul(m, Nat.mul(30n, x)), Nat.mul(m, Nat.mul(30n, x1)), g, Two.mul_up(m, Nat.mul(30n, x), Nat.mul(30n, x1), Two.mul_up(30n, x, x1, le))))

def seen_most(+x: Nat, +h: Two.Same(Nat.add(0n, x), 1n)) -> T.Le(x, 1n):
  Two.same_l(Nat.add(0n, x), 1n, h)

def k_seen(d: Nat, +m: Nat, +l: Nat, +h: Nat, +h1: Nat, +g: Nat, +n: Nat, +le: T.Le(h, Nat.add(h1, 6n)), +a: T.Le(1n, d), +b: T.Le(d, 1n), +kk: Ln.K_k(m, l, h, g, n, 0n, d)) -> Ln.K_k(m, l, h1, g, n, 6n, 1n):
  match d:
    case 0n:
      Two.is_clash(Ln.K_k(m, l, h1, g, n, 6n, 1n), a)
    case 1n:
      Ln.K_more_k(m, l, h, h1, g, n, 0n, 6n, 1n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.K{6n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{6n}}}], [h, h1], (le, Unit{}), {==}), kk)
    case 2n+d:
      Two.is_clash(Ln.K_k(m, l, h1, g, n, 6n, 1n), b)

# h: what the feeds left, in ticks of work: that of the items, and c0.
def store_ok(+m: Nat, +l: Nat, +p: Nat, +o: Nat, +v: Nat, +h: Nat, +j: Nat, +g: Nat, +k: Tr.Pot, +b: Two.Pos, +n: Nat, +lo: U32, +e: Nat, +r: Nat, +d: Nat, +c: Nat, +w: Nat, +c0: Nat, +w6: T.Le(w, 6n),
  +cr: T.Le(Nat.mul(g, 1n+p), Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+p, v), o))), +top: T.Le(g, Nat.mul(150n, m)), +hj: T.Le(h, Nat.add(Nat.mul(30n, j), c0)),
  +kp: Two.Same(Nat.add(Nat.mul(30n, r), c0), Nat.add(w, c)), +sl: Two.Slot(b, n, 0n, d), +ln: Ln.Line(m, l, h, j, g, k, b, lo, e, r, d)) -> Store(m, l, p, o, v, g, k, b, lo, e, c):
  (+kp1, +kp2) = kp
  match sl:
    case Inl{(+a, +s)}:
      (+fit, +l1) = ln
      (+hb, +l2) = l1
      (+he, +l3) = l2
      (+kk, +js) = l3
      (+j1, +j2) = js
      (fit, (cr, (top, (hb, (Two.ends_seen.of(d, b, lo, Two.same_r(Nat.add(0n, d), 1n, s), he), k_seen(d, m, l, h, Ln.held_k(Nat.add(Ln.stock(k), Two.size(b)), c), g, Two.len_f(e, b),
        T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.V{2n}}, T.K{6n}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.V{3n}}, T.Times{30n, T.V{4n}}}}, T.Claim{T.Plus{T.Times{30n, T.V{4n}}, T.V{3n}}, T.Plus{T.V{5n}, T.V{2n}}}, T.Claim{T.V{5n}, T.K{6n}}], [h, Nat.add(Ln.stock(k), Two.size(b)), c, c0, r, w], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.V{2n}}, T.Times{30n, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{28n, T.V{1n}}, T.Times{2n, T.V{4n}}}, T.V{2n}}, T.Times{28n, T.V{3n}}}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.V{3n}}}], [h, Nat.add(Ln.stock(k), Two.size(b)), c0, r, j], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{28n, T.V{1n}}, T.Times{2n, T.V{2n}}}, T.V{3n}}, T.Times{28n, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{26n, T.V{1n}}, T.Times{4n, T.V{2n}}}, T.V{3n}}, T.Times{26n, T.V{4n}}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}], [h, Nat.add(Ln.stock(k), Two.size(b)), j, c0, r], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{26n, T.V{1n}}, T.Times{4n, T.V{2n}}}, T.V{3n}}, T.Times{26n, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{24n, T.V{1n}}, T.Times{6n, T.V{2n}}}, T.V{3n}}, T.Times{24n, T.V{4n}}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}], [h, Nat.add(Ln.stock(k), Two.size(b)), j, c0, r], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{24n, T.V{1n}}, T.Times{6n, T.V{2n}}}, T.V{3n}}, T.Times{24n, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{22n, T.V{1n}}, T.Times{8n, T.V{2n}}}, T.V{3n}}, T.Times{22n, T.V{4n}}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}], [h, Nat.add(Ln.stock(k), Two.size(b)), j, c0, r], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{22n, T.V{1n}}, T.Times{8n, T.V{2n}}}, T.V{3n}}, T.Times{22n, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{1n}}, T.Times{10n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}], [h, Nat.add(Ln.stock(k), Two.size(b)), j, c0, r], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{1n}}, T.Times{10n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{18n, T.V{1n}}, T.Times{12n, T.V{2n}}}, T.V{3n}}, T.Times{18n, T.V{4n}}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}], [h, Nat.add(Ln.stock(k), Two.size(b)), j, c0, r], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{18n, T.V{1n}}, T.Times{12n, T.V{2n}}}, T.V{3n}}, T.Times{18n, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{16n, T.V{1n}}, T.Times{14n, T.V{2n}}}, T.V{3n}}, T.Times{16n, T.V{4n}}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}], [h, Nat.add(Ln.stock(k), Two.size(b)), j, c0, r], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{16n, T.V{1n}}, T.Times{14n, T.V{2n}}}, T.V{3n}}, T.Times{16n, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{14n, T.V{1n}}, T.Times{16n, T.V{2n}}}, T.V{3n}}, T.Times{14n, T.V{4n}}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}], [h, Nat.add(Ln.stock(k), Two.size(b)), j, c0, r], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{14n, T.V{1n}}, T.Times{16n, T.V{2n}}}, T.V{3n}}, T.Times{14n, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{12n, T.V{1n}}, T.Times{18n, T.V{2n}}}, T.V{3n}}, T.Times{12n, T.V{4n}}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}], [h, Nat.add(Ln.stock(k), Two.size(b)), j, c0, r], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{12n, T.V{1n}}, T.Times{18n, T.V{2n}}}, T.V{3n}}, T.Times{12n, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{10n, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{10n, T.V{4n}}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}], [h, Nat.add(Ln.stock(k), Two.size(b)), j, c0, r], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{10n, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{10n, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{8n, T.V{1n}}, T.Times{22n, T.V{2n}}}, T.V{3n}}, T.Times{8n, T.V{4n}}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}], [h, Nat.add(Ln.stock(k), Two.size(b)), j, c0, r], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{8n, T.V{1n}}, T.Times{22n, T.V{2n}}}, T.V{3n}}, T.Times{8n, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{6n, T.V{1n}}, T.Times{24n, T.V{2n}}}, T.V{3n}}, T.Times{6n, T.V{4n}}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}], [h, Nat.add(Ln.stock(k), Two.size(b)), j, c0, r], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{6n, T.V{1n}}, T.Times{24n, T.V{2n}}}, T.V{3n}}, T.Times{6n, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{4n, T.V{1n}}, T.Times{26n, T.V{2n}}}, T.V{3n}}, T.Times{4n, T.V{4n}}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}], [h, Nat.add(Ln.stock(k), Two.size(b)), j, c0, r], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{4n, T.V{1n}}, T.Times{26n, T.V{2n}}}, T.V{3n}}, T.Times{4n, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{2n, T.V{1n}}, T.Times{28n, T.V{2n}}}, T.V{3n}}, T.Times{2n, T.V{4n}}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}], [h, Nat.add(Ln.stock(k), Two.size(b)), j, c0, r], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Times{2n, T.V{1n}}, T.Times{28n, T.V{2n}}}, T.V{3n}}, T.Times{2n, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{30n, T.V{2n}}, T.V{3n}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{4n}}}], [h, Nat.add(Ln.stock(k), Two.size(b)), j, c0, r], (hj, (j2, (j2, Unit{}))), {==}) : T.Le(h, Nat.add(Nat.add(Nat.add(Nat.mul(2n, Nat.add(Ln.stock(k), Two.size(b))), Nat.mul(28n, j)), c0), Nat.mul(2n, r)))}, (j2, (j2, Unit{}))), {==}) : T.Le(h, Nat.add(Nat.add(Nat.add(Nat.mul(4n, Nat.add(Ln.stock(k), Two.size(b))), Nat.mul(26n, j)), c0), Nat.mul(4n, r)))}, (j2, (j2, Unit{}))), {==}) : T.Le(h, Nat.add(Nat.add(Nat.add(Nat.mul(6n, Nat.add(Ln.stock(k), Two.size(b))), Nat.mul(24n, j)), c0), Nat.mul(6n, r)))}, (j2, (j2, Unit{}))), {==}) : T.Le(h, Nat.add(Nat.add(Nat.add(Nat.mul(8n, Nat.add(Ln.stock(k), Two.size(b))), Nat.mul(22n, j)), c0), Nat.mul(8n, r)))}, (j2, (j2, Unit{}))), {==}) : T.Le(h, Nat.add(Nat.add(Nat.add(Nat.mul(10n, Nat.add(Ln.stock(k), Two.size(b))), Nat.mul(20n, j)), c0), Nat.mul(10n, r)))}, (j2, (j2, Unit{}))), {==}) : T.Le(h, Nat.add(Nat.add(Nat.add(Nat.mul(12n, Nat.add(Ln.stock(k), Two.size(b))), Nat.mul(18n, j)), c0), Nat.mul(12n, r)))}, (j2, (j2, Unit{}))), {==}) : T.Le(h, Nat.add(Nat.add(Nat.add(Nat.mul(14n, Nat.add(Ln.stock(k), Two.size(b))), Nat.mul(16n, j)), c0), Nat.mul(14n, r)))}, (j2, (j2, Unit{}))), {==}) : T.Le(h, Nat.add(Nat.add(Nat.add(Nat.mul(16n, Nat.add(Ln.stock(k), Two.size(b))), Nat.mul(14n, j)), c0), Nat.mul(16n, r)))}, (j2, (j2, Unit{}))), {==}) : T.Le(h, Nat.add(Nat.add(Nat.add(Nat.mul(18n, Nat.add(Ln.stock(k), Two.size(b))), Nat.mul(12n, j)), c0), Nat.mul(18n, r)))}, (j2, (j2, Unit{}))), {==}) : T.Le(h, Nat.add(Nat.add(Nat.add(Nat.mul(20n, Nat.add(Ln.stock(k), Two.size(b))), Nat.mul(10n, j)), c0), Nat.mul(20n, r)))}, (j2, (j2, Unit{}))), {==}) : T.Le(h, Nat.add(Nat.add(Nat.add(Nat.mul(22n, Nat.add(Ln.stock(k), Two.size(b))), Nat.mul(8n, j)), c0), Nat.mul(22n, r)))}, (j2, (j2, Unit{}))), {==}) : T.Le(h, Nat.add(Nat.add(Nat.add(Nat.mul(24n, Nat.add(Ln.stock(k), Two.size(b))), Nat.mul(6n, j)), c0), Nat.mul(24n, r)))}, (j2, (j2, Unit{}))), {==}) : T.Le(h, Nat.add(Nat.add(Nat.add(Nat.mul(26n, Nat.add(Ln.stock(k), Two.size(b))), Nat.mul(4n, j)), c0), Nat.mul(26n, r)))}, (j2, (j2, Unit{}))), {==}) : T.Le(h, Nat.add(Nat.add(Nat.add(Nat.mul(28n, Nat.add(Ln.stock(k), Two.size(b))), Nat.mul(2n, j)), c0), Nat.mul(28n, r)))}, (j2, (j2, Unit{}))), {==}) : T.Le(h, Nat.add(Nat.add(Nat.mul(30n, Nat.add(Ln.stock(k), Two.size(b))), c0), Nat.mul(30n, r)))}, (kp1, (w6, Unit{}))), {==}),
        Two.same_r(Nat.add(0n, d), 1n, s), seen_most(d, s), kk))))))
    case Inr{(+a, (+y, +s))}:
      (+fit, +l1) = ln
      (+hb, +l2) = l1
      (fit, (cr, (top, (hb, (Two.ends_nap(b, lo, y), Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{150n, T.V{2n}}, T.Times{8n, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Times{150n, T.V{2n}}}, T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{4n}, T.Times{1n, T.V{3n}}}], [g, Nat.mul(l, Nat.add(Two.len_f(e, b), 1n)), m, l, Nat.mul(l, 1n)], (top, (Two.mul_up(l, Nat.add(Two.len_f(e, b), 1n), 1n, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.K{1n}}, [T.Claim{T.V{0n}, T.K{0n}}], [Two.len_f(e, b)], (Two.len_nap(e, b, y), Unit{}), {==})), (Two.same_l(Nat.mul(l, 1n), Nat.mul(1n, l), Two.swap_mul(l, 1n)), Unit{}))), {==})})))))

# Little lead or sand is left: then nearly all that is owed is made.
def debt_low(+m: Nat, +u: Nat, +n: Nat, +hh: Nat, +j: Nat, +g: Nat, +c: Nat, +low: T.Le(n, 23n), +top: T.Le(g, Nat.mul(150n, m)), +c58: T.Le(c, 87n), +js: Two.Same(Nat.add(n, hh), j), +led: Ledger(m, u, j, g)) -> Ov1.Owe(m, u, c, Nat.add(Nat.mul(30n, hh), 927n)):
  (j1, +j2) = js
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}, T.Claim{T.V{5n}, T.V{2n}}], [u, Nat.mul(m, c), Nat.mul(m, Nat.add(Nat.mul(30n, hh), 927n)), Nat.mul(m, Nat.mul(30n, j)), Nat.mul(m, Nat.add(150n, c)), Nat.mul(m, Nat.add(Nat.mul(30n, j), Nat.add(150n, c)))], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{5n}}, T.Claim{T.Plus{T.V{5n}, T.V{1n}}, T.V{3n}}], [u, Nat.mul(m, c), Nat.mul(m, Nat.mul(30n, j)), Nat.mul(m, Nat.add(150n, c)), g, Nat.mul(m, 150n)], (led, (A.le_trans(g, Nat.mul(150n, m), Nat.mul(m, 150n), top, Two.same_l(Nat.mul(150n, m), Nat.mul(m, 150n), Two.swap_mul(150n, m))), (Two.same_r(Nat.mul(m, Nat.add(150n, c)), Nat.add(Nat.mul(m, 150n), Nat.mul(m, c)), Two.split_mul(m, 150n, c)), Unit{}))), {==}) : T.Le(Nat.add(u, Nat.mul(m, c)), Nat.add(Nat.mul(m, Nat.mul(30n, j)), Nat.mul(m, Nat.add(150n, c))))}, (Two.same_r(Nat.mul(m, Nat.add(Nat.mul(30n, j), Nat.add(150n, c))), Nat.add(Nat.mul(m, Nat.mul(30n, j)), Nat.mul(m, Nat.add(150n, c))), Two.split_mul(m, Nat.mul(30n, j), Nat.add(150n, c))), (Two.mul_up(m, Nat.add(Nat.mul(30n, j), Nat.add(150n, c)), Nat.add(Nat.mul(30n, hh), 927n), T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Plus{T.K{150n}, T.V{1n}}}, T.Plus{T.Times{30n, T.V{2n}}, T.K{927n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{2n}}, T.V{3n}}, T.K{667n}}}, T.Claim{T.V{3n}, T.K{23n}}, T.Claim{T.V{1n}, T.K{87n}}], [j, c, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.V{2n}}, T.K{667n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{3n, T.V{2n}}}, T.K{621n}}}, T.Claim{T.V{2n}, T.K{23n}}, T.Claim{T.V{2n}, T.K{23n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{3n, T.V{2n}}}, T.K{621n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{5n, T.V{2n}}}, T.K{575n}}}, T.Claim{T.V{2n}, T.K{23n}}, T.Claim{T.V{2n}, T.K{23n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{5n, T.V{2n}}}, T.K{575n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{7n, T.V{2n}}}, T.K{529n}}}, T.Claim{T.V{2n}, T.K{23n}}, T.Claim{T.V{2n}, T.K{23n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{7n, T.V{2n}}}, T.K{529n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{9n, T.V{2n}}}, T.K{483n}}}, T.Claim{T.V{2n}, T.K{23n}}, T.Claim{T.V{2n}, T.K{23n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{9n, T.V{2n}}}, T.K{483n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{11n, T.V{2n}}}, T.K{437n}}}, T.Claim{T.V{2n}, T.K{23n}}, T.Claim{T.V{2n}, T.K{23n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{11n, T.V{2n}}}, T.K{437n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{13n, T.V{2n}}}, T.K{391n}}}, T.Claim{T.V{2n}, T.K{23n}}, T.Claim{T.V{2n}, T.K{23n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{13n, T.V{2n}}}, T.K{391n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{15n, T.V{2n}}}, T.K{345n}}}, T.Claim{T.V{2n}, T.K{23n}}, T.Claim{T.V{2n}, T.K{23n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{15n, T.V{2n}}}, T.K{345n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{17n, T.V{2n}}}, T.K{299n}}}, T.Claim{T.V{2n}, T.K{23n}}, T.Claim{T.V{2n}, T.K{23n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{17n, T.V{2n}}}, T.K{299n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{19n, T.V{2n}}}, T.K{253n}}}, T.Claim{T.V{2n}, T.K{23n}}, T.Claim{T.V{2n}, T.K{23n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{19n, T.V{2n}}}, T.K{253n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{21n, T.V{2n}}}, T.K{207n}}}, T.Claim{T.V{2n}, T.K{23n}}, T.Claim{T.V{2n}, T.K{23n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{21n, T.V{2n}}}, T.K{207n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{23n, T.V{2n}}}, T.K{161n}}}, T.Claim{T.V{2n}, T.K{23n}}, T.Claim{T.V{2n}, T.K{23n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{23n, T.V{2n}}}, T.K{161n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{25n, T.V{2n}}}, T.K{115n}}}, T.Claim{T.V{2n}, T.K{23n}}, T.Claim{T.V{2n}, T.K{23n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{25n, T.V{2n}}}, T.K{115n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{27n, T.V{2n}}}, T.K{69n}}}, T.Claim{T.V{2n}, T.K{23n}}, T.Claim{T.V{2n}, T.K{23n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{27n, T.V{2n}}}, T.K{69n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{29n, T.V{2n}}}, T.K{23n}}}, T.Claim{T.V{2n}, T.K{23n}}, T.Claim{T.V{2n}, T.K{23n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Plus{T.Times{30n, T.V{1n}}, T.Times{29n, T.V{2n}}}, T.K{23n}}}, [T.Claim{T.Times{29n, T.V{0n}}, T.Plus{T.Times{29n, T.V{1n}}, T.Times{29n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{2n}, T.K{23n}}], [j, hh, n], ({T.lin(T.Claim{T.Times{29n, T.V{0n}}, T.Plus{T.Times{29n, T.V{1n}}, T.Times{29n, T.V{2n}}}}, [T.Claim{T.Times{27n, T.V{0n}}, T.Plus{T.Times{27n, T.V{1n}}, T.Times{27n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{27n, T.V{0n}}, T.Plus{T.Times{27n, T.V{1n}}, T.Times{27n, T.V{2n}}}}, [T.Claim{T.Times{25n, T.V{0n}}, T.Plus{T.Times{25n, T.V{1n}}, T.Times{25n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{25n, T.V{0n}}, T.Plus{T.Times{25n, T.V{1n}}, T.Times{25n, T.V{2n}}}}, [T.Claim{T.Times{23n, T.V{0n}}, T.Plus{T.Times{23n, T.V{1n}}, T.Times{23n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{23n, T.V{0n}}, T.Plus{T.Times{23n, T.V{1n}}, T.Times{23n, T.V{2n}}}}, [T.Claim{T.Times{21n, T.V{0n}}, T.Plus{T.Times{21n, T.V{1n}}, T.Times{21n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{21n, T.V{0n}}, T.Plus{T.Times{21n, T.V{1n}}, T.Times{21n, T.V{2n}}}}, [T.Claim{T.Times{19n, T.V{0n}}, T.Plus{T.Times{19n, T.V{1n}}, T.Times{19n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{19n, T.V{0n}}, T.Plus{T.Times{19n, T.V{1n}}, T.Times{19n, T.V{2n}}}}, [T.Claim{T.Times{17n, T.V{0n}}, T.Plus{T.Times{17n, T.V{1n}}, T.Times{17n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{17n, T.V{0n}}, T.Plus{T.Times{17n, T.V{1n}}, T.Times{17n, T.V{2n}}}}, [T.Claim{T.Times{15n, T.V{0n}}, T.Plus{T.Times{15n, T.V{1n}}, T.Times{15n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{15n, T.V{0n}}, T.Plus{T.Times{15n, T.V{1n}}, T.Times{15n, T.V{2n}}}}, [T.Claim{T.Times{13n, T.V{0n}}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{13n, T.V{0n}}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}}, [T.Claim{T.Times{11n, T.V{0n}}, T.Plus{T.Times{11n, T.V{1n}}, T.Times{11n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{11n, T.V{0n}}, T.Plus{T.Times{11n, T.V{1n}}, T.Times{11n, T.V{2n}}}}, [T.Claim{T.Times{9n, T.V{0n}}, T.Plus{T.Times{9n, T.V{1n}}, T.Times{9n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{9n, T.V{0n}}, T.Plus{T.Times{9n, T.V{1n}}, T.Times{9n, T.V{2n}}}}, [T.Claim{T.Times{7n, T.V{0n}}, T.Plus{T.Times{7n, T.V{1n}}, T.Times{7n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{7n, T.V{0n}}, T.Plus{T.Times{7n, T.V{1n}}, T.Times{7n, T.V{2n}}}}, [T.Claim{T.Times{5n, T.V{0n}}, T.Plus{T.Times{5n, T.V{1n}}, T.Times{5n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Plus{T.Times{5n, T.V{1n}}, T.Times{5n, T.V{2n}}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Plus{T.Times{3n, T.V{1n}}, T.Times{3n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Plus{T.Times{3n, T.V{1n}}, T.Times{3n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}], [j, hh, n], (j2, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(3n, j), Nat.add(Nat.mul(3n, hh), Nat.mul(3n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(5n, j), Nat.add(Nat.mul(5n, hh), Nat.mul(5n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(7n, j), Nat.add(Nat.mul(7n, hh), Nat.mul(7n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(9n, j), Nat.add(Nat.mul(9n, hh), Nat.mul(9n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(11n, j), Nat.add(Nat.mul(11n, hh), Nat.mul(11n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(13n, j), Nat.add(Nat.mul(13n, hh), Nat.mul(13n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(15n, j), Nat.add(Nat.mul(15n, hh), Nat.mul(15n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(17n, j), Nat.add(Nat.mul(17n, hh), Nat.mul(17n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(19n, j), Nat.add(Nat.mul(19n, hh), Nat.mul(19n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(21n, j), Nat.add(Nat.mul(21n, hh), Nat.mul(21n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(23n, j), Nat.add(Nat.mul(23n, hh), Nat.mul(23n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(25n, j), Nat.add(Nat.mul(25n, hh), Nat.mul(25n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(27n, j), Nat.add(Nat.mul(27n, hh), Nat.mul(27n, n)))}, (j2, (j2, Unit{}))), {==}) : T.Le(Nat.mul(29n, j), Nat.add(Nat.mul(29n, hh), Nat.mul(29n, n)))}, (j2, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(29n, n)), 23n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(27n, n)), 69n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(25n, n)), 115n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(23n, n)), 161n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(21n, n)), 207n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(19n, n)), 253n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(17n, n)), 299n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(15n, n)), 345n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(13n, n)), 391n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(11n, n)), 437n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(9n, n)), 483n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(7n, n)), 529n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(5n, n)), 575n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), Nat.mul(3n, n)), 621n))}, (low, (low, Unit{}))), {==}) : T.Le(Nat.mul(30n, j), Nat.add(Nat.add(Nat.mul(30n, hh), n), 667n))}, (low, (c58, Unit{}))), {==})), Unit{}))), {==})

def cold_low(+warm: Bool, +j: Nat, +n: Nat, +r: Nat, +z: M.No(warm), +sc: Two.Same(Nat.add(n, r), j), +h: Either<&2, &2, M.Yes(warm), T.Le(j, 23n)>) -> T.Le(n, 23n):
  match h:
    case Inl{+y}:
      Two.is_clash(T.Le(n, 23n), Equal.trans(Bool, False{}, warm, True{}, Equal.sym(Bool, warm, False{}, z), y))
    case Inr{+y}:
      T.lin(T.Claim{T.V{0n}, T.K{23n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.K{23n}}], [n, r, j], (Two.same_l(Nat.add(n, r), j, sc), (y, Unit{})), {==})

def same_of(+n: Nat, +r: Nat, +j: Nat, +hh: Nat, +x: Nat, +a: Two.Same(Nat.add(n, r), j), +b: Two.Same(Nat.add(hh, r), x)) -> Two.Same(Nat.add(n, x), Nat.add(j, hh)):
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.V{2n}}, T.Claim{T.V{1n}, T.Plus{T.V{3n}, T.V{4n}}}], [n, x, j, hh, r], (Two.same_l(Nat.add(n, r), j, a), (Two.same_r(Nat.add(hh, r), x, b), Unit{})), {==}),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.Plus{T.V{1n}, T.V{4n}}, T.V{3n}}], [j, hh, n, x, r], (Two.same_r(Nat.add(n, r), j, a), (Two.same_l(Nat.add(hh, r), x, b), Unit{})), {==}))

# hh: all the metaglass when the tick began.
def debt_ok(+warm: Bool, +m: Nat, +l: Nat, +u: Nat, +v0: Nat, +v1: Nat, +v2: Nat, +w: Nat, +nc: Nat, +ns: Nat, +x: Nat, +c: Nat, +hh: Nat, +c0: Nat, +r: Nat, +jc: Nat, +js: Nat, +gc: Nat, +gs: Nat, +hl: T.Le(l, Nat.mul(3n, m)), +c87: T.Le(c, 87n),
  +o0: Two.Same(Nat.add(0n, v0), 1n), +o1: Two.Same(Nat.add(0n, v1), 1n), +o2: Two.Same(Nat.add(0n, v2), 1n), +kp: Two.Same(Nat.add(Nat.mul(30n, r), c0), Nat.add(w, c)), +gl: Two.Same(Nat.add(hh, r), x), +old: Ov1.Owe(m, u, c0, Nat.add(Nat.mul(30n, hh), 927n)), +cold: Either<&2, &2, M.Yes(warm), T.Le(jc, 23n)>,
  +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +sc: Two.Same(Nat.add(nc, r), jc), +ss: Two.Same(Nat.add(ns, r), js), +la: Ledger(m, Nat.add(l, u), Nat.add(jc, hh), gc), +lb: Ledger(m, Nat.add(l, u), Nat.add(js, hh), gs),
  +h: Lp.Lack(warm, Nat.add(v0, Nat.add(v1, v2)), w, nc, ns)) -> Ov1.Owe(m, Nat.add(l, u), c, Nat.add(Nat.mul(30n, x), 927n)):
  match h:
    case Inl{+z}:
      owe_add(m, l, u, c0, Nat.add(Nat.mul(30n, hh), 927n), c, Nat.add(Nat.mul(30n, x), 927n), hl,
        T.lin(T.Claim{T.Plus{T.K{3n}, T.Plus{T.V{0n}, T.Plus{T.Times{30n, T.V{1n}}, T.K{927n}}}}, T.Plus{T.Plus{T.Times{30n, T.V{2n}}, T.K{927n}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.V{4n}}, T.V{5n}}, T.K{1n}}, T.Plus{T.Times{30n, T.V{2n}}, T.V{3n}}}, T.Claim{T.K{1n}, T.Plus{T.K{0n}, T.V{4n}}}, T.Claim{T.K{1n}, T.Plus{T.K{0n}, T.V{5n}}}], [c, hh, x, c0, v1, v2], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.V{2n}}, T.V{3n}}, T.K{1n}}, T.Plus{T.Times{30n, T.V{4n}}, T.V{5n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.V{6n}}, T.Plus{T.Times{30n, T.V{4n}}, T.V{5n}}}, T.Claim{T.Plus{T.V{7n}, T.Plus{T.V{2n}, T.V{3n}}}, T.V{6n}}, T.Claim{T.K{1n}, T.Plus{T.K{0n}, T.V{7n}}}], [c, hh, v1, v2, x, c0, w, v0], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{30n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Times{30n, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{28n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{28n, T.V{3n}}, T.V{4n}}, T.Times{2n, T.V{5n}}}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}], [c, hh, w, x, c0, r], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{28n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{28n, T.V{3n}}, T.V{4n}}, T.Times{2n, T.V{5n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{26n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{26n, T.V{3n}}, T.V{4n}}, T.Times{4n, T.V{5n}}}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}], [c, hh, w, x, c0, r], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{26n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{26n, T.V{3n}}, T.V{4n}}, T.Times{4n, T.V{5n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{24n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{24n, T.V{3n}}, T.V{4n}}, T.Times{6n, T.V{5n}}}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}], [c, hh, w, x, c0, r], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{24n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{24n, T.V{3n}}, T.V{4n}}, T.Times{6n, T.V{5n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{22n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{22n, T.V{3n}}, T.V{4n}}, T.Times{8n, T.V{5n}}}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}], [c, hh, w, x, c0, r], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{22n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{22n, T.V{3n}}, T.V{4n}}, T.Times{8n, T.V{5n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{20n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{20n, T.V{3n}}, T.V{4n}}, T.Times{10n, T.V{5n}}}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}], [c, hh, w, x, c0, r], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{20n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{20n, T.V{3n}}, T.V{4n}}, T.Times{10n, T.V{5n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{18n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{18n, T.V{3n}}, T.V{4n}}, T.Times{12n, T.V{5n}}}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}], [c, hh, w, x, c0, r], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{18n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{18n, T.V{3n}}, T.V{4n}}, T.Times{12n, T.V{5n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{16n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{16n, T.V{3n}}, T.V{4n}}, T.Times{14n, T.V{5n}}}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}], [c, hh, w, x, c0, r], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{16n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{16n, T.V{3n}}, T.V{4n}}, T.Times{14n, T.V{5n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{14n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{14n, T.V{3n}}, T.V{4n}}, T.Times{16n, T.V{5n}}}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}], [c, hh, w, x, c0, r], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{14n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{14n, T.V{3n}}, T.V{4n}}, T.Times{16n, T.V{5n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{12n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{12n, T.V{3n}}, T.V{4n}}, T.Times{18n, T.V{5n}}}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}], [c, hh, w, x, c0, r], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{12n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{12n, T.V{3n}}, T.V{4n}}, T.Times{18n, T.V{5n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{10n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{10n, T.V{3n}}, T.V{4n}}, T.Times{20n, T.V{5n}}}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}], [c, hh, w, x, c0, r], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{10n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{10n, T.V{3n}}, T.V{4n}}, T.Times{20n, T.V{5n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{8n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{8n, T.V{3n}}, T.V{4n}}, T.Times{22n, T.V{5n}}}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}], [c, hh, w, x, c0, r], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{8n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{8n, T.V{3n}}, T.V{4n}}, T.Times{22n, T.V{5n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{6n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{6n, T.V{3n}}, T.V{4n}}, T.Times{24n, T.V{5n}}}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}], [c, hh, w, x, c0, r], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{6n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{6n, T.V{3n}}, T.V{4n}}, T.Times{24n, T.V{5n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{4n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{4n, T.V{3n}}, T.V{4n}}, T.Times{26n, T.V{5n}}}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}], [c, hh, w, x, c0, r], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{4n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{4n, T.V{3n}}, T.V{4n}}, T.Times{26n, T.V{5n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{2n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{2n, T.V{3n}}, T.V{4n}}, T.Times{28n, T.V{5n}}}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}], [c, hh, w, x, c0, r], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{2n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{2n, T.V{3n}}, T.V{4n}}, T.Times{28n, T.V{5n}}}}, [T.Claim{T.Plus{T.V{2n}, T.V{0n}}, T.Plus{T.Times{30n, T.V{5n}}, T.V{4n}}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.V{3n}}], [c, hh, w, x, c0, r], (Two.same_r(Nat.add(Nat.mul(30n, r), c0), Nat.add(w, c), kp), (Two.same_l(Nat.add(hh, r), x, gl), (Two.same_l(Nat.add(hh, r), x, gl), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(c, Nat.mul(2n, hh)), w), Nat.add(Nat.add(Nat.mul(2n, x), c0), Nat.mul(28n, r)))}, (Two.same_l(Nat.add(hh, r), x, gl), (Two.same_l(Nat.add(hh, r), x, gl), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(c, Nat.mul(4n, hh)), w), Nat.add(Nat.add(Nat.mul(4n, x), c0), Nat.mul(26n, r)))}, (Two.same_l(Nat.add(hh, r), x, gl), (Two.same_l(Nat.add(hh, r), x, gl), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(c, Nat.mul(6n, hh)), w), Nat.add(Nat.add(Nat.mul(6n, x), c0), Nat.mul(24n, r)))}, (Two.same_l(Nat.add(hh, r), x, gl), (Two.same_l(Nat.add(hh, r), x, gl), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(c, Nat.mul(8n, hh)), w), Nat.add(Nat.add(Nat.mul(8n, x), c0), Nat.mul(22n, r)))}, (Two.same_l(Nat.add(hh, r), x, gl), (Two.same_l(Nat.add(hh, r), x, gl), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(c, Nat.mul(10n, hh)), w), Nat.add(Nat.add(Nat.mul(10n, x), c0), Nat.mul(20n, r)))}, (Two.same_l(Nat.add(hh, r), x, gl), (Two.same_l(Nat.add(hh, r), x, gl), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(c, Nat.mul(12n, hh)), w), Nat.add(Nat.add(Nat.mul(12n, x), c0), Nat.mul(18n, r)))}, (Two.same_l(Nat.add(hh, r), x, gl), (Two.same_l(Nat.add(hh, r), x, gl), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(c, Nat.mul(14n, hh)), w), Nat.add(Nat.add(Nat.mul(14n, x), c0), Nat.mul(16n, r)))}, (Two.same_l(Nat.add(hh, r), x, gl), (Two.same_l(Nat.add(hh, r), x, gl), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(c, Nat.mul(16n, hh)), w), Nat.add(Nat.add(Nat.mul(16n, x), c0), Nat.mul(14n, r)))}, (Two.same_l(Nat.add(hh, r), x, gl), (Two.same_l(Nat.add(hh, r), x, gl), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(c, Nat.mul(18n, hh)), w), Nat.add(Nat.add(Nat.mul(18n, x), c0), Nat.mul(12n, r)))}, (Two.same_l(Nat.add(hh, r), x, gl), (Two.same_l(Nat.add(hh, r), x, gl), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(c, Nat.mul(20n, hh)), w), Nat.add(Nat.add(Nat.mul(20n, x), c0), Nat.mul(10n, r)))}, (Two.same_l(Nat.add(hh, r), x, gl), (Two.same_l(Nat.add(hh, r), x, gl), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(c, Nat.mul(22n, hh)), w), Nat.add(Nat.add(Nat.mul(22n, x), c0), Nat.mul(8n, r)))}, (Two.same_l(Nat.add(hh, r), x, gl), (Two.same_l(Nat.add(hh, r), x, gl), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(c, Nat.mul(24n, hh)), w), Nat.add(Nat.add(Nat.mul(24n, x), c0), Nat.mul(6n, r)))}, (Two.same_l(Nat.add(hh, r), x, gl), (Two.same_l(Nat.add(hh, r), x, gl), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(c, Nat.mul(26n, hh)), w), Nat.add(Nat.add(Nat.mul(26n, x), c0), Nat.mul(4n, r)))}, (Two.same_l(Nat.add(hh, r), x, gl), (Two.same_l(Nat.add(hh, r), x, gl), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(c, Nat.mul(28n, hh)), w), Nat.add(Nat.add(Nat.mul(28n, x), c0), Nat.mul(2n, r)))}, (Two.same_l(Nat.add(hh, r), x, gl), (Two.same_l(Nat.add(hh, r), x, gl), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(c, Nat.mul(30n, hh)), w), Nat.add(Nat.mul(30n, x), c0))}, (z, (Two.same_r(Nat.add(0n, v0), 1n, o0), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.add(c, Nat.mul(30n, hh)), v1), v2), 1n), Nat.add(Nat.mul(30n, x), c0))}, (Two.same_r(Nat.add(0n, v1), 1n, o1), (Two.same_r(Nat.add(0n, v2), 1n, o2), Unit{}))), {==}), old)
    case Inr{Inl{+z}}:
      debt_low(m, Nat.add(l, u), nc, x, Nat.add(jc, hh), gc, c, cold_low(warm, jc, nc, r, z, sc, cold), tc, c87, same_of(nc, r, jc, hh, x, sc, gl), la)
    case Inr{Inr{Inl{+z}}}:
      debt_low(m, Nat.add(l, u), nc, x, Nat.add(jc, hh), gc, c, z, tc, c87, same_of(nc, r, jc, hh, x, sc, gl), la)
    case Inr{Inr{Inr{+z}}}:
      debt_low(m, Nat.add(l, u), ns, x, Nat.add(js, hh), gs, c, z, ts, c87, same_of(ns, r, js, hh, x, ss, gl), lb)

def due_seen(+v: Nat, +fire: Bool, +mi: Nat, +k: Nat, +s: Two.Same(Nat.add(0n, v), 1n), +h: Lp.Dues(fire, v, mi, k)) -> Kn.Due(fire, mi, k):
  match h:
    case Inl{+z}:
      Two.is_clash(Kn.Due(fire, mi, k), A.le_trans(1n, v, 0n, Two.same_r(Nat.add(0n, v), 1n, s), z))
    case Inr{z}:
      z

def due_true(+fire: Bool, +mi: Nat, +k: Nat, +y: M.Yes(fire), +h: Kn.Due(fire, mi, k)) -> Kn.Due(True{}, mi, k):
  %y : Kn.Due(_, mi, k)
  h

# ---- An outlet belt at the end of a tick ----

def far_rest_a(+tt: Nat, +b: Two.Pos, +lo: U32, +e: {b == Two.P0{} : Two.Pos}, +h: Two.Far_o(tt, b, lo)) -> Two.Far_o(0n, b, lo):
  (+u, +h1) = h
  (+hb, +le) = h1
  %Equal.sym(Two.Pos, b, Two.P0{}, e) : Two.Far_o(0n, _, lo)
  (0n, ((Unit{}, Two.far_low(u, b, lo, e, hb)), {==}))

# It had its visit, or it sleeps empty.
def still_a(+b: Two.Pos, +n: Nat, +lo: U32, +tt: Nat, +q: Nat, +k: Nat, +d: Nat, +far: Two.Far_o(tt, b, lo), +sl: Two.Slot(b, n, 0n, d), +reach: Kn.Reach_a(tt, d, q, k)) -> Sigma<&2, &2, Nat, +t1 => M.Both(Two.Far_o(t1, b, lo), Kn.Reach_a(t1, 1n, q, k))>:
  match sl:
    case Inl{(+a, +s)}:
      match reach:
        case Inl{z}:
          (tt, (far, Inl{z}))
        case Inr{+z}:
          (tt, (far, Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{17n}, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.K{17n}, T.V{1n}}}, T.Claim{T.K{1n}, T.Plus{T.K{0n}, T.V{2n}}}], [tt, Ov1.far_off(q, k), d], (z, (Two.same_r(Nat.add(0n, d), 1n, s), Unit{})), {==})}))
    case Inr{(+a, (+e, +s))}:
      (0n, (far_rest_a(tt, b, lo, e, far), Inl{{==}}))

def reach_a_next(+t1: Nat, +q: Nat, +k: Nat, +q1: Nat, +k1: Nat, +le: T.Le(Ov1.far_off(q, k), 1n+Ov1.far_off(q1, k1)), +h: Kn.Reach_a(t1, 1n, q, k)) -> Kn.Reach_a(t1, 0n, q1, k1):
  match h:
    case Inl{a}:
      Inl{a}
    case Inr{+a}:
      Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.K{17n}, T.V{1n}}}, [T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{17n}, T.V{2n}}}], [t1, Ov1.far_off(q1, k1), Ov1.far_off(q, k)], (le, (a, Unit{})), {==})}

def room_a_next(+q: Nat, +kk: Nat, +q1: Nat, +k1: Nat, +x: Nat, +x1: Nat, +le: T.Le(1n+Ov1.far_off(q1, k1), Ov1.far_off(q, kk)), +lk: T.Le(k1, kk), +lx: T.Le(x, 1n+x1), +h: Kn.Room_a(q, kk, x)) -> Kn.Room_a(q1, k1, x1):
  match h:
    case Inl{+a}:
      Inl{A.le_trans(k1, kk, 0n, lk, a)}
    case Inr{+a}:
      Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.K{10n}}, T.V{1n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}, T.Claim{T.V{3n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Claim{T.Plus{T.V{2n}, T.K{10n}}, T.V{3n}}], [Ov1.far_off(q1, k1), x1, Ov1.far_off(q, kk), x], (le, (lx, (a, Unit{}))), {==})}

# For the next tick, with q1 ticks to go: so many ticks may pass in vain then.
def Shut_a(+m1: Nat, +q1: Nat, +x1: Nat, +t1: Nat) -> Data:
  Sigma<&2, &2, Nat, +k1 => M.Both(Kn.Reach_a(t1, 0n, q1, k1), Kn.Room_a(q1, Nat.add(k1, Nat.mul(3n, m1)), x1))>

# A tick with a push in vain is one of the ticks that may.
def spent_a(k: Nat, +m1: Nat, +q: Nat, +q1: Nat, +x: Nat, +x1: Nat, +t1: Nat, +z: T.Le(q, 0n), +y: Two.Same(q1, 4n), +lx: T.Le(x, 1n+x1), +reach: Kn.Reach_a(t1, 1n, q, k), +room: Kn.Room_a(q, Nat.add(k, Nat.mul(3n, m1)), x), +d1: Kn.Due(True{}, m1, k)) -> Shut_a(m1, q1, x1, t1):
  match k:
    case 1n+(+k):
      (k, (reach_a_next(t1, q, 1n+k, q1, k, T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{5n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Plus{T.K{1n}, T.Plus{T.V{2n}, T.Times{5n, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.K{4n}, T.V{2n}}], [q, k, q1], (z, (Two.same_r(q1, 4n, y), Unit{})), {==}), reach),
        room_a_next(q, Nat.add(1n+k, Nat.mul(3n, m1)), q1, Nat.add(k, Nat.mul(3n, m1)), x, x1, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Times{5n, T.V{1n}}}}, T.Plus{T.V{2n}, T.Times{5n, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.K{4n}}], [q1, Nat.add(k, Nat.mul(3n, m1)), q], (Two.same_l(q1, 4n, y), Unit{}), {==}), A.le_succ(Nat.add(k, Nat.mul(3n, m1))), lx, room)))
    case 0n:
      match d1:
        case Inl{+a}:
          Two.is_clash(Shut_a(m1, q1, x1, t1), a)
        case Inr{+a}:
          (0n, (reach_a_next(t1, q, 0n, q1, 0n, T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{5n, T.K{0n}}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.Times{5n, T.K{0n}}}}}, [T.Claim{T.V{0n}, T.K{0n}}], [q, q1], (z, Unit{}), {==}), reach), Inl{T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{3n, T.V{0n}}}, T.K{0n}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}], [m1], (a, (a, (a, Unit{}))), {==})}))

def wait_a(+k: Nat, +m1: Nat, +q: Nat, +q1: Nat, +x: Nat, +x1: Nat, +t1: Nat, +h: Two.Same(q, 1n+q1), +lx: T.Le(x, 1n+x1), +reach: Kn.Reach_a(t1, 1n, q, k), +room: Kn.Room_a(q, Nat.add(k, Nat.mul(3n, m1)), x)) -> Shut_a(m1, q1, x1, t1):
  (+e1, +e2) = h
  (k, (reach_a_next(t1, q, k, q1, k, T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{5n, T.V{1n}}}, T.Plus{T.K{1n}, T.Plus{T.V{2n}, T.Times{5n, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{2n}}}], [q, k, q1], (e1, Unit{}), {==}), reach),
    room_a_next(q, Nat.add(k, Nat.mul(3n, m1)), q1, Nat.add(k, Nat.mul(3n, m1)), x, x1, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Times{5n, T.V{1n}}}}, T.Plus{T.V{2n}, T.Times{5n, T.V{1n}}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}], [q1, Nat.add(k, Nat.mul(3n, m1)), q], (e2, Unit{}), {==}), A.le_refl(Nat.add(k, Nat.mul(3n, m1))), lx, room)))

def shut_a(+c: Nat, +b: Tk1.Beat(c), +k: Nat, +m1: Nat, +x: Nat, +x1: Nat, +t1: Nat, +lx: T.Le(x, 1n+x1), +reach: Kn.Reach_a(t1, 1n, Tk1.until(B.later(c)), k), +room: Kn.Room_a(Tk1.until(B.later(c)), Nat.add(k, Nat.mul(3n, m1)), x), +d1: Kn.Due(Tk1.fires(c), m1, k)) -> Shut_a(m1, Tk1.until(B.later(B.later(c))), x1, t1):
  match b:
    case Inl{(+y, (+h1, +h2))}:
      spent_a(k, m1, Tk1.until(B.later(c)), Tk1.until(B.later(B.later(c))), x, x1, t1, h1, (h2, Tk1.four_next(c, y)), lx, reach, room, due_true(Tk1.fires(c), m1, k, y, d1))
    case Inr{(+y, +h1)}:
      wait_a(k, m1, Tk1.until(B.later(c)), Tk1.until(B.later(B.later(c))), x, x1, t1, h1, lx, reach, room)

# ---- An outlet belt at the end of a tick ----

def far_low_s(+u: Nat, +b: Two.Pos, +lo: U32, +e: {b == Two.P0{} : Two.Pos}, +h: Bt.Belt_s(u, b, lo)) -> Bt.At_s(0n, lo):
  +h2 = {(%e : Bt.Belt_s(u, _, lo); h) : Bt.Belt_s(u, Two.P0{}, lo)}
  M.snd(Unit, Bt.At_s(0n, lo), h2)

def far_rest_b(+tt: Nat, +b: Two.Pos, +lo: U32, +e: {b == Two.P0{} : Two.Pos}, +h: Bt.Far_s(tt, b, lo)) -> Bt.Far_s(0n, b, lo):
  (+u, +h1) = h
  (+hb, +le) = h1
  %Equal.sym(Two.Pos, b, Two.P0{}, e) : Bt.Far_s(0n, _, lo)
  (0n, ((Unit{}, far_low_s(u, b, lo, e, hb)), {==}))

# It had its visit, or it sleeps empty.
def still_b(+b: Two.Pos, +n: Nat, +lo: U32, +tt: Nat, +q: Nat, +k: Nat, +d: Nat, +far: Bt.Far_s(tt, b, lo), +sl: Two.Slot(b, n, 0n, d), +reach: Kn.Reach_b(tt, d, q, k)) -> Sigma<&2, &2, Nat, +t1 => M.Both(Bt.Far_s(t1, b, lo), Kn.Reach_b(t1, 1n, q, k))>:
  match sl:
    case Inl{(+a, +s)}:
      match reach:
        case Inl{z}:
          (tt, (far, Inl{z}))
        case Inr{+z}:
          (tt, (far, Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{3n}, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.K{3n}, T.V{1n}}}, T.Claim{T.K{1n}, T.Plus{T.K{0n}, T.V{2n}}}], [tt, Ov1.far_off(q, k), d], (z, (Two.same_r(Nat.add(0n, d), 1n, s), Unit{})), {==})}))
    case Inr{(+a, (+e, +s))}:
      (0n, (far_rest_b(tt, b, lo, e, far), Inl{{==}}))

def reach_b_next(+t1: Nat, +q: Nat, +k: Nat, +q1: Nat, +k1: Nat, +le: T.Le(Ov1.far_off(q, k), 1n+Ov1.far_off(q1, k1)), +h: Kn.Reach_b(t1, 1n, q, k)) -> Kn.Reach_b(t1, 0n, q1, k1):
  match h:
    case Inl{a}:
      Inl{a}
    case Inr{+a}:
      Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.K{3n}, T.V{1n}}}, [T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{3n}, T.V{2n}}}], [t1, Ov1.far_off(q1, k1), Ov1.far_off(q, k)], (le, (a, Unit{})), {==})}

def room_b_next(+q: Nat, +kk: Nat, +q1: Nat, +k1: Nat, +x: Nat, +yy: Nat, +x1: Nat, +y1: Nat, +le: T.Le(1n+Ov1.far_off(q1, k1), Ov1.far_off(q, kk)), +lk: T.Le(k1, kk), +lx: T.Le(x, 1n+x1), +lyy: T.Le(yy, 1n+y1), +h: Kn.Room_b(q, kk, x, yy)) -> Kn.Room_b(q1, k1, x1, y1):
  match h:
    case Inl{+a}:
      Inl{A.le_trans(k1, kk, 0n, lk, a)}
    case Inr{Inl{+a}}:
      Inr{Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.K{15n}}, T.V{1n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}, T.Claim{T.V{3n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Claim{T.Plus{T.V{2n}, T.K{15n}}, T.V{3n}}], [Ov1.far_off(q1, k1), x1, Ov1.far_off(q, kk), x], (le, (lx, (a, Unit{}))), {==})}}
    case Inr{Inr{Inl{+a}}}:
      Inr{Inr{Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.K{15n}}, T.V{1n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}, T.Claim{T.V{3n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Claim{T.Plus{T.V{2n}, T.K{15n}}, T.V{3n}}], [Ov1.far_off(q1, k1), y1, Ov1.far_off(q, kk), yy], (le, (lyy, (a, Unit{}))), {==})}}}
    case Inr{Inr{Inr{(+a, +b)}}}:
      Inr{Inr{Inr{(T.lin(T.Claim{T.Plus{T.V{0n}, T.K{5n}}, T.V{1n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}, T.Claim{T.V{3n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Claim{T.Plus{T.V{2n}, T.K{5n}}, T.V{3n}}], [Ov1.far_off(q1, k1), x1, Ov1.far_off(q, kk), x], (le, (lx, (a, Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{5n}}, T.V{1n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}, T.Claim{T.V{3n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Claim{T.Plus{T.V{2n}, T.K{5n}}, T.V{3n}}], [Ov1.far_off(q1, k1), y1, Ov1.far_off(q, kk), yy], (le, (lyy, (b, Unit{}))), {==}))}}}

# For the next tick, with q1 ticks to go: so many ticks may pass in vain then.
def Shut_b(+m2: Nat, +m3: Nat, +q1: Nat, +x1: Nat, +y1: Nat, +t1: Nat) -> Data:
  Sigma<&2, &2, Nat, +k1 => M.Both(Kn.Reach_b(t1, 0n, q1, k1), Kn.Room_b(q1, Nat.add(k1, Nat.mul(2n, Nat.add(m2, m3))), x1, y1))>

# A tick with a push in vain is one of the ticks that may.
def spent_b(k: Nat, +m2: Nat, +m3: Nat, +q: Nat, +q1: Nat, +x: Nat, +yy: Nat, +x1: Nat, +y1: Nat, +t1: Nat, +z: T.Le(q, 0n), +y: Two.Same(q1, 4n), +lx: T.Le(x, 1n+x1), +lyy: T.Le(yy, 1n+y1), +reach: Kn.Reach_b(t1, 1n, q, k), +room: Kn.Room_b(q, Nat.add(k, Nat.mul(2n, Nat.add(m2, m3))), x, yy), +d2: Kn.Due(True{}, m2, k), +d3: Kn.Due(True{}, m3, k)) -> Shut_b(m2, m3, q1, x1, y1, t1):
  match k:
    case 1n+(+k):
      (k, (reach_b_next(t1, q, 1n+k, q1, k, T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{5n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Plus{T.K{1n}, T.Plus{T.V{2n}, T.Times{5n, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.K{4n}, T.V{2n}}], [q, k, q1], (z, (Two.same_r(q1, 4n, y), Unit{})), {==}), reach),
        room_b_next(q, Nat.add(1n+k, Nat.mul(2n, Nat.add(m2, m3))), q1, Nat.add(k, Nat.mul(2n, Nat.add(m2, m3))), x, yy, x1, y1, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Times{5n, T.V{1n}}}}, T.Plus{T.V{2n}, T.Times{5n, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.K{4n}}], [q1, Nat.add(k, Nat.mul(2n, Nat.add(m2, m3))), q], (Two.same_l(q1, 4n, y), Unit{}), {==}), A.le_succ(Nat.add(k, Nat.mul(2n, Nat.add(m2, m3)))), lx, lyy, room)))
    case 0n:
      match d2:
        case Inl{+a}:
          Two.is_clash(Shut_b(m2, m3, q1, x1, y1, t1), a)
        case Inr{+a}:
          match d3:
            case Inl{+b}:
              Two.is_clash(Shut_b(m2, m3, q1, x1, y1, t1), b)
            case Inr{+b}:
              (0n, (reach_b_next(t1, q, 0n, q1, 0n, T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{5n, T.K{0n}}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.Times{5n, T.K{0n}}}}}, [T.Claim{T.V{0n}, T.K{0n}}], [q, q1], (z, Unit{}), {==}), reach), Inl{T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{2n, T.Plus{T.V{0n}, T.V{1n}}}}, T.K{0n}}, [T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.V{1n}}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [m2, m3], ({T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.V{1n}}, T.K{0n}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [m2, m3], (a, (a, (b, Unit{}))), {==}) : T.Le(Nat.add(Nat.mul(2n, m2), m3), 0n)}, (b, Unit{})), {==})}))

def wait_b(+k: Nat, +m2: Nat, +m3: Nat, +q: Nat, +q1: Nat, +x: Nat, +yy: Nat, +x1: Nat, +y1: Nat, +t1: Nat, +h: Two.Same(q, 1n+q1), +lx: T.Le(x, 1n+x1), +lyy: T.Le(yy, 1n+y1), +reach: Kn.Reach_b(t1, 1n, q, k), +room: Kn.Room_b(q, Nat.add(k, Nat.mul(2n, Nat.add(m2, m3))), x, yy)) -> Shut_b(m2, m3, q1, x1, y1, t1):
  (+e1, +e2) = h
  (k, (reach_b_next(t1, q, k, q1, k, T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{5n, T.V{1n}}}, T.Plus{T.K{1n}, T.Plus{T.V{2n}, T.Times{5n, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{2n}}}], [q, k, q1], (e1, Unit{}), {==}), reach),
    room_b_next(q, Nat.add(k, Nat.mul(2n, Nat.add(m2, m3))), q1, Nat.add(k, Nat.mul(2n, Nat.add(m2, m3))), x, yy, x1, y1, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Times{5n, T.V{1n}}}}, T.Plus{T.V{2n}, T.Times{5n, T.V{1n}}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}], [q1, Nat.add(k, Nat.mul(2n, Nat.add(m2, m3))), q], (e2, Unit{}), {==}), A.le_refl(Nat.add(k, Nat.mul(2n, Nat.add(m2, m3)))), lx, lyy, room)))

def shut_b(+c: Nat, +b: Tk1.Beat(c), +k: Nat, +m2: Nat, +m3: Nat, +x: Nat, +yy: Nat, +x1: Nat, +y1: Nat, +t1: Nat, +lx: T.Le(x, 1n+x1), +lyy: T.Le(yy, 1n+y1), +reach: Kn.Reach_b(t1, 1n, Tk1.until(B.later(c)), k), +room: Kn.Room_b(Tk1.until(B.later(c)), Nat.add(k, Nat.mul(2n, Nat.add(m2, m3))), x, yy), +d2: Kn.Due(Tk1.fires(c), m2, k), +d3: Kn.Due(Tk1.fires(c), m3, k)) -> Shut_b(m2, m3, Tk1.until(B.later(B.later(c))), x1, y1, t1):
  match b:
    case Inl{(+y, (+h1, +h2))}:
      spent_b(k, m2, m3, Tk1.until(B.later(c)), Tk1.until(B.later(B.later(c))), x, yy, x1, y1, t1, h1, (h2, Tk1.four_next(c, y)), lx, lyy, reach, room, due_true(Tk1.fires(c), m2, k, y, d2), due_true(Tk1.fires(c), m3, k, y, d3))
    case Inr{(+y, +h1)}:
      wait_b(k, m2, m3, Tk1.until(B.later(c)), Tk1.until(B.later(B.later(c))), x, yy, x1, y1, t1, h1, lx, lyy, reach, room)

def ending(+t: M.Timing, +m: Nat, +l: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +dm: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +v1: Nat, +v2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool, +hl: T.Le(l, Nat.mul(3n, m)), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +fo: {fault == False{} : Bool}, +cr1: T.Le(Nat.mul(gc, 1n+da), Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+da, v1), Fe.due_of(v1, ga, da, ba, oa)))), +cr2: T.Le(Nat.mul(gs, 1n+db), Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+db, v2), Fe.due_of(v2, gb, db, bb, ob)))), +ca: Fe.Calm(da, v1, Fe.due_of(v1, ga, da, ba, oa)), +cb: Fe.Calm(db, v2, Fe.due_of(v2, gb, db, bb, ob)), +hj1: T.Le(hc, Nat.add(Nat.mul(30n, jc), c0)), +hj2: T.Le(hs, Nat.add(Nat.mul(30n, js), c0)), +la: Ledger(m, Nat.add(l, dm), Nat.add(jc, h0), gc), +lb: Ledger(m, Nat.add(l, dm), Nat.add(js, h0), gs), +old: Ov1.Owe(m, dm, c0, Nat.add(Nat.mul(30n, h0), 927n)), +cold: Either<&2, &2, M.Yes(warm), T.Le(jc, 23n)>, +c1: Nat, +c2: Nat, +c3: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +r: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ec: Nat, +es: Nat, +k_ov1: Lp.Oven(t, p1, c1, w1, Od.total(0n, done)), +k_ov2: Lp.Oven(t, p2, c2, w2, Od.total(1n, done)), +k_ov3: Lp.Oven(t, p3, c3, w3, Od.total(2n, done)), +k_lc: Ln.Line(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, b8, lo8, ec, r, Od.total(8n, done)), +k_ls: Ln.Line(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, b9, lo9, es, r, Od.total(9n, done)), +k_lk: Lp.Lack(warm, Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Od.total(2n, done))), Nat.add(w1, Nat.add(w2, w3)), Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9))), +k_kp: Two.Same(Nat.add(Nat.mul(30n, r), c0), Nat.add(Nat.add(w1, Nat.add(w2, w3)), Nat.add(c1, Nat.add(c2, c3)))), +k_gl: Two.Same(Nat.add(h0, r), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), +k_nl: {lost == False{} : Bool}, +od: Od.Ord(0n, 0n, b3, n3, b4, n4, b8, n8, b9, n9, done, Nil{}), +o0: Two.Same(Nat.add(0n, Od.total(0n, done)), 1n), +o1: Two.Same(Nat.add(0n, Od.total(1n, done)), 1n), +o2: Two.Same(Nat.add(0n, Od.total(2n, done)), 1n), +o8: Two.Slot(b8, n8, 0n, Od.total(8n, done)), +o9: Two.Slot(b9, n9, 0n, Od.total(9n, done)), +tx: Nat, +fra: Two.Far_o(tx, b3, lo3), +ty: Nat, +frb: Bt.Far_s(ty, b4, lo4), +sha: Shut_a(m1, Tk1.until(B.later(B.later(clock))), c1, tx), +shb: Shut_b(m2, m3, Tk1.until(B.later(B.later(clock))), c2, c3, ty)) -> Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, Tr.mt3(Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, done, Nil{}, sold, lost}, v1, v2, B.later(clock), fault)):
  (+kx, +y1) = sha
  (+rx1, +rm1) = y1
  (+ky, +y2) = shb
  (+rx2, +rm2) = y2
  +w6 = {T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{6n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Times{2n, T.V{3n}}, T.K{4n}}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{3n}, T.K{1n}}], [w1, w2, w3, Od.total(2n, done)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Times{2n, T.V{3n}}, T.K{4n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Times{2n, T.V{4n}}, T.Times{2n, T.V{3n}}}, T.K{2n}}}, T.Claim{T.V{4n}, T.K{1n}}, T.Claim{T.V{4n}, T.K{1n}}], [w1, w2, w3, Od.total(2n, done), Od.total(1n, done)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Times{2n, T.V{3n}}, T.Times{2n, T.V{4n}}}, T.K{2n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Times{2n, T.V{5n}}, T.Times{2n, T.V{3n}}}, T.Times{2n, T.V{4n}}}}, T.Claim{T.V{5n}, T.K{1n}}, T.Claim{T.V{5n}, T.K{1n}}], [w1, w2, w3, Od.total(1n, done), Od.total(2n, done), Od.total(0n, done)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Times{2n, T.V{3n}}, T.Times{2n, T.V{4n}}}, T.Times{2n, T.V{5n}}}}, [T.Claim{T.V{0n}, T.Times{2n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{2n, T.V{4n}}}, T.Claim{T.V{2n}, T.Times{2n, T.V{5n}}}], [w1, w2, w3, Od.total(0n, done), Od.total(1n, done), Od.total(2n, done)], (M.snd(K.Clk(t, c1, p1), T.Le(w1, Nat.mul(2n, Od.total(0n, done))), k_ov1), (M.snd(K.Clk(t, c2, p2), T.Le(w2, Nat.mul(2n, Od.total(1n, done))), k_ov2), (M.snd(K.Clk(t, c3, p3), T.Le(w3, Nat.mul(2n, Od.total(2n, done))), k_ov3), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(w1, w2), w3), Nat.add(Nat.add(Nat.mul(2n, Od.total(0n, done)), Nat.mul(2n, Od.total(1n, done))), Nat.mul(2n, Od.total(2n, done))))}, (seen_most(Od.total(0n, done), o0), (seen_most(Od.total(0n, done), o0), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(w1, w2), w3), Nat.add(Nat.add(Nat.mul(2n, Od.total(1n, done)), Nat.mul(2n, Od.total(2n, done))), 2n))}, (seen_most(Od.total(1n, done), o1), (seen_most(Od.total(1n, done), o1), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(w1, w2), w3), Nat.add(Nat.mul(2n, Od.total(2n, done)), 4n))}, (seen_most(Od.total(2n, done), o2), (seen_most(Od.total(2n, done), o2), Unit{}))), {==}) : T.Le(Nat.add(w1, Nat.add(w2, w3)), 6n)}
  +c87 = {T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{87n}}, [T.Claim{T.V{0n}, T.K{29n}}, T.Claim{T.V{1n}, T.K{29n}}, T.Claim{T.V{2n}, T.K{29n}}], [c1, c2, c3], (K.clk_le(t, c1, p1, Lp.oven_clk(t, p1, c1, w1, Od.total(0n, done), k_ov1)), (K.clk_le(t, c2, p2, Lp.oven_clk(t, p2, c2, w2, Od.total(1n, done), k_ov2)), (K.clk_le(t, c3, p3, Lp.oven_clk(t, p3, c3, w3, Od.total(2n, done), k_ov3)), Unit{}))), {==}) : T.Le(Nat.add(c1, Nat.add(c2, c3)), 87n)}
  +sa = {Lp.line_same(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, b8, lo8, ec, r, Od.total(8n, done), k_lc) : Two.Same(Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), r), jc)}
  +sb = {Lp.line_same(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, b9, lo9, es, r, Od.total(9n, done), k_ls) : Two.Same(Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9)), r), js)}
  (c1, (c2, (c3, (tx, (kx, (ty, (ky, (ec, (es, (gc, (gs, (Lp.oven_clk(t, p1, c1, w1, Od.total(0n, done), k_ov1), (Lp.oven_clk(t, p2, c2, w2, Od.total(1n, done), k_ov2), (Lp.oven_clk(t, p3, c3, w3, Od.total(2n, done), k_ov3), (ca, (cb, (store_ok(m, l, da, Fe.due_of(v1, ga, da, ba, oa), v1, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, b8, n8, lo8, ec, r, Od.total(8n, done), Nat.add(c1, Nat.add(c2, c3)), Nat.add(w1, Nat.add(w2, w3)), c0, w6, cr1, tc, hj1, k_kp, o8, k_lc), (store_ok(m, l, db, Fe.due_of(v2, gb, db, bb, ob), v2, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, b9, n9, lo9, es, r, Od.total(9n, done), Nat.add(c1, Nat.add(c2, c3)), Nat.add(w1, Nat.add(w2, w3)), c0, w6, cr2, ts, hj2, k_kp, o9, k_ls), (ledger_on(m, Nat.add(l, dm), Nat.add(jc, h0), Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), gc, Two.same_r(Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), Nat.add(jc, h0), same_of(Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), r, jc, h0, Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3)))), sa, k_gl)), la), (ledger_on(m, Nat.add(l, dm), Nat.add(js, h0), Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9)), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), gs, Two.same_r(Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9)), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), Nat.add(js, h0), same_of(Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9)), r, js, h0, Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3)))), sb, k_gl)), lb), (Inl{{==}}, (fra, (rx1, (rm1, (frb, (rx2, (rm2, (debt_ok(warm, m, l, dm, Od.total(0n, done), Od.total(1n, done), Od.total(2n, done), Nat.add(w1, Nat.add(w2, w3)), Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9)), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3)))), Nat.add(c1, Nat.add(c2, c3)), h0, c0, r, jc, js, gc, gs, hl, c87, o0, o1, o2, k_kp, k_gl, old, cold, tc, ts, sa, sb, la, lb, k_lk), (Two.or_no(fault, lost, fo, k_nl), Od.ord_over(0n, b3, n3, b4, n4, b8, n8, b9, n9, done, od))))))))))))))))))))))))))))))

def ended(+t: M.Timing, +m: Nat, +l: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +dm: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +v1: Nat, +v2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool, +hl: T.Le(l, Nat.mul(3n, m)), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +fo: {fault == False{} : Bool}, +cr1: T.Le(Nat.mul(gc, 1n+da), Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+da, v1), Fe.due_of(v1, ga, da, ba, oa)))), +cr2: T.Le(Nat.mul(gs, 1n+db), Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+db, v2), Fe.due_of(v2, gb, db, bb, ob)))), +ca: Fe.Calm(da, v1, Fe.due_of(v1, ga, da, ba, oa)), +cb: Fe.Calm(db, v2, Fe.due_of(v2, gb, db, bb, ob)), +hj1: T.Le(hc, Nat.add(Nat.mul(30n, jc), c0)), +hj2: T.Le(hs, Nat.add(Nat.mul(30n, js), c0)), +la: Ledger(m, Nat.add(l, dm), Nat.add(jc, h0), gc), +lb: Ledger(m, Nat.add(l, dm), Nat.add(js, h0), gs), +old: Ov1.Owe(m, dm, c0, Nat.add(Nat.mul(30n, h0), 927n)), +cold: Either<&2, &2, M.Yes(warm), T.Le(jc, 23n)>, +c1: Nat, +c2: Nat, +c3: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +r: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ec: Nat, +es: Nat, +k_ov1: Lp.Oven(t, p1, c1, w1, Od.total(0n, done)), +k_ov2: Lp.Oven(t, p2, c2, w2, Od.total(1n, done)), +k_ov3: Lp.Oven(t, p3, c3, w3, Od.total(2n, done)), +k_lc: Ln.Line(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, b8, lo8, ec, r, Od.total(8n, done)), +k_ls: Ln.Line(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, b9, lo9, es, r, Od.total(9n, done)), +k_lk: Lp.Lack(warm, Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Od.total(2n, done))), Nat.add(w1, Nat.add(w2, w3)), Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9))), +k_kp: Two.Same(Nat.add(Nat.mul(30n, r), c0), Nat.add(Nat.add(w1, Nat.add(w2, w3)), Nat.add(c1, Nat.add(c2, c3)))), +k_gl: Two.Same(Nat.add(h0, r), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), +k_oa: Kn.Room_a(Tk1.until(B.later(clock)), Nat.add(ka, Nat.mul(3n, m1)), Nat.add(c1, Od.total(0n, done))), +k_ob: Kn.Room_b(Tk1.until(B.later(clock)), Nat.add(kb, Nat.mul(2n, Nat.add(m2, m3))), Nat.add(c2, Od.total(1n, done)), Nat.add(c3, Od.total(2n, done))), +k_d1: Lp.Dues(Tk1.fires(clock), Od.total(0n, done), m1, ka), +k_d2: Lp.Dues(Tk1.fires(clock), Od.total(1n, done), m2, kb), +k_d3: Lp.Dues(Tk1.fires(clock), Od.total(2n, done), m3, kb), +k_nl: {lost == False{} : Bool}, +od: Od.Ord(0n, 0n, b3, n3, b4, n4, b8, n8, b9, n9, done, Nil{}), +o0: Two.Same(Nat.add(0n, Od.total(0n, done)), 1n), +o1: Two.Same(Nat.add(0n, Od.total(1n, done)), 1n), +o2: Two.Same(Nat.add(0n, Od.total(2n, done)), 1n), +o3: Two.Slot(b3, n3, 0n, Od.total(3n, done)), +o4: Two.Slot(b4, n4, 0n, Od.total(4n, done)), +o8: Two.Slot(b8, n8, 0n, Od.total(8n, done)), +o9: Two.Slot(b9, n9, 0n, Od.total(9n, done)),
  +sta: Sigma<&2, &2, Nat, +t_ => M.Both(Two.Far_o(t_, b3, lo3), Kn.Reach_a(t_, 1n, Tk1.until(B.later(clock)), ka))>, +stb: Sigma<&2, &2, Nat, +t_ => M.Both(Bt.Far_s(t_, b4, lo4), Kn.Reach_b(t_, 1n, Tk1.until(B.later(clock)), kb))>) -> Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, Tr.mt3(Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, done, Nil{}, sold, lost}, v1, v2, B.later(clock), fault)):
  (+tx, +y1) = sta
  (+fra, +rea) = y1
  (+ty, +y2) = stb
  (+frb, +reb) = y2
  ending(t, m, l, jc, js, hc, hs, gc, gs, s0, h0, c0, dm, ga, da, ba, oa, gb, db, bb, ob, v1, v2, clock, warm, fault, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, sold, lost, hl, tc, ts, fo, cr1, cr2, ca, cb, hj1, hj2, la, lb, old, cold, c1, c2, c3, w1, w2, w3, r, ta, ka, tb, kb, ec, es, k_ov1, k_ov2, k_ov3, k_lc, k_ls, k_lk, k_kp, k_gl, k_nl, od, o0, o1, o2, o8, o9, tx, fra, ty, frb,
    shut_a(clock, Tk1.beat(clock), ka, m1, Nat.add(c1, Od.total(0n, done)), c1, tx, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{1n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.K{1n}}], [c1, Od.total(0n, done)], (seen_most(Od.total(0n, done), o0), Unit{}), {==}), rea, k_oa, due_seen(Od.total(0n, done), Tk1.fires(clock), m1, ka, o0, k_d1)),
    shut_b(clock, Tk1.beat(clock), kb, m2, m3, Nat.add(c2, Od.total(1n, done)), Nat.add(c3, Od.total(2n, done)), c2, c3, ty, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{1n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.K{1n}}], [c2, Od.total(1n, done)], (seen_most(Od.total(1n, done), o1), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{1n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.K{1n}}], [c3, Od.total(2n, done)], (seen_most(Od.total(2n, done), o2), Unit{}), {==}), reb, k_ob, due_seen(Od.total(1n, done), Tk1.fires(clock), m2, kb, o1, k_d2), due_seen(Od.total(2n, done), Tk1.fires(clock), m3, kb, o2, k_d3)))

def settled(+t: M.Timing, +m: Nat, +l: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +dm: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +v1: Nat, +v2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool, +hl: T.Le(l, Nat.mul(3n, m)), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +fo: {fault == False{} : Bool}, +cr1: T.Le(Nat.mul(gc, 1n+da), Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+da, v1), Fe.due_of(v1, ga, da, ba, oa)))), +cr2: T.Le(Nat.mul(gs, 1n+db), Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+db, v2), Fe.due_of(v2, gb, db, bb, ob)))), +ca: Fe.Calm(da, v1, Fe.due_of(v1, ga, da, ba, oa)), +cb: Fe.Calm(db, v2, Fe.due_of(v2, gb, db, bb, ob)), +hj1: T.Le(hc, Nat.add(Nat.mul(30n, jc), c0)), +hj2: T.Le(hs, Nat.add(Nat.mul(30n, js), c0)), +la: Ledger(m, Nat.add(l, dm), Nat.add(jc, h0), gc), +lb: Ledger(m, Nat.add(l, dm), Nat.add(js, h0), gs), +old: Ov1.Owe(m, dm, c0, Nat.add(Nat.mul(30n, h0), 927n)), +cold: Either<&2, &2, M.Yes(warm), T.Le(jc, 23n)>, +c1: Nat, +c2: Nat, +c3: Nat, +w1: Nat, +w2: Nat, +w3: Nat, +r: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ec: Nat, +es: Nat, +k_ov1: Lp.Oven(t, p1, c1, w1, Od.total(0n, done)), +k_ov2: Lp.Oven(t, p2, c2, w2, Od.total(1n, done)), +k_ov3: Lp.Oven(t, p3, c3, w3, Od.total(2n, done)), +k_lc: Ln.Line(m, l, hc, jc, gc, Tr.Pot{a1, a2, a3, fl}, b8, lo8, ec, r, Od.total(8n, done)), +k_ls: Ln.Line(m, l, hs, js, gs, Tr.Pot{s1, s2, s3, fs}, b9, lo9, es, r, Od.total(9n, done)), +k_lk: Lp.Lack(warm, Nat.add(Od.total(0n, done), Nat.add(Od.total(1n, done), Od.total(2n, done))), Nat.add(w1, Nat.add(w2, w3)), Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9))), +k_kp: Two.Same(Nat.add(Nat.mul(30n, r), c0), Nat.add(Nat.add(w1, Nat.add(w2, w3)), Nat.add(c1, Nat.add(c2, c3)))), +k_gl: Two.Same(Nat.add(h0, r), Nat.add(Nat.add(sold, s0), Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), +k_fa: Two.Far_o(ta, b3, lo3), +k_ra: Kn.Reach_a(ta, Od.total(3n, done), Tk1.until(B.later(clock)), ka), +k_oa: Kn.Room_a(Tk1.until(B.later(clock)), Nat.add(ka, Nat.mul(3n, m1)), Nat.add(c1, Od.total(0n, done))), +k_fb: Bt.Far_s(tb, b4, lo4), +k_rb: Kn.Reach_b(tb, Od.total(4n, done), Tk1.until(B.later(clock)), kb), +k_ob: Kn.Room_b(Tk1.until(B.later(clock)), Nat.add(kb, Nat.mul(2n, Nat.add(m2, m3))), Nat.add(c2, Od.total(1n, done)), Nat.add(c3, Od.total(2n, done))), +k_d1: Lp.Dues(Tk1.fires(clock), Od.total(0n, done), m1, ka), +k_d2: Lp.Dues(Tk1.fires(clock), Od.total(1n, done), m2, kb), +k_d3: Lp.Dues(Tk1.fires(clock), Od.total(2n, done), m3, kb), +k_nl: {lost == False{} : Bool}, +od: Od.Ord(0n, 0n, b3, n3, b4, n4, b8, n8, b9, n9, done, Nil{}), +o0: Two.Same(Nat.add(0n, Od.total(0n, done)), 1n), +o1: Two.Same(Nat.add(0n, Od.total(1n, done)), 1n), +o2: Two.Same(Nat.add(0n, Od.total(2n, done)), 1n), +o3: Two.Slot(b3, n3, 0n, Od.total(3n, done)), +o4: Two.Slot(b4, n4, 0n, Od.total(4n, done)), +o8: Two.Slot(b8, n8, 0n, Od.total(8n, done)), +o9: Two.Slot(b9, n9, 0n, Od.total(9n, done))) -> Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, Tr.mt3(Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, done, Nil{}, sold, lost}, v1, v2, B.later(clock), fault)):
  ended(t, m, l, jc, js, hc, hs, gc, gs, s0, h0, c0, dm, ga, da, ba, oa, gb, db, bb, ob, v1, v2, clock, warm, fault, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, sold, lost, hl, tc, ts, fo, cr1, cr2, ca, cb, hj1, hj2, la, lb, old, cold, c1, c2, c3, w1, w2, w3, r, ta, ka, tb, kb, ec, es, k_ov1, k_ov2, k_ov3, k_lc, k_ls, k_lk, k_kp, k_gl, k_oa, k_ob, k_d1, k_d2, k_d3, k_nl, od, o0, o1, o2, o3, o4, o8, o9,
    still_a(b3, n3, lo3, ta, Tk1.until(B.later(clock)), ka, Od.total(3n, done), k_fa, o3, k_ra), still_b(b4, n4, lo4, tb, Tk1.until(B.later(clock)), kb, Od.total(4n, done), k_fb, o4, k_rb))

def settle_ok(st: Tr.St, +t: M.Timing, +m: Nat, +l: Nat, +jc: Nat, +js: Nat, +hc: Nat, +hs: Nat, +gc: Nat, +gs: Nat, +s0: Nat, +h0: Nat, +c0: Nat, +dm: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +v1: Nat, +v2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +hl: T.Le(l, Nat.mul(3n, m)), +tc: T.Le(gc, Nat.mul(150n, m)), +ts: T.Le(gs, Nat.mul(150n, m)), +fo: {fault == False{} : Bool}, +cr1: T.Le(Nat.mul(gc, 1n+da), Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+da, v1), Fe.due_of(v1, ga, da, ba, oa)))), +cr2: T.Le(Nat.mul(gs, 1n+db), Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+db, v2), Fe.due_of(v2, gb, db, bb, ob)))), +ca: Fe.Calm(da, v1, Fe.due_of(v1, ga, da, ba, oa)), +cb: Fe.Calm(db, v2, Fe.due_of(v2, gb, db, bb, ob)), +hj1: T.Le(hc, Nat.add(Nat.mul(30n, jc), c0)), +hj2: T.Le(hs, Nat.add(Nat.mul(30n, js), c0)), +la: Ledger(m, Nat.add(l, dm), Nat.add(jc, h0), gc), +lb: Ledger(m, Nat.add(l, dm), Nat.add(js, h0), gs), +old: Ov1.Owe(m, dm, c0, Nat.add(Nat.mul(30n, h0), 927n)), +cold: Either<&2, &2, M.Yes(warm), T.Le(jc, 23n)>, +hy: Lp.Through(B.tick_of(B.later(clock), warm), t, m, l, Tk1.until(B.later(clock)), jc, js, hc, hs, gc, gs, s0, h0, c0, st)) -> Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, Tr.mt3(st, v1, v2, B.later(clock), fault)):
  match st:
    case Tr.St{Tr.Z{Tr.Pot{+a1, +a2, +a3, +fl}, Tr.Pot{+s1, +s2, +s3, +fs}, Tr.Bl{+b8, +lo8, +n8}, Tr.Bl{+b9, +lo9, +n9}, Tr.Kl{+m1, +p1, +t1}, Tr.Kl{+m2, +p2, +t2}, Tr.Kl{+m3, +p3, +t3}, Tr.Bl{+b3, +lo3, +n3}, Tr.Bl{+b4, +lo4, +n4}, +n10, +n11}, +done, Nil{}, +sold, +lost}:
      (+c1, +q_1) = hy
      (+c2, +q_2) = q_1
      (+c3, +q_3) = q_2
      (+w1, +q_4) = q_3
      (+w2, +q_5) = q_4
      (+w3, +q_6) = q_5
      (+r, +q_7) = q_6
      (+ta, +q_8) = q_7
      (+ka, +q_9) = q_8
      (+tb, +q_10) = q_9
      (+kb, +q_11) = q_10
      (+ec, +q_12) = q_11
      (+es, +q_13) = q_12
      (+k_ov1, +q_14) = q_13
      (+k_ov2, +q_15) = q_14
      (+k_ov3, +q_16) = q_15
      (+k_lc, +q_17) = q_16
      (+k_ls, +q_18) = q_17
      (+k_lk, +q_19) = q_18
      (+k_kp, +q_20) = q_19
      (+k_gl, +q_21) = q_20
      (+k_fa, +q_22) = q_21
      (+k_ra, +q_23) = q_22
      (+k_oa, +q_24) = q_23
      (+k_fb, +q_25) = q_24
      (+k_rb, +q_26) = q_25
      (+k_ob, +q_27) = q_26
      (+k_d1, +q_28) = q_27
      (+k_d2, +q_29) = q_28
      (+k_d3, +q_30) = q_29
      (+k_nl, +od) = q_30
      (+o0, +r_1) = od
      (+o1, +r_2) = r_1
      (+o2, +r_3) = r_2
      (+o3, +r_4) = r_3
      (+o4, +r_5) = r_4
      (+o8, +r_6) = r_5
      (+o9, +r_7) = r_6
      settled(t, m, l, jc, js, hc, hs, gc, gs, s0, h0, c0, dm, ga, da, ba, oa, gb, db, bb, ob, v1, v2, clock, warm, fault, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, done, sold, lost, hl, tc, ts, fo, cr1, cr2, ca, cb, hj1, hj2, la, lb, old, cold, c1, c2, c3, w1, w2, w3, r, ta, ka, tb, kb, ec, es, k_ov1, k_ov2, k_ov3, k_lc, k_ls, k_lk, k_kp, k_gl, k_fa, k_ra, k_oa, k_fb, k_rb, k_ob, k_d1, k_d2, k_d3, k_nl, od, o0, o1, o2, o3, o4, o8, o9)
    case Tr.St{z, done, Con{i, r}, sold, lost}:
      Two.is_clash(Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, Tr.mt3(Tr.St{z, done, Con{i, r}, sold, lost}, v1, v2, B.later(clock), fault)), hy)

# ---- The start of a tick ----

def cold_start(+warm: Bool, +a: Nat, +n: Nat, +n3: T.Le(n, 3n), +h: Either<&2, &2, M.Yes(warm), T.Le(a, 0n)>) -> Either<&2, &2, M.Yes(warm), T.Le(Nat.add(a, n), 23n)>:
  match h:
    case Inl{a}:
      Inl{a}
    case Inr{+z}:
      Inr{T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{23n}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{3n}}], [a, n], (z, (n3, Unit{})), {==})}

# One item or none in a tick.
def rb_(b: Bool) -> R.Rate:
  R.Rate{M.ones(b), 0n}

# ns0, gs0: items of the sand line and its credit before the feed.
def tick2_ok(f2: Two.Fd, +t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +s0: Nat, +hl: T.Le(l, Nat.mul(3n, m)), +e: Tr.Gear, +hg: Lp.Geared(t, e), +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +lo9: U32, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +v1: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +c1: Nat, +c2: Nat, +c3: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ck1: K.Clk(t, c1, p1), +ck2: K.Clk(t, c2, p2), +ck3: K.Clk(t, c3, p3), +cold: Either<&2, &2, M.Yes(warm), T.Le(Nat.add(Nat.add(a1, a2), a3), 0n)>, +fa: Two.Far_o(ta, b3, lo3), +ra: Kn.Reach_a(ta, 0n, Tk1.until(B.later(clock)), ka), +rma: Kn.Room_a(Tk1.until(B.later(clock)), Nat.add(ka, Nat.mul(3n, m1)), c1), +fb: Bt.Far_s(tb, b4, lo4), +rb: Kn.Reach_b(tb, 0n, Tk1.until(B.later(clock)), kb), +rmb: Kn.Room_b(Tk1.until(B.later(clock)), Nat.add(kb, Nat.mul(2n, Nat.add(m2, m3))), c2, c3), +debt: Ov1.Owe(m, dm, Nat.add(c1, Nat.add(c2, c3)), Nat.add(Nat.mul(30n, Nat.add(s0, Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), 927n)), +fo: {fault == False{} : Bool}, +fic: Ln.Fits(Tr.Pot{a1, a2, a3, fl}), +fis: Ln.Fits(Tr.Pot{s1, s2, s3, fs}), +ec: Nat, +gc: Nat, +cr1: T.Le(Nat.mul(gc, 1n+da), Nat.mul(Nat.mul(30n, m), Nat.add(Nat.mul(1n+da, v1), Fe.due_of(v1, ga, da, ba, oa)))), +hbc: Two.Belt_f(ec, b8, lo8), +tc: T.Le(gc, Nat.mul(150n, m)), +kc_: Ln.K_k(m, l, Ln.held_k(Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(c1, Nat.add(c2, c3))), gc, Two.len_f(ec, b8), 0n, 0n), +la: Ledger(m, Nat.add(l, dm), Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(s0, Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), gc), +ca: Fe.Calm(da, v1, Fe.due_of(v1, ga, da, ba, oa)), +ns0: Nat, +gs0: Nat, +lb0: Ledger(m, dm, Nat.add(ns0, Nat.add(s0, Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), gs0), +ok: T.Le(Fe.due_of(Fe.lev(f2), gb, db, bb, ob), db),
  +hs_: Ln.Fed_k(m, l, 1n+db, Nat.add(Nat.add(s1, s2), s3), Nat.add(c1, Nat.add(c2, c3)), lo9, Ln.stock_k(m, ns0, Nat.add(c1, Nat.add(c2, c3)), gs0), Fe.scaled(gb, db, bb, ob, f2)), +os: Fedo9(b3, n3, b4, n4, b8, n8, f2)) -> Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, Tr.mt2(f2, lo9, v1, a1, a2, a3, fl, s1, s2, s3, fs, Tr.Bl{b8, lo8, n8}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11, e, B.tick_of(B.later(clock), warm), B.later(clock), fault)):
  match f2:
    case Two.Fd{+v2, +q2, +b9, +n9, +todo}:
      (+gs, +x1) = hs_
      (+es, +x2) = x1
      (+cr2, +x3) = x2
      (+hbs, +x4) = x3
      (+ts, +x5) = x4
      (+ks_, +kps) = x5
      +od = {os : Od.Ord(1n, 56n, b3, n3, b4, n4, b8, n8, b9, n9, Nil{}, todo)}
      +lb = {ledger_fed(m, l, dm, ns0, Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9)), Nat.add(s0, Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3)))), Nat.add(c1, Nat.add(c2, c3)), gs0, gs, hl, lb0, debt, kps) : Ledger(m, Nat.add(l, dm), Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9)), Nat.add(s0, Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), gs)}
      +cb = {Fe.calm_on(Nat.is_le(5n, v2), gb, db, bb, ob, v2, {==}, ok) : Fe.Calm(db, v2, Fe.due_of(v2, gb, db, bb, ob))}
      settle_ok(Tr.mrun(56n, e, B.tick_of(B.later(clock), warm), Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, Nil{}, todo, 0n, False{}}), t, m, l, Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9)), Ln.held_k(Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(c1, Nat.add(c2, c3))), Ln.held_k(Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9)), Nat.add(c1, Nat.add(c2, c3))), gc, gs, s0, Nat.add(s0, Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3)))), Nat.add(c1, Nat.add(c2, c3)), dm, ga, da, ba, oa, gb, db, bb, ob, v1, v2, clock, warm, fault, hl, tc, ts, fo, cr1, cr2, ca, cb, A.le_refl(Ln.held_k(Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(c1, Nat.add(c2, c3)))), A.le_refl(Ln.held_k(Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9)), Nat.add(c1, Nat.add(c2, c3)))), la, lb, debt, cold_start(warm, Nat.add(Nat.add(a1, a2), a3), Two.size(b8), Two.size_most(b8), cold),
        Lp.run_ok(56n, B.tick_of(B.later(clock), warm), t, m, l, Tk1.until(B.later(clock)), Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9)), Ln.held_k(Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(c1, Nat.add(c2, c3))), Ln.held_k(Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9)), Nat.add(c1, Nat.add(c2, c3))), gc, gs, s0, Nat.add(s0, Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3)))), Nat.add(c1, Nat.add(c2, c3)), hl, Tk1.until_low(B.later(clock)), fires_zero(clock), tc, ts, A.le_add_r(Nat.mul(30n, Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8))), Nat.add(c1, Nat.add(c2, c3))), A.le_add_r(Nat.mul(30n, Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9))), Nat.add(c1, Nat.add(c2, c3))), e, hg, Tr.St{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, Nil{}, todo, 0n, False{}}, (c1, (c2, (c3, (0n, (0n, (0n, (0n, (ta, (ka, (tb, (kb, (ec, (es, ((ck1, {==}), ((ck2, {==}), ((ck3, {==}), ((fic, (hbc, (Inl{{==}}, (kc_, Kn.none_same(Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8))))))), ((fis, (hbs, (Inl{{==}}, (ks_, Kn.none_same(Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9))))))), (Inl{{==}}, ((A.le_refl(Nat.add(c1, Nat.add(c2, c3))), A.le_refl(Nat.add(c1, Nat.add(c2, c3)))), (Kn.none_same(Nat.add(s0, Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), (fa, (ra, (Kn.room_a_to(Tk1.until(B.later(clock)), Nat.add(ka, Nat.mul(3n, m1)), c1, Nat.add(ka, Nat.mul(3n, m1)), Nat.add(c1, 0n), A.le_refl(Nat.add(ka, Nat.mul(3n, m1))), A.le_add_r(c1, 0n), rma), (fb, (rb, (Kn.room_b_to(Tk1.until(B.later(clock)), Nat.add(kb, Nat.mul(2n, Nat.add(m2, m3))), c2, c3, Nat.add(kb, Nat.mul(2n, Nat.add(m2, m3))), Nat.add(c2, 0n), Nat.add(c3, 0n), A.le_refl(Nat.add(kb, Nat.mul(2n, Nat.add(m2, m3)))), A.le_add_r(c2, 0n), A.le_add_r(c3, 0n), rmb), (Inl{{==}}, (Inl{{==}}, (Inl{{==}}, ({==}, Od.ord_calm(56n, b3, n3, b4, n4, b8, n8, b9, n9, Nil{}, todo, od))))))))))))))))))))))))))))))))))

# What the sand inlet owes after its feed, less than an item. The feed comes after the lead's.
def All2(f1: Two.Fd, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +v2: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat) -> Data:
  match f1:
    case Two.Fd{v1, q1, b8, n8, +todo}:
      T.Le(Fe.due_of(Fe.lev(Two.mfill(9n, U32.is_le(M.gap(), lo9), M.ones(bb), 1n, v2, b9, n9, todo)), gb, db, bb, ob), db)

def tick1_ok(f1: Two.Fd, +t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +s0: Nat, +hl: T.Le(l, Nat.mul(3n, m)), +e: Tr.Gear, +hg: Lp.Geared(t, e), +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +lo8: U32, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +v2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +c1: Nat, +c2: Nat, +c3: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ck1: K.Clk(t, c1, p1), +ck2: K.Clk(t, c2, p2), +ck3: K.Clk(t, c3, p3), +cold: Either<&2, &2, M.Yes(warm), T.Le(Nat.add(Nat.add(a1, a2), a3), 0n)>, +fa: Two.Far_o(ta, b3, lo3), +ra: Kn.Reach_a(ta, 0n, Tk1.until(B.later(clock)), ka), +rma: Kn.Room_a(Tk1.until(B.later(clock)), Nat.add(ka, Nat.mul(3n, m1)), c1), +fb: Bt.Far_s(tb, b4, lo4), +rb: Kn.Reach_b(tb, 0n, Tk1.until(B.later(clock)), kb), +rmb: Kn.Room_b(Tk1.until(B.later(clock)), Nat.add(kb, Nat.mul(2n, Nat.add(m2, m3))), c2, c3), +debt: Ov1.Owe(m, dm, Nat.add(c1, Nat.add(c2, c3)), Nat.add(Nat.mul(30n, Nat.add(s0, Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), 927n)), +fo: {fault == False{} : Bool}, +fic: Ln.Fits(Tr.Pot{a1, a2, a3, fl}), +fis: Ln.Fits(Tr.Pot{s1, s2, s3, fs}), +nc0: Nat, +gc0: Nat, +la0: Ledger(m, dm, Nat.add(nc0, Nat.add(s0, Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), gc0), +ok1: T.Le(Fe.due_of(Fe.lev(f1), ga, da, ba, oa), da),
  +hc_: Ln.Fed_k(m, l, 1n+da, Nat.add(Nat.add(a1, a2), a3), Nat.add(c1, Nat.add(c2, c3)), lo8, Ln.stock_k(m, nc0, Nat.add(c1, Nat.add(c2, c3)), gc0), Fe.scaled(ga, da, ba, oa, f1)), +oc: Fedo8(b3, n3, b4, n4, b9, n9, f1),
  +gs: Nat, +es: Nat, +cb0: Fe.Calm(db, v2, ob), +ss: Store(m, l, db, ob, v2, gs, Tr.Pot{s1, s2, s3, fs}, b9, lo9, es, Nat.add(c1, Nat.add(c2, c3))), +lb0: Ledger(m, dm, Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9)), Nat.add(s0, Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), gs), +hn: T.Le(gb, db), +use2: T.Le(Nat.mul(l, 1n+db), Nat.mul(Nat.mul(30n, m), gb)),
  +ok2: All2(f1, gb, db, bb, ob, v2, b9, lo9, n9)) -> Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, Tr.mt1(f1, lo8, a1, a2, a3, fl, s1, s2, s3, fs, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11, e, B.tick_of(B.later(clock), warm), rb_(bb), v2, B.later(clock), fault)):
  match f1:
    case Two.Fd{+v1, +q1, +b8, +n8, +todo}:
      (+gc, +x1) = hc_
      (+ec, +x2) = x1
      (+cr1, +x3) = x2
      (+hbc, +x4) = x3
      (+tc, +x5) = x4
      (+kc_, +kpc) = x5
      (+sf, +y1) = ss
      (+cr, +y2) = y1
      (+top, +y3) = y2
      (+hbs, +y4) = y3
      (+he, +ks_) = y4
      +od = {oc : Od.Ord(1n, 56n, b3, n3, b4, n4, b8, n8, b9, n9, Nil{}, todo)}
      +la = {ledger_fed(m, l, dm, nc0, Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(s0, Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3)))), Nat.add(c1, Nat.add(c2, c3)), gc0, gc, hl, la0, debt, kpc) : Ledger(m, Nat.add(l, dm), Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(s0, Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), gc)}
      +ca = {Fe.calm_on(Nat.is_le(5n, v1), ga, da, ba, oa, v1, {==}, ok1) : Fe.Calm(da, v1, Fe.due_of(v1, ga, da, ba, oa))}
      +ok3 = {ok2 : T.Le(Fe.due_of(Fe.lev(Two.mfill(9n, U32.is_le(M.gap(), lo9), M.ones(bb), 1n, v2, b9, n9, todo)), gb, db, bb, ob), db)}
      tick2_ok(Two.mfill(9n, U32.is_le(M.gap(), lo9), M.ones(bb), 1n, v2, b9, n9, todo), t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, hl, e, hg, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, lo9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, v1, clock, warm, fault, c1, c2, c3, ta, ka, tb, kb, ck1, ck2, ck3, cold, fa, ra, rma, fb, rb, rmb, debt, fo, fic, fis, ec, gc, cr1, hbc, tc, kc_, la, ca, Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9)), gs, lb0, ok3,
        feed_any(m, l, gb, db, bb, ob, v2, Nat.add(Nat.add(s1, s2), s3), Nat.add(c1, Nat.add(c2, c3)), lo9, 9n, b9, n9, todo, gs, es, hn, cb0, hl, ok3, use2, cr, hbs, he, top, ks_, Fe.pick(bb, gb, db, ob, v2)),
        fedo9_ok(b3, n3, b4, n4, b8, n8, U32.is_le(M.gap(), lo9), M.ones(bb), 1n, v2, b9, n9, todo, od))

def store_fits(+m: Nat, +l: Nat, +p: Nat, +o: Nat, +v: Nat, +g: Nat, +k: Tr.Pot, +b: Two.Pos, +lo: U32, +e: Nat, +c: Nat, +h: Store(m, l, p, o, v, g, k, b, lo, e, c)) -> Ln.Fits(k):
  (+a, +b1) = h
  a

def tick0_ok(+t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +s0: Nat, +hl: T.Le(l, Nat.mul(3n, m)), +e: Tr.Gear, +hg: Lp.Geared(t, e), +hn1: T.Le(ga, da), +hn2: T.Le(gb, db), +use1: T.Le(Nat.mul(l, 1n+da), Nat.mul(Nat.mul(30n, m), ga)), +use2: T.Le(Nat.mul(l, 1n+db), Nat.mul(Nat.mul(30n, m), gb)), +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +order: +List<Nat>, +v1: Nat, +v2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +c1: Nat, +c2: Nat, +c3: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ec: Nat, +es: Nat, +gc: Nat, +gs: Nat,
  +ok1: T.Le(Fe.due_of(Fe.lev(Two.mfill(8n, U32.is_le(M.gap(), lo8), M.ones(ba), 1n, v1, b8, n8, order)), ga, da, ba, oa), da), +ok2: All2(Two.mfill(8n, U32.is_le(M.gap(), lo8), M.ones(ba), 1n, v1, b8, n8, order), gb, db, bb, ob, v2, b9, lo9, n9),
  +ck1: K.Clk(t, c1, p1), +ck2: K.Clk(t, c2, p2), +ck3: K.Clk(t, c3, p3), +ca: Fe.Calm(da, v1, oa), +cb: Fe.Calm(db, v2, ob), +sc: Store(m, l, da, oa, v1, gc, Tr.Pot{a1, a2, a3, fl}, b8, lo8, ec, Nat.add(c1, Nat.add(c2, c3))), +ss: Store(m, l, db, ob, v2, gs, Tr.Pot{s1, s2, s3, fs}, b9, lo9, es, Nat.add(c1, Nat.add(c2, c3))), +la: Ledger(m, dm, Nat.add(Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), Nat.add(s0, Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), gc), +lb: Ledger(m, dm, Nat.add(Nat.add(Nat.add(Nat.add(s1, s2), s3), Two.size(b9)), Nat.add(s0, Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), gs), +cold: Either<&2, &2, M.Yes(warm), T.Le(Nat.add(Nat.add(a1, a2), a3), 0n)>, +fa: Two.Far_o(ta, b3, lo3), +ra: Kn.Reach_a(ta, 0n, Tk1.until(B.later(clock)), ka), +rma: Kn.Room_a(Tk1.until(B.later(clock)), Nat.add(ka, Nat.mul(3n, m1)), c1), +fb: Bt.Far_s(tb, b4, lo4), +rb: Kn.Reach_b(tb, 0n, Tk1.until(B.later(clock)), kb), +rmb: Kn.Room_b(Tk1.until(B.later(clock)), Nat.add(kb, Nat.mul(2n, Nat.add(m2, m3))), c2, c3), +debt: Ov1.Owe(m, dm, Nat.add(c1, Nat.add(c2, c3)), Nat.add(Nat.mul(30n, Nat.add(s0, Nat.add(Nat.add(Two.size(b3), Two.size(b4)), Nat.add(m1, Nat.add(m2, m3))))), 927n)), +fo: {fault == False{} : Bool}, +od: Od.Ord(1n, 56n, b3, n3, b4, n4, b8, n8, b9, n9, Nil{}, order)) -> Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, Tr.mtick(e, rb_(ba), rb_(bb), Tr.U{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, order, v1, v2, clock, warm, fault})):
  (+fic, +y1) = sc
  (+cr, +y2) = y1
  (+top, +y3) = y2
  (+hbc, +y4) = y3
  (+he, +kc_) = y4
  tick1_ok(Two.mfill(8n, U32.is_le(M.gap(), lo8), M.ones(ba), 1n, v1, b8, n8, order), t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, hl, e, hg, a1, a2, a3, fl, s1, s2, s3, fs, lo8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, v2, clock, warm, fault, c1, c2, c3, ta, ka, tb, kb, ck1, ck2, ck3, cold, fa, ra, rma, fb, rb, rmb, debt, fo, fic, store_fits(m, l, db, ob, v2, gs, Tr.Pot{s1, s2, s3, fs}, b9, lo9, es, Nat.add(c1, Nat.add(c2, c3)), ss), Nat.add(Nat.add(Nat.add(a1, a2), a3), Two.size(b8)), gc, la, ok1,
    feed_any(m, l, ga, da, ba, oa, v1, Nat.add(Nat.add(a1, a2), a3), Nat.add(c1, Nat.add(c2, c3)), lo8, 8n, b8, n8, order, gc, ec, hn1, ca, hl, ok1, use1, cr, hbc, he, top, kc_, Fe.pick(ba, ga, da, oa, v1)),
    fedo8_ok(b3, n3, b4, n4, b9, n9, U32.is_le(M.gap(), lo8), M.ones(ba), 1n, v1, b8, n8, order, od), gs, es, cb, ss, lb, hn2, use2, ok2)

# A tick keeps the state, whatever comes, in any order of the kilns' neighbours and both timings.
def tick_ok(+t: M.Timing, +m: Nat, +l: Nat, +dm: Nat, +ga: Nat, +da: Nat, +ba: Bool, +oa: Nat, +gb: Nat, +db: Nat, +bb: Bool, +ob: Nat, +s0: Nat, +hl: T.Le(l, Nat.mul(3n, m)), +e: Tr.Gear, +hg: Lp.Geared(t, e), +hn1: T.Le(ga, da), +hn2: T.Le(gb, db), +use1: T.Le(Nat.mul(l, 1n+da), Nat.mul(Nat.mul(30n, m), ga)), +use2: T.Le(Nat.mul(l, 1n+db), Nat.mul(Nat.mul(30n, m), gb)), +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +b8: Two.Pos, +lo8: U32, +n8: Nat, +b9: Two.Pos, +lo9: U32, +n9: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +m3: Nat, +p3: U32, +t3: Nat, +b3: Two.Pos, +lo3: U32, +n3: Nat, +b4: Two.Pos, +lo4: U32, +n4: Nat, +n10: Nat, +n11: Nat, +order: +List<Nat>, +v1: Nat, +v2: Nat, +clock: Nat, +warm: Bool, +fault: Bool, +c1: Nat, +c2: Nat, +c3: Nat, +ta: Nat, +ka: Nat, +tb: Nat, +kb: Nat, +ec: Nat, +es: Nat, +gc: Nat, +gs: Nat,
  +ok1: T.Le(Fe.due_of(Fe.lev(Two.mfill(8n, U32.is_le(M.gap(), lo8), M.ones(ba), 1n, v1, b8, n8, order)), ga, da, ba, oa), da), +ok2: All2(Two.mfill(8n, U32.is_le(M.gap(), lo8), M.ones(ba), 1n, v1, b8, n8, order), gb, db, bb, ob, v2, b9, lo9, n9),
  +hy: State(t, m, l, dm, da, db, oa, ob, s0, c1, c2, c3, ta, ka, tb, kb, ec, es, gc, gs, Tr.U{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, order, v1, v2, clock, warm, fault})) -> Ticked(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, Tr.mtick(e, rb_(ba), rb_(bb), Tr.U{Tr.Z{Tr.Pot{a1, a2, a3, fl}, Tr.Pot{s1, s2, s3, fs}, Tr.Bl{b8, lo8, n8}, Tr.Bl{b9, lo9, n9}, Tr.Kl{m1, p1, t1}, Tr.Kl{m2, p2, t2}, Tr.Kl{m3, p3, t3}, Tr.Bl{b3, lo3, n3}, Tr.Bl{b4, lo4, n4}, n10, n11}, order, v1, v2, clock, warm, fault})):
  (+ck1, +i0) = hy
  (+ck2, +i1) = i0
  (+ck3, +i2) = i1
  (+ca, +i3) = i2
  (+cb, +i4) = i3
  (+sc, +i5) = i4
  (+ss, +i6) = i5
  (+la, +i7) = i6
  (+lb, +i8) = i7
  (+cold, +i9) = i8
  (+fa, +i10) = i9
  (+ra, +i11) = i10
  (+rma, +i12) = i11
  (+fb, +i13) = i12
  (+rb, +i14) = i13
  (+rmb, +i15) = i14
  (+debt, +i16) = i15
  (+fo, +od) = i16
  tick0_ok(t, m, l, dm, ga, da, ba, oa, gb, db, bb, ob, s0, hl, e, hg, hn1, hn2, use1, use2, a1, a2, a3, fl, s1, s2, s3, fs, b8, lo8, n8, b9, lo9, n9, m1, p1, t1, m2, p2, t2, m3, p3, t3, b3, lo3, n3, b4, lo4, n4, n10, n11, order, v1, v2, clock, warm, fault, c1, c2, c3, ta, ka, tb, kb, ec, es, gc, gs, ok1, ok2, ck1, ck2, ck3, ca, cb, sc, ss, la, lb, cold, fa, ra, rma, fb, rb, rmb, debt, fo, od)
