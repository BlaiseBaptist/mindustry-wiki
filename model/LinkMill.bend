import Base
import ../Inventory.bend as I
import ./Machine.bend as M
import ./Repeat.bend as Rep
import ./Arith.bend as A
import ./Calm.bend as C
import ./LinkLaw.bend as K
import ./LinkCraft.bend as Craft
import ./LinkStock.bend as Stock

# A crafter with any number of inputs, each over any number of links, takes links
# that are late, and is itself late by at most a fixed amount.
#
# mill: a craft takes 10 + over ticks; asked for num products every den ticks; it
# keeps at most 1 + spare products. base is a debt that no empty store allows.

type Mill is Data:
  Mill{num: Nat, den: Nat, over: Nat, spare: Nat, base: Nat}

type Work is Data:
  Work{slots: +List<Stock.Slot>, kept: Nat, done: Nat, wait: Nat, debt: Nat}

# ---- What the stores and links must be ----

def Fine(+num: Nat, +den: Nat, +base: Nat, +top: Nat, slots: +List<Stock.Slot>) -> Data:
  match slots:
    case Nil{}:
      Unit
    case Con{Stock.Slot{+need, cap, have, +lanes}, rest}:
      M.Both(M.Both(I.covers(Nat.add(Nat.mul(den, A.pred(need)), Stock.lates(lanes)), Nat.mul(need, base)),
          M.Both(I.covers(Nat.mul(need, top), Nat.mul(den, cap)), I.covers(Nat.mul(need, num), Stock.rates(lanes)))),
        Fine(num, den, base, top, rest))

# The debt d is covered by what is in the stores, on the way late, and made.
def Owe(+den: Nat, +d: Nat, +q: Nat, slots: +List<Stock.Slot>) -> Data:
  match slots:
    case Nil{}:
      Unit
    case Con{Stock.Slot{+need, cap, have, lanes}, rest}:
      M.Both(I.covers(Nat.mul(need, d), Nat.add(Nat.add(Nat.mul(den, have), Stock.debts(lanes)), Nat.mul(need, Nat.mul(den, q)))),
        Owe(den, d, q, rest))

def HeldAll(slots: +List<Stock.Slot>) -> Data:
  match slots:
    case Nil{}:
      Unit
    case Con{Stock.Slot{need, cap, have, lanes}, rest}:
      M.Both(Stock.Held(lanes), HeldAll(rest))

# ---- The stores in a tick ----

def heads(bss: +List<+List<Nat>>) -> +List<Nat>:
  match bss:
    case Nil{}:
      Nil{}
    case Con{b, r}:
      b

def tails(bss: +List<+List<Nat>>) -> +List<+List<Nat>>:
  match bss:
    case Nil{}:
      Nil{}
    case Con{b, r}:
      r

def filled(+den: Nat, slots: +List<Stock.Slot>, +bss: +List<+List<Nat>>) -> +List<Stock.Slot>:
  match slots:
    case Nil{}:
      Nil{}
    case Con{Stock.Slot{need, +cap, +have, +lanes}, rest}:
      +bs = heads(bss)
      Stock.Slot{need, cap, Stock.stock_after(cap, lanes, bs, have), Stock.lanes_after(den, cap, lanes, bs, have)} <> filled(den, rest, tails(bss))

def ready(slots: +List<Stock.Slot>) -> Bool:
  match slots:
    case Nil{}:
      True{}
    case Con{Stock.Slot{need, cap, have, lanes}, rest}:
      Nat.is_le(need, have) && ready(rest)

def used(hit: Bool, slots: +List<Stock.Slot>) -> +List<Stock.Slot>:
  match hit slots:
    case False{} slots:
      slots
    case True{} Nil{}:
      Nil{}
    case True{} Con{Stock.Slot{+need, cap, have, lanes}, rest}:
      Stock.Slot{need, cap, Nat.sub(have, need), lanes} <> used(True{}, rest)

def after(+m: Mill, +room: Nat, +bss: +List<+List<Nat>>, s: Work) -> Work:
  match m s:
    case Mill{+num, +den, +over, +spare, base} Work{slots, +kept, +done, +wait, +debt}:
      +fs = filled(den, slots, bss)
      +go = ready(fs) && Nat.is_lt(kept, 1n+spare)
      +last = Nat.is_eq(done, 9n+over)
      +t = Craft.turn(go, last, room, kept, done, wait)
      Work{used(go && last, fs), Craft.kept_of(t), Craft.done_of(t), Craft.wait_of(t), K.owes(room, num, den, Craft.gave_of(t), debt)}

def gives(+m: Mill, +room: Nat, +bss: +List<+List<Nat>>, s: Work) -> Nat:
  match m s:
    case Mill{num, +den, +over, +spare, base} Work{slots, +kept, +done, +wait, debt}:
      Craft.gave_of(Craft.turn(ready(filled(den, slots, bss)) && Nat.is_lt(kept, 1n+spare), Nat.is_eq(done, 9n+over), room, kept, done, wait))

# ---- Small facts ----

def le_eq(+a: Nat, +b: Nat, e: {a == b : Nat}) -> I.covers(a, b):
  %e : I.covers(a, _)
  Rep.le_refl(a)

def two_and(+a: Nat, +b: Nat, +c: Nat, +d: Nat, x: I.covers(a, b), y: I.covers(c, d)) -> I.covers(Nat.add(a, c), Nat.add(b, d)):
  I.combine(a, b, c, d, x, y)

