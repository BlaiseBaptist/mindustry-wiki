import Base
import ../Inventory.bend as I
import ./Machine.bend as M
import ./Repeat.bend as Rep
import ./Arith.bend as A
import ./Calm.bend as C
import ./LinkLaw.bend as K
import ./LinkCraft.bend as Craft
import ./LinkStock.bend as Stock
import ./LinkMill.bend as Mill

# Any number of crafters that feed one crafter, each touching it.
#
# The upper ones make its first input, all other inputs of all of them are raw
# and come over links that are late by no more than allowed. In a tick the upper
# ones act one after another, each with the room the last one left, then the
# lower one. Every other order is this one seen from another moment of the tick.

# An upper crafter; den is the same for all.
type Upper is Data:
  Upper{num: Nat, over: Nat, spare: Nat, base: Nat, work: Mill.Work}

def late_out(+num: Nat, +over: Nat, +base: Nat) -> Nat:
  Nat.add(base, Nat.mul(num, 13n+over))

def debt_of(s: Mill.Work) -> Nat:
  match s:
    case Mill.Work{slots, kept, done, wait, debt}:
      debt

def slots_of(s: Mill.Work) -> +List<Stock.Slot>:
  match s:
    case Mill.Work{slots, kept, done, wait, debt}:
      slots

# The links they end in.
def links(ups: +List<Upper>) -> +List<Stock.Lane>:
  match ups:
    case Nil{}:
      Nil{}
    case Con{Upper{+num, over, spare, base, work}, rest}:
      Stock.Lane{num, late_out(num, over, base), debt_of(work)} <> links(rest)

def feed0(fs: +List<+List<+List<Nat>>>) -> +List<+List<Nat>>:
  match fs:
    case Nil{}:
      Nil{}
    case Con{f, r}:
      f

def feeds(fs: +List<+List<+List<Nat>>>) -> +List<+List<+List<Nat>>>:
  match fs:
    case Nil{}:
      Nil{}
    case Con{f, r}:
      r

def ups_after(+den: Nat, +cap: Nat, ups: +List<Upper>, +fs: +List<+List<+List<Nat>>>, +have: Nat) -> +List<Upper>:
  match ups:
    case Nil{}:
      Nil{}
    case Con{Upper{+num, +over, +spare, +base, +work}, rest}:
      +m = {Mill.Mill{num, den, over, spare, base} : Mill.Mill}
      +room = Nat.sub(cap, have)
      +g = Mill.gives(m, room, feed0(fs), work)
      Upper{num, over, spare, base, Mill.after(m, room, feed0(fs), work)} <> ups_after(den, cap, rest, feeds(fs), Nat.min(cap, Nat.add(have, g)))

def ups_give(+den: Nat, +cap: Nat, ups: +List<Upper>, +fs: +List<+List<+List<Nat>>>, +have: Nat) -> +List<Nat>:
  match ups:
    case Nil{}:
      Nil{}
    case Con{Upper{+num, +over, +spare, +base, +work}, rest}:
      +g = Mill.gives(Mill.Mill{num, den, over, spare, base}, Nat.sub(cap, have), feed0(fs), work)
      g <> ups_give(den, cap, rest, feeds(fs), Nat.min(cap, Nat.add(have, g)))

def UpsGood(+den: Nat, ups: +List<Upper>) -> Data:
  match ups:
    case Nil{}:
      Unit
    case Con{Upper{num, over, spare, base, work}, rest}:
      M.Both(Mill.Good(Mill.Mill{num, den, over, spare, base}), UpsGood(den, rest))

def UpsSafe(+den: Nat, ups: +List<Upper>) -> Data:
  match ups:
    case Nil{}:
      Unit
    case Con{Upper{num, over, spare, base, work}, rest}:
      M.Both(Mill.Safe(Mill.Mill{num, den, over, spare, base}, work), UpsSafe(den, rest))

