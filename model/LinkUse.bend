import Base
import ../Inventory.bend as I
import ./Machine.bend as M
import ./LinkLaw.bend as K
import ./LinkStock.bend as Stock
import ./LinkMill.bend as Mill
import ./LinkHerd.bend as Herd

# The law of joining (LinkLaw.join) used on two crafters.
#
# gives   every crafter in the invariant of LinkMill keeps the upper promise:
#         however the room for its product comes and goes, it is late by at most
#         late_out, a number that depends on the crafter alone.
# takes   every crafter keeps the lower promise for a first input that comes over
#         one link: if the link is late by no more than the crafter was built for,
#         its own product is late by at most its own late_out.
# crafters  so the two joined do, by the law. What comes out is an upper promise
#         again, so a third print can be joined below in the same way.

def late_now(+num: Nat, +den: Nat, +l: Nat, log: +List<K.Beat>, +d: Nat, h: K.Late(num, den, l, log, d)) -> I.covers(d, l):
  match log:
    case Nil{}:
      h
    case Con{K.Beat{room, gave}, rest}:
      (a, b) = h
      a

# ---- The upper one ----

def give(m: Mill.Mill, bss: +List<+List<Nat>>, room: Nat, s: Mill.Work) -> Nat:
  +m1 = m
  +b1 = bss
  +r1 = room
  Mill.gives(m1, r1, b1, s)

def next(m: Mill.Mill, bss: +List<+List<Nat>>, room: Nat, s: Mill.Work) -> Mill.Work:
  +m1 = m
  +b1 = bss
  +r1 = room
  Mill.after(m1, r1, b1, s)

# In every tick the links of its raw items are late by no more than they may be.
def fed(+m: Mill.Mill, w: +List<K.Down<+List<+List<Nat>>>>, +s: Mill.Work) -> Data:
  match w:
    case Nil{}:
      Unit
    case Con{K.Down{+bss, +room}, rest}:
      M.Both(Mill.HeldAll(Mill.filled(Herd.den_of(m), Herd.slots_of(s), bss)), fed(m, rest, next(m, bss, room, s)))

def Fed(m: Mill.Mill, s: Mill.Work, w: +List<K.Down<+List<+List<Nat>>>>) -> Data:
  +m1 = m
  +s1 = s
  fed(m1, w, s1)

def gives_from(+num: Nat, +den: Nat, +over: Nat, +spare: Nat, +base: Nat, w: +List<K.Down<+List<+List<Nat>>>>, +s: Mill.Work,
  +good: Mill.Good(Mill.Mill{num, den, over, spare, base}), +safe: Mill.Safe(Mill.Mill{num, den, over, spare, base}, s), f: fed(Mill.Mill{num, den, over, spare, base}, w, s)) ->
    K.Late(num, den, Herd.late_out(num, over, base),
      K.upper(~Mill.Mill, ~+List<+List<Nat>>, ~Mill.Work, ~give, ~next, Mill.Mill{num, den, over, spare, base}, w, s), Herd.debt_of(s)):
  match w:
    case Nil{}:
      Herd.owes_most(num, den, over, spare, base, s, safe)
    case Con{K.Down{+bss, +room}, +rest}:
      (held, more) = f
      +m = {Mill.Mill{num, den, over, spare, base} : Mill.Mill}
      +s2 = next(m, bss, room, s)
      (Herd.owes_most(num, den, over, spare, base, s, safe),
        (%Herd.owes_after(num, den, over, spare, base, room, bss, s) :
            K.Late(num, den, Herd.late_out(num, over, base), K.upper(~Mill.Mill, ~+List<+List<Nat>>, ~Mill.Work, ~give, ~next, m, rest, s2), _);
          gives_from(num, den, over, spare, base, rest, s2, good, Herd.tick_of(num, den, over, spare, base, room, bss, s, good, safe, held), more)))

# ---- The lower one ----

# What it meets besides the link: its raw items, and the room for its product.
type Side is Data:
  Side{raw: +List<+List<Nat>>, out: Nat}

def space(slots: +List<Stock.Slot>) -> Nat:
  match slots:
    case Nil{}:
      0n
    case Con{Stock.Slot{need, cap, have, lanes}, rest}:
      Nat.sub(cap, have)

def room(m: Mill.Mill, t: Mill.Work) -> Nat:
  space(Herd.slots_of(t))

def bring(gave: Nat, raw: +List<+List<Nat>>) -> +List<+List<Nat>>:
  Con{Con{gave, Nil{}}, raw}