# n (den (g + q)) = n (den g) + n (den q)
def share(+n: Nat, +den: Nat, +g: Nat, +q: Nat) -> {Nat.mul(n, Nat.mul(den, Nat.add(g, q))) == Nat.add(Nat.mul(n, Nat.mul(den, g)), Nat.mul(n, Nat.mul(den, q))) : Nat}:
  %Equal.sym(Nat, Nat.mul(den, Nat.add(g, q)), Nat.add(Nat.mul(den, g), Nat.mul(den, q)), A.mul_add(den, g, q)) :
    {Nat.mul(n, _) == Nat.add(Nat.mul(n, Nat.mul(den, g)), Nat.mul(n, Nat.mul(den, q))) : Nat}
  A.mul_add(n, Nat.mul(den, g), Nat.mul(den, q))

# ---- The arrivals of a tick ----

def fine_filled(+num: Nat, +den: Nat, +base: Nat, +top: Nat, slots: +List<Stock.Slot>, +bss: +List<+List<Nat>>, h: Fine(num, den, base, top, slots)) ->
    Fine(num, den, base, top, filled(den, slots, bss)):
  match slots:
    case Nil{}:
      Unit{}
    case Con{Stock.Slot{+need, +cap, +have, +lanes}, +rest}:
      ((a, (b, c)), more) = h
      +bs = heads(bss)
      +ls = Stock.lanes_after(den, cap, lanes, bs, have)
      (((%Equal.sym(Nat, Stock.lates(ls), Stock.lates(lanes), Stock.lates_same(den, cap, lanes, bs, have)) : I.covers(Nat.add(Nat.mul(den, A.pred(need)), _), Nat.mul(need, base));
         a),
        (b, (%Equal.sym(Nat, Stock.rates(ls), Stock.rates(lanes), Stock.rates_same(den, cap, lanes, bs, have)) : I.covers(Nat.mul(need, num), _);
         c))),
       fine_filled(num, den, base, top, rest, tails(bss), more))

def owe_filled(+num: Nat, +den: Nat, +base: Nat, +top: Nat, +d: Nat, +q: Nat, slots: +List<Stock.Slot>, +bss: +List<+List<Nat>>, +small: I.covers(Nat.add(d, num), top),
  h: Fine(num, den, base, top, slots), o: Owe(den, d, q, slots)) -> Owe(den, Nat.add(d, num), q, filled(den, slots, bss)):
  match slots:
    case Nil{}:
      Unit{}
    case Con{Stock.Slot{+need, +cap, +have, +lanes}, +rest}:
      ((a, (b, c)), more) = h
      (u, us) = o
      +bs = heads(bss)
      +k = Nat.mul(need, Nat.mul(den, q))
      (Stock.fill(Nat.mul(need, Nat.add(d, num)), den, cap, lanes, bs, have, k,
          Rep.le_trans(Nat.mul(need, Nat.add(d, num)), Nat.mul(need, top), Nat.mul(den, cap), C.scale(need, Nat.add(d, num), top, small), b),
          (%Equal.sym(Nat, Nat.mul(need, Nat.add(d, num)), Nat.add(Nat.mul(need, d), Nat.mul(need, num)), A.mul_add(need, d, num)) :
              I.covers(_, Nat.add(Nat.add(Nat.mul(den, have), Nat.add(Stock.debts(lanes), Stock.rates(lanes))), k));
           C.lin1([Nat.mul(need, d), Nat.mul(need, num), Nat.mul(den, have), Stock.debts(lanes), Stock.rates(lanes), k],
             C.P{C.V{0n}, C.V{1n}}, C.P{C.P{C.P{C.V{2n}, C.V{3n}}, C.V{5n}}, C.V{4n}},
             C.P{C.V{0n}, C.V{1n}}, C.P{C.P{C.V{2n}, C.P{C.V{3n}, C.V{4n}}}, C.V{5n}}, {==},
             two_and(Nat.mul(need, d), Nat.add(Nat.add(Nat.mul(den, have), Stock.debts(lanes)), k), Nat.mul(need, num), Stock.rates(lanes), u, c)))),
       owe_filled(num, den, base, top, d, q, rest, tails(bss), small, more, us))

# ---- An empty store bounds the debt ----

def short_up(+a: Nat, +b: Nat, h: I.covers(b, A.pred(a)), e: M.No(Nat.is_le(a, b))) -> I.covers(1n+b, a):
  match a:
    case 0n:
      Empty.absurd(I.covers(1n+b, 0n), A.true_false((%A.zero_le(b) : {_ == False{} : Bool}; e)))
    case 1n++c:
      h

def short(+need: Nat, +have: Nat, +e: M.No(Nat.is_le(need, have))) -> I.covers(have, A.pred(need)):
  match need have:
    case 0n have:
      Empty.absurd(I.covers(have, 0n), A.true_false((%A.zero_le(have) : {_ == False{} : Bool}; e)))
    case 1n++a 0n:
      Unit{}
    case 1n++a 1n++b:
      short_up(a, b, short(a, b, e), e)

