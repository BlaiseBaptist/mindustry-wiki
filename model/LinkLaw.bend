import Base
import ../Inventory.bend as I
import ./Machine.bend as M

# When one print may feed another.
#
# A link is a place where the upper print hands items to the lower one. In a tick
# the lower one has room for some items and the upper one gives at most that many.
# Late: asked for num items every den ticks, the link never owes more than l / den
# items. The debt grows by num a tick, falls by den for each item, isn't negative,
# and is 0 after a tick that began without room. So in every stretch of t ticks
# in which there is always room, num * t <= den * given + l. Fair of AnySupply is
# the case l = den - 1.
#
# The law: if the upper print is late by at most l however the room comes and
# goes, and the lower print does its work for every link that is late by at most l,
# then the two joined do. The two promises are about each print alone. That the
# lower print blocks the upper one is allowed: there is no circle, because the
# room of a tick is known before the upper print gives.

type Beat is Data:
  Beat{room: Nat, gave: Nat}

# What the link owes after a tick, d before it.
def owes(room: Nat, num: Nat, den: Nat, gave: Nat, d: Nat) -> Nat:
  match room:
    case 0n:
      0n
    case 1n+r:
      Nat.sub(Nat.add(d, num), Nat.mul(den, gave))

def Late(+num: Nat, +den: Nat, +l: Nat, log: +List<Beat>, +d: Nat) -> Data:
  match log:
    case Nil{}:
      I.covers(d, l)
    case Con{Beat{room, gave}, rest}:
      M.Both(I.covers(d, l), Late(num, den, l, rest, owes(room, num, den, gave, d)))

# ---- One print of each kind alone ----

# What the upper print meets in a tick: its own surroundings and the room below.
type Down<E: Data> is Data:
  Down{e: E, room: Nat}

# What the lower print meets: what the link gives, and its own surroundings.
type Up<F: Data> is Data:
  Up{gave: Nat, f: F}

def upper(~Q: Data, ~E: Data, ~S: Data, ~give: Q -> E -> Nat -> S -> Nat, ~next: Q -> E -> Nat -> S -> S,
  +q: Q, w: +List<Down<E>>, +s: S) -> +List<Beat>:
  match w:
    case Nil{}:
      Nil{}
    case Con{Down{+e, +room}, rest}:
      Beat{room, give(q, e, room, s)} <> upper(~Q, ~E, ~S, ~give, ~next, q, rest, next(q, e, room, s))

def upper_end(~Q: Data, ~E: Data, ~S: Data, ~next: Q -> E -> Nat -> S -> S, +q: Q, w: +List<Down<E>>, +s: S) -> S:
  match w:
    case Nil{}:
      s
    case Con{Down{+e, +room}, rest}:
      upper_end(~Q, ~E, ~S, ~next, q, rest, next(q, e, room, s))

def lower(~P: Data, ~F: Data, ~T: Data, ~room: P -> T -> Nat, ~act: P -> F -> Nat -> T -> T,
  +p: P, w: +List<Up<F>>, +t: T) -> +List<Beat>:
  match w:
    case Nil{}:
      Nil{}
    case Con{Up{+gave, +f}, rest}:
      Beat{room(p, t), gave} <> lower(~P, ~F, ~T, ~room, ~act, p, rest, act(p, f, gave, t))

def lower_end(~P: Data, ~F: Data, ~T: Data, ~act: P -> F -> Nat -> T -> T, +p: P, w: +List<Up<F>>, +t: T) -> T:
  match w:
    case Nil{}:
      t
    case Con{Up{+gave, +f}, rest}:
      lower_end(~P, ~F, ~T, ~act, p, rest, act(p, f, gave, t))

# ---- The two joined ----

type Two<A: Data, B: Data> is Data:
  Two{a: A, b: B}

def end(~Q: Data, ~E: Data, ~S: Data, ~P: Data, ~F: Data, ~T: Data, ~give: Q -> E -> Nat -> S -> Nat, ~next: Q -> E -> Nat -> S -> S,
  ~room: P -> T -> Nat, ~act: P -> F -> Nat -> T -> T, +q: Q, +p: P, w: +List<Two<E, F>>, +s: S, +t: T) -> Two<S, T>:
  match w:
    case Nil{}:
      Two{s, t}
    case Con{Two{+e, +f}, rest}:
      +r = room(p, t)
      end(~Q, ~E, ~S, ~P, ~F, ~T, ~give, ~next, ~room, ~act, q, p, rest, next(q, e, r, s), act(p, f, give(q, e, r, s), t))