def act(m: Mill.Mill, f: Side, gave: Nat, t: Mill.Work) -> Mill.Work:
  match f:
    case Side{raw, out}:
      +m1 = m
      +b1 = bring(gave, raw)
      +r1 = out
      Mill.after(m1, r1, b1, t)

# The first input comes over this one link.
def Lone(+num: Nat, +l: Nat, +d: Nat, slots: +List<Stock.Slot>) -> Data:
  match slots:
    case Nil{}:
      Empty
    case Con{Stock.Slot{need, cap, have, lanes}, rest}:
      {lanes == [Stock.Lane{num, l, d}] : +List<Stock.Lane>}

def lone_used(+num: Nat, +l: Nat, +d: Nat, hit: Bool, slots: +List<Stock.Slot>, h: Lone(num, l, d, slots)) -> Lone(num, l, d, Mill.used(hit, slots)):
  match hit slots:
    case False{} slots:
      h
    case True{} Nil{}:
      h
    case True{} Con{Stock.Slot{need, cap, have, lanes}, rest}:
      h

def lone_filled(+num: Nat, +l: Nat, +d: Nat, +den: Nat, +gave: Nat, +raw: +List<+List<Nat>>, slots: +List<Stock.Slot>, h: Lone(num, l, d, slots)) ->
    Lone(num, l, K.owes(space(slots), num, den, gave, d), Mill.filled(den, slots, bring(gave, raw))):
  match slots:
    case Nil{}:
      Empty.absurd(Empty, h)
    case Con{Stock.Slot{need, +cap, +have, +lanes}, rest}:
      %Equal.sym(+List<Stock.Lane>, lanes, [Stock.Lane{num, l, d}], h) :
        {Stock.lanes_after(den, cap, _, [gave], have) == [Stock.Lane{num, l, K.owes(Nat.sub(cap, have), num, den, gave, d)}] : +List<Stock.Lane>}
      {==}

def lone_after(+num: Nat, +l: Nat, +d: Nat, +m: Mill.Mill, +gave: Nat, +raw: +List<+List<Nat>>, +out: Nat, t: Mill.Work, h: Lone(num, l, d, Herd.slots_of(t))) ->
    Lone(num, l, K.owes(space(Herd.slots_of(t)), num, Herd.den_of(m), gave, d), Herd.slots_of(Mill.after(m, out, bring(gave, raw), t))):
  match m t:
    case Mill.Mill{num2, +den, +over, +spare, base} Mill.Work{+slots, +kept, +done, wait, debt}:
      +fs = Mill.filled(den, slots, bring(gave, raw))
      lone_used(num, l, K.owes(space(slots), num, den, gave, d), (Mill.ready(fs) && Nat.is_lt(kept, 1n+spare)) && Nat.is_eq(done, 9n+over), fs,
        lone_filled(num, l, d, den, gave, raw, slots, h))

def held_all(+num: Nat, +l: Nat, +d: Nat, +den: Nat, +gave: Nat, +raw: +List<+List<Nat>>, slots: +List<Stock.Slot>, h: Lone(num, l, d, slots),
  late: I.covers(K.owes(space(slots), num, den, gave, d), l), r: Mill.HeldAll(Mill.filled(den, Herd.others(slots), raw))) ->
    Mill.HeldAll(Mill.filled(den, slots, bring(gave, raw))):
  match slots:
    case Nil{}:
      Unit{}
    case Con{Stock.Slot{need, +cap, +have, +lanes}, rest}:
      ((%Equal.sym(+List<Stock.Lane>, lanes, [Stock.Lane{num, l, d}], h) : Stock.Held(Stock.lanes_after(den, cap, _, [gave], have)); (late, Unit{})), r)

# In every tick the links of its raw items are late by no more than they may be.
def stocked(+m: Mill.Mill, w: +List<K.Up<Side>>, +t: Mill.Work) -> Data:
  match w:
    case Nil{}:
      Unit
    case Con{K.Up{+gave, Side{+raw, +out}}, rest}:
      M.Both(Mill.HeldAll(Mill.filled(Herd.den_of(m), Herd.others(Herd.slots_of(t)), raw)), stocked(m, rest, Mill.after(m, out, bring(gave, raw), t)))

def Stocked(m: Mill.Mill, t: Mill.Work, w: +List<K.Up<Side>>) -> Data:
  +m1 = m
  +t1 = t
  stocked(m1, w, t1)

