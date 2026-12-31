import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./AnyUp.bend as AU
import ./Arith.bend as A
import ./Behind.bend as H
import ./Blocks.bend as B
import ./FourRuns.bend as F
import ./Game.bend as Game
import ./KeepUp.bend as KU
import ./Law.bend as L
import ./Machine.bend as M
import ./Rate.bend as R
import ./Table.bend as Tb
import ./Timing.bend as T

# The 4x2 for one smelter keeps up for every arrival pattern (one_any at the end).
# Written by explore/one/gen.py.
#
# FourRuns proves this for steady supply. Its machine, its belts, its smelter and
# its update loop don't look at the supply, and they are used here as they are.
# New is how the backlog of an inlet is counted. A guarantee is gn / (1 + gp)
# items a tick. The inlet holds `level` whole items and is owed g / (1 + gp) of
# one (AnySupply.owed). Together they are `hold`, in units of 1 / (1 + gp). In a
# tick without a full inlet hold grows by at least gn, whether an item came or
# not, and that is all FourRuns asks of a steady supply.

def Le(a: Nat, b: Nat) -> Data:
  T.Le(a, b)

# The backlog and what is owed, in units of 1 / u of an item.
def hold(level: Nat, u: Nat, g: Nat) -> Nat:
  Nat.add(Nat.mul(level, u), g)

def owe(full: Bool, +gn: Nat, +gp: Nat, came: Bool, +g: Nat) -> Nat:
  S.owed(full, R.Rate{gn, gp}, came, g)

# One item or none in a tick.
def rb(b: Bool) -> R.Rate:
  R.Rate{M.ones(b), 0n}

# With no item at hand less than one is owed.
def Low(level: Nat, +u: Nat, +h: Nat) -> Data:
  match level:
    case 0n:
      Le(1n+h, u)
    case 1n+l:
      Unit

def sub_none(a: Nat) -> {Nat.sub(a, 0n) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      {==}

def sub_all(+a: Nat, +b: Nat) -> Le(a, Nat.add(b, Nat.sub(a, b))):
  A.le_of_covers(a, Nat.add(b, Nat.sub(a, b)), S.sub_covers(a, b))

# The supply of a tick, whether an item comes or not.
def grows(came: Bool, +level: Nat, +gn: Nat, +gp: Nat, +g: Nat) ->
    Le(Nat.add(gn, hold(level, 1n+gp, g)), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g))):
  match came:
    case True{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.V{1n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.V{4n}}}], [gn, Nat.mul(level, 1n+gp), g, gp, Nat.sub(Nat.add(gn, g), 1n+gp)], (sub_all(Nat.add(gn, g), 1n+gp), Unit{}), {==})
    case False{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.V{2n}}}}, [], [gn, Nat.mul(level, 1n+gp), g], Unit{}, {==})

# A release takes one item out of the hold.
def let_go(level: Nat, +u: Nat, +h: Nat, +has: M.Yes(Nat.is_le(1n, level))) ->
    M.Both(Le(u, hold(level, u, h)), Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h))):
  match level:
    case 0n:
      Empty.absurd(M.Both(Le(u, hold(0n, u, h)), Le(Nat.sub(hold(0n, u, h), u), hold(Nat.sub(0n, 1n), u, h))), M.clash(has))
    case 1n+(+l):
      +le = {T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [], [u, Nat.mul(l, u), h], Unit{}, {==}) : Le(u, hold(1n+l, u, h))}
      %Equal.sym(Nat, Nat.sub(l, 0n), l, sub_none(l)) : M.Both(Le(u, hold(1n+l, u, h)), Le(Nat.sub(hold(1n+l, u, h), u), hold(_, u, h)))
      (le, T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{3n}, T.V{0n}}, T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.V{2n}}}], [Nat.sub(hold(1n+l, u, h), u), Nat.mul(l, u), h, u], (A.le_of_eq(Nat.add(u, Nat.sub(hold(1n+l, u, h), u)), hold(1n+l, u, h), A.add_sub_of_le(u, hold(1n+l, u, h), le)), Unit{}), {==}))

# ---- The feed of belt 1 (period 40) ----

# More hold is as good.
def k_more40(+md: Nat, +u: Nat, +rho: Nat, +a: Nat, +b: Nat, +tu: Nat, +le: Le(a, b), +k: F.K40(md, u, rho, a, tu)) -> F.K40(md, u, rho, b, tu):
  T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{4n}}, T.V{3n}}}, T.Claim{T.Times{40n, T.V{4n}}, T.Times{40n, T.V{2n}}}], [Nat.mul(md, u), Nat.mul(rho, u), Nat.mul(md, b), Nat.mul(Nat.mul(md, u), tu), Nat.mul(md, a)], (k, (A.mul_le_mul_l(40n, Nat.mul(md, a), Nat.mul(md, b), A.mul_le_mul_l(md, a, b, le)), Unit{})), {==})

# Five items cover more than a tick ever needs.
def k_five40(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, +h: Nat, +tu: Nat, +five: Le(5n, level), +rho2: Le(rho, Nat.add(md, md))) -> F.K40(md, u, rho, hold(level, u, h), tu):
  +lv = {A.le_trans(Nat.add(u, u), Nat.mul(5n, u), hold(level, u, h),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.V{0n}}, T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}}}}}, [], [u], Unit{}, {==}),
    A.le_trans(Nat.mul(5n, u), Nat.mul(level, u), hold(level, u, h), A.mul_le_mul_r(5n, level, u, five), A.le_add_r(Nat.mul(level, u), h))) : Le(Nat.add(u, u), hold(level, u, h))}
  T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{4n}, T.Plus{T.V{0n}, T.V{0n}}}, T.Claim{T.Times{40n, T.Plus{T.V{0n}, T.V{0n}}}, T.Times{40n, T.V{2n}}}], [Nat.mul(md, u), Nat.mul(rho, u), Nat.mul(md, hold(level, u, h)), Nat.mul(Nat.mul(md, u), tu), Nat.mul(Nat.add(md, md), u)], (A.mul_le_mul_r(rho, Nat.add(md, md), u, rho2), (A.le_of_eq(Nat.mul(Nat.add(md, md), u), Nat.add(Nat.mul(md, u), Nat.mul(md, u)), A.add_mul(md, md, u)), (A.mul_le_mul_l(40n, Nat.add(Nat.mul(md, u), Nat.mul(md, u)), Nat.mul(md, hold(level, u, h)), A.le_trans(Nat.add(Nat.mul(md, u), Nat.mul(md, u)), Nat.mul(md, Nat.add(u, u)), Nat.mul(md, hold(level, u, h)), A.le_of_eq(Nat.add(Nat.mul(md, u), Nat.mul(md, u)), Nat.mul(md, Nat.add(u, u)), Equal.sym(Nat, Nat.mul(md, Nat.add(u, u)), Nat.add(Nat.mul(md, u), Nat.mul(md, u)), A.mul_add(md, u, u))), A.mul_le_mul_l(md, Nat.add(u, u), hold(level, u, h), lv))), Unit{}))), {==})

def k_cut40(c: Bool, +md: Nat, +u: Nat, +rho: Nat, +level: Nat, +h: Nat, +tu: Nat, +k: F.K40(md, u, rho, hold(level, u, h), tu), +rho2: Le(rho, Nat.add(md, md))) ->
    F.K40(md, u, rho, hold(F.pk(c, level, 5n), u, h), tu):
  match c:
    case True{}:
      k
    case False{}:
      k_five40(md, u, rho, 5n, h, tu, {==}, rho2)

# A full inlet owes nothing after the tick.
def own40(c: Bool, +md: Nat, +gn: Nat, +gp: Nat, +rho: Nat, +level: Nat, +tu: Nat, +came: Bool, +g: Nat, +e: {Nat.is_le(5n, level) == c : Bool},
  +k: F.K40(md, 1n+gp, rho, hold(level, 1n+gp, owe(False{}, gn, gp, came, g)), tu), +rho2: Le(rho, Nat.add(md, md))) ->
    F.K40(md, 1n+gp, rho, hold(level, 1n+gp, owe(c, gn, gp, came, g)), tu):
  match c:
    case True{}:
      k_five40(md, 1n+gp, rho, level, 0n, tu, e, rho2)
    case False{}:
      k

# Between the rounds of a feed (tu and dl are picked by the proof).
def FI40(+q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: F.Fd) -> Data:
  match f:
    case F.Fd{+level, +count, +b, +n, +todo}:
      Sigma<&2, &2, Nat, tu => Sigma<&2, &2, F.Dl, dl => M.Both(F.Sch40(c, x, 0n, 0n, tu, b, dl), M.Both(F.Last29(dl), M.Both(F.K40(md, u, rho, hold(level, u, h), tu), M.Both(Le(q, tu), M.Both(F.Nz(b, n), F.Cn(todo, done, n, na, nb))))))>>

# After the feed.
def FO40(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: F.Fd) -> Data:
  match f:
    case F.Fd{+level, +count, +b, +n, +todo}:
      Sigma<&2, &2, Nat, tu => Sigma<&2, &2, F.Dl, dl => M.Both(F.Sch40(c, x, 0n, 0n, tu, b, dl), M.Both(F.K40(md, u, rho, hold(level, u, h), tu), M.Both(Le(1n, tu), M.Both(F.Nz(b, n), F.Cn(todo, done, n, na, nb)))))>>

def rel40(+q0: Nat, +q1: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: F.Pos, +n: Nat, +todo: +List<Nat>,
  +has: M.Yes(Nat.is_le(1n, level)), +room: M.Yes(F.can3(True{}, b)), +le: Le(q1, 40n), +fi: FI40(q0, c, x, md, u, h, rho, done, na, nb, F.Fd{level, count, b, n, todo})) ->
    FI40(q1, c, x, md, u, h, rho, done, na, nb, F.Fd{Nat.sub(level, 1n), 1n+count, F.pushed(b), 0n, M.wake(Nat.is_eq(n, 60n), 1n, todo)}):
  (+tu, +r0) = fi
  (+dl, +r1) = r0
  (+sch, +r2) = r1
  (+l29, +r3) = r2
  (+kk, +r4) = r3
  (+ql, +r5) = r4
  (+nz, +cn) = r5
  +ad = {F.add40(c, x, tu, b, dl, sch, l29, room) : M.Both(F.Sch40(c, x, 0n, 0n, Nat.add(40n, tu), F.pushed(b), F.snoc29(dl)), F.Last29(F.snoc29(dl)))}
  +ad1 = {T.first(F.Sch40(c, x, 0n, 0n, Nat.add(40n, tu), F.pushed(b), F.snoc29(dl)), F.Last29(F.snoc29(dl)), ad) : F.Sch40(c, x, 0n, 0n, Nat.add(40n, tu), F.pushed(b), F.snoc29(dl))}
  +ad2 = {T.second(F.Sch40(c, x, 0n, 0n, Nat.add(40n, tu), F.pushed(b), F.snoc29(dl)), F.Last29(F.snoc29(dl)), ad) : F.Last29(F.snoc29(dl))}
  +lg = {let_go(level, u, h, has) : M.Both(Le(u, hold(level, u, h)), Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h)))}
  +lg1 = {T.first(Le(u, hold(level, u, h)), Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h)), lg) : Le(u, hold(level, u, h))}
  +lg2 = {T.second(Le(u, hold(level, u, h)), Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h)), lg) : Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h))}
  (Nat.add(40n, tu), (F.snoc29(dl), (ad1, (ad2,
    (k_more40(md, u, rho, Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h), Nat.add(40n, tu), lg2, F.k_round40(md, u, rho, hold(level, u, h), tu, kk, lg1)),
      (T.lin(T.Claim{T.V{0n}, T.Plus{T.K{40n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.K{40n}}], [q1, tu], (le, Unit{}), {==}), (F.nz_pushed(b), F.cn_push1(Nat.is_eq(n, 60n), todo, done, n, na, nb, {==}, cn))))))))

def round40(ok: Bool, +q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: F.Pos, +n: Nat, +todo: +List<Nat>,
  +e: {Nat.is_le(1n, level) && F.can3(True{}, b) == ok : Bool}, +le: Le(q, 40n), +fi: FI40(q, c, x, md, u, h, rho, done, na, nb, F.Fd{level, count, b, n, todo})) -> FI40(q, c, x, md, u, h, rho, done, na, nb, F.mfed(ok, 1n, level, 1n, count, b, n, todo)):
  match ok:
    case True{}:
      rel40(q, q, c, x, md, u, h, rho, done, na, nb, level, count, b, n, todo, M.left(Nat.is_le(1n, level), F.can3(True{}, b), e), M.right(Nat.is_le(1n, level), F.can3(True{}, b), e), le, fi)
    case False{}:
      fi

def go40(rounds: Nat, +q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: F.Fd, +le: Le(q, 40n), +fi: FI40(q, c, x, md, u, h, rho, done, na, nb, f)) -> FI40(q, c, x, md, u, h, rho, done, na, nb, F.mfill.go(rounds, 1n, True{}, 1n, f)):
  match rounds:
    case 0n:
      fi
    case 1n+p:
      match f:
        case F.Fd{+level, +count, +b, +n, +todo}:
          go40(p, q, c, x, md, u, h, rho, done, na, nb, F.mfed(Nat.is_le(1n, level) && F.can3(True{}, b), 1n, level, 1n, count, b, n, todo), le, round40(Nat.is_le(1n, level) && F.can3(True{}, b), q, c, x, md, u, h, rho, done, na, nb, level, count, b, n, todo, {==}, le, fi))

# With no item at hand the next one is not due yet.
def k_wait40(level: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +tu: Nat, +none: M.No(Nat.is_le(1n, level)), +low: Low(level, u, h), +k: F.K40(md, u, rho, hold(level, u, h), tu), +md1: Le(1n, md)) -> Le(1n, tu):
  match level:
    case 0n:
      F.k_pos40(md, u, rho, h, tu, k, low, md1)
    case 1n+(+l):
      Empty.absurd(Le(1n, tu), F.yes_no(Nat.is_le(1n, 1n+l), A.zero_le(l), none))

# The first round: either an item goes in, or there is none at hand.
def first40(ok: Bool, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: F.Pos, +n: Nat, +todo: +List<Nat>,
  +e: {Nat.is_le(1n, level) && F.can3(True{}, b) == ok : Bool}, +free: M.Yes(F.can3(True{}, b)), +low: Low(level, u, h), +md1: Le(1n, md), +fi: FI40(0n, c, x, md, u, h, rho, done, na, nb, F.Fd{level, count, b, n, todo})) -> FI40(1n, c, x, md, u, h, rho, done, na, nb, F.mfed(ok, 1n, level, 1n, count, b, n, todo)):
  match ok:
    case True{}:
      rel40(0n, 1n, c, x, md, u, h, rho, done, na, nb, level, count, b, n, todo, M.left(Nat.is_le(1n, level), F.can3(True{}, b), e), M.right(Nat.is_le(1n, level), F.can3(True{}, b), e), {==}, fi)
    case False{}:
      (+tu, +r0) = fi
      (+dl, +r1) = r0
      (+sch, +r2) = r1
      (+l29, +r3) = r2
      (+kk, +r4) = r3
      (+ql, +r5) = r4
      (+nz, +cn) = r5
      (tu, (dl, (sch, (l29, (kk, (k_wait40(level, md, u, h, rho, tu, F.and_no(Nat.is_le(1n, level), F.can3(True{}, b), e, free), low, kk, md1), (nz, cn)))))))

def fi_fo40(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: F.Fd, +fi: FI40(1n, c, x, md, u, h, rho, done, na, nb, f)) -> FO40(c, x, md, u, h, rho, done, na, nb, f):
  match f:
    case F.Fd{+level, +count, +b, +n, +todo}:
      (+tu, +r0) = fi
      (+dl, +r1) = r0
      (+sch, +r2) = r1
      (+l29, +r3) = r2
      (+kk, +r4) = r3
      (+ql, +r5) = r4
      (+nz, +cn) = r5
      (tu, (dl, (sch, (kk, (ql, (nz, cn))))))

def cap40(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: F.Fd, +rho2: Le(rho, Nat.add(md, md)), +fo: FO40(c, x, md, u, h, rho, done, na, nb, f)) -> FO40(c, x, md, u, h, rho, done, na, nb, F.mcap(1n, f)):
  match f:
    case F.Fd{+level, +count, +b, +n, +todo}:
      (+tu, +r0) = fo
      (+dl, +r1) = r0
      (+sch, +r2) = r1
      (+kk, +r3) = r2
      (+ql, +r4) = r3
      (+nz, +cn) = r4
      +k2 = {(%Equal.sym(Nat, Nat.min(level, 5n), F.pk(Nat.is_le(level, 5n), level, 5n), F.min_eq(level, 5n)) : F.K40(md, u, rho, hold(_, u, h), tu);
        k_cut40(Nat.is_le(level, 5n), md, u, rho, level, h, tu, kk, rho2)) : F.K40(md, u, rho, hold(Nat.min(level, 5n), u, h), tu)}
      (tu, (dl, (sch, (k2, (ql, (nz, cn))))))

def k_tick40(+md: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat, +rc: Nat, +kd: Nat, +level: Nat, +tu: Nat, +kk: F.K40(md, 1n+gp, rc, hold(level, 1n+gp, g), tu), +sup: Le(Nat.mul(kd, 1n+gp), Nat.mul(40n, Nat.mul(md, gn)))) ->
    F.K40(md, 1n+gp, Nat.add(rc, kd), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu):
  k_more40(md, 1n+gp, Nat.add(rc, kd), Nat.add(gn, hold(level, 1n+gp, g)), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu, grows(came, level, gn, gp, g),
    F.k_supply40(md, 1n+gp, rc, kd, gn, hold(level, 1n+gp, g), tu, kk, sup))

