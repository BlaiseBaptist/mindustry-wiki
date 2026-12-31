import Base
import ../Inventory.bend as I
import ./Machine.bend as M
import ./Repeat.bend as Rep
import ./Arith.bend as A
import ./Calm.bend as C
import ./LinkCraft.bend as Craft
import ./LinkStock.bend as Stock
import ./LinkMill.bend as Mill
import ./LinkHerd.bend as Herd

# The three simplest chains keep every rate their crafters can make, however
# uneven the scrap and the other raw items come:
#   silicon    2 pulverizers and a smelter       (1.5 a second at most)
#   metaglass  1 pulverizer and a kiln           (1.5), or 2 pulverizers (2)
#   pyratite   1 pulverizer and a pyratite mixer (0.75)
# The numbers are those of explore/facts/FACTS.md (t3/finish-bend-proof 9490eb4):
# craft times 40, 40, 30, 80 ticks, items a craft, and stores of 10 an item.
#
# This is about crafters that touch, by the rules of LinkCraft. It isn't about
# prints of Blocks: ports, gates and belts between are not in it.
#
# A rate is num / den products a tick. A raw item comes at just the rate the
# crafters use, and may be late by one whole item (AnySupply allows less).

def raw(rate: Nat, den: Nat) -> +List<Stock.Lane>:
  Con{Stock.Lane{rate, den, 0n}, Nil{}}

def empty(slots: +List<Stock.Slot>) -> Mill.Work:
  Mill.Work{slots, 0n, 0n, 0n, 0n}

# scrap 1, sand 1, 40 ticks
def pulverizer(+rate: Nat, +den: Nat) -> Herd.Upper:
  Herd.Upper{rate, 30n, 9n, den, empty(Con{Stock.Slot{1n, 10n, 0n, raw(Nat.mul(1n, rate), den)}, Nil{}})}

def flip_top(+need: Nat, +base: Nat, +num: Nat, +k: Nat, +c: Nat, h: I.covers(Nat.mul(need, Nat.add(base, Nat.mul(k, num))), c)) ->
    I.covers(Nat.mul(need, Nat.add(base, Nat.mul(num, k))), c):
  %A.mul_comm(k, num) : I.covers(Nat.mul(need, Nat.add(base, _)), c)
  h

def flip(+num: Nat, +k: Nat, +c: Nat, h: I.covers(Nat.mul(k, num), c)) -> I.covers(Nat.mul(num, k), c):
  %A.mul_comm(k, num) : I.covers(_, c)
  h

def times(+den: Nat, +k: Nat, +a: Nat, h: I.covers(a, Nat.mul(k, den))) -> I.covers(a, Nat.mul(den, k)):
  %A.mul_comm(k, den) : I.covers(a, _)
  h

# The store of an input that comes raw.
def raw_fine(+need: Nat, +num: Nat, +den: Nat, +base: Nat, +k: Nat, a: I.covers(Nat.add(Nat.mul(A.pred(need), den), Nat.add(den, 0n)), Nat.mul(need, base)),
  b: I.covers(Nat.mul(need, Nat.add(base, Nat.mul(k, num))), Nat.mul(10n, den))) ->
    M.Both(I.covers(Nat.add(Nat.mul(den, A.pred(need)), Nat.add(den, 0n)), Nat.mul(need, base)),
      M.Both(I.covers(Nat.mul(need, Nat.add(base, Nat.mul(num, k))), Nat.mul(den, 10n)), I.covers(Nat.mul(need, num), Nat.add(Nat.mul(need, num), 0n)))):
  ((%A.mul_comm(A.pred(need), den) : I.covers(Nat.add(_, Nat.add(den, 0n)), Nat.mul(need, base)); a),
    (flip_top(need, base, num, k, Nat.mul(den, 10n), times(den, 10n, Nat.mul(need, Nat.add(base, Nat.mul(k, num))), b)),
     (%Equal.sym(Nat, Nat.add(Nat.mul(need, num), 0n), Nat.mul(need, num), A.add_zero(Nat.mul(need, num))) : I.covers(Nat.mul(need, num), _); Rep.le_refl(Nat.mul(need, num)))))

