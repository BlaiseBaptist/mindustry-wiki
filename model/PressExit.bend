import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T

# Two presses that share one belt out: neither holds more than two graphite.
# Written by explore/graphite/proof/pre.py from exit.src.
#
# n: graphite on the belt out, mx and my: graphite the presses hold, z: a number of
# ticks after which all of it is out: 15 for each on the belt (eo for the first), 20
# for each held, which gets out at the first fifth tick with the belt free.
# wx, wy: ticks until the press can end its next craft, at least (40 after one ends).
# ux, uy, f: 1 if the press or the belt still has its turn in this tick, else 0.
# gx, gy: the same, for what the press holds. j: ticks until a press hands out again.


# The hand-out of this tick is over for a press that has had its turn.
def Missed(m: Nat, g: Nat) -> Bool:
  match m g:
    case 0n g:
      False{}
    case 1n+a 0n:
      True{}
    case 1n+a 1n+b:
      False{}

def five_if(b: Bool) -> Nat:
  match b:
    case True{}:
      5n
    case False{}:
      0n

def Phase(j: Nat, +mx: Nat, +gx: Nat, +my: Nat, +gy: Nat) -> Nat:
  match j:
    case 0n:
      five_if(Missed(mx, gx) || Missed(my, gy))
    case 1n+i:
      1n+i

# Who made room: the first press (0), the second (1), or both.
def Slack(tag: Nat, +z: Nat, +wx: Nat, +ux: Nat, +wy: Nat, +uy: Nat, +f: Nat) -> Data:
  match tag:
    case 0n:
      T.Le(Nat.add(z, Nat.add(20n, ux)), Nat.add(wx, f))
    case 1n:
      T.Le(Nat.add(z, Nat.add(20n, uy)), Nat.add(wy, f))
    case 2n+x:
      M.Both(T.Le(Nat.add(z, ux), Nat.add(wx, f)), T.Le(Nat.add(z, uy), Nat.add(wy, f)))

def Room(n: Nat, mx: Nat, my: Nat, +j: Nat, +tag: Nat, +z: Nat, +eo: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat) -> Data:
  match n mx my:
    case 0n 0n 0n:
      Unit
    case 0n 0n 1n++b:
      M.Both(T.Le(Nat.add(15n, Nat.add(Nat.mul(20n, b), Nat.add(f, Phase(j, 0n, gx, 1n+b, gy)))), z), Slack(tag, z, wx, ux, wy, uy, f))
    case 0n 1n++a +my:
      M.Both(T.Le(Nat.add(15n, Nat.add(Nat.mul(20n, Nat.add(a, my)), Nat.add(f, Phase(j, 1n+a, gx, my, gy)))), z), Slack(tag, z, wx, ux, wy, uy, f))
    case 1n++c +mx +my:
      M.Both(M.Both(T.Le(1n, eo), T.Le(Nat.add(eo, Nat.add(Nat.mul(15n, c), Nat.mul(20n, Nat.add(mx, my)))), z)), Slack(tag, z, wx, ux, wy, uy, f))

# ---- The two presses change places ----

def swap_tag(tag: Nat) -> Nat:
  match tag:
    case 0n:
      1n
    case 1n:
      0n
    case 2n+x:
      2n

def slack_swap(tag: Nat, +z: Nat, +wx: Nat, +ux: Nat, +wy: Nat, +uy: Nat, +f: Nat, h: Slack(tag, z, wx, ux, wy, uy, f)) -> Slack(swap_tag(tag), z, wy, uy, wx, ux, f):
  match tag:
    case 0n:
      h
    case 1n:
      h
    case 2n+x:
      (a, b) = h
      (b, a)

def or_swap(a: Bool, b: Bool) -> {five_if(a || b) == five_if(b || a) : Nat}:
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def phase_swap(j: Nat, +mx: Nat, +gx: Nat, +my: Nat, +gy: Nat) -> {Phase(j, mx, gx, my, gy) == Phase(j, my, gy, mx, gx) : Nat}:
  match j:
    case 0n:
      or_swap(Missed(mx, gx), Missed(my, gy))
    case 1n+i:
      {==}

