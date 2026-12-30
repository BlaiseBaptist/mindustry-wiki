import Base
import ../Inventory.bend as I
import ./Machine.bend as M
import ./Arith.bend as A
import ./Repeat.bend as Rep
import ./LinkLaw.bend as K
import ./LinkStock.bend as Stock
import ./LinkMill.bend as Mill

# Two things that are false, so LinkLaw needs its lateness.
#
# 1. "The output of a print that keeps its rate is an arrival pattern as
#    AnySupply asks for." A pulverizer whose scrap is always on time still gives
#    its first sand too late (not_on_time).
# 2. "A crafter that keeps its rate under every arrival pattern that is on time
#    also keeps it when the arrivals are late by a constant." If the constant is
#    more than its store covers, it loses the same time again and again (loses).

# A pulverizer at full load (one a 40 ticks), one link of scrap.
def pulverizer() -> Mill.Mill:
  Mill.Mill{1n, 40n, 30n, 9n, 40n}

# A small crafter for the second: one item in, one out, 10 ticks, a store of 3. At
# full load it keeps its rate whenever its supply is on time (Mill.tick with base
# 10: 10 <= 10 and 10 + 14 <= 30).
def crusher(num: Nat) -> Mill.Mill:
  Mill.Mill{num, 10n, 0n, 9n, 10n}

def state(cap: Nat, late: Nat, have: Nat, owed: Nat, done: Nat, wait: Nat, debt: Nat) -> Mill.Work:
  Mill.Work{Con{Stock.Slot{1n, cap, have, Con{Stock.Lane{1n, late, owed}, Nil{}}}, Nil{}}, 0n, done, wait, debt}

def with(cap: Nat, late: Nat, have: Nat) -> Mill.Work:
  state(cap, late, have, 0n, 0n, 0n, 0n)

def bring(b: Nat) -> +List<+List<Nat>>:
  Con{Con{b, Nil{}}, Nil{}}

# There is always room for the product here.
def ends(+m: Mill.Mill, bs: +List<Nat>, +s: Mill.Work) -> Mill.Work:
  match bs:
    case Nil{}:
      s
    case Con{b, r}:
      ends(m, r, Mill.after(m, 2n, bring(b), s))

def slots(s: Mill.Work) -> +List<Stock.Slot>:
  match s:
    case Mill.Work{x, kept, done, wait, debt}:
      x

def lanes_on_time(ls: +List<Stock.Lane>) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{Stock.Lane{rate, late, debt}, r}:
      Nat.is_le(debt, late) && lanes_on_time(r)

