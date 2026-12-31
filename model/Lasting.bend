import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T

# Does a plant with generators of its own ever run short of power?
#
# The rules are those of POWER.md: a generator burns one item at a time at full
# speed, whatever is needed; its power counts one tick later; batteries give
# what is missing. Power is counted in any unit small enough for whole numbers.
#
# lasting: with enough in the batteries at the start, never, from the first tick on.
# lasting_dry: without a battery, never from the second tick on, if no supply is late.
# dark_at_most: a generator is dark for no more ticks, ever, than its supply can be late.
# How items get from the inlet to each generator is not in here: `comes` is what
# reaches the generator.

# ---- One generator ----

# make: its power a tick. last: the ticks an item burns, less one. room: how many
# items it holds, less one. wait: items that stand before it. held: items in it.
# left: ticks its fire still burns. comes: the items that arrive before it, tick by tick.
# late: how many more dark ticks its supply can cause. Nothing the generator does reads it.
type Burner is Data:
  Burner{make: Nat, last: Nat, room: Nat, late: Nat, wait: Nat, held: Nat, left: Nat, comes: +List<Nat>}

# glow: the power it made. dim: the power it failed to make.
type After is Data:
  After{next: Burner, glow: Nat, dim: Nat}

type Pile is Data:
  Pile{wait: Nat, held: Nat}

def first(xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, t}:
      x

def rest(xs: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, t}:
      t

# One item a tick goes in, if one waits and there is room.
def take(w: Nat, +h: Nat, room: Nat) -> Pile:
  match w:
    case 0n:
      Pile{0n, h}
    case 1n++v:
      Bool.pick(Pile, Nat.is_le(h, room), Pile{v, 1n+h}, Pile{1n+v, h})

# A fire goes on, or a held item starts one, or it stays dark.
def burn(+make: Nat, +last: Nat, +room: Nat, +late: Nat, +w: Nat, h: Nat, left: Nat, +fs: +List<Nat>) -> After:
  match h left:
    case +h 1n+l:
      After{Burner{make, last, room, late, w, h, l, fs}, make, 0n}
    case 1n+g 0n:
      After{Burner{make, last, room, late, w, g, last, fs}, make, 0n}
    case 0n 0n:
      After{Burner{make, last, room, A.pred(late), w, 0n, 0n, fs}, 0n, make}

def burn_pile(+make: Nat, +last: Nat, +room: Nat, +late: Nat, p: Pile, left: Nat, +fs: +List<Nat>) -> After:
  match p:
    case Pile{w, h}:
      burn(make, last, room, late, w, h, left, fs)

def tick(b: Burner) -> After:
  match b:
    case Burner{make, last, +room, late, w, h, left, +fs}:
      burn_pile(make, last, room, late, take(Nat.add(first(fs), w), h, room), left, rest(fs))

def next_of(a: After) -> Burner:
  match a:
    case After{n, g, d}:
      n

def glow_of(a: After) -> Nat:
  match a:
    case After{n, g, d}:
      g

def dim_of(a: After) -> Nat:
  match a:
    case After{n, g, d}:
      d

# ---- The supply ----

# For n ticks: before tick k + 1 the generator has had fuel for k + 1 ticks, but for `late`.
# ticks, fuel: the ticks so far, and the ticks' worth of fuel so far.
def supplied(n: Nat, +ticks: Nat, +fuel: Nat, +last: Nat, +late: Nat, +fs: +List<Nat>) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n+p:
      Nat.is_le(1n+ticks, Nat.add(Nat.add(Nat.mul(first(fs), 1n+last), fuel), late)) &&
        supplied(p, 1n+ticks, Nat.add(Nat.mul(first(fs), 1n+last), fuel), last, late, rest(fs))

# The same without the past: m is the fuel in hand and the ticks it may still be late.
def fed(n: Nat, +m: Nat, +last: Nat, +fs: +List<Nat>) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n+p:
      Nat.is_le(1n, Nat.add(Nat.mul(first(fs), 1n+last), m)) &&
        fed(p, A.pred(Nat.add(Nat.mul(first(fs), 1n+last), m)), last, rest(fs))

# The ticks the fuel in and before a generator lasts, and those it may be late.
def margin(+last: Nat, +late: Nat, +w: Nat, +h: Nat, +left: Nat) -> Nat:
  Nat.add(Nat.mul(w, 1n+last), Nat.add(Nat.mul(h, 1n+last), Nat.add(left, late)))

def good(+n: Nat, b: Burner) -> Bool:
  match b:
    case Burner{make, +last, room, +late, +w, +h, +left, +fs}:
      fed(n, margin(last, late, w, h, left), last, fs)

# The power it may still fail to make, in all.
def owes(b: Burner) -> Nat:
  match b:
    case Burner{make, last, room, late, w, h, left, fs}:
      Nat.mul(late, make)

def makes(b: Burner) -> Nat:
  match b:
    case Burner{make, last, room, late, w, h, left, fs}:
      make

# ---- Batteries and users ----

# ok: every user had full power. charge, room: what the batteries hold, and what still fits.
type Paid is Data:
  Paid{ok: Bool, charge: Nat, room: Nat}

def drain(n: Nat, charge: Nat, room: Nat) -> Paid:
  match n charge:
    case 0n +c:
      Paid{True{}, c, room}
    case 1n+m 1n+c:
      drain(m, c, 1n+room)
    case 1n+m 0n:
      Paid{False{}, 0n, room}

def fill(n: Nat, charge: Nat, room: Nat) -> Paid:
  match n room:
    case 0n r:
      Paid{True{}, charge, r}
    case 1n+m 0n:
      Paid{True{}, charge, 0n}
    case 1n+m 1n+r:
      fill(m, 1n+charge, r)

def settle(need: Nat, made: Nat, charge: Nat, room: Nat) -> Paid:
  match need made:
    case 0n m:
      fill(m, charge, room)
    case 1n+n 0n:
      drain(1n+n, charge, room)
    case 1n+n 1n+m:
      settle(n, m, charge, room)

def ok_of(p: Paid) -> Bool:
  match p:
    case Paid{o, c, r}:
      o