def room_swap(n: Nat, mx: Nat, my: Nat, +j: Nat, +tag: Nat, +z: Nat, +eo: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, h: Room(n, mx, my, j, tag, z, eo, wx, ux, gx, wy, uy, gy, f)) ->
    Room(n, my, mx, j, swap_tag(tag), z, eo, wy, uy, gy, wx, ux, gx, f):
  match n mx my:
    case 0n 0n 0n:
      Unit{}
    case 0n 0n 1n++b:
      (x, y) = h
      (T.lin(T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.K{0n}}}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}, [T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.V{1n}, T.V{4n}}}}, T.V{3n}}, T.Claim{T.V{2n}, T.V{4n}}], [b, f, Phase(j, 1n+b, gy, 0n, gx), z, Phase(j, 0n, gx, 1n+b, gy)], (x, (A.le_of_eq(Phase(j, 1n+b, gy, 0n, gx), Phase(j, 0n, gx, 1n+b, gy), phase_swap(j, 1n+b, gy, 0n, gx)), Unit{})), {==}), slack_swap(tag, z, wx, ux, wy, uy, f, y))
    case 0n 1n++a 0n:
      (x, y) = h
      (T.lin(T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}, [T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.K{0n}}}, T.Plus{T.V{1n}, T.V{4n}}}}, T.V{3n}}, T.Claim{T.V{2n}, T.V{4n}}], [a, f, Phase(j, 0n, gy, 1n+a, gx), z, Phase(j, 1n+a, gx, 0n, gy)], (x, (A.le_of_eq(Phase(j, 0n, gy, 1n+a, gx), Phase(j, 1n+a, gx, 0n, gy), phase_swap(j, 0n, gy, 1n+a, gx)), Unit{})), {==}), slack_swap(tag, z, wx, ux, wy, uy, f, y))
    case 0n 1n++a 1n++b:
      (x, y) = h
      (T.lin(T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{0n}}}}, T.Plus{T.V{2n}, T.V{5n}}}}, T.V{4n}}, T.Claim{T.V{3n}, T.V{5n}}], [b, a, f, Phase(j, 1n+b, gy, 1n+a, gx), z, Phase(j, 1n+a, gx, 1n+b, gy)], (x, (A.le_of_eq(Phase(j, 1n+b, gy, 1n+a, gx), Phase(j, 1n+a, gx, 1n+b, gy), phase_swap(j, 1n+b, gy, 1n+a, gx)), Unit{})), {==}), slack_swap(tag, z, wx, ux, wy, uy, f, y))
    case 1n++c +mx +my:
      ((s, x), y) = h
      ((s, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{15n, T.V{1n}}, T.Times{20n, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{15n, T.V{1n}}, T.Times{20n, T.Plus{T.V{3n}, T.V{2n}}}}}, T.V{4n}}], [eo, c, my, mx, z], (x, Unit{}), {==})), slack_swap(tag, z, wx, ux, wy, uy, f, y))

# ---- The belt's turn ----

def five_most(b: Bool) -> T.Le(five_if(b), 5n):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def phase_most(j: Nat, +mx: Nat, +gx: Nat, +my: Nat, +gy: Nat, +h: T.Le(j, 4n)) -> T.Le(Phase(j, mx, gx, my, gy), 5n):
  match j:
    case 0n:
      five_most(Missed(mx, gx) || Missed(my, gy))
    case 1n++i:
      A.le_trans(1n+i, 4n, 5n, h, {==})

# A tick of z is over.
def slack_on(tag: Nat, +x: Nat, +wx: Nat, +ux: Nat, +wy: Nat, +uy: Nat, h: Slack(tag, 1n+x, wx, ux, wy, uy, 1n)) -> Slack(tag, x, wx, ux, wy, uy, 0n):
  match tag:
    case 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{20n}, T.V{1n}}}, T.Plus{T.V{2n}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{20n}, T.V{1n}}}, T.Plus{T.V{2n}, T.K{1n}}}], [x, ux, wx], (h, Unit{}), {==})
    case 1n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{20n}, T.V{1n}}}, T.Plus{T.V{2n}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{20n}, T.V{1n}}}, T.Plus{T.V{2n}, T.K{1n}}}], [x, uy, wy], (h, Unit{}), {==})
    case 2n+t:
      (a, b) = h
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.V{2n}, T.K{1n}}}], [x, ux, wx], (a, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.V{2n}, T.K{1n}}}], [x, uy, wy], (b, Unit{}), {==}))


# The belt is empty.
def rests(mx: Nat, my: Nat, z: Nat, +j: Nat, +tag: Nat, +eo: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, h: Room(0n, mx, my, j, tag, z, eo, wx, ux, gx, wy, uy, gy, 1n)) -> Room(0n, mx, my, j, tag, A.pred(z), eo, wx, ux, gx, wy, uy, gy, 0n):
  match mx my z:
    case 0n 0n z:
      Unit{}
    case 0n 1n++b 0n:
      (x, y) = h
      Empty.absurd(Room(0n, 0n, 1n+b, j, tag, 0n, eo, wx, ux, gx, wy, uy, gy, 0n), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.K{1n}, T.V{1n}}}}, T.K{0n}}], [b, Phase(j, 0n, gx, 1n+b, gy)], (x, Unit{}), {==})))
    case 0n 1n++b 1n++x:
      (r, y) = h
      (T.lin(T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}}, T.V{2n}}, [T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.K{1n}, T.V{1n}}}}, T.Plus{T.K{1n}, T.V{2n}}}], [b, Phase(j, 0n, gx, 1n+b, gy), x], (r, Unit{}), {==}), slack_on(tag, x, wx, ux, wy, uy, y))
    case 1n++a +my 0n:
      (x, y) = h
      Empty.absurd(Room(0n, 1n+a, my, j, tag, 0n, eo, wx, ux, gx, wy, uy, gy, 0n), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}}, T.K{0n}}], [a, my, Phase(j, 1n+a, gx, my, gy)], (x, Unit{}), {==})))
    case 1n++a +my 1n++x:
      (r, y) = h
      (T.lin(T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.K{0n}, T.V{2n}}}}, T.V{3n}}, [T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}}, T.Plus{T.K{1n}, T.V{3n}}}], [a, my, Phase(j, 1n+a, gx, my, gy), x], (r, Unit{}), {==}), slack_on(tag, x, wx, ux, wy, uy, y))