# Their raw inputs are late by no more than allowed.
def UpsFed(+den: Nat, ups: +List<Upper>, +fs: +List<+List<+List<Nat>>>) -> Data:
  match ups:
    case Nil{}:
      Unit
    case Con{Upper{num, over, spare, base, work}, rest}:
      M.Both(Mill.HeldAll(Mill.filled(den, slots_of(work), feed0(fs))), UpsFed(den, rest, feeds(fs)))

def owes_after(+num: Nat, +den: Nat, +over: Nat, +spare: Nat, +base: Nat, +room: Nat, +bss: +List<+List<Nat>>, work: Mill.Work) ->
    {debt_of(Mill.after(Mill.Mill{num, den, over, spare, base}, room, bss, work))
      == K.owes(room, num, den, Mill.gives(Mill.Mill{num, den, over, spare, base}, room, bss, work), debt_of(work)) : Nat}:
  match work:
    case Mill.Work{slots, kept, done, wait, debt}:
      {==}

# The links of the lower one are what the upper ones owe.
def links_after(+den: Nat, +cap: Nat, ups: +List<Upper>, +fs: +List<+List<+List<Nat>>>, +have: Nat) ->
    {Stock.lanes_after(den, cap, links(ups), ups_give(den, cap, ups, fs, have), have) == links(ups_after(den, cap, ups, fs, have)) : +List<Stock.Lane>}:
  match ups:
    case Nil{}:
      {==}
    case Con{Upper{+num, +over, +spare, +base, +work}, +rest}:
      +m = {Mill.Mill{num, den, over, spare, base} : Mill.Mill}
      +room = Nat.sub(cap, have)
      +g = Mill.gives(m, room, feed0(fs), work)
      +h2 = Nat.min(cap, Nat.add(have, g))
      %owes_after(num, den, over, spare, base, room, feed0(fs), work) :
        {Con{Stock.Lane{num, late_out(num, over, base), _}, Stock.lanes_after(den, cap, links(rest), ups_give(den, cap, rest, feeds(fs), h2), h2)}
          == Con{Stock.Lane{num, late_out(num, over, base), debt_of(Mill.after(m, room, feed0(fs), work))}, links(ups_after(den, cap, rest, feeds(fs), h2))} : +List<Stock.Lane>}
      %links_after(den, cap, rest, feeds(fs), h2) :
        {Con{Stock.Lane{num, late_out(num, over, base), debt_of(Mill.after(m, room, feed0(fs), work))}, Stock.lanes_after(den, cap, links(rest), ups_give(den, cap, rest, feeds(fs), h2), h2)}
          == Con{Stock.Lane{num, late_out(num, over, base), debt_of(Mill.after(m, room, feed0(fs), work))}, _} : +List<Stock.Lane>}
      {==}

# A crafter in the invariant owes no more than late_out.
def owes_most(+num: Nat, +den: Nat, +over: Nat, +spare: Nat, +base: Nat, work: Mill.Work, s: Mill.Safe(Mill.Mill{num, den, over, spare, base}, work)) ->
    I.covers(debt_of(work), late_out(num, over, base)):
  match work:
    case Mill.Work{+slots, +q, +p, +w, +d}:
      (a, b) = s
      (h, z) = b
      (pb, wb) = z
      +old = Craft.slack(q, p, w)
      Rep.le_trans(d, Nat.add(base, Nat.mul(num, old)), Nat.add(base, Nat.mul(num, 13n+over)), h,
        I.combine(base, base, Nat.mul(num, old), Nat.mul(num, 13n+over), Rep.le_refl(base),
          C.scale(num, old, 13n+over, Mill.slack_most(q, p, w, over, pb, wb))))