def nothing(+n: Nat, +den: Nat, +a: Nat) -> {Nat.add(a, Nat.mul(n, Nat.mul(den, 0n))) == a : Nat}:
  %Equal.sym(Nat, Nat.mul(den, 0n), 0n, A.mul_zero(den)) : {Nat.add(a, Nat.mul(n, _)) == a : Nat}
  %Equal.sym(Nat, Nat.mul(n, 0n), 0n, A.mul_zero(n)) : {Nat.add(a, _) == a : Nat}
  A.add_zero(a)

# need * x is covered by a store one item short of need, and what is late.
def starve_one(+need: Nat, +x: Nat, +den: Nat, +have: Nat, +owed: Nat, +late: Nat, +base: Nat, +e: M.No(Nat.is_le(need, have)),
  u: I.covers(Nat.mul(need, x), Nat.add(Nat.add(Nat.mul(den, have), owed), Nat.mul(need, Nat.mul(den, 0n)))), v: I.covers(owed, late),
  a: I.covers(Nat.add(Nat.mul(den, A.pred(need)), late), Nat.mul(need, base))) -> I.covers(x, base):
  match need:
    case 0n:
      Empty.absurd(I.covers(x, base), A.true_false((%A.zero_le(have) : {_ == False{} : Bool}; e)))
    case 1n++n:
      Craft.cancel(n, x, base,
        Rep.le_trans(Nat.mul(1n+n, x), Nat.add(Nat.mul(den, n), late), Nat.mul(1n+n, base),
          C.lin1([Nat.mul(1n+n, x), Nat.mul(den, have), owed, Nat.mul(den, n), late],
            C.P{C.V{0n}, C.P{C.V{2n}, C.V{1n}}}, C.P{C.P{C.V{1n}, C.V{2n}}, C.P{C.V{4n}, C.V{3n}}}, C.V{0n}, C.P{C.V{3n}, C.V{4n}}, {==},
            two_and(Nat.mul(1n+n, x), Nat.add(Nat.mul(den, have), owed), Nat.add(owed, Nat.mul(den, have)), Nat.add(late, Nat.mul(den, n)),
              (%nothing(1n+n, den, Nat.add(Nat.mul(den, have), owed)) : I.covers(Nat.mul(1n+n, x), _); u),
              two_and(owed, late, Nat.mul(den, have), Nat.mul(den, n), v, C.scale(den, have, n, short(1n+n, have, e))))),
          a),
        Craft.side(x, base))

def starve(b: Bool, +num: Nat, +den: Nat, +base: Nat, +top: Nat, +x: Nat, +need: Nat, +cap: Nat, +have: Nat, +lanes: +List<Stock.Lane>, +rest: +List<Stock.Slot>,
  +e: {Nat.is_le(need, have) == b : Bool}, more: M.No(ready(rest)) -> Fine(num, den, base, top, rest) -> Owe(den, x, 0n, rest) -> HeldAll(rest) -> I.covers(x, base),
  r: M.No(b && ready(rest)), h: Fine(num, den, base, top, Con{Stock.Slot{need, cap, have, lanes}, rest}), o: Owe(den, x, 0n, Con{Stock.Slot{need, cap, have, lanes}, rest}),
  l: HeldAll(Con{Stock.Slot{need, cap, have, lanes}, rest})) -> I.covers(x, base):
  match b:
    case True{}:
      (a, f) = h
      (u, us) = o
      (v, vs) = l
      more(r, f, us, vs)
    case False{}:
      ((a, c), f) = h
      (u, us) = o
      (v, vs) = l
      starve_one(need, x, den, have, Stock.debts(lanes), Stock.lates(lanes), base, e, u, Stock.debts_most(lanes, v), a)

def starved(+num: Nat, +den: Nat, +base: Nat, +top: Nat, +x: Nat, slots: +List<Stock.Slot>, r: M.No(ready(slots)), h: Fine(num, den, base, top, slots),
  o: Owe(den, x, 0n, slots), l: HeldAll(slots)) -> I.covers(x, base):
  match slots:
    case Nil{}:
      Empty.absurd(I.covers(x, base), A.true_false(r))
    case Con{Stock.Slot{+need, +cap, +have, +lanes}, +rest}:
      starve(Nat.is_le(need, have), num, den, base, top, x, need, cap, have, lanes, rest, {==},
        r2 => h2 => o2 => l2 => starved(num, den, base, top, x, rest, r2, h2, o2, l2), r, h, o, l)

# ---- The craft and the handing out ----

def none_left(x: Nat, y: Nat, h: I.covers(1n+x, y)) -> {Nat.sub(x, y) == 0n : Nat}:
  match x y:
    case 0n y:
      {==}
    case 1n+a 0n:
      match h:
    case 1n+a 1n+b:
      none_left(a, b, h)

# The debt falls by den for each item given; the stores by need for a craft.
def lower_debt(+n: Nat, +x: Nat, +dg: Nat, +o: Nat, w: I.covers(dg, x) | I.covers(1n+x, dg), h: I.covers(Nat.mul(n, x), Nat.add(o, Nat.mul(n, dg)))) ->
    I.covers(Nat.mul(n, Nat.sub(x, dg)), o):
  match w:
    case Inl{+f}:
      C.cancel_r(Nat.mul(n, dg), Nat.mul(n, Nat.sub(x, dg)), o,
        (%A.mul_add(n, Nat.sub(x, dg), dg) : I.covers(_, Nat.add(o, Nat.mul(n, dg)));
         %Equal.sym(Nat, Nat.add(Nat.sub(x, dg), dg), x, Craft.fit(x, dg, f)) : I.covers(Nat.mul(n, _), Nat.add(o, Nat.mul(n, dg)));
         h))
    case Inr{f}:
      %Equal.sym(Nat, Nat.sub(x, dg), 0n, none_left(x, dg, f)) : I.covers(Nat.mul(n, _), o)
      %Equal.sym(Nat, Nat.mul(n, 0n), 0n, A.mul_zero(n)) : I.covers(_, o)
      Unit{}

