import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./WeaverOrder.bend as Or
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The counts of the update order of the 4x3 with two weavers (WeaverPair.bend).
# ua, ub: visits to come of the weavers. ul, us, uo: of the belts 6 to 8.
# vl to vo: 1 if that belt is in the order. s: how many belts sleep. o: steps to spare.
# Written by explore/phase/gen_pairorder.py and fill.py.

def Ord(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vo: Nat, +s: Nat, +o: Nat) -> Data:
  M.Both(Or.Seat(Tu.Of{0n}, done, todo, 1n, ua), M.Both(Or.Seat(Tu.Of{1n}, done, todo, 1n, ub), M.Both(Or.Seat(Tu.Of{6n}, done, todo, vl, ul), M.Both(Or.Seat(Tu.Of{7n}, done, todo, vs, us), M.Both(Or.Seat(Tu.Of{8n}, done, todo, vo, uo), M.Both(Or.Seat(Tu.Past{12n}, done, todo, 0n, 0n), M.Both(Or.Room(done, todo, s, 12n), Or.Fuel(todo, o, f))))))))

# A block is visited and stays in the order.
def ord_go(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +wa: Nat, +wb: Nat, +wl: Nat, +ws: Nat, +wo: Nat, +vl: Nat, +vs: Nat, +vo: Nat, +s: Nat, +o: Nat, +o2: Nat, h: Ord(1n+f, done, Con{i, rest}, ua, ub, ul, us, uo, vl, vs, vo, s, o),
  +ga: {ua == Nat.add(Tu.one(Tu.Of{0n}, i), wa) : Nat}, +gb: {ub == Nat.add(Tu.one(Tu.Of{1n}, i), wb) : Nat}, +gl: {ul == Nat.add(Tu.one(Tu.Of{6n}, i), wl) : Nat}, +gs: {us == Nat.add(Tu.one(Tu.Of{7n}, i), ws) : Nat}, +go: {uo == Nat.add(Tu.one(Tu.Of{8n}, i), wo) : Nat}, +gp: {0n == Tu.one(Tu.Past{12n}, i) : Nat}, +gz: T.Le(o2, 1n+o)) -> Ord(f, Con{i, done}, rest, wa, wb, wl, ws, wo, vl, vs, vo, s, o2):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (ho, r4) = r3
  (hp, r5) = r4
  (hr, hf) = r5
  (Or.seat_go(Tu.Of{0n}, i, done, rest, 1n, ua, wa, ha, ga), (Or.seat_go(Tu.Of{1n}, i, done, rest, 1n, ub, wb, hb, gb), (Or.seat_go(Tu.Of{6n}, i, done, rest, vl, ul, wl, hl, gl), (Or.seat_go(Tu.Of{7n}, i, done, rest, vs, us, ws, hs, gs), (Or.seat_go(Tu.Of{8n}, i, done, rest, vo, uo, wo, ho, go), (Or.seat_go(Tu.Past{12n}, i, done, rest, 0n, 0n, 0n, hp, (%gp : {0n == Nat.add(_, 0n) : Nat}; {==})), (Or.room_go(i, done, rest, s, 12n, hr), Or.fuel_go(i, rest, o, o2, f, hf, gz))))))))

# A belt is visited and falls asleep.
def ord_nap(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +wa: Nat, +wb: Nat, +wl: Nat, +ws: Nat, +wo: Nat, +vl: Nat, +vs: Nat, +vo: Nat, +zl: Nat, +zs: Nat, +zo: Nat, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Ord(1n+f, done, Con{i, rest}, ua, ub, ul, us, uo, vl, vs, vo, s, o),
  +ga: {ua == Nat.add(Tu.one(Tu.Of{0n}, i), wa) : Nat}, +gb: {ub == Nat.add(Tu.one(Tu.Of{1n}, i), wb) : Nat}, +gl: {ul == Nat.add(Tu.one(Tu.Of{6n}, i), wl) : Nat}, +gs: {us == Nat.add(Tu.one(Tu.Of{7n}, i), ws) : Nat}, +go: {uo == Nat.add(Tu.one(Tu.Of{8n}, i), wo) : Nat}, +gp: {0n == Tu.one(Tu.Past{12n}, i) : Nat}, +ea: {1n == Nat.add(Tu.one(Tu.Of{0n}, i), 1n) : Nat}, +eb: {1n == Nat.add(Tu.one(Tu.Of{1n}, i), 1n) : Nat}, +el: {vl == Nat.add(Tu.one(Tu.Of{6n}, i), zl) : Nat}, +es: {vs == Nat.add(Tu.one(Tu.Of{7n}, i), zs) : Nat}, +eo: {vo == Nat.add(Tu.one(Tu.Of{8n}, i), zo) : Nat}, +gy: T.Le(s2, 1n+s), +gz: T.Le(o2, 1n+o)) -> Ord(f, done, M.swap(rest), wa, wb, wl, ws, wo, zl, zs, zo, s2, o2):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (ho, r4) = r3
  (hp, r5) = r4
  (hr, hf) = r5
  +p = {(%gp : {0n == Nat.add(_, 0n) : Nat}; {==}) : {0n == Nat.add(Tu.one(Tu.Past{12n}, i), 0n) : Nat}}
  (Or.seat_nap(Tu.Of{0n}, i, done, rest, 1n, ua, wa, 1n, ha, ga, ea), (Or.seat_nap(Tu.Of{1n}, i, done, rest, 1n, ub, wb, 1n, hb, gb, eb), (Or.seat_nap(Tu.Of{6n}, i, done, rest, vl, ul, wl, zl, hl, gl, el), (Or.seat_nap(Tu.Of{7n}, i, done, rest, vs, us, ws, zs, hs, gs, es), (Or.seat_nap(Tu.Of{8n}, i, done, rest, vo, uo, wo, zo, ho, go, eo), (Or.seat_nap(Tu.Past{12n}, i, done, rest, 0n, 0n, 0n, 0n, hp, p, p), (Or.room_nap(i, done, rest, s, s2, 12n, hr, gy), Or.fuel_nap(i, rest, o, o2, f, hf, gz))))))))

