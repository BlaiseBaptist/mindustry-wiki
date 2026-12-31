import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./MultiOne.bend as On
import ./MultiRows.bend as Ro
import ./MultiSteps.bend as Se
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# The conveyor that takes the graphite of a multi-press: at the end of a craft it
# holds one graphite at most, and the last one is far enough on for two more.
# Written by explore/multi/fill.py from explore/multi/src.
#
# R: ticks that surely pass before the one that ends the craft. u: visits still to
# come in this tick. Within R + u visits the belt is free.

@def F = ~Ro.fair
@def FR = Ro.free(b, low) || Nat.is_lt(0n, n)
@def F2 = Ta.imp(Ro.free(b, low), Ta.at(rs, z, Li.push(Li.push(b)), low) && Nat.is_le(Ta.wait(rs, z), 29n))
@def F3 = Bool.not(U32.is_le(M.one(), Li.second(b, On.slow())))
@def F4 = Ta.imp(Li.at_end(b, On.slow()), Ta.slid_at(Li.pass(b, On.slow()), rs, x, Nat.sub(n, 1n)))
@def F5 = Ta.imp(Bool.not(Li.at_end(b, On.slow())), Ta.slid_at(Li.stay(b, On.slow()), rs, x, Nat.sub(n, 1n)))
@def FP = +rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +n: Nat, +x: Ta.Ix, +y: Ta.Ix, +z: Ta.Ix, +f: M.Yes(Ro.fair(Ta.Row{b, low, n, x, y, z}, rs))
@def ROW = rs, b, low, Ta.wait(rs, i), Ta.go_in(Ta.look(rs, i)), Ta.held_in(Ta.look(rs, i)), Ta.more_in(Ta.look(rs, i)), Ro.row(@F, rs, ok, i, b, low, h)

def Out(+rs: +List<Ta.Page>, +R: Nat, +u: Nat, +b: Li.Pos, +low: U32, +nap: Nat) -> Data:
  Sigma<&2, &2, Nat, w => M.Both(Ta.K(rs, b, low, w), M.Both(T.Le(w, Nat.add(R, u)), In.Dry(b, low, nap)))>

def Out_b(x: On.Bt, +rs: +List<Ta.Page>, +R: Nat, +u: Nat) -> Data:
  match x:
    case On.Bt{b, low, nap}:
      Out(rs, R, u, b, low, nap)

def fair1(@FP) -> M.Yes(@FR):
  M.left(@FR, @F2 && (@F3 && (@F4 && @F5)), f)

def fair2(@FP) -> M.Yes(@F2):
  M.left(@F2, @F3 && (@F4 && @F5), M.right(@FR, @F2 && (@F3 && (@F4 && @F5)), f))

def fair345(@FP) -> M.Yes(@F3 && (@F4 && @F5)):
  M.right(@F2, @F3 && (@F4 && @F5), M.right(@FR, @F2 && (@F3 && (@F4 && @F5)), f))

def fair3(@FP) -> M.Yes(@F3):
  M.left(@F3, @F4 && @F5, fair345(rs, b, low, n, x, y, z, f))

def fair4(@FP) -> M.Yes(@F4):
  M.left(@F4, @F5, M.right(@F3, @F4 && @F5, fair345(rs, b, low, n, x, y, z, f)))

def fair5(@FP) -> M.Yes(@F5):
  M.right(@F4, @F5, M.right(@F3, @F4 && @F5, fair345(rs, b, low, n, x, y, z, f)))

# ---- A visit ----

def fix(+w: Nat, +v: Nat, +h: T.Le(Nat.sub(w, 1n), Nat.sub(1n+v, 1n))) -> T.Le(Nat.sub(w, 1n), v):
  %Ta.sub_none(v) : T.Le(Nat.sub(w, 1n), _)
  h

def less(+w: Nat, +R: Nat, +u: Nat, +h: T.Le(w, Nat.add(R, 1n+u))) -> T.Le(Nat.sub(w, 1n), Nat.add(R, u)):
  fix(w, Nat.add(R, u), Ta.pred_le(w, 1n+Nat.add(R, u), @lin{{ w <= 1 + (R + u) ||| w <= R + (1 + u) :: h }}))