def roomy(a: Nat, b: Nat, e: M.Yes(Nat.is_le(a, b))) -> I.covers(a, b):
  match a b:
    case 0n b:
      Unit{}
    case 1n+x 0n:
      Empty.absurd(I.covers(1n+x, 0n), A.false_true(e))
    case 1n+x 1n+y:
      roomy(x, y, e)

def same_one(+n: Nat, +den: Nat, +s: Nat, +x: Nat, +q: Nat, +g: Nat, +q2: Nat, +e: {Nat.add(g, q2) == q : Nat}, h: I.covers(Nat.mul(n, x), Nat.add(s, Nat.mul(n, Nat.mul(den, q))))) ->
    I.covers(Nat.mul(n, Nat.sub(x, Nat.mul(den, g))), Nat.add(s, Nat.mul(n, Nat.mul(den, q2)))):
  +ng = Nat.mul(n, Nat.mul(den, g))
  +nq = Nat.mul(n, Nat.mul(den, q2))
  lower_debt(n, x, Nat.mul(den, g), Nat.add(s, nq), Craft.side(Nat.mul(den, g), x),
    C.lin1([Nat.mul(n, x), s, ng, nq], C.V{0n}, C.P{C.V{1n}, C.P{C.V{2n}, C.V{3n}}}, C.V{0n}, C.P{C.P{C.V{1n}, C.V{3n}}, C.V{2n}}, {==},
      (%share(n, den, g, q2) : I.covers(Nat.mul(n, x), Nat.add(s, _));
       %Equal.sym(Nat, Nat.add(g, q2), q, e) : I.covers(Nat.mul(n, x), Nat.add(s, Nat.mul(n, Nat.mul(den, _))));
       h)))

def owe_same(+den: Nat, +x: Nat, +q: Nat, +g: Nat, +q2: Nat, slots: +List<Stock.Slot>, +e: {Nat.add(g, q2) == q : Nat}, o: Owe(den, x, q, slots)) ->
    Owe(den, Nat.sub(x, Nat.mul(den, g)), q2, slots):
  match slots:
    case Nil{}:
      Unit{}
    case Con{Stock.Slot{+need, cap, +have, +lanes}, +rest}:
      (u, us) = o
      (same_one(need, den, Nat.add(Nat.mul(den, have), Stock.debts(lanes)), x, q, g, q2, e, u), owe_same(den, x, q, g, q2, rest, e, us))

# n (den (1 + q)) = den n + n (den q)
def one_more(+n: Nat, +den: Nat, +q: Nat) -> {Nat.mul(n, Nat.mul(den, 1n+q)) == Nat.add(Nat.mul(den, n), Nat.mul(n, Nat.mul(den, q))) : Nat}:
  %Equal.sym(Nat, Nat.mul(den, 1n+q), Nat.add(den, Nat.mul(den, q)), A.mul_succ(den, q)) : {Nat.mul(n, _) == Nat.add(Nat.mul(den, n), Nat.mul(n, Nat.mul(den, q))) : Nat}
  %A.mul_comm(n, den) : {Nat.mul(n, Nat.add(den, Nat.mul(den, q))) == Nat.add(_, Nat.mul(n, Nat.mul(den, q))) : Nat}
  A.mul_add(n, den, Nat.mul(den, q))

def owe_took(+den: Nat, +x: Nat, +q: Nat, +g: Nat, +q2: Nat, slots: +List<Stock.Slot>, +e: {Nat.add(g, q2) == 1n+q : Nat}, +r: M.Yes(ready(slots)), o: Owe(den, x, q, slots)) ->
    Owe(den, Nat.sub(x, Nat.mul(den, g)), q2, used(True{}, slots)):
  match slots:
    case Nil{}:
      Unit{}
    case Con{Stock.Slot{+need, cap, +have, +lanes}, +rest}:
      (u, us) = o
      +left = Nat.sub(have, need)
      +s = Nat.add(Nat.mul(den, left), Stock.debts(lanes))
      +nq = Nat.mul(need, Nat.mul(den, q))
      +fits = Craft.fit(have, need, roomy(need, have, M.left(Nat.is_le(need, have), ready(rest), r)))
      (same_one(need, den, s, x, 1n+q, g, q2, e,
          (%Equal.sym(Nat, Nat.mul(need, Nat.mul(den, 1n+q)), Nat.add(Nat.mul(den, need), nq), one_more(need, den, q)) : I.covers(Nat.mul(need, x), Nat.add(s, _));
           C.lin1([Nat.mul(need, x), Nat.mul(den, left), Nat.mul(den, need), Stock.debts(lanes), nq],
             C.V{0n}, C.P{C.P{C.P{C.V{1n}, C.V{2n}}, C.V{3n}}, C.V{4n}}, C.V{0n}, C.P{C.P{C.V{1n}, C.V{3n}}, C.P{C.V{2n}, C.V{4n}}}, {==},
             (%A.mul_add(den, left, need) : I.covers(Nat.mul(need, x), Nat.add(Nat.add(_, Stock.debts(lanes)), nq));
              %Equal.sym(Nat, Nat.add(left, need), have, fits) : I.covers(Nat.mul(need, x), Nat.add(Nat.add(Nat.mul(den, _), Stock.debts(lanes)), nq));
              u)))),
        owe_took(den, x, q, g, q2, rest, e, M.right(Nat.is_le(need, have), ready(rest), r), us))