def fuel_wake(+woke: Bool, +j: Nat, +rest: +List<Nat>, +o: Nat, +o2: Nat, +f: Nat, +h: Or.Fuel(rest, o, f), +g: T.Le(Nat.add(Nat.mul(2n, M.ones(woke)), o2), o)) -> Or.Fuel(M.wake(woke, j, rest), o2, f):
  %Equal.sym(Nat, Tu.tally(M.wake(woke, j, rest), Tu.Each{}), Nat.add(Tu.tally(rest, Tu.Each{}), Nat.mul(M.ones(woke), 1n)), Tu.tally_wake(woke, j, rest, Tu.Each{})) : T.Le(Nat.add(Nat.mul(2n, _), o2), f)
  %Equal.sym(Nat, Nat.mul(M.ones(woke), 1n), M.ones(woke), A.mul_one(M.ones(woke))) : T.Le(Nat.add(Nat.mul(2n, Nat.add(Tu.tally(rest, Tu.Each{}), _)), o2), f)
  T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}}, T.V{2n}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{4n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.K{0n}}}, T.V{2n}}, T.V{4n}}], [Tu.tally(rest, Tu.Each{}), M.ones(woke), o2, f, o], (h, (g, Unit{})), {==})

# Belt 6 gets an item, and wakes if it slept.
def ord_wake_6(+woke: Bool, +f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vo: Nat, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uo, vl, vs, vo, s, o), +gy: T.Le(Nat.add(M.ones(woke), s2), s), +gz: T.Le(Nat.add(Nat.mul(2n, M.ones(woke)), o2), o)) ->
    Ord(f, done, M.wake(woke, 6n, todo), ua, ub, Nat.add(ul, M.ones(woke)), us, uo, Nat.add(vl, M.ones(woke)), vs, vo, s2, o2):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (ho, r4) = r3
  (hp, r5) = r4
  (hr, hf) = r5
  (Or.none_more(Tu.Of{0n}, woke, 6n, done, todo, 1n, ua, {==}, ha), (Or.none_more(Tu.Of{1n}, woke, 6n, done, todo, 1n, ub, {==}, hb), (Or.one_more(woke, 6n, done, todo, vl, ul, {==}, hl), (Or.none_more(Tu.Of{7n}, woke, 6n, done, todo, vs, us, {==}, hs), (Or.none_more(Tu.Of{8n}, woke, 6n, done, todo, vo, uo, {==}, ho), (Or.none_more(Tu.Past{12n}, woke, 6n, done, todo, 0n, 0n, {==}, hp), (Or.room_wake(woke, 6n, done, todo, s, s2, 12n, hr, gy), fuel_wake(woke, 6n, todo, o, o2, f, hf, gz))))))))

# Belt 7 gets an item, and wakes if it slept.
def ord_wake_7(+woke: Bool, +f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vo: Nat, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uo, vl, vs, vo, s, o), +gy: T.Le(Nat.add(M.ones(woke), s2), s), +gz: T.Le(Nat.add(Nat.mul(2n, M.ones(woke)), o2), o)) ->
    Ord(f, done, M.wake(woke, 7n, todo), ua, ub, ul, Nat.add(us, M.ones(woke)), uo, vl, Nat.add(vs, M.ones(woke)), vo, s2, o2):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (ho, r4) = r3
  (hp, r5) = r4
  (hr, hf) = r5
  (Or.none_more(Tu.Of{0n}, woke, 7n, done, todo, 1n, ua, {==}, ha), (Or.none_more(Tu.Of{1n}, woke, 7n, done, todo, 1n, ub, {==}, hb), (Or.none_more(Tu.Of{6n}, woke, 7n, done, todo, vl, ul, {==}, hl), (Or.one_more(woke, 7n, done, todo, vs, us, {==}, hs), (Or.none_more(Tu.Of{8n}, woke, 7n, done, todo, vo, uo, {==}, ho), (Or.none_more(Tu.Past{12n}, woke, 7n, done, todo, 0n, 0n, {==}, hp), (Or.room_wake(woke, 7n, done, todo, s, s2, 12n, hr, gy), fuel_wake(woke, 7n, todo, o, o2, f, hf, gz))))))))