def tick_of(+num: Nat, +den: Nat, +over: Nat, +spare: Nat, +base: Nat, +room: Nat, +bss: +List<+List<Nat>>, work: Mill.Work,
  +good: Mill.Good(Mill.Mill{num, den, over, spare, base}), s: Mill.Safe(Mill.Mill{num, den, over, spare, base}, work), +held: Mill.HeldAll(Mill.filled(den, slots_of(work), bss))) ->
    Mill.Safe(Mill.Mill{num, den, over, spare, base}, Mill.after(Mill.Mill{num, den, over, spare, base}, room, bss, work)):
  match work:
    case Mill.Work{+slots, +q, +p, +w, +d}:
      Mill.tick(room, num, den, over, spare, base, slots, bss, q, p, w, d, good, s, held)

def ups_tick(+den: Nat, +cap: Nat, ups: +List<Upper>, +fs: +List<+List<+List<Nat>>>, +have: Nat, g: UpsGood(den, ups), s: UpsSafe(den, ups), f: UpsFed(den, ups, fs)) ->
    UpsSafe(den, ups_after(den, cap, ups, fs, have)):
  match ups:
    case Nil{}:
      Unit{}
    case Con{Upper{+num, +over, +spare, +base, +work}, +rest}:
      (g1, g2) = g
      (s1, s2) = s
      (f1, f2) = f
      +room = Nat.sub(cap, have)
      +n = Mill.gives(Mill.Mill{num, den, over, spare, base}, room, feed0(fs), work)
      (tick_of(num, den, over, spare, base, room, feed0(fs), work, g1, s1, f1),
        ups_tick(den, cap, rest, feeds(fs), Nat.min(cap, Nat.add(have, n)), g2, s2, f2))

def ups_good(+den: Nat, +cap: Nat, ups: +List<Upper>, +fs: +List<+List<+List<Nat>>>, +have: Nat, g: UpsGood(den, ups)) -> UpsGood(den, ups_after(den, cap, ups, fs, have)):
  match ups:
    case Nil{}:
      Unit{}
    case Con{Upper{+num, +over, +spare, +base, +work}, +rest}:
      (g1, g2) = g
      +n = Mill.gives(Mill.Mill{num, den, over, spare, base}, Nat.sub(cap, have), feed0(fs), work)
      (g1, ups_good(den, cap, rest, feeds(fs), Nat.min(cap, Nat.add(have, n)), g2))

def held_links(+den: Nat, ups: +List<Upper>, s: UpsSafe(den, ups)) -> Stock.Held(links(ups)):
  match ups:
    case Nil{}:
      Unit{}
    case Con{Upper{+num, +over, +spare, +base, +work}, +rest}:
      (s1, s2) = s
      (owes_most(num, den, over, spare, base, work, s1), held_links(den, rest, s2))

# ---- With the lower one ----

type Net is Data:
  Net{ups: +List<Upper>, low: Mill.Work}

# What a tick brings: the raw items of the upper ones, those of the lower one
# (its second input on), and the room for its product.
type Day is Data:
  Day{fs: +List<+List<+List<Nat>>>, raw: +List<+List<Nat>>, room: Nat}

def first_have(slots: +List<Stock.Slot>) -> Nat:
  match slots:
    case Nil{}:
      0n
    case Con{Stock.Slot{need, cap, have, lanes}, r}:
      have

def others(slots: +List<Stock.Slot>) -> +List<Stock.Slot>:
  match slots:
    case Nil{}:
      Nil{}
    case Con{s, r}:
      r

# The first input of the lower one comes from the upper ones alone.
def Linked(+cap: Nat, +ups: +List<Upper>, slots: +List<Stock.Slot>) -> Data:
  match slots:
    case Nil{}:
      Empty
    case Con{Stock.Slot{need, c, have, lanes}, r}:
      M.Both({c == cap : Nat}, {lanes == links(ups) : +List<Stock.Lane>})

def den_of(m: Mill.Mill) -> Nat:
  match m:
    case Mill.Mill{num, den, over, spare, base}:
      den

