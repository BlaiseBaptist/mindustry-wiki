import Base
import ../Inventory.bend as I
import ./Machine.bend as M
import ./Repeat.bend as Rep
import ./Arith.bend as A
import ./Calm.bend as C
import ./LinkLaw.bend as K

# ---- Differences and the smaller of two ----

def low(+x: Nat, +y: Nat, +z: Nat, h: I.covers(x, Nat.add(y, z))) -> I.covers(Nat.sub(x, z), y):
  match x z:
    case 0n z:
      Unit{}
    case 1n++a 0n:
      %A.add_zero(y) : I.covers(1n+a, _)
      h
    case 1n++a 1n++c:
      low(a, y, c, (%A.add_succ(y, c) : I.covers(1n+a, _); h))

def back(+x: Nat, +z: Nat) -> I.covers(x, Nat.add(Nat.sub(x, z), z)):
  match x z:
    case 0n z:
      Unit{}
    case 1n++a 0n:
      %Equal.sym(Nat, Nat.add(a, 0n), a, A.add_zero(a)) : I.covers(a, _)
      Rep.le_refl(a)
    case 1n++a 1n++c:
      %Equal.sym(Nat, Nat.add(Nat.sub(a, c), 1n+c), 1n+Nat.add(Nat.sub(a, c), c), A.add_succ(Nat.sub(a, c), c)) : I.covers(1n+a, _)
      back(a, c)

def fit(+x: Nat, +z: Nat, h: I.covers(z, x)) -> {Nat.add(Nat.sub(x, z), z) == x : Nat}:
  match x z:
    case 0n 0n:
      {==}
    case 0n 1n++c:
      match h:
    case 1n++a 0n:
      A.succ_cong(Nat.add(a, 0n), a, A.add_zero(a))
    case 1n++a 1n++c:
      %Equal.sym(Nat, Nat.add(Nat.sub(a, c), 1n+c), 1n+Nat.add(Nat.sub(a, c), c), A.add_succ(Nat.sub(a, c), c)) : {_ == 1n+a : Nat}
      A.succ_cong(Nat.add(Nat.sub(a, c), c), a, fit(a, c, h))

def no_gap(+x: Nat, +z: Nat, e: {0n == Nat.sub(x, z) : Nat}) -> I.covers(x, z):
  match x z:
    case 0n z:
      Unit{}
    case 1n++a 0n:
      Empty.absurd(I.covers(1n+a, 0n), A.zero_succ(a, e))
    case 1n++a 1n++c:
      no_gap(a, c, e)

def Which(+a: Nat, +b: Nat, +c: Nat) -> Type:
  M.Both({c == a : Nat}, I.covers(a, b)) | {c == b : Nat}

def which_up(+a: Nat, +b: Nat, +c: Nat, w: Which(a, b, c)) -> Which(1n+a, 1n+b, 1n+c):
  match w:
    case Inl{(e, h)}:
      Inl{(A.succ_cong(c, a, e), h)}
    case Inr{e}:
      Inr{A.succ_cong(c, b, e)}

def which(+a: Nat, +b: Nat) -> Which(a, b, Nat.min(a, b)):
  match a b:
    case 0n b:
      Inl{({==}, Unit{})}
    case 1n++x 0n:
      Inr{{==}}
    case 1n++x 1n++y:
      which_up(x, y, Nat.min(x, y), which(x, y))

def over_self(+a: Nat, h: I.covers(1n+a, a)) -> Empty:
  match a:
    case 0n:
      h
    case 1n++b:
      over_self(b, h)

def grow_mul(+n: Nat, +y: Nat) -> I.covers(1n+Nat.mul(1n+n, y), Nat.mul(1n+n, 1n+y)):
  %Equal.sym(Nat, Nat.mul(1n+n, 1n+y), Nat.add(1n+n, Nat.mul(1n+n, y)), A.mul_succ(1n+n, y)) : I.covers(1n+Nat.mul(1n+n, y), _)
  I.prepend(Nat.mul(1n+n, y), n, Nat.mul(1n+n, y), Rep.le_refl(Nat.mul(1n+n, y)))

def side(+x: Nat, +y: Nat) -> I.covers(x, y) | I.covers(1n+y, x):
  match x y:
    case 0n y:
      Inl{Unit{}}
    case 1n++a 0n:
      Inr{Unit{}}
    case 1n++a 1n++b:
      side(a, b)