# l <= r for all num, den with c * num <= den, k times used.
def by(+num: Nat, +den: Nat, +c: Nat, +k: Nat, +fast: I.covers(Nat.mul(c, num), den), +l: C.Lin, +r: C.Lin,
  ok: M.Yes(C.leq(C.cf(C.P{l, C.T{k, C.V{1n}}}), C.cf(C.P{r, C.T{k, C.T{c, C.V{0n}}}})))) -> I.covers(C.val(l, [num, den]), C.val(r, [num, den])):
  C.lin1([num, den], C.T{k, C.T{c, C.V{0n}}}, C.T{k, C.V{1n}}, l, r, ok, C.scale(k, Nat.mul(c, num), den, fast))

def pulverizer_safe(+rate: Nat, +den: Nat, +fast: I.covers(Nat.mul(40n, rate), den)) ->
    Mill.Safe(Mill.Mill{rate, den, 30n, 9n, den}, empty(Con{Stock.Slot{1n, 10n, 0n, raw(Nat.mul(1n, rate), den)}, Nil{}})):
  (((raw_fine(1n, rate, den, den, 44n, by(rate, den, 40n, 0n, fast, C.P{C.T{0n, C.V{1n}}, C.P{C.V{1n}, C.K{0n}}}, C.T{1n, C.V{1n}}, {==}),
        by(rate, den, 40n, 2n, fast, C.T{1n, C.P{C.V{1n}, C.T{44n, C.V{0n}}}}, C.T{10n, C.V{1n}}, {==})), Unit{}),
      Mill.owe_nothing(den, 0n, Con{Stock.Slot{1n, 10n, 0n, raw(Nat.mul(1n, rate), den)}, Nil{}})),
    (Unit{}, (Unit{}, Unit{})))

# ---- Silicon: num / den a tick, at most one every 40 ticks ----

def silicon_mills(+num: Nat, +den: Nat) -> +List<Herd.Upper>:
  Con{pulverizer(num, den), Con{pulverizer(num, den), Nil{}}}

def silicon_mill(+num: Nat, +den: Nat) -> Mill.Mill:
  Mill.Mill{num, den, 30n, 9n, Nat.add(Nat.add(den, den), Nat.mul(43n, num))}

def silicon_slots(+num: Nat, +den: Nat) -> +List<Stock.Slot>:
  Con{Stock.Slot{2n, 10n, 0n, Herd.links(silicon_mills(num, den))}, Con{Stock.Slot{1n, 10n, 0n, raw(Nat.mul(1n, num), den)}, Nil{}}}

def silicon_net(+num: Nat, +den: Nat) -> Herd.Net:
  Herd.Net{silicon_mills(num, den), empty(silicon_slots(num, den))}