def fine_used(+num: Nat, +den: Nat, +base: Nat, +top: Nat, hit: Bool, slots: +List<Stock.Slot>, h: Fine(num, den, base, top, slots)) ->
    Fine(num, den, base, top, used(hit, slots)):
  match hit slots:
    case False{} slots:
      h
    case True{} Nil{}:
      Unit{}
    case True{} Con{Stock.Slot{+need, cap, have, lanes}, rest}:
      (a, f) = h
      (a, fine_used(num, den, base, top, True{}, rest, f))

# Nothing owed: every store covers it.
def owe_nothing(+den: Nat, +q: Nat, slots: +List<Stock.Slot>) -> Owe(den, 0n, q, slots):
  match slots:
    case Nil{}:
      Unit{}
    case Con{Stock.Slot{+need, cap, +have, +lanes}, rest}:
      ((%Equal.sym(Nat, Nat.mul(need, 0n), 0n, A.mul_zero(need)) : I.covers(_, Nat.add(Nat.add(Nat.mul(den, have), Stock.debts(lanes)), Nat.mul(need, Nat.mul(den, q))));
        Unit{}), owe_nothing(den, q, rest))

# ---- The debt ----

def slack_most(kept: Nat, p: Nat, w: Nat, +over: Nat, a: I.covers(p, 9n+over), b: I.covers(w, 4n)) -> I.covers(Craft.slack(kept, p, w), 13n+over):
  match kept p w:
    case 0n p w:
      I.prepend(p, 4n, 9n+over, a)
    case 1n+k 0n 0n:
      Unit{}
    case 1n+k 0n 1n:
      Unit{}
    case 1n+k 0n 2n:
      Unit{}
    case 1n+k 0n 3n:
      Unit{}
    case 1n+k 0n 4n:
      Unit{}
    case 1n+k 0n 5n+y:
      match b:
    case 1n+k 1n 0n:
      Unit{}
    case 1n+k 1n 1n:
      Unit{}
    case 1n+k 1n 2n:
      Unit{}
    case 1n+k 1n 3n:
      Unit{}
    case 1n+k 1n 4n:
      Unit{}
    case 1n+k 1n 5n+y:
      match b:
    case 1n+k 2n 0n:
      Unit{}
    case 1n+k 2n 1n:
      Unit{}
    case 1n+k 2n 2n:
      Unit{}
    case 1n+k 2n 3n:
      Unit{}
    case 1n+k 2n 4n:
      Unit{}
    case 1n+k 2n 5n+y:
      match b:
    case 1n+k 3n 0n:
      Unit{}
    case 1n+k 3n 1n:
      Unit{}
    case 1n+k 3n 2n:
      Unit{}
    case 1n+k 3n 3n:
      Unit{}
    case 1n+k 3n 4n:
      Unit{}
    case 1n+k 3n 5n+y:
      match b:
    case 1n+k 4n 0n:
      Unit{}
    case 1n+k 4n 1n:
      Unit{}
    case 1n+k 4n 2n:
      Unit{}
    case 1n+k 4n 3n:
      Unit{}
    case 1n+k 4n 4n:
      Unit{}
    case 1n+k 4n 5n+y:
      match b:
    case 1n+k 5n++x 0n:
      C.lin1([x, over], C.V{0n}, C.P{C.K{4n}, C.V{1n}}, C.P{C.K{5n}, C.P{C.V{0n}, C.K{0n}}}, C.P{C.K{13n}, C.V{1n}}, {==}, a)
    case 1n+k 5n++x 1n:
      C.lin1([x, over], C.V{0n}, C.P{C.K{4n}, C.V{1n}}, C.P{C.K{5n}, C.P{C.V{0n}, C.K{1n}}}, C.P{C.K{13n}, C.V{1n}}, {==}, a)
    case 1n+k 5n++x 2n:
      C.lin1([x, over], C.V{0n}, C.P{C.K{4n}, C.V{1n}}, C.P{C.K{5n}, C.P{C.V{0n}, C.K{2n}}}, C.P{C.K{13n}, C.V{1n}}, {==}, a)
    case 1n+k 5n++x 3n:
      C.lin1([x, over], C.V{0n}, C.P{C.K{4n}, C.V{1n}}, C.P{C.K{5n}, C.P{C.V{0n}, C.K{3n}}}, C.P{C.K{13n}, C.V{1n}}, {==}, a)
    case 1n+k 5n++x 4n:
      C.lin1([x, over], C.V{0n}, C.P{C.K{4n}, C.V{1n}}, C.P{C.K{5n}, C.P{C.V{0n}, C.K{4n}}}, C.P{C.K{13n}, C.V{1n}}, {==}, a)
    case 1n+k 5n+x 5n+y:
      match b:

