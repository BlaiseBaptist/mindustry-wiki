import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T

# Two pulverizers that share one belt out: neither holds more than two sand.
# Written by explore/pulver/proof/pre.py from exit.src, after PressExit of
# claude/bend2-graphite.
#
# c: visits of the belt until it surely takes the next sand; each sand put on it adds 12. mx and my:
# sand the pulverizers hold. z: ticks after which all of it is out and the belt is free
# again: 17 for each held, which gets out at the first fifth tick with the belt free.
# wx, wy: ticks the pulverizer can't end its next craft in (39 after one ends).
# ux, uy, f: 1 if the pulverizer or the belt still has its turn in this tick, else 0.
# gx, gy: the same, for what the pulverizer holds. j: ticks until they hand out again.


# The hand-out of this tick is over for a pulverizer that has had its turn.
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

# Who made room: the first pulverizer (0), the second (1), or both.
def Slack(tag: Nat, +z: Nat, +wx: Nat, +ux: Nat, +wy: Nat, +uy: Nat, +f: Nat) -> Data:
  match tag:
    case 0n:
      T.Le(Nat.add(z, Nat.add(17n, ux)), Nat.add(wx, f))
    case 1n:
      T.Le(Nat.add(z, Nat.add(17n, uy)), Nat.add(wy, f))
    case 2n+x:
      M.Both(T.Le(Nat.add(z, ux), Nat.add(wx, f)), T.Le(Nat.add(z, uy), Nat.add(wy, f)))

def Room(c: Nat, mx: Nat, my: Nat, +j: Nat, +tag: Nat, +z: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat) -> Data:
  match c mx my:
    case 0n 0n 0n:
      Unit
    case 0n 0n 1n++b:
      M.Both(T.Le(Nat.add(12n, Nat.add(Nat.mul(17n, b), Nat.add(f, Phase(j, 0n, gx, 1n+b, gy)))), z), Slack(tag, z, wx, ux, wy, uy, f))
    case 0n 1n++a +my:
      M.Both(T.Le(Nat.add(12n, Nat.add(Nat.mul(17n, Nat.add(a, my)), Nat.add(f, Phase(j, 1n+a, gx, my, gy)))), z), Slack(tag, z, wx, ux, wy, uy, f))
    case 1n++i +mx +my:
      M.Both(T.Le(Nat.add(Nat.add(1n, i), Nat.mul(17n, Nat.add(mx, my))), z), Slack(tag, z, wx, ux, wy, uy, f))

# ---- The two pulverizers change places ----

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