def on_time(xs: +List<Stock.Slot>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{Stock.Slot{need, cap, have, lanes}, r}:
      lanes_on_time(lanes) && on_time(r)

# No link is ever later than it may be.
def held(bs: +List<Nat>, +m: Mill.Mill, +s: Mill.Work) -> Bool:
  match bs:
    case Nil{}:
      True{}
    case Con{+b, r}:
      +n = Mill.after(m, 2n, bring(b), s)
      on_time(slots(n)) && held(r, m, n)

def made(bs: +List<Nat>, +m: Mill.Mill, +s: Mill.Work) -> Nat:
  match bs:
    case Nil{}:
      0n
    case Con{+b, r}:
      Nat.add(Mill.gives(m, 2n, bring(b), s), made(r, m, Mill.after(m, 2n, bring(b), s)))

def debt(s: Mill.Work) -> Nat:
  match s:
    case Mill.Work{x, kept, done, wait, d}:
      d

def both(a: Bool, b: Bool, x: M.Yes(a), y: M.Yes(b)) -> M.Yes(a && b):
  match a:
    case True{}:
      y
    case False{}:
      x

# A run written out, state by state: what comes, what is given, the state after it.
# (The kernel would work out a state many times over; so it checks each tick alone.)
type Leg is Data:
  Leg{came: Nat, gave: Nat, next: Mill.Work}

def Path(+m: Mill.Mill, xs: +List<Leg>, +s: Mill.Work) -> Data:
  match xs:
    case Nil{}:
      Unit
    case Con{Leg{+b, g, +n}, r}:
      M.Both(M.Both({Mill.after(m, 2n, bring(b), s) == n : Mill.Work}, M.Both({Mill.gives(m, 2n, bring(b), s) == g : Nat}, M.Yes(on_time(slots(n))))), Path(m, r, n))

def comes(xs: +List<Leg>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{Leg{b, g, n}, r}:
      b <> comes(r)

def given(xs: +List<Leg>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{Leg{b, g, n}, r}:
      Nat.add(g, given(r))

def last(xs: +List<Leg>, s: Mill.Work) -> Mill.Work:
  match xs:
    case Nil{}:
      s
    case Con{Leg{b, g, n}, r}:
      last(r, n)

def path_ends(+m: Mill.Mill, xs: +List<Leg>, +s: Mill.Work, h: Path(m, xs, s)) -> {ends(m, comes(xs), s) == last(xs, s) : Mill.Work}:
  match xs:
    case Nil{}:
      {==}
    case Con{Leg{+b, g, +n}, +r}:
      (a, k) = h
      (e, x) = a
      %Equal.sym(Mill.Work, Mill.after(m, 2n, bring(b), s), n, e) : {ends(m, comes(r), _) == last(r, n) : Mill.Work}
      path_ends(m, r, n, k)

def path_held(+m: Mill.Mill, xs: +List<Leg>, +s: Mill.Work, h: Path(m, xs, s)) -> M.Yes(held(comes(xs), m, s)):
  match xs:
    case Nil{}:
      {==}
    case Con{Leg{+b, g, +n}, +r}:
      (a, k) = h
      (e, x) = a
      (y, z) = x
      %Equal.sym(Mill.Work, Mill.after(m, 2n, bring(b), s), n, e) : M.Yes(on_time(slots(_)) && held(comes(r), m, _))
      both(on_time(slots(n)), held(comes(r), m, n), z, path_held(m, r, n, k))

def path_made(+m: Mill.Mill, xs: +List<Leg>, +s: Mill.Work, h: Path(m, xs, s)) -> {made(comes(xs), m, s) == given(xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{Leg{+b, +g, +n}, +r}:
      (a, k) = h
      (e, x) = a
      (y, z) = x
      %Equal.sym(Mill.Work, Mill.after(m, 2n, bring(b), s), n, e) : {Nat.add(Mill.gives(m, 2n, bring(b), s), made(comes(r), m, _)) == Nat.add(g, given(r)) : Nat}
      %Equal.sym(Nat, Mill.gives(m, 2n, bring(b), s), g, y) : {Nat.add(_, made(comes(r), m, n)) == Nat.add(g, given(r)) : Nat}
      %Equal.sym(Nat, made(comes(r), m, n), given(r), path_made(m, r, n, k)) : {Nat.add(g, _) == Nat.add(g, given(r)) : Nat}
      {==}

# ---- 1. On time in, not on time out ----

# No scrap for 39 ticks is just on time. Then one comes, and the pulverizer owes a
# whole sand, so its output is no pattern that AnySupply allows (39 is the most).
def steady() -> +List<Leg>:
    Leg{0n, 0n, state(10n, 39n, 0n, 1n, 0n, 1n, 1n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 2n, 0n, 2n, 2n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 3n, 0n, 3n, 3n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 4n, 0n, 4n, 4n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 5n, 0n, 0n, 5n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 6n, 0n, 1n, 6n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 7n, 0n, 2n, 7n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 8n, 0n, 3n, 8n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 9n, 0n, 4n, 9n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 10n, 0n, 0n, 10n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 11n, 0n, 1n, 11n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 12n, 0n, 2n, 12n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 13n, 0n, 3n, 13n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 14n, 0n, 4n, 14n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 15n, 0n, 0n, 15n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 16n, 0n, 1n, 16n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 17n, 0n, 2n, 17n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 18n, 0n, 3n, 18n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 19n, 0n, 4n, 19n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 20n, 0n, 0n, 20n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 21n, 0n, 1n, 21n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 22n, 0n, 2n, 22n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 23n, 0n, 3n, 23n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 24n, 0n, 4n, 24n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 25n, 0n, 0n, 25n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 26n, 0n, 1n, 26n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 27n, 0n, 2n, 27n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 28n, 0n, 3n, 28n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 29n, 0n, 4n, 29n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 30n, 0n, 0n, 30n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 31n, 0n, 1n, 31n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 32n, 0n, 2n, 32n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 33n, 0n, 3n, 33n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 34n, 0n, 4n, 34n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 35n, 0n, 0n, 35n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 36n, 0n, 1n, 36n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 37n, 0n, 2n, 37n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 38n, 0n, 3n, 38n)} <>
    Leg{0n, 0n, state(10n, 39n, 0n, 39n, 0n, 4n, 39n)} <>
    Leg{1n, 0n, state(10n, 39n, 1n, 0n, 1n, 0n, 40n)} <>
    Nil{}

def steady_path() -> Path(pulverizer(), steady(), with(10n, 39n, 0n)):
  (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})), Unit{}))))))))))))))))))))))))))))))))))))))))