def all_bring(+m: Mill.Mill, +cap: Nat, +ups: +List<Upper>, +low: Mill.Work, +d: Day) -> +List<+List<Nat>>:
  match d:
    case Day{+fs, raw, room}:
      ups_give(den_of(m), cap, ups, fs, first_have(slots_of(low))) <> raw

def room_of(d: Day) -> Nat:
  match d:
    case Day{fs, raw, room}:
      room

def fs_of(d: Day) -> +List<+List<+List<Nat>>>:
  match d:
    case Day{fs, raw, room}:
      fs

def raw_of(d: Day) -> +List<+List<Nat>>:
  match d:
    case Day{fs, raw, room}:
      raw

def net_after(+m: Mill.Mill, +cap: Nat, +d: Day, n: Net) -> Net:
  match n:
    case Net{+ups, +low}:
      Net{ups_after(den_of(m), cap, ups, fs_of(d), first_have(slots_of(low))), Mill.after(m, room_of(d), all_bring(m, cap, ups, low, d), low)}

def net_gives(+m: Mill.Mill, +cap: Nat, +d: Day, n: Net) -> Nat:
  match n:
    case Net{+ups, +low}:
      Mill.gives(m, room_of(d), all_bring(m, cap, ups, low, d), low)

def NetGood(+m: Mill.Mill, n: Net) -> Data:
  match n:
    case Net{ups, low}:
      M.Both(Mill.Good(m), UpsGood(den_of(m), ups))

def NetSafe(+m: Mill.Mill, +cap: Nat, n: Net) -> Data:
  match n:
    case Net{+ups, +low}:
      M.Both(UpsSafe(den_of(m), ups), M.Both(Mill.Safe(m, low), Linked(cap, ups, slots_of(low))))

# All raw inputs of a tick are late by no more than allowed.
def NetFed(+m: Mill.Mill, +d: Day, n: Net) -> Data:
  match n:
    case Net{+ups, +low}:
      M.Both(UpsFed(den_of(m), ups, fs_of(d)), Mill.HeldAll(Mill.filled(den_of(m), others(slots_of(low)), raw_of(d))))

def held_low(+den: Nat, +cap: Nat, +ups: +List<Upper>, +fs: +List<+List<+List<Nat>>>, +raw: +List<+List<Nat>>, slots: +List<Stock.Slot>,
  l: Linked(cap, ups, slots), +s: UpsSafe(den, ups_after(den, cap, ups, fs, first_have(slots))), r: Mill.HeldAll(Mill.filled(den, others(slots), raw))) ->
    Mill.HeldAll(Mill.filled(den, slots, ups_give(den, cap, ups, fs, first_have(slots)) <> raw)):
  match slots:
    case Nil{}:
      Unit{}
    case Con{Stock.Slot{need, +c, +have, +lanes}, rest}:
      (e1, e2) = l
      +bs = ups_give(den, cap, ups, fs, have)
      ((%Equal.sym(Nat, c, cap, e1) : Stock.Held(Stock.lanes_after(den, _, lanes, bs, have));
        %Equal.sym(+List<Stock.Lane>, lanes, links(ups), e2) : Stock.Held(Stock.lanes_after(den, cap, _, bs, have));
        %Equal.sym(+List<Stock.Lane>, Stock.lanes_after(den, cap, links(ups), bs, have), links(ups_after(den, cap, ups, fs, have)), links_after(den, cap, ups, fs, have)) : Stock.Held(_);
        held_links(den, ups_after(den, cap, ups, fs, have), s)), r)

def linked_used(+cap: Nat, +ups: +List<Upper>, hit: Bool, slots: +List<Stock.Slot>, l: Linked(cap, ups, slots)) -> Linked(cap, ups, Mill.used(hit, slots)):
  match hit slots:
    case False{} slots:
      l
    case True{} Nil{}:
      l
    case True{} Con{Stock.Slot{+need, c, have, lanes}, r}:
      l