def room_swap(c: Nat, mx: Nat, my: Nat, +j: Nat, +tag: Nat, +z: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, h: Room(c, mx, my, j, tag, z, wx, ux, gx, wy, uy, gy, f)) ->
    Room(c, my, mx, j, swap_tag(tag), z, wy, uy, gy, wx, ux, gx, f):
  match c mx my:
    case 0n 0n 0n:
      Unit{}
    case 0n 0n 1n++b:
      (x, y) = h
      (T.lin(T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.Plus{T.V{0n}, T.K{0n}}}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}, [T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.V{1n}, T.V{4n}}}}, T.V{3n}}, T.Claim{T.V{2n}, T.V{4n}}], [b, f, Phase(j, 1n+b, gy, 0n, gx), z, Phase(j, 0n, gx, 1n+b, gy)], (x, (A.le_of_eq(Phase(j, 1n+b, gy, 0n, gx), Phase(j, 0n, gx, 1n+b, gy), phase_swap(j, 1n+b, gy, 0n, gx)), Unit{})), {==}), slack_swap(tag, z, wx, ux, wy, uy, f, y))
    case 0n 1n++a 0n:
      (x, y) = h
      (T.lin(T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}, [T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.Plus{T.V{0n}, T.K{0n}}}, T.Plus{T.V{1n}, T.V{4n}}}}, T.V{3n}}, T.Claim{T.V{2n}, T.V{4n}}], [a, f, Phase(j, 0n, gy, 1n+a, gx), z, Phase(j, 1n+a, gx, 0n, gy)], (x, (A.le_of_eq(Phase(j, 0n, gy, 1n+a, gx), Phase(j, 1n+a, gx, 0n, gy), phase_swap(j, 0n, gy, 1n+a, gx)), Unit{})), {==}), slack_swap(tag, z, wx, ux, wy, uy, f, y))
    case 0n 1n++a 1n++b:
      (x, y) = h
      (T.lin(T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{0n}}}}, T.Plus{T.V{2n}, T.V{5n}}}}, T.V{4n}}, T.Claim{T.V{3n}, T.V{5n}}], [b, a, f, Phase(j, 1n+b, gy, 1n+a, gx), z, Phase(j, 1n+a, gx, 1n+b, gy)], (x, (A.le_of_eq(Phase(j, 1n+b, gy, 1n+a, gx), Phase(j, 1n+a, gx, 1n+b, gy), phase_swap(j, 1n+b, gy, 1n+a, gx)), Unit{})), {==}), slack_swap(tag, z, wx, ux, wy, uy, f, y))
    case 1n++i +mx +my:
      (x, y) = h
      (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Times{17n, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Times{17n, T.Plus{T.V{2n}, T.V{1n}}}}, T.V{3n}}], [i, my, mx, z], (x, Unit{}), {==}), slack_swap(tag, z, wx, ux, wy, uy, f, y))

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
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{17n}, T.V{1n}}}, T.Plus{T.V{2n}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{17n}, T.V{1n}}}, T.Plus{T.V{2n}, T.K{1n}}}], [x, ux, wx], (h, Unit{}), {==})
    case 1n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{17n}, T.V{1n}}}, T.Plus{T.V{2n}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{17n}, T.V{1n}}}, T.Plus{T.V{2n}, T.K{1n}}}], [x, uy, wy], (h, Unit{}), {==})
    case 2n+t:
      (a, b) = h
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.V{2n}, T.K{1n}}}], [x, ux, wx], (a, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.V{2n}, T.K{1n}}}], [x, uy, wy], (b, Unit{}), {==}))

# The belt's turn, whatever is on it.
def on(c: Nat, mx: Nat, my: Nat, z: Nat, +j: Nat, +tag: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +few: T.Le(j, 4n), h: Room(c, mx, my, j, tag, z, wx, ux, gx, wy, uy, gy, 1n)) -> Room(A.pred(c), mx, my, j, tag, A.pred(z), wx, ux, gx, wy, uy, gy, 0n):
  match c mx my z:
    case 0n 0n 0n z:
      Unit{}
    case 0n 0n 1n++b 0n:
      (x, y) = h
      Empty.absurd(Room(0n, 0n, 1n+b, j, tag, 0n, wx, ux, gx, wy, uy, gy, 0n), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.K{1n}, T.V{1n}}}}, T.K{0n}}], [b, Phase(j, 0n, gx, 1n+b, gy)], (x, Unit{}), {==})))
    case 0n 0n 1n++b 1n++x:
      (r, y) = h
      (T.lin(T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}}, T.V{2n}}, [T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.K{1n}, T.V{1n}}}}, T.Plus{T.K{1n}, T.V{2n}}}], [b, Phase(j, 0n, gx, 1n+b, gy), x], (r, Unit{}), {==}), slack_on(tag, x, wx, ux, wy, uy, y))
    case 0n 1n++a +my 0n:
      (x, y) = h
      Empty.absurd(Room(0n, 1n+a, my, j, tag, 0n, wx, ux, gx, wy, uy, gy, 0n), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}}, T.K{0n}}], [a, my, Phase(j, 1n+a, gx, my, gy)], (x, Unit{}), {==})))
    case 0n 1n++a +my 1n++x:
      (r, y) = h
      (T.lin(T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.K{0n}, T.V{2n}}}}, T.V{3n}}, [T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}}, T.Plus{T.K{1n}, T.V{3n}}}], [a, my, Phase(j, 1n+a, gx, my, gy), x], (r, Unit{}), {==}), slack_on(tag, x, wx, ux, wy, uy, y))
    case 1n++i +mx +my 0n:
      (x, y) = h
      Empty.absurd(Room(i, mx, my, j, tag, 0n, wx, ux, gx, wy, uy, gy, 0n), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Times{17n, T.Plus{T.V{1n}, T.V{2n}}}}, T.K{0n}}], [i, mx, my], (x, Unit{}), {==})))
    case 1n 0n 0n 1n++q:
      Unit{}
    case 1n 0n 1n++b 1n++q:
      (x, y) = h
      (T.lin(T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.K{0n}}, T.Times{17n, T.Plus{T.K{0n}, T.Plus{T.K{1n}, T.V{0n}}}}}, T.Plus{T.K{1n}, T.V{2n}}}, T.Claim{T.V{1n}, T.K{5n}}], [b, Phase(j, 0n, gx, 1n+b, gy), q], (x, (phase_most(j, 0n, gx, 1n+b, gy, few), Unit{})), {==}), slack_on(tag, q, wx, ux, wy, uy, y))
    case 1n 1n++a +my 1n++q:
      (x, y) = h
      (T.lin(T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.K{0n}, T.V{2n}}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.K{0n}}, T.Times{17n, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}}}, T.Plus{T.K{1n}, T.V{3n}}}, T.Claim{T.V{2n}, T.K{5n}}], [a, my, Phase(j, 1n+a, gx, my, gy), q], (x, (phase_most(j, 1n+a, gx, my, gy, few), Unit{})), {==}), slack_on(tag, q, wx, ux, wy, uy, y))
    case 2n++i +mx +my 1n++q:
      (x, y) = h
      (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Times{17n, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{2n}, T.V{0n}}, T.Times{17n, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.K{1n}, T.V{3n}}}], [i, mx, my, q], (x, Unit{}), {==}), slack_on(tag, q, wx, ux, wy, uy, y))