def swap(+a: Nat, +g: Nat, +t: Nat) -> {Nat.mul(a, Nat.mul(g, t)) == Nat.mul(g, Nat.mul(a, t)) : Nat}:
  %A.mul_assoc(a, g, t) : {_ == Nat.mul(g, Nat.mul(a, t)) : Nat}
  %A.mul_assoc(g, a, t) : {Nat.mul(Nat.mul(a, g), t) == _ : Nat}
  %A.mul_comm(a, g) : {Nat.mul(Nat.mul(a, g), t) == Nat.mul(_, t) : Nat}
  {==}

def paid(+num: Nat, +den: Nat, +base: Nat, +time: Nat, +d: Nat, +old: Nat, +g: Nat, +new: Nat, +h: I.covers(d, Nat.add(base, Nat.mul(num, old))),
  +pay: I.covers(1n+old, Nat.add(new, Nat.mul(g, time))), +rate: I.covers(Nat.mul(num, time), den)) ->
    I.covers(Nat.sub(Nat.add(d, num), Nat.mul(den, g)), Nat.add(base, Nat.mul(num, new))):
  +no = Nat.mul(num, old)
  +nn = Nat.mul(num, new)
  +gt = Nat.mul(num, Nat.mul(g, time))
  +grown = {(%A.mul_succ(num, old) : I.covers(_, Nat.add(nn, gt));
     %A.mul_add(num, new, Nat.mul(g, time)) : I.covers(Nat.mul(num, 1n+old), _);
     C.scale(num, 1n+old, Nat.add(new, Nat.mul(g, time)), pay)) : I.covers(Nat.add(num, no), Nat.add(nn, gt))}
  +given = {(%A.mul_comm(g, den) : I.covers(gt, _);
     %Equal.sym(Nat, gt, Nat.mul(g, Nat.mul(num, time)), swap(num, g, time)) : I.covers(_, Nat.mul(g, den));
     C.scale(g, Nat.mul(num, time), den, rate)) : I.covers(gt, Nat.mul(den, g))}
  Craft.low(Nat.add(d, num), Nat.add(base, nn), Nat.mul(den, g),
    C.lin1([d, num, base, no, nn, gt, Nat.mul(den, g)],
      C.P{C.P{C.V{0n}, C.P{C.V{1n}, C.V{3n}}}, C.V{5n}}, C.P{C.P{C.P{C.V{2n}, C.V{3n}}, C.P{C.V{4n}, C.V{5n}}}, C.V{6n}},
      C.P{C.V{0n}, C.V{1n}}, C.P{C.P{C.V{2n}, C.V{4n}}, C.V{6n}}, {==},
      two_and(Nat.add(d, Nat.add(num, no)), Nat.add(Nat.add(base, no), Nat.add(nn, gt)), gt, Nat.mul(den, g),
        two_and(d, Nat.add(base, no), Nat.add(num, no), Nat.add(nn, gt), h, grown), given)))

def pays_of(+old: Nat, +time: Nat, t: Craft.Turn, h: Craft.Pays(old, time, t)) ->
    I.covers(1n+old, Nat.add(Craft.slack(Craft.kept_of(t), Craft.done_of(t), Craft.wait_of(t)), Nat.mul(Craft.gave_of(t), time))):
  match t:
    case Craft.Turn{hit, gave, kept, done, wait}:
      h

def even_of(+all: Nat, t: Craft.Turn, h: Craft.Even(all, t)) -> {Nat.add(Craft.gave_of(t), Craft.kept_of(t)) == all : Nat}:
  match t:
    case Craft.Turn{hit, gave, kept, done, wait}:
      h

def bounds_of(+over: Nat, t: Craft.Turn, h: Craft.Bounds(over, t)) -> M.Both(I.covers(Craft.done_of(t), 9n+over), I.covers(Craft.wait_of(t), 4n)):
  match t:
    case Craft.Turn{hit, gave, kept, done, wait}:
      h

# ---- The invariant ----

def Good(m: Mill) -> Data:
  match m:
    case Mill{num, den, over, spare, base}:
      I.covers(Nat.mul(num, 10n+over), den)

def Safe(m: Mill, s: Work) -> Data:
  match m s:
    case Mill{+num, +den, +over, spare, +base} Work{+slots, +kept, +done, +wait, +debt}:
      M.Both(M.Both(Fine(num, den, base, Nat.add(base, Nat.mul(num, 14n+over)), slots), Owe(den, debt, kept, slots)),
        M.Both(I.covers(debt, Nat.add(base, Nat.mul(num, Craft.slack(kept, done, wait)))), M.Both(I.covers(done, 9n+over), I.covers(wait, 4n))))

def owe_turn(go: Bool, last: Bool, +den: Nat, +x: Nat, +q: Nat, +g: Nat, +q2: Nat, +fs: +List<Stock.Slot>, +lt: Bool, e: {Nat.add(g, q2) == Craft.all_of(go && last, q) : Nat},
  +eg: {(ready(fs) && lt) == go : Bool}, o: Owe(den, x, q, fs)) -> Owe(den, Nat.sub(x, Nat.mul(den, g)), q2, used(go && last, fs)):
  match go last:
    case False{} last:
      owe_same(den, x, q, g, q2, fs, e, o)
    case True{} False{}:
      owe_same(den, x, q, g, q2, fs, e, o)
    case True{} True{}:
      owe_took(den, x, q, g, q2, fs, e, M.left(ready(fs), lt, eg), o)