def silicon_sand(+num: Nat, +den: Nat, +fast: I.covers(Nat.mul(40n, num), den)) ->
    M.Both(I.covers(Nat.add(Nat.mul(den, 1n), Stock.lates(Herd.links(silicon_mills(num, den)))), Nat.mul(2n, Nat.add(Nat.add(den, den), Nat.mul(43n, num)))),
      M.Both(I.covers(Nat.mul(2n, Nat.add(Nat.add(Nat.add(den, den), Nat.mul(43n, num)), Nat.mul(num, 44n))), Nat.mul(den, 10n)), I.covers(Nat.mul(2n, num), Stock.rates(Herd.links(silicon_mills(num, den)))))):
  ((%A.mul_comm(1n, den) : I.covers(Nat.add(_, Stock.lates(Herd.links(silicon_mills(num, den)))), Nat.mul(2n, Nat.add(Nat.add(den, den), Nat.mul(43n, num))));
    %A.mul_comm(43n, num) : I.covers(Nat.add(Nat.mul(1n, den), Nat.add(Nat.add(den, _), Nat.add(Nat.add(den, _), 0n))), Nat.mul(2n, Nat.add(Nat.add(den, den), Nat.mul(43n, num))));
    by(num, den, 40n, 0n, fast, C.P{C.T{1n, C.V{1n}}, C.P{C.P{C.V{1n}, C.T{43n, C.V{0n}}}, C.P{C.P{C.V{1n}, C.T{43n, C.V{0n}}}, C.K{0n}}}}, C.T{2n, C.P{C.P{C.V{1n}, C.V{1n}}, C.T{43n, C.V{0n}}}}, {==})),
   (flip_top(2n, Nat.add(Nat.add(den, den), Nat.mul(43n, num)), num, 44n, Nat.mul(den, 10n), times(den, 10n, Nat.mul(2n, Nat.add(Nat.add(Nat.add(den, den), Nat.mul(43n, num)), Nat.mul(44n, num))),
      by(num, den, 40n, 5n, fast, C.T{2n, C.P{C.P{C.P{C.V{1n}, C.V{1n}}, C.T{43n, C.V{0n}}}, C.T{44n, C.V{0n}}}}, C.T{10n, C.V{1n}}, {==}))),
    C.lin([num, den], C.T{2n, C.V{0n}}, C.P{C.V{0n}, C.P{C.V{0n}, C.K{0n}}}, {==})))

def silicon_safe(+num: Nat, +den: Nat, +fast: I.covers(Nat.mul(40n, num), den)) -> Herd.NetSafe(silicon_mill(num, den), 10n, silicon_net(num, den)):
  ((pulverizer_safe(num, den, by(num, den, 40n, 1n, fast, C.T{40n, C.V{0n}}, C.V{1n}, {==})), (pulverizer_safe(num, den, by(num, den, 40n, 1n, fast, C.T{40n, C.V{0n}}, C.V{1n}, {==})), Unit{})),
   ((((silicon_sand(num, den, fast), (raw_fine(1n, num, den, Nat.add(Nat.add(den, den), Nat.mul(43n, num)), 44n, by(num, den, 40n, 0n, fast, C.P{C.T{0n, C.V{1n}}, C.P{C.V{1n}, C.K{0n}}}, C.T{1n, C.P{C.P{C.V{1n}, C.V{1n}}, C.T{43n, C.V{0n}}}}, {==}),
            by(num, den, 40n, 3n, fast, C.T{1n, C.P{C.P{C.P{C.V{1n}, C.V{1n}}, C.T{43n, C.V{0n}}}, C.T{44n, C.V{0n}}}}, C.T{10n, C.V{1n}}, {==})),
          Unit{})),
       Mill.owe_nothing(den, 0n, silicon_slots(num, den))), (Unit{}, (Unit{}, Unit{}))),
    ({==}, {==})))

def silicon_good(+num: Nat, +den: Nat, +fast: I.covers(Nat.mul(40n, num), den)) -> Herd.NetGood(silicon_mill(num, den), silicon_net(num, den)):
  (flip(num, 40n, den, by(num, den, 40n, 1n, fast, C.T{40n, C.V{0n}}, C.V{1n}, {==})),
   (flip(num, 40n, den, by(num, den, 40n, 1n, fast, C.T{40n, C.V{0n}}, C.V{1n}, {==})), (flip(num, 40n, den, by(num, den, 40n, 1n, fast, C.T{40n, C.V{0n}}, C.V{1n}, {==})), Unit{})))