def charge_of(p: Paid) -> Nat:
  match p:
    case Paid{o, c, r}:
      c

def room_of(p: Paid) -> Nat:
  match p:
    case Paid{o, c, r}:
      r

# ---- The plant ----

def nexts(bs: +List<Burner>) -> +List<Burner>:
  match bs:
    case Nil{}:
      Nil{}
    case Con{b, t}:
      next_of(tick(b)) <> nexts(t)

def glows(bs: +List<Burner>) -> Nat:
  match bs:
    case Nil{}:
      0n
    case Con{b, t}:
      Nat.add(glow_of(tick(b)), glows(t))

def dims(bs: +List<Burner>) -> Nat:
  match bs:
    case Nil{}:
      0n
    case Con{b, t}:
      Nat.add(dim_of(tick(b)), dims(t))

def debt(bs: +List<Burner>) -> Nat:
  match bs:
    case Nil{}:
      0n
    case Con{b, t}:
      Nat.add(owes(b), debt(t))

def full(bs: +List<Burner>) -> Nat:
  match bs:
    case Nil{}:
      0n
    case Con{b, t}:
      Nat.add(makes(b), full(t))

def all_good(+n: Nat, bs: +List<Burner>) -> Bool:
  match bs:
    case Nil{}:
      True{}
    case Con{b, t}:
      good(n, b) && all_good(n, t)

# What the users need, tick by tick, is never more than u.
def modest(+u: Nat, ns: +List<Nat>) -> Bool:
  match ns:
    case Nil{}:
      True{}
    case Con{x, t}:
      Nat.is_le(x, u) && modest(u, t)

# Every user has full power in each of the next n ticks. made: what the
# generators made in the tick before.
def never_short(n: Nat, +bs: +List<Burner>, +made: Nat, +charge: Nat, +room: Nat, +ns: +List<Nat>) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n+p:
      ok_of(settle(first(ns), made, charge, room)) &&
        never_short(p, nexts(bs), glows(bs), charge_of(settle(first(ns), made, charge, room)),
          room_of(settle(first(ns), made, charge, room)), rest(ns))

# ---- One generator, one tick ----

# What has to hold after `take`: if anything waits, something is held.
def Ready(+w: Nat, +h: Nat) -> Data:
  T.Le(w, Nat.mul(h, w))

def fed_as(+n: Nat, +a: Nat, +b: Nat, +last: Nat, +fs: +List<Nat>, e: {a == b : Nat}, g: M.Yes(fed(n, a, last, fs))) ->
    M.Yes(fed(n, b, last, fs)):
  %e : M.Yes(fed(n, _, last, fs))
  g

def less_one(+w: Nat, +h: Nat, +x: Nat) -> {A.pred(Nat.add(w, Nat.add(h, 1n+x))) == Nat.add(w, Nat.add(h, x)) : Nat}:
  %Equal.sym(Nat, Nat.add(h, 1n+x), 1n+Nat.add(h, x), A.add_succ(h, x)) : {A.pred(Nat.add(w, _)) == Nat.add(w, Nat.add(h, x)) : Nat}
  %Equal.sym(Nat, Nat.add(w, 1n+Nat.add(h, x)), 1n+Nat.add(w, Nat.add(h, x)), A.add_succ(w, Nat.add(h, x))) : {A.pred(_) == Nat.add(w, Nat.add(h, x)) : Nat}
  {==}

def lit_one(+w: Nat, +g: Nat, +last: Nat, +late: Nat) ->
    {A.pred(Nat.add(w, Nat.add(Nat.add(1n+last, g), late))) == Nat.add(w, Nat.add(g, Nat.add(last, late))) : Nat}:
  %Equal.sym(Nat, Nat.add(w, 1n+Nat.add(Nat.add(last, g), late)), 1n+Nat.add(w, Nat.add(Nat.add(last, g), late)), A.add_succ(w, Nat.add(Nat.add(last, g), late))) :
    {A.pred(_) == Nat.add(w, Nat.add(g, Nat.add(last, late))) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(last, g), late), Nat.add(last, Nat.add(g, late)), A.add_assoc(last, g, late)) :
    {Nat.add(w, _) == Nat.add(w, Nat.add(g, Nat.add(last, late))) : Nat}
  %A.add_left_comm(g, last, late) : {Nat.add(w, _) == Nat.add(w, Nat.add(g, Nat.add(last, late))) : Nat}
  {==}

# A dark tick: nothing is held, so nothing waits.
def dark_good(+n: Nat, +make: Nat, +last: Nat, +room: Nat, +late: Nat, +w: Nat, +fs: +List<Nat>, r: Ready(w, 0n),
    g: M.Yes(fed(n, A.pred(margin(last, late, w, 0n, 0n)), last, fs))) ->
    M.Yes(good(n, Burner{make, last, room, A.pred(late), w, 0n, 0n, fs})):
  match w:
    case 0n:
      g
    case 1n+v:
      Empty.absurd(M.Yes(good(n, Burner{make, last, room, A.pred(late), 1n+v, 0n, 0n, fs})), A.false_true(r))

def dark_owes(+make: Nat, +last: Nat, +late: Nat, +w: Nat, r: Ready(w, 0n), some: T.Le(1n, margin(last, late, w, 0n, 0n))) ->
    {Nat.mul(late, make) == Nat.add(make, Nat.mul(A.pred(late), make)) : Nat}:
  match late w:
    case 1n+l _:
      {==}
    case 0n 0n:
      Empty.absurd({0n == Nat.add(make, 0n) : Nat}, A.false_true(some))
    case 0n 1n+v:
      Empty.absurd({0n == Nat.add(make, 0n) : Nat}, A.false_true(r))

law burn_good:
  for +n: Nat
  for +make: Nat
  for +last: Nat
  for +room: Nat
  for +late: Nat
  for +w: Nat
  for +h: Nat
  for +left: Nat
  for +fs: +List<Nat>
  for +r: Ready(w, h)
  for g: M.Yes(fed(n, A.pred(margin(last, late, w, h, left)), last, fs))
  M.Yes(good(n, next_of(burn(make, last, room, late, w, h, left, fs))))

