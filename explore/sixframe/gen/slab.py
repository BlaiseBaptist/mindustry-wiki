o='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Enter.bend as Ent
import ./FiveLanes.bend as Fl
import ./FiveMoves.bend as Fm
import ./FiveSilica.bend as Fsi
import ./FiveState.bend as F
import ./Machine.bend as M
import ./NetPut.bend as Pu
import ./NetShut.bend as Sh
import ./NetState.bend as S
import ./Stock.bend as St
import ./Timing.bend as T

# A silicon belt of any print, entered from behind: its items have deadlines, it is
# shut only for as many visits as its last item is late, and an item more adds 12 to that.

def strip(x: S.Slab) -> F.Strip:
  match x:
    case S.Slab{load, low, nap, due, seen}:
      F.Strip{load, low, nap, due}

def Slat(+q: Fl.Gear, +x: S.Slab) -> Data:
  Fl.Lane(q, F.Jay{}, strip(x))

# For so many visits more it may be shut.
def wait(x: S.Slab) -> Nat:
  Fsi.over(17n, Dr.rear(S.s_due(x)))

def not_yes(b: Bool, +h: M.Yes(Bool.not(b))) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(h))

law jam_waits:
  for x: S.Slab
  for +q: Fl.Gear
  for +f: Fl.Fit(q)
  for +la: Slat(q, x)
  for +h: M.Yes(Sh.shuts(x))
  T.Le(1n, wait(x))

def jam_waits(x, q, f, la, h):
  match x:
    case S.Slab{+load, +low, +nap, +due, +seen}:
      Fsi.over_some(17n, Dr.rear(due), Fl.refuses(Fm.A{}, q, F.Strip{load, low, nap, due}, f, la, not_yes(B.taken(B.belt_in(M.open(low, False{}) && True{}, load, M.Silicon{}, M.entry(False{}), low)), h)))

# What one item more does: y after x.
def More(+q: Fl.Gear, +x: S.Slab, +y: S.Slab) -> Data:
  M.Both(Slat(q, y), M.Both(T.Le(wait(y), Nat.add(wait(x), 12n)), M.Both({Dr.many(S.s_due(y)) == 1n+Dr.many(S.s_due(x)) : Nat}, M.Both({S.s_nap(y) == 0n : Nat}, {S.s_seen(y) == S.s_seen(x) : Bool}))))

def far(+r0: Nat, +r: Nat, g: Ent.Grown(12n, 28n, r0, r)) -> T.Le(Fsi.over(17n, r), Nat.add(Fsi.over(17n, r0), 12n)):
  match g:
    case Inl{+h}:
      Fsi.over_most(17n, r, Nat.add(Fsi.over(17n, r0), 12n), T.lin(T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Plus{T.V{1n}, T.K{12n}}}}, [T.Claim{T.V{0n}, T.K{29n}}], [r, Fsi.over(17n, r0)], (h, Unit{}), {==}))
    case Inr{+h}:
      Fsi.over_most(17n, r, Nat.add(Fsi.over(17n, r0), 12n), T.lin(T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Plus{T.V{2n}, T.K{12n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}, T.Claim{T.V{1n}, T.Plus{T.K{17n}, T.V{2n}}}], [r, r0, Fsi.over(17n, r0)], (h, (Fsi.over_le(17n, r0), Unit{})), {==}))

law one_more:
  for x: S.Slab
  for +q: Fl.Gear
  for +f: Fl.Fit(q)
  for +load: M.Load
  for +la: Slat(q, x)
  for +op: M.Yes(M.open(S.s_low(x), False{}))
  for +pu: {M.push(S.s_load(x), M.Silicon{}, M.entry(False{})) == Some{load} : Maybe<&2, M.Load>}
  More(q, x, Pu.loaded(x, load))

def one_more(x, q, f, load, la, op, pu):
  match x:
    case S.Slab{+load0, +low, +nap, +due, +seen}:
      +s = {F.Strip{load0, low, nap, due} : F.Strip}
      +g = {Fl.got(q, Fm.A{}, f, s, load, la, (pu, op)) : Fl.Got(q, Fm.A{}, s, load)}
      (Fl.new_lane(q, Fm.A{}, s, load, g), (far(Dr.rear(due), Dr.rear(Ent.added(due, 12n, 28n)), Fl.new_rear(q, Fm.A{}, s, load, g)), (Fl.new_many(q, Fm.A{}, s, load, g), ({==}, {==}))))
'''
open("/home/user/mindustry-wiki/model/NetSlab.bend","w").write(o)