# From empty stores, at every moment: num * ticks <= den * made + most.
def silicon_keeps(+num: Nat, +den: Nat, +fast: I.covers(Nat.mul(40n, num), den), ds: +List<Herd.Day>, r: Herd.Runs(silicon_mill(num, den), 10n, ds, silicon_net(num, den))) ->
    I.covers(Nat.add(Nat.mul(num, Herd.days(ds)), 0n), Nat.add(Nat.mul(den, Herd.made(silicon_mill(num, den), 10n, ds, silicon_net(num, den))), Herd.most(silicon_mill(num, den)))):
  Herd.keeps(silicon_mill(num, den), 10n, ds, silicon_net(num, den), silicon_good(num, den, fast), silicon_safe(num, den, fast), r)

# ---- Metaglass with one pulverizer: num / den a tick, at most one every 40 ticks ----

def glass_mills(+num: Nat, +den: Nat) -> +List<Herd.Upper>:
  Con{pulverizer(num, den), Nil{}}

def glass_mill(+num: Nat, +den: Nat) -> Mill.Mill:
  Mill.Mill{num, den, 20n, 9n, Nat.add(den, Nat.mul(43n, num))}

def glass_slots(+num: Nat, +den: Nat) -> +List<Stock.Slot>:
  Con{Stock.Slot{1n, 10n, 0n, Herd.links(glass_mills(num, den))}, Con{Stock.Slot{1n, 10n, 0n, raw(Nat.mul(1n, num), den)}, Nil{}}}

def glass_net(+num: Nat, +den: Nat) -> Herd.Net:
  Herd.Net{glass_mills(num, den), empty(glass_slots(num, den))}

def glass_sand(+num: Nat, +den: Nat, +fast: I.covers(Nat.mul(40n, num), den)) ->
    M.Both(I.covers(Nat.add(Nat.mul(den, 0n), Stock.lates(Herd.links(glass_mills(num, den)))), Nat.mul(1n, Nat.add(den, Nat.mul(43n, num)))),
      M.Both(I.covers(Nat.mul(1n, Nat.add(Nat.add(den, Nat.mul(43n, num)), Nat.mul(num, 34n))), Nat.mul(den, 10n)), I.covers(Nat.mul(1n, num), Stock.rates(Herd.links(glass_mills(num, den)))))):
  ((%A.mul_comm(0n, den) : I.covers(Nat.add(_, Stock.lates(Herd.links(glass_mills(num, den)))), Nat.mul(1n, Nat.add(den, Nat.mul(43n, num))));
    %A.mul_comm(43n, num) : I.covers(Nat.add(Nat.mul(0n, den), Nat.add(Nat.add(den, _), 0n)), Nat.mul(1n, Nat.add(den, Nat.mul(43n, num))));
    by(num, den, 40n, 0n, fast, C.P{C.T{0n, C.V{1n}}, C.P{C.P{C.V{1n}, C.T{43n, C.V{0n}}}, C.K{0n}}}, C.T{1n, C.P{C.V{1n}, C.T{43n, C.V{0n}}}}, {==})),
   (flip_top(1n, Nat.add(den, Nat.mul(43n, num)), num, 34n, Nat.mul(den, 10n), times(den, 10n, Nat.mul(1n, Nat.add(Nat.add(den, Nat.mul(43n, num)), Nat.mul(34n, num))),
      by(num, den, 40n, 2n, fast, C.T{1n, C.P{C.P{C.V{1n}, C.T{43n, C.V{0n}}}, C.T{34n, C.V{0n}}}}, C.T{10n, C.V{1n}}, {==}))),
    C.lin([num, den], C.T{1n, C.V{0n}}, C.P{C.V{0n}, C.K{0n}}, {==})))