def burn_good(n, make, last, room, late, w, h, left, fs, r, g):
  match h left:
    case 0n 1n++l:
      fed_as(n, A.pred(Nat.add(Nat.mul(w, 1n+last), 1n+Nat.add(l, late))), Nat.add(Nat.mul(w, 1n+last), Nat.add(l, late)), last, fs,
        less_one(Nat.mul(w, 1n+last), 0n, Nat.add(l, late)), g)
    case 1n++h2 1n++l:
      fed_as(n, A.pred(margin(last, late, w, 1n+h2, 1n+l)), margin(last, late, w, 1n+h2, l), last, fs,
        less_one(Nat.mul(w, 1n+last), Nat.mul(1n+h2, 1n+last), Nat.add(l, late)), g)
    case 1n++h2 0n:
      fed_as(n, A.pred(margin(last, late, w, 1n+h2, 0n)), margin(last, late, w, h2, last), last, fs,
        lit_one(Nat.mul(w, 1n+last), Nat.mul(h2, 1n+last), last, late), g)
    case 0n 0n:
      dark_good(n, make, last, room, late, w, fs, r, g)

# What it still owes before the tick is what it fails to make now and what it owes after.
law burn_owes:
  for +make: Nat
  for +last: Nat
  for +room: Nat
  for +late: Nat
  for +w: Nat
  for +h: Nat
  for +left: Nat
  for +fs: +List<Nat>
  for +r: Ready(w, h)
  for some: T.Le(1n, margin(last, late, w, h, left))
  {Nat.mul(late, make) == Nat.add(dim_of(burn(make, last, room, late, w, h, left, fs)), owes(next_of(burn(make, last, room, late, w, h, left, fs)))) : Nat}

def burn_owes(make, last, room, late, w, h, left, fs, r, some):
  match h left:
    case 0n 1n++l:
      {==}
    case 1n++h2 1n++l:
      {==}
    case 1n++h2 0n:
      {==}
    case 0n 0n:
      dark_owes(make, last, late, w, r, some)

# ---- Items go in ----

def worth(p: Pile, +last: Nat, +x: Nat) -> Nat:
  match p:
    case Pile{w, h}:
      Nat.add(Nat.mul(w, 1n+last), Nat.add(Nat.mul(h, 1n+last), x))

def ready(p: Pile) -> Data:
  match p:
    case Pile{+w, h}:
      Ready(w, h)

def moved(+u: Nat, +h: Nat, +last: Nat, +x: Nat) ->
    {Nat.add(Nat.mul(1n+u, 1n+last), Nat.add(Nat.mul(h, 1n+last), x)) == Nat.add(Nat.mul(u, 1n+last), Nat.add(Nat.mul(1n+h, 1n+last), x)) : Nat}:
  %Equal.sym(Nat, Nat.add(Nat.add(1n+last, Nat.mul(h, 1n+last)), x), Nat.add(1n+last, Nat.add(Nat.mul(h, 1n+last), x)), A.add_assoc(1n+last, Nat.mul(h, 1n+last), x)) :
    {Nat.add(Nat.mul(1n+u, 1n+last), Nat.add(Nat.mul(h, 1n+last), x)) == Nat.add(Nat.mul(u, 1n+last), _) : Nat}
  %A.add_left_comm(1n+last, Nat.mul(u, 1n+last), Nat.add(Nat.mul(h, 1n+last), x)) :
    {Nat.add(Nat.mul(1n+u, 1n+last), Nat.add(Nat.mul(h, 1n+last), x)) == _ : Nat}
  A.add_assoc(1n+last, Nat.mul(u, 1n+last), Nat.add(Nat.mul(h, 1n+last), x))

def picked(b: Bool, +u: Nat, +h: Nat, +last: Nat, +x: Nat) ->
    {Nat.add(Nat.mul(1n+u, 1n+last), Nat.add(Nat.mul(h, 1n+last), x)) == worth(Bool.pick(Pile, b, Pile{u, 1n+h}, Pile{1n+u, h}), last, x) : Nat}:
  match b:
    case False{}:
      {==}
    case True{}:
      moved(u, h, last, x)

# Taking an item changes nothing about the fuel there is.
def taken(+v: Nat, +h: Nat, +room: Nat, +last: Nat, +x: Nat) ->
    {Nat.add(Nat.mul(v, 1n+last), Nat.add(Nat.mul(h, 1n+last), x)) == worth(take(v, h, room), last, x) : Nat}:
  match v:
    case 0n:
      {==}
    case 1n++u:
      picked(Nat.is_le(h, room), u, h, last, x)

def pick_ready(b: Bool, +u: Nat, +g: Nat) -> ready(Bool.pick(Pile, b, Pile{u, 2n+g}, Pile{1n+u, 1n+g})):
  match b:
    case False{}:
      A.le_add_r(1n+u, Nat.mul(g, 1n+u))
    case True{}:
      A.le_add_r(u, Nat.mul(1n+g, u))

def take_ready(+v: Nat, +h: Nat, +room: Nat) -> ready(take(v, h, room)):
  match v h:
    case 0n +j:
      A.zero_le(Nat.mul(j, 0n))
    case 1n++u 1n++g:
      pick_ready(Nat.is_le(1n+g, room), u, g)
    case 1n++u 0n:
      %Equal.sym(Bool, Nat.is_le(0n, room), True{}, A.zero_le(room)) : ready(Bool.pick(Pile, _, Pile{u, 1n}, Pile{1n+u, 0n}))
      A.le_add_r(u, 0n)

def arrived(+a: Nat, +w: Nat, +last: Nat, +x: Nat) ->
    {Nat.add(Nat.mul(a, 1n+last), Nat.add(Nat.mul(w, 1n+last), x)) == Nat.add(Nat.mul(Nat.add(a, w), 1n+last), x) : Nat}:
  %Equal.sym(Nat, Nat.mul(Nat.add(a, w), 1n+last), Nat.add(Nat.mul(a, 1n+last), Nat.mul(w, 1n+last)), A.add_mul(a, w, 1n+last)) :
    {Nat.add(Nat.mul(a, 1n+last), Nat.add(Nat.mul(w, 1n+last), x)) == Nat.add(_, x) : Nat}
  Equal.sym(Nat, Nat.add(Nat.add(Nat.mul(a, 1n+last), Nat.mul(w, 1n+last)), x), Nat.add(Nat.mul(a, 1n+last), Nat.add(Nat.mul(w, 1n+last), x)),
    A.add_assoc(Nat.mul(a, 1n+last), Nat.mul(w, 1n+last), x))