# n * x <= n * y gives x <= y.
def cancel(+n: Nat, +x: Nat, +y: Nat, +h: I.covers(Nat.mul(1n+n, x), Nat.mul(1n+n, y)), w: I.covers(x, y) | I.covers(1n+y, x)) -> I.covers(x, y):
  match w:
    case Inl{o}:
      o
    case Inr{o}:
      Empty.absurd(I.covers(x, y), over_self(Nat.mul(1n+n, y),
        Rep.le_trans(1n+Nat.mul(1n+n, y), Nat.mul(1n+n, 1n+y), Nat.mul(1n+n, y), grow_mul(n, y),
          Rep.le_trans(Nat.mul(1n+n, 1n+y), Nat.mul(1n+n, x), Nat.mul(1n+n, y), C.scale(1n+n, 1n+y, x, o), h))))

# ---- One tick of a crafter, without its inputs ----
#
# A craft takes 10 + over ticks in which all inputs are there. The product is
# offered to the receiver at once; without room it is kept (at most 1 + spare are
# kept, then the crafter stands still). Every fifth tick a kept one is offered.

type Turn is Data:
  Turn{hit: Bool, gave: Nat, kept: Nat, done: Nat, wait: Nat}

def fifth(hit: Bool, +gave: Nat, room: Nat, +kept: Nat, done: Nat) -> Turn:
  match room kept:
    case 0n kept:
      Turn{hit, gave, kept, done, 0n}
    case 1n+l 0n:
      Turn{hit, gave, 0n, done, 0n}
    case 1n+l 1n++k:
      Turn{hit, 1n+gave, k, done, 0n}

def offer(hit: Bool, gave: Nat, room: Nat, kept: Nat, done: Nat, wait: Nat) -> Turn:
  match wait:
    case 0n:
      Turn{hit, gave, kept, done, 1n}
    case 1n:
      Turn{hit, gave, kept, done, 2n}
    case 2n:
      Turn{hit, gave, kept, done, 3n}
    case 3n:
      Turn{hit, gave, kept, done, 4n}
    case 4n+w:
      fifth(hit, gave, room, kept, done)

def finish(room: Nat, kept: Nat, wait: Nat) -> Turn:
  match room:
    case 0n:
      offer(True{}, 0n, 0n, 1n+kept, 0n, wait)
    case 1n+r:
      offer(True{}, 1n, r, kept, 0n, wait)

def turn(ready: Bool, last: Bool, room: Nat, kept: Nat, done: Nat, wait: Nat) -> Turn:
  match ready last:
    case False{} last:
      offer(False{}, 0n, room, kept, done, wait)
    case True{} False{}:
      offer(False{}, 0n, room, kept, 1n+done, wait)
    case True{} True{}:
      finish(room, kept, wait)

def hit_of(t: Turn) -> Bool:
  match t:
    case Turn{hit, gave, kept, done, wait}:
      hit

def gave_of(t: Turn) -> Nat:
  match t:
    case Turn{hit, gave, kept, done, wait}:
      gave

def kept_of(t: Turn) -> Nat:
  match t:
    case Turn{hit, gave, kept, done, wait}:
      kept

def done_of(t: Turn) -> Nat:
  match t:
    case Turn{hit, gave, kept, done, wait}:
      done

def wait_of(t: Turn) -> Nat:
  match t:
    case Turn{hit, gave, kept, done, wait}:
      wait

# What is given and kept is what was there and what was made.
def Even(+all: Nat, t: Turn) -> Data:
  match t:
    case Turn{hit, gave, kept, done, wait}:
      {Nat.add(gave, kept) == all : Nat}

def fifth_even(-hit: Bool, +gave: Nat, room: Nat, +kept: Nat, -done: Nat) -> Even(Nat.add(gave, kept), fifth(hit, gave, room, kept, done)):
  match room kept:
    case 0n kept:
      {==}
    case 1n+l 0n:
      {==}
    case 1n+l 1n++k:
      Equal.sym(Nat, Nat.add(gave, 1n+k), 1n+Nat.add(gave, k), A.add_succ(gave, k))