def glass_safe(+num: Nat, +den: Nat, +fast: I.covers(Nat.mul(40n, num), den)) -> Herd.NetSafe(glass_mill(num, den), 10n, glass_net(num, den)):
  ((pulverizer_safe(num, den, by(num, den, 40n, 1n, fast, C.T{40n, C.V{0n}}, C.V{1n}, {==})), Unit{}),
   ((((glass_sand(num, den, fast), (raw_fine(1n, num, den, Nat.add(den, Nat.mul(43n, num)), 34n, by(num, den, 40n, 0n, fast, C.P{C.T{0n, C.V{1n}}, C.P{C.V{1n}, C.K{0n}}}, C.T{1n, C.P{C.V{1n}, C.T{43n, C.V{0n}}}}, {==}),
            by(num, den, 40n, 2n, fast, C.T{1n, C.P{C.P{C.V{1n}, C.T{43n, C.V{0n}}}, C.T{34n, C.V{0n}}}}, C.T{10n, C.V{1n}}, {==})),
          Unit{})),
       Mill.owe_nothing(den, 0n, glass_slots(num, den))), (Unit{}, (Unit{}, Unit{}))),
    ({==}, {==})))

def glass_good(+num: Nat, +den: Nat, +fast: I.covers(Nat.mul(40n, num), den)) -> Herd.NetGood(glass_mill(num, den), glass_net(num, den)):
  (flip(num, 30n, den, by(num, den, 40n, 1n, fast, C.T{30n, C.V{0n}}, C.V{1n}, {==})),
   (flip(num, 40n, den, by(num, den, 40n, 1n, fast, C.T{40n, C.V{0n}}, C.V{1n}, {==})), Unit{}))

# From empty stores, at every moment: num * ticks <= den * made + most.
def glass_keeps(+num: Nat, +den: Nat, +fast: I.covers(Nat.mul(40n, num), den), ds: +List<Herd.Day>, r: Herd.Runs(glass_mill(num, den), 10n, ds, glass_net(num, den))) ->
    I.covers(Nat.add(Nat.mul(num, Herd.days(ds)), 0n), Nat.add(Nat.mul(den, Herd.made(glass_mill(num, den), 10n, ds, glass_net(num, den))), Herd.most(glass_mill(num, den)))):
  Herd.keeps(glass_mill(num, den), 10n, ds, glass_net(num, den), glass_good(num, den, fast), glass_safe(num, den, fast), r)

# ---- Metaglass with two pulverizers: 2 num / den a tick, at most one every 30 ticks ----

def glass_two_mills(+num: Nat, +den: Nat) -> +List<Herd.Upper>:
  Con{pulverizer(num, den), Con{pulverizer(num, den), Nil{}}}

def glass_two_mill(+num: Nat, +den: Nat) -> Mill.Mill:
  Mill.Mill{Nat.add(num, num), den, 20n, 9n, Nat.add(Nat.add(den, den), Nat.mul(43n, Nat.add(num, num)))}

def glass_two_slots(+num: Nat, +den: Nat) -> +List<Stock.Slot>:
  Con{Stock.Slot{1n, 10n, 0n, Herd.links(glass_two_mills(num, den))}, Con{Stock.Slot{1n, 10n, 0n, raw(Nat.mul(1n, Nat.add(num, num)), den)}, Nil{}}}

def glass_two_net(+num: Nat, +den: Nat) -> Herd.Net:
  Herd.Net{glass_two_mills(num, den), empty(glass_two_slots(num, den))}