# The last sand has left the belt.
def clears(c: Nat, mx: Nat, my: Nat, +z: Nat, +j: Nat, +tag: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +few: T.Le(j, 4n), h: Room(c, mx, my, j, tag, z, wx, ux, gx, wy, uy, gy, 0n)) -> Room(0n, mx, my, j, tag, z, wx, ux, gx, wy, uy, gy, 0n):
  match c mx my:
    case 0n +mx +my:
      h
    case 1n++i 0n 0n:
      Unit{}
    case 1n++i 0n 1n++b:
      (x, y) = h
      (T.lin(T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.Times{17n, T.Plus{T.K{0n}, T.Plus{T.K{1n}, T.V{0n}}}}}, T.V{2n}}, T.Claim{T.V{1n}, T.K{5n}}], [b, Phase(j, 0n, gx, 1n+b, gy), z, i], (x, (phase_most(j, 0n, gx, 1n+b, gy, few), Unit{})), {==}), y)
    case 1n++i 1n++a +my:
      (x, y) = h
      (T.lin(T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.K{0n}, T.V{2n}}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{4n}}, T.Times{17n, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}}}, T.V{3n}}, T.Claim{T.V{2n}, T.K{5n}}], [a, my, Phase(j, 1n+a, gx, my, gy), z, i], (x, (phase_most(j, 1n+a, gx, my, gy, few), Unit{})), {==}), y)

# ---- The first pulverizer's turn. The second's is the same after room_swap ----

# No craft ends.
def slack_turn(tag: Nat, wx: Nat, +z: Nat, +wy: Nat, +uy: Nat, +f: Nat, +few: T.Le(f, 1n), +some: T.Le(1n, Nat.add(z, 0n)), h: Slack(tag, z, wx, 1n, wy, uy, f)) -> Slack(tag, z, A.pred(wx), 0n, wy, uy, f):
  match tag wx:
    case 0n 0n:
      Empty.absurd(Slack(0n, z, 0n, 0n, wy, uy, f), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{17n}, T.K{1n}}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Claim{T.V{1n}, T.K{1n}}], [z, f], (h, (few, Unit{})), {==})))
    case 0n 1n++w:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{17n}, T.K{0n}}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{17n}, T.K{1n}}}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}], [z, w, f], (h, Unit{}), {==})
    case 1n +wx:
      h
    case 2n+t 0n:
      (a, b) = h
      Empty.absurd(Slack(2n+t, z, 0n, 0n, wy, uy, f), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.K{0n}}}], [z, f], (a, (few, (some, Unit{}))), {==})))
    case 2n+t 1n++w:
      (a, b) = h
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}], [z, w, f], (a, Unit{}), {==}), b)