# Its first graphite comes a step closer.
def moves(z: Nat, eo: Nat, +c: Nat, +mx: Nat, +my: Nat, +j: Nat, +tag: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +some: T.Le(1n, A.pred(eo)), h: Room(1n+c, mx, my, j, tag, z, eo, wx, ux, gx, wy, uy, gy, 1n)) ->
    Room(1n+c, mx, my, j, tag, A.pred(z), A.pred(eo), wx, ux, gx, wy, uy, gy, 0n):
  match z eo:
    case z 0n:
      Empty.absurd(Room(1n+c, mx, my, j, tag, A.pred(z), A.pred(0n), wx, ux, gx, wy, uy, gy, 0n), M.clash(some))
    case 0n 1n++i:
      ((s, x), y) = h
      Empty.absurd(Room(1n+c, mx, my, j, tag, 0n, i, wx, ux, gx, wy, uy, gy, 0n), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Times{15n, T.V{1n}}, T.Times{20n, T.Plus{T.V{2n}, T.V{3n}}}}}, T.K{0n}}], [i, c, mx, my], (x, Unit{}), {==})))
    case 1n++q 1n++i:
      ((s, x), y) = h
      ((some, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{15n, T.V{1n}}, T.Times{20n, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Times{15n, T.V{1n}}, T.Times{20n, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.K{1n}, T.V{4n}}}], [i, c, mx, my, q], (x, Unit{}), {==})), slack_on(tag, q, wx, ux, wy, uy, y))

# It leaves, and nothing is behind it.
def last_out(z: Nat, mx: Nat, my: Nat, +eo: Nat, +j: Nat, +tag: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +few: T.Le(j, 4n), h: Room(1n, mx, my, j, tag, z, eo, wx, ux, gx, wy, uy, gy, 1n)) -> Room(0n, mx, my, j, tag, A.pred(z), eo, wx, ux, gx, wy, uy, gy, 0n):
  match z mx my:
    case 0n +mx +my:
      ((s, x), y) = h
      Empty.absurd(Room(0n, mx, my, j, tag, 0n, eo, wx, ux, gx, wy, uy, gy, 0n), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.K{1n}, T.V{0n}}, T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{15n, T.K{0n}}, T.Times{20n, T.Plus{T.V{1n}, T.V{2n}}}}}, T.K{0n}}], [eo, mx, my], (s, (x, Unit{})), {==})))
    case 1n++q 0n 0n:
      Unit{}
    case 1n++q 0n 1n++b:
      ((s, x), y) = h
      (T.lin(T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}}, T.V{2n}}, [T.Claim{T.K{1n}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.Plus{T.Times{15n, T.K{0n}}, T.Times{20n, T.Plus{T.K{0n}, T.Plus{T.K{1n}, T.V{0n}}}}}}, T.Plus{T.K{1n}, T.V{2n}}}, T.Claim{T.V{1n}, T.K{5n}}], [b, Phase(j, 0n, gx, 1n+b, gy), q, eo], (s, (x, (phase_most(j, 0n, gx, 1n+b, gy, few), Unit{}))), {==}), slack_on(tag, q, wx, ux, wy, uy, y))
    case 1n++q 1n++a +my:
      ((s, x), y) = h
      (T.lin(T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.K{0n}, T.V{2n}}}}, T.V{3n}}, [T.Claim{T.K{1n}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.Plus{T.Times{15n, T.K{0n}}, T.Times{20n, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}}}}, T.Plus{T.K{1n}, T.V{3n}}}, T.Claim{T.V{2n}, T.K{5n}}], [a, my, Phase(j, 1n+a, gx, my, gy), q, eo], (s, (x, (phase_most(j, 1n+a, gx, my, gy, few), Unit{}))), {==}), slack_on(tag, q, wx, ux, wy, uy, y))

# It leaves, and the next has the whole way before it.
def first_out(z: Nat, +c: Nat, +mx: Nat, +my: Nat, +eo: Nat, +j: Nat, +tag: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, h: Room(2n+c, mx, my, j, tag, z, eo, wx, ux, gx, wy, uy, gy, 1n)) -> Room(1n+c, mx, my, j, tag, A.pred(z), 15n, wx, ux, gx, wy, uy, gy, 0n):
  match z:
    case 0n:
      ((s, x), y) = h
      Empty.absurd(Room(1n+c, mx, my, j, tag, 0n, 15n, wx, ux, gx, wy, uy, gy, 0n), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.K{1n}, T.V{0n}}, T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{15n, T.Plus{T.K{1n}, T.V{1n}}}, T.Times{20n, T.Plus{T.V{2n}, T.V{3n}}}}}, T.K{0n}}], [eo, c, mx, my], (s, (x, Unit{})), {==})))
    case 1n++q:
      ((s, x), y) = h
      (({==}, T.lin(T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{15n, T.V{0n}}, T.Times{20n, T.Plus{T.V{1n}, T.V{2n}}}}}, T.V{3n}}, [T.Claim{T.K{1n}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.Plus{T.Times{15n, T.Plus{T.K{1n}, T.V{0n}}}, T.Times{20n, T.Plus{T.V{1n}, T.V{2n}}}}}, T.Plus{T.K{1n}, T.V{3n}}}], [c, mx, my, q, eo], (s, (x, Unit{})), {==})), slack_on(tag, q, wx, ux, wy, uy, y))

# Two in one turn.
def next_out(+c: Nat, +mx: Nat, +my: Nat, +j: Nat, +tag: Nat, +z: Nat, +eo: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, h: Room(2n+c, mx, my, j, tag, z, eo, wx, ux, gx, wy, uy, gy, 0n)) -> Room(1n+c, mx, my, j, tag, z, 15n, wx, ux, gx, wy, uy, gy, 0n):
  ((s, x), y) = h
  (({==}, T.lin(T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{15n, T.V{0n}}, T.Times{20n, T.Plus{T.V{1n}, T.V{2n}}}}}, T.V{3n}}, [T.Claim{T.K{1n}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.Plus{T.Times{15n, T.Plus{T.K{1n}, T.V{0n}}}, T.Times{20n, T.Plus{T.V{1n}, T.V{2n}}}}}, T.V{3n}}], [c, mx, my, z, eo], (s, (x, Unit{})), {==})), y)

