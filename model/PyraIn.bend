import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PyraLine.bend as Li
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# A belt that brings one item to a maker: its place in the list of states and its
# item's inequality together, and what a visit does to both. For any print.
# Written by explore/pyratite/fill.py from explore/pyratite/src_bend.

# Only an empty belt is idle, and it has its rearmost item at the end.
def Dry(b: Li.Pos, +low: U32, +nap: Nat) -> Data:
  match b:
    case Li.P0{}:
      M.Both({low == M.one() : U32}, T.Le(nap, 60n))
    case b:
      {nap == 0n : Nat}

def Clear(v: Li.Slid) -> Data:
  match v:
    case Li.Slid{Li.P0{}, low, g}:
      {low == M.one() : U32}
    case Li.Slid{b, low, g}:
      Unit

def clear_stay(b: Li.Pos, +speed: U32) -> Clear(Li.stay(b, speed)):
  match b:
    case Li.P0{}:
      {==}
    case Li.P1{h0}:
      Unit{}
    case Li.P2{h0, h1}:
      Unit{}
    case Li.P3{h0, h1, h2}:
      Unit{}

def clear_pass(b: Li.Pos, +speed: U32) -> Clear(Li.pass(b, speed)):
  match b:
    case Li.P0{}:
      {==}
    case Li.P1{p}:
      {==}
    case Li.P2{p, q}:
      Unit{}
    case Li.P3{p, q, r}:
      Unit{}

def dry(b: Li.Pos, +low: U32, +g: Bool, +c: Clear(Li.Slid{b, low, g})) -> Dry(b, low, 0n):
  match b:
    case Li.P0{}:
      (c, {==})
    case Li.P1{p}:
      {==}
    case Li.P2{p, q}:
      {==}
    case Li.P3{p, q, r}:
      {==}

# a: how many the maker holds. u: visits still to come in this tick.
def In(+rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +nap: Nat) -> Data:
  Sigma<&2, &2, Nat, w => M.Both(Ta.K(rs, b, low, w), M.Both(Su.Item(N, q, C, E, R, a, Li.count(b), lag, w, u), Dry(b, low, nap)))>

def In_s(s: Li.Slid, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat) -> Data:
  match s:
    case Li.Slid{b, low, gone}:
      In(rs, N, q, C, E, R, lag, a, u, b, low, 0n)

def left(s: Li.Slid) -> Nat:
  match s:
    case Li.Slid{b, low, gone}:
      Li.count(b)

def in_slid(s: Li.Slid, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +w: Nat, +n: Nat, +k: Ta.Slid_k(s, rs, w), +e: {n == left(s) : Nat}, +c: Clear(s), +i: Su.Item(N, q, C, E, R, a, n, lag, w, u)) -> In_s(s, rs, N, q, C, E, R, lag, a, u):
  match s:
    case Li.Slid{+b, +low, +gone}:
      (w, (k, ((%e : Su.Item(N, q, C, E, R, a, _, lag, w, u); i), dry(b, low, gone, c))))

def stay_left(b: Li.Pos, +speed: U32) -> {Li.count(b) == left(Li.stay(b, speed)) : Nat}:
  match b:
    case Li.P0{}:
      {==}
    case Li.P1{p}:
      {==}
    case Li.P2{p, q}:
      {==}
    case Li.P3{p, q, r}:
      {==}

def pass_left(b: Li.Pos, +speed: U32) -> {A.pred(Li.count(b)) == left(Li.pass(b, speed)) : Nat}:
  match b:
    case Li.P0{}:
      {==}
    case Li.P1{p}:
      {==}
    case Li.P2{p, q}:
      {==}
    case Li.P3{p, q, r}:
      {==}

def full_count(b: Li.Pos, +n: M.Yes(Li.some(b))) -> {Li.count(b) == 1n+A.pred(Li.count(b)) : Nat}:
  match b:
    case Li.P0{}:
      Empty.absurd({0n == 1n : Nat}, M.clash(n))
    case Li.P1{p}:
      {==}
    case Li.P2{p, q}:
      {==}
    case Li.P3{p, q, r}:
      {==}

def most_three(b: Li.Pos) -> T.Le(Li.count(b), 3n):
  match b:
    case Li.P0{}:
      {==}
    case Li.P1{p}:
      {==}
    case Li.P2{p, q}:
      {==}
    case Li.P3{p, q, r}:
      {==}

# ---- A visit ----

# The front item isn't there yet.
def in_on(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +nap: Nat,
  +e: T.Le(E, Nat.mul(5n, q)), i: In(rs, N, q, C, E, R, lag, a, 1n+u, b, low, nap), +h: M.No(Li.at_end(b, speed))) -> In_s(Li.stay(b, speed), rs, N, q, C, E, R, lag, a, u):
  (+w, r) = i
  (+k, r2) = r
  (+it, dr) = r2
  in_slid(Li.stay(b, speed), rs, N, q, C, E, R, lag, a, u, Nat.sub(w, 1n), Li.count(b), Ta.k_on(rs, speed, most, True{}, ok, b, low, w, k, h), stay_left(b, speed), clear_stay(b, speed), Su.item_on(N, q, C, E, R, a, Li.count(b), lag, w, u, it, e))