# The fuel after the items of this tick came and one went in.
def filled(+a: Nat, +w: Nat, +h: Nat, +room: Nat, +last: Nat, +x: Nat) ->
    {Nat.add(Nat.mul(a, 1n+last), Nat.add(Nat.mul(w, 1n+last), Nat.add(Nat.mul(h, 1n+last), x))) == worth(take(Nat.add(a, w), h, room), last, x) : Nat}:
  Equal.trans(Nat, Nat.add(Nat.mul(a, 1n+last), Nat.add(Nat.mul(w, 1n+last), Nat.add(Nat.mul(h, 1n+last), x))),
    Nat.add(Nat.mul(Nat.add(a, w), 1n+last), Nat.add(Nat.mul(h, 1n+last), x)), worth(take(Nat.add(a, w), h, room), last, x),
    arrived(a, w, last, Nat.add(Nat.mul(h, 1n+last), x)), taken(Nat.add(a, w), h, room, last, x))

def pile_good(+n: Nat, +make: Nat, +last: Nat, +room: Nat, +late: Nat, p: Pile, +left: Nat, +fs: +List<Nat>, r: ready(p),
    g: M.Yes(fed(n, A.pred(worth(p, last, Nat.add(left, late))), last, fs))) ->
    M.Yes(good(n, next_of(burn_pile(make, last, room, late, p, left, fs)))):
  match p:
    case Pile{+w, +h}:
      +s = r
      burn_good(n, make, last, room, late, w, h, left, fs, s, g)

def pile_owes(+make: Nat, +last: Nat, +room: Nat, +late: Nat, p: Pile, +left: Nat, +fs: +List<Nat>, r: ready(p),
    some: T.Le(1n, worth(p, last, Nat.add(left, late)))) ->
    {Nat.mul(late, make) == Nat.add(dim_of(burn_pile(make, last, room, late, p, left, fs)), owes(next_of(burn_pile(make, last, room, late, p, left, fs)))) : Nat}:
  match p:
    case Pile{+w, +h}:
      +s = r
      burn_owes(make, last, room, late, w, h, left, fs, s, some)

law tick_good:
  for +n: Nat
  for +b: Burner
  for g: M.Yes(good(1n+n, b))
  M.Yes(good(n, next_of(tick(b))))

def tick_good(n, b, g):
  match b:
    case Burner{+make, +last, +room, +late, +w, +h, +left, +fs}:
      pile_good(n, make, last, room, late, take(Nat.add(first(fs), w), h, room), left, rest(fs), take_ready(Nat.add(first(fs), w), h, room),
        fed_as(n, A.pred(Nat.add(Nat.mul(first(fs), 1n+last), margin(last, late, w, h, left))),
          A.pred(worth(take(Nat.add(first(fs), w), h, room), last, Nat.add(left, late))), last, rest(fs),
          Equal.cong(Nat, Nat, x => A.pred(x), Nat.add(Nat.mul(first(fs), 1n+last), margin(last, late, w, h, left)),
            worth(take(Nat.add(first(fs), w), h, room), last, Nat.add(left, late)), filled(first(fs), w, h, room, last, Nat.add(left, late))),
          M.right(Nat.is_le(1n, Nat.add(Nat.mul(first(fs), 1n+last), margin(last, late, w, h, left))),
            fed(n, A.pred(Nat.add(Nat.mul(first(fs), 1n+last), margin(last, late, w, h, left))), last, rest(fs)), g)))

def still(-a: Nat, -b: Nat, e: {a == b : Nat}, g: T.Le(1n, a)) -> T.Le(1n, b):
  %e : T.Le(1n, _)
  g

law tick_owes:
  for +n: Nat
  for +b: Burner
  for g: M.Yes(good(1n+n, b))
  {owes(b) == Nat.add(dim_of(tick(b)), owes(next_of(tick(b)))) : Nat}

def tick_owes(n, b, g):
  match b:
    case Burner{+make, +last, +room, +late, +w, +h, +left, +fs}:
      +some = {M.left(Nat.is_le(1n, Nat.add(Nat.mul(first(fs), 1n+last), margin(last, late, w, h, left))),
        fed(n, A.pred(Nat.add(Nat.mul(first(fs), 1n+last), margin(last, late, w, h, left))), last, rest(fs)), g) :
          T.Le(1n, Nat.add(Nat.mul(first(fs), 1n+last), margin(last, late, w, h, left)))}
      pile_owes(make, last, room, late, take(Nat.add(first(fs), w), h, room), left, rest(fs), take_ready(Nat.add(first(fs), w), h, room),
        still(Nat.add(Nat.mul(first(fs), 1n+last), margin(last, late, w, h, left)), worth(take(Nat.add(first(fs), w), h, room), last, Nat.add(left, late)),
          filled(first(fs), w, h, room, last, Nat.add(left, late)), some))

# A generator makes its power or fails to make it, and stays the same generator.
def burn_makes(+make: Nat, +last: Nat, +room: Nat, +late: Nat, +w: Nat, h: Nat, left: Nat, +fs: +List<Nat>) ->
    {Nat.add(glow_of(burn(make, last, room, late, w, h, left, fs)), dim_of(burn(make, last, room, late, w, h, left, fs))) == make : Nat} &
      {makes(next_of(burn(make, last, room, late, w, h, left, fs))) == make : Nat}:
  match h left:
    case 0n 1n+l:
      (A.add_zero(make), {==})
    case 1n+g 1n+l:
      (A.add_zero(make), {==})
    case 1n+g 0n:
      (A.add_zero(make), {==})
    case 0n 0n:
      ({==}, {==})