# What it hands out below.
def sends(+m: Mill.Mill, w: +List<K.Up<Side>>, +t: Mill.Work) -> +List<K.Beat>:
  match w:
    case Nil{}:
      Nil{}
    case Con{K.Up{+gave, Side{+raw, +out}}, rest}:
      K.Beat{out, Mill.gives(m, out, bring(gave, raw), t)} <> sends(m, rest, Mill.after(m, out, bring(gave, raw), t))

def rate_of(m: Mill.Mill) -> Nat:
  match m:
    case Mill.Mill{num, den, over, spare, base}:
      num

def out_of(m: Mill.Mill) -> Nat:
  match m:
    case Mill.Mill{num, den, over, spare, base}:
      Herd.late_out(num, over, base)

def Aim(m: Mill.Mill, t: Mill.Work, w: +List<K.Up<Side>>) -> Data:
  +m1 = m
  +t1 = t
  K.Late(rate_of(m1), Herd.den_of(m1), out_of(m1), sends(m1, w, t1), Herd.debt_of(t1))

def takes_from(+num: Nat, +den: Nat, +over: Nat, +spare: Nat, +base: Nat, +num1: Nat, +l: Nat, w: +List<K.Up<Side>>, +t: Mill.Work, +d: Nat,
  +good: Mill.Good(Mill.Mill{num, den, over, spare, base}), +safe: Mill.Safe(Mill.Mill{num, den, over, spare, base}, t), +lone: Lone(num1, l, d, Herd.slots_of(t)),
  set: stocked(Mill.Mill{num, den, over, spare, base}, w, t),
  link: K.Late(num1, den, l, K.lower(~Mill.Mill, ~Side, ~Mill.Work, ~room, ~act, Mill.Mill{num, den, over, spare, base}, w, t), d)) ->
    K.Late(num, den, Herd.late_out(num, over, base), sends(Mill.Mill{num, den, over, spare, base}, w, t), Herd.debt_of(t)):
  match w:
    case Nil{}:
      Herd.owes_most(num, den, over, spare, base, t, safe)
    case Con{K.Up{+gave, Side{+raw, +out}}, +rest}:
      (raws, more) = set
      (now, +later) = link
      +m = {Mill.Mill{num, den, over, spare, base} : Mill.Mill}
      +t2 = Mill.after(m, out, bring(gave, raw), t)
      +d2 = K.owes(space(Herd.slots_of(t)), num1, den, gave, d)
      +held = held_all(num1, l, d, den, gave, raw, Herd.slots_of(t), lone,
        late_now(num1, den, l, K.lower(~Mill.Mill, ~Side, ~Mill.Work, ~room, ~act, m, rest, t2), d2, later), raws)
      (Herd.owes_most(num, den, over, spare, base, t, safe),
        (%Herd.owes_after(num, den, over, spare, base, out, bring(gave, raw), t) : K.Late(num, den, Herd.late_out(num, over, base), sends(m, rest, t2), _);
          takes_from(num, den, over, spare, base, num1, l, rest, t2, d2, good, Herd.tick_of(num, den, over, spare, base, out, bring(gave, raw), t, good, safe, held),
            lone_after(num1, l, d, m, gave, raw, out, t, lone), more, later)))

# ---- The two promises, and the law ----

def gives(+num: Nat, +den: Nat, +over: Nat, +spare: Nat, +base: Nat, +slots: +List<Stock.Slot>, +kept: Nat, +done: Nat, +wait: Nat,
  +good: Mill.Good(Mill.Mill{num, den, over, spare, base}), +safe: Mill.Safe(Mill.Mill{num, den, over, spare, base}, Mill.Work{slots, kept, done, wait, 0n})) ->
    K.Gives(~Mill.Mill, ~+List<+List<Nat>>, ~Mill.Work, ~give, ~next, ~Fed, Mill.Mill{num, den, over, spare, base}, Mill.Work{slots, kept, done, wait, 0n},
      num, den, Herd.late_out(num, over, base)):
  +w => f => gives_from(num, den, over, spare, base, w, Mill.Work{slots, kept, done, wait, 0n}, good, safe, f)

def takes(+num: Nat, +den: Nat, +over: Nat, +spare: Nat, +base: Nat, +slots: +List<Stock.Slot>, +kept: Nat, +done: Nat, +wait: Nat, +num1: Nat, +l: Nat,
  +good: Mill.Good(Mill.Mill{num, den, over, spare, base}), +safe: Mill.Safe(Mill.Mill{num, den, over, spare, base}, Mill.Work{slots, kept, done, wait, 0n}),
  +lone: Lone(num1, l, 0n, slots)) ->
    K.Takes(~Mill.Mill, ~Side, ~Mill.Work, ~room, ~act, ~Stocked, ~Aim, Mill.Mill{num, den, over, spare, base}, Mill.Work{slots, kept, done, wait, 0n}, num1, den, l):
  +w => set => link => takes_from(num, den, over, spare, base, num1, l, w, Mill.Work{slots, kept, done, wait, 0n}, 0n, good, safe, lone, set, link)