def not_on_time() -> M.Both(M.Yes(held(comes(steady()), pulverizer(), with(10n, 39n, 0n))), {debt(ends(pulverizer(), comes(steady()), with(10n, 39n, 0n))) == 40n : Nat}):
  (path_held(pulverizer(), steady(), with(10n, 39n, 0n), steady_path()),
    (%Equal.sym(Mill.Work, ends(pulverizer(), comes(steady()), with(10n, 39n, 0n)), last(steady(), with(10n, 39n, 0n)), path_ends(pulverizer(), steady(), with(10n, 39n, 0n), steady_path())) :
      {debt(_) == 40n : Nat}; {==}))

# ---- 2. Too late for the store ----

# 50 ticks: one item fills the store, none for 39 ticks, then three. In 50 ticks
# 5 products are due; the store of 3 lasts for 4. The link is never later than
# 30 / 10 = 3 items, and it catches up in full every time.
def dry() -> +List<Leg>:
    Leg{1n, 0n, state(3n, 30n, 3n, 0n, 1n, 1n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 3n, 0n, 2n, 2n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 3n, 0n, 3n, 3n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 3n, 0n, 4n, 4n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 3n, 0n, 5n, 0n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 3n, 0n, 6n, 1n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 3n, 0n, 7n, 2n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 3n, 0n, 8n, 3n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 3n, 0n, 9n, 4n, 0n)} <>
    Leg{0n, 1n, state(3n, 30n, 2n, 0n, 0n, 0n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 2n, 1n, 1n, 1n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 2n, 2n, 2n, 2n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 2n, 3n, 3n, 3n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 2n, 4n, 4n, 4n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 2n, 5n, 5n, 0n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 2n, 6n, 6n, 1n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 2n, 7n, 7n, 2n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 2n, 8n, 8n, 3n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 2n, 9n, 9n, 4n, 0n)} <>
    Leg{0n, 1n, state(3n, 30n, 1n, 10n, 0n, 0n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 1n, 11n, 1n, 1n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 1n, 12n, 2n, 2n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 1n, 13n, 3n, 3n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 1n, 14n, 4n, 4n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 1n, 15n, 5n, 0n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 1n, 16n, 6n, 1n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 1n, 17n, 7n, 2n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 1n, 18n, 8n, 3n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 1n, 19n, 9n, 4n, 0n)} <>
    Leg{0n, 1n, state(3n, 30n, 0n, 20n, 0n, 0n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 0n, 21n, 0n, 1n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 0n, 22n, 0n, 2n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 0n, 23n, 0n, 3n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 0n, 24n, 0n, 4n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 0n, 25n, 0n, 0n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 0n, 26n, 0n, 1n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 0n, 27n, 0n, 2n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 0n, 28n, 0n, 3n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 0n, 29n, 0n, 4n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 0n, 30n, 0n, 0n, 0n)} <>
    Leg{1n, 0n, state(3n, 30n, 1n, 21n, 1n, 1n, 0n)} <>
    Leg{1n, 0n, state(3n, 30n, 2n, 12n, 2n, 2n, 0n)} <>
    Leg{1n, 0n, state(3n, 30n, 3n, 3n, 3n, 3n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 3n, 0n, 4n, 4n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 3n, 0n, 5n, 0n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 3n, 0n, 6n, 1n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 3n, 0n, 7n, 2n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 3n, 0n, 8n, 3n, 0n)} <>
    Leg{0n, 0n, state(3n, 30n, 3n, 0n, 9n, 4n, 0n)} <>
    Leg{0n, 1n, state(3n, 30n, 2n, 0n, 0n, 0n, 0n)} <>
    Nil{}