def then_last(mx: Nat, my: Nat, +j: Nat, +tag: Nat, +z: Nat, +eo: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +few: T.Le(j, 4n), +long: T.Le(6n, eo), h: Room(1n, mx, my, j, tag, z, eo, wx, ux, gx, wy, uy, gy, 0n)) -> Room(0n, mx, my, j, tag, z, eo, wx, ux, gx, wy, uy, gy, 0n):
  match mx my:
    case 0n 0n:
      Unit{}
    case 0n 1n++b:
      ((s, x), y) = h
      (T.lin(T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}}, T.V{2n}}, [T.Claim{T.K{6n}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.Plus{T.Times{15n, T.K{0n}}, T.Times{20n, T.Plus{T.K{0n}, T.Plus{T.K{1n}, T.V{0n}}}}}}, T.V{2n}}, T.Claim{T.V{1n}, T.K{5n}}], [b, Phase(j, 0n, gx, 1n+b, gy), z, eo], (long, (x, (phase_most(j, 0n, gx, 1n+b, gy, few), Unit{}))), {==}), y)
    case 1n++a +my:
      ((s, x), y) = h
      (T.lin(T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.K{0n}, T.V{2n}}}}, T.V{3n}}, [T.Claim{T.K{6n}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.Plus{T.Times{15n, T.K{0n}}, T.Times{20n, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}}}}, T.V{3n}}, T.Claim{T.V{2n}, T.K{5n}}], [a, my, Phase(j, 1n+a, gx, my, gy), z, eo], (long, (x, (phase_most(j, 1n+a, gx, my, gy, few), Unit{}))), {==}), y)

# ---- The first press's turn. The second's is the same after room_swap ----

# No craft ends.
def slack_turn(tag: Nat, wx: Nat, +z: Nat, +wy: Nat, +uy: Nat, +f: Nat, +few: T.Le(f, 1n), +some: T.Le(1n, Nat.add(z, 0n)), h: Slack(tag, z, wx, 1n, wy, uy, f)) -> Slack(tag, z, A.pred(wx), 0n, wy, uy, f):
  match tag wx:
    case 0n 0n:
      Empty.absurd(Slack(0n, z, 0n, 0n, wy, uy, f), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{20n}, T.K{1n}}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Claim{T.V{1n}, T.K{1n}}], [z, f], (h, (few, Unit{})), {==})))
    case 0n 1n++w:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{20n}, T.K{0n}}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{20n}, T.K{1n}}}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}], [z, w, f], (h, Unit{}), {==})
    case 1n +wx:
      h
    case 2n+t 0n:
      (a, b) = h
      Empty.absurd(Slack(2n+t, z, 0n, 0n, wy, uy, f), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.K{0n}}}], [z, f], (a, (few, (some, Unit{}))), {==})))
    case 2n+t 1n++w:
      (a, b) = h
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}], [z, w, f], (a, Unit{}), {==}), b)

def turns(n: Nat, mx: Nat, my: Nat, +j: Nat, +tag: Nat, +z: Nat, +eo: Nat, +wx: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, +few: T.Le(f, 1n), h: Room(n, mx, my, j, tag, z, eo, wx, 1n, gx, wy, uy, gy, f)) -> Room(n, mx, my, j, tag, z, eo, A.pred(wx), 0n, gx, wy, uy, gy, f):
  match n mx my:
    case 0n 0n 0n:
      Unit{}
    case 0n 0n 1n++b:
      (x_, y) = h
      +x = {x_ : T.Le(Nat.add(15n, Nat.add(Nat.mul(20n, b), Nat.add(f, Phase(j, 0n, gx, 1n+b, gy)))), z)}
      (x, slack_turn(tag, wx, z, wy, uy, f, few, T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.K{0n}}}, [T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{0n}}], [z, b, f, Phase(j, 0n, gx, 1n+b, gy)], (x, Unit{}), {==}), y))
    case 0n 1n++a +my:
      (x_, y) = h
      +x = {x_ : T.Le(Nat.add(15n, Nat.add(Nat.mul(20n, Nat.add(a, my)), Nat.add(f, Phase(j, 1n+a, gx, my, gy)))), z)}
      (x, slack_turn(tag, wx, z, wy, uy, f, few, T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.K{0n}}}, [T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.V{0n}}], [z, a, my, f, Phase(j, 1n+a, gx, my, gy)], (x, Unit{}), {==}), y))
    case 1n++c +mx +my:
      ((s_, x_), y) = h
      +s = {s_ : T.Le(1n, eo)}
      +x = {x_ : T.Le(Nat.add(eo, Nat.add(Nat.mul(15n, c), Nat.mul(20n, Nat.add(mx, my)))), z)}
      ((s, x), slack_turn(tag, wx, z, wy, uy, f, few, T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.K{0n}}}, [T.Claim{T.K{1n}, T.V{1n}}, T.Claim{T.Plus{T.V{1n}, T.Plus{T.Times{15n, T.V{2n}}, T.Times{20n, T.Plus{T.V{3n}, T.V{4n}}}}}, T.V{0n}}], [z, eo, c, mx, my], (s, (x, Unit{})), {==}), y))