def glass_two_sand(+num: Nat, +den: Nat, +fast: I.covers(Nat.mul(60n, num), den)) ->
    M.Both(I.covers(Nat.add(Nat.mul(den, 0n), Stock.lates(Herd.links(glass_two_mills(num, den)))), Nat.mul(1n, Nat.add(Nat.add(den, den), Nat.mul(43n, Nat.add(num, num))))),
      M.Both(I.covers(Nat.mul(1n, Nat.add(Nat.add(Nat.add(den, den), Nat.mul(43n, Nat.add(num, num))), Nat.mul(Nat.add(num, num), 34n))), Nat.mul(den, 10n)), I.covers(Nat.mul(1n, Nat.add(num, num)), Stock.rates(Herd.links(glass_two_mills(num, den)))))):
  ((%A.mul_comm(0n, den) : I.covers(Nat.add(_, Stock.lates(Herd.links(glass_two_mills(num, den)))), Nat.mul(1n, Nat.add(Nat.add(den, den), Nat.mul(43n, Nat.add(num, num)))));
    %A.mul_comm(43n, num) : I.covers(Nat.add(Nat.mul(0n, den), Nat.add(Nat.add(den, _), Nat.add(Nat.add(den, _), 0n))), Nat.mul(1n, Nat.add(Nat.add(den, den), Nat.mul(43n, Nat.add(num, num)))));
    by(num, den, 60n, 0n, fast, C.P{C.T{0n, C.V{1n}}, C.P{C.P{C.V{1n}, C.T{43n, C.V{0n}}}, C.P{C.P{C.V{1n}, C.T{43n, C.V{0n}}}, C.K{0n}}}}, C.T{1n, C.P{C.P{C.V{1n}, C.V{1n}}, C.T{43n, C.P{C.V{0n}, C.V{0n}}}}}, {==})),
   (flip_top(1n, Nat.add(Nat.add(den, den), Nat.mul(43n, Nat.add(num, num))), Nat.add(num, num), 34n, Nat.mul(den, 10n), times(den, 10n, Nat.mul(1n, Nat.add(Nat.add(Nat.add(den, den), Nat.mul(43n, Nat.add(num, num))), Nat.mul(34n, Nat.add(num, num)))),
      by(num, den, 60n, 3n, fast, C.T{1n, C.P{C.P{C.P{C.V{1n}, C.V{1n}}, C.T{43n, C.P{C.V{0n}, C.V{0n}}}}, C.T{34n, C.P{C.V{0n}, C.V{0n}}}}}, C.T{10n, C.V{1n}}, {==}))),
    C.lin([num, den], C.T{1n, C.P{C.V{0n}, C.V{0n}}}, C.P{C.V{0n}, C.P{C.V{0n}, C.K{0n}}}, {==})))

def glass_two_safe(+num: Nat, +den: Nat, +fast: I.covers(Nat.mul(60n, num), den)) -> Herd.NetSafe(glass_two_mill(num, den), 10n, glass_two_net(num, den)):
  ((pulverizer_safe(num, den, by(num, den, 60n, 1n, fast, C.T{40n, C.V{0n}}, C.V{1n}, {==})), (pulverizer_safe(num, den, by(num, den, 60n, 1n, fast, C.T{40n, C.V{0n}}, C.V{1n}, {==})), Unit{})),
   ((((glass_two_sand(num, den, fast), (raw_fine(1n, Nat.add(num, num), den, Nat.add(Nat.add(den, den), Nat.mul(43n, Nat.add(num, num))), 34n, by(num, den, 60n, 0n, fast, C.P{C.T{0n, C.V{1n}}, C.P{C.V{1n}, C.K{0n}}}, C.T{1n, C.P{C.P{C.V{1n}, C.V{1n}}, C.T{43n, C.P{C.V{0n}, C.V{0n}}}}}, {==}),
            by(num, den, 60n, 3n, fast, C.T{1n, C.P{C.P{C.P{C.V{1n}, C.V{1n}}, C.T{43n, C.P{C.V{0n}, C.V{0n}}}}, C.T{34n, C.P{C.V{0n}, C.V{0n}}}}}, C.T{10n, C.V{1n}}, {==})),
          Unit{})),
       Mill.owe_nothing(den, 0n, glass_two_slots(num, den))), (Unit{}, (Unit{}, Unit{}))),
    ({==}, {==})))

def glass_two_good(+num: Nat, +den: Nat, +fast: I.covers(Nat.mul(60n, num), den)) -> Herd.NetGood(glass_two_mill(num, den), glass_two_net(num, den)):
  (flip(Nat.add(num, num), 30n, den, by(num, den, 60n, 1n, fast, C.T{30n, C.P{C.V{0n}, C.V{0n}}}, C.V{1n}, {==})),
   (flip(num, 40n, den, by(num, den, 60n, 1n, fast, C.T{40n, C.V{0n}}, C.V{1n}, {==})), (flip(num, 40n, den, by(num, den, 60n, 1n, fast, C.T{40n, C.V{0n}}, C.V{1n}, {==})), Unit{})))