def pile_makes(+make: Nat, +last: Nat, +room: Nat, +late: Nat, p: Pile, +left: Nat, +fs: +List<Nat>) ->
    {Nat.add(glow_of(burn_pile(make, last, room, late, p, left, fs)), dim_of(burn_pile(make, last, room, late, p, left, fs))) == make : Nat} &
      {makes(next_of(burn_pile(make, last, room, late, p, left, fs))) == make : Nat}:
  match p:
    case Pile{+w, +h}:
      burn_makes(make, last, room, late, w, h, left, fs)

def tick_makes(+b: Burner) ->
    {Nat.add(glow_of(tick(b)), dim_of(tick(b))) == makes(b) : Nat} & {makes(next_of(tick(b))) == makes(b) : Nat}:
  match b:
    case Burner{+make, +last, +room, +late, +w, +h, +left, +fs}:
      pile_makes(make, last, room, late, take(Nat.add(first(fs), w), h, room), left, rest(fs))

def left_of(-X: Type, -Y: Type, p: X & Y) -> X:
  (x, y) = p
  x

def right_of(-X: Type, -Y: Type, p: X & Y) -> Y:
  (x, y) = p
  y

# ---- All generators, one tick ----

def nexts_good(+n: Nat, +bs: +List<Burner>, g: M.Yes(all_good(1n+n, bs))) -> M.Yes(all_good(n, nexts(bs))):
  match bs:
    case Nil{}:
      {==}
    case Con{b, t}:
      +h = g
      M.joined(good(n, next_of(tick(b))), all_good(n, nexts(t)),
        tick_good(n, b, M.left(good(1n+n, b), all_good(1n+n, t), h)),
        nexts_good(n, t, M.right(good(1n+n, b), all_good(1n+n, t), h)))

def nexts_owes(+n: Nat, +bs: +List<Burner>, g: M.Yes(all_good(1n+n, bs))) -> T.Le(Nat.add(dims(bs), debt(nexts(bs))), debt(bs)):
  match bs:
    case Nil{}:
      {==}
    case Con{b, t}:
      +h = g
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.V{4n}, T.V{5n}}},
        [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{4n}}, T.Claim{T.Plus{T.V{1n}, T.V{3n}}, T.V{5n}}],
        [dim_of(tick(b)), dims(t), owes(next_of(tick(b))), debt(nexts(t)), owes(b), debt(t)],
        (A.le_of_eq(Nat.add(dim_of(tick(b)), owes(next_of(tick(b)))), owes(b), Equal.sym(Nat, owes(b), Nat.add(dim_of(tick(b)), owes(next_of(tick(b)))),
            tick_owes(n, b, M.left(good(1n+n, b), all_good(1n+n, t), h)))),
          (nexts_owes(n, t, M.right(good(1n+n, b), all_good(1n+n, t), h)), Unit{})), {==})

def nexts_full(+bs: +List<Burner>) -> {full(nexts(bs)) == full(bs) : Nat}:
  match bs:
    case Nil{}:
      {==}
    case Con{b, t}:
      %Equal.sym(Nat, makes(next_of(tick(b))), makes(b), right_of({Nat.add(glow_of(tick(b)), dim_of(tick(b))) == makes(b) : Nat}, {makes(next_of(tick(b))) == makes(b) : Nat}, tick_makes(b))) : {Nat.add(_, full(nexts(t))) == Nat.add(makes(b), full(t)) : Nat}
      %Equal.sym(Nat, full(nexts(t)), full(t), nexts_full(t)) : {Nat.add(makes(b), _) == Nat.add(makes(b), full(t)) : Nat}
      {==}

def nexts_makes(+bs: +List<Burner>) -> T.Le(full(bs), Nat.add(glows(bs), dims(bs))):
  match bs:
    case Nil{}:
      {==}
    case Con{b, t}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}},
        [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{1n}, T.Plus{T.V{3n}, T.V{5n}}}],
        [makes(b), full(t), glow_of(tick(b)), glows(t), dim_of(tick(b)), dims(t)],
        (A.le_of_eq(makes(b), Nat.add(glow_of(tick(b)), dim_of(tick(b))), Equal.sym(Nat, Nat.add(glow_of(tick(b)), dim_of(tick(b))), makes(b), left_of({Nat.add(glow_of(tick(b)), dim_of(tick(b))) == makes(b) : Nat}, {makes(next_of(tick(b))) == makes(b) : Nat}, tick_makes(b)))),
          (nexts_makes(t), Unit{})), {==})

# ---- Batteries, one tick ----

def drained(+n: Nat, +p: Nat, +charge: Nat, +room: Nat, e: T.Le(Nat.add(n, p), charge)) ->
    M.Yes(ok_of(drain(n, charge, room))) & T.Le(p, charge_of(drain(n, charge, room))):
  match n charge:
    case 0n c:
      ({==}, e)
    case 1n+m 1n+c:
      drained(m, p, c, 1n+room, e)
    case 1n+m 0n:
      Empty.absurd(M.Yes(False{}) & T.Le(p, 0n), A.false_true(e))

def filled_up(+n: Nat, +p: Nat, +charge: Nat, +room: Nat, e: T.Le(p, charge)) ->
    M.Yes(ok_of(fill(n, charge, room))) & T.Le(p, charge_of(fill(n, charge, room))):
  match n room:
    case 0n r:
      ({==}, e)
    case 1n+m 0n:
      ({==}, e)
    case 1n+m 1n+r:
      filled_up(m, p, 1n+charge, r, A.le_trans(p, charge, 1n+charge, e, A.le_succ(charge)))

def settled(+need: Nat, +made: Nat, +miss: Nat, +p: Nat, +charge: Nat, +room: Nat, +low: T.Le(need, Nat.add(made, miss)),
    +e: T.Le(Nat.add(miss, p), charge)) ->
    M.Yes(ok_of(settle(need, made, charge, room))) & T.Le(p, charge_of(settle(need, made, charge, room))):
  match need made:
    case 0n m:
      filled_up(m, p, charge, room, A.le_trans(p, Nat.add(miss, p), charge, A.le_add_l(miss, p), e))
    case 1n+n 0n:
      drained(1n+n, p, charge, room, A.le_trans(Nat.add(1n+n, p), Nat.add(miss, p), charge, A.add_le_add_r(1n+n, miss, p, low), e))
    case 1n+n 1n+m:
      settled(n, m, miss, p, charge, room, low, e)