# A craft ends, 40 ticks or more after the last: z grows by 20, and there is room for it.
def slack_made(tag: Nat, +z: Nat, +wy: Nat, +uy: Nat, +f: Nat, +few: T.Le(f, 1n), +some: T.Le(1n, z), +top: T.Le(wy, 40n), h: Slack(tag, z, 0n, 1n, wy, uy, f)) -> Slack(2n, Nat.add(20n, z), 40n, 0n, wy, uy, f):
  match tag:
    case 0n:
      Empty.absurd(Slack(2n, Nat.add(20n, z), 40n, 0n, wy, uy, f), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{20n}, T.K{1n}}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Claim{T.V{1n}, T.K{1n}}], [z, f], (h, (few, Unit{})), {==})))
    case 1n:
      +k = h
      (T.lin(T.Claim{T.Plus{T.Plus{T.K{20n}, T.V{0n}}, T.K{0n}}, T.Plus{T.K{40n}, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{20n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{1n}}}, T.Claim{T.V{3n}, T.K{40n}}], [z, f, uy, wy], (k, (top, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.K{20n}, T.V{0n}}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{20n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}], [z, uy, wy, f], (k, Unit{}), {==}))
    case 2n+t:
      (a, b) = h
      Empty.absurd(Slack(2n, Nat.add(20n, z), 40n, 0n, wy, uy, f), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.K{1n}, T.V{0n}}], [z, f], (a, (few, (some, Unit{}))), {==})))

# The steps the first on the belt has to go, once one more lies there.
def start(n: Nat, +eo: Nat) -> Nat:
  match n:
    case 0n:
      15n
    case 1n+c:
      eo

# The new graphite goes on the belt.
def lays(n: Nat, mx: Nat, my: Nat, +j: Nat, +tag: Nat, +z: Nat, +eo: Nat, +wx: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, +few: T.Le(f, 1n), +top: T.Le(wy, 40n), +long: T.Le(eo, 15n), h: Room(n, mx, my, j, tag, z, eo, 0n, 1n, gx, wy, uy, gy, f)) ->
    &tag2:Nat -> &z2:Nat -> M.Both(T.Le(start(n, eo), 15n), Room(1n+n, mx, my, j, tag2, z2, start(n, eo), 40n, 0n, gx, wy, uy, gy, f)):
  match n mx my:
    case 0n 0n 0n:
      (0n, (20n, ({==}, (({==}, {==}), T.lin(T.Claim{T.Plus{T.K{20n}, T.Plus{T.K{20n}, T.K{0n}}}, T.Plus{T.K{40n}, T.V{0n}}}, [], [f], Unit{}, {==})))))
    case 0n 0n 1n++b:
      (x_, y) = h
      +x = {x_ : T.Le(Nat.add(15n, Nat.add(Nat.mul(20n, b), Nat.add(f, Phase(j, 0n, gx, 1n+b, gy)))), z)}
      (2n, (Nat.add(20n, z), ({==}, (({==}, T.lin(T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{15n, T.K{0n}}, T.Times{20n, T.Plus{T.K{0n}, T.Plus{T.K{1n}, T.V{0n}}}}}}, T.Plus{T.K{20n}, T.V{1n}}}, [T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{1n}}], [b, z, f, Phase(j, 0n, gx, 1n+b, gy)], (x, Unit{}), {==})),
        slack_made(tag, z, wy, uy, f, few, T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{0n}}], [z, b, f, Phase(j, 0n, gx, 1n+b, gy)], (x, Unit{}), {==}), top, y)))))
    case 0n 1n++a +my:
      (x_, y) = h
      +x = {x_ : T.Le(Nat.add(15n, Nat.add(Nat.mul(20n, Nat.add(a, my)), Nat.add(f, Phase(j, 1n+a, gx, my, gy)))), z)}
      (2n, (Nat.add(20n, z), ({==}, (({==}, T.lin(T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{15n, T.K{0n}}, T.Times{20n, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}}}}, T.Plus{T.K{20n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.V{2n}}], [a, my, z, f, Phase(j, 1n+a, gx, my, gy)], (x, Unit{}), {==})),
        slack_made(tag, z, wy, uy, f, few, T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.V{0n}}], [z, a, my, f, Phase(j, 1n+a, gx, my, gy)], (x, Unit{}), {==}), top, y)))))
    case 1n++c +mx +my:
      ((s_, x_), y) = h
      +s = {s_ : T.Le(1n, eo)}
      +x = {x_ : T.Le(Nat.add(eo, Nat.add(Nat.mul(15n, c), Nat.mul(20n, Nat.add(mx, my)))), z)}
      (2n, (Nat.add(20n, z), (long, ((s, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{15n, T.Plus{T.K{1n}, T.V{1n}}}, T.Times{20n, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.K{20n}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{15n, T.V{1n}}, T.Times{20n, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}], [eo, c, mx, my, z], (x, Unit{}), {==})),
        slack_made(tag, z, wy, uy, f, few, T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.K{1n}, T.V{1n}}, T.Claim{T.Plus{T.V{1n}, T.Plus{T.Times{15n, T.V{2n}}, T.Times{20n, T.Plus{T.V{3n}, T.V{4n}}}}}, T.V{0n}}], [z, eo, c, mx, my], (s, (x, Unit{})), {==}), top, y)))))

