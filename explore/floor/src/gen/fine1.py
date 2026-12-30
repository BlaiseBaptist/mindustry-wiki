import os,re
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')
s=open(D+'/FloorKind.src').read()
i=s.index("def bare(c: G.Cell)"); j=s.index("def lose_ok(")
head='''import Base
import ./Arith.bend as A
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./FloorRoom.bend as R
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# What holds of every cell of a plant under Nominal timing (GenBlocks), if all
# its machines are of one kind: a machine's progress is a whole number of ticks
# below its craft time, and a plastanium conveyor that isn't ready is empty.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# The kind of machine: what it makes, how many at a time, the ticks of a craft
# and the bound of its progress.
type Orb is Data:
  Orb{goal: Nat, count: Nat, ticks: Nat, whole: U32}

# p is one of the numbers below n.
def among(n: Nat, +p: U32) -> Bool:
  match n:
    case 0n:
      False{}
    case 1n++m:
      Bool.or(U32.is_eq(p, U32.from_nat(m)), among(m, p))

def is_kind(m: G.Maker, k: Orb) -> Bool:
  match m k:
    case G.Maker{name, size, cost, power, tk, gain, wh, cap, fill, needs, makes, cn} Orb{goal, count, ticks, whole}:
          Bool.and(Nat.is_eq(makes, goal), Bool.and(Nat.is_eq(cn, count), U32.is_eq(wh, whole)))

def in_time(k: Orb, +p: U32) -> Bool:
  match k:
    case Orb{goal, count, +ticks, whole}:
      among(ticks, p)

def fine(c: G.Cell, +k: Orb) -> Bool:
  match c:
    case G.Craft{m, held, p, turn}:
      Bool.and(is_kind(m, k), in_time(k, p))
    case G.Tray{last, count, full, cool, warm, turn}:
      Bool.or(full, Nat.is_eq(count, 0n))
    case o:
      True{}

def clean(cs: +List<G.Cell>, +k: Orb) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{c, r}:
      Bool.and(fine(c, k), clean(r, k))

def Fit(+w: G.Work, +k: Orb) -> Data:
  Yes(clean(G.cells_of(w), k))

def fits(+i: Maybe<&2, Nat>, c: G.Cell, +k: Orb) -> Bool:
  fine(c, k)

def fits_at(+i: Maybe<&2, Nat>, c: Maybe<&2, G.Cell>, +k: Orb) -> Bool:
  match c:
    case None{}:
      True{}
    case Some{d}:
      fine(d, k)

def okay(+i: Maybe<&2, Nat>, +k: Orb) -> Yes(True{}):
  {==}

def seen_any(cs: +List<G.Cell>, j: Nat, +i: Maybe<&2, Nat>, +k: Orb, +y: Yes(clean(cs, k))) -> Yes(fits_at(i, List.get(&2, G.Cell, cs, j), k)):
  match cs j:
    case Nil{} j:
      {==}
    case Con{+c, +r} 0n:
      R.and_l(fine(c, k), clean(r, k), y)
    case Con{+c, +r} 1n+p:
      seen_any(r, p, i, k, R.and_r(fine(c, k), clean(r, k), y))

def seen_at(+cs: +List<G.Cell>, +j: Nat, +k: Orb, +y: Yes(clean(cs, k))) -> Yes(fits_at(Some{j}, List.get(&2, G.Cell, cs, j), k)):
  seen_any(cs, j, Some{j}, k, y)

def seen(+cs: +List<G.Cell>, i: Maybe<&2, Nat>, +k: Orb, y: Yes(clean(cs, k))) -> Yes(fits_at(i, G.cell_at(cs, i), k)):
  match i:
    case None{}:
      {==}
    case Some{+j}:
      seen_at(cs, j, k, y)

def set_clean(cs: +List<G.Cell>, i: Nat, +k: Orb, +c: G.Cell, +y: Yes(clean(cs, k)), +o: Yes(fine(c, k))) -> Yes(clean(List.set(&2, G.Cell, cs, i, c), k)):
  match cs i:
    case Nil{} i:
      y
    case Con{+d, +r} 0n:
      R.and_i(fine(c, k), clean(r, k), o, R.and_r(fine(d, k), clean(r, k), y))
    case Con{+d, +r} 1n+p:
      R.and_i(fine(d, k), clean(List.set(&2, G.Cell, r, p, c), k), R.and_l(fine(d, k), clean(r, k), y), set_clean(r, p, k, c, R.and_r(fine(d, k), clean(r, k), y), o))

# ---- The clock of a craft ----

def next(+p: U32) -> U32:
  M.rounded((p + 1 : U32))

# After a tick's work the progress is below the craft time again.
def goes_on(under: Bool, +q: U32, +full: U32, +ticks: Nat, +whole: U32) -> Bool:
  match under:
    case True{}:
      among(ticks, M.lower(q, whole))
    case False{}:
      among(ticks, M.lower((q - full : U32), whole))

def clock_go(n: Nat, +ticks: Nat, +whole: U32) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(goes_on(U32.is_lt(next(U32.from_nat(m)), U32.from_nat(ticks)), next(U32.from_nat(m)), U32.from_nat(ticks), ticks, whole), clock_go(m, ticks, whole))

def clock(k: Orb) -> Bool:
  match k:
    case Orb{goal, count, +ticks, +whole}:
      clock_go(ticks, ticks, whole)

def clock_at(n: Nat, +p: U32, +ticks: Nat, +whole: U32, h: Yes(among(n, p)), +y: Yes(clock_go(n, ticks, whole))) -> Yes(goes_on(U32.is_lt(next(p), U32.from_nat(ticks)), next(p), U32.from_nat(ticks), ticks, whole)):
  match n:
    case 0n:
      Empty.absurd(Yes(goes_on(U32.is_lt(next(p), U32.from_nat(ticks)), next(p), U32.from_nat(ticks), ticks, whole)), M.clash(h))
    case 1n++m:
      +q = {U32.from_nat(m) : U32}
      +a = {goes_on(U32.is_lt(next(q), U32.from_nat(ticks)), next(q), U32.from_nat(ticks), ticks, whole) : Bool}
      T.either(U32.is_eq(p, q), among(m, p), Yes(goes_on(U32.is_lt(next(p), U32.from_nat(ticks)), next(p), U32.from_nat(ticks), ticks, whole)), h,
        e => %Equal.sym(U32, p, q, M.u32_sound(p, q, e)) : Yes(goes_on(U32.is_lt(next(_), U32.from_nat(ticks)), next(_), U32.from_nat(ticks), ticks, whole))
          R.and_l(a, clock_go(m, ticks, whole), y),
        z => clock_at(m, p, ticks, whole, z, R.and_r(a, clock_go(m, ticks, whole), y)))

# The machine's own speed is one step a tick, for as many steps as a craft has.
# What stands outside takes what the machine makes.
def timed(p: Maybe<&2, G.Part>, +k: Orb) -> Bool:
  match p:
    case Some{G.Oven{powered, late, gain, full, near}}:
      match k:
        case Orb{goal, count, ticks, whole}:
          Bool.and(U32.is_eq(gain, 1), U32.is_eq(full, U32.from_nat(ticks)))
    case Some{G.Sink{want}}:
      match k:
        case Orb{goal, count, ticks, whole}:
          Nat.is_eq(want, goal)
    case o:
      True{}

def all_timed(ps: +List<G.Part>, +k: Orb) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, r}:
      Bool.and(timed(Some{p}, k), all_timed(r, k))

def timed_at(ps: +List<G.Part>, i: Nat, +k: Orb, +y: Yes(all_timed(ps, k))) -> Yes(timed(List.get(&2, G.Part, ps, i), k)):
  match ps i:
    case Nil{} i:
      {==}
    case Con{+p, +r} 0n:
      R.and_l(timed(Some{p}, k), all_timed(r, k), y)
    case Con{+p, +r} 1n+j:
      timed_at(r, j, k, R.and_r(timed(Some{p}, k), all_timed(r, k), y))

def whole_kind(m: G.Maker, +goal: Nat, +count: Nat, +ticks: Nat, +whole: U32, +y: Yes(is_kind(m, Orb{goal, count, ticks, whole}))) -> {G.whole_of(m) == whole : U32}:
  match m:
    case G.Maker{name, size, cost, power, tk, gain, +wh, cap, fill, needs, +makes, +cn}:
      M.u32_sound(wh, whole, R.and_r(Nat.is_eq(cn, count), U32.is_eq(wh, whole), R.and_r(Nat.is_eq(makes, goal), Bool.and(Nat.is_eq(cn, count), U32.is_eq(wh, whole)), y)))

def makes_kind(m: G.Maker, +goal: Nat, +count: Nat, +ticks: Nat, +whole: U32, +y: Yes(is_kind(m, Orb{goal, count, ticks, whole}))) -> {G.makes_of(m) == goal : Nat}:
  match m:
    case G.Maker{name, size, cost, power, tk, gain, +wh, cap, fill, needs, +makes, +cn}:
      A.eq_of_is_eq(makes, goal, R.and_l(Nat.is_eq(makes, goal), Bool.and(Nat.is_eq(cn, count), U32.is_eq(wh, whole)), y))

def count_kind(m: G.Maker, +goal: Nat, +count: Nat, +ticks: Nat, +whole: U32, +y: Yes(is_kind(m, Orb{goal, count, ticks, whole}))) -> {G.count_of(m) == count : Nat}:
  match m:
    case G.Maker{name, size, cost, power, tk, gain, +wh, cap, fill, needs, +makes, +cn}:
      A.eq_of_is_eq(cn, count, R.and_l(Nat.is_eq(cn, count), U32.is_eq(wh, whole), R.and_r(Nat.is_eq(makes, goal), Bool.and(Nat.is_eq(cn, count), U32.is_eq(wh, whole)), y)))

def then_go(under: Bool, +q: U32, +full: U32, k: Orb, m: G.Maker) -> Bool:
  match under:
    case True{}:
      in_time(k, M.lower(q, G.whole_of(m)))
    case False{}:
      in_time(k, M.lower((q - full : U32), G.whole_of(m)))

def same_go(under: Bool, +q: U32, +full: U32, +goal: Nat, +count: Nat, +ticks: Nat, +whole: U32, +m: G.Maker, e: {G.whole_of(m) == whole : U32}, y: Yes(goes_on(under, q, full, ticks, whole))) -> Yes(then_go(under, q, full, Orb{goal, count, ticks, whole}, m)):
  match under:
    case True{}:
      %Equal.sym(U32, G.whole_of(m), whole, e) : Yes(among(ticks, M.lower(q, _)))
      y
    case False{}:
      %Equal.sym(U32, G.whole_of(m), whole, e) : Yes(among(ticks, M.lower((q - full : U32), _)))
      y

# A tick of craft keeps the clock.
def tick_time(k: Orb, +m: G.Maker, +p: U32, +gain: U32, +full: U32, +ck: Yes(clock(k)), +km: Yes(is_kind(m, k)), +kp: Yes(in_time(k, p)), +g: {gain == 1 : U32}, +f: {full == full_at(k) : U32}) ->
    Yes(then_go(U32.is_lt(M.rounded((p + gain : U32)), full), M.rounded((p + gain : U32)), full, k, m)):
  match k:
    case Orb{+goal, +count, +ticks, +whole}:
      +k = {Orb{goal, count, ticks, whole} : Orb}
      %Equal.sym(U32, gain, 1, g) : Yes(then_go(U32.is_lt(M.rounded((p + _ : U32)), full), M.rounded((p + _ : U32)), full, k, m))
      %Equal.sym(U32, full, U32.from_nat(ticks), f) : Yes(then_go(U32.is_lt(next(p), _), next(p), _, k, m))
      same_go(U32.is_lt(next(p), U32.from_nat(ticks)), next(p), U32.from_nat(ticks), goal, count, ticks, whole, m, whole_kind(m, goal, count, ticks, whole, km), clock_at(ticks, p, ticks, whole, kp, ck))

'''
head=head.replace("# A tick of craft keeps the clock.","""def full_at(k: Orb) -> U32:
  match k:
    case Orb{goal, count, ticks, whole}:
      U32.from_nat(ticks)

# A tick of craft keeps the clock.""")
s=s[j:].replace("+k: Nat","+k: Orb")
# trees with several names k: Nat are fine
def sub(a,b,n=1):
    global s
    assert s.count(a)>=1,a
    s=s.replace(a,b) if n==0 else s.replace(a,b,n)