def first_modest(+u: Nat, +ns: +List<Nat>, m: M.Yes(modest(u, ns))) -> T.Le(first(ns), u):
  match ns:
    case Nil{}:
      A.zero_le(u)
    case Con{x, t}:
      M.left(Nat.is_le(x, u), modest(u, t), m)

def rest_modest(+u: Nat, +ns: +List<Nat>, m: M.Yes(modest(u, ns))) -> M.Yes(modest(u, rest(ns))):
  match ns:
    case Nil{}:
      {==}
    case Con{x, t}:
      M.right(Nat.is_le(x, u), modest(u, t), m)

# ---- The claims ----

# From any moment on. miss: the power the generators failed to make in the tick before.
law lasts_on:
  for +n: Nat
  for +bs: +List<Burner>
  for +u: Nat
  for +made: Nat
  for +miss: Nat
  for +charge: Nat
  for +room: Nat
  for +ns: +List<Nat>
  for +g: M.Yes(all_good(n, bs))
  for +enough: T.Le(u, full(bs))
  for +now: T.Le(u, Nat.add(made, miss))
  for +stock: T.Le(Nat.add(miss, debt(bs)), charge)
  for +m: M.Yes(modest(u, ns))
  M.Yes(never_short(n, bs, made, charge, room, ns))

def lasts_on(n, bs, u, made, miss, charge, room, ns, g, enough, now, stock, m):
  match n:
    case 0n:
      {==}
    case 1n++p:
      M.joined(ok_of(settle(first(ns), made, charge, room)),
        never_short(p, nexts(bs), glows(bs), charge_of(settle(first(ns), made, charge, room)), room_of(settle(first(ns), made, charge, room)), rest(ns)),
        left_of(M.Yes(ok_of(settle(first(ns), made, charge, room))), T.Le(debt(bs), charge_of(settle(first(ns), made, charge, room))),
          settled(first(ns), made, miss, debt(bs), charge, room, A.le_trans(first(ns), u, Nat.add(made, miss), first_modest(u, ns, m), now), stock)),
        lasts_on(p, nexts(bs), u, glows(bs), dims(bs), charge_of(settle(first(ns), made, charge, room)), room_of(settle(first(ns), made, charge, room)), rest(ns),
          nexts_good(p, bs, g),
          A.le_trans(u, full(bs), full(nexts(bs)), enough, A.le_of_eq(full(bs), full(nexts(bs)), Equal.sym(Nat, full(nexts(bs)), full(bs), nexts_full(bs)))),
          A.le_trans(u, full(bs), Nat.add(glows(bs), dims(bs)), enough, nexts_makes(bs)),
          A.le_trans(Nat.add(dims(bs), debt(nexts(bs))), debt(bs), charge_of(settle(first(ns), made, charge, room)), nexts_owes(p, bs, g),
            right_of(M.Yes(ok_of(settle(first(ns), made, charge, room))), T.Le(debt(bs), charge_of(settle(first(ns), made, charge, room))),
              settled(first(ns), made, miss, debt(bs), charge, room, A.le_trans(first(ns), u, Nat.add(made, miss), first_modest(u, ns, m), now), stock))),
          rest_modest(u, ns, m)))

# Batteries that hold the generators' power of one tick and of every tick a
# supply can be late: every user has full power from the first tick on, for ever,
# however the items come and whatever the users need up to what all generators make.
law lasting:
  for +bs: +List<Burner>
  for +u: Nat
  for +charge: Nat
  for +room: Nat
  for +enough: T.Le(u, full(bs))
  for +stock: T.Le(Nat.add(full(bs), debt(bs)), charge)
  for +n: Nat
  for +ns: +List<Nat>
  for +g: M.Yes(all_good(n, bs))
  for +m: M.Yes(modest(u, ns))
  M.Yes(never_short(n, bs, 0n, charge, room, ns))

def lasting(bs, u, charge, room, enough, stock, n, ns, g, m):
  lasts_on(n, bs, u, 0n, full(bs), charge, room, ns, g, enough, enough, stock, m)

# No battery is needed if no supply is ever late: full power from the second tick
# on, for ever. (In the first nothing has been made yet.)
law lasting_dry:
  for +bs: +List<Burner>
  for +u: Nat
  for +charge: Nat
  for +room: Nat
  for +enough: T.Le(u, full(bs))
  for +never: {debt(bs) == 0n : Nat}
  for +n: Nat
  for +ns: +List<Nat>
  for +g: M.Yes(all_good(1n+n, bs))
  for +m: M.Yes(modest(u, ns))
  M.Yes(never_short(n, nexts(bs), glows(bs), charge, room, ns))

def lasting_dry(bs, u, charge, room, enough, never, n, ns, g, m):
  +none = {A.le_trans(Nat.add(dims(bs), debt(nexts(bs))), debt(bs), 0n, nexts_owes(n, bs, g), A.le_of_eq(debt(bs), 0n, never)) :
    T.Le(Nat.add(dims(bs), debt(nexts(bs))), 0n)}
  lasts_on(n, nexts(bs), u, glows(bs), dims(bs), charge, room, ns, nexts_good(n, bs, g),
    A.le_trans(u, full(bs), full(nexts(bs)), enough, A.le_of_eq(full(bs), full(nexts(bs)), Equal.sym(Nat, full(nexts(bs)), full(bs), nexts_full(bs)))),
    A.le_trans(u, full(bs), Nat.add(glows(bs), dims(bs)), enough, nexts_makes(bs)),
    A.le_trans(Nat.add(dims(bs), debt(nexts(bs))), 0n, charge, none, A.zero_le(charge)), m)

# All the power the generators fail to make in n ticks.
def lost(n: Nat, +bs: +List<Burner>) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+p:
      Nat.add(dims(bs), lost(p, nexts(bs)))