def turns(c: Nat, mx: Nat, my: Nat, +j: Nat, +tag: Nat, +z: Nat, +wx: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, +few: T.Le(f, 1n), h: Room(c, mx, my, j, tag, z, wx, 1n, gx, wy, uy, gy, f)) -> Room(c, mx, my, j, tag, z, A.pred(wx), 0n, gx, wy, uy, gy, f):
  match c mx my:
    case 0n 0n 0n:
      Unit{}
    case 0n 0n 1n++b:
      (x_, y) = h
      +x = {x_ : T.Le(Nat.add(12n, Nat.add(Nat.mul(17n, b), Nat.add(f, Phase(j, 0n, gx, 1n+b, gy)))), z)}
      (x, slack_turn(tag, wx, z, wy, uy, f, few, T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.K{0n}}}, [T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{0n}}], [z, b, f, Phase(j, 0n, gx, 1n+b, gy)], (x, Unit{}), {==}), y))
    case 0n 1n++a +my:
      (x_, y) = h
      +x = {x_ : T.Le(Nat.add(12n, Nat.add(Nat.mul(17n, Nat.add(a, my)), Nat.add(f, Phase(j, 1n+a, gx, my, gy)))), z)}
      (x, slack_turn(tag, wx, z, wy, uy, f, few, T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.K{0n}}}, [T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.V{0n}}], [z, a, my, f, Phase(j, 1n+a, gx, my, gy)], (x, Unit{}), {==}), y))
    case 1n++i +mx +my:
      (x_, y) = h
      +x = {x_ : T.Le(Nat.add(Nat.add(1n, i), Nat.mul(17n, Nat.add(mx, my))), z)}
      (x, slack_turn(tag, wx, z, wy, uy, f, few, T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Times{17n, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{0n}}], [z, i, mx, my], (x, Unit{}), {==}), y))

# A craft ends, 39 ticks or more after the last: z grows by 17, and there is room for it.
def slack_made(tag: Nat, +z: Nat, +wy: Nat, +uy: Nat, +f: Nat, +few: T.Le(f, 1n), +some: T.Le(1n, z), +top: T.Le(wy, 39n), h: Slack(tag, z, 0n, 1n, wy, uy, f)) -> Slack(2n, Nat.add(17n, z), 39n, 0n, wy, uy, f):
  match tag:
    case 0n:
      Empty.absurd(Slack(2n, Nat.add(17n, z), 39n, 0n, wy, uy, f), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{17n}, T.K{1n}}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Claim{T.V{1n}, T.K{1n}}], [z, f], (h, (few, Unit{})), {==})))
    case 1n:
      +k = h
      (T.lin(T.Claim{T.Plus{T.Plus{T.K{17n}, T.V{0n}}, T.K{0n}}, T.Plus{T.K{39n}, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{17n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{1n}}}, T.Claim{T.V{3n}, T.K{39n}}], [z, f, uy, wy], (k, (top, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.K{17n}, T.V{0n}}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{17n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}], [z, uy, wy, f], (k, Unit{}), {==}))
    case 2n+t:
      (a, b) = h
      Empty.absurd(Slack(2n, Nat.add(17n, z), 39n, 0n, wy, uy, f), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.K{1n}, T.V{0n}}], [z, f], (a, (few, (some, Unit{}))), {==})))