# The belt has no room, so it isn't empty: the press keeps it.
def keeps(+c: Nat, +mx: Nat, +my: Nat, +j: Nat, +tag: Nat, +z: Nat, +eo: Nat, +wx: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, +few: T.Le(f, 1n), +top: T.Le(wy, 40n), h: Room(1n+c, mx, my, j, tag, z, eo, 0n, 1n, gx, wy, uy, gy, f)) ->
    Room(1n+c, 1n+mx, my, j, 2n, Nat.add(20n, z), eo, 40n, 0n, gx, wy, uy, gy, f):
  ((s_, x_), y) = h
  +s = {s_ : T.Le(1n, eo)}
  +x = {x_ : T.Le(Nat.add(eo, Nat.add(Nat.mul(15n, c), Nat.mul(20n, Nat.add(mx, my)))), z)}
  ((s, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{15n, T.V{1n}}, T.Times{20n, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}}}}, T.Plus{T.K{20n}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{15n, T.V{1n}}, T.Times{20n, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}], [eo, c, mx, my, z], (x, Unit{}), {==})), slack_made(tag, z, wy, uy, f, few, T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.K{1n}, T.V{1n}}, T.Claim{T.Plus{T.V{1n}, T.Plus{T.Times{15n, T.V{2n}}, T.Times{20n, T.Plus{T.V{3n}, T.V{4n}}}}}, T.V{0n}}], [z, eo, c, mx, my], (s, (x, Unit{})), {==}), top, y))

# A held one goes on the belt.
def hands(n: Nat, +a: Nat, +my: Nat, +j: Nat, +tag: Nat, +z: Nat, +eo: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, +g2: Nat, +long: T.Le(eo, 15n), h: Room(n, 1n+a, my, j, tag, z, eo, wx, ux, gx, wy, uy, gy, f)) ->
    M.Both(T.Le(start(n, eo), 15n), Room(1n+n, a, my, j, tag, z, start(n, eo), wx, ux, g2, wy, uy, gy, f)):
  match n:
    case 0n:
      (x, y) = h
      ({==}, (({==}, T.lin(T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{15n, T.K{0n}}, T.Times{20n, T.Plus{T.V{0n}, T.V{1n}}}}}, T.V{2n}}, [T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.V{2n}}], [a, my, z, f, Phase(j, 1n+a, gx, my, gy)], (x, Unit{}), {==})), y))
    case 1n++c:
      ((s, x), y) = h
      (long, ((s, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{15n, T.Plus{T.K{1n}, T.V{1n}}}, T.Times{20n, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{15n, T.V{1n}}, T.Times{20n, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}}}}, T.V{4n}}], [eo, c, a, my, z], (x, Unit{}), {==})), y))

# Nothing goes out: it holds nothing, or this is no such tick, or the belt is full.
def Quiet(n: Nat, mx: Nat, j: Nat) -> Data:
  match n mx j:
    case 0n 0n j:
      Unit
    case 0n 1n+a 0n:
      M.Yes(False{})
    case 0n 1n+a 1n+i:
      Unit
    case 1n+c mx j:
      Unit

def quiet_phase(j: Nat, +a: Nat, +gx: Nat, +my: Nat, +gy: Nat, q: Quiet(0n, 1n+a, j)) -> {Phase(j, 1n+a, 0n, my, gy) == Phase(j, 1n+a, gx, my, gy) : Nat}:
  match j:
    case 0n:
      Empty.absurd({Phase(0n, 1n+a, 0n, my, gy) == Phase(0n, 1n+a, gx, my, gy) : Nat}, M.clash(q))
    case 1n+i:
      {==}

def nil_phase(j: Nat, +gx: Nat, +my: Nat, +gy: Nat) -> {Phase(j, 0n, 0n, my, gy) == Phase(j, 0n, gx, my, gy) : Nat}:
  match j:
    case 0n:
      {==}
    case 1n+i:
      {==}

def nothing_out(n: Nat, mx: Nat, my: Nat, +j: Nat, +tag: Nat, +z: Nat, +eo: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, +q: Quiet(n, mx, j), h: Room(n, mx, my, j, tag, z, eo, wx, ux, gx, wy, uy, gy, f)) ->
    Room(n, mx, my, j, tag, z, eo, wx, ux, 0n, wy, uy, gy, f):
  match n mx my:
    case 0n 0n 0n:
      Unit{}
    case 0n 0n 1n++b:
      (x, y) = h
      (T.lin(T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}, [T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.V{1n}, T.V{4n}}}}, T.V{3n}}, T.Claim{T.V{2n}, T.V{4n}}], [b, f, Phase(j, 0n, 0n, 1n+b, gy), z, Phase(j, 0n, gx, 1n+b, gy)], (x, (A.le_of_eq(Phase(j, 0n, 0n, 1n+b, gy), Phase(j, 0n, gx, 1n+b, gy), nil_phase(j, gx, 1n+b, gy)), Unit{})), {==}), y)
    case 0n 1n++a +my:
      (x, y) = h
      (T.lin(T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{5n}}}}, T.V{4n}}, T.Claim{T.V{3n}, T.V{5n}}], [a, my, f, Phase(j, 1n+a, 0n, my, gy), z, Phase(j, 1n+a, gx, my, gy)], (x, (A.le_of_eq(Phase(j, 1n+a, 0n, my, gy), Phase(j, 1n+a, gx, my, gy), quiet_phase(j, a, gx, my, gy, q)), Unit{})), {==}), y)
    case 1n++c +mx +my:
      h

