import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The sand half of the print with five smelters (FiveBelt.five): the invariant, on plain numbers.
# Every event of a tick keeps it: FiveSandIdle, FiveSandTick, FiveSandSix, FiveSandEight, FiveSandEnd.
# Written by explore/other/bend/gen.py; explore/other/sand/INVARIANT.md explains the lines.
#
# l h a r e: for each smelter 20 * sand + steps left of its craft + (1 once it is visited in this tick).
# n: 200 + the smelter-ticks behind - (the smelters not visited yet), rounded up. c: room that the coal half may use.
# x6, x8: visits until 6 and 8 surely have a turn for sand, counted after this tick's visit. u6, u8: their visits of rest
# after a move, one more once visited. q: items in P. k: items in O and waiting before it. t: 1 if E is next at P.
# p: tens that O brings, 1 on average: before its visit 2 if it sends now, 0 if it should but is empty, else 1; after
# it 1 if it sends in the next tick, else 0. z: the tens of P's sand that count, 4, or 2 once P is visited.

# n is at most 1225 (1025 ticks behind), less what A and R may still lack until 6 and 8 have their turns.
def Main(+l: Nat, +h: Nat, +a: Nat, +r: Nat, +e: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat) -> Data:
  M.Both(T.Le(Nat.add(n, c), 1225n), M.Both(T.Le(Nat.add(Nat.add(n, c), x6), Nat.add(1165n, a)), M.Both(T.Le(Nat.add(Nat.add(n, c), x8), Nat.add(1165n, r)), T.Le(Nat.add(Nat.add(Nat.add(n, c), x6), x8), Nat.add(Nat.add(1105n, a), r)))))

# Ranges.
def Small(+l: Nat, +h: Nat, +a: Nat, +r: Nat, +e: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat) -> Data:
  M.Both(T.Le(x6, 17n), M.Both(T.Le(x8, 11n), M.Both(T.Le(u6, 5n), M.Both(T.Le(u8, 5n), M.Both(T.Le(q, 10n), M.Both(T.Le(z, 4n), M.Both(T.Le(2n, z), M.Both(T.Le(t, 1n), T.Le(p, 2n)))))))))

# No sand gets lost: what is behind is in the print or was asked for just now.
def Count(+l: Nat, +h: Nat, +a: Nat, +r: Nat, +e: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat) -> Data:
  T.Le(n, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(l, h), a), r), e), Nat.mul(20n, q)), Nat.mul(20n, k)), 20n))

# While P isn't full O brings enough. This is what the count becomes when items are thrown away.
def Arm(+l: Nat, +h: Nat, +a: Nat, +r: Nat, +e: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat) -> Data:
  St.OneOf(M.Both(T.Le(10n, q), T.Le(Nat.add(Nat.mul(2n, n), 20n), Nat.add(Nat.add(Nat.mul(2n, Nat.add(Nat.add(Nat.add(Nat.add(l, h), a), r), e)), 1020n), Nat.mul(5n, z)))), M.Both(T.Le(Nat.add(1n, q), 10n), T.Le(Nat.mul(2n, n), Nat.add(Nat.add(Nat.add(Nat.mul(2n, Nat.add(Nat.add(Nat.add(Nat.add(l, h), a), r), e)), Nat.mul(40n, q)), 620n), Nat.mul(10n, p)))))

# Nearly no sand outside the smelters; or open: P gives it away as fast as it comes; or full: E, H, both and L are supplied.
def Mode(+l: Nat, +h: Nat, +a: Nat, +r: Nat, +e: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat) -> Data:
  St.OneOf(T.Le(Nat.add(q, k), 1n), St.OneOf(M.Both(T.Le(n, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(l, h), a), r), e), 35n), Nat.mul(20n, q)), Nat.mul(10n, p))), T.Le(n, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(l, h), a), r), e), 35n), Nat.mul(10n, z)))), M.Both(T.Le(400n, Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(2n, e), Nat.mul(8n, u8)), Nat.mul(20n, t)), Nat.mul(20n, q)), Nat.mul(10n, p))), M.Both(T.Le(400n, Nat.add(Nat.add(Nat.add(Nat.mul(2n, e), Nat.mul(8n, u8)), Nat.mul(20n, t)), Nat.mul(10n, z))), M.Both(T.Le(Nat.add(288n, Nat.mul(20n, t)), Nat.add(Nat.add(Nat.add(Nat.mul(2n, h), Nat.mul(8n, u6)), Nat.mul(20n, q)), Nat.mul(10n, p))), M.Both(T.Le(Nat.add(288n, Nat.mul(20n, t)), Nat.add(Nat.add(Nat.mul(2n, h), Nat.mul(8n, u6)), Nat.mul(10n, z))), M.Both(T.Le(386n, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(h, e), Nat.mul(4n, u6)), Nat.mul(4n, u8)), Nat.mul(20n, q)), Nat.mul(10n, p))), M.Both(T.Le(386n, Nat.add(Nat.add(Nat.add(Nat.add(h, e), Nat.mul(4n, u6)), Nat.mul(4n, u8)), Nat.mul(10n, z))), M.Both(T.Le(1638n, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(5n, l), l), h), a), r), e), Nat.mul(20n, q)), Nat.mul(10n, p))), T.Le(1638n, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(5n, l), l), h), a), r), e), Nat.mul(10n, z))))))))))))