# An open entrance with room: the items go in.
def feed_open40(+c: Nat, +x: Nat, +tu: Nat, +b: F.Pos, +dl: F.Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +level: Nat, +opn: T.Below(M.gap(), lo),
  +sch: F.Sch40(c, x, 0n, 0n, tu, b, dl), +lof: F.LoF(b, dl, lo), +kk: F.K40(md, u, rho, hold(level, u, h), tu), +nz: F.Nz(b, n), +cn: F.Cn(todo, done, n, na, nb),
  +low: Low(level, u, h), +md1: Le(1n, md), +rho2: Le(rho, Nat.add(md, md)), +free: M.Yes(F.can3(True{}, b))) ->
    FO40(c, x, md, u, h, rho, done, na, nb, F.mcap(1n, F.mfill.go(5n, 1n, True{}, 1n, F.mfed(Nat.is_le(1n, level) && F.can3(True{}, b), 1n, level, 1n, 0n, b, n, todo)))):
  +rp = {F.repick40(c, x, tu, b, dl, lo, sch, lof, opn) : M.Both(F.Sch40(c, x, 0n, 0n, tu, b, F.cut(dl)), F.Last29(F.cut(dl)))}
  +rp1 = {T.first(F.Sch40(c, x, 0n, 0n, tu, b, F.cut(dl)), F.Last29(F.cut(dl)), rp) : F.Sch40(c, x, 0n, 0n, tu, b, F.cut(dl))}
  +rp2 = {T.second(F.Sch40(c, x, 0n, 0n, tu, b, F.cut(dl)), F.Last29(F.cut(dl)), rp) : F.Last29(F.cut(dl))}
  cap40(c, x, md, u, h, rho, done, na, nb, F.mfill.go(5n, 1n, True{}, 1n, F.mfed(Nat.is_le(1n, level) && F.can3(True{}, b), 1n, level, 1n, 0n, b, n, todo)), rho2,
    fi_fo40(c, x, md, u, h, rho, done, na, nb, F.mfill.go(5n, 1n, True{}, 1n, F.mfed(Nat.is_le(1n, level) && F.can3(True{}, b), 1n, level, 1n, 0n, b, n, todo)),
      go40(5n, 1n, c, x, md, u, h, rho, done, na, nb, F.mfed(Nat.is_le(1n, level) && F.can3(True{}, b), 1n, level, 1n, 0n, b, n, todo), {==},
        first40(Nat.is_le(1n, level) && F.can3(True{}, b), c, x, md, u, h, rho, done, na, nb, level, 0n, b, n, todo, {==}, free, low, md1,
          (tu, (F.cut(dl), (rp1, (rp2, (kk, (A.zero_le(tu), (nz, cn))))))))))) 

def feedt40(open: Bool, +c: Nat, +x: Nat, +tu: Nat, +b: F.Pos, +dl: F.Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat, +rc: Nat, +kd: Nat, +level: Nat,
  +eo: {U32.is_le(M.gap(), lo) == open : Bool},
  +sch: F.Sch40(c, x, 0n, 0n, tu, b, dl), +lof: F.LoF(b, dl, lo), +kt: F.K40(md, 1n+gp, Nat.add(rc, kd), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu), +nz: F.Nz(b, n), +cn: F.Cn(todo, done, n, na, nb),
  +low: Low(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), +md1: Le(1n, md), +rho2: Le(Nat.add(rc, kd), Nat.add(md, md))) ->
    FO40(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.mfill(1n, open, M.ones(came), 1n, level, b, n, todo)):
  match open:
    case False{}:
      %Equal.sym(F.Fd, F.mfill.go(6n, 1n, False{}, 1n, F.Fd{Nat.add(M.ones(came), level), 0n, b, n, todo}), F.Fd{Nat.add(M.ones(came), level), 0n, b, n, todo}, F.go_shut(6n, 1n, False{}, 1n, Nat.add(M.ones(came), level), 0n, b, n, todo, {==})) : FO40(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.mcap(1n, _))
      cap40(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.Fd{Nat.add(M.ones(came), level), 0n, b, n, todo}, rho2, (F.one_up(tu), (dl, (F.shut40(tu, c, x, b, dl, lo, sch, lof, eo), (F.k_up40(md, 1n+gp, Nat.add(rc, kd), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu, kt), (F.one_up_pos(tu), (nz, cn)))))))
    case True{}:
      match b:
        case F.P0{}:
          feed_open40(c, x, tu, F.P0{}, dl, lo, n, todo, done, na, nb, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), Nat.add(M.ones(came), level), eo, sch, lof, kt, nz, cn, low, md1, rho2, {==})
        case F.P1{+p}:
          feed_open40(c, x, tu, F.P1{p}, dl, lo, n, todo, done, na, nb, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), Nat.add(M.ones(came), level), eo, sch, lof, kt, nz, cn, low, md1, rho2, {==})
        case F.P2{+p, +q}:
          feed_open40(c, x, tu, F.P2{p, q}, dl, lo, n, todo, done, na, nb, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), Nat.add(M.ones(came), level), eo, sch, lof, kt, nz, cn, low, md1, rho2, {==})
        case F.P3{+p, +q, +r}:
          %Equal.sym(F.Fd, F.mfill.go(6n, 1n, True{}, 1n, F.Fd{Nat.add(M.ones(came), level), 0n, F.P3{p, q, r}, n, todo}), F.Fd{Nat.add(M.ones(came), level), 0n, F.P3{p, q, r}, n, todo}, F.go_shut(6n, 1n, True{}, 1n, Nat.add(M.ones(came), level), 0n, F.P3{p, q, r}, n, todo, {==})) : FO40(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.mcap(1n, _))
          cap40(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.Fd{Nat.add(M.ones(came), level), 0n, F.P3{p, q, r}, n, todo}, rho2, (F.one_up(tu), (dl, (F.full40(tu, c, x, p, q, r, dl, sch), (F.k_up40(md, 1n+gp, Nat.add(rc, kd), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu, kt), (F.one_up_pos(tu), (nz, cn)))))))

# The feed of belt 1 with an item or none: the schedule holds after it, with the demand of this tick added to the clock.
def feed40(open: Bool, +c: Nat, +x: Nat, +tu: Nat, +b: F.Pos, +dl: F.Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat, +rc: Nat, +kd: Nat, +level: Nat,
  +eo: {U32.is_le(M.gap(), lo) == open : Bool},
  +sch: F.Sch40(c, x, 0n, 0n, tu, b, dl), +lof: F.LoF(b, dl, lo), +kk: F.K40(md, 1n+gp, rc, hold(level, 1n+gp, g), tu), +nz: F.Nz(b, n), +cn: F.Cn(todo, done, n, na, nb),
  +sup: Le(Nat.mul(kd, 1n+gp), Nat.mul(40n, Nat.mul(md, gn))), +low: Low(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), +md1: Le(1n, md), +rho2: Le(Nat.add(rc, kd), Nat.add(md, md))) ->
    FO40(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.mfill(1n, open, M.ones(came), 1n, level, b, n, todo)):
  feedt40(open, c, x, tu, b, dl, lo, n, todo, done, na, nb, md, gn, gp, came, g, rc, kd, level, eo, sch, lof, k_tick40(md, gn, gp, came, g, rc, kd, level, tu, kk, sup), nz, cn, low, md1, rho2)
# ---- The feed of belt 2 (period 20) ----

# More hold is as good.
def k_more20(+md: Nat, +u: Nat, +rho: Nat, +a: Nat, +b: Nat, +tu: Nat, +le: Le(a, b), +k: F.K20(md, u, rho, a, tu)) -> F.K20(md, u, rho, b, tu):
  T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{4n}}, T.V{3n}}}, T.Claim{T.Times{20n, T.V{4n}}, T.Times{20n, T.V{2n}}}], [Nat.mul(md, u), Nat.mul(rho, u), Nat.mul(md, b), Nat.mul(Nat.mul(md, u), tu), Nat.mul(md, a)], (k, (A.mul_le_mul_l(20n, Nat.mul(md, a), Nat.mul(md, b), A.mul_le_mul_l(md, a, b, le)), Unit{})), {==})

# Five items cover more than a tick ever needs.
def k_five20(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, +h: Nat, +tu: Nat, +five: Le(5n, level), +rho2: Le(rho, Nat.add(md, md))) -> F.K20(md, u, rho, hold(level, u, h), tu):
  +lv = {A.le_trans(Nat.add(u, u), Nat.mul(5n, u), hold(level, u, h),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.V{0n}}, T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}}}}}, [], [u], Unit{}, {==}),
    A.le_trans(Nat.mul(5n, u), Nat.mul(level, u), hold(level, u, h), A.mul_le_mul_r(5n, level, u, five), A.le_add_r(Nat.mul(level, u), h))) : Le(Nat.add(u, u), hold(level, u, h))}
  T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.V{4n}, T.Plus{T.V{0n}, T.V{0n}}}, T.Claim{T.Times{20n, T.Plus{T.V{0n}, T.V{0n}}}, T.Times{20n, T.V{2n}}}], [Nat.mul(md, u), Nat.mul(rho, u), Nat.mul(md, hold(level, u, h)), Nat.mul(Nat.mul(md, u), tu), Nat.mul(Nat.add(md, md), u)], (A.mul_le_mul_r(rho, Nat.add(md, md), u, rho2), (A.le_of_eq(Nat.mul(Nat.add(md, md), u), Nat.add(Nat.mul(md, u), Nat.mul(md, u)), A.add_mul(md, md, u)), (A.mul_le_mul_l(20n, Nat.add(Nat.mul(md, u), Nat.mul(md, u)), Nat.mul(md, hold(level, u, h)), A.le_trans(Nat.add(Nat.mul(md, u), Nat.mul(md, u)), Nat.mul(md, Nat.add(u, u)), Nat.mul(md, hold(level, u, h)), A.le_of_eq(Nat.add(Nat.mul(md, u), Nat.mul(md, u)), Nat.mul(md, Nat.add(u, u)), Equal.sym(Nat, Nat.mul(md, Nat.add(u, u)), Nat.add(Nat.mul(md, u), Nat.mul(md, u)), A.mul_add(md, u, u))), A.mul_le_mul_l(md, Nat.add(u, u), hold(level, u, h), lv))), Unit{}))), {==})

def k_cut20(c: Bool, +md: Nat, +u: Nat, +rho: Nat, +level: Nat, +h: Nat, +tu: Nat, +k: F.K20(md, u, rho, hold(level, u, h), tu), +rho2: Le(rho, Nat.add(md, md))) ->
    F.K20(md, u, rho, hold(F.pk(c, level, 5n), u, h), tu):
  match c:
    case True{}:
      k
    case False{}:
      k_five20(md, u, rho, 5n, h, tu, {==}, rho2)

# A full inlet owes nothing after the tick.
def own20(c: Bool, +md: Nat, +gn: Nat, +gp: Nat, +rho: Nat, +level: Nat, +tu: Nat, +came: Bool, +g: Nat, +e: {Nat.is_le(5n, level) == c : Bool},
  +k: F.K20(md, 1n+gp, rho, hold(level, 1n+gp, owe(False{}, gn, gp, came, g)), tu), +rho2: Le(rho, Nat.add(md, md))) ->
    F.K20(md, 1n+gp, rho, hold(level, 1n+gp, owe(c, gn, gp, came, g)), tu):
  match c:
    case True{}:
      k_five20(md, 1n+gp, rho, level, 0n, tu, e, rho2)
    case False{}:
      k

# Between the rounds of a feed (tu and dl are picked by the proof).
def FI20(+q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: F.Fd) -> Data:
  match f:
    case F.Fd{+level, +count, +b, +n, +todo}:
      Sigma<&2, &2, Nat, tu => Sigma<&2, &2, F.Dl, dl => M.Both(F.Sch20(c, x, 0n, 0n, tu, b, dl), M.Both(F.Last29(dl), M.Both(F.K20(md, u, rho, hold(level, u, h), tu), M.Both(Le(q, tu), M.Both(F.Nz(b, n), F.Cn(todo, done, na, n, nb))))))>>

# After the feed.
def FO20(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: F.Fd) -> Data:
  match f:
    case F.Fd{+level, +count, +b, +n, +todo}:
      Sigma<&2, &2, Nat, tu => Sigma<&2, &2, F.Dl, dl => M.Both(F.Sch20(c, x, 0n, 0n, tu, b, dl), M.Both(F.K20(md, u, rho, hold(level, u, h), tu), M.Both(Le(1n, tu), M.Both(F.Nz(b, n), F.Cn(todo, done, na, n, nb)))))>>

def rel20(+q0: Nat, +q1: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: F.Pos, +n: Nat, +todo: +List<Nat>,
  +has: M.Yes(Nat.is_le(1n, level)), +room: M.Yes(F.can3(True{}, b)), +le: Le(q1, 20n), +fi: FI20(q0, c, x, md, u, h, rho, done, na, nb, F.Fd{level, count, b, n, todo})) ->
    FI20(q1, c, x, md, u, h, rho, done, na, nb, F.Fd{Nat.sub(level, 1n), 1n+count, F.pushed(b), 0n, M.wake(Nat.is_eq(n, 60n), 2n, todo)}):
  (+tu, +r0) = fi
  (+dl, +r1) = r0
  (+sch, +r2) = r1
  (+l29, +r3) = r2
  (+kk, +r4) = r3
  (+ql, +r5) = r4
  (+nz, +cn) = r5
  +ad = {F.add20(c, x, tu, b, dl, sch, l29, room) : M.Both(F.Sch20(c, x, 0n, 0n, Nat.add(20n, tu), F.pushed(b), F.snoc29(dl)), F.Last29(F.snoc29(dl)))}
  +ad1 = {T.first(F.Sch20(c, x, 0n, 0n, Nat.add(20n, tu), F.pushed(b), F.snoc29(dl)), F.Last29(F.snoc29(dl)), ad) : F.Sch20(c, x, 0n, 0n, Nat.add(20n, tu), F.pushed(b), F.snoc29(dl))}
  +ad2 = {T.second(F.Sch20(c, x, 0n, 0n, Nat.add(20n, tu), F.pushed(b), F.snoc29(dl)), F.Last29(F.snoc29(dl)), ad) : F.Last29(F.snoc29(dl))}
  +lg = {let_go(level, u, h, has) : M.Both(Le(u, hold(level, u, h)), Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h)))}
  +lg1 = {T.first(Le(u, hold(level, u, h)), Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h)), lg) : Le(u, hold(level, u, h))}
  +lg2 = {T.second(Le(u, hold(level, u, h)), Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h)), lg) : Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h))}
  (Nat.add(20n, tu), (F.snoc29(dl), (ad1, (ad2,
    (k_more20(md, u, rho, Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h), Nat.add(20n, tu), lg2, F.k_round20(md, u, rho, hold(level, u, h), tu, kk, lg1)),
      (T.lin(T.Claim{T.V{0n}, T.Plus{T.K{20n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.K{20n}}], [q1, tu], (le, Unit{}), {==}), (F.nz_pushed(b), F.cn_push2(Nat.is_eq(n, 60n), todo, done, n, na, nb, {==}, cn))))))))

def round20(ok: Bool, +q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: F.Pos, +n: Nat, +todo: +List<Nat>,
  +e: {Nat.is_le(1n, level) && F.can3(True{}, b) == ok : Bool}, +le: Le(q, 20n), +fi: FI20(q, c, x, md, u, h, rho, done, na, nb, F.Fd{level, count, b, n, todo})) -> FI20(q, c, x, md, u, h, rho, done, na, nb, F.mfed(ok, 2n, level, 1n, count, b, n, todo)):
  match ok:
    case True{}:
      rel20(q, q, c, x, md, u, h, rho, done, na, nb, level, count, b, n, todo, M.left(Nat.is_le(1n, level), F.can3(True{}, b), e), M.right(Nat.is_le(1n, level), F.can3(True{}, b), e), le, fi)
    case False{}:
      fi

def go20(rounds: Nat, +q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: F.Fd, +le: Le(q, 20n), +fi: FI20(q, c, x, md, u, h, rho, done, na, nb, f)) -> FI20(q, c, x, md, u, h, rho, done, na, nb, F.mfill.go(rounds, 2n, True{}, 1n, f)):
  match rounds:
    case 0n:
      fi
    case 1n+p:
      match f:
        case F.Fd{+level, +count, +b, +n, +todo}:
          go20(p, q, c, x, md, u, h, rho, done, na, nb, F.mfed(Nat.is_le(1n, level) && F.can3(True{}, b), 2n, level, 1n, count, b, n, todo), le, round20(Nat.is_le(1n, level) && F.can3(True{}, b), q, c, x, md, u, h, rho, done, na, nb, level, count, b, n, todo, {==}, le, fi))

# With no item at hand the next one is not due yet.
def k_wait20(level: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +tu: Nat, +none: M.No(Nat.is_le(1n, level)), +low: Low(level, u, h), +k: F.K20(md, u, rho, hold(level, u, h), tu), +md1: Le(1n, md)) -> Le(1n, tu):
  match level:
    case 0n:
      F.k_pos20(md, u, rho, h, tu, k, low, md1)
    case 1n+(+l):
      Empty.absurd(Le(1n, tu), F.yes_no(Nat.is_le(1n, 1n+l), A.zero_le(l), none))