def linked_filled(+den: Nat, +cap: Nat, +ups: +List<Upper>, +fs: +List<+List<+List<Nat>>>, +raw: +List<+List<Nat>>, slots: +List<Stock.Slot>, l: Linked(cap, ups, slots)) ->
    Linked(cap, ups_after(den, cap, ups, fs, first_have(slots)), Mill.filled(den, slots, ups_give(den, cap, ups, fs, first_have(slots)) <> raw)):
  match slots:
    case Nil{}:
      l
    case Con{Stock.Slot{need, +c, +have, +lanes}, rest}:
      (+e1, e2) = l
      +bs = ups_give(den, cap, ups, fs, have)
      +new = links(ups_after(den, cap, ups, fs, have))
      (e1, (%Equal.sym(Nat, c, cap, e1) : {Stock.lanes_after(den, _, lanes, bs, have) == new : +List<Stock.Lane>};
        %Equal.sym(+List<Stock.Lane>, lanes, links(ups), e2) : {Stock.lanes_after(den, cap, _, bs, have) == new : +List<Stock.Lane>};
        links_after(den, cap, ups, fs, have)))

def linked_after(+m: Mill.Mill, +cap: Nat, +ups: +List<Upper>, +fs: +List<+List<+List<Nat>>>, +raw: +List<+List<Nat>>, +room: Nat, low: Mill.Work, l: Linked(cap, ups, slots_of(low))) ->
    Linked(cap, ups_after(den_of(m), cap, ups, fs, first_have(slots_of(low))),
      slots_of(Mill.after(m, room, ups_give(den_of(m), cap, ups, fs, first_have(slots_of(low))) <> raw, low))):
  match m low:
    case Mill.Mill{+num, +den, +over, +spare, base} Mill.Work{+slots, +kept, +done, wait, debt}:
      +have = first_have(slots)
      +gs = Mill.filled(den, slots, ups_give(den, cap, ups, fs, have) <> raw)
      linked_used(cap, ups_after(den, cap, ups, fs, have), Mill.ready(gs) && Nat.is_lt(kept, 1n+spare) && Nat.is_eq(done, 9n+over), gs,
        linked_filled(den, cap, ups, fs, raw, slots, l))

def low_tick(+m: Mill.Mill, +room: Nat, +bss: +List<+List<Nat>>, +low: Mill.Work, +g: Mill.Good(m), s: Mill.Safe(m, low), +h: Mill.HeldAll(Mill.filled(den_of(m), slots_of(low), bss))) ->
    Mill.Safe(m, Mill.after(m, room, bss, low)):
  match m:
    case Mill.Mill{+num, +den, +over, +spare, +base}:
      tick_of(num, den, over, spare, base, room, bss, low, g, s, h)

def net_step(+m: Mill.Mill, +cap: Nat, +fs: +List<+List<+List<Nat>>>, +raw: +List<+List<Nat>>, +room: Nat, +ups: +List<Upper>, +low: Mill.Work, +g: Mill.Good(m),
  +us: UpsSafe(den_of(m), ups_after(den_of(m), cap, ups, fs, first_have(slots_of(low)))), s: Mill.Safe(m, low), +l: Linked(cap, ups, slots_of(low)),
  f: Mill.HeldAll(Mill.filled(den_of(m), others(slots_of(low)), raw))) -> NetSafe(m, cap, net_after(m, cap, Day{fs, raw, room}, Net{ups, low})):
  +den = den_of(m)
  +have = first_have(slots_of(low))
  (us, (low_tick(m, room, ups_give(den, cap, ups, fs, have) <> raw, low, g, s, held_low(den, cap, ups, fs, raw, slots_of(low), l, us, f)),
    linked_after(m, cap, ups, fs, raw, room, low, l)))