# The machine doesn't look at its own debt, so it is run with num = 0 here.
def dry_path() -> Path(crusher(0n), dry(), with(3n, 30n, 2n)):
  (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})),
   (({==}, ({==}, {==})), Unit{}))))))))))))))))))))))))))))))))))))))))))))))))))

def join(a: +List<Nat>, +b: +List<Nat>) -> +List<Nat>:
  match a:
    case Nil{}:
      b
    case Con{x, r}:
      x <> join(r, b)

def again(+a: +List<Nat>, n: Nat) -> +List<Nat>:
  match n:
    case 0n:
      Nil{}
    case 1n+m:
      join(a, again(a, m))

def ends_join(a: +List<Nat>, +b: +List<Nat>, +m: Mill.Mill, +s: Mill.Work) -> {ends(m, join(a, b), s) == ends(m, b, ends(m, a, s)) : Mill.Work}:
  match a:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      ends_join(r, b, m, Mill.after(m, 2n, bring(x), s))

def made_join(a: +List<Nat>, +b: +List<Nat>, +m: Mill.Mill, +s: Mill.Work) -> {made(join(a, b), m, s) == Nat.add(made(a, m, s), made(b, m, ends(m, a, s))) : Nat}:
  match a:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      +g = Mill.gives(m, 2n, bring(x), s)
      +n = Mill.after(m, 2n, bring(x), s)
      %Equal.sym(Nat, made(join(r, b), m, n), Nat.add(made(r, m, n), made(b, m, ends(m, r, n))), made_join(r, b, m, n)) :
        {Nat.add(g, _) == Nat.add(Nat.add(g, made(r, m, n)), made(b, m, ends(m, r, n))) : Nat}
      Equal.sym(Nat, Nat.add(Nat.add(g, made(r, m, n)), made(b, m, ends(m, r, n))), Nat.add(g, Nat.add(made(r, m, n), made(b, m, ends(m, r, n)))),
        A.add_assoc(g, made(r, m, n), made(b, m, ends(m, r, n))))

def held_join(a: +List<Nat>, +b: +List<Nat>, +m: Mill.Mill, +s: Mill.Work, h: M.Yes(held(a, m, s)), k: M.Yes(held(b, m, ends(m, a, s)))) -> M.Yes(held(join(a, b), m, s)):
  match a:
    case Nil{}:
      k
    case Con{+x, +r}:
      +n = Mill.after(m, 2n, bring(x), s)
      +hh = {h : M.Yes(on_time(slots(n)) && held(r, m, n))}
      both(on_time(slots(n)), held(join(r, b), m, n), M.left(on_time(slots(n)), held(r, m, n), hh),
        held_join(r, b, m, n, M.right(on_time(slots(n)), held(r, m, n), hh), k))

def round() -> {ends(crusher(0n), comes(dry()), with(3n, 30n, 2n)) == with(3n, 30n, 2n) : Mill.Work}:
  path_ends(crusher(0n), dry(), with(3n, 30n, 2n), dry_path())

def in_all() -> {given(dry()) == 4n : Nat}:
  {==}

def four() -> {made(comes(dry()), crusher(0n), with(3n, 30n, 2n)) == 4n : Nat}:
  Equal.trans(Nat, made(comes(dry()), crusher(0n), with(3n, 30n, 2n)), given(dry()), 4n, path_made(crusher(0n), dry(), with(3n, 30n, 2n), dry_path()), in_all())

def in_time() -> M.Yes(held(comes(dry()), crusher(0n), with(3n, 30n, 2n))):
  path_held(crusher(0n), dry(), with(3n, 30n, 2n), dry_path())