E="+e: Yes(Bool.or(Bool.not(Nat.is_eq(i, k)), False{}))"
s=s.replace("def crafted_ok(out: Maybe<&2, G.Sent>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +i: Nat, +k: Orb, "+E,"def crafted_ok(out: Maybe<&2, G.Sent>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +i: Nat, +k: Orb, +e: Yes(Bool.and(is_kind(m, k), in_time(k, p)))")
s=s.replace("+w: G.Work, +i: Nat, +k: Orb, "+E,"+w: G.Work, +i: Nat, +k: Orb, +e: Yes(Bool.and(is_kind(m, k), in_time(k, p)))")
s=s.replace("+w: G.Work, +k: Orb, "+E+", +y: Fit(w, k)) ->\n    Yes(ok(G.dump_if","+w: G.Work, +k: Orb, +e: Yes(Bool.and(is_kind(m, k), in_time(k, p))), +y: Fit(w, k)) ->\n    Yes(ok(G.dump_if")
# heat and cook
s=s.replace("+w: G.Work, +k: Orb, "+E+", +y: Fit(w, k)) ->\n    Yes(ok(G.heat","+w: G.Work, +k: Orb, +km: Yes(is_kind(m, k)), +e: Yes(then_go(unfinished, p, full, k, m)), +y: Fit(w, k)) ->\n    Yes(ok(G.heat")
sub("moved(G.Craft{m, held, M.lower(p, G.whole_of(m)), turn}, w, i, k, y, e)","moved(G.Craft{m, held, M.lower(p, G.whole_of(m)), turn}, w, i, k, y, R.and_i(is_kind(m, k), in_time(k, M.lower(p, G.whole_of(m))), km, e))")
sub("k, moved(c, w, i, k, y, e))","k, moved(c, w, i, k, y, R.and_i(is_kind(m, k), in_time(k, M.lower((p - full : U32), G.whole_of(m))), km, e)))")
s=s.replace("+w: G.Work, +k: Orb, "+E+", +y: Fit(w, k)) ->\n    Yes(ok(G.cook","+w: G.Work, +k: Orb, +ck: Yes(clock(k)), +g: {gain == 1 : U32}, +f: {full == full_at(k) : U32}, +e: Yes(Bool.and(is_kind(m, k), in_time(k, p))), +y: Fit(w, k)) ->\n    Yes(ok(G.cook")
sub("parts, t, i, near, w, k, e, y)\n    case False{}:\n      moved(G.Craft{m, held, p, turn}, w, i, k, y, e)\n\ndef dumped_ok","parts, t, i, near, w, k, R.and_l(is_kind(m, k), in_time(k, p), e), tick_time(k, m, p, gain, full, ck, R.and_l(is_kind(m, k), in_time(k, p), e), R.and_r(is_kind(m, k), in_time(k, p), e), g, f), y)\n    case False{}:\n      moved(G.Craft{m, held, p, turn}, w, i, k, y, e)\n\ndef dumped_ok")
# trays
sub("def less_ok(","""def less_tray(count: Nat) -> Yes(Bool.or(Nat.is_lt(1n, count), Nat.is_eq(Nat.sub(count, 1n), 0n))):
  match count:
    case 0n:
      {==}
    case 1n+0n:
      {==}
    case 2n+p:
      {==}

def less_ok(""")
sub("    case Some{G.Tray{last, count, full, cool, warm, turn}}:\n      y","    case Some{G.Tray{last, count, full, cool, warm, turn}}:\n      less_tray(count)")
sub("+w: G.Work, +i: Nat, +k: Orb, y: Fit(w, k)) -> Yes(ok(G.Moved{G.Tray","+w: G.Work, +i: Nat, +k: Orb, y: Fit(w, k), h: Yes(Bool.or(full, Nat.is_eq(count, 0n)))) -> Yes(ok(G.Moved{G.Tray")
sub("w}, i, k)):\n  moved(G.Tray{last, count, full, cool, warm, turn}, w, i, k, y, okay(Some{i}, k))","w}, i, k)):\n  moved(G.Tray{last, count, full, cool, warm, turn}, w, i, k, y, h)")
s=re.sub(r"(      tray_at\((?:last|None\{\}).*), k, y\)",r"\1, k, y, {==})",s)
s=re.sub(r"(      tray_at\(last, 0n, False.*okay\(Some\{j\}, k\)\))\)",r"\1, {==})",s)
sub("+w: G.Work, +k: Orb, +y: Fit(w, k)) ->\n    Yes(ok(G.hauling","+w: G.Work, +k: Orb, +y: Fit(w, k), +h: Yes(Bool.or(full, Nat.is_eq(count, 0n)))) ->\n    Yes(ok(G.hauling")
sub("tray_at(last, count, full, cool, warm, turn, w, i, k, y, {==})","tray_at(last, count, full, cool, warm, turn, w, i, k, y, h)")
sub("turn, parts, t, i, w, k, y)\n        case @cell!Tray","turn, parts, t, i, w, k, y, h)\n        case @cell!Tray")
# update, visit, run ...
CT="+ck: Yes(clock(k)), "
sub("def update_ok(part: Maybe<&2, G.Part>, c: G.Cell, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Orb, ","def update_ok(part: Maybe<&2, G.Part>, c: G.Cell, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Orb, "+CT+"+tm: Yes(timed(part, k)), ")
sub("cook_ok(r, m, held, p, turn, gain, full, parts, t, i, near, w, k, h, y)","cook_ok(r, m, held, p, turn, gain, full, parts, t, i, near, w, k, ck, gain_one(k, powered, late, gain, full, near, tm), full_all(k, powered, late, gain, full, near, tm), h, y)")
sub("def update_ok(","""def gain_one(k: Orb, +powered: Bool, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +y: Yes(timed(Some{G.Oven{powered, late, gain, full, near}}, k))) -> {gain == 1 : U32}:
  match k:
    case Orb{goal, count, +ticks, whole}:
      M.u32_sound(gain, 1, R.and_l(U32.is_eq(gain, 1), U32.is_eq(full, U32.from_nat(ticks)), y))

def full_all(k: Orb, +powered: Bool, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +y: Yes(timed(Some{G.Oven{powered, late, gain, full, near}}, k))) -> {full == full_at(k) : U32}:
  match k:
    case Orb{goal, count, +ticks, whole}:
      M.u32_sound(full, U32.from_nat(ticks), R.and_r(U32.is_eq(gain, 1), U32.is_eq(full, U32.from_nat(ticks)), y))

def update_ok(""")
sub("w: G.Work, +k: Orb, +h: Yes(fits_at(Some{i}, cell, k)), +y: Fit(w, k)) -> Fit(G.visit","w: G.Work, +k: Orb, "+CT+"+tm: Yes(timed(part, k)), +h: Yes(fits_at(Some{i}, cell, k)), +y: Fit(w, k)) -> Fit(G.visit")
sub("update_ok(part, c, parts, t, i, w, k, h, y)","update_ok(part, c, parts, t, i, w, k, ck, tm, h, y)")
sub("w: G.Work, +k: Orb, +y: Fit(w, k)) -> Fit(G.run","w: G.Work, +k: Orb, "+CT+"+tm: Yes(all_timed(parts, k)), +y: Fit(w, k)) -> Fit(G.run")
sub("parts, t, i, v), k, visit_ok(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, v, k, ","parts, t, i, v), k, ck, tm, visit_ok(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, v, k, ck, timed_at(parts, i, k, tm), ")
sub("p: G.Pour, +k: Orb, +y: Fit(G.work_of(p), k)) -> Fit(G.work_of(G.ran","p: G.Pour, +k: Orb, "+CT+"+tm: Yes(all_timed(parts, k)), +y: Fit(G.work_of(p), k)) -> Fit(G.work_of(G.ran")
sub("parts, t, w, k, y)\n\ndef state_cells","parts, t, w, k, ck, tm, y)\n\ndef state_cells")
sub("def tick_ok(m: G.Plant, s: G.State, +k: Orb, ","""def parts_of(m: G.Plant) -> +List<G.Part>:
  match m:
    case G.Plant{parts, feeds, gauge}:
      parts

def tick_ok(m: G.Plant, s: G.State, +k: Orb, """+CT+"+tm: Yes(all_timed(parts_of(m), k)), ")
sub("p0), k, pour_ok(feeds","p0), k, ck, tm, pour_ok(feeds")
i=s.index("# A place without a machine stays one")
s=s[:i]+'''# A tick keeps every cell in order, whatever the inlets bring (h).
law step_fine:
  for m: G.Plant
  for h: S.Haul
  for +s: G.State
  for +k: Orb
  for +ck: Yes(clock(k))
  for +tm: Yes(all_timed(parts_of(m), k))
  for +y: Yes(clean(state_cells(s), k))
  Yes(clean(state_cells(L.after(m, h, s)), k))

def step_fine(m, h, s, k, ck, tm, y):
  match m h:
    case G.Plant{+parts, +feeds, +gauge} S.Haul{+bs}:
      +m2 = {G.Plant{parts, L.loaded(feeds, bs), gauge} : G.Plant}
      after_ok(m2, G.tick(m2, s), k, tick_ok(m2, s, k, ck, tm, y))
'''
open(D+'/FloorFine.src','w').write(head+s)