# However long it runs: no more than each generator's power times the ticks its
# supply can be late. With make = 1 this counts the dark ticks (dark_at_most).
law lost_at_most:
  for +n: Nat
  for +bs: +List<Burner>
  for +g: M.Yes(all_good(n, bs))
  T.Le(lost(n, bs), debt(bs))

def lost_at_most(n, bs, g):
  match n:
    case 0n:
      A.zero_le(debt(bs))
    case 1n++p:
      A.le_trans(Nat.add(dims(bs), lost(p, nexts(bs))), Nat.add(dims(bs), debt(nexts(bs))), debt(bs),
        A.add_le_add_l(dims(bs), lost(p, nexts(bs)), debt(nexts(bs)), lost_at_most(p, nexts(bs), nexts_good(p, bs, g))), nexts_owes(p, bs, g))

# ---- What the supply has to do ----

def pred_back(+x: Nat) -> T.Le(x, 1n+A.pred(x)):
  match x:
    case 0n:
      {==}
    case 1n+y:
      A.le_refl(y)

def onward(+n: Nat, +ticks: Nat, +fuel: Nat, +last: Nat, +late: Nat, +m: Nat, +fs: +List<Nat>,
    +e: T.Le(Nat.add(fuel, late), Nat.add(ticks, m)), +s: M.Yes(supplied(n, ticks, fuel, last, late, fs))) -> M.Yes(fed(n, m, last, fs)):
  match n:
    case 0n:
      {==}
    case 1n++p:
      M.joined(Nat.is_le(1n, Nat.add(Nat.mul(first(fs), 1n+last), m)), fed(p, A.pred(Nat.add(Nat.mul(first(fs), 1n+last), m)), last, rest(fs)),
        T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}},
          [T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.Plus{T.Plus{T.V{0n}, T.V{3n}}, T.V{4n}}}, T.Claim{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{2n}, T.V{1n}}}],
          [Nat.mul(first(fs), 1n+last), m, ticks, fuel, late],
          (M.left(Nat.is_le(1n+ticks, Nat.add(Nat.add(Nat.mul(first(fs), 1n+last), fuel), late)),
              supplied(p, 1n+ticks, Nat.add(Nat.mul(first(fs), 1n+last), fuel), last, late, rest(fs)), s), (e, Unit{})), {==}),
        onward(p, 1n+ticks, Nat.add(Nat.mul(first(fs), 1n+last), fuel), last, late, A.pred(Nat.add(Nat.mul(first(fs), 1n+last), m)), rest(fs),
          T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{5n}}},
            [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{1n}, T.V{5n}}}, T.Claim{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{2n}, T.V{1n}}}],
            [Nat.mul(first(fs), 1n+last), m, ticks, fuel, late, A.pred(Nat.add(Nat.mul(first(fs), 1n+last), m))],
            (pred_back(Nat.add(Nat.mul(first(fs), 1n+last), m)), (e, Unit{})), {==}),
          M.right(Nat.is_le(1n+ticks, Nat.add(Nat.add(Nat.mul(first(fs), 1n+last), fuel), late)),
            supplied(p, 1n+ticks, Nat.add(Nat.mul(first(fs), 1n+last), fuel), last, late, rest(fs)), s)))

# A generator as it is built: `stock` items in it, no fire yet.
def fresh(+make: Nat, +last: Nat, +room: Nat, +late: Nat, +stock: Nat, +fs: +List<Nat>) -> Burner:
  Burner{make, last, room, late, 0n, stock, 0n, fs}

# `good` from the condition one can read: before each tick, enough fuel has come
# for all ticks up to and with it, but for `late` of them.
law supplied_good:
  for +n: Nat
  for +make: Nat
  for +last: Nat
  for +room: Nat
  for +late: Nat
  for +stock: Nat
  for +fs: +List<Nat>
  for +s: M.Yes(supplied(n, 0n, Nat.mul(stock, 1n+last), last, late, fs))
  M.Yes(good(n, fresh(make, last, room, late, stock, fs)))

def supplied_good(n, make, last, room, late, stock, fs, s):
  onward(n, 0n, Nat.mul(stock, 1n+last), last, late, Nat.add(Nat.mul(stock, 1n+last), late), fs, A.le_refl(Nat.add(Nat.mul(stock, 1n+last), late)), s)

def supplied_as(+n: Nat, +ticks: Nat, -a: Nat, -b: Nat, +last: Nat, +fs: +List<Nat>, e: {a == b : Nat}, g: M.Yes(supplied(n, ticks, a, last, 0n, fs))) ->
    M.Yes(supplied(n, ticks, b, last, 0n, fs)):
  %e : M.Yes(supplied(n, ticks, _, last, 0n, fs))
  g

# The guarantee of the official law, "no fewer than n items in the time of n",
# lets a supply be late by an item's ticks less one: late = last. One item more in
# stock when it starts makes up for all of it.
law one_in_stock:
  for +n: Nat
  for +ticks: Nat
  for +fuel: Nat
  for +last: Nat
  for +fs: +List<Nat>
  for +s: M.Yes(supplied(n, ticks, fuel, last, last, fs))
  M.Yes(supplied(n, ticks, Nat.add(1n+last, fuel), last, 0n, fs))

def one_in_stock(n, ticks, fuel, last, fs, s):
  match n:
    case 0n:
      {==}
    case 1n++p:
      M.joined(Nat.is_le(1n+ticks, Nat.add(Nat.add(Nat.mul(first(fs), 1n+last), Nat.add(1n+last, fuel)), 0n)),
        supplied(p, 1n+ticks, Nat.add(Nat.mul(first(fs), 1n+last), Nat.add(1n+last, fuel)), last, 0n, rest(fs)),
        T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}}, T.K{0n}}},
          [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.V{1n}, T.V{3n}}, T.V{2n}}}],
          [ticks, Nat.mul(first(fs), 1n+last), last, fuel],
          (M.left(Nat.is_le(1n+ticks, Nat.add(Nat.add(Nat.mul(first(fs), 1n+last), fuel), last)),
            supplied(p, 1n+ticks, Nat.add(Nat.mul(first(fs), 1n+last), fuel), last, last, rest(fs)), s), Unit{}), {==}),
        supplied_as(p, 1n+ticks, Nat.add(1n+last, Nat.add(Nat.mul(first(fs), 1n+last), fuel)), Nat.add(Nat.mul(first(fs), 1n+last), Nat.add(1n+last, fuel)), last, rest(fs),
          A.add_left_comm(1n+last, Nat.mul(first(fs), 1n+last), fuel),
          one_in_stock(p, 1n+ticks, Nat.add(Nat.mul(first(fs), 1n+last), fuel), last, rest(fs),
            M.right(Nat.is_le(1n+ticks, Nat.add(Nat.add(Nat.mul(first(fs), 1n+last), fuel), last)),
              supplied(p, 1n+ticks, Nat.add(Nat.mul(first(fs), 1n+last), fuel), last, last, rest(fs)), s))))