# The maker takes it.
def in_pass(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +nap: Nat,
  +e: T.Le(E, Nat.mul(5n, q)), i: In(rs, N, q, C, E, R, lag, a, 1n+u, b, low, nap), +n: M.Yes(Li.some(b)), +h: M.Yes(Li.at_end(b, speed))) -> In_s(Li.pass(b, speed), rs, N, q, C, E, R, lag, 1n+a, u):
  (+w, r) = i
  (+k, r2) = r
  (+it, dr) = r2
  in_slid(Li.pass(b, speed), rs, N, q, C, E, R, lag, 1n+a, u, Nat.sub(w, 1n), A.pred(Li.count(b)), Ta.k_pass(rs, speed, most, True{}, ok, b, low, w, k, h), pass_left(b, speed), clear_pass(b, speed),
    Su.item_pass(N, q, C, E, R, a, A.pred(Li.count(b)), lag, w, u, (%full_count(b, n) : Su.Item(N, q, C, E, R, a, _, lag, w, 1n+u); it), e))

# The maker is full.
def in_held(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +nap: Nat,
  i: In(rs, N, q, C, E, R, lag, a, 1n+u, b, low, nap), +n: M.Yes(Li.some(b)), +full: T.Le(10n, a), +top: Nat, +t: T.Le(lag, Nat.add(top, N)),
  +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(16n, q), C))) -> In_s(Li.stay(b, speed), rs, N, q, C, E, R, lag, a, u):
  (+w, r) = i
  (+k, r2) = r
  (+it, dr) = r2
  in_slid(Li.stay(b, speed), rs, N, q, C, E, R, lag, a, u, most, Li.count(b), Ta.k_held(rs, speed, most, True{}, ok, b, low, w, k, {==}), stay_left(b, speed), clear_stay(b, speed),
    (%Equal.sym(Nat, Li.count(b), 1n+A.pred(Li.count(b)), full_count(b, n)) : Su.Item(N, q, C, E, R, a, _, lag, most, u);
      Su.item_held(N, q, C, E, R, a, A.pred(Li.count(b)), lag, w, u, (%full_count(b, n) : Su.Item(N, q, C, E, R, a, _, lag, w, 1n+u); it), top, most, most, full, t, A.le_refl(most), h5, h4)))

# An empty belt is idle once more.
def in_nap(+rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +low: U32, +nap: Nat, +to: Nat, +e: T.Le(E, Nat.mul(5n, q)), i: In(rs, N, q, C, E, R, lag, a, 1n+u, Li.P0{}, low, nap), +o: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +o2: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +g: T.Le(to, 60n)) ->
    In(rs, N, q, C, E, R, lag, a, u, Li.P0{}, M.one(), to):
  (+w, r) = i
  (+k, r2) = r
  (+it, dr) = r2
  (Nat.sub(w, 1n), ((Ta.Ix{0n, 0n}, (o, (%Equal.sym(Nat, Ta.wait(rs, Ta.Ix{0n, 0n}), 0n, o2) : T.Le(_, Nat.sub(w, 1n)); A.zero_le(Nat.sub(w, 1n))))), (Su.item_on(N, q, C, E, R, a, 0n, lag, w, u, it, e), ({==}, g))))

# ---- The maker's visit ----

def in_work(+rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +D: Nat, +old: Nat, +old_a: Nat,
  i: In(rs, N, q, C, E, old, lag, old_a, u, b, low, nap), +g: T.Le(Nat.add(Nat.mul(old_a, q), old), Nat.add(D, Nat.add(Nat.mul(a, q), R)))) -> In(rs, N, q, C, E, R, Nat.sub(lag, D), a, u, b, low, nap):
  (+w, r) = i
  (+k, r2) = r
  (+it, dr) = r2
  (w, (k, (Su.item_work(N, q, C, E, R, a, Li.count(b), lag, w, u, D, old, old_a, it, g), dr)))

def in_idle(+rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +nap: Nat, i: In(rs, N, q, C, E, R, lag, a, u, b, low, nap), +e: T.Le(E, Nat.mul(5n, q)),
  +few: Nat, +top: Nat, +most: Nat, +ha: T.Le(a, few), +hr: T.Le(R, most), +h: T.Le(Nat.add(Nat.mul(few, q), Nat.add(Nat.mul(8n, q), Nat.add(most, C))), top)) -> T.Le(lag, top):
  (+w, r) = i
  (+k, r2) = r
  (+it, dr) = r2
  Su.item_idle(N, q, C, E, R, a, Li.count(b), lag, w, u, it, e, few, top, most, ha, most_three(b), hr, h)