def offer_even(-hit: Bool, +gave: Nat, room: Nat, +kept: Nat, -done: Nat, wait: Nat) -> Even(Nat.add(gave, kept), offer(hit, gave, room, kept, done, wait)):
  match wait:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n+w:
      fifth_even(hit, gave, room, kept, done)

# How far the debt may be when kept, done and wait are so: the ticks since the
# craft began, and while something is kept those since the last fifth tick, and
# five more if that one was missed because the room was just taken.
def loose(p: Nat, w: Nat) -> Nat:
  match p w:
    case 0n w:
      5n
    case 1n+a 0n:
      0n
    case 1n+a 1n+b:
      loose(a, b)

def slack(kept: Nat, +p: Nat, +w: Nat) -> Nat:
  match kept:
    case 0n:
      p
    case 1n+k:
      Nat.add(p, Nat.add(w, loose(p, w)))

def loose_up(p: Nat, w: Nat) -> I.covers(loose(p, w), loose(p, 1n+w)):
  match p w:
    case 0n w:
      Rep.le_refl(5n)
    case 1n+a 0n:
      Unit{}
    case 1n+a 1n+b:
      loose_up(a, b)

def loose_most(p: Nat, w: Nat) -> I.covers(loose(p, w), 5n):
  match p w:
    case 0n w:
      Rep.le_refl(5n)
    case 1n+a 0n:
      Unit{}
    case 1n+a 1n+b:
      loose_most(a, b)

def slack_least(kept: Nat, +p: Nat, +w: Nat) -> I.covers(p, slack(kept, p, w)):
  match kept:
    case 0n:
      Rep.le_refl(p)
    case 1n+k:
      I.base(p, Nat.add(w, loose(p, w)))

# A tick that raises the debt by one tick is paid for: Pays holds after every tick
# with room, unless the crafter stood still with nothing kept.
def Pays(+old: Nat, +time: Nat, t: Turn) -> Data:
  match t:
    case Turn{hit, gave, kept, done, wait}:
      I.covers(1n+old, Nat.add(slack(kept, done, wait), Nat.mul(gave, time)))

def still(+over: Nat, +k: Nat, +l: Nat, +p: Nat, w: Nat, ok: I.covers(w, 4n)) ->
    Pays(slack(1n+k, p, w), 10n+over, offer(False{}, 0n, 1n+l, 1n+k, p, w)):
  match w:
    case 0n:
      C.lin1([p, loose(p, 0n), loose(p, 1n)], C.V{1n}, C.V{2n}, C.P{C.K{1n}, C.P{C.V{0n}, C.P{C.K{0n}, C.V{1n}}}},
        C.P{C.P{C.V{0n}, C.P{C.K{1n}, C.V{2n}}}, C.K{0n}}, {==}, loose_up(p, 0n))
    case 1n:
      C.lin1([p, loose(p, 1n), loose(p, 2n)], C.V{1n}, C.V{2n}, C.P{C.K{1n}, C.P{C.V{0n}, C.P{C.K{1n}, C.V{1n}}}},
        C.P{C.P{C.V{0n}, C.P{C.K{2n}, C.V{2n}}}, C.K{0n}}, {==}, loose_up(p, 1n))
    case 2n:
      C.lin1([p, loose(p, 2n), loose(p, 3n)], C.V{1n}, C.V{2n}, C.P{C.K{1n}, C.P{C.V{0n}, C.P{C.K{2n}, C.V{1n}}}},
        C.P{C.P{C.V{0n}, C.P{C.K{3n}, C.V{2n}}}, C.K{0n}}, {==}, loose_up(p, 2n))
    case 3n:
      C.lin1([p, loose(p, 3n), loose(p, 4n)], C.V{1n}, C.V{2n}, C.P{C.K{1n}, C.P{C.V{0n}, C.P{C.K{3n}, C.V{1n}}}},
        C.P{C.P{C.V{0n}, C.P{C.K{4n}, C.V{2n}}}, C.K{0n}}, {==}, loose_up(p, 3n))
    case 4n:
      C.lin1([p, loose(p, 4n), slack(k, p, 0n), over], C.P{C.V{1n}, C.V{0n}}, C.P{C.K{5n}, C.V{2n}}, C.P{C.K{1n}, C.P{C.V{0n}, C.P{C.K{4n}, C.V{1n}}}},
        C.P{C.V{2n}, C.P{C.P{C.K{10n}, C.V{3n}}, C.K{0n}}}, {==},
        I.combine(loose(p, 4n), 5n, p, slack(k, p, 0n), loose_most(p, 4n), slack_least(k, p, 0n)))
    case 5n+x:
      match ok:

def works(+over: Nat, +k: Nat, +l: Nat, +p: Nat, w: Nat, ok: I.covers(w, 4n)) ->
    Pays(slack(1n+k, p, w), 10n+over, offer(False{}, 0n, 1n+l, 1n+k, 1n+p, w)):
  match w:
    case 0n:
      C.lin([p, loose(p, 0n)], C.P{C.K{1n}, C.P{C.V{0n}, C.P{C.K{0n}, C.V{1n}}}}, C.P{C.P{C.P{C.K{1n}, C.V{0n}}, C.P{C.K{1n}, C.V{1n}}}, C.K{0n}}, {==})
    case 1n:
      C.lin([p, loose(p, 1n)], C.P{C.K{1n}, C.P{C.V{0n}, C.P{C.K{1n}, C.V{1n}}}}, C.P{C.P{C.P{C.K{1n}, C.V{0n}}, C.P{C.K{2n}, C.V{1n}}}, C.K{0n}}, {==})
    case 2n:
      C.lin([p, loose(p, 2n)], C.P{C.K{1n}, C.P{C.V{0n}, C.P{C.K{2n}, C.V{1n}}}}, C.P{C.P{C.P{C.K{1n}, C.V{0n}}, C.P{C.K{3n}, C.V{1n}}}, C.K{0n}}, {==})
    case 3n:
      C.lin([p, loose(p, 3n)], C.P{C.K{1n}, C.P{C.V{0n}, C.P{C.K{3n}, C.V{1n}}}}, C.P{C.P{C.P{C.K{1n}, C.V{0n}}, C.P{C.K{4n}, C.V{1n}}}, C.K{0n}}, {==})
    case 4n:
      C.lin1([p, loose(p, 4n), slack(k, 1n+p, 0n), over], C.P{C.V{1n}, C.P{C.K{1n}, C.V{0n}}}, C.P{C.K{5n}, C.V{2n}}, C.P{C.K{1n}, C.P{C.V{0n}, C.P{C.K{4n}, C.V{1n}}}},
        C.P{C.V{2n}, C.P{C.P{C.K{10n}, C.V{3n}}, C.K{0n}}}, {==},
        I.combine(loose(p, 4n), 5n, 1n+p, slack(k, 1n+p, 0n), loose_most(p, 4n), slack_least(k, 1n+p, 0n)))
    case 5n+x:
      match ok:

def ends(+over: Nat, w: Nat, kept: Nat, r: Nat, ok: I.covers(w, 4n)) -> Pays(slack(kept, 9n+over, w), 10n+over, finish(1n+r, kept, w)):
  match w kept r:
    case 0n 0n r:
      C.lin([over], C.P{C.K{10n}, C.V{0n}}, C.P{C.P{C.K{10n}, C.V{0n}}, C.K{0n}}, {==})
    case 0n 1n+k r:
      C.lin([over], C.P{C.K{10n}, C.P{C.V{0n}, C.K{0n}}}, C.P{C.K{6n}, C.P{C.P{C.K{10n}, C.V{0n}}, C.K{0n}}}, {==})
    case 1n 0n r:
      C.lin([over], C.P{C.K{10n}, C.V{0n}}, C.P{C.P{C.K{10n}, C.V{0n}}, C.K{0n}}, {==})
    case 1n 1n+k r:
      C.lin([over], C.P{C.K{10n}, C.P{C.V{0n}, C.K{1n}}}, C.P{C.K{7n}, C.P{C.P{C.K{10n}, C.V{0n}}, C.K{0n}}}, {==})
    case 2n 0n r:
      C.lin([over], C.P{C.K{10n}, C.V{0n}}, C.P{C.P{C.K{10n}, C.V{0n}}, C.K{0n}}, {==})
    case 2n 1n+k r:
      C.lin([over], C.P{C.K{10n}, C.P{C.V{0n}, C.K{2n}}}, C.P{C.K{8n}, C.P{C.P{C.K{10n}, C.V{0n}}, C.K{0n}}}, {==})
    case 3n 0n r:
      C.lin([over], C.P{C.K{10n}, C.V{0n}}, C.P{C.P{C.K{10n}, C.V{0n}}, C.K{0n}}, {==})
    case 3n 1n+k r:
      C.lin([over], C.P{C.K{10n}, C.P{C.V{0n}, C.K{3n}}}, C.P{C.K{9n}, C.P{C.P{C.K{10n}, C.V{0n}}, C.K{0n}}}, {==})
    case 4n 0n 0n:
      C.lin([over], C.P{C.K{10n}, C.V{0n}}, C.P{C.P{C.K{10n}, C.V{0n}}, C.K{0n}}, {==})
    case 4n 0n 1n+r:
      C.lin([over], C.P{C.K{10n}, C.V{0n}}, C.P{C.P{C.K{10n}, C.V{0n}}, C.K{0n}}, {==})
    case 4n 1n+k 0n:
      C.lin([over], C.P{C.K{10n}, C.P{C.V{0n}, C.K{4n}}}, C.P{C.K{5n}, C.P{C.P{C.K{10n}, C.V{0n}}, C.K{0n}}}, {==})
    case 4n 1n++k 1n+r:
      C.lin([over, slack(k, 0n, 0n)], C.P{C.K{10n}, C.P{C.V{0n}, C.K{4n}}}, C.P{C.V{1n}, C.P{C.P{C.K{10n}, C.V{0n}}, C.P{C.P{C.K{10n}, C.V{0n}}, C.K{0n}}}}, {==})
    case 5n+x kept r:
      match ok:

# A turn from kept, p, w: last says that this tick ends the craft.
def idle(ready: Bool, kept: Nat) -> Bool:
  match ready kept:
    case False{} 0n:
      True{}
    case False{} 1n+k:
      False{}
    case True{} kept:
      False{}

def from_none(ready: Bool, last: Bool, +over: Nat, +l: Nat, +p: Nat, w: Nat, +ok: I.covers(w, 4n), +e: {Nat.is_eq(p, 9n+over) == last : Bool}, b: M.No(idle(ready, 0n))) ->
    Pays(p, 10n+over, turn(ready, last, 1n+l, 0n, p, w)):
  match ready last w:
    case False{} last w:
      Empty.absurd(Pays(p, 10n+over, turn(False{}, last, 1n+l, 0n, p, w)), A.true_false(b))
    case True{} True{} w:
      %Equal.sym(Nat, p, 9n+over, A.eq_of_is_eq(p, 9n+over, e)) : Pays(_, 10n+over, finish(1n+l, 0n, w))
      ends(over, w, 0n, l, ok)
    case True{} False{} 0n:
      C.lin([p], C.P{C.K{1n}, C.V{0n}}, C.P{C.P{C.K{1n}, C.V{0n}}, C.K{0n}}, {==})
    case True{} False{} 1n:
      C.lin([p], C.P{C.K{1n}, C.V{0n}}, C.P{C.P{C.K{1n}, C.V{0n}}, C.K{0n}}, {==})
    case True{} False{} 2n:
      C.lin([p], C.P{C.K{1n}, C.V{0n}}, C.P{C.P{C.K{1n}, C.V{0n}}, C.K{0n}}, {==})
    case True{} False{} 3n:
      C.lin([p], C.P{C.K{1n}, C.V{0n}}, C.P{C.P{C.K{1n}, C.V{0n}}, C.K{0n}}, {==})
    case True{} False{} 4n:
      C.lin([p], C.P{C.K{1n}, C.V{0n}}, C.P{C.P{C.K{1n}, C.V{0n}}, C.K{0n}}, {==})
    case True{} False{} 5n+x:
      match ok:

def from_kept(ready: Bool, last: Bool, +over: Nat, +k: Nat, +l: Nat, +p: Nat, +w: Nat, +ok: I.covers(w, 4n), +e: {Nat.is_eq(p, 9n+over) == last : Bool}) ->
    Pays(slack(1n+k, p, w), 10n+over, turn(ready, last, 1n+l, 1n+k, p, w)):
  match ready last:
    case False{} last:
      still(over, k, l, p, w, ok)
    case True{} True{}:
      %Equal.sym(Nat, p, 9n+over, A.eq_of_is_eq(p, 9n+over, e)) : Pays(slack(1n+k, _, w), 10n+over, finish(1n+l, 1n+k, w))
      ends(over, w, 1n+k, l, ok)
    case True{} False{}:
      works(over, k, l, p, w, ok)