def crossed(+n: Nat, +d: Nat, +mine: Nat) -> {Nat.mul(d, Nat.mul(n, mine)) == Nat.mul(n, Nat.mul(d, mine)) : Nat}:
  %A.mul_assoc(d, n, mine) : {_ == Nat.mul(n, Nat.mul(d, mine)) : Nat}
  %A.mul_assoc(n, d, mine) : {Nat.mul(Nat.mul(d, n), mine) == _ : Nat}
  %A.mul_comm(d, n) : {Nat.mul(Nat.mul(d, n), mine) == Nat.mul(_, mine) : Nat}
  {==}

def over(+a: Nat, +b: Nat, +t: Nat, big: {Nat.is_lt(Nat.add(a, b), t) == True{} : Bool}) -> T.Le(Nat.add(a, 1n+b), t):
  %Equal.sym(Nat, Nat.add(a, 1n+b), 1n+Nat.add(a, b), A.add_succ(a, b)) : T.Le(_, t)
  A.succ_le_of_lt(Nat.add(a, b), t, big)

def timely(+m: Nat, +last: Nat, +ticks: Nat, +came: Nat, +mine: Nat, +inlet: T.Le(Nat.mul(1n+m, ticks), Nat.add(Nat.mul(1n+last, came), last)),
    +fair: T.Le(came, Nat.add(Nat.mul(1n+m, mine), m)),
    c: T.Le(ticks, Nat.add(Nat.mul(1n+last, mine), last)) | {Nat.is_lt(Nat.add(Nat.mul(1n+last, mine), last), ticks) == True{} : Bool}) ->
    T.Le(ticks, Nat.add(Nat.mul(1n+last, mine), last)):
  match c:
    case Inl{ok}:
      ok
    case Inr{+big}:
      Empty.absurd(T.Le(ticks, Nat.add(Nat.mul(1n+last, mine), last)), A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}},
        [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}},
          T.Claim{T.V{1n}, T.V{3n}},
          T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}},
          T.Claim{T.V{6n}, T.V{0n}},
          T.Claim{T.Plus{T.V{7n}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{8n}}}, T.V{6n}},
          T.Claim{T.V{4n}, T.V{7n}},
          T.Claim{T.V{5n}, T.V{8n}}],
        [Nat.mul(1n+m, ticks), Nat.mul(1n+last, came), last, Nat.mul(1n+last, Nat.add(Nat.mul(1n+m, mine), m)), Nat.mul(1n+last, Nat.mul(1n+m, mine)), Nat.mul(1n+last, m),
          Nat.mul(1n+m, Nat.add(Nat.mul(1n+last, mine), 1n+last)), Nat.mul(1n+m, Nat.mul(1n+last, mine)), Nat.mul(m, 1n+last)],
        (inlet, (A.mul_le_mul_l(1n+last, came, Nat.add(Nat.mul(1n+m, mine), m), fair),
          (A.le_of_eq(Nat.mul(1n+last, Nat.add(Nat.mul(1n+m, mine), m)), Nat.add(Nat.mul(1n+last, Nat.mul(1n+m, mine)), Nat.mul(1n+last, m)), A.mul_add(1n+last, Nat.mul(1n+m, mine), m)),
          (A.mul_le_mul_l(1n+m, Nat.add(Nat.mul(1n+last, mine), 1n+last), ticks, over(Nat.mul(1n+last, mine), last, ticks, big)),
          (A.le_of_eq(Nat.add(Nat.mul(1n+m, Nat.mul(1n+last, mine)), Nat.mul(1n+m, 1n+last)), Nat.mul(1n+m, Nat.add(Nat.mul(1n+last, mine), 1n+last)),
              Equal.sym(Nat, Nat.mul(1n+m, Nat.add(Nat.mul(1n+last, mine), 1n+last)), Nat.add(Nat.mul(1n+m, Nat.mul(1n+last, mine)), Nat.mul(1n+m, 1n+last)), A.mul_add(1n+m, Nat.mul(1n+last, mine), 1n+last))),
          (A.le_of_eq(Nat.mul(1n+last, Nat.mul(1n+m, mine)), Nat.mul(1n+m, Nat.mul(1n+last, mine)), crossed(1n+m, 1n+last, mine)),
          (A.le_of_eq(Nat.mul(1n+last, m), Nat.mul(m, 1n+last), A.mul_comm(1n+last, m)), Unit{}))))))), {==})))

# Generators that share an inlet. The inlet doesn't fall behind what all 1 + m of
# them burn, and this one of them got no less than its fair share, but for the
# items of the others' last turn: then it is no more than last ticks late.
law share_on_time:
  for +m: Nat
  for +last: Nat
  for +ticks: Nat
  for +came: Nat
  for +mine: Nat
  for +inlet: T.Le(Nat.mul(1n+m, ticks), Nat.add(Nat.mul(1n+last, came), last))
  for +fair: T.Le(came, Nat.add(Nat.mul(1n+m, mine), m))
  T.Le(ticks, Nat.add(Nat.mul(1n+last, mine), last))

def share_on_time(m, last, ticks, came, mine, inlet, fair):
  timely(m, last, ticks, came, mine, inlet, fair, A.le_or_gt(ticks, Nat.add(Nat.mul(1n+last, mine), last)))