# The belt is free: the new sand goes on it.
def lays(mx: Nat, my: Nat, +j: Nat, +tag: Nat, +z: Nat, +wx: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, +few: T.Le(f, 1n), +top: T.Le(wy, 39n), h: Room(0n, mx, my, j, tag, z, 0n, 1n, gx, wy, uy, gy, f)) ->
    &tag2:Nat -> &z2:Nat -> Room(12n, mx, my, j, tag2, z2, 39n, 0n, gx, wy, uy, gy, f):
  match mx my:
    case 0n 0n:
      (0n, (12n, ({==}, T.lin(T.Claim{T.Plus{T.K{12n}, T.Plus{T.K{17n}, T.K{0n}}}, T.Plus{T.K{39n}, T.V{0n}}}, [], [f], Unit{}, {==}))))
    case 0n 1n++b:
      (x_, y) = h
      +x = {x_ : T.Le(Nat.add(12n, Nat.add(Nat.mul(17n, b), Nat.add(f, Phase(j, 0n, gx, 1n+b, gy)))), z)}
      (2n, (Nat.add(17n, z), (T.lin(T.Claim{T.Plus{T.K{12n}, T.Times{17n, T.Plus{T.K{0n}, T.Plus{T.K{1n}, T.V{0n}}}}}, T.Plus{T.K{17n}, T.V{1n}}}, [T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{1n}}], [b, z, f, Phase(j, 0n, gx, 1n+b, gy)], (x, Unit{}), {==}),
        slack_made(tag, z, wy, uy, f, few, T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{0n}}], [z, b, f, Phase(j, 0n, gx, 1n+b, gy)], (x, Unit{}), {==}), top, y))))
    case 1n++a +my:
      (x_, y) = h
      +x = {x_ : T.Le(Nat.add(12n, Nat.add(Nat.mul(17n, Nat.add(a, my)), Nat.add(f, Phase(j, 1n+a, gx, my, gy)))), z)}
      (2n, (Nat.add(17n, z), (T.lin(T.Claim{T.Plus{T.K{12n}, T.Times{17n, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}}}, T.Plus{T.K{17n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.V{2n}}], [a, my, z, f, Phase(j, 1n+a, gx, my, gy)], (x, Unit{}), {==}),
        slack_made(tag, z, wy, uy, f, few, T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.V{0n}}], [z, a, my, f, Phase(j, 1n+a, gx, my, gy)], (x, Unit{}), {==}), top, y))))

# The belt isn't free: the pulverizer keeps it.
def keeps(+i: Nat, +mx: Nat, +my: Nat, +j: Nat, +tag: Nat, +z: Nat, +wx: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, +few: T.Le(f, 1n), +top: T.Le(wy, 39n), h: Room(1n+i, mx, my, j, tag, z, 0n, 1n, gx, wy, uy, gy, f)) ->
    Room(1n+i, 1n+mx, my, j, 2n, Nat.add(17n, z), 39n, 0n, gx, wy, uy, gy, f):
  (x_, y) = h
  +x = {x_ : T.Le(Nat.add(Nat.add(1n, i), Nat.mul(17n, Nat.add(mx, my))), z)}
  (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Times{17n, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}}, T.Plus{T.K{17n}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Times{17n, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}], [i, mx, my, z], (x, Unit{}), {==}), slack_made(tag, z, wy, uy, f, few, T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Times{17n, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{0n}}], [z, i, mx, my], (x, Unit{}), {==}), top, y))

# The belt takes it although it need not have been free yet: it is busy for longer.
def lays_on(+i: Nat, +mx: Nat, +my: Nat, +j: Nat, +tag: Nat, +z: Nat, +wx: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, +few: T.Le(f, 1n), +top: T.Le(wy, 39n), h: Room(1n+i, mx, my, j, tag, z, 0n, 1n, gx, wy, uy, gy, f)) ->
    Room(13n+i, mx, my, j, 2n, Nat.add(17n, z), 39n, 0n, gx, wy, uy, gy, f):
  (x_, y) = h
  +x = {x_ : T.Le(Nat.add(Nat.add(1n, i), Nat.mul(17n, Nat.add(mx, my))), z)}
  (T.lin(T.Claim{T.Plus{T.Plus{T.K{13n}, T.V{0n}}, T.Times{17n, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.K{17n}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Times{17n, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}], [i, mx, my, z], (x, Unit{}), {==}), slack_made(tag, z, wy, uy, f, few, T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Times{17n, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{0n}}], [z, i, mx, my], (x, Unit{}), {==}), top, y))