# The first round: either an item goes in, or there is none at hand.
def first20(ok: Bool, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: F.Pos, +n: Nat, +todo: +List<Nat>,
  +e: {Nat.is_le(1n, level) && F.can3(True{}, b) == ok : Bool}, +free: M.Yes(F.can3(True{}, b)), +low: Low(level, u, h), +md1: Le(1n, md), +fi: FI20(0n, c, x, md, u, h, rho, done, na, nb, F.Fd{level, count, b, n, todo})) -> FI20(1n, c, x, md, u, h, rho, done, na, nb, F.mfed(ok, 2n, level, 1n, count, b, n, todo)):
  match ok:
    case True{}:
      rel20(0n, 1n, c, x, md, u, h, rho, done, na, nb, level, count, b, n, todo, M.left(Nat.is_le(1n, level), F.can3(True{}, b), e), M.right(Nat.is_le(1n, level), F.can3(True{}, b), e), {==}, fi)
    case False{}:
      (+tu, +r0) = fi
      (+dl, +r1) = r0
      (+sch, +r2) = r1
      (+l29, +r3) = r2
      (+kk, +r4) = r3
      (+ql, +r5) = r4
      (+nz, +cn) = r5
      (tu, (dl, (sch, (l29, (kk, (k_wait20(level, md, u, h, rho, tu, F.and_no(Nat.is_le(1n, level), F.can3(True{}, b), e, free), low, kk, md1), (nz, cn)))))))

def fi_fo20(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: F.Fd, +fi: FI20(1n, c, x, md, u, h, rho, done, na, nb, f)) -> FO20(c, x, md, u, h, rho, done, na, nb, f):
  match f:
    case F.Fd{+level, +count, +b, +n, +todo}:
      (+tu, +r0) = fi
      (+dl, +r1) = r0
      (+sch, +r2) = r1
      (+l29, +r3) = r2
      (+kk, +r4) = r3
      (+ql, +r5) = r4
      (+nz, +cn) = r5
      (tu, (dl, (sch, (kk, (ql, (nz, cn))))))

def cap20(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: F.Fd, +rho2: Le(rho, Nat.add(md, md)), +fo: FO20(c, x, md, u, h, rho, done, na, nb, f)) -> FO20(c, x, md, u, h, rho, done, na, nb, F.mcap(1n, f)):
  match f:
    case F.Fd{+level, +count, +b, +n, +todo}:
      (+tu, +r0) = fo
      (+dl, +r1) = r0
      (+sch, +r2) = r1
      (+kk, +r3) = r2
      (+ql, +r4) = r3
      (+nz, +cn) = r4
      +k2 = {(%Equal.sym(Nat, Nat.min(level, 5n), F.pk(Nat.is_le(level, 5n), level, 5n), F.min_eq(level, 5n)) : F.K20(md, u, rho, hold(_, u, h), tu);
        k_cut20(Nat.is_le(level, 5n), md, u, rho, level, h, tu, kk, rho2)) : F.K20(md, u, rho, hold(Nat.min(level, 5n), u, h), tu)}
      (tu, (dl, (sch, (k2, (ql, (nz, cn))))))

def k_tick20(+md: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat, +rc: Nat, +kd: Nat, +level: Nat, +tu: Nat, +kk: F.K20(md, 1n+gp, rc, hold(level, 1n+gp, g), tu), +sup: Le(Nat.mul(kd, 1n+gp), Nat.mul(20n, Nat.mul(md, gn)))) ->
    F.K20(md, 1n+gp, Nat.add(rc, kd), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu):
  k_more20(md, 1n+gp, Nat.add(rc, kd), Nat.add(gn, hold(level, 1n+gp, g)), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu, grows(came, level, gn, gp, g),
    F.k_supply20(md, 1n+gp, rc, kd, gn, hold(level, 1n+gp, g), tu, kk, sup))

# An open entrance with room: the items go in.
def feed_open20(+c: Nat, +x: Nat, +tu: Nat, +b: F.Pos, +dl: F.Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +level: Nat, +opn: T.Below(M.gap(), lo),
  +sch: F.Sch20(c, x, 0n, 0n, tu, b, dl), +lof: F.LoF(b, dl, lo), +kk: F.K20(md, u, rho, hold(level, u, h), tu), +nz: F.Nz(b, n), +cn: F.Cn(todo, done, na, n, nb),
  +low: Low(level, u, h), +md1: Le(1n, md), +rho2: Le(rho, Nat.add(md, md)), +free: M.Yes(F.can3(True{}, b))) ->
    FO20(c, x, md, u, h, rho, done, na, nb, F.mcap(1n, F.mfill.go(5n, 2n, True{}, 1n, F.mfed(Nat.is_le(1n, level) && F.can3(True{}, b), 2n, level, 1n, 0n, b, n, todo)))):
  +rp = {F.repick20(c, x, tu, b, dl, lo, sch, lof, opn) : M.Both(F.Sch20(c, x, 0n, 0n, tu, b, F.cut(dl)), F.Last29(F.cut(dl)))}
  +rp1 = {T.first(F.Sch20(c, x, 0n, 0n, tu, b, F.cut(dl)), F.Last29(F.cut(dl)), rp) : F.Sch20(c, x, 0n, 0n, tu, b, F.cut(dl))}
  +rp2 = {T.second(F.Sch20(c, x, 0n, 0n, tu, b, F.cut(dl)), F.Last29(F.cut(dl)), rp) : F.Last29(F.cut(dl))}
  cap20(c, x, md, u, h, rho, done, na, nb, F.mfill.go(5n, 2n, True{}, 1n, F.mfed(Nat.is_le(1n, level) && F.can3(True{}, b), 2n, level, 1n, 0n, b, n, todo)), rho2,
    fi_fo20(c, x, md, u, h, rho, done, na, nb, F.mfill.go(5n, 2n, True{}, 1n, F.mfed(Nat.is_le(1n, level) && F.can3(True{}, b), 2n, level, 1n, 0n, b, n, todo)),
      go20(5n, 1n, c, x, md, u, h, rho, done, na, nb, F.mfed(Nat.is_le(1n, level) && F.can3(True{}, b), 2n, level, 1n, 0n, b, n, todo), {==},
        first20(Nat.is_le(1n, level) && F.can3(True{}, b), c, x, md, u, h, rho, done, na, nb, level, 0n, b, n, todo, {==}, free, low, md1,
          (tu, (F.cut(dl), (rp1, (rp2, (kk, (A.zero_le(tu), (nz, cn))))))))))) 

def feedt20(open: Bool, +c: Nat, +x: Nat, +tu: Nat, +b: F.Pos, +dl: F.Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat, +rc: Nat, +kd: Nat, +level: Nat,
  +eo: {U32.is_le(M.gap(), lo) == open : Bool},
  +sch: F.Sch20(c, x, 0n, 0n, tu, b, dl), +lof: F.LoF(b, dl, lo), +kt: F.K20(md, 1n+gp, Nat.add(rc, kd), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu), +nz: F.Nz(b, n), +cn: F.Cn(todo, done, na, n, nb),
  +low: Low(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), +md1: Le(1n, md), +rho2: Le(Nat.add(rc, kd), Nat.add(md, md))) ->
    FO20(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.mfill(2n, open, M.ones(came), 1n, level, b, n, todo)):
  match open:
    case False{}:
      %Equal.sym(F.Fd, F.mfill.go(6n, 2n, False{}, 1n, F.Fd{Nat.add(M.ones(came), level), 0n, b, n, todo}), F.Fd{Nat.add(M.ones(came), level), 0n, b, n, todo}, F.go_shut(6n, 2n, False{}, 1n, Nat.add(M.ones(came), level), 0n, b, n, todo, {==})) : FO20(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.mcap(1n, _))
      cap20(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.Fd{Nat.add(M.ones(came), level), 0n, b, n, todo}, rho2, (F.one_up(tu), (dl, (F.shut20(tu, c, x, b, dl, lo, sch, lof, eo), (F.k_up20(md, 1n+gp, Nat.add(rc, kd), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu, kt), (F.one_up_pos(tu), (nz, cn)))))))
    case True{}:
      match b:
        case F.P0{}:
          feed_open20(c, x, tu, F.P0{}, dl, lo, n, todo, done, na, nb, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), Nat.add(M.ones(came), level), eo, sch, lof, kt, nz, cn, low, md1, rho2, {==})
        case F.P1{+p}:
          feed_open20(c, x, tu, F.P1{p}, dl, lo, n, todo, done, na, nb, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), Nat.add(M.ones(came), level), eo, sch, lof, kt, nz, cn, low, md1, rho2, {==})
        case F.P2{+p, +q}:
          feed_open20(c, x, tu, F.P2{p, q}, dl, lo, n, todo, done, na, nb, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), Nat.add(M.ones(came), level), eo, sch, lof, kt, nz, cn, low, md1, rho2, {==})
        case F.P3{+p, +q, +r}:
          %Equal.sym(F.Fd, F.mfill.go(6n, 2n, True{}, 1n, F.Fd{Nat.add(M.ones(came), level), 0n, F.P3{p, q, r}, n, todo}), F.Fd{Nat.add(M.ones(came), level), 0n, F.P3{p, q, r}, n, todo}, F.go_shut(6n, 2n, True{}, 1n, Nat.add(M.ones(came), level), 0n, F.P3{p, q, r}, n, todo, {==})) : FO20(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.mcap(1n, _))
          cap20(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.Fd{Nat.add(M.ones(came), level), 0n, F.P3{p, q, r}, n, todo}, rho2, (F.one_up(tu), (dl, (F.full20(tu, c, x, p, q, r, dl, sch), (F.k_up20(md, 1n+gp, Nat.add(rc, kd), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu, kt), (F.one_up_pos(tu), (nz, cn)))))))

# The feed of belt 2 with an item or none: the schedule holds after it, with the demand of this tick added to the clock.
def feed20(open: Bool, +c: Nat, +x: Nat, +tu: Nat, +b: F.Pos, +dl: F.Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat, +rc: Nat, +kd: Nat, +level: Nat,
  +eo: {U32.is_le(M.gap(), lo) == open : Bool},
  +sch: F.Sch20(c, x, 0n, 0n, tu, b, dl), +lof: F.LoF(b, dl, lo), +kk: F.K20(md, 1n+gp, rc, hold(level, 1n+gp, g), tu), +nz: F.Nz(b, n), +cn: F.Cn(todo, done, na, n, nb),
  +sup: Le(Nat.mul(kd, 1n+gp), Nat.mul(20n, Nat.mul(md, gn))), +low: Low(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), +md1: Le(1n, md), +rho2: Le(Nat.add(rc, kd), Nat.add(md, md))) ->
    FO20(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, F.mfill(2n, open, M.ones(came), 1n, level, b, n, todo)):
  feedt20(open, c, x, tu, b, dl, lo, n, todo, done, na, nb, md, gn, gp, came, g, rc, kd, level, eo, sch, lof, k_tick20(md, gn, gp, came, g, rc, kd, level, tu, kk, sup), nz, cn, low, md1, rho2)

# ---- The invariant ----
# That of FourRuns, with g1 and g2 owed by the inlets.

def IN(+t: M.Timing, +md: Nat, +u1: Nat, +u2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +a: Nat, +s: Nat, +pr: U32, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +order: +List<Nat>, +l1: Nat, +l2: Nat, +warm: Bool) -> Data:
  M.Both(F.Sch40(Nat.add(cc, sg), a, 0n, 0n, t1, b1, dl1), M.Both(F.LoF(b1, dl1, lo1), M.Both(F.Nz(b1, n1), M.Both(F.K40(md, u1, rc, hold(l1, u1, g1), t1), M.Both(F.Sch20(Nat.add(cc, sg), s, 0n, 0n, t2, b2, dl2), M.Both(F.LoF(b2, dl2, lo2), M.Both(F.Nz(b2, n2), M.Both(F.K20(md, u2, rc, hold(l2, u2, g2), t2), M.Both(F.Out3(b3, d3, lo3, cc, 0n, 0n), M.Both(F.Nz(b3, n3), M.Both(F.Clk(t, cc, pr), M.Both(Le(1n+rc, md), M.Both(F.Warm(warm, sg), F.Cn(order, Nil{}, n1, n2, n3))))))))))))))

def IZ(+t: M.Timing, +md: Nat, +u1: Nat, +u2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, z: F.Z, fault: Bool, +order: +List<Nat>, +l1: Nat, +l2: Nat, +warm: Bool) -> Data:
  match z:
    case F.Z{+a, +s, m, +pr, tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, n5, n6}:
      match m:
        case 0n:
          match fault:
            case False{}:
              Sigma<&2, &2, Nat, t1 => Sigma<&2, &2, Nat, t2 => Sigma<&2, &2, F.Dl, dl1 => Sigma<&2, &2, F.Dl, dl2 => Sigma<&2, &2, Nat, d3 => IN(t, md, u1, u2, g1, g2, cc, sg, rc, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, order, l1, l2, warm)>>>>>
            case True{}:
              Empty
        case 1n+k:
          Empty

# The invariant between two ticks: cc steps of the craft left, sg the allowance, rc the demand clock.
def Inv(+t: M.Timing, +md: Nat, +u1: Nat, +u2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, u: F.U) -> Data:
  match u:
    case F.U{+z, +order, +l1, +l2, clock, +warm, +fault}:
      IZ(t, md, u1, u2, g1, g2, cc, sg, rc, z, fault, order, l1, l2, warm)

def l1_of(u: F.U) -> Nat:
  match u:
    case F.U{z, order, l1, l2, clock, warm, fault}:
      l1

def l2_of(u: F.U) -> Nat:
  match u:
    case F.U{z, order, l1, l2, clock, warm, fault}:
      l2

# After a tick: as in FourRuns, and what the inlets owe is counted on.
def Post(+t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +c1: Bool, +c2: Bool, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: F.U, k: F.Tk) -> Data:
  match k:
    case F.Tk{+v, +sold, coal, sand}:
      Sigma<&2, &2, Nat, cc2 => Sigma<&2, &2, Nat, sg2 => Sigma<&2, &2, Nat, rc2 => M.Both(Inv(t, md, 1n+gp1, 1n+gp2, owe(Nat.is_le(5n, l1_of(v)), gn1, gp1, c1, g1), owe(Nat.is_le(5n, l2_of(v)), gn2, gp2, c2, g2), cc2, sg2, rc2, v),
        M.Both(Le(Nat.add(Nat.add(kd, rc), Nat.mul(md, sg2)), Nat.add(Nat.add(Nat.mul(md, F.mw(t, ks, rb(c1), rb(c2), u, v)), Nat.mul(md, sg)), rc2)),
          F.SlT(t, F.mw(t, ks, rb(c1), rb(c2), u, v), F.usz(u), F.usz(v), cc, cc2, M.deliver(F.fault_of(v), sold))))>>>

# ---- One tick ----
# keep4 to keep are those of FourRuns, with the new clause for the supply.

