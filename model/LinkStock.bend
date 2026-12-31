import Base
import ../Inventory.bend as I
import ./Machine.bend as M
import ./Repeat.bend as Rep
import ./Arith.bend as A
import ./Calm.bend as C
import ./LinkLaw.bend as K
import ./LinkCraft.bend as Craft

# The stores of a crafter and the links that fill them.
#
# A store holds at most cap of its item and gives need to a craft. Its links come
# one after another in a tick; what no longer fits stays with the giver. Each link
# is asked for rate / den items a tick and is late by at most late / den (LinkLaw).

type Lane is Data:
  Lane{rate: Nat, late: Nat, debt: Nat}

type Slot is Data:
  Slot{need: Nat, cap: Nat, have: Nat, lanes: +List<Lane>}

def head0(bs: +List<Nat>) -> Nat:
  match bs:
    case Nil{}:
      0n
    case Con{b, r}:
      b

def tail0(bs: +List<Nat>) -> +List<Nat>:
  match bs:
    case Nil{}:
      Nil{}
    case Con{b, r}:
      r

def lanes_after(+den: Nat, +cap: Nat, lanes: +List<Lane>, +bs: +List<Nat>, +have: Nat) -> +List<Lane>:
  match lanes:
    case Nil{}:
      Nil{}
    case Con{Lane{+r, l, d}, rest}:
      +b = head0(bs)
      Lane{r, l, K.owes(Nat.sub(cap, have), r, den, b, d)} <> lanes_after(den, cap, rest, tail0(bs), Nat.min(cap, Nat.add(have, b)))

def stock_after(+cap: Nat, lanes: +List<Lane>, +bs: +List<Nat>, +have: Nat) -> Nat:
  match lanes:
    case Nil{}:
      have
    case Con{l, rest}:
      stock_after(cap, rest, tail0(bs), Nat.min(cap, Nat.add(have, head0(bs))))

def debts(lanes: +List<Lane>) -> Nat:
  match lanes:
    case Nil{}:
      0n
    case Con{Lane{r, l, d}, rest}:
      Nat.add(d, debts(rest))

def rates(lanes: +List<Lane>) -> Nat:
  match lanes:
    case Nil{}:
      0n
    case Con{Lane{r, l, d}, rest}:
      Nat.add(r, rates(rest))

def lates(lanes: +List<Lane>) -> Nat:
  match lanes:
    case Nil{}:
      0n
    case Con{Lane{r, l, d}, rest}:
      Nat.add(l, lates(rest))

# Every link is late by no more than it may be.
def Held(lanes: +List<Lane>) -> Data:
  match lanes:
    case Nil{}:
      Unit
    case Con{Lane{r, l, d}, rest}:
      M.Both(I.covers(d, l), Held(rest))

def debts_most(lanes: +List<Lane>, h: Held(lanes)) -> I.covers(debts(lanes), lates(lanes)):
  match lanes:
    case Nil{}:
      Unit{}
    case Con{Lane{r, +l, +d}, +rest}:
      (a, b) = h
      I.combine(d, l, debts(rest), lates(rest), a, debts_most(rest, b))

def rates_same(+den: Nat, +cap: Nat, lanes: +List<Lane>, +bs: +List<Nat>, +have: Nat) -> {rates(lanes_after(den, cap, lanes, bs, have)) == rates(lanes) : Nat}:
  match lanes:
    case Nil{}:
      {==}
    case Con{Lane{+r, l, d}, +rest}:
      +h2 = Nat.min(cap, Nat.add(have, head0(bs)))
      %Equal.sym(Nat, rates(lanes_after(den, cap, rest, tail0(bs), h2)), rates(rest), rates_same(den, cap, rest, tail0(bs), h2)) : {Nat.add(r, _) == Nat.add(r, rates(rest)) : Nat}
      {==}

def lates_same(+den: Nat, +cap: Nat, lanes: +List<Lane>, +bs: +List<Nat>, +have: Nat) -> {lates(lanes_after(den, cap, lanes, bs, have)) == lates(lanes) : Nat}:
  match lanes:
    case Nil{}:
      {==}
    case Con{Lane{r, +l, d}, +rest}:
      +h2 = Nat.min(cap, Nat.add(have, head0(bs)))
      %Equal.sym(Nat, lates(lanes_after(den, cap, rest, tail0(bs), h2)), lates(rest), lates_same(den, cap, rest, tail0(bs), h2)) : {Nat.add(l, _) == Nat.add(l, lates(rest)) : Nat}
      {==}

# ---- What a crafter can count on ----
#
# x <= den * have + debts, with x at most a full store. A tick adds the rates.

def with_full(+x: Nat, +a: Nat, +b: Nat, +c: Nat, h: I.covers(x, a)) -> I.covers(x, Nat.add(Nat.add(a, b), c)):
  C.lin1([x, a, b, c], C.V{0n}, C.V{1n}, C.V{0n}, C.P{C.P{C.V{1n}, C.V{2n}}, C.V{3n}}, {==}, h)