# From empty stores, at every moment: num * ticks <= den * made + most.
def glass_two_keeps(+num: Nat, +den: Nat, +fast: I.covers(Nat.mul(60n, num), den), ds: +List<Herd.Day>, r: Herd.Runs(glass_two_mill(num, den), 10n, ds, glass_two_net(num, den))) ->
    I.covers(Nat.add(Nat.mul(Nat.add(num, num), Herd.days(ds)), 0n), Nat.add(Nat.mul(den, Herd.made(glass_two_mill(num, den), 10n, ds, glass_two_net(num, den))), Herd.most(glass_two_mill(num, den)))):
  Herd.keeps(glass_two_mill(num, den), 10n, ds, glass_two_net(num, den), glass_two_good(num, den, fast), glass_two_safe(num, den, fast), r)

# ---- Pyratite: num / den a tick, at most one every 80 ticks ----

def pyratite_mills(+num: Nat, +den: Nat) -> +List<Herd.Upper>:
  Con{pulverizer(Nat.add(num, num), den), Nil{}}

def pyratite_mill(+num: Nat, +den: Nat) -> Mill.Mill:
  Mill.Mill{num, den, 70n, 9n, Nat.add(den, Nat.mul(43n, Nat.add(num, num)))}

def pyratite_slots(+num: Nat, +den: Nat) -> +List<Stock.Slot>:
  Con{Stock.Slot{2n, 10n, 0n, Herd.links(pyratite_mills(num, den))}, Con{Stock.Slot{1n, 10n, 0n, raw(Nat.mul(1n, num), den)}, Con{Stock.Slot{2n, 10n, 0n, raw(Nat.mul(2n, num), den)}, Nil{}}}}

def pyratite_net(+num: Nat, +den: Nat) -> Herd.Net:
  Herd.Net{pyratite_mills(num, den), empty(pyratite_slots(num, den))}

def pyratite_sand(+num: Nat, +den: Nat, +fast: I.covers(Nat.mul(80n, num), den)) ->
    M.Both(I.covers(Nat.add(Nat.mul(den, 1n), Stock.lates(Herd.links(pyratite_mills(num, den)))), Nat.mul(2n, Nat.add(den, Nat.mul(43n, Nat.add(num, num))))),
      M.Both(I.covers(Nat.mul(2n, Nat.add(Nat.add(den, Nat.mul(43n, Nat.add(num, num))), Nat.mul(num, 84n))), Nat.mul(den, 10n)), I.covers(Nat.mul(2n, num), Stock.rates(Herd.links(pyratite_mills(num, den)))))):
  ((%A.mul_comm(1n, den) : I.covers(Nat.add(_, Stock.lates(Herd.links(pyratite_mills(num, den)))), Nat.mul(2n, Nat.add(den, Nat.mul(43n, Nat.add(num, num)))));
    %A.mul_comm(43n, Nat.add(num, num)) : I.covers(Nat.add(Nat.mul(1n, den), Nat.add(Nat.add(den, _), 0n)), Nat.mul(2n, Nat.add(den, Nat.mul(43n, Nat.add(num, num)))));
    by(num, den, 80n, 0n, fast, C.P{C.T{1n, C.V{1n}}, C.P{C.P{C.V{1n}, C.T{43n, C.P{C.V{0n}, C.V{0n}}}}, C.K{0n}}}, C.T{2n, C.P{C.V{1n}, C.T{43n, C.P{C.V{0n}, C.V{0n}}}}}, {==})),
   (flip_top(2n, Nat.add(den, Nat.mul(43n, Nat.add(num, num))), num, 84n, Nat.mul(den, 10n), times(den, 10n, Nat.mul(2n, Nat.add(Nat.add(den, Nat.mul(43n, Nat.add(num, num))), Nat.mul(84n, num))),
      by(num, den, 80n, 5n, fast, C.T{2n, C.P{C.P{C.V{1n}, C.T{43n, C.P{C.V{0n}, C.V{0n}}}}, C.T{84n, C.V{0n}}}}, C.T{10n, C.V{1n}}, {==}))),
    C.lin([num, den], C.T{2n, C.V{0n}}, C.P{C.P{C.V{0n}, C.V{0n}}, C.K{0n}}, {==})))