def Inv(+l: Nat, +h: Nat, +a: Nat, +r: Nat, +e: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat) -> Data:
  M.Both(Main(l, h, a, r, e, n, c, x6, x8, u6, u8, q, k, p, z, t), M.Both(Small(l, h, a, r, e, n, c, x6, x8, u6, u8, q, k, p, z, t), M.Both(Count(l, h, a, r, e, n, c, x6, x8, u6, u8, q, k, p, z, t), M.Both(Arm(l, h, a, r, e, n, c, x6, x8, u6, u8, q, k, p, z, t), Mode(l, h, a, r, e, n, c, x6, x8, u6, u8, q, k, p, z, t)))))

# sl sh sa sr se: the sand in the smelters. L and A never lose sand but to their craft, so 39 steps are left without it.
def Stock(+l: Nat, +h: Nat, +a: Nat, +r: Nat, +e: Nat, +sl: Nat, +sh: Nat, +sa: Nat, +sr: Nat, +se: Nat) -> Data:
  M.Both(T.Le(Nat.mul(20n, sl), l), M.Both(T.Le(l, Nat.add(Nat.mul(20n, sl), 40n)), M.Both(T.Le(sl, 10n), M.Both(T.Le(Nat.mul(20n, sh), h), M.Both(T.Le(h, Nat.add(Nat.mul(20n, sh), 40n)), M.Both(T.Le(sh, 10n), M.Both(T.Le(Nat.mul(20n, sa), a), M.Both(T.Le(a, Nat.add(Nat.mul(20n, sa), 40n)), M.Both(T.Le(sa, 10n), M.Both(T.Le(Nat.mul(20n, sr), r), M.Both(T.Le(r, Nat.add(Nat.mul(20n, sr), 40n)), M.Both(T.Le(sr, 10n), M.Both(T.Le(Nat.mul(20n, se), e), M.Both(T.Le(e, Nat.add(Nat.mul(20n, se), 40n)), M.Both(T.Le(se, 10n), M.Both(T.Le(39n, l), T.Le(39n, a)))))))))))))))))

def cmp_go(+a: Nat, +b: Nat, x: {Nat.is_le(a, b) == True{} : Bool} | {Nat.is_lt(b, a) == True{} : Bool}) -> St.OneOf(T.Le(a, b), T.Le(1n+b, a)):
  match x:
    case Inl{+e}:
      Inl{e}
    case Inr{+e}:
      Inr{A.succ_le_of_lt(b, a, e)}

def cmp(+a: Nat, +b: Nat) -> St.OneOf(T.Le(a, b), T.Le(Nat.add(1n, b), a)):
  cmp_go(a, b, A.le_or_gt(a, b))

# The empty print before the first visit: no sand, 39 steps left everywhere, nobody visited, so n is 200 - 5.
def start(+c: Nat, +x6: Nat, +x8: Nat, +t: Nat, +hc: T.Le(c, 130n), +h6: T.Le(x6, 17n), +h8: T.Le(x8, 11n), +ht: T.Le(t, 1n)) -> Inv(39n, 39n, 39n, 39n, 39n, 195n, c, x6, x8, 0n, 0n, 0n, 0n, 1n, 4n, t):
  ((T.lin(T.Claim{T.Plus{T.K{195n}, T.V{0n}}, T.K{1225n}}, [T.Claim{T.V{0n}, T.K{130n}}], [c], (hc, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.K{195n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{1165n}, T.K{39n}}}, [T.Claim{T.V{0n}, T.K{130n}}, T.Claim{T.V{1n}, T.K{17n}}], [c, x6], (hc, (h6, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.K{195n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{1165n}, T.K{39n}}}, [T.Claim{T.V{0n}, T.K{130n}}, T.Claim{T.V{1n}, T.K{11n}}], [c, x8], (hc, (h8, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{195n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.K{1105n}, T.K{39n}}, T.K{39n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{147n}}, T.Claim{T.V{2n}, T.K{11n}}], [c, x6, x8], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{147n}}, [T.Claim{T.V{0n}, T.K{130n}}, T.Claim{T.V{1n}, T.K{17n}}], [c, x6], (hc, (h6, Unit{})), {==}) : T.Le(Nat.add(c, x6), 147n)}, (h8, Unit{})), {==})))), ((h6, (h8, ({==}, ({==}, ({==}, ({==}, ({==}, (ht, {==})))))))), ({==}, (Inr{({==}, {==})}, Inl{{==}}))))