def keep4(+t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +c1: Bool, +c2: Bool, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +order: +List<Nat>, +l1: Nat, +l2: Nat, +clock: Nat, +warm: Bool, +lv1: Nat, +lv2: Nat, +ct1: Nat, +ct2: Nat, +t1a: Nat, +t2a: Nat, +ae: Nat, +se: Nat, +pre: U32, +tne: Nat, +b1e: F.Pos, +lo1e: U32, +n1e: Nat, +b2e: F.Pos, +lo2e: U32, +n2e: Nat, +b3e: F.Pos, +lo3e: U32, +n3e: Nat, +n5e: Nat, +n6e: Nat, +done: +List<Nat>, +sold: Nat, +cc2: Nat, +sg2: Nat, +t1e: Nat, +t2e: Nat, +dl1e: F.Dl, +dl2e: F.Dl, +d3e: Nat, +cn: F.Cn(Nil{}, done, n1e, n2e, n3e), +jn: F.JN(t, Nat.is_le(md, Nat.add(rc, kd)), pr, sg, cc, t1a, t2a, F.sz(b3), 1n, F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), cc2, sg2, t1e, t2e, dl1e, dl2e, d3e, ae, se, pre, b1e, lo1e, n1e, b2e, lo2e, n2e, b3e, lo3e, n3e, done, Nil{}, sold), +kk1a: F.K40(md, 1n+gp1, Nat.add(rc, kd), hold(lv1, 1n+gp1, owe(False{}, gn1, gp1, c1, g1)), t1a), +kk2a: F.K20(md, 1n+gp2, Nat.add(rc, kd), hold(lv2, 1n+gp2, owe(False{}, gn2, gp2, c2, g2)), t2a), +rl: Le(1n+rc, md), +kdmd: Le(kd, md)) ->
    Post(t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, F.U{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, False{}}, F.Tk{F.U{F.Z{ae, se, 0n, pre, tne, b1e, lo1e, n1e, b2e, lo2e, n2e, b3e, lo3e, n3e, n5e, n6e}, List.reverse.go(&2, Nat, done, Nil{}), lv1, lv2, B.later(clock), True{}, False{}}, sold, ct1, ct2}):
  (+s1, +jr0) = jn
  (+l1, +jr1) = jr0
  (+z1, +jr2) = jr1
  (+s2, +jr3) = jr2
  (+l2, +jr4) = jr3
  (+z2, +jr5) = jr4
  (+o3, +jr6) = jr5
  (+z3, +jr7) = jr6
  (+ck, +jr8) = jr7
  (+sr, +jr9) = jr8
  (+sr1, +x0) = sr
  (+sr2, +sr3) = x0
  (+sl, +cn) = jr9
  +vp1 = {F.vb_pos(b1e, F.cf(~F.at1, done), n1e, z1, F.cn_vk1(F.cf(~F.at0, Nil{}), F.cf(~F.at1, Nil{}), F.cf(~F.at2, Nil{}), F.cf(~F.at3, Nil{}), F.cf(~F.big, Nil{}), F.cf(~F.any, Nil{}), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1e), F.zz(n2e), F.zz(n3e), cn)) : F.VP(b1e, F.cf(~F.at1, done))}
  +vp2 = {F.vb_pos(b2e, F.cf(~F.at2, done), n2e, z2, F.cn_vk2(F.cf(~F.at0, Nil{}), F.cf(~F.at1, Nil{}), F.cf(~F.at2, Nil{}), F.cf(~F.at3, Nil{}), F.cf(~F.big, Nil{}), F.cf(~F.any, Nil{}), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1e), F.zz(n2e), F.zz(n3e), cn)) : F.VP(b2e, F.cf(~F.at2, done))}
  +vp3 = {F.vb_pos(b3e, F.cf(~F.at3, done), n3e, z3, F.cn_vk3(F.cf(~F.at0, Nil{}), F.cf(~F.at1, Nil{}), F.cf(~F.at2, Nil{}), F.cf(~F.at3, Nil{}), F.cf(~F.big, Nil{}), F.cf(~F.any, Nil{}), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1e), F.zz(n2e), F.zz(n3e), cn)) : F.VP(b3e, F.cf(~F.at3, done))}
  (cc2, (sg2, (F.rn(Nat.is_le(md, Nat.add(rc, kd)), md, Nat.add(rc, kd)), ((t1e, (t2e, (dl1e, (dl2e, (d3e, (F.end_sch40(b1e, dl1e, Nat.add(cc2, sg2), ae, F.cf(~F.at1, done), t1e, vp1, s1), (F.end_lo40(F.cf(~F.at1, done), b1e, dl1e, Nat.add(cc2, sg2), ae, t1e, lo1e, vp1, s1, l1), (z1, (F.k_dem40(Nat.is_le(md, Nat.add(rc, kd)), md, 1n+gp1, Nat.add(rc, kd), hold(lv1, 1n+gp1, owe(Nat.is_le(5n, lv1), gn1, gp1, c1, g1)), t1a, t1e, {==}, own40(Nat.is_le(5n, lv1), md, gn1, gp1, Nat.add(rc, kd), lv1, t1a, c1, g1, {==}, kk1a, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [rc, kd, md], (rl, (kdmd, Unit{})), {==})), sr2), (F.end_sch20(b2e, dl2e, Nat.add(cc2, sg2), se, F.cf(~F.at2, done), t2e, vp2, s2), (F.end_lo20(F.cf(~F.at2, done), b2e, dl2e, Nat.add(cc2, sg2), se, t2e, lo2e, vp2, s2, l2), (z2, (F.k_dem20(Nat.is_le(md, Nat.add(rc, kd)), md, 1n+gp2, Nat.add(rc, kd), hold(lv2, 1n+gp2, owe(Nat.is_le(5n, lv2), gn2, gp2, c2, g2)), t2a, t2e, {==}, own20(Nat.is_le(5n, lv2), md, gn2, gp2, Nat.add(rc, kd), lv2, t2a, c2, g2, {==}, kk2a, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [rc, kd, md], (rl, (kdmd, Unit{})), {==})), sr3), (F.o3_end(b3e, d3e, lo3e, cc2, F.cf(~F.at3, done), vp3, o3), (z3, (ck, (F.rn_lt(Nat.is_le(md, Nat.add(rc, kd)), md, Nat.add(rc, kd), {==}, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.Plus{T.V{2n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [rc, kd, md], (rl, (kdmd, Unit{})), {==})), (Unit{}, F.cn_end(done, n1e, n2e, n3e, cn))))))))))))))))))),
    (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, [T.Claim{T.Plus{T.V{6n}, T.V{2n}}, T.Plus{T.V{7n}, T.V{4n}}}, T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.Plus{T.V{5n}, T.V{6n}}}, T.Claim{T.V{7n}, T.V{3n}}], [kd, rc, Nat.mul(md, sg2), Nat.mul(md, Nat.add(M.ones(U32.is_eq(pre, T.pace(t, pr))), 0n)), Nat.mul(md, sg), F.rn(Nat.is_le(md, Nat.add(rc, kd)), md, Nat.add(rc, kd)), Nat.mul(md, M.ones(Nat.is_le(md, Nat.add(rc, kd)))), Nat.mul(md, M.ones(U32.is_eq(pre, T.pace(t, pr))))], (F.mul_le_sum(md, M.ones(Nat.is_le(md, Nat.add(rc, kd))), sg2, M.ones(U32.is_eq(pre, T.pace(t, pr))), sg, sr1), (F.rn_ge(Nat.is_le(md, Nat.add(rc, kd)), md, Nat.add(rc, kd), {==}), (A.mul_le_mul_l(md, M.ones(U32.is_eq(pre, T.pace(t, pr))), Nat.add(M.ones(U32.is_eq(pre, T.pace(t, pr))), 0n), T.lin(T.Claim{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, [], [M.ones(U32.is_eq(pre, T.pace(t, pr)))], Unit{}, {==})), Unit{}))), {==}), F.slt_of(t, F.sz(b3), cc, pr, sold, F.sz(b3e), cc2, pre, sl))))))

def keep3(st: F.St, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +c1: Bool, +c2: Bool, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +order: +List<Nat>, +l1: Nat, +l2: Nat, +clock: Nat, +warm: Bool, +lv1: Nat, +lv2: Nat, +ct1: Nat, +ct2: Nat, +t1a: Nat, +t2a: Nat, +je: F.JE(t, Nat.is_le(md, Nat.add(rc, kd)), pr, sg, cc, t1a, t2a, F.sz(b3), st), +kk1a: F.K40(md, 1n+gp1, Nat.add(rc, kd), hold(lv1, 1n+gp1, owe(False{}, gn1, gp1, c1, g1)), t1a), +kk2a: F.K20(md, 1n+gp2, Nat.add(rc, kd), hold(lv2, 1n+gp2, owe(False{}, gn2, gp2, c2, g2)), t2a), +rl: Le(1n+rc, md), +kdmd: Le(kd, md)) -> Post(t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, F.U{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, False{}}, F.mt3(st, lv1, lv2, ct1, ct2, B.later(clock), False{})):
  match st:
    case F.St{z, +done, todo, +sold, lost}:
      match z:
        case F.Z{+ae, +se, m, +pre, +tne, +b1e, +lo1e, +n1e, +b2e, +lo2e, +n2e, +b3e, +lo3e, +n3e, +n5e, +n6e}:
          match m:
            case 0n:
              match todo:
                case Nil{}:
                  match lost:
                    case False{}:
                  (+cc2, +w0) = je
                  (+sg2, +w1) = w0
                  (+t1e, +w2) = w1
                  (+t2e, +w3) = w2
                  (+dl1e, +w4) = w3
                  (+dl2e, +w5) = w4
                  (+d3e, +w6) = w5
                      +cn = {F.jn_cn(t, Nat.is_le(md, Nat.add(rc, kd)), pr, sg, cc, t1a, t2a, F.sz(b3), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), cc2, sg2, t1e, t2e, dl1e, dl2e, d3e, ae, se, pre, b1e, lo1e, n1e, b2e, lo2e, n2e, b3e, lo3e, n3e, done, Nil{}, sold, w6) : F.Cn(Nil{}, done, n1e, n2e, n3e)}
                      +evs = {A.le_antisym(F.cf(~F.at0, done), 1n, F.cn_e0a(F.cf(~F.at0, Nil{}), F.cf(~F.at1, Nil{}), F.cf(~F.at2, Nil{}), F.cf(~F.at3, Nil{}), F.cf(~F.big, Nil{}), F.cf(~F.any, Nil{}), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1e), F.zz(n2e), F.zz(n3e), cn), F.cn_e0b(F.cf(~F.at0, Nil{}), F.cf(~F.at1, Nil{}), F.cf(~F.at2, Nil{}), F.cf(~F.at3, Nil{}), F.cf(~F.big, Nil{}), F.cf(~F.any, Nil{}), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1e), F.zz(n2e), F.zz(n3e), cn)) : {F.cf(~F.at0, done) == 1n : Nat}}
                      keep4(t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, a, s, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, order, l1, l2, clock, warm, lv1, lv2, ct1, ct2, t1a, t2a, ae, se, pre, tne, b1e, lo1e, n1e, b2e, lo2e, n2e, b3e, lo3e, n3e, n5e, n6e, done, sold, cc2, sg2, t1e, t2e, dl1e, dl2e, d3e, cn,
                        F.jn_to_vs(F.cf(~F.at0, done), 1n, t, Nat.is_le(md, Nat.add(rc, kd)), pr, sg, cc, t1a, t2a, F.sz(b3), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), cc2, sg2, t1e, t2e, dl1e, dl2e, d3e, ae, se, pre, b1e, lo1e, n1e, b2e, lo2e, n2e, b3e, lo3e, n3e, done, Nil{}, sold, evs, w6), kk1a, kk2a, rl, kdmd)
                    case True{}:
                      Empty.absurd(Post(t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, F.U{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, False{}}, F.mt3(F.St{F.Z{ae, se, 0n, pre, tne, b1e, lo1e, n1e, b2e, lo2e, n2e, b3e, lo3e, n3e, n5e, n6e}, done, Nil{}, sold, True{}}, lv1, lv2, ct1, ct2, B.later(clock), False{})), je)
                case Con{+i, +r}:
                  Empty.absurd(Post(t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, F.U{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, False{}}, F.mt3(F.St{F.Z{ae, se, 0n, pre, tne, b1e, lo1e, n1e, b2e, lo2e, n2e, b3e, lo3e, n3e, n5e, n6e}, done, Con{i, r}, sold, lost}, lv1, lv2, ct1, ct2, B.later(clock), False{})), je)
            case 1n+(+mm):
              match todo:
                case Nil{}:
                  match lost:
                    case False{}:
                      Empty.absurd(Post(t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, F.U{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, False{}}, F.mt3(F.St{F.Z{ae, se, 1n+mm, pre, tne, b1e, lo1e, n1e, b2e, lo2e, n2e, b3e, lo3e, n3e, n5e, n6e}, done, Nil{}, sold, False{}}, lv1, lv2, ct1, ct2, B.later(clock), False{})), je)
                    case True{}:
                      Empty.absurd(Post(t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, F.U{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, False{}}, F.mt3(F.St{F.Z{ae, se, 1n+mm, pre, tne, b1e, lo1e, n1e, b2e, lo2e, n2e, b3e, lo3e, n3e, n5e, n6e}, done, Nil{}, sold, True{}}, lv1, lv2, ct1, ct2, B.later(clock), False{})), je)
                case Con{+i, +r}:
                  Empty.absurd(Post(t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, F.U{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, False{}}, F.mt3(F.St{F.Z{ae, se, 1n+mm, pre, tne, b1e, lo1e, n1e, b2e, lo2e, n2e, b3e, lo3e, n3e, n5e, n6e}, done, Con{i, r}, sold, lost}, lv1, lv2, ct1, ct2, B.later(clock), False{})), je)

def keep2(f2: F.Fd, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +c1: Bool, +c2: Bool, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +order: +List<Nat>, +l1: Nat, +l2: Nat, +clock: Nat, +warm: Bool, +lv1: Nat, +ct1: Nat, +b1n: F.Pos, +n1n: Nat, +t1a: Nat, +dl1a: F.Dl, +fo2: FO20(Nat.add(cc, sg), s, md, 1n+gp2, owe(False{}, gn2, gp2, c2, g2), Nat.add(rc, kd), Nil{}, n1n, n3, f2), +lp2: F.LoPf(f2, lo2),
  +s1a: F.Sch40(Nat.add(cc, sg), a, 0n, 0n, t1a, b1n, dl1a), +kk1a: F.K40(md, 1n+gp1, Nat.add(rc, kd), hold(lv1, 1n+gp1, owe(False{}, gn1, gp1, c1, g1)), t1a), +q1a: Le(1n, t1a), +z1a: F.Nz(b1n, n1n), +lp1: F.LoP(b1n, lo1), +d3: Nat, +o3: F.Out3(b3, d3, lo3, cc, 0n, 0n), +z3: F.Nz(b3, n3), +ck: F.Clk(t, cc, pr), +rl: Le(1n+rc, md), +wm: F.Warm(warm, sg), +h3: M.Yes(F.has3(ks)), +sup1: Le(Nat.mul(kd, 1n+gp1), Nat.mul(40n, Nat.mul(md, gn1))), +sup2: Le(Nat.mul(kd, 1n+gp2), Nat.mul(20n, Nat.mul(md, gn2))), +md1: Le(1n, md), +kdmd: Le(kd, md)) ->
    Post(t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, F.U{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, False{}}, F.mt2(f2, lv1, ct1, a, s, 0n, pr, tn, b1n, lo1, n1n, lo2, b3, lo3, n3, n5, n6, ks, F.gain_of(t), F.full_of(t), B.tick_of(B.later(clock), warm), B.later(clock), False{})):
  match f2:
    case F.Fd{+lv2, +ct2, +b2n, +n2n, +todo2}:
      (+t2a, +w0) = fo2
      (+dl2a, +w1) = w0
      (+s2a, +y0) = w1
      (+kk2a, +y1) = y0
      (+q2a, +y2) = y1
      (+z2a, +cn2) = y2
      keep3(F.mrun(32n, ks, F.gain_of(t), F.full_of(t), B.tick_of(B.later(clock), warm), F.St{F.Z{a, s, 0n, pr, tn, b1n, lo1, n1n, b2n, lo2, n2n, b3, lo3, n3, n5, n6}, Nil{}, todo2, 0n, False{}}), t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, a, s, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, order, l1, l2, clock, warm, lv1, lv2, ct1, ct2, t1a, t2a,
        F.run_keeps(32n, F.St{F.Z{a, s, 0n, pr, tn, b1n, lo1, n1n, b2n, lo2, n2n, b3, lo3, n3, n5, n6}, Nil{}, todo2, 0n, False{}}, t, Nat.is_le(md, Nat.add(rc, kd)), pr, sg, cc, t1a, t2a, F.sz(b3), ks, B.tick_of(B.later(clock), warm), h3, F.cold_of(warm, sg, wm), q1a, q2a, (F.cn_mu(F.cf(~F.at0, todo2), F.cf(~F.at1, todo2), F.cf(~F.at2, todo2), F.cf(~F.at3, todo2), F.cf(~F.big, todo2), F.cf(~F.any, todo2), F.cf(~F.at0, Nil{}), F.cf(~F.at1, Nil{}), F.cf(~F.at2, Nil{}), F.cf(~F.at3, Nil{}), F.cf(~F.big, Nil{}), F.cf(~F.any, Nil{}), F.zz(n1n), F.zz(n2n), F.zz(n3), cn2), (cc, (sg, (t1a, (t2a, (dl1a, (dl2a, (d3, (s1a, (lp1, (z1a, (s2a, (lp2, (z2a, (o3, (z3, (ck, (({==}, (A.le_refl(sg), (A.le_refl(sg), (A.le_refl(cc), (A.le_refl(t1a), A.le_refl(t2a)))))), (F.sl0(t, F.sz(b3), cc, pr), cn2)))))))))))))))))))),
        kk1a, kk2a, rl, kdmd)

def keep1(f1: F.Fd, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +c1: Bool, +c2: Bool, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +order: +List<Nat>, +l1: Nat, +l2: Nat, +clock: Nat, +warm: Bool, +fo1: FO40(Nat.add(cc, sg), a, md, 1n+gp1, owe(False{}, gn1, gp1, c1, g1), Nat.add(rc, kd), Nil{}, n2, n3, f1), +lp1: F.LoPf(f1, lo1),
  +t2: Nat, +dl2: F.Dl, +s2: F.Sch20(Nat.add(cc, sg), s, 0n, 0n, t2, b2, dl2), +lf2: F.LoF(b2, dl2, lo2), +z2: F.Nz(b2, n2), +kk2: F.K20(md, 1n+gp2, rc, hold(l2, 1n+gp2, g2), t2), +w1: Low(Nat.add(M.ones(c1), l1), 1n+gp1, owe(False{}, gn1, gp1, c1, g1)), +w2: Low(Nat.add(M.ones(c2), l2), 1n+gp2, owe(False{}, gn2, gp2, c2, g2)), +d3: Nat, +o3: F.Out3(b3, d3, lo3, cc, 0n, 0n), +z3: F.Nz(b3, n3), +ck: F.Clk(t, cc, pr), +rl: Le(1n+rc, md), +wm: F.Warm(warm, sg), +h3: M.Yes(F.has3(ks)), +sup1: Le(Nat.mul(kd, 1n+gp1), Nat.mul(40n, Nat.mul(md, gn1))), +sup2: Le(Nat.mul(kd, 1n+gp2), Nat.mul(20n, Nat.mul(md, gn2))), +md1: Le(1n, md), +kdmd: Le(kd, md)) ->
    Post(t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, F.U{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, False{}}, F.mt1(f1, a, s, 0n, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, ks, F.gain_of(t), F.full_of(t), rb(c2), l2, B.tick_of(B.later(clock), warm), B.later(clock), False{})):
  match f1:
    case F.Fd{+lv1, +ct1, +b1n, +n1n, +todo1}:
      (+t1a, +w0) = fo1
      (+dl1a, +w1) = w0
      (+s1a, +y0) = w1
      (+kk1a, +y1) = y0
      (+q1a, +y2) = y1
      (+z1a, +cn1) = y2
      keep2(F.mfill(2n, U32.is_le(M.gap(), lo2), M.ones(c2), 1n, l2, b2, n2, todo1), t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, a, s, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, order, l1, l2, clock, warm, lv1, ct1, b1n, n1n, t1a, dl1a,
        feed20(U32.is_le(M.gap(), lo2), Nat.add(cc, sg), s, t2, b2, dl2, lo2, n2, todo1, Nil{}, n1n, n3, md, gn2, gp2, c2, g2, rc, kd, l2, {==}, s2, lf2, kk2, z2, cn1, sup2, w2, md1,
          T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [rc, kd, md], (rl, (kdmd, Unit{})), {==})),
        F.lop_fill(2n, U32.is_le(M.gap(), lo2), M.ones(c2), 1n, l2, b2, n2, todo1, lo2, F.lop_of(b2, dl2, lo2, lf2)),
        s1a, kk1a, q1a, z1a, lp1, d3, o3, z3, ck, rl, wm, h3, sup1, sup2, md1, kdmd)