# What each of them meets in the joined run.
def downs(~Q: Data, ~E: Data, ~S: Data, ~P: Data, ~F: Data, ~T: Data, ~give: Q -> E -> Nat -> S -> Nat, ~next: Q -> E -> Nat -> S -> S,
  ~room: P -> T -> Nat, ~act: P -> F -> Nat -> T -> T, +q: Q, +p: P, w: +List<Two<E, F>>, +s: S, +t: T) -> +List<Down<E>>:
  match w:
    case Nil{}:
      Nil{}
    case Con{Two{+e, +f}, rest}:
      +r = room(p, t)
      Down{e, r} <> downs(~Q, ~E, ~S, ~P, ~F, ~T, ~give, ~next, ~room, ~act, q, p, rest, next(q, e, r, s), act(p, f, give(q, e, r, s), t))

def ups(~Q: Data, ~E: Data, ~S: Data, ~P: Data, ~F: Data, ~T: Data, ~give: Q -> E -> Nat -> S -> Nat, ~next: Q -> E -> Nat -> S -> S,
  ~room: P -> T -> Nat, ~act: P -> F -> Nat -> T -> T, +q: Q, +p: P, w: +List<Two<E, F>>, +s: S, +t: T) -> +List<Up<F>>:
  match w:
    case Nil{}:
      Nil{}
    case Con{Two{+e, +f}, rest}:
      +r = room(p, t)
      Up{give(q, e, r, s), f} <> ups(~Q, ~E, ~S, ~P, ~F, ~T, ~give, ~next, ~room, ~act, q, p, rest, next(q, e, r, s), act(p, f, give(q, e, r, s), t))

def cons_eq(+b: Beat, +x: +List<Beat>, +y: +List<Beat>, e: {x == y : +List<Beat>}) -> {Con{b, x} == Con{b, y} : +List<Beat>}:
  %e : {Con{b, x} == Con{b, _} : +List<Beat>}
  {==}

# Both see the same link.
def one_log(~Q: Data, ~E: Data, ~S: Data, ~P: Data, ~F: Data, ~T: Data, ~give: Q -> E -> Nat -> S -> Nat, ~next: Q -> E -> Nat -> S -> S,
  ~room: P -> T -> Nat, ~act: P -> F -> Nat -> T -> T, +q: Q, +p: P, w: +List<Two<E, F>>, +s: S, +t: T) ->
    {upper(~Q, ~E, ~S, ~give, ~next, q, downs(~Q, ~E, ~S, ~P, ~F, ~T, ~give, ~next, ~room, ~act, q, p, w, s, t), s)
      == lower(~P, ~F, ~T, ~room, ~act, p, ups(~Q, ~E, ~S, ~P, ~F, ~T, ~give, ~next, ~room, ~act, q, p, w, s, t), t) : +List<Beat>}:
  match w:
    case Nil{}:
      {==}
    case Con{Two{+e, +f}, +rest}:
      +r = room(p, t)
      +s2 = next(q, e, r, s)
      +t2 = act(p, f, give(q, e, r, s), t)
      cons_eq(Beat{r, give(q, e, r, s)},
        upper(~Q, ~E, ~S, ~give, ~next, q, downs(~Q, ~E, ~S, ~P, ~F, ~T, ~give, ~next, ~room, ~act, q, p, rest, s2, t2), s2),
        lower(~P, ~F, ~T, ~room, ~act, p, ups(~Q, ~E, ~S, ~P, ~F, ~T, ~give, ~next, ~room, ~act, q, p, rest, s2, t2), t2),
        one_log(~Q, ~E, ~S, ~P, ~F, ~T, ~give, ~next, ~room, ~act, q, p, rest, s2, t2))