def Out_s(s: Li.Slid, +rs: +List<Ta.Page>, +R: Nat, +u: Nat) -> Data:
  match s:
    case Li.Slid{b, low, gone}:
      Out(rs, R, u, b, low, 0n)

def slid(s: Li.Slid, +rs: +List<Ta.Page>, +R: Nat, +u: Nat, +w: Nat, k: Ta.Slid_k(s, rs, w), c: In.Clear(s), +h: T.Le(w, Nat.add(R, u))) -> Out_s(s, rs, R, u):
  match s:
    case Li.Slid{+b, +low, +gone}:
      (w, (k, (h, In.dry(b, low, gone, c))))

def second(+rs: +List<Ta.Page>, +ok: M.Yes(Ro.pages(@F, rs, rs)), +R: Nat, +u: Nat, +b: Li.Pos, +low: U32, +nap: Nat, o: Out(rs, R, u, b, low, nap)) -> M.No(U32.is_le(M.one(), Li.second(b, On.slow()))):
  (+w, r) = o
  (k, r2) = r
  (+i, p) = k
  (+h, e) = p
  Ta.yes_not(U32.is_le(M.one(), Li.second(b, On.slow())), fair3(@ROW))

def out_on(+rs: +List<Ta.Page>, +ok: M.Yes(Ro.pages(@F, rs, rs)), +R: Nat, +u: Nat, +b: Li.Pos, +low: U32, +nap: Nat, o: Out(rs, R, 1n+u, b, low, nap), +n: M.No(Li.at_end(b, On.slow()))) -> Out_s(Li.stay(b, On.slow()), rs, R, u):
  (+w, r) = o
  (k, r2) = r
  (+i, p) = k
  (+h, +e) = p
  (+wR, dr) = r2
  slid(Li.stay(b, On.slow()), rs, R, u, Nat.sub(Ta.wait(rs, i), 1n),
    Ta.slid_k(Li.stay(b, On.slow()), rs, Ta.go_in(Ta.look(rs, i)), Nat.sub(Ta.wait(rs, i), 1n),
      Ta.use(Bool.not(Li.at_end(b, On.slow())), Ta.slid_at(Li.stay(b, On.slow()), rs, Ta.go_in(Ta.look(rs, i)), Nat.sub(Ta.wait(rs, i), 1n)), fair5(@ROW), Ta.not_yes(Li.at_end(b, On.slow()), n))),
    In.clear_stay(b, On.slow()), A.le_trans(Nat.sub(Ta.wait(rs, i), 1n), Nat.sub(w, 1n), Nat.add(R, u), Ta.pred_le(Ta.wait(rs, i), w, e), less(w, R, u, wR)))

def out_pass(+rs: +List<Ta.Page>, +ok: M.Yes(Ro.pages(@F, rs, rs)), +R: Nat, +u: Nat, +b: Li.Pos, +low: U32, +nap: Nat, o: Out(rs, R, 1n+u, b, low, nap), +n: M.Yes(Li.at_end(b, On.slow()))) -> Out_s(Li.pass(b, On.slow()), rs, R, u):
  (+w, r) = o
  (k, r2) = r
  (+i, p) = k
  (+h, +e) = p
  (+wR, dr) = r2
  slid(Li.pass(b, On.slow()), rs, R, u, Nat.sub(Ta.wait(rs, i), 1n),
    Ta.slid_k(Li.pass(b, On.slow()), rs, Ta.go_in(Ta.look(rs, i)), Nat.sub(Ta.wait(rs, i), 1n),
      Ta.use(Li.at_end(b, On.slow()), Ta.slid_at(Li.pass(b, On.slow()), rs, Ta.go_in(Ta.look(rs, i)), Nat.sub(Ta.wait(rs, i), 1n)), fair4(@ROW), n)),
    In.clear_pass(b, On.slow()), A.le_trans(Nat.sub(Ta.wait(rs, i), 1n), Nat.sub(w, 1n), Nat.add(R, u), Ta.pred_le(Ta.wait(rs, i), w, e), less(w, R, u, wR)))