# A held one goes on the belt.
def hands(+a: Nat, +my: Nat, +j: Nat, +tag: Nat, +z: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, +g2: Nat, h: Room(0n, 1n+a, my, j, tag, z, wx, ux, gx, wy, uy, gy, f)) -> Room(12n, a, my, j, tag, z, wx, ux, g2, wy, uy, gy, f):
  (x, y) = h
  (T.lin(T.Claim{T.Plus{T.K{12n}, T.Times{17n, T.Plus{T.V{0n}, T.V{1n}}}}, T.V{2n}}, [T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.V{2n}}], [a, my, z, f, Phase(j, 1n+a, gx, my, gy)], (x, Unit{}), {==}), y)

def hands_on(+i: Nat, +a: Nat, +my: Nat, +j: Nat, +tag: Nat, +z: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, +g2: Nat, h: Room(1n+i, 1n+a, my, j, tag, z, wx, ux, gx, wy, uy, gy, f)) -> Room(13n+i, a, my, j, tag, z, wx, ux, g2, wy, uy, gy, f):
  (x, y) = h
  (T.lin(T.Claim{T.Plus{T.Plus{T.K{13n}, T.V{0n}}, T.Times{17n, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Times{17n, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}}, T.V{3n}}], [i, a, my, z], (x, Unit{}), {==}), y)

# Nothing goes out: it holds nothing, or this is no such tick, or the belt is full.
def Quiet(c: Nat, mx: Nat, j: Nat) -> Data:
  match c mx j:
    case 0n 0n j:
      Unit
    case 0n 1n+a 0n:
      M.Yes(False{})
    case 0n 1n+a 1n+i:
      Unit
    case 1n+i mx j:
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

def nothing_out(c: Nat, mx: Nat, my: Nat, +j: Nat, +tag: Nat, +z: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, +q: Quiet(c, mx, j), h: Room(c, mx, my, j, tag, z, wx, ux, gx, wy, uy, gy, f)) -> Room(c, mx, my, j, tag, z, wx, ux, 0n, wy, uy, gy, f):
  match c mx my:
    case 0n 0n 0n:
      Unit{}
    case 0n 0n 1n++b:
      (x, y) = h
      (T.lin(T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}, [T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.V{1n}, T.V{4n}}}}, T.V{3n}}, T.Claim{T.V{2n}, T.V{4n}}], [b, f, Phase(j, 0n, 0n, 1n+b, gy), z, Phase(j, 0n, gx, 1n+b, gy)], (x, (A.le_of_eq(Phase(j, 0n, 0n, 1n+b, gy), Phase(j, 0n, gx, 1n+b, gy), nil_phase(j, gx, 1n+b, gy)), Unit{})), {==}), y)
    case 0n 1n++a +my:
      (x, y) = h
      (T.lin(T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{5n}}}}, T.V{4n}}, T.Claim{T.V{3n}, T.V{5n}}], [a, my, f, Phase(j, 1n+a, 0n, my, gy), z, Phase(j, 1n+a, gx, my, gy)], (x, (A.le_of_eq(Phase(j, 1n+a, 0n, my, gy), Phase(j, 1n+a, gx, my, gy), quiet_phase(j, a, gx, my, gy, q)), Unit{})), {==}), y)
    case 1n++i +mx +my:
      h

# ---- How much is held ----