def no_ready(b: Bool, e: M.No(b && True{})) -> M.No(b):
  match b:
    case True{}:
      e
    case False{}:
      {==}

def debt_turn(idle: Bool, go: Bool, +last: Bool, +num: Nat, +den: Nat, +over: Nat, +spare: Nat, +base: Nat, +fs: +List<Stock.Slot>, +l: Nat, q: Nat, +p: Nat, +w: Nat, +d: Nat,
  +rate: I.covers(Nat.mul(num, 10n+over), den), fine: Fine(num, den, base, Nat.add(base, Nat.mul(num, 14n+over)), fs), owe: Owe(den, Nat.add(d, num), q, fs), held: HeldAll(fs),
  +h: I.covers(d, Nat.add(base, Nat.mul(num, Craft.slack(q, p, w)))), +wb: I.covers(w, 4n), +eg: {(ready(fs) && Nat.is_lt(q, 1n+spare)) == go : Bool},
  +el: {Nat.is_eq(p, 9n+over) == last : Bool}, +ei: {Craft.idle(go, q) == idle : Bool}, +t: Craft.Turn, +et: {Craft.turn(go, last, 1n+l, q, p, w) == t : Craft.Turn}) ->
    I.covers(Nat.sub(Nat.add(d, num), Nat.mul(den, Craft.gave_of(t))), Nat.add(base, Nat.mul(num, Craft.slack(Craft.kept_of(t), Craft.done_of(t), Craft.wait_of(t))))):
  match idle go q:
    case True{} False{} 0n:
      +n2 = Nat.mul(num, Craft.slack(Craft.kept_of(t), Craft.done_of(t), Craft.wait_of(t)))
      +dg = Nat.mul(den, Craft.gave_of(t))
      Craft.low(Nat.add(d, num), Nat.add(base, n2), dg,
        C.lin1([d, num, base, n2, dg], C.P{C.V{0n}, C.V{1n}}, C.V{2n}, C.P{C.V{0n}, C.V{1n}}, C.P{C.P{C.V{2n}, C.V{3n}}, C.V{4n}}, {==},
          starved(num, den, base, Nat.add(base, Nat.mul(num, 14n+over)), Nat.add(d, num), fs, no_ready(ready(fs), eg), fine, owe, held)))
    case True{} False{} 1n+q:
      Empty.absurd(I.covers(Nat.sub(Nat.add(d, num), Nat.mul(den, Craft.gave_of(t))), Nat.add(base, Nat.mul(num, Craft.slack(Craft.kept_of(t), Craft.done_of(t), Craft.wait_of(t))))), A.false_true(ei))
    case True{} True{} q:
      Empty.absurd(I.covers(Nat.sub(Nat.add(d, num), Nat.mul(den, Craft.gave_of(t))), Nat.add(base, Nat.mul(num, Craft.slack(Craft.kept_of(t), Craft.done_of(t), Craft.wait_of(t))))), A.false_true(ei))
    case False{} go q:
      +g = go
      +k = q
      paid(num, den, base, 10n+over, d, Craft.slack(k, p, w), Craft.gave_of(t), Craft.slack(Craft.kept_of(t), Craft.done_of(t), Craft.wait_of(t)), h,
        pays_of(Craft.slack(k, p, w), 10n+over, t,
          (%et : Craft.Pays(Craft.slack(k, p, w), 10n+over, _);
           Craft.pays(g, last, over, k, l, p, w, wb, el, ei))), rate)

def shape_of(+num: Nat, +den: Nat, +over: Nat, +spare: Nat, +base: Nat, +slots: +List<Stock.Slot>, +q: Nat, +p: Nat, +w: Nat, +d: Nat,
  s: Safe(Mill{num, den, over, spare, base}, Work{slots, q, p, w, d})) ->
    M.Both(I.covers(d, Nat.add(base, Nat.mul(num, Craft.slack(q, p, w)))), M.Both(I.covers(p, 9n+over), I.covers(w, 4n))):
  (a, b) = s
  b

def stores_of(+num: Nat, +den: Nat, +over: Nat, +spare: Nat, +base: Nat, +slots: +List<Stock.Slot>, +q: Nat, +p: Nat, +w: Nat, +d: Nat,
  s: Safe(Mill{num, den, over, spare, base}, Work{slots, q, p, w, d})) -> M.Both(Fine(num, den, base, Nat.add(base, Nat.mul(num, 14n+over)), slots), Owe(den, d, q, slots)):
  (a, b) = s
  a

# A debt that slack allows leaves room for one more tick below a full store.
def room_left(+num: Nat, +base: Nat, +over: Nat, +d: Nat, +old: Nat, h: I.covers(d, Nat.add(base, Nat.mul(num, old))), a: I.covers(old, 13n+over)) ->
    I.covers(Nat.add(d, num), Nat.add(base, Nat.mul(num, 14n+over))):
  %Equal.sym(Nat, Nat.mul(num, 14n+over), Nat.add(num, Nat.mul(num, 13n+over)), A.mul_succ(num, 13n+over)) : I.covers(Nat.add(d, num), Nat.add(base, _))
  C.lin1([d, num, base, Nat.mul(num, old), Nat.mul(num, 13n+over)], C.P{C.V{0n}, C.V{3n}}, C.P{C.P{C.V{2n}, C.V{3n}}, C.V{4n}},
    C.P{C.V{0n}, C.V{1n}}, C.P{C.V{2n}, C.P{C.V{1n}, C.V{4n}}}, {==},
    two_and(d, Nat.add(base, Nat.mul(num, old)), Nat.mul(num, old), Nat.mul(num, 13n+over), h, C.scale(num, old, 13n+over, a)))