# A round a that leads back to s and makes j, n times over.
def round_and(+a: +List<Nat>, +b: +List<Nat>, +m: Mill.Mill, +s: Mill.Work, +j: Nat, +t: Nat, +e: {ends(m, a, s) == s : Mill.Work}, h: M.Yes(held(a, m, s)), g: {made(a, m, s) == j : Nat},
  p: M.Both(M.Yes(held(b, m, s)), {made(b, m, s) == t : Nat})) -> M.Both(M.Yes(held(join(a, b), m, s)), {made(join(a, b), m, s) == Nat.add(j, t) : Nat}):
  (k, u) = p
  (held_join(a, b, m, s, h, (%Equal.sym(Mill.Work, ends(m, a, s), s, e) : M.Yes(held(b, m, _)); k)),
    (%Equal.sym(Nat, made(join(a, b), m, s), Nat.add(made(a, m, s), made(b, m, ends(m, a, s))), made_join(a, b, m, s)) : {_ == Nat.add(j, t) : Nat};
      %Equal.sym(Mill.Work, ends(m, a, s), s, e) : {Nat.add(made(a, m, s), made(b, m, _)) == Nat.add(j, t) : Nat};
      %Equal.sym(Nat, made(a, m, s), j, g) : {Nat.add(_, made(b, m, s)) == Nat.add(j, t) : Nat};
      %Equal.sym(Nat, made(b, m, s), t, u) : {Nat.add(j, _) == Nat.add(j, t) : Nat};
      {==}))

def rounds(+a: +List<Nat>, +m: Mill.Mill, +s: Mill.Work, +j: Nat, +e: {ends(m, a, s) == s : Mill.Work}, +h: M.Yes(held(a, m, s)), +g: {made(a, m, s) == j : Nat}, n: Nat) ->
    M.Both(M.Yes(held(again(a, n), m, s)), {made(again(a, n), m, s) == Nat.mul(n, j) : Nat}):
  match n:
    case 0n:
      ({==}, {==})
    case 1n++k:
      round_and(a, again(a, k), m, s, j, Nat.mul(k, j), e, h, g, rounds(a, m, s, j, e, h, g, k))

# n droughts of 50 ticks each: the link is never too late, and 4 n products are
# made where 5 n were due. No constant covers that.
def loses(n: Nat) -> M.Both(M.Yes(held(again(comes(dry()), n), crusher(0n), with(3n, 30n, 2n))), {made(again(comes(dry()), n), crusher(0n), with(3n, 30n, 2n)) == Nat.mul(n, 4n) : Nat}):
  rounds(comes(dry()), crusher(0n), with(3n, 30n, 2n), 4n, round(), in_time(), four(), n)

# What is made doesn't depend on what is asked or owed.
def kept(s: Mill.Work) -> Nat:
  match s:
    case Mill.Work{x, k, done, wait, d}:
      k

def done(s: Mill.Work) -> Nat:
  match s:
    case Mill.Work{x, k, p, wait, d}:
      p

def wait(s: Mill.Work) -> Nat:
  match s:
    case Mill.Work{x, k, p, w, d}:
      w

def made_same(bs: +List<Nat>, +a: Nat, +b: Nat, +x: +List<Stock.Slot>, +k: Nat, +p: Nat, +w: Nat, +d: Nat, +e: Nat) ->
    {made(bs, crusher(a), Mill.Work{x, k, p, w, d}) == made(bs, crusher(b), Mill.Work{x, k, p, w, e}) : Nat}:
  match bs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      +s = {Mill.Work{x, k, p, w, d} : Mill.Work}
      +t = {Mill.Work{x, k, p, w, e} : Mill.Work}
      +n = Mill.after(crusher(a), 2n, bring(c), s)
      +o = Mill.after(crusher(b), 2n, bring(c), t)
      Equal.cong(Nat, Nat, y => Nat.add(Mill.gives(crusher(a), 2n, bring(c), s), y), made(r, crusher(a), n), made(r, crusher(b), o),
        made_same(r, a, b, slots(n), kept(n), done(n), wait(n), debt(n), debt(o)))

# At full load, one product asked every 10 ticks: after n droughts, 50 n ticks, only
# 4 n are made.
def loses_rate(+n: Nat) -> {made(again(comes(dry()), n), crusher(1n), with(3n, 30n, 2n)) == Nat.mul(n, 4n) : Nat}:
  Equal.trans(Nat, made(again(comes(dry()), n), crusher(1n), with(3n, 30n, 2n)), made(again(comes(dry()), n), crusher(0n), with(3n, 30n, 2n)), Nat.mul(n, 4n),
    made_same(again(comes(dry()), n), 1n, 0n, slots(with(3n, 30n, 2n)), 0n, 0n, 0n, 0n, 0n), M.snd(M.Yes(held(again(comes(dry()), n), crusher(0n), with(3n, 30n, 2n))), {made(again(comes(dry()), n), crusher(0n), with(3n, 30n, 2n)) == Nat.mul(n, 4n) : Nat}, loses(n)))