def one(room: Nat, +x: Nat, +den: Nat, +cap: Nat, +have: Nat, +b: Nat, +r: Nat, +d: Nat, +o: Nat, +e: {Nat.sub(cap, have) == room : Nat},
  w: Craft.Which(cap, Nat.add(have, b), Nat.min(cap, Nat.add(have, b))),
  +full: I.covers(x, Nat.mul(den, cap)), +h: I.covers(x, Nat.add(Nat.add(Nat.mul(den, have), Nat.add(d, r)), o))) ->
    I.covers(x, Nat.add(Nat.add(Nat.mul(den, Nat.min(cap, Nat.add(have, b))), K.owes(room, r, den, b, d)), o)):
  match room w:
    case room Inl{(+m, u)}:
      %Equal.sym(Nat, Nat.min(cap, Nat.add(have, b)), cap, m) : I.covers(x, Nat.add(Nat.add(Nat.mul(den, _), K.owes(room, r, den, b, d)), o))
      with_full(x, Nat.mul(den, cap), K.owes(room, r, den, b, d), o, full)
    case 0n Inr{+m}:
      %Equal.sym(Nat, Nat.min(cap, Nat.add(have, b)), Nat.add(have, b), m) : I.covers(x, Nat.add(Nat.add(Nat.mul(den, _), 0n), o))
      with_full(x, Nat.mul(den, Nat.add(have, b)), 0n, o,
        Rep.le_trans(x, Nat.mul(den, cap), Nat.mul(den, Nat.add(have, b)), full,
          C.scale(den, cap, Nat.add(have, b), Rep.le_trans(cap, have, Nat.add(have, b), Craft.no_gap(cap, have, Equal.sym(Nat, Nat.sub(cap, have), 0n, e)), I.base(have, b)))))
    case 1n+k Inr{+m}:
      %Equal.sym(Nat, Nat.min(cap, Nat.add(have, b)), Nat.add(have, b), m) : I.covers(x, Nat.add(Nat.add(Nat.mul(den, _), Nat.sub(Nat.add(d, r), Nat.mul(den, b))), o))
      %Equal.sym(Nat, Nat.mul(den, Nat.add(have, b)), Nat.add(Nat.mul(den, have), Nat.mul(den, b)), A.mul_add(den, have, b)) :
        I.covers(x, Nat.add(Nat.add(_, Nat.sub(Nat.add(d, r), Nat.mul(den, b))), o))
      C.lin1([x, Nat.mul(den, have), Nat.mul(den, b), d, r, o, Nat.sub(Nat.add(d, r), Nat.mul(den, b))],
        C.P{C.V{0n}, C.P{C.V{3n}, C.V{4n}}}, C.P{C.P{C.P{C.V{1n}, C.P{C.V{3n}, C.V{4n}}}, C.V{5n}}, C.P{C.V{6n}, C.V{2n}}},
        C.V{0n}, C.P{C.P{C.P{C.V{1n}, C.V{2n}}, C.V{6n}}, C.V{5n}}, {==},
        I.combine(x, Nat.add(Nat.add(Nat.mul(den, have), Nat.add(d, r)), o), Nat.add(d, r), Nat.add(Nat.sub(Nat.add(d, r), Nat.mul(den, b)), Nat.mul(den, b)),
          h, Craft.back(Nat.add(d, r), Nat.mul(den, b))))

def fill(+x: Nat, +den: Nat, +cap: Nat, lanes: +List<Lane>, +bs: +List<Nat>, +have: Nat, +o: Nat,
  +full: I.covers(x, Nat.mul(den, cap)), +h: I.covers(x, Nat.add(Nat.add(Nat.mul(den, have), Nat.add(debts(lanes), rates(lanes))), o))) ->
    I.covers(x, Nat.add(Nat.add(Nat.mul(den, stock_after(cap, lanes, bs, have)), debts(lanes_after(den, cap, lanes, bs, have))), o)):
  match lanes:
    case Nil{}:
      h
    case Con{Lane{+r, l, +d}, +rest}:
      +b = head0(bs)
      +h2 = Nat.min(cap, Nat.add(have, b))
      +d2 = K.owes(Nat.sub(cap, have), r, den, b, d)
      +more = Nat.add(debts(rest), rates(rest))
      +s = stock_after(cap, rest, tail0(bs), h2)
      +ds = debts(lanes_after(den, cap, rest, tail0(bs), h2))
      C.lin1([x, Nat.mul(den, s), ds, d2, o], C.V{0n}, C.P{C.P{C.V{1n}, C.V{2n}}, C.P{C.V{3n}, C.V{4n}}},
        C.V{0n}, C.P{C.P{C.V{1n}, C.P{C.V{3n}, C.V{2n}}}, C.V{4n}}, {==},
        fill(x, den, cap, rest, tail0(bs), h2, Nat.add(d2, o), full,
          C.lin1([x, Nat.mul(den, h2), d2, debts(rest), rates(rest), o], C.V{0n}, C.P{C.P{C.V{1n}, C.V{2n}}, C.P{C.P{C.V{3n}, C.V{4n}}, C.V{5n}}},
            C.V{0n}, C.P{C.P{C.V{1n}, C.P{C.V{3n}, C.V{4n}}}, C.P{C.V{2n}, C.V{5n}}}, {==},
            one(Nat.sub(cap, have), x, den, cap, have, b, r, d, Nat.add(more, o), {==}, Craft.which(cap, Nat.add(have, b)), full,
              C.lin1([x, Nat.mul(den, have), d, r, debts(rest), rates(rest), o],
                C.V{0n}, C.P{C.P{C.V{1n}, C.P{C.P{C.V{2n}, C.V{4n}}, C.P{C.V{3n}, C.V{5n}}}}, C.V{6n}},
                C.V{0n}, C.P{C.P{C.V{1n}, C.P{C.V{2n}, C.V{3n}}}, C.P{C.P{C.V{4n}, C.V{5n}}, C.V{6n}}}, {==}, h)))))