def slack_most(tag: Nat, +z: Nat, +wx: Nat, +ux: Nat, +wy: Nat, +uy: Nat, +f: Nat, +few: T.Le(f, 1n), +tx: T.Le(wx, 39n), +ty: T.Le(wy, 39n), h: Slack(tag, z, wx, ux, wy, uy, f)) -> T.Le(z, 40n):
  match tag:
    case 0n:
      T.lin(T.Claim{T.V{0n}, T.K{40n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{17n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{2n}, T.K{39n}}, T.Claim{T.V{3n}, T.K{1n}}], [z, ux, wx, f], (h, (tx, (few, Unit{}))), {==})
    case 1n:
      T.lin(T.Claim{T.V{0n}, T.K{40n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{17n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{2n}, T.K{39n}}, T.Claim{T.V{3n}, T.K{1n}}], [z, uy, wy, f], (h, (ty, (few, Unit{}))), {==})
    case 2n+t:
      (a, b) = h
      T.lin(T.Claim{T.V{0n}, T.K{40n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{2n}, T.K{39n}}, T.Claim{T.V{3n}, T.K{1n}}], [z, ux, wx, f], (a, (tx, (few, Unit{}))), {==})

def second(m: Nat, +h: T.Le(Nat.mul(17n, m), 45n)) -> T.Le(m, 2n):
  match m:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n++x:
      Empty.absurd(T.Le(3n+x, 2n), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Times{17n, T.Plus{T.K{3n}, T.V{0n}}}, T.K{45n}}], [x], (h, Unit{}), {==})))

def holds_few(c: Nat, mx: Nat, my: Nat, +j: Nat, +tag: Nat, +z: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, +few: T.Le(f, 1n), +tx: T.Le(wx, 39n), +ty: T.Le(wy, 39n), h: Room(c, mx, my, j, tag, z, wx, ux, gx, wy, uy, gy, f)) ->
    T.Le(Nat.add(mx, my), 2n):
  match c mx my:
    case 0n 0n 0n:
      {==}
    case 0n 0n 1n++b:
      (x, y) = h
      second(1n+b, T.lin(T.Claim{T.Times{17n, T.Plus{T.K{1n}, T.V{0n}}}, T.K{45n}}, [T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}}, T.V{3n}}, T.Claim{T.V{3n}, T.K{40n}}], [b, f, Phase(j, 0n, gx, 1n+b, gy), z], (x, (slack_most(tag, z, wx, ux, wy, uy, f, few, tx, ty, y), Unit{})), {==}))
    case 0n 1n++a +my:
      (x, y) = h
      second(Nat.add(1n+a, my), T.lin(T.Claim{T.Times{17n, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}}, T.K{45n}}, [T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}, T.Claim{T.V{4n}, T.K{40n}}], [a, my, f, Phase(j, 1n+a, gx, my, gy), z], (x, (slack_most(tag, z, wx, ux, wy, uy, f, few, tx, ty, y), Unit{})), {==}))
    case 1n++i +mx +my:
      (x, y) = h
      second(Nat.add(mx, my), T.lin(T.Claim{T.Times{17n, T.Plus{T.V{0n}, T.V{1n}}}, T.K{45n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.Times{17n, T.Plus{T.V{0n}, T.V{1n}}}}, T.V{3n}}, T.Claim{T.V{3n}, T.K{40n}}], [mx, my, i, z], (x, (slack_most(tag, z, wx, ux, wy, uy, f, few, tx, ty, y), Unit{})), {==}))

# ---- The next tick ----

# j counts down to a tick in which the pulverizers hand out, then starts again at 4.
def later(j: Nat) -> Nat:
  match j:
    case 0n:
      4n
    case 1n+i:
      i

def slack_day(tag: Nat, +z: Nat, +wx: Nat, +wy: Nat, h: Slack(tag, z, wx, 0n, wy, 0n, 0n)) -> Slack(tag, z, wx, 1n, wy, 1n, 1n):
  match tag:
    case 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{17n}, T.K{1n}}}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{17n}, T.K{0n}}}, T.Plus{T.V{1n}, T.K{0n}}}], [z, wx], (h, Unit{}), {==})
    case 1n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{17n}, T.K{1n}}}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{17n}, T.K{0n}}}, T.Plus{T.V{1n}, T.K{0n}}}], [z, wy], (h, Unit{}), {==})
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