# A tick of all of them keeps the invariant.
def net_tick(+m: Mill.Mill, +cap: Nat, d: Day, n: Net, g: NetGood(m, n), s: NetSafe(m, cap, n), f: NetFed(m, d, n)) -> NetSafe(m, cap, net_after(m, cap, d, n)):
  match d n:
    case Day{+fs, +raw, +room} Net{+ups, +low}:
      (g1, g2) = g
      (s1, s2) = s
      (s3, l) = s2
      (f1, f2) = f
      net_step(m, cap, fs, raw, room, ups, low, g1, ups_tick(den_of(m), cap, ups, fs, first_have(slots_of(low)), g2, s1, f1), s3, l, f2)

def net_good(+m: Mill.Mill, +cap: Nat, +d: Day, n: Net, g: NetGood(m, n)) -> NetGood(m, net_after(m, cap, d, n)):
  match n:
    case Net{+ups, +low}:
      (g1, g2) = g
      (g1, ups_good(den_of(m), cap, ups, fs_of(d), first_have(slots_of(low)), g2))

# ---- A whole run ----

# In every tick the raw inputs are on time and the product can leave.
def Runs(+m: Mill.Mill, +cap: Nat, ds: +List<Day>, +n: Net) -> Data:
  match ds:
    case Nil{}:
      Unit
    case Con{+d, rest}:
      M.Both(M.Both(NetFed(m, d, n), I.covers(1n, room_of(d))), Runs(m, cap, rest, net_after(m, cap, d, n)))

def made(+m: Mill.Mill, +cap: Nat, ds: +List<Day>, +n: Net) -> Nat:
  match ds:
    case Nil{}:
      0n
    case Con{+d, rest}:
      Nat.add(net_gives(m, cap, d, n), made(m, cap, rest, net_after(m, cap, d, n)))

def days(ds: +List<Day>) -> Nat:
  match ds:
    case Nil{}:
      0n
    case Con{d, r}:
      1n+days(r)

def asks(m: Mill.Mill) -> Nat:
  match m:
    case Mill.Mill{num, den, over, spare, base}:
      num

def most(m: Mill.Mill) -> Nat:
  match m:
    case Mill.Mill{+num, den, +over, spare, +base}:
      late_out(num, over, base)

def low_of(n: Net) -> Mill.Work:
  match n:
    case Net{ups, low}:
      low

def paid_tick(+num: Nat, +den: Nat, +d: Nat, +g: Nat, room: Nat, r: I.covers(1n, room)) -> I.covers(Nat.add(d, num), Nat.add(K.owes(room, num, den, g, d), Nat.mul(den, g))):
  match room:
    case 0n:
      match r:
    case 1n+l:
      Craft.back(Nat.add(d, num), Nat.mul(den, g))

def low_paid(m: Mill.Mill, +room: Nat, +bss: +List<+List<Nat>>, +low: Mill.Work, r: I.covers(1n, room)) ->
    I.covers(Nat.add(debt_of(low), asks(m)), Nat.add(debt_of(Mill.after(m, room, bss, low)), Nat.mul(den_of(m), Mill.gives(m, room, bss, low)))):
  match m:
    case Mill.Mill{+num, +den, +over, +spare, +base}:
      %Equal.sym(Nat, debt_of(Mill.after(Mill.Mill{num, den, over, spare, base}, room, bss, low)),
          K.owes(room, num, den, Mill.gives(Mill.Mill{num, den, over, spare, base}, room, bss, low), debt_of(low)), owes_after(num, den, over, spare, base, room, bss, low)) :
        I.covers(Nat.add(debt_of(low), num), Nat.add(_, Nat.mul(den, Mill.gives(Mill.Mill{num, den, over, spare, base}, room, bss, low))))
      paid_tick(num, den, debt_of(low), Mill.gives(Mill.Mill{num, den, over, spare, base}, room, bss, low), room, r)