# ---- How much is held ----

def slack_most(tag: Nat, +z: Nat, +wx: Nat, +ux: Nat, +wy: Nat, +uy: Nat, +f: Nat, +few: T.Le(f, 1n), +tx: T.Le(wx, 40n), +ty: T.Le(wy, 40n), h: Slack(tag, z, wx, ux, wy, uy, f)) -> T.Le(z, 41n):
  match tag:
    case 0n:
      T.lin(T.Claim{T.V{0n}, T.K{41n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{20n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{2n}, T.K{40n}}, T.Claim{T.V{3n}, T.K{1n}}], [z, ux, wx, f], (h, (tx, (few, Unit{}))), {==})
    case 1n:
      T.lin(T.Claim{T.V{0n}, T.K{41n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{20n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{2n}, T.K{40n}}, T.Claim{T.V{3n}, T.K{1n}}], [z, uy, wy, f], (h, (ty, (few, Unit{}))), {==})
    case 2n+t:
      (a, b) = h
      T.lin(T.Claim{T.V{0n}, T.K{41n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{2n}, T.K{40n}}, T.Claim{T.V{3n}, T.K{1n}}], [z, ux, wx, f], (a, (tx, (few, Unit{}))), {==})

def third(m: Nat, +h: T.Le(Nat.mul(20n, m), 61n)) -> T.Le(m, 3n):
  match m:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n++x:
      Empty.absurd(T.Le(4n+x, 3n), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Times{20n, T.Plus{T.K{4n}, T.V{0n}}}, T.K{61n}}], [x], (h, Unit{}), {==})))

def holds_few(n: Nat, mx: Nat, my: Nat, +j: Nat, +tag: Nat, +z: Nat, +eo: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, +few: T.Le(f, 1n), +tx: T.Le(wx, 40n), +ty: T.Le(wy, 40n), h: Room(n, mx, my, j, tag, z, eo, wx, ux, gx, wy, uy, gy, f)) ->
    T.Le(Nat.add(mx, my), 3n):
  match n mx my:
    case 0n 0n 0n:
      {==}
    case 0n 0n 1n++b:
      (x, y) = h
      third(1n+b, T.lin(T.Claim{T.Times{20n, T.Plus{T.K{1n}, T.V{0n}}}, T.K{61n}}, [T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}, T.Claim{T.V{3n}, T.K{41n}}], [b, f, Phase(j, 0n, gx, 1n+b, gy), z], (x, (slack_most(tag, z, wx, ux, wy, uy, f, few, tx, ty, y), Unit{})), {==}))
    case 0n 1n++a +my:
      (x, y) = h
      third(Nat.add(1n+a, my), T.lin(T.Claim{T.Times{20n, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}}, T.K{61n}}, [T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}, T.Claim{T.V{4n}, T.K{41n}}], [a, my, f, Phase(j, 1n+a, gx, my, gy), z], (x, (slack_most(tag, z, wx, ux, wy, uy, f, few, tx, ty, y), Unit{})), {==}))
    case 1n++c +mx +my:
      ((s, x), y) = h
      third(Nat.add(mx, my), T.lin(T.Claim{T.Times{20n, T.Plus{T.V{0n}, T.V{1n}}}, T.K{61n}}, [T.Claim{T.Plus{T.V{2n}, T.Plus{T.Times{15n, T.V{3n}}, T.Times{20n, T.Plus{T.V{0n}, T.V{1n}}}}}, T.V{4n}}, T.Claim{T.V{4n}, T.K{41n}}], [mx, my, eo, c, z], (x, (slack_most(tag, z, wx, ux, wy, uy, f, few, tx, ty, y), Unit{})), {==}))

# At most three on the belt.
def lies_few(c: Nat, +h: T.Le(Nat.mul(15n, c), 41n)) -> T.Le(c, 2n):
  match c:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n++x:
      Empty.absurd(T.Le(3n+x, 2n), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Times{15n, T.Plus{T.K{3n}, T.V{0n}}}, T.K{41n}}], [x], (h, Unit{}), {==})))

# ---- The next tick ----

# j counts down to a tick in which the presses hand out, then starts again at 4.
def later(j: Nat) -> Nat:
  match j:
    case 0n:
      4n
    case 1n+i:
      i

def slack_day(tag: Nat, +z: Nat, +wx: Nat, +wy: Nat, h: Slack(tag, z, wx, 0n, wy, 0n, 0n)) -> Slack(tag, z, wx, 1n, wy, 1n, 1n):
  match tag:
    case 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{20n}, T.K{1n}}}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{20n}, T.K{0n}}}, T.Plus{T.V{1n}, T.K{0n}}}], [z, wx], (h, Unit{}), {==})
    case 1n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{20n}, T.K{1n}}}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{20n}, T.K{0n}}}, T.Plus{T.V{1n}, T.K{0n}}}], [z, wy], (h, Unit{}), {==})
    case 2n+t:
      (a, b) = h
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.K{0n}}}], [z, wx], (a, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.K{0n}}}], [z, wy], (b, Unit{}), {==}))

def on_turn(m: Nat) -> {Missed(m, 1n) == False{} : Bool}:
  match m:
    case 0n:
      {==}
    case 1n+a:
      {==}