# One tick of the short machine keeps the invariant.
def keep(+t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +c1: Bool, +c2: Bool, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, u: F.U, +h3: M.Yes(F.has3(ks)), +sup1: Le(Nat.mul(kd, 1n+gp1), Nat.mul(40n, Nat.mul(md, gn1))), +sup2: Le(Nat.mul(kd, 1n+gp2), Nat.mul(20n, Nat.mul(md, gn2))), +md1: Le(1n, md), +kdmd: Le(kd, md), +w1: Low(Nat.add(M.ones(c1), l1_of(u)), 1n+gp1, owe(False{}, gn1, gp1, c1, g1)), +w2: Low(Nat.add(M.ones(c2), l2_of(u)), 1n+gp2, owe(False{}, gn2, gp2, c2, g2)), +inv: Inv(t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, u)) -> Post(t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, F.mtick(ks, F.gain_of(t), F.full_of(t), rb(c1), rb(c2), u)):
  match u:
    case F.U{z, +order, +l1, +l2, +clock, +warm, fault}:
      match z:
        case F.Z{+a, +s, m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          match m:
            case 0n:
              match fault:
                case False{}:
                  (+t1, +v0) = inv
                  (+t2, +v1) = v0
                  (+dl1, +v2) = v1
                  (+dl2, +v3) = v2
                  (+d3, +v4) = v3
                  (+s1, +jr0) = v4
                  (+lf1, +jr1) = jr0
                  (+z1, +jr2) = jr1
                  (+kk1, +jr3) = jr2
                  (+s2, +jr4) = jr3
                  (+lf2, +jr5) = jr4
                  (+z2, +jr6) = jr5
                  (+kk2, +jr7) = jr6
                  (+o3, +jr8) = jr7
                  (+z3, +jr9) = jr8
                  (+ck, +jr10) = jr9
                  (+rl, +jr11) = jr10
                  (+wm, +cn) = jr11
                  keep1(F.mfill(1n, U32.is_le(M.gap(), lo1), M.ones(c1), 1n, l1, b1, n1, order), t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, a, s, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, order, l1, l2, clock, warm,
                    feed40(U32.is_le(M.gap(), lo1), Nat.add(cc, sg), a, t1, b1, dl1, lo1, n1, order, Nil{}, n2, n3, md, gn1, gp1, c1, g1, rc, kd, l1, {==}, s1, lf1, kk1, z1, cn, sup1, w1, md1,
                      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [rc, kd, md], (rl, (kdmd, Unit{})), {==})),
                    F.lop_fill(1n, U32.is_le(M.gap(), lo1), M.ones(c1), 1n, l1, b1, n1, order, lo1, F.lop_of(b1, dl1, lo1, lf1)),
                    t2, dl2, s2, lf2, z2, kk2, w1, w2, d3, o3, z3, ck, rl, wm, h3, sup1, sup2, md1, kdmd)
                case True{}:
                  Empty.absurd(Post(t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, F.U{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, True{}}, F.mtick(ks, F.gain_of(t), F.full_of(t), rb(c1), rb(c2), F.U{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, True{}})), inv)
            case 1n+(+mm):
              Empty.absurd(Post(t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, F.U{F.Z{a, s, 1n+mm, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, fault}, F.mtick(ks, F.gain_of(t), F.full_of(t), rb(c1), rb(c2), F.U{F.Z{a, s, 1n+mm, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, fault})), inv)

# ---- For ever ----

def inv_rl(u: F.U, +t: M.Timing, +md: Nat, +u1: Nat, +u2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +inv: Inv(t, md, u1, u2, g1, g2, cc, sg, rc, u)) -> Le(1n+rc, md):
  match u:
    case F.U{z, +order, +l1, +l2, clock, +warm, fault}:
      match z:
        case F.Z{+a, +s, m, +pr, tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, n5, n6}:
          match m:
            case 0n:
              match fault:
                case False{}:
                  (+t1, +v0) = inv
                  (+t2, +v1) = v0
                  (+dl1, +v2) = v1
                  (+dl2, +v3) = v2
                  (+d3, +v4) = v3
                  (+s1, +jr0) = v4
                  (+lf1, +jr1) = jr0
                  (+z1, +jr2) = jr1
                  (+kk1, +jr3) = jr2
                  (+s2, +jr4) = jr3
                  (+lf2, +jr5) = jr4
                  (+z2, +jr6) = jr5
                  (+kk2, +jr7) = jr6
                  (+o3, +jr8) = jr7
                  (+z3, +jr9) = jr8
                  (+ck, +jr10) = jr9
                  (+rl, +jr11) = jr10
                  (+wm, +cn) = jr11
                  rl
                case True{}:
                  Empty.absurd(Le(1n+rc, md), inv)
            case 1n+(+mm):
              Empty.absurd(Le(1n+rc, md), inv)

def inv_sz(u: F.U, +t: M.Timing, +md: Nat, +u1: Nat, +u2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +inv: Inv(t, md, u1, u2, g1, g2, cc, sg, rc, u)) -> Le(F.usz(u), 1n):
  match u:
    case F.U{z, +order, +l1, +l2, clock, +warm, fault}:
      match z:
        case F.Z{+a, +s, m, +pr, tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, n5, n6}:
          match m:
            case 0n:
              match fault:
                case False{}:
                  (+t1, +v0) = inv
                  (+t2, +v1) = v0
                  (+dl1, +v2) = v1
                  (+dl2, +v3) = v2
                  (+d3, +v4) = v3
                  (+s1, +jr0) = v4
                  (+lf1, +jr1) = jr0
                  (+z1, +jr2) = jr1
                  (+kk1, +jr3) = jr2
                  (+s2, +jr4) = jr3
                  (+lf2, +jr5) = jr4
                  (+z2, +jr6) = jr5
                  (+kk2, +jr7) = jr6
                  (+o3, +jr8) = jr7
                  (+z3, +jr9) = jr8
                  (+ck, +jr10) = jr9
                  (+rl, +jr11) = jr10
                  (+wm, +cn) = jr11
                  F.o3_sz(b3, d3, lo3, cc, o3)
                case True{}:
                  Empty.absurd(Le(F.sz(b3), 1n), inv)
            case 1n+(+mm):
              Empty.absurd(Le(F.sz(b3), 1n), inv)

# The start: 39 steps of the first craft left, an allowance of 70, feeds a full interval away.
def inv0(t: M.Timing, +md: Nat, +u1: Nat, +u2: Nat, +md1: Le(1n, md)) -> Inv(t, md, u1, u2, 0n, 0n, 39n, 70n, 0n, F.u0()):
  (40n, (20n, (F.D0{}, (F.D0{}, (0n, (T.lin(T.Claim{T.Plus{T.K{109n}, T.K{40n}}, T.Plus{T.Plus{T.K{39n}, T.K{70n}}, T.Times{40n, T.Plus{T.Plus{T.K{0n}, T.K{0n}}, T.K{1n}}}}}, [], [], Unit{}, {==}), (F.k6(), ({==}, (T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.K{0n}}, T.Plus{T.Times{40n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.Times{40n, T.V{0n}}, T.V{2n}}], [Nat.mul(md, u1), Nat.mul(md, 0n), Nat.mul(Nat.mul(md, u1), 40n)], (A.le_of_eq(Nat.mul(40n, Nat.mul(md, u1)), Nat.mul(Nat.mul(md, u1), 40n), A.mul_comm(40n, Nat.mul(md, u1))), Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.K{109n}, T.K{20n}}, T.Plus{T.Plus{T.K{39n}, T.K{70n}}, T.Times{20n, T.Plus{T.Plus{T.K{0n}, T.K{0n}}, T.K{1n}}}}}, [], [], Unit{}, {==}), (F.k6(), ({==}, (T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.K{0n}}, T.Plus{T.Times{20n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.Times{20n, T.V{0n}}, T.V{2n}}], [Nat.mul(md, u2), Nat.mul(md, 0n), Nat.mul(Nat.mul(md, u2), 20n)], (A.le_of_eq(Nat.mul(20n, Nat.mul(md, u2)), Nat.mul(Nat.mul(md, u2), 20n), A.mul_comm(20n, Nat.mul(md, u2))), Unit{}), {==}), (F.k6(), ({==}, (F.clk0(t), (md1, ({==}, F.cn_start()))))))))))))))))))

# What the inlets bring in a tick.
def b1_of(h: S.Haul) -> Bool:
  S.head_bool(S.brings_of(h))

def b2_of(h: S.Haul) -> Bool:
  S.head_bool(S.tail_bool(S.brings_of(h)))

# A tick of the short machine with these arrivals.
def tock(+t: M.Timing, +ks: +List<F.Which>, +h: S.Haul, +u: F.U) -> F.Tk:
  F.mtick(ks, F.gain_of(t), F.full_of(t), rb(b1_of(h)), rb(b2_of(h)), u)

# The work of the smelter in the ticks of w.
def works(w: +List<S.Haul>, +t: M.Timing, +ks: +List<F.Which>, +u: F.U) -> Nat:
  match w:
    case Nil{}:
      0n
    case Con{+h, rest}:
      Nat.add(F.mw(t, ks, rb(b1_of(h)), rb(b2_of(h)), u, F.u_of(tock(t, ks, h, u))), works(rest, t, ks, F.u_of(tock(t, ks, h, u))))

# The silicon in the ticks of w.
def sells(w: +List<S.Haul>, +t: M.Timing, +ks: +List<F.Which>, +u: F.U) -> Nat:
  match w:
    case Nil{}:
      0n
    case Con{+h, rest}:
      Nat.add(F.dv(tock(t, ks, h, u)), sells(rest, t, ks, F.u_of(tock(t, ks, h, u))))