# An empty belt is free.
def out_empty(+rs: +List<Ta.Page>, +i0: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +j0: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +R: Nat, +u: Nat, +nap: Nat, +g: T.Le(nap, 60n)) -> Out(rs, R, u, Li.P0{}, M.one(), nap):
  (0n, ((Ta.Ix{0n, 0n}, (i0, A.le_of_eq(Ta.wait(rs, Ta.Ix{0n, 0n}), 0n, j0))), (A.zero_le(Nat.add(R, u)), ({==}, g))))

def bt_out(s: Li.Slid, +rs: +List<Ta.Page>, +R: Nat, +u: Nat, o: Out_s(s, rs, R, u)) -> Out_b(Se.bt(s), rs, R, u):
  match s:
    case Li.Slid{b, low, g}:
      o

# ---- The press's tick ----

# The belt is visited later in the tick (or it sleeps, and is empty).
def out_later(+rs: +List<Ta.Page>, +R: Nat, +R2: Nat, +u: Nat, +b: Li.Pos, +low: U32, +nap: Nat, o: Out(rs, R, 0n, b, low, nap), +h: T.Le(R, Nat.add(R2, u))) -> Out(rs, R2, u, b, low, nap):
  (+w, r) = o
  (k, r2) = r
  (+wR, dr) = r2
  (w, (k, (@lin{{ w <= R2 + u ||| w <= R + 0 :: wR ||| R <= R2 + u :: h }}, dr)))

def or_now(a: Bool, +n: Nat, h: M.Yes(a || Nat.is_lt(0n, n)), +z: T.Le(n, 0n)) -> M.Yes(a):
  match a n:
    case True{} n:
      {==}
    case False{} 0n:
      h
    case False{} 1n+k:
      Empty.absurd(M.Yes(False{}), M.clash(z))

# When the craft ends the belt is free.
def out_free(+rs: +List<Ta.Page>, +ok: M.Yes(Ro.pages(@F, rs, rs)), +b: Li.Pos, +low: U32, +nap: Nat, o: Out(rs, 0n, 0n, b, low, nap)) -> M.Yes(Ro.free(b, low)):
  (+w, r) = o
  (k, r2) = r
  (+i, p) = k
  (+h, +e) = p
  (+wR, dr) = r2
  or_now(Ro.free(b, low), Ta.wait(rs, i), fair1(@ROW), A.le_trans(Ta.wait(rs, i), w, 0n, e, wR))

def two_dry(b: Li.Pos, +low: U32) -> In.Dry(Li.push(Li.push(b)), low, 0n):
  match b:
    case Li.P0{}:
      {==}
    case Li.P1{p}:
      {==}
    case Li.P2{p, q}:
      {==}
    case Li.P3{p, q, r}:
      {==}

# Two graphite come: 28 more ticks don't end the next craft, and the belt is visited in this one.
def out_two(+rs: +List<Ta.Page>, +ok: M.Yes(Ro.pages(@F, rs, rs)), +b: Li.Pos, +low: U32, +nap: Nat, o: Out(rs, 0n, 0n, b, low, nap), +fr: M.Yes(Ro.free(b, low))) -> Out(rs, 28n, 1n, Li.push(Li.push(b)), low, 0n):
  (+w, r) = o
  (k, r2) = r
  (+i, p) = k
  (+h, e) = p
  +z = {Ta.more_in(Ta.look(rs, i)) : Ta.Ix}
  +g = {Ta.use(Ro.free(b, low), Ta.at(rs, z, Li.push(Li.push(b)), low) && Nat.is_le(Ta.wait(rs, z), 29n), fair2(@ROW), fr) : M.Yes(Ta.at(rs, z, Li.push(Li.push(b)), low) && Nat.is_le(Ta.wait(rs, z), 29n))}
  (29n, ((z, (M.left(Ta.at(rs, z, Li.push(Li.push(b)), low), Nat.is_le(Ta.wait(rs, z), 29n), g), M.right(Ta.at(rs, z, Li.push(Li.push(b)), low), Nat.is_le(Ta.wait(rs, z), 29n), g))), ({==}, two_dry(b, low))))