def none_missed(+mx: Nat, +my: Nat) -> {Phase(0n, mx, 1n, my, 1n) == 0n : Nat}:
  %Equal.sym(Bool, Missed(mx, 1n), False{}, on_turn(mx)) : {five_if(_ || Missed(my, 1n)) == 0n : Nat}
  %Equal.sym(Bool, Missed(my, 1n), False{}, on_turn(my)) : {five_if(False{} || _) == 0n : Nat}
  {==}

def phase_day_x(j: Nat, +a: Nat, +my: Nat) -> T.Le(1n+Phase(later(j), 1n+a, 1n, my, 1n), Phase(j, 1n+a, 0n, my, 0n)):
  match j:
    case 0n:
      {==}
    case 1n:
      %Equal.sym(Nat, Phase(0n, 1n+a, 1n, my, 1n), 0n, none_missed(1n+a, my)) : T.Le(1n+_, 1n)
      {==}
    case 2n++i:
      A.le_refl(1n+i)

def phase_day_y(j: Nat, +b: Nat) -> T.Le(1n+Phase(later(j), 0n, 1n, 1n+b, 1n), Phase(j, 0n, 0n, 1n+b, 0n)):
  match j:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n++i:
      A.le_refl(1n+i)

def dawns(n: Nat, mx: Nat, my: Nat, +j: Nat, +tag: Nat, +z: Nat, +eo: Nat, +wx: Nat, +wy: Nat, h: Room(n, mx, my, j, tag, z, eo, wx, 0n, 0n, wy, 0n, 0n, 0n)) -> Room(n, mx, my, later(j), tag, z, eo, wx, 1n, 1n, wy, 1n, 1n, 1n):
  match n mx my:
    case 0n 0n 0n:
      Unit{}
    case 0n 0n 1n++b:
      (x, y) = h
      (T.lin(T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.K{1n}, T.V{1n}}}}, T.V{2n}}, [T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.K{0n}, T.V{3n}}}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{3n}}], [b, Phase(later(j), 0n, 1n, 1n+b, 1n), z, Phase(j, 0n, 0n, 1n+b, 0n)], (x, (phase_day_y(j, b), Unit{})), {==}), slack_day(tag, z, wx, wy, y))
    case 0n 1n++a +my:
      (x, y) = h
      (T.lin(T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}}, T.V{3n}}, [T.Claim{T.Plus{T.K{15n}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.K{0n}, T.V{4n}}}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{4n}}], [a, my, Phase(later(j), 1n+a, 1n, my, 1n), z, Phase(j, 1n+a, 0n, my, 0n)], (x, (phase_day_x(j, a, my), Unit{})), {==}), slack_day(tag, z, wx, wy, y))
    case 1n++c +mx +my:
      (x, y) = h
      (x, slack_day(tag, z, wx, wy, y))

# ---- The belt is woken, so its turn may still come after all ----

def slack_up(tag: Nat, +z: Nat, +wx: Nat, +ux: Nat, +wy: Nat, +uy: Nat, +f: Nat, +f2: Nat, +le: T.Le(f, f2), h: Slack(tag, z, wx, ux, wy, uy, f)) -> Slack(tag, z, wx, ux, wy, uy, f2):
  match tag:
    case 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{20n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{20n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{3n}}], [z, ux, wx, f2, f], (h, (le, Unit{})), {==})
    case 1n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{20n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{20n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{3n}}], [z, uy, wy, f2, f], (h, (le, Unit{})), {==})
    case 2n+t:
      (a, b) = h
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{3n}}], [z, ux, wx, f2, f], (a, (le, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{3n}}], [z, uy, wy, f2, f], (b, (le, Unit{})), {==}))

def room_up(+c: Nat, +mx: Nat, +my: Nat, +j: Nat, +tag: Nat, +z: Nat, +eo: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, +f2: Nat, +le: T.Le(f, f2), h: Room(1n+c, mx, my, j, tag, z, eo, wx, ux, gx, wy, uy, gy, f)) -> Room(1n+c, mx, my, j, tag, z, eo, wx, ux, gx, wy, uy, gy, f2):
  (x, y) = h
  (x, slack_up(tag, z, wx, ux, wy, uy, f, f2, le, y))

# A turn without work.
def slack_idle(tag: Nat, +z: Nat, +wx: Nat, +wy: Nat, +uy: Nat, +f: Nat, h: Slack(tag, z, wx, 1n, wy, uy, f)) -> Slack(tag, z, wx, 0n, wy, uy, f):
  match tag:
    case 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{20n}, T.K{0n}}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{20n}, T.K{1n}}}, T.Plus{T.V{1n}, T.V{2n}}}], [z, wx, f], (h, Unit{}), {==})
    case 1n:
      h
    case 2n+t:
      (a, b) = h
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.V{2n}}}], [z, wx, f], (a, Unit{}), {==}), b)

def idles(n: Nat, mx: Nat, my: Nat, +j: Nat, +tag: Nat, +z: Nat, +eo: Nat, +wx: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, h: Room(n, mx, my, j, tag, z, eo, wx, 1n, gx, wy, uy, gy, f)) -> Room(n, mx, my, j, tag, z, eo, wx, 0n, gx, wy, uy, gy, f):
  match n mx my:
    case 0n 0n 0n:
      Unit{}
    case 0n 0n 1n+b:
      (x, y) = h
      (x, slack_idle(tag, z, wx, wy, uy, f, y))
    case 0n 1n+a my:
      (x, y) = h
      (x, slack_idle(tag, z, wx, wy, uy, f, y))
    case 1n+c mx my:
      (x, y) = h
      (x, slack_idle(tag, z, wx, wy, uy, f, y))