# Neither inlet ever owes a whole item.
def Owes(w: +List<S.Haul>, +t: M.Timing, +ks: +List<F.Which>, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +u: F.U) -> Data:
  match w:
    case Nil{}:
      Unit
    case Con{+h, rest}:
      M.Both(Le(owe(Nat.is_le(5n, l1_of(F.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1), gp1), M.Both(Le(owe(Nat.is_le(5n, l2_of(F.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2), gp2),
        Owes(rest, t, ks, gn1, gp1, gn2, gp2, owe(Nat.is_le(5n, l1_of(F.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1), owe(Nat.is_le(5n, l2_of(F.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2), F.u_of(tock(t, ks, h, u)))))

# ---- What the count says about an inlet with nothing at hand ----

def l1_mt3(st: F.St, +lv1: Nat, +lv2: Nat, +ct1: Nat, +ct2: Nat, +now: Nat, +fault: Bool) -> {l1_of(F.u_of(F.mt3(st, lv1, lv2, ct1, ct2, now, fault))) == lv1 : Nat}:
  match st:
    case F.St{z, done, todo, sold, lost}:
      {==}

def l2_mt3(st: F.St, +lv1: Nat, +lv2: Nat, +ct1: Nat, +ct2: Nat, +now: Nat, +fault: Bool) -> {l2_of(F.u_of(F.mt3(st, lv1, lv2, ct1, ct2, now, fault))) == lv2 : Nat}:
  match st:
    case F.St{z, done, todo, sold, lost}:
      {==}

def l1_mt2(f2: F.Fd, +lv1: Nat, +ct1: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +lo2: U32, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +ks: +List<F.Which>, +g: U32, +fu: U32, +t: B.Tick, +now: Nat, +fault: Bool) ->
    {l1_of(F.u_of(F.mt2(f2, lv1, ct1, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, ks, g, fu, t, now, fault))) == lv1 : Nat}:
  match f2:
    case F.Fd{+level, +count, +b2, +n2, +todo}:
      l1_mt3(F.mrun(32n, ks, g, fu, t, F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}}), lv1, level, ct1, count, now, fault)

def l2_mt1(f1: F.Fd, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +ks: +List<F.Which>, +g: U32, +fu: U32, +t: B.Tick, +now: Nat, +fault: Bool) ->
    {l2_of(F.u_of(F.mt1(f1, a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, ks, g, fu, rb(False{}), 0n, t, now, fault))) == 0n : Nat}:
  match f1:
    case F.Fd{+level, +count, +b1, +n1, +todo}:
      l2_mt3(F.mrun(32n, ks, g, fu, t, F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}}), level, 0n, count, 0n, now, fault)

def low1(came: Bool, u: F.U, +ks: +List<F.Which>, +g: U32, +fu: U32, +r2: R.Rate, +gn: Nat, +gp: Nat, +g1: Nat,
  +ow: Le(owe(Nat.is_le(5n, l1_of(F.u_of(F.mtick(ks, g, fu, rb(came), r2, u)))), gn, gp, came, g1), gp)) -> Low(Nat.add(M.ones(came), l1_of(u)), 1n+gp, owe(False{}, gn, gp, came, g1)):
  match came:
    case True{}:
      Unit{}
    case False{}:
      match u:
        case F.U{F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}, +order, l1, +l2, +clock, +warm, +fault}:
          match l1:
            case 1n+l:
              Unit{}
            case 0n:
              +e = {l1_mt2(F.mfill(2n, U32.is_le(M.gap(), lo2), R.num(r2), R.den(r2), l2, b2, n2, order), 0n, 0n, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, ks, g, fu, B.tick_of(B.later(clock), warm), B.later(clock), fault) :
                {l1_of(F.u_of(F.mtick(ks, g, fu, rb(False{}), r2, F.U{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, 0n, l2, clock, warm, fault}))) == 0n : Nat}}
              (%e : Le(owe(Nat.is_le(5n, _), gn, gp, False{}, g1), gp); ow)

def low2(came: Bool, u: F.U, +ks: +List<F.Which>, +g: U32, +fu: U32, +r1: R.Rate, +gn: Nat, +gp: Nat, +g2: Nat,
  +ow: Le(owe(Nat.is_le(5n, l2_of(F.u_of(F.mtick(ks, g, fu, r1, rb(came), u)))), gn, gp, came, g2), gp)) -> Low(Nat.add(M.ones(came), l2_of(u)), 1n+gp, owe(False{}, gn, gp, came, g2)):
  match came:
    case True{}:
      Unit{}
    case False{}:
      match u:
        case F.U{F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}, +order, +l1, l2, +clock, +warm, +fault}:
          match l2:
            case 1n+l:
              Unit{}
            case 0n:
              +e = {l2_mt1(F.mfill(1n, U32.is_le(M.gap(), lo1), R.num(r1), R.den(r1), l1, b1, n1, order), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, ks, g, fu, B.tick_of(B.later(clock), warm), B.later(clock), fault) :
                {l2_of(F.u_of(F.mtick(ks, g, fu, r1, rb(False{}), F.U{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, 0n, clock, warm, fault}))) == 0n : Nat}}
              (%e : Le(owe(Nat.is_le(5n, _), gn, gp, False{}, g2), gp); ow)

# ---- From tick to tick ----

# Post without opening the tick's result.
def Next(+t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +c1: Bool, +c2: Bool, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: F.U, +k: F.Tk) -> Data:
  Sigma<&2, &2, Nat, cc2 => Sigma<&2, &2, Nat, sg2 => Sigma<&2, &2, Nat, rc2 => M.Both(Inv(t, md, 1n+gp1, 1n+gp2, owe(Nat.is_le(5n, l1_of(F.u_of(k))), gn1, gp1, c1, g1), owe(Nat.is_le(5n, l2_of(F.u_of(k))), gn2, gp2, c2, g2), cc2, sg2, rc2, F.u_of(k)),
    M.Both(Le(Nat.add(Nat.add(kd, rc), Nat.mul(md, sg2)), Nat.add(Nat.add(Nat.mul(md, F.mw(t, ks, rb(c1), rb(c2), u, F.u_of(k))), Nat.mul(md, sg)), rc2)),
      F.SlT(t, F.mw(t, ks, rb(c1), rb(c2), u, F.u_of(k)), F.usz(u), F.usz(F.u_of(k)), cc, cc2, F.dv(k))))>>>

def next_of(k: F.Tk, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +c1: Bool, +c2: Bool, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: F.U,
  +post: Post(t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, k)) -> Next(t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, k):
  match k:
    case F.Tk{+v, +sold, +coal, +sand}:
      post

def goes(+t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +h: S.Haul, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: F.U, +h3: M.Yes(F.has3(ks)), +sup1: Le(Nat.mul(kd, 1n+gp1), Nat.mul(40n, Nat.mul(md, gn1))), +sup2: Le(Nat.mul(kd, 1n+gp2), Nat.mul(20n, Nat.mul(md, gn2))), +md1: Le(1n, md), +kdmd: Le(kd, md),
  +w1: Le(owe(Nat.is_le(5n, l1_of(F.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1), gp1), +w2: Le(owe(Nat.is_le(5n, l2_of(F.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2), gp2), +inv: Inv(t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, u)) -> Next(t, kd, md, ks, b1_of(h), b2_of(h), gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, tock(t, ks, h, u)):
  next_of(tock(t, ks, h, u), t, kd, md, ks, b1_of(h), b2_of(h), gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u,
    keep(t, kd, md, ks, b1_of(h), b2_of(h), gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, h3, sup1, sup2, md1, kdmd,
      low1(b1_of(h), u, ks, F.gain_of(t), F.full_of(t), rb(b2_of(h)), gn1, gp1, g1, w1), low2(b2_of(h), u, ks, F.gain_of(t), F.full_of(t), rb(b1_of(h)), gn2, gp2, g2, w2), inv))

def Step(w: +List<S.Haul>, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: F.U) -> Data:
  match w:
    case Nil{}:
      Unit
    case Con{+h, rest}:
      Next(t, kd, md, ks, b1_of(h), b2_of(h), gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, tock(t, ks, h, u))

def step_of_w(w: +List<S.Haul>, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: F.U, +h3: M.Yes(F.has3(ks)), +sup1: Le(Nat.mul(kd, 1n+gp1), Nat.mul(40n, Nat.mul(md, gn1))), +sup2: Le(Nat.mul(kd, 1n+gp2), Nat.mul(20n, Nat.mul(md, gn2))), +md1: Le(1n, md), +kdmd: Le(kd, md),
  +inv: Inv(t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, u), +ow: Owes(w, t, ks, gn1, gp1, gn2, gp2, g1, g2, u)) -> Step(w, t, kd, md, ks, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u):
  match w:
    case Nil{}:
      Unit{}
    case Con{+h, +rest}:
      (+w1, +ow1) = ow
      (+w2, +ow2) = ow1
      goes(t, kd, md, ks, h, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, h3, sup1, sup2, md1, kdmd, w1, w2, inv)

# The smelter falls behind the demand by no more than the allowance, whatever comes.
def beh(w: +List<S.Haul>, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: F.U, +h3: M.Yes(F.has3(ks)), +sup1: Le(Nat.mul(kd, 1n+gp1), Nat.mul(40n, Nat.mul(md, gn1))), +sup2: Le(Nat.mul(kd, 1n+gp2), Nat.mul(20n, Nat.mul(md, gn2))), +md1: Le(1n, md), +kdmd: Le(kd, md),
  +inv: Inv(t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, u), +ow: Owes(w, t, ks, gn1, gp1, gn2, gp2, g1, g2, u), +st: Step(w, t, kd, md, ks, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u)) ->
    Le(Nat.add(Nat.mul(kd, S.ticks(w)), rc), Nat.add(Nat.add(Nat.mul(md, works(w, t, ks, u)), Nat.mul(md, sg)), md)):
  match w:
    case Nil{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{4n}}], [Nat.mul(kd, 0n), rc, Nat.mul(md, 0n), Nat.mul(md, sg), md], (A.le_of_eq(Nat.mul(kd, 0n), 0n, A.mul_zero(kd)), (inv_rl(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{})), {==})
    case Con{+h, +rest}:
      (+w1, +ow1) = ow
      (+w2, +ow2) = ow1
      (+cc2, +x0) = st
      (+sg2, +x1) = x0
      (+rc2, +x2) = x1
      (+inv2, +x3) = x2
      (+acc, +slt) = x3
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{5n}}, T.V{6n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{7n}}, T.V{8n}}}, T.Claim{T.Plus{T.V{7n}, T.V{8n}}, T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.V{4n}}}], [Nat.mul(kd, 1n+S.ticks(rest)), rc, Nat.mul(md, Nat.add(F.mw(t, ks, rb(b1_of(h)), rb(b2_of(h)), u, F.u_of(tock(t, ks, h, u))), works(rest, t, ks, F.u_of(tock(t, ks, h, u))))), Nat.mul(md, sg), md, Nat.mul(md, works(rest, t, ks, F.u_of(tock(t, ks, h, u)))), Nat.mul(md, sg2), Nat.mul(kd, S.ticks(rest)), rc2], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}, T.V{7n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{8n}, T.V{6n}}}, T.Claim{T.Plus{T.V{9n}, T.V{2n}}, T.V{4n}}, T.Claim{T.Plus{T.Plus{T.V{8n}, T.V{1n}}, T.V{3n}}, T.Plus{T.Plus{T.V{9n}, T.V{5n}}, T.V{7n}}}], [Nat.mul(kd, 1n+S.ticks(rest)), rc, Nat.mul(md, works(rest, t, ks, F.u_of(tock(t, ks, h, u)))), Nat.mul(md, sg2), Nat.mul(md, Nat.add(F.mw(t, ks, rb(b1_of(h)), rb(b2_of(h)), u, F.u_of(tock(t, ks, h, u))), works(rest, t, ks, F.u_of(tock(t, ks, h, u))))), Nat.mul(md, sg), Nat.mul(kd, S.ticks(rest)), rc2, kd, Nat.mul(md, F.mw(t, ks, rb(b1_of(h)), rb(b2_of(h)), u, F.u_of(tock(t, ks, h, u))))], (A.le_of_eq(Nat.mul(kd, 1n+S.ticks(rest)), Nat.add(kd, Nat.mul(kd, S.ticks(rest))), A.mul_succ(kd, S.ticks(rest))), (A.le_of_eq(Nat.add(Nat.mul(md, F.mw(t, ks, rb(b1_of(h)), rb(b2_of(h)), u, F.u_of(tock(t, ks, h, u)))), Nat.mul(md, works(rest, t, ks, F.u_of(tock(t, ks, h, u))))), Nat.mul(md, Nat.add(F.mw(t, ks, rb(b1_of(h)), rb(b2_of(h)), u, F.u_of(tock(t, ks, h, u))), works(rest, t, ks, F.u_of(tock(t, ks, h, u))))), Equal.sym(Nat, Nat.mul(md, Nat.add(F.mw(t, ks, rb(b1_of(h)), rb(b2_of(h)), u, F.u_of(tock(t, ks, h, u))), works(rest, t, ks, F.u_of(tock(t, ks, h, u))))), Nat.add(Nat.mul(md, F.mw(t, ks, rb(b1_of(h)), rb(b2_of(h)), u, F.u_of(tock(t, ks, h, u)))), Nat.mul(md, works(rest, t, ks, F.u_of(tock(t, ks, h, u))))), A.mul_add(md, F.mw(t, ks, rb(b1_of(h)), rb(b2_of(h)), u, F.u_of(tock(t, ks, h, u))), works(rest, t, ks, F.u_of(tock(t, ks, h, u)))))), (acc, Unit{}))), {==}) : Le(Nat.add(Nat.add(Nat.add(Nat.mul(kd, 1n+S.ticks(rest)), rc), Nat.mul(md, works(rest, t, ks, F.u_of(tock(t, ks, h, u))))), Nat.mul(md, sg2)), Nat.add(Nat.add(Nat.add(Nat.mul(md, Nat.add(F.mw(t, ks, rb(b1_of(h)), rb(b2_of(h)), u, F.u_of(tock(t, ks, h, u))), works(rest, t, ks, F.u_of(tock(t, ks, h, u))))), Nat.mul(md, sg)), Nat.mul(kd, S.ticks(rest))), rc2))}, (beh(rest, t, kd, md, ks, gn1, gp1, gn2, gp2, owe(Nat.is_le(5n, l1_of(F.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1), owe(Nat.is_le(5n, l2_of(F.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2), cc2, sg2, rc2, F.u_of(tock(t, ks, h, u)), h3, sup1, sup2, md1, kdmd, inv2, ow2, step_of_w(rest, t, kd, md, ks, gn1, gp1, gn2, gp2, owe(Nat.is_le(5n, l1_of(F.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1), owe(Nat.is_le(5n, l2_of(F.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2), cc2, sg2, rc2, F.u_of(tock(t, ks, h, u)), h3, sup1, sup2, md1, kdmd, inv2, ow2)), Unit{})), {==})

# Under Nominal every 40 steps of work become a silicon, but for the craft in progress and the item on the outlet.
def sel(w: +List<S.Haul>, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: F.U, +h3: M.Yes(F.has3(ks)), +sup1: Le(Nat.mul(kd, 1n+gp1), Nat.mul(40n, Nat.mul(md, gn1))), +sup2: Le(Nat.mul(kd, 1n+gp2), Nat.mul(20n, Nat.mul(md, gn2))), +md1: Le(1n, md), +kdmd: Le(kd, md),
  +inv: Inv(M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, u), +ow: Owes(w, M.Nominal{}, ks, gn1, gp1, gn2, gp2, g1, g2, u), +st: Step(w, M.Nominal{}, kd, md, ks, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u)) ->
    Le(Nat.add(works(w, M.Nominal{}, ks, u), Nat.mul(40n, F.usz(u))), Nat.add(Nat.add(Nat.mul(40n, sells(w, M.Nominal{}, ks, u)), 40n), cc)):
  match w:
    case Nil{}:
      T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{40n, T.V{0n}}}, T.Plus{T.Plus{T.K{0n}, T.K{40n}}, T.V{1n}}}, [T.Claim{T.Times{39n, T.V{0n}}, T.K{39n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u), cc], ({T.lin(T.Claim{T.Times{39n, T.V{0n}}, T.K{39n}}, [T.Claim{T.Times{37n, T.V{0n}}, T.K{37n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{37n, T.V{0n}}, T.K{37n}}, [T.Claim{T.Times{35n, T.V{0n}}, T.K{35n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{35n, T.V{0n}}, T.K{35n}}, [T.Claim{T.Times{33n, T.V{0n}}, T.K{33n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{33n, T.V{0n}}, T.K{33n}}, [T.Claim{T.Times{31n, T.V{0n}}, T.K{31n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{31n, T.V{0n}}, T.K{31n}}, [T.Claim{T.Times{29n, T.V{0n}}, T.K{29n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{29n, T.V{0n}}, T.K{29n}}, [T.Claim{T.Times{27n, T.V{0n}}, T.K{27n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{27n, T.V{0n}}, T.K{27n}}, [T.Claim{T.Times{25n, T.V{0n}}, T.K{25n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{25n, T.V{0n}}, T.K{25n}}, [T.Claim{T.Times{23n, T.V{0n}}, T.K{23n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{23n, T.V{0n}}, T.K{23n}}, [T.Claim{T.Times{21n, T.V{0n}}, T.K{21n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{21n, T.V{0n}}, T.K{21n}}, [T.Claim{T.Times{19n, T.V{0n}}, T.K{19n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{19n, T.V{0n}}, T.K{19n}}, [T.Claim{T.Times{17n, T.V{0n}}, T.K{17n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{17n, T.V{0n}}, T.K{17n}}, [T.Claim{T.Times{15n, T.V{0n}}, T.K{15n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{15n, T.V{0n}}, T.K{15n}}, [T.Claim{T.Times{13n, T.V{0n}}, T.K{13n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{13n, T.V{0n}}, T.K{13n}}, [T.Claim{T.Times{11n, T.V{0n}}, T.K{11n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{11n, T.V{0n}}, T.K{11n}}, [T.Claim{T.Times{9n, T.V{0n}}, T.K{9n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{9n, T.V{0n}}, T.K{9n}}, [T.Claim{T.Times{7n, T.V{0n}}, T.K{7n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{7n, T.V{0n}}, T.K{7n}}, [T.Claim{T.Times{5n, T.V{0n}}, T.K{5n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.K{5n}}, [T.Claim{T.Times{3n, T.V{0n}}, T.K{3n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.K{3n}}, [T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : Le(Nat.mul(3n, F.usz(u)), 3n)}, (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : Le(Nat.mul(5n, F.usz(u)), 5n)}, (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : Le(Nat.mul(7n, F.usz(u)), 7n)}, (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : Le(Nat.mul(9n, F.usz(u)), 9n)}, (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : Le(Nat.mul(11n, F.usz(u)), 11n)}, (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : Le(Nat.mul(13n, F.usz(u)), 13n)}, (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : Le(Nat.mul(15n, F.usz(u)), 15n)}, (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : Le(Nat.mul(17n, F.usz(u)), 17n)}, (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : Le(Nat.mul(19n, F.usz(u)), 19n)}, (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : Le(Nat.mul(21n, F.usz(u)), 21n)}, (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : Le(Nat.mul(23n, F.usz(u)), 23n)}, (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : Le(Nat.mul(25n, F.usz(u)), 25n)}, (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : Le(Nat.mul(27n, F.usz(u)), 27n)}, (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : Le(Nat.mul(29n, F.usz(u)), 29n)}, (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : Le(Nat.mul(31n, F.usz(u)), 31n)}, (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : Le(Nat.mul(33n, F.usz(u)), 33n)}, (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : Le(Nat.mul(35n, F.usz(u)), 35n)}, (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : Le(Nat.mul(37n, F.usz(u)), 37n)}, (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : Le(Nat.mul(39n, F.usz(u)), 39n)}, (inv_sz(u, M.Nominal{}, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{})), {==})
    case Con{+h, +rest}:
      (+w1, +ow1) = ow
      (+w2, +ow2) = ow1
      (+cc2, +x0) = st
      (+sg2, +x1) = x0
      (+rc2, +x2) = x1
      (+inv2, +x3) = x2
      (+acc, +slt) = x3
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{3n}, T.V{4n}}}, T.K{40n}}, T.V{5n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{40n, T.V{2n}}}, T.V{6n}}, T.Plus{T.Plus{T.Times{40n, T.V{3n}}, T.Times{40n, T.V{7n}}}, T.V{5n}}}, T.Claim{T.Plus{T.V{1n}, T.Times{40n, T.V{7n}}}, T.Plus{T.Plus{T.Times{40n, T.V{4n}}, T.K{40n}}, T.V{6n}}}], [F.mw(M.Nominal{}, ks, rb(b1_of(h)), rb(b2_of(h)), u, F.u_of(tock(M.Nominal{}, ks, h, u))), works(rest, M.Nominal{}, ks, F.u_of(tock(M.Nominal{}, ks, h, u))), F.usz(u), F.dv(tock(M.Nominal{}, ks, h, u)), sells(rest, M.Nominal{}, ks, F.u_of(tock(M.Nominal{}, ks, h, u))), cc, cc2, F.usz(F.u_of(tock(M.Nominal{}, ks, h, u)))], (slt, (sel(rest, kd, md, ks, gn1, gp1, gn2, gp2, owe(Nat.is_le(5n, l1_of(F.u_of(tock(M.Nominal{}, ks, h, u)))), gn1, gp1, b1_of(h), g1), owe(Nat.is_le(5n, l2_of(F.u_of(tock(M.Nominal{}, ks, h, u)))), gn2, gp2, b2_of(h), g2), cc2, sg2, rc2, F.u_of(tock(M.Nominal{}, ks, h, u)), h3, sup1, sup2, md1, kdmd, inv2, ow2, step_of_w(rest, M.Nominal{}, kd, md, ks, gn1, gp1, gn2, gp2, owe(Nat.is_le(5n, l1_of(F.u_of(tock(M.Nominal{}, ks, h, u)))), gn1, gp1, b1_of(h), g1), owe(Nat.is_le(5n, l2_of(F.u_of(tock(M.Nominal{}, ks, h, u)))), gn2, gp2, b2_of(h), g2), cc2, sg2, rc2, F.u_of(tock(M.Nominal{}, ks, h, u)), h3, sup1, sup2, md1, kdmd, inv2, ow2)), Unit{})), {==})

# ---- The model and the short machine, with arrivals ----

def plant_of(+g: U32, +fu: U32, +ks: +List<F.Which>, +q1: R.Rate, +q2: R.Rate) -> B.Plant:
  B.Plant{F.parts(g, fu, F.ways(ks)), F.feeds2(q1, q2)}

def run_of(+t: M.Timing, +ks: +List<F.Which>, +h: S.Haul, +u: F.U) -> F.Run:
  F.Run{F.Env{ks, F.gain_of(t), F.full_of(t), rb(b1_of(h)), rb(b2_of(h))}, u}

def after_eq(+t: M.Timing, +ks: +List<F.Which>, +q1: R.Rate, +q2: R.Rate, +h: S.Haul, +u: F.U) ->
    {S.after(plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), h, F.state(u)) == F.state(F.u_of(tock(t, ks, h, u))) : B.State}:
  %Equal.sym(B.Live, B.step(F.emb(run_of(t, ks, h, u))), F.emb(F.mstep(run_of(t, ks, h, u))), F.step_eq(run_of(t, ks, h, u))) : {B.live_state(_) == F.state(F.u_of(tock(t, ks, h, u))) : B.State}
  {==}

def gain_work(w: +List<S.Haul>, +ks: +List<F.Which>, +q1: R.Rate, +q2: R.Rate, +u: F.U) ->
    {S.gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), w, plant_of(F.gain_of(M.Float{}), F.full_of(M.Float{}), ks, q1, q2), F.state(u)) == works(w, M.Float{}, ks, u) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +rest}:
      %Equal.sym(B.State, S.after(plant_of(F.gain_of(M.Float{}), F.full_of(M.Float{}), ks, q1, q2), h, F.state(u)), F.state(F.u_of(tock(M.Float{}, ks, h, u))), after_eq(M.Float{}, ks, q1, q2, h, u)) :
        {Nat.add(H.labour_in(~M.Float{}, F.emb(run_of(M.Float{}, ks, h, u))), S.gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), rest, plant_of(F.gain_of(M.Float{}), F.full_of(M.Float{}), ks, q1, q2), _)) == works(Con{h, rest}, M.Float{}, ks, u) : Nat}
      %Equal.sym(Nat, S.gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), rest, plant_of(F.gain_of(M.Float{}), F.full_of(M.Float{}), ks, q1, q2), F.state(F.u_of(tock(M.Float{}, ks, h, u)))), works(rest, M.Float{}, ks, F.u_of(tock(M.Float{}, ks, h, u))), gain_work(rest, ks, q1, q2, F.u_of(tock(M.Float{}, ks, h, u)))) :
        {Nat.add(H.labour_in(~M.Float{}, F.emb(run_of(M.Float{}, ks, h, u))), _) == works(Con{h, rest}, M.Float{}, ks, u) : Nat}
      %Equal.sym(Nat, H.labour_in(~M.Float{}, F.emb(run_of(M.Float{}, ks, h, u))), T.between(M.Float{}, F.mdial(run_of(M.Float{}, ks, h, u)), F.mdial(F.mstep(run_of(M.Float{}, ks, h, u)))), F.lab_eq_F(run_of(M.Float{}, ks, h, u))) :
        {Nat.add(_, works(rest, M.Float{}, ks, F.u_of(tock(M.Float{}, ks, h, u)))) == works(Con{h, rest}, M.Float{}, ks, u) : Nat}
      {==}

def gain_sil(w: +List<S.Haul>, +ks: +List<F.Which>, +q1: R.Rate, +q2: R.Rate, +u: F.U) ->
    {S.gained(~B.silicon, w, plant_of(F.gain_of(M.Nominal{}), F.full_of(M.Nominal{}), ks, q1, q2), F.state(u)) == sells(w, M.Nominal{}, ks, u) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +rest}:
      %Equal.sym(B.State, S.after(plant_of(F.gain_of(M.Nominal{}), F.full_of(M.Nominal{}), ks, q1, q2), h, F.state(u)), F.state(F.u_of(tock(M.Nominal{}, ks, h, u))), after_eq(M.Nominal{}, ks, q1, q2, h, u)) :
        {Nat.add(B.silicon(F.emb(run_of(M.Nominal{}, ks, h, u))), S.gained(~B.silicon, rest, plant_of(F.gain_of(M.Nominal{}), F.full_of(M.Nominal{}), ks, q1, q2), _)) == sells(Con{h, rest}, M.Nominal{}, ks, u) : Nat}
      %Equal.sym(Nat, S.gained(~B.silicon, rest, plant_of(F.gain_of(M.Nominal{}), F.full_of(M.Nominal{}), ks, q1, q2), F.state(F.u_of(tock(M.Nominal{}, ks, h, u)))), sells(rest, M.Nominal{}, ks, F.u_of(tock(M.Nominal{}, ks, h, u))), gain_sil(rest, ks, q1, q2, F.u_of(tock(M.Nominal{}, ks, h, u)))) :
        {Nat.add(B.silicon(F.emb(run_of(M.Nominal{}, ks, h, u))), _) == sells(Con{h, rest}, M.Nominal{}, ks, u) : Nat}
      %Equal.sym(Nat, B.silicon(F.emb(run_of(M.Nominal{}, ks, h, u))), F.dv(tock(M.Nominal{}, ks, h, u)), F.sil_eq(ks, F.gain_of(M.Nominal{}), F.full_of(M.Nominal{}), rb(b1_of(h)), rb(b2_of(h)), u)) :
        {Nat.add(_, sells(rest, M.Nominal{}, ks, F.u_of(tock(M.Nominal{}, ks, h, u)))) == sells(Con{h, rest}, M.Nominal{}, ks, u) : Nat}
      {==}

# ---- The guarantee on the short machine ----

def look1(h: S.Haul, v: F.U) -> {S.look(0n, h, F.state(v)) == S.Seen{b1_of(h), Nat.is_le(5n, l1_of(v))} : S.Seen}:
  match h:
    case S.Haul{bs}:
      match bs:
        case Nil{}:
          match v:
            case F.U{z, order, l1, l2, clock, warm, fault}:
              {==}
        case Con{b, r}:
          match v:
            case F.U{z, order, l1, l2, clock, warm, fault}:
              {==}

def look2(h: S.Haul, v: F.U) -> {S.look(1n, h, F.state(v)) == S.Seen{b2_of(h), Nat.is_le(5n, l2_of(v))} : S.Seen}:
  match h:
    case S.Haul{bs}:
      match bs:
        case Nil{}:
          match v:
            case F.U{z, order, l1, l2, clock, warm, fault}:
              {==}
        case Con{b, Nil{}}:
          match v:
            case F.U{z, order, l1, l2, clock, warm, fault}:
              {==}
        case Con{b, Con{b2, r}}:
          match v:
            case F.U{z, order, l1, l2, clock, warm, fault}:
              {==}

def log1(+t: M.Timing, +ks: +List<F.Which>, +q1: R.Rate, +q2: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +u: F.U) ->
    {S.seen(Con{h, rest}, 0n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(u)) == S.Seen{b1_of(h), Nat.is_le(5n, l1_of(F.u_of(tock(t, ks, h, u))))} <> S.seen(rest, 0n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(F.u_of(tock(t, ks, h, u)))) : +List<S.Seen>}:
  %Equal.sym(B.State, S.after(plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), h, F.state(u)), F.state(F.u_of(tock(t, ks, h, u))), after_eq(t, ks, q1, q2, h, u)) :
    {S.look(0n, h, _) <> S.seen(rest, 0n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), _) == S.Seen{b1_of(h), Nat.is_le(5n, l1_of(F.u_of(tock(t, ks, h, u))))} <> S.seen(rest, 0n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(F.u_of(tock(t, ks, h, u)))) : +List<S.Seen>}
  %Equal.sym(S.Seen, S.look(0n, h, F.state(F.u_of(tock(t, ks, h, u)))), S.Seen{b1_of(h), Nat.is_le(5n, l1_of(F.u_of(tock(t, ks, h, u))))}, look1(h, F.u_of(tock(t, ks, h, u)))) :
    {_ <> S.seen(rest, 0n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(F.u_of(tock(t, ks, h, u)))) == S.Seen{b1_of(h), Nat.is_le(5n, l1_of(F.u_of(tock(t, ks, h, u))))} <> S.seen(rest, 0n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(F.u_of(tock(t, ks, h, u)))) : +List<S.Seen>}
  {==}

def log2(+t: M.Timing, +ks: +List<F.Which>, +q1: R.Rate, +q2: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +u: F.U) ->
    {S.seen(Con{h, rest}, 1n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(u)) == S.Seen{b2_of(h), Nat.is_le(5n, l2_of(F.u_of(tock(t, ks, h, u))))} <> S.seen(rest, 1n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(F.u_of(tock(t, ks, h, u)))) : +List<S.Seen>}:
  %Equal.sym(B.State, S.after(plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), h, F.state(u)), F.state(F.u_of(tock(t, ks, h, u))), after_eq(t, ks, q1, q2, h, u)) :
    {S.look(1n, h, _) <> S.seen(rest, 1n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), _) == S.Seen{b2_of(h), Nat.is_le(5n, l2_of(F.u_of(tock(t, ks, h, u))))} <> S.seen(rest, 1n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(F.u_of(tock(t, ks, h, u)))) : +List<S.Seen>}
  %Equal.sym(S.Seen, S.look(1n, h, F.state(F.u_of(tock(t, ks, h, u)))), S.Seen{b2_of(h), Nat.is_le(5n, l2_of(F.u_of(tock(t, ks, h, u))))}, look2(h, F.u_of(tock(t, ks, h, u)))) :
    {_ <> S.seen(rest, 1n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(F.u_of(tock(t, ks, h, u)))) == S.Seen{b2_of(h), Nat.is_le(5n, l2_of(F.u_of(tock(t, ks, h, u))))} <> S.seen(rest, 1n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(F.u_of(tock(t, ks, h, u)))) : +List<S.Seen>}
  {==}

def owes_of(w: +List<S.Haul>, +t: M.Timing, +ks: +List<F.Which>, +q1: R.Rate, +q2: R.Rate, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +u: F.U,
  +e1: M.Yes(S.settles(S.seen(w, 0n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(u)), R.Rate{gn1, gp1}, g1)), +e2: M.Yes(S.settles(S.seen(w, 1n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(u)), R.Rate{gn2, gp2}, g2))) ->
    Owes(w, t, ks, gn1, gp1, gn2, gp2, g1, g2, u):
  match w:
    case Nil{}:
      Unit{}
    case Con{+h, +rest}:
      +d1 = {(%log1(t, ks, q1, q2, h, rest, u) : M.Yes(S.settles(_, R.Rate{gn1, gp1}, g1)); e1) : M.Yes(Nat.is_le(owe(Nat.is_le(5n, l1_of(F.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1), gp1) && S.settles(S.seen(rest, 0n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(F.u_of(tock(t, ks, h, u)))), R.Rate{gn1, gp1}, owe(Nat.is_le(5n, l1_of(F.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1)))}
      +d2 = {(%log2(t, ks, q1, q2, h, rest, u) : M.Yes(S.settles(_, R.Rate{gn2, gp2}, g2)); e2) : M.Yes(Nat.is_le(owe(Nat.is_le(5n, l2_of(F.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2), gp2) && S.settles(S.seen(rest, 1n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(F.u_of(tock(t, ks, h, u)))), R.Rate{gn2, gp2}, owe(Nat.is_le(5n, l2_of(F.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2)))}
      (M.left(Nat.is_le(owe(Nat.is_le(5n, l1_of(F.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1), gp1), S.settles(S.seen(rest, 0n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(F.u_of(tock(t, ks, h, u)))), R.Rate{gn1, gp1}, owe(Nat.is_le(5n, l1_of(F.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1)), d1),
        (M.left(Nat.is_le(owe(Nat.is_le(5n, l2_of(F.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2), gp2), S.settles(S.seen(rest, 1n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(F.u_of(tock(t, ks, h, u)))), R.Rate{gn2, gp2}, owe(Nat.is_le(5n, l2_of(F.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2)), d2),
          owes_of(rest, t, ks, q1, q2, gn1, gp1, gn2, gp2, owe(Nat.is_le(5n, l1_of(F.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1), owe(Nat.is_le(5n, l2_of(F.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2), F.u_of(tock(t, ks, h, u)),
            M.right(Nat.is_le(owe(Nat.is_le(5n, l1_of(F.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1), gp1), S.settles(S.seen(rest, 0n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(F.u_of(tock(t, ks, h, u)))), R.Rate{gn1, gp1}, owe(Nat.is_le(5n, l1_of(F.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1)), d1),
            M.right(Nat.is_le(owe(Nat.is_le(5n, l2_of(F.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2), gp2), S.settles(S.seen(rest, 1n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(F.u_of(tock(t, ks, h, u)))), R.Rate{gn2, gp2}, owe(Nat.is_le(5n, l2_of(F.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2)), d2))))

# Fair can be used once only, so the two counts are read off it by cases.
def both_settle(a: Bool, b: Bool, +r1: R.Rate, +r2: R.Rate, +w: +List<S.Haul>, +m: B.Plant, +s: B.State,
  +e1: {S.settles(S.seen(w, 0n, m, s), r1, 0n) == a : Bool}, +e2: {S.settles(S.seen(w, 1n, m, s), r2, 0n) == b : Bool}, fair: S.Fair([r1, r2], w, m, s)) -> M.Both(M.Yes(a), M.Yes(b)):
  match a:
    case False{}:
      Empty.absurd(M.Both(M.Yes(False{}), M.Yes(b)), S.broke_never(r1, S.seen(w, 0n, m, s), e1, fair(0n)))
    case True{}:
      match b:
        case False{}:
          Empty.absurd(M.Both(M.Yes(True{}), M.Yes(False{})), S.broke_never(r2, S.seen(w, 1n, m, s), e2, fair(1n)))
        case True{}:
          ({==}, {==})

def owes_fair(+w: +List<S.Haul>, +t: M.Timing, +ks: +List<F.Which>, +q1: R.Rate, +q2: R.Rate, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +u: F.U, fair: S.Fair([R.Rate{gn1, gp1}, R.Rate{gn2, gp2}], w, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(u))) ->
    Owes(w, t, ks, gn1, gp1, gn2, gp2, 0n, 0n, u):
  +e = {both_settle(S.settles(S.seen(w, 0n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(u)), R.Rate{gn1, gp1}, 0n), S.settles(S.seen(w, 1n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(u)), R.Rate{gn2, gp2}, 0n), R.Rate{gn1, gp1}, R.Rate{gn2, gp2}, w, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(u), {==}, {==}, fair) : M.Both(M.Yes(S.settles(S.seen(w, 0n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(u)), R.Rate{gn1, gp1}, 0n)), M.Yes(S.settles(S.seen(w, 1n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(u)), R.Rate{gn2, gp2}, 0n)))}
  owes_of(w, t, ks, q1, q2, gn1, gp1, gn2, gp2, 0n, 0n, u, T.first(M.Yes(S.settles(S.seen(w, 0n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(u)), R.Rate{gn1, gp1}, 0n)), M.Yes(S.settles(S.seen(w, 1n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(u)), R.Rate{gn2, gp2}, 0n)), e), T.second(M.Yes(S.settles(S.seen(w, 0n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(u)), R.Rate{gn1, gp1}, 0n)), M.Yes(S.settles(S.seen(w, 1n, plant_of(F.gain_of(t), F.full_of(t), ks, q1, q2), F.state(u)), R.Rate{gn2, gp2}, 0n)), e))

# ---- From the start of the print ----

def beh0(+w: +List<S.Haul>, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +h3: M.Yes(F.has3(ks)), +sup1: Le(Nat.mul(kd, 1n+gp1), Nat.mul(40n, Nat.mul(md, gn1))), +sup2: Le(Nat.mul(kd, 1n+gp2), Nat.mul(20n, Nat.mul(md, gn2))), +md1: Le(1n, md), +kdmd: Le(kd, md), +ow: Owes(w, t, ks, gn1, gp1, gn2, gp2, 0n, 0n, F.u0())) ->
    Le(Nat.mul(kd, S.ticks(w)), Nat.add(Nat.mul(md, works(w, t, ks, F.u0())), Nat.mul(71n, md))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{71n, T.V{2n}}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.V{3n}}, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{70n, T.V{2n}}}], [Nat.mul(kd, S.ticks(w)), Nat.mul(md, works(w, t, ks, F.u0())), md, Nat.mul(md, 70n)], (beh(w, t, kd, md, ks, gn1, gp1, gn2, gp2, 0n, 0n, 39n, 70n, 0n, F.u0(), h3, sup1, sup2, md1, kdmd, inv0(t, md, 1n+gp1, 1n+gp2, md1), ow, step_of_w(w, t, kd, md, ks, gn1, gp1, gn2, gp2, 0n, 0n, 39n, 70n, 0n, F.u0(), h3, sup1, sup2, md1, kdmd, inv0(t, md, 1n+gp1, 1n+gp2, md1), ow)), (A.le_of_eq(Nat.mul(md, 70n), Nat.mul(70n, md), A.mul_comm(md, 70n)), Unit{})), {==})

def sel0(+w: +List<S.Haul>, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +h3: M.Yes(F.has3(ks)), +sup1: Le(Nat.mul(kd, 1n+gp1), Nat.mul(40n, Nat.mul(md, gn1))), +sup2: Le(Nat.mul(kd, 1n+gp2), Nat.mul(20n, Nat.mul(md, gn2))), +md1: Le(1n, md), +kdmd: Le(kd, md), +ow: Owes(w, M.Nominal{}, ks, gn1, gp1, gn2, gp2, 0n, 0n, F.u0())) ->
    Le(works(w, M.Nominal{}, ks, F.u0()), Nat.add(Nat.mul(40n, sells(w, M.Nominal{}, ks, F.u0())), 79n)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{40n, T.V{1n}}, T.K{79n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.Plus{T.Times{40n, T.V{1n}}, T.K{40n}}, T.K{39n}}}], [works(w, M.Nominal{}, ks, F.u0()), sells(w, M.Nominal{}, ks, F.u0())], (sel(w, kd, md, ks, gn1, gp1, gn2, gp2, 0n, 0n, 39n, 70n, 0n, F.u0(), h3, sup1, sup2, md1, kdmd, inv0(M.Nominal{}, md, 1n+gp1, 1n+gp2, md1), ow, step_of_w(w, M.Nominal{}, kd, md, ks, gn1, gp1, gn2, gp2, 0n, 0n, 39n, 70n, 0n, F.u0(), h3, sup1, sup2, md1, kdmd, inv0(M.Nominal{}, md, 1n+gp1, 1n+gp2, md1), ow)), Unit{}), {==})

# ---- The claim ----

def half(+x: Nat, +y: Nat, c: Bool, +e: {Nat.is_le(x, y) == c : Bool}, +h: Le(Nat.add(x, x), 1n+Nat.add(y, y))) -> Le(x, y):
  match c:
    case True{}:
      e
    case False{}:
      Empty.absurd(Le(x, y), A.true_false(Equal.sym(Bool, False{}, True{}, 
        T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.V{0n}}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.V{1n}}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{0n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{0n}}], [x, y], (h, (A.succ_le_of_lt(y, x, A.lt_of_le_false(x, y, e)), (A.succ_le_of_lt(y, x, A.lt_of_le_false(x, y, e)), Unit{}))), {==}))))

# Work into silicon, from smelter ticks to items: 225 (1 + p) covers what is lost.
def end_N(+a: Nat, +p: Nat, +n: Nat, +w: Nat, +s: Nat, +h1: Le(Nat.mul(Nat.mul(2n, a), n), Nat.add(Nat.mul(Nat.mul(3n, 1n+p), w), Nat.mul(71n, Nat.mul(3n, 1n+p)))), +h2: Le(w, Nat.add(Nat.mul(40n, s), 79n))) ->
    Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, s)), Nat.mul(225n, 1n+p))):
  +h3 = {A.le_trans(Nat.mul(1n+p, w), Nat.mul(1n+p, Nat.add(Nat.mul(40n, s), 79n)), Nat.add(Nat.mul(40n, Nat.mul(1n+p, s)), Nat.mul(79n, 1n+p)), A.mul_le_mul_l(1n+p, w, Nat.add(Nat.mul(40n, s), 79n), h2),
    T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{40n, T.V{1n}}, T.Times{79n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{3n}, T.Times{40n, T.V{1n}}}, T.Claim{T.V{4n}, T.Times{79n, T.V{2n}}}], [Nat.mul(1n+p, Nat.add(Nat.mul(40n, s), 79n)), Nat.mul(1n+p, s), 1n+p, Nat.mul(1n+p, Nat.mul(40n, s)), Nat.mul(1n+p, 79n)], (A.le_of_eq(Nat.mul(1n+p, Nat.add(Nat.mul(40n, s), 79n)), Nat.add(Nat.mul(1n+p, Nat.mul(40n, s)), Nat.mul(1n+p, 79n)), A.mul_add(1n+p, Nat.mul(40n, s), 79n)), (A.le_of_eq(Nat.mul(1n+p, Nat.mul(40n, s)), Nat.mul(40n, Nat.mul(1n+p, s)), R.mul_left(1n+p, 40n, s)), (A.le_of_eq(Nat.mul(1n+p, 79n), Nat.mul(79n, 1n+p), A.mul_comm(1n+p, 79n)), Unit{}))), {==})) : Le(Nat.mul(1n+p, w), Nat.add(Nat.mul(40n, Nat.mul(1n+p, s)), Nat.mul(79n, 1n+p)))}
  +h4 = {half(Nat.mul(a, n), Nat.add(Nat.mul(60n, Nat.mul(1n+p, s)), Nat.mul(225n, 1n+p)), Nat.is_le(Nat.mul(a, n), Nat.add(Nat.mul(60n, Nat.mul(1n+p, s)), Nat.mul(225n, 1n+p))), {==},
    T.lin(T.Claim{T.Plus{T.V{0n}, T.V{0n}}, T.Plus{T.K{1n}, T.Plus{T.Plus{T.Times{60n, T.V{1n}}, T.Times{225n, T.V{2n}}}, T.Plus{T.Times{60n, T.V{1n}}, T.Times{225n, T.V{2n}}}}}}, [T.Claim{T.Times{2n, T.V{0n}}, T.Plus{T.Times{213n, T.V{2n}}, T.Times{3n, T.V{3n}}}}, T.Claim{T.Times{3n, T.V{3n}}, T.Times{3n, T.Plus{T.Times{40n, T.V{1n}}, T.Times{79n, T.V{2n}}}}}], [Nat.mul(a, n), Nat.mul(1n+p, s), 1n+p, Nat.mul(1n+p, w)], ({T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Plus{T.Times{213n, T.V{1n}}, T.Times{3n, T.V{2n}}}}, [T.Claim{T.Times{2n, T.V{0n}}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.Times{71n, T.Times{3n, T.V{1n}}}}}, T.Claim{T.V{4n}, T.Times{3n, T.V{2n}}}], [Nat.mul(a, n), 1n+p, Nat.mul(1n+p, w), Nat.mul(Nat.mul(2n, a), n), Nat.mul(Nat.mul(3n, 1n+p), w)], (A.le_of_eq(Nat.mul(2n, Nat.mul(a, n)), Nat.mul(Nat.mul(2n, a), n), Equal.sym(Nat, Nat.mul(Nat.mul(2n, a), n), Nat.mul(2n, Nat.mul(a, n)), A.mul_assoc(2n, a, n))), (h1, (A.le_of_eq(Nat.mul(Nat.mul(3n, 1n+p), w), Nat.mul(3n, Nat.mul(1n+p, w)), A.mul_assoc(3n, 1n+p, w)), Unit{}))), {==}) : Le(Nat.mul(2n, Nat.mul(a, n)), Nat.add(Nat.mul(213n, 1n+p), Nat.mul(3n, Nat.mul(1n+p, w))))}, (A.mul_le_mul_l(3n, Nat.mul(1n+p, w), Nat.add(Nat.mul(40n, Nat.mul(1n+p, s)), Nat.mul(79n, 1n+p)), h3), Unit{})), {==})) :
      Le(Nat.mul(a, n), Nat.add(Nat.mul(60n, Nat.mul(1n+p, s)), Nat.mul(225n, 1n+p)))}
  %Equal.sym(Nat, Nat.mul(1n, s), s, A.one_mul(s)) : Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), _), Nat.mul(225n, 1n+p)))
  %Equal.sym(Nat, Nat.mul(Nat.mul(60n, 1n+p), s), Nat.mul(60n, Nat.mul(1n+p, s)), A.mul_assoc(60n, 1n+p, s)) : Le(Nat.mul(a, n), Nat.add(_, Nat.mul(225n, 1n+p)))
  h4

# The same for the work itself: 71 lost ticks at most, in units of the labour.
def end_F(+a: Nat, +p: Nat, +n: Nat, +w: Nat, +h1: Le(Nat.mul(Nat.mul(2n, a), n), Nat.add(Nat.mul(Nat.mul(3n, 1n+p), w), Nat.mul(71n, Nat.mul(3n, 1n+p))))) ->
    Le(Nat.mul(Nat.mul(40n, a), n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, w)), Nat.mul(20n, Nat.mul(71n, Nat.mul(3n, 1n+p))))):
  %Equal.sym(Nat, Nat.mul(1n, w), w, A.one_mul(w)) : Le(Nat.mul(Nat.mul(40n, a), n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), _), Nat.mul(20n, Nat.mul(71n, Nat.mul(3n, 1n+p)))))
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{20n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{20n, T.V{2n}}, T.Times{60n, T.V{3n}}}}, T.Claim{T.Times{60n, T.V{3n}}, T.V{1n}}], [Nat.mul(Nat.mul(40n, a), n), Nat.mul(Nat.mul(60n, 1n+p), w), Nat.mul(71n, Nat.mul(3n, 1n+p)), Nat.mul(1n+p, w)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{20n, T.V{1n}}, T.Times{60n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Times{40n, T.V{3n}}}, T.Claim{T.Times{20n, T.Times{2n, T.V{3n}}}, T.Times{20n, T.Plus{T.V{4n}, T.V{1n}}}}, T.Claim{T.Times{20n, T.V{4n}}, T.Times{20n, T.Times{3n, T.V{2n}}}}], [Nat.mul(Nat.mul(40n, a), n), Nat.mul(71n, Nat.mul(3n, 1n+p)), Nat.mul(1n+p, w), Nat.mul(a, n), Nat.mul(Nat.mul(3n, 1n+p), w)], (A.le_of_eq(Nat.mul(Nat.mul(40n, a), n), Nat.mul(40n, Nat.mul(a, n)), A.mul_assoc(40n, a, n)), (A.mul_le_mul_l(20n, Nat.mul(2n, Nat.mul(a, n)), Nat.add(Nat.mul(Nat.mul(3n, 1n+p), w), Nat.mul(71n, Nat.mul(3n, 1n+p))),
      (%A.mul_assoc(2n, a, n) : Le(_, Nat.add(Nat.mul(Nat.mul(3n, 1n+p), w), Nat.mul(71n, Nat.mul(3n, 1n+p)))); h1)), (A.mul_le_mul_l(20n, Nat.mul(Nat.mul(3n, 1n+p), w), Nat.mul(3n, Nat.mul(1n+p, w)), A.le_of_eq(Nat.mul(Nat.mul(3n, 1n+p), w), Nat.mul(3n, Nat.mul(1n+p, w)), A.mul_assoc(3n, 1n+p, w))), Unit{}))), {==}) : Le(Nat.mul(Nat.mul(40n, a), n), Nat.add(Nat.mul(20n, Nat.mul(71n, Nat.mul(3n, 1n+p))), Nat.mul(60n, Nat.mul(1n+p, w))))}, (A.le_of_eq(Nat.mul(60n, Nat.mul(1n+p, w)), Nat.mul(Nat.mul(60n, 1n+p), w), Equal.sym(Nat, Nat.mul(Nat.mul(60n, 1n+p), w), Nat.mul(60n, Nat.mul(1n+p, w)), A.mul_assoc(60n, 1n+p, w))), Unit{})), {==})

# The guarantee of an inlet, its last field: per_tick(R.Rate{n, d}) is R.Rate{n, sixty(d)}.
def sixty(+d: Nat) -> Nat:
  Nat.add(d, Nat.mul(59n, 1n+d))

def guard(+cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat) -> +List<R.Rate>:
  [R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})]

# cn, cd, sn, sd: what the print is connected for. en, ed, fn, fd: what is guaranteed.
def runs_N.at(+w: +List<S.Haul>, +l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{a, p}, R.Rate{en, ed}), +hs: R.Le(R.scale(2n, R.Rate{a, p}), R.Rate{fn, fd}), +le: R.Le(R.Rate{a, p}, Tb.most(1n)),
  +ow: Owes(w, M.Nominal{}, F.order_of(l), en, sixty(ed), fn, sixty(fd), 0n, 0n, F.u0())) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, S.gained(~B.silicon, w, plant_of(F.gain_of(M.Nominal{}), F.full_of(M.Nominal{}), F.order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), F.state(F.u0())))), Nat.mul(225n, 1n+p))):
  %Equal.sym(Nat, S.gained(~B.silicon, w, plant_of(F.gain_of(M.Nominal{}), F.full_of(M.Nominal{}), F.order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), F.state(F.u0())), sells(w, M.Nominal{}, F.order_of(l), F.u0()), gain_sil(w, F.order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), F.u0())) :
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, _)), Nat.mul(225n, 1n+p)))
  A.covers_of_le(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, sells(w, M.Nominal{}, F.order_of(l), F.u0()))), Nat.mul(225n, 1n+p)), end_N(a, p, S.ticks(w), works(w, M.Nominal{}, F.order_of(l), F.u0()), sells(w, M.Nominal{}, F.order_of(l), F.u0()), beh0(w, M.Nominal{}, Nat.mul(2n, a), Nat.mul(3n, 1n+p), F.order_of(l), en, sixty(ed), fn, sixty(fd), F.order_has3(l), F.sup_coal(a, p, en, ed, hc), F.sup_sand(a, p, fn, fd, hs), T.lin(T.Claim{T.K{1n}, T.Times{3n, T.Plus{T.K{1n}, T.V{0n}}}}, [], [p], Unit{}, {==}), F.rate_fits(a, p, le), ow), sel0(w, Nat.mul(2n, a), Nat.mul(3n, 1n+p), F.order_of(l), en, sixty(ed), fn, sixty(fd), F.order_has3(l), F.sup_coal(a, p, en, ed, hc), F.sup_sand(a, p, fn, fd, hs), T.lin(T.Claim{T.K{1n}, T.Times{3n, T.Plus{T.K{1n}, T.V{0n}}}}, [], [p], Unit{}, {==}), F.rate_fits(a, p, le), ow)))

def runs_N(+l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{a, p}, R.Rate{en, ed}), +hs: R.Le(R.scale(2n, R.Rate{a, p}), R.Rate{fn, fd}), +le: R.Le(R.Rate{a, p}, Tb.most(1n))) ->
    S.sure_from(~B.silicon, R.per_tick(R.Rate{a, p}), 1n, guard(en, ed, fn, fd), B.init(B.Job{F.p4x2(cn, cd, sn, sd), M.Nominal{}, l})):
  %Equal.sym(B.Live, B.init(B.Job{F.p4x2(cn, cd, sn, sd), M.Nominal{}, l}), F.emb(F.run0(M.Nominal{}, l, cn, cd, sn, sd)), F.init_eq(M.Nominal{}, l, cn, cd, sn, sd)) : S.sure_from(~B.silicon, R.per_tick(R.Rate{a, p}), 1n, guard(en, ed, fn, fd), _)
  (Nat.mul(225n, 1n+p), +w => fair => runs_N.at(w, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, le,
    owes_fair(w, M.Nominal{}, F.order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), en, sixty(ed), fn, sixty(fd), F.u0(), fair)))

def runs_F.at(+w: +List<S.Haul>, +l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{a, p}, R.Rate{en, ed}), +hs: R.Le(R.scale(2n, R.Rate{a, p}), R.Rate{fn, fd}), +le: R.Le(R.Rate{a, p}, Tb.most(1n)),
  +ow: Owes(w, M.Float{}, F.order_of(l), en, sixty(ed), fn, sixty(fd), 0n, 0n, F.u0())) ->
    I.covers(Nat.mul(Nat.mul(40n, a), S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, S.gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), w, plant_of(F.gain_of(M.Float{}), F.full_of(M.Float{}), F.order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), F.state(F.u0())))), Nat.mul(20n, Nat.mul(71n, Nat.mul(3n, 1n+p))))):
  %Equal.sym(Nat, S.gained(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), w, plant_of(F.gain_of(M.Float{}), F.full_of(M.Float{}), F.order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), F.state(F.u0())), works(w, M.Float{}, F.order_of(l), F.u0()), gain_work(w, F.order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), F.u0())) :
    I.covers(Nat.mul(Nat.mul(40n, a), S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, _)), Nat.mul(20n, Nat.mul(71n, Nat.mul(3n, 1n+p)))))
  A.covers_of_le(Nat.mul(Nat.mul(40n, a), S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, works(w, M.Float{}, F.order_of(l), F.u0()))), Nat.mul(20n, Nat.mul(71n, Nat.mul(3n, 1n+p)))), end_F(a, p, S.ticks(w), works(w, M.Float{}, F.order_of(l), F.u0()), beh0(w, M.Float{}, Nat.mul(2n, a), Nat.mul(3n, 1n+p), F.order_of(l), en, sixty(ed), fn, sixty(fd), F.order_has3(l), F.sup_coal(a, p, en, ed, hc), F.sup_sand(a, p, fn, fd, hs), T.lin(T.Claim{T.K{1n}, T.Times{3n, T.Plus{T.K{1n}, T.V{0n}}}}, [], [p], Unit{}, {==}), F.rate_fits(a, p, le), ow)))