def meets(+q: Mill.Mill, +p: Mill.Mill, +s: Mill.Work, +t: Mill.Work, +w: +List<K.Two<+List<+List<Nat>>, Side>>) -> +List<K.Down<+List<+List<Nat>>>>:
  K.downs(~Mill.Mill, ~+List<+List<Nat>>, ~Mill.Work, ~Mill.Mill, ~Side, ~Mill.Work, ~give, ~next, ~room, ~act, q, p, w, s, t)

def gets(+q: Mill.Mill, +p: Mill.Mill, +s: Mill.Work, +t: Mill.Work, +w: +List<K.Two<+List<+List<Nat>>, Side>>) -> +List<K.Up<Side>>:
  K.ups(~Mill.Mill, ~+List<+List<Nat>>, ~Mill.Work, ~Mill.Mill, ~Side, ~Mill.Work, ~give, ~next, ~room, ~act, q, p, w, s, t)

# One crafter feeding another: what the second hands out in the joined run is late
# by at most its own late_out.
def crafters(+n1: Nat, +o1: Nat, +k1: Nat, +b1: Nat, +n2: Nat, +o2: Nat, +k2: Nat, +b2: Nat, +den: Nat,
  +s1: +List<Stock.Slot>, +q1: Nat, +p1: Nat, +w1: Nat, +s2: +List<Stock.Slot>, +q2: Nat, +p2: Nat, +w2: Nat, +w: +List<K.Two<+List<+List<Nat>>, Side>>,
  +g1: Mill.Good(Mill.Mill{n1, den, o1, k1, b1}), +f1: Mill.Safe(Mill.Mill{n1, den, o1, k1, b1}, Mill.Work{s1, q1, p1, w1, 0n}),
  +g2: Mill.Good(Mill.Mill{n2, den, o2, k2, b2}), +f2: Mill.Safe(Mill.Mill{n2, den, o2, k2, b2}, Mill.Work{s2, q2, p2, w2, 0n}),
  +lone: Lone(n1, Herd.late_out(n1, o1, b1), 0n, s2),
  ok: Fed(Mill.Mill{n1, den, o1, k1, b1}, Mill.Work{s1, q1, p1, w1, 0n},
    meets(Mill.Mill{n1, den, o1, k1, b1}, Mill.Mill{n2, den, o2, k2, b2}, Mill.Work{s1, q1, p1, w1, 0n}, Mill.Work{s2, q2, p2, w2, 0n}, w)),
  set: Stocked(Mill.Mill{n2, den, o2, k2, b2}, Mill.Work{s2, q2, p2, w2, 0n},
    gets(Mill.Mill{n1, den, o1, k1, b1}, Mill.Mill{n2, den, o2, k2, b2}, Mill.Work{s1, q1, p1, w1, 0n}, Mill.Work{s2, q2, p2, w2, 0n}, w))) ->
    K.Late(n2, den, Herd.late_out(n2, o2, b2), sends(Mill.Mill{n2, den, o2, k2, b2},
      gets(Mill.Mill{n1, den, o1, k1, b1}, Mill.Mill{n2, den, o2, k2, b2}, Mill.Work{s1, q1, p1, w1, 0n}, Mill.Work{s2, q2, p2, w2, 0n}, w), Mill.Work{s2, q2, p2, w2, 0n}), 0n):
  K.join(~Mill.Mill, ~+List<+List<Nat>>, ~Mill.Work, ~Mill.Mill, ~Side, ~Mill.Work, ~give, ~next, ~room, ~act, ~Fed, ~Stocked, ~Aim,
    Mill.Mill{n1, den, o1, k1, b1}, Mill.Mill{n2, den, o2, k2, b2}, Mill.Work{s1, q1, p1, w1, 0n}, Mill.Work{s2, q2, p2, w2, 0n}, n1, den, Herd.late_out(n1, o1, b1), w,
    gives(n1, den, o1, k1, b1, s1, q1, p1, w1, g1, f1), takes(n2, den, o2, k2, b2, s2, q2, p2, w2, n1, Herd.late_out(n1, o1, b1), g2, f2, lone), ok, set)