def net_paid(+m: Mill.Mill, +cap: Nat, +d: Day, n: Net, r: I.covers(1n, room_of(d))) ->
    I.covers(Nat.add(debt_of(low_of(n)), asks(m)), Nat.add(debt_of(low_of(net_after(m, cap, d, n))), Nat.mul(den_of(m), net_gives(m, cap, d, n)))):
  match n:
    case Net{+ups, +low}:
      low_paid(m, room_of(d), all_bring(m, cap, ups, low, d), low, r)

def low_most(m: Mill.Mill, +low: Mill.Work, s: Mill.Safe(m, low)) -> I.covers(debt_of(low), most(m)):
  match m:
    case Mill.Mill{+num, +den, +over, +spare, +base}:
      owes_most(num, den, over, spare, base, low, s)

def net_most(+m: Mill.Mill, +cap: Nat, n: Net, s: NetSafe(m, cap, n)) -> I.covers(debt_of(low_of(n)), most(m)):
  match n:
    case Net{ups, +low}:
      (a, b) = s
      (c, l) = b
      low_most(m, low, c)

# However uneven the raw items come, the whole chain is behind its rate by at most
# most(m) / den products, at every moment.
def keeps(+m: Mill.Mill, +cap: Nat, ds: +List<Day>, +n: Net, +g: NetGood(m, n), +s: NetSafe(m, cap, n), r: Runs(m, cap, ds, n)) ->
    I.covers(Nat.add(Nat.mul(asks(m), days(ds)), debt_of(low_of(n))), Nat.add(Nat.mul(den_of(m), made(m, cap, ds, n)), most(m))):
  match ds:
    case Nil{}:
      %Equal.sym(Nat, Nat.mul(asks(m), 0n), 0n, A.mul_zero(asks(m))) : I.covers(Nat.add(_, debt_of(low_of(n))), Nat.add(Nat.mul(den_of(m), 0n), most(m)))
      I.prepend(debt_of(low_of(n)), Nat.mul(den_of(m), 0n), most(m), net_most(m, cap, n, s))
    case Con{+d, +rest}:
      (now, later) = r
      (f, room) = now
      +n2 = net_after(m, cap, d, n)
      +num = asks(m)
      +den = den_of(m)
      +got = net_gives(m, cap, d, n)
      +more = made(m, cap, rest, n2)
      %Equal.sym(Nat, Nat.mul(num, 1n+days(rest)), Nat.add(num, Nat.mul(num, days(rest))), A.mul_succ(num, days(rest))) :
        I.covers(Nat.add(_, debt_of(low_of(n))), Nat.add(Nat.mul(den, Nat.add(got, more)), most(m)))
      %Equal.sym(Nat, Nat.mul(den, Nat.add(got, more)), Nat.add(Nat.mul(den, got), Nat.mul(den, more)), A.mul_add(den, got, more)) :
        I.covers(Nat.add(Nat.add(num, Nat.mul(num, days(rest))), debt_of(low_of(n))), Nat.add(_, most(m)))
      C.lin1([num, Nat.mul(num, days(rest)), debt_of(low_of(n)), debt_of(low_of(n2)), Nat.mul(den, got), Nat.mul(den, more), most(m)],
        C.P{C.P{C.V{2n}, C.V{0n}}, C.P{C.V{1n}, C.V{3n}}}, C.P{C.P{C.V{3n}, C.V{4n}}, C.P{C.V{5n}, C.V{6n}}},
        C.P{C.P{C.V{0n}, C.V{1n}}, C.V{2n}}, C.P{C.P{C.V{4n}, C.V{5n}}, C.V{6n}}, {==},
        I.combine(Nat.add(debt_of(low_of(n)), num), Nat.add(debt_of(low_of(n2)), Nat.mul(den, got)),
          Nat.add(Nat.mul(num, days(rest)), debt_of(low_of(n2))), Nat.add(Nat.mul(den, more), most(m)),
          net_paid(m, cap, d, n, room), keeps(m, cap, rest, n2, net_good(m, cap, d, n, g), net_tick(m, cap, d, n, g, s, f), later)))