def runs_F(+l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{a, p}, R.Rate{en, ed}), +hs: R.Le(R.scale(2n, R.Rate{a, p}), R.Rate{fn, fd}), +le: R.Le(R.Rate{a, p}, Tb.most(1n))) ->
    S.sure_from(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), R.per_tick(T.labour(R.Rate{a, p})), 1n, guard(en, ed, fn, fd), B.init(B.Job{F.p4x2(cn, cd, sn, sd), M.Float{}, l})):
  %Equal.sym(B.Live, B.init(B.Job{F.p4x2(cn, cd, sn, sd), M.Float{}, l}), F.emb(F.run0(M.Float{}, l, cn, cd, sn, sd)), F.init_eq(M.Float{}, l, cn, cd, sn, sd)) : S.sure_from(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), R.per_tick(T.labour(R.Rate{a, p})), 1n, guard(en, ed, fn, fd), _)
  (Nat.mul(20n, Nat.mul(71n, Nat.mul(3n, 1n+p))), +w => fair => runs_F.at(w, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, le,
    owes_fair(w, M.Float{}, F.order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), en, sixty(ed), fn, sixty(fd), F.u0(), fair)))

def one_steady(r: R.Rate, c: R.Rate, s: R.Rate, gc: R.Rate, gd: R.Rate, +l: B.Luck, +le: R.Le(r, Tb.most(1n)), +g: KU.Enough(Tb.base_of(Tb.chosen(1n)), r, gc, gd)) ->
    AU.SteadyAny(KU.begin(Tb.chosen(1n), c, s, M.Nominal{}, l), KU.begin(Tb.chosen(1n), c, s, M.Float{}, l), r, S.asked(Tb.made(Tb.chosen(1n), gc, gd))):
  match r c s gc gd:
    case R.Rate{+a, +p} R.Rate{+cn, +cd} R.Rate{+sn, +sd} R.Rate{+en, +ed} R.Rate{+fn, +fd}:
      (+h1, +h2) = g
      (+hc, +hs) = h1
      (runs_N(l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, le), runs_F(l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, le))

# The 4x2 for one smelter, at any rate up to 1.5 silicon a second, keeps up for
# every arrival pattern of coal and sand that keeps the guarantee, for every luck.
law one_any:
  AU.AnyUp(Tb.chosen(1n), Tb.rate(Tb.units_at(1n)))

def one_any():
  +r => +some => +le => +c => +s => +h => +gc => +gd => +g => +fit => +l =>
    one_steady(r, c, s, gc, gd, l, R.trans(r, Tb.rate(Tb.units_at(1n)), Tb.most(1n), le, {==}), g)