def pays(+ready: Bool, +last: Bool, +over: Nat, kept: Nat, +l: Nat, +p: Nat, +w: Nat, +ok: I.covers(w, 4n), +e: {Nat.is_eq(p, 9n+over) == last : Bool},
  b: M.No(idle(ready, kept))) -> Pays(slack(kept, p, w), 10n+over, turn(ready, last, 1n+l, kept, p, w)):
  match kept:
    case 0n:
      from_none(ready, last, over, l, p, w, ok, e, b)
    case 1n++k:
      from_kept(ready, last, over, k, l, p, w, ok, e)

# The craft and the fifth ticks stay in their bounds.
def Bounds(+over: Nat, t: Turn) -> Data:
  match t:
    case Turn{hit, gave, kept, done, wait}:
      M.Both(I.covers(done, 9n+over), I.covers(wait, 4n))

def fifth_bounds(-hit: Bool, -gave: Nat, room: Nat, +kept: Nat, +p: Nat, +over: Nat, h: I.covers(p, 9n+over)) -> Bounds(over, fifth(hit, gave, room, kept, p)):
  match room kept:
    case 0n kept:
      (h, Unit{})
    case 1n+l 0n:
      (h, Unit{})
    case 1n+l 1n++k:
      (h, Unit{})

def offer_bounds(-hit: Bool, -gave: Nat, room: Nat, +kept: Nat, +p: Nat, w: Nat, +over: Nat, h: I.covers(p, 9n+over)) -> Bounds(over, offer(hit, gave, room, kept, p, w)):
  match w:
    case 0n:
      (h, Unit{})
    case 1n:
      (h, Unit{})
    case 2n:
      (h, Unit{})
    case 3n:
      (h, Unit{})
    case 4n+x:
      fifth_bounds(hit, gave, room, kept, p, over, h)

# p <= n, but not p = n
def under(p: Nat, n: Nat, h: I.covers(p, n), e: M.No(Nat.is_eq(p, n))) -> I.covers(1n+p, n):
  match p n:
    case 0n 0n:
      Empty.absurd(I.covers(1n, 0n), A.true_false(e))
    case 0n 1n+m:
      Unit{}
    case 1n+q 0n:
      match h:
    case 1n+q 1n+m:
      under(q, m, h, e)

def turn_bounds(ready: Bool, last: Bool, room: Nat, +kept: Nat, +p: Nat, +w: Nat, +over: Nat, +h: I.covers(p, 9n+over), +e: {Nat.is_eq(p, 9n+over) == last : Bool}) ->
    Bounds(over, turn(ready, last, room, kept, p, w)):
  match ready last room:
    case False{} last room:
      offer_bounds(False{}, 0n, room, kept, p, w, over, h)
    case True{} False{} room:
      offer_bounds(False{}, 0n, room, kept, 1n+p, w, over, under(p, 9n+over, h, e))
    case True{} True{} 0n:
      offer_bounds(True{}, 0n, 0n, 1n+kept, 0n, w, over, Unit{})
    case True{} True{} 1n+r:
      offer_bounds(True{}, 1n, r, kept, 0n, w, over, Unit{})

def all_of(hit: Bool, kept: Nat) -> Nat:
  match hit:
    case True{}:
      1n+kept
    case False{}:
      kept

def turn_even(ready: Bool, last: Bool, room: Nat, +kept: Nat, -p: Nat, w: Nat) -> Even(all_of(ready && last, kept), turn(ready, last, room, kept, p, w)):
  match ready last room:
    case False{} last room:
      offer_even(False{}, 0n, room, kept, p, w)
    case True{} False{} room:
      offer_even(False{}, 0n, room, kept, 1n+p, w)
    case True{} True{} 0n:
      offer_even(True{}, 0n, 0n, 1n+kept, 0n, w)
    case True{} True{} 1n+r:
      offer_even(True{}, 1n, r, kept, 0n, w)