def dawns(c: Nat, mx: Nat, my: Nat, +j: Nat, +tag: Nat, +z: Nat, +wx: Nat, +wy: Nat, h: Room(c, mx, my, j, tag, z, wx, 0n, 0n, wy, 0n, 0n, 0n)) -> Room(c, mx, my, later(j), tag, z, wx, 1n, 1n, wy, 1n, 1n, 1n):
  match c mx my:
    case 0n 0n 0n:
      Unit{}
    case 0n 0n 1n++b:
      (x, y) = h
      (T.lin(T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.K{1n}, T.V{1n}}}}, T.V{2n}}, [T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.K{0n}, T.V{3n}}}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{3n}}], [b, Phase(later(j), 0n, 1n, 1n+b, 1n), z, Phase(j, 0n, 0n, 1n+b, 0n)], (x, (phase_day_y(j, b), Unit{})), {==}), slack_day(tag, z, wx, wy, y))
    case 0n 1n++a +my:
      (x, y) = h
      (T.lin(T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}}, T.V{3n}}, [T.Claim{T.Plus{T.K{12n}, T.Plus{T.Times{17n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.K{0n}, T.V{4n}}}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{4n}}], [a, my, Phase(later(j), 1n+a, 1n, my, 1n), z, Phase(j, 1n+a, 0n, my, 0n)], (x, (phase_day_x(j, a, my), Unit{})), {==}), slack_day(tag, z, wx, wy, y))
    case 1n++i +mx +my:
      (x, y) = h
      (x, slack_day(tag, z, wx, wy, y))

# ---- The belt is woken, so its turn may still come after all ----

def slack_up(tag: Nat, +z: Nat, +wx: Nat, +ux: Nat, +wy: Nat, +uy: Nat, +f: Nat, +f2: Nat, +le: T.Le(f, f2), h: Slack(tag, z, wx, ux, wy, uy, f)) -> Slack(tag, z, wx, ux, wy, uy, f2):
  match tag:
    case 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{17n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{17n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{3n}}], [z, ux, wx, f2, f], (h, (le, Unit{})), {==})
    case 1n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{17n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{17n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{3n}}], [z, uy, wy, f2, f], (h, (le, Unit{})), {==})
    case 2n+t:
      (a, b) = h
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{3n}}], [z, ux, wx, f2, f], (a, (le, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{3n}}], [z, uy, wy, f2, f], (b, (le, Unit{})), {==}))

def room_up(+i: Nat, +mx: Nat, +my: Nat, +j: Nat, +tag: Nat, +z: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, +f2: Nat, +le: T.Le(f, f2), h: Room(1n+i, mx, my, j, tag, z, wx, ux, gx, wy, uy, gy, f)) -> Room(1n+i, mx, my, j, tag, z, wx, ux, gx, wy, uy, gy, f2):
  (x, y) = h
  (x, slack_up(tag, z, wx, ux, wy, uy, f, f2, le, y))

# A turn without work.
def slack_idle(tag: Nat, +z: Nat, +wx: Nat, +wy: Nat, +uy: Nat, +f: Nat, h: Slack(tag, z, wx, 1n, wy, uy, f)) -> Slack(tag, z, wx, 0n, wy, uy, f):
  match tag:
    case 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{17n}, T.K{0n}}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{17n}, T.K{1n}}}, T.Plus{T.V{1n}, T.V{2n}}}], [z, wx, f], (h, Unit{}), {==})
    case 1n:
      h
    case 2n+t:
      (a, b) = h
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.V{2n}}}], [z, wx, f], (a, Unit{}), {==}), b)

def idles(c: Nat, mx: Nat, my: Nat, +j: Nat, +tag: Nat, +z: Nat, +wx: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, h: Room(c, mx, my, j, tag, z, wx, 1n, gx, wy, uy, gy, f)) -> Room(c, mx, my, j, tag, z, wx, 0n, gx, wy, uy, gy, f):
  match c mx my:
    case 0n 0n 0n:
      Unit{}
    case 0n 0n 1n+b:
      (x, y) = h
      (x, slack_idle(tag, z, wx, wy, uy, f, y))
    case 0n 1n+a my:
      (x, y) = h
      (x, slack_idle(tag, z, wx, wy, uy, f, y))
    case 1n+i mx my:
      (x, y) = h
      (x, slack_idle(tag, z, wx, wy, uy, f, y))