# Joined, each ends where it ends alone with what it met.
def same_end(~Q: Data, ~E: Data, ~S: Data, ~P: Data, ~F: Data, ~T: Data, ~give: Q -> E -> Nat -> S -> Nat, ~next: Q -> E -> Nat -> S -> S,
  ~room: P -> T -> Nat, ~act: P -> F -> Nat -> T -> T, +q: Q, +p: P, w: +List<Two<E, F>>, +s: S, +t: T) ->
    {end(~Q, ~E, ~S, ~P, ~F, ~T, ~give, ~next, ~room, ~act, q, p, w, s, t)
      == Two{upper_end(~Q, ~E, ~S, ~next, q, downs(~Q, ~E, ~S, ~P, ~F, ~T, ~give, ~next, ~room, ~act, q, p, w, s, t), s),
           lower_end(~P, ~F, ~T, ~act, p, ups(~Q, ~E, ~S, ~P, ~F, ~T, ~give, ~next, ~room, ~act, q, p, w, s, t), t)} : Two<S, T>}:
  match w:
    case Nil{}:
      {==}
    case Con{Two{+e, +f}, +rest}:
      +r = room(p, t)
      same_end(~Q, ~E, ~S, ~P, ~F, ~T, ~give, ~next, ~room, ~act, q, p, rest, next(q, e, r, s), act(p, f, give(q, e, r, s), t))

# ---- The law ----

# The upper print's promise: whatever the room does, if its own surroundings are
# fit (Fed, which may speak of the print, its start and the whole run), the link is late by at most l.
def Gives(~Q: Data, ~E: Data, ~S: Data, ~give: Q -> E -> Nat -> S -> Nat, ~next: Q -> E -> Nat -> S -> S, ~Fed: Q -> S -> +List<Down<E>> -> Data,
  +q: Q, +s: S, +num: Nat, +den: Nat, +l: Nat) -> Type:
  @+w:+List<Down<E>> -> Fed(q, s, w) -> Late(num, den, l, upper(~Q, ~E, ~S, ~give, ~next, q, w, s), 0n)

# The lower print's promise: for every link late by at most l, if its other
# surroundings are fit (Set), its aim holds. The aim speaks of the whole run.
def Takes(~P: Data, ~F: Data, ~T: Data, ~room: P -> T -> Nat, ~act: P -> F -> Nat -> T -> T, ~Set: P -> T -> +List<Up<F>> -> Data, ~Aim: P -> T -> +List<Up<F>> -> Data,
  +p: P, +t: T, +num: Nat, +den: Nat, +l: Nat) -> Type:
  @+w:+List<Up<F>> -> Set(p, t, w) -> Late(num, den, l, lower(~P, ~F, ~T, ~room, ~act, p, w, t), 0n) -> Aim(p, t, w)

def join(~Q: Data, ~E: Data, ~S: Data, ~P: Data, ~F: Data, ~T: Data, ~give: Q -> E -> Nat -> S -> Nat, ~next: Q -> E -> Nat -> S -> S,
  ~room: P -> T -> Nat, ~act: P -> F -> Nat -> T -> T, ~Fed: Q -> S -> +List<Down<E>> -> Data, ~Set: P -> T -> +List<Up<F>> -> Data, ~Aim: P -> T -> +List<Up<F>> -> Data,
  +q: Q, +p: P, +s: S, +t: T, +num: Nat, +den: Nat, +l: Nat, +w: +List<Two<E, F>>,
  gives: Gives(~Q, ~E, ~S, ~give, ~next, ~Fed, q, s, num, den, l), takes: Takes(~P, ~F, ~T, ~room, ~act, ~Set, ~Aim, p, t, num, den, l),
  fed: Fed(q, s, downs(~Q, ~E, ~S, ~P, ~F, ~T, ~give, ~next, ~room, ~act, q, p, w, s, t)),
  set: Set(p, t, ups(~Q, ~E, ~S, ~P, ~F, ~T, ~give, ~next, ~room, ~act, q, p, w, s, t))) ->
    Aim(p, t, ups(~Q, ~E, ~S, ~P, ~F, ~T, ~give, ~next, ~room, ~act, q, p, w, s, t)):
  +ds = downs(~Q, ~E, ~S, ~P, ~F, ~T, ~give, ~next, ~room, ~act, q, p, w, s, t)
  +us = ups(~Q, ~E, ~S, ~P, ~F, ~T, ~give, ~next, ~room, ~act, q, p, w, s, t)
  takes(us, set,
    (%one_log(~Q, ~E, ~S, ~P, ~F, ~T, ~give, ~next, ~room, ~act, q, p, w, s, t) : Late(num, den, l, _, 0n);
     gives(ds, fed)))