def pyratite_safe(+num: Nat, +den: Nat, +fast: I.covers(Nat.mul(80n, num), den)) -> Herd.NetSafe(pyratite_mill(num, den), 10n, pyratite_net(num, den)):
  ((pulverizer_safe(Nat.add(num, num), den, by(num, den, 80n, 1n, fast, C.T{40n, C.P{C.V{0n}, C.V{0n}}}, C.V{1n}, {==})), Unit{}),
   ((((pyratite_sand(num, den, fast), (raw_fine(1n, num, den, Nat.add(den, Nat.mul(43n, Nat.add(num, num))), 84n, by(num, den, 80n, 0n, fast, C.P{C.T{0n, C.V{1n}}, C.P{C.V{1n}, C.K{0n}}}, C.T{1n, C.P{C.V{1n}, C.T{43n, C.P{C.V{0n}, C.V{0n}}}}}, {==}),
            by(num, den, 80n, 3n, fast, C.T{1n, C.P{C.P{C.V{1n}, C.T{43n, C.P{C.V{0n}, C.V{0n}}}}, C.T{84n, C.V{0n}}}}, C.T{10n, C.V{1n}}, {==})),
          (raw_fine(2n, num, den, Nat.add(den, Nat.mul(43n, Nat.add(num, num))), 84n, by(num, den, 80n, 0n, fast, C.P{C.T{1n, C.V{1n}}, C.P{C.V{1n}, C.K{0n}}}, C.T{2n, C.P{C.V{1n}, C.T{43n, C.P{C.V{0n}, C.V{0n}}}}}, {==}),
            by(num, den, 80n, 5n, fast, C.T{2n, C.P{C.P{C.V{1n}, C.T{43n, C.P{C.V{0n}, C.V{0n}}}}, C.T{84n, C.V{0n}}}}, C.T{10n, C.V{1n}}, {==})),
          Unit{}))),
       Mill.owe_nothing(den, 0n, pyratite_slots(num, den))), (Unit{}, (Unit{}, Unit{}))),
    ({==}, {==})))

def pyratite_good(+num: Nat, +den: Nat, +fast: I.covers(Nat.mul(80n, num), den)) -> Herd.NetGood(pyratite_mill(num, den), pyratite_net(num, den)):
  (flip(num, 80n, den, by(num, den, 80n, 1n, fast, C.T{80n, C.V{0n}}, C.V{1n}, {==})),
   (flip(Nat.add(num, num), 40n, den, by(num, den, 80n, 1n, fast, C.T{40n, C.P{C.V{0n}, C.V{0n}}}, C.V{1n}, {==})), Unit{}))

# From empty stores, at every moment: num * ticks <= den * made + most.
def pyratite_keeps(+num: Nat, +den: Nat, +fast: I.covers(Nat.mul(80n, num), den), ds: +List<Herd.Day>, r: Herd.Runs(pyratite_mill(num, den), 10n, ds, pyratite_net(num, den))) ->
    I.covers(Nat.add(Nat.mul(num, Herd.days(ds)), 0n), Nat.add(Nat.mul(den, Herd.made(pyratite_mill(num, den), 10n, ds, pyratite_net(num, den))), Herd.most(pyratite_mill(num, den)))):
  Herd.keeps(pyratite_mill(num, den), 10n, ds, pyratite_net(num, den), pyratite_good(num, den, fast), pyratite_safe(num, den, fast), r)