# Belt 8 gets an item, and wakes if it slept.
def ord_wake_8(+woke: Bool, +f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vo: Nat, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uo, vl, vs, vo, s, o), +gy: T.Le(Nat.add(M.ones(woke), s2), s), +gz: T.Le(Nat.add(Nat.mul(2n, M.ones(woke)), o2), o)) ->
    Ord(f, done, M.wake(woke, 8n, todo), ua, ub, ul, us, Nat.add(uo, M.ones(woke)), vl, vs, Nat.add(vo, M.ones(woke)), s2, o2):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (ho, r4) = r3
  (hp, r5) = r4
  (hr, hf) = r5
  (Or.none_more(Tu.Of{0n}, woke, 8n, done, todo, 1n, ua, {==}, ha), (Or.none_more(Tu.Of{1n}, woke, 8n, done, todo, 1n, ub, {==}, hb), (Or.none_more(Tu.Of{6n}, woke, 8n, done, todo, vl, ul, {==}, hl), (Or.none_more(Tu.Of{7n}, woke, 8n, done, todo, vs, us, {==}, hs), (Or.one_more(woke, 8n, done, todo, vo, uo, {==}, ho), (Or.none_more(Tu.Past{12n}, woke, 8n, done, todo, 0n, 0n, {==}, hp), (Or.room_wake(woke, 8n, done, todo, s, s2, 12n, hr, gy), fuel_wake(woke, 8n, todo, o, o2, f, hf, gz))))))))

def seat_0(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vo: Nat, +s: Nat, +o: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uo, vl, vs, vo, s, o)) -> Or.Seat(Tu.Of{0n}, done, todo, 1n, ua):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (ho, r4) = r3
  (hp, r5) = r4
  (hr, hf) = r5
  ha

def seat_1(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vo: Nat, +s: Nat, +o: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uo, vl, vs, vo, s, o)) -> Or.Seat(Tu.Of{1n}, done, todo, 1n, ub):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (ho, r4) = r3
  (hp, r5) = r4
  (hr, hf) = r5
  hb

def seat_6(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vo: Nat, +s: Nat, +o: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uo, vl, vs, vo, s, o)) -> Or.Seat(Tu.Of{6n}, done, todo, vl, ul):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (ho, r4) = r3
  (hp, r5) = r4
  (hr, hf) = r5
  hl

def seat_7(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vo: Nat, +s: Nat, +o: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uo, vl, vs, vo, s, o)) -> Or.Seat(Tu.Of{7n}, done, todo, vs, us):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (ho, r4) = r3
  (hp, r5) = r4
  (hr, hf) = r5
  hs

def seat_8(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vo: Nat, +s: Nat, +o: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uo, vl, vs, vo, s, o)) -> Or.Seat(Tu.Of{8n}, done, todo, vo, uo):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (ho, r4) = r3
  (hp, r5) = r4
  (hr, hf) = r5
  ho

def ord_past(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vo: Nat, +s: Nat, +o: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uo, vl, vs, vo, s, o)) -> Or.Cnt(Tu.Past{12n}, done, todo, 0n):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (ho, r4) = r3
  (hp, rr) = r4
  (g1, g2) = hp
  g1

def ord_fuel(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vo: Nat, +s: Nat, +o: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uo, vl, vs, vo, s, o)) -> Or.Fuel(todo, o, f):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (ho, r4) = r3
  (hp, r5) = r4
  (hr, hf) = r5
  hf

# Fewer sleepers, or fewer steps to spare.
def ord_less(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vo: Nat, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uo, vl, vs, vo, s, o), +g: T.Le(s2, s), +k: T.Le(o2, o)) -> Ord(f, done, todo, ua, ub, ul, us, uo, vl, vs, vo, s2, o2):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (ho, r4) = r3
  (hp, r5) = r4
  (hr, hf) = r5
  (ha, (hb, (hl, (hs, (ho, (hp, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{12n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.K{12n}}, T.Claim{T.V{2n}, T.V{3n}}], [Tu.tally(done, Tu.Each{}), Tu.tally(todo, Tu.Each{}), s2, s], (hr, (g, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{3n}}, T.V{2n}}, T.Claim{T.V{1n}, T.V{3n}}], [Tu.tally(todo, Tu.Each{}), o2, f, o], (hf, (k, Unit{})), {==}))))))))