# One tick keeps the invariant if the links that end here are late by no more than
# they may be after it, whatever room there is for the product.
def tick(room: Nat, +num: Nat, +den: Nat, +over: Nat, +spare: Nat, +base: Nat, +slots: +List<Stock.Slot>, +bss: +List<+List<Nat>>, +q: Nat, +p: Nat, +w: Nat, +d: Nat,
  +rate: I.covers(Nat.mul(num, 10n+over), den), +s: Safe(Mill{num, den, over, spare, base}, Work{slots, q, p, w, d}), +held: HeldAll(filled(den, slots, bss))) ->
    Safe(Mill{num, den, over, spare, base}, after(Mill{num, den, over, spare, base}, room, bss, Work{slots, q, p, w, d})):
  match room:
    case 0n:
      +x = stores_of(num, den, over, spare, base, slots, q, p, w, d, s)
      +fine = M.fst(Fine(num, den, base, Nat.add(base, Nat.mul(num, 14n+over)), slots), Owe(den, d, q, slots), x)
      +owe = M.snd(Fine(num, den, base, Nat.add(base, Nat.mul(num, 14n+over)), slots), Owe(den, d, q, slots), x)
      +y = shape_of(num, den, over, spare, base, slots, q, p, w, d, s)
      +h = M.fst(I.covers(d, Nat.add(base, Nat.mul(num, Craft.slack(q, p, w)))), M.Both(I.covers(p, 9n+over), I.covers(w, 4n)), y)
      +z = M.snd(I.covers(d, Nat.add(base, Nat.mul(num, Craft.slack(q, p, w)))), M.Both(I.covers(p, 9n+over), I.covers(w, 4n)), y)
      +pb = M.fst(I.covers(p, 9n+over), I.covers(w, 4n), z)
      +wb = M.snd(I.covers(p, 9n+over), I.covers(w, 4n), z)
      +fs = filled(den, slots, bss)
      +go = ready(fs) && Nat.is_lt(q, 1n+spare)
      +last = Nat.is_eq(p, 9n+over)
      +t = Craft.turn(go, last, 0n, q, p, w)
      ((fine_used(num, den, base, Nat.add(base, Nat.mul(num, 14n+over)), go && last, fs, fine_filled(num, den, base, Nat.add(base, Nat.mul(num, 14n+over)), slots, bss, fine)),
        owe_nothing(den, Craft.kept_of(t), used(go && last, fs))),
       (Unit{}, bounds_of(over, t, Craft.turn_bounds(go, last, 0n, q, p, w, over, pb, {==}))))
    case 1n++l:
      +x = stores_of(num, den, over, spare, base, slots, q, p, w, d, s)
      +fine = M.fst(Fine(num, den, base, Nat.add(base, Nat.mul(num, 14n+over)), slots), Owe(den, d, q, slots), x)
      +owe = M.snd(Fine(num, den, base, Nat.add(base, Nat.mul(num, 14n+over)), slots), Owe(den, d, q, slots), x)
      +y = shape_of(num, den, over, spare, base, slots, q, p, w, d, s)
      +h = M.fst(I.covers(d, Nat.add(base, Nat.mul(num, Craft.slack(q, p, w)))), M.Both(I.covers(p, 9n+over), I.covers(w, 4n)), y)
      +z = M.snd(I.covers(d, Nat.add(base, Nat.mul(num, Craft.slack(q, p, w)))), M.Both(I.covers(p, 9n+over), I.covers(w, 4n)), y)
      +pb = M.fst(I.covers(p, 9n+over), I.covers(w, 4n), z)
      +wb = M.snd(I.covers(p, 9n+over), I.covers(w, 4n), z)
      +fs = filled(den, slots, bss)
      +lt = Nat.is_lt(q, 1n+spare)
      +go = ready(fs) && lt
      +last = Nat.is_eq(p, 9n+over)
      +t = Craft.turn(go, last, 1n+l, q, p, w)
      +ff = fine_filled(num, den, base, Nat.add(base, Nat.mul(num, 14n+over)), slots, bss, fine)
      +oo = owe_filled(num, den, base, Nat.add(base, Nat.mul(num, 14n+over)), d, q, slots, bss, room_left(num, base, over, d, Craft.slack(q, p, w), h, slack_most(q, p, w, over, pb, wb)), fine, owe)
      ((fine_used(num, den, base, Nat.add(base, Nat.mul(num, 14n+over)), go && last, fs, ff),
        owe_turn(go, last, den, Nat.add(d, num), q, Craft.gave_of(t), Craft.kept_of(t), fs, lt,
          even_of(Craft.all_of(go && last, q), t, Craft.turn_even(go, last, 1n+l, q, p, w)), {==}, oo)),
       (debt_turn(Craft.idle(go, q), go, last, num, den, over, spare, base, fs, l, q, p, w, d, rate, ff, oo, held, h, wb, {==}, {==}, {==}, t, {==}),
        bounds_of(over, t, Craft.turn_bounds(go, last, 1n+l, q, p, w, over, pb, {==}))))
