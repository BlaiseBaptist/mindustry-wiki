"""Writes crew.src: the turn of a pulverizer of PulvPair, once for the left and once for the right one.

  python3 explore/pulver/proof/crew.py > explore/pulver/proof/crew.src

In the text below _I is this pulverizer, _O the other. After oven.py of claude/bend2-graphite.
"""
import re

HEAD = '''#include three.inc
import ./PulvCraft.bend as K
import ./PulvShare.bend as H

# The turn of a pulverizer of PulvPair: idle, at work, at the end of a craft, and what it hands out.
# Written by explore/pulver/proof/crew.py and pre.py.

#= Press = +a: Nat, +m: Nat, +p: U32, +turn: Nat
#= press = a, m, p, turn
#= Old = $Press0, $Press1
#= old = $press0, $press1
#= Rest = +b: Bool, $Belts, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat
#= rest_ = b, $belts, sold, rest, done, mm
#= Nap = nap_of(u, n5)
#= Wake = M.wake(Nat.is_eq($Nap, 60n), 5n, rest)
#= Fires = +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}
#= Lanes = La.Lane(o1, v, $rs, u, c5)
#= Opens = La.Open(c5, low_of(u, low5))
#= Gear5 = +gear: La.Gear(s, o1, gp, v, $rs)
#= ge = s, o1, gp, v, $rs, gear

# ---- Small sums ----

# Room for the turns still to come: a pulverizer with the belt empty may wake it.
def Spare(u: Ride, +n: Nat, +f: Nat, +mm: Nat) -> Data:
  match u:
    case R0{}:
      @le{n + (1 + f) <= mm}
    case R1{x}:
      @le{n + f <= mm}
    case R2{x, y}:
      @le{n + f <= mm}
    case R3{x, y, z}:
      @le{n + f <= mm}

def fewer(+n: Nat, +f: Nat, +mm: Nat, +h: @le{n + (1 + f) <= mm}) -> @le{n + f <= mm}:
  @lin{n + f <= mm | n + (1 + f) <= mm : h}

def spare(u: Ride, +n: Nat, +f: Nat, +mm: Nat, +h: @le{n + (1 + f) <= mm}) -> Spare(u, n, f, mm):
  match u:
    case R0{}:
      h
    case R1{x}:
      fewer(n, f, mm, h)
    case R2{x, y}:
      fewer(n, f, mm, h)
    case R3{x, y, z}:
      fewer(n, f, mm, h)

def spare_end(u: Ride, +n: Nat, +f: Nat, +mm: Nat, +h: Spare(u, n, f, mm)) -> @le{n + f <= mm}:
  match u:
    case R0{}:
      fewer(n, f, mm, h)
    case R1{x}:
      h
    case R2{x, y}:
      h
    case R3{x, y, z}:
      h

#: lw = M.len(M.wake(Nat.is_eq(n5, 60n), 5n, rest))
#: lr = M.len(rest)
def spare_woke(u: Ride, +n5: Nat, +rest: +List<Nat>, +f: Nat, +mm: Nat, +h: Spare(u, M.len(rest), f, mm)) -> T.Le(Nat.add(M.len($Wake), f), mm):
  match u:
    case R0{}:
      @lin{lw + f <= mm | lr + (1 + f) <= mm : h | lw <= 1 + lr : O.len_woke(Nat.is_eq(n5, 60n), 5n, rest)}
    case R1{x}:
      h
    case R2{x, y}:
      h
    case R3{x, y, z}:
      h

def spare_more(u: Ride, +n: Nat, +f: Nat, +mm: Nat, +h: @le{n + f <= mm}) -> Spare(La.more(u), n, f, mm):
  match u:
    case R0{}:
      h
    case R1{x}:
      h
    case R2{x, y2}:
      h
    case R3{x, y2, z}:
      h

def spare_kept(u: Ride, +c: Bool, +ec: {lets_in(u, c) == False{} : Bool}, +n: Nat, +f: Nat, +mm: Nat, +h: @le{n + f <= mm}) -> Spare(u, n, f, mm):
  match u:
    case R0{}:
      Empty.absurd(Spare(R0{}, n, f, mm), A.true_false(ec))
    case R1{x}:
      h
    case R2{x, y}:
      h
    case R3{x, y, z}:
      h

# ---- Whether the belt out takes it ----

# Taken: then it isn't full.
def free_in(u: Ride, +c: Bool, +h: {lets_in(u, c) == True{} : Bool}) -> {La.full(u) == False{} : Bool}:
  match u:
    case R0{}:
      {==}
    case R1{x}:
      {==}
    case R2{x, y}:
      {==}
    case R3{x, y, z}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(h))

# Refused: then its count isn't over.
def Shut(c: Nat) -> Type:
  &i:Nat -> {c == 1n+i : Nat}

def open_takes(u: Ride, +low5: U32, +open: T.Below(M.gap(), low_of(u, low5)), +free: {La.full(u) == False{} : Bool}, +h: {lets_in(u, U32.is_le(M.gap(), low5)) == False{} : Bool}) -> Empty:
  match u:
    case R0{}:
      A.true_false(h)
    case R1{x}:
      A.true_false(Equal.trans(Bool, True{}, U32.is_le(M.gap(), low5), False{}, Equal.sym(Bool, U32.is_le(M.gap(), low5), True{}, open), h))
    case R2{x, y}:
      A.true_false(Equal.trans(Bool, True{}, U32.is_le(M.gap(), low5), False{}, Equal.sym(Bool, U32.is_le(M.gap(), low5), True{}, open), h))
    case R3{x, y, z}:
      A.true_false(free)

def shut(c5: Nat, +u: Ride, +low5: U32, +o1: U32, +v: Nat, $Rs, lane: La.Lane(o1, v, $rs, u, c5), open: La.Open(c5, low_of(u, low5)), +h: {lets_in(u, U32.is_le(M.gap(), low5)) == False{} : Bool}) -> Shut(c5):
  match c5:
    case 0n:
      Empty.absurd(Shut(0n), open_takes(u, low5, open, La.free_open(u, o1, v, $rs, lane), h))
    case 1n+i:
      (i, {==})

# ---- Sand goes on the belt, whether its count is over or not ----

#= RoomS = +j: Nat, +tag: Nat, +z: Nat, +wx: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat
#= rooms = j, tag, z, wx, gx, wy, uy, gy, f
def lay_any(c5: Nat, +mx: Nat, +my: Nat, +j: Nat, +tag: Nat, +z: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, +few: T.Le(f, 1n), +top: T.Le(wy, 39n), h: E.Room(c5, mx, my, j, tag, z, 0n, 1n, gx, wy, uy, gy, f)) ->
    &tag2:Nat -> &z2:Nat -> E.Room(12n+c5, mx, my, j, tag2, z2, 39n, 0n, gx, wy, uy, gy, f):
  match c5:
    case 0n:
      E.lays(mx, my, j, tag, z, 0n, gx, wy, uy, gy, f, few, top, h)
    case 1n++i:
      (2n, (Nat.add(17n, z), E.lays_on(i, mx, my, j, tag, z, 0n, gx, wy, uy, gy, f, few, top, h)))

def hand_any(c5: Nat, +a: Nat, +my: Nat, +j: Nat, +tag: Nat, +z: Nat, +wx: Nat, +ux: Nat, +gx: Nat, +wy: Nat, +uy: Nat, +gy: Nat, +f: Nat, h: E.Room(c5, 1n+a, my, j, tag, z, wx, ux, gx, wy, uy, gy, f)) ->
    E.Room(12n+c5, a, my, j, tag, z, wx, ux, 0n, wy, uy, gy, f):
  match c5:
    case 0n:
      E.hands(a, my, j, tag, z, wx, ux, gx, wy, uy, gy, f, 0n, h)
    case 1n++i:
      E.hands_on(i, a, my, j, tag, z, wx, ux, gx, wy, uy, gy, f, 0n, h)

# ---- What a pulverizer can start on ----

#= Ready = ((B.warm_of(tk) && ((Bool.not(False{}) || False{}) && Nat.is_lt(m, 10n))) && (Nat.is_le(0n, m) && (Nat.is_le(1n, a) && True{})))
def yes_and(b: Bool) -> {((b && True{}) && True{}) == b : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def no_and(b: Bool) -> {((b && True{}) && False{}) == False{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

# It holds two sand at most, and there is room for ten.
#= Starts = {((warm && ((Bool.not(False{}) || False{}) && Nat.is_lt(m, 10n))) && (Nat.is_le(0n, m) && (Nat.is_le(1n, 1n+b) && True{}))) == warm : Bool}
def starts(m: Nat, b: Nat, +warm: Bool, +few: T.Le(m, 2n)) -> $Starts:
  match m b:
    case 0n 0n:
      yes_and(warm)
    case 0n 1n+x:
      yes_and(warm)
    case 1n 0n:
      yes_and(warm)
    case 1n 1n+x:
      yes_and(warm)
    case 2n 0n:
      yes_and(warm)
    case 2n 1n+x:
      yes_and(warm)
    case 3n++m b:
      Empty.absurd({((warm && ((Bool.not(False{}) || False{}) && Nat.is_lt(3n+m, 10n))) && (Nat.is_le(0n, 3n+m) && (Nat.is_le(1n, 1n+b) && True{}))) == warm : Bool}, M.clash(few))

#= Lacks = {((warm && ((Bool.not(False{}) || False{}) && Nat.is_lt(m, 10n))) && (Nat.is_le(0n, m) && (Nat.is_le(1n, 0n) && True{}))) == False{} : Bool}
def lacks(m: Nat, +warm: Bool, +few: T.Le(m, 2n)) -> $Lacks:
  match m:
    case 0n:
      no_and(warm)
    case 1n:
      no_and(warm)
    case 2n:
      no_and(warm)
    case 3n++m:
      Empty.absurd({((warm && ((Bool.not(False{}) || False{}) && Nat.is_lt(3n+m, 10n))) && (Nat.is_le(0n, 3n+m) && (Nat.is_le(1n, 0n) && True{}))) == False{} : Bool}, M.clash(few))

# ---- When a craft ends, the last one ended 40 ticks before ----

def no_wait(wait: Nat, +t: M.Timing, +left: Nat, +p: U32, w: C.Wound(t, left, wait, p), +ends: M.No(U32.is_lt(C.stepped(t, p), C.full(t)))) -> {wait == 0n : Nat}:
  match wait:
    case 0n:
      {==}
    case 1n++i:
      Empty.absurd({1n+i == 0n : Nat}, K.no_calm(t, left, i, p, w, ends))

def pred_39(wait: Nat, +h: T.Le(wait, 39n)) -> T.Le(A.pred(wait), 39n):
  match wait:
    case 0n:
      {==}
    case 1n++i:
      A.le_trans(i, 1n+i, 39n, A.le_succ(i), h)

# The belt is woken: its turn is to come at least as often as before.
#= Eights = +n0: Nat, +n1: Nat, +n2: Nat, +n3: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, +g0: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +g4: Nat, +g5: Nat, +g6: Nat, +g7: Nat
#= AllG = U.All([n0, n1, n2, n3, n4, n5, n6, n7], [g0, g1, g2, g3, g4, g5, g6, g7], todo, done)
def turn_up(+b: Bool, +todo: +List<Nat>, +done: +List<Nat>, $Eights, h: $AllG) -> T.Le(g5, L.count(M.wake(b, 5n, todo), 5n)):
  ((h0, (h1, (h2, (h3, (h4, ((one, its), more)))))), low) = h
  %its : T.Le(_, L.count(M.wake(b, 5n, todo), 5n))
  U.count_woke(b, 5n, todo)

def once_go(+g0: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +g4: Nat, +g5: Nat, +g6: Nat, +g7: Nat, h: U.Once([g0, g1, g2, g3, g4, g5, g6, g7])) -> T.Le(g5, 1n):
  (h0, (h1, (h2, (h3, (h4, (h5, more)))))) = h
  h5

def once5(+todo: +List<Nat>, +done: +List<Nat>, $Eights, h: $AllG) -> T.Le(g5, 1n):
  once_go(g0, g1, g2, g3, g4, g5, g6, g7, U.once([n0, n1, n2, n3, n4, n5, n6, n7], [g0, g1, g2, g3, g4, g5, g6, g7], todo, done, Unit{}, h))

def quiet_fire(n: Nat, +m: Nat, +i: Nat) -> E.Quiet(n, m, 1n+i):
  match n m:
    case 0n 0n:
      Unit{}
    case 0n 1n+h:
      Unit{}
    case 1n+c m:
      Unit{}

def quiet_later(n: Nat, +m: Nat, j: Nat, +ec: {False{} == Nat.is_eq(j, 0n) : Bool}) -> E.Quiet(n, m, j):
  match n j:
    case n 0n:
      Empty.absurd(E.Quiet(n, m, 0n), A.false_true(ec))
    case n 1n+i:
      quiet_fire(n, m, i)

def quiet_none(n: Nat, +j: Nat) -> E.Quiet(n, 0n, j):
  match n:
    case 0n:
      Unit{}
    case 1n+c:
      Unit{}

def quiet_shut(+c: Nat, +m: Nat, +j: Nat, h: Shut(c)) -> E.Quiet(c, m, j):
  (+i, its) = h
  %Equal.sym(Nat, c, 1n+i, its) : E.Quiet(_, m, j)
  Unit{}

def at_most(+m: Nat, +o: Nat, +h: @le{m + o <= 2}) -> T.Le(m, 2n):
  @lin{m <= 2 | m + o <= 2 : h}

def idle_low(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +s: Nat, +w: Nat, +d: Nat, +e: Nat, +f: Nat, st: H.Share(k, g, q, h, s, 0n, w, d, e, 1n, f)) -> @le{d <= 80k}:
  (one, ((line, cap), more)) = st
  cap

#= OwnP = +t: M.Timing, +tk: B.Tick, +k: Nat, +base: Nat, +ps: U32, +had: Nat, +p: U32, +left: Nat, +wait: Nat, +d: Nat, +c: Nat, +y: Nat, +f: Nat
#= ownp = t, tk, k, base, ps, had, p, left, wait, d, c, y, f
def top_of($OwnP, h: Own($ownp)) -> T.Le(wait, 39n):
  (a, ((b, top), more)) = h
  top

# A turn without work.
def own_idle(+t: M.Timing, +tk: B.Tick, +k: Nat, +base: Nat, +ps: U32, +had: Nat, +p: U32, +left: Nat, +wait: Nat, +d: Nat, +c: Nat, h: Own(t, tk, k, base, ps, had, p, left, wait, d, c, 0n, 1n)) -> Own(t, tk, k, base, ps, had, p, left, wait, d, c, 0n, 0n):
  (a, (b, more)) = h
  (a, (b, (Unit{}, K.chill_off(B.warm_of(tk), k, d))))
'''

SIDE = '''
# ---- The @SIDE pulverizer ----

#= Mine_I = M.Both(X.Side(k, g, $Scrap, @YI, a, wait_I, d_I, e, 0n, f4), Own(t, tk, k, base, ps_I, had_I, p, left_I, wait_I, d_I, c_I, yy, 0n))
#= Other_I = M.Both(X.Side(k, g, $Scrap, @YO, a_O, wait_O, d_O, e, f_O, f4), $Own_O)
#= Work_I = G.Work{cells($old, b, $belts), done, rest, sold, False{}, False{}}
#= Fs_I = [@F0, 0n, 0n, f4, f5, h6, f7]
#= Goal_I = Fine($env, $sup, mm,
#= Dump_I = G.dump(B.fire_of(tk), $Parts, tk, @In, @NEAR,
#= Way_I = +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f_O: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat
#= way_I = e, c5, z, tag, f_O, f4, f5, h6, f7
#= Counts_I = +left_I: Nat, +wait_I: Nat, +d_I: Nat, +c_I: Nat, +yy: Nat, $Count_O, $Way_I
#= counts_I = left_I, wait_I, d_I, c_I, yy, $count_O, $way_I
#= Sum_I = T.Le(Nat.add(c_I, c_O), Nat.add(len(u), Nat.add(Nat.add(m, m_O), Nat.add(sold, was))))
#= All_I = U.All($Naps, $Fs_I, rest, @In <> done)
#: ln = P.len(u)
#= Around_I = other: $Other_I, ins: $Ins, +lane: $Lanes, +open: $Opens
#= around_I = other, ins, lane, open

# Its turn is over.
def done_I($Env, $Sup, $Old, $Press, $Rest, $Counts_I, all: $All_I, mine: $Mine_I, $Around_I,
  room: E.Room(c5, m, m_O, j, tag, z, wait_I, 0n, 0n, wait_O, f_O, f_O, f5), +sum: $Sum_I, +few: T.Le(Nat.add(M.len(rest), f_O), mm)) -> $Goal_I G.settle(@In, G.Moved{crusher($press), $Work_I})):
  (St{@NEW, b, $belts, sold}, (Gh{@GH, e, c5, z, @TAG, @F01, f4, f5, h6, f7}, (rest, (@In <> done, ({==},
    ((all, (@ONES, (ins, ((lane, open), (@ROOM,
      @lin{c0 + c1 <= ln + ((@M0 + @M1) + (sold + was)) | c_I + c_O <= ln + ((m + m_O) + (sold + was)) : sum}))))),
      @FEW))))))

# It hands one out, or nobody takes it.
#= Taker = lets_in(u, U32.is_le(M.gap(), low5))
#= HandOut_I = G.settle(@In, G.dumped(_, oven(), [1n+h, a], p, turn, $Work_I))
#= Laid_I = G.Work{cells($old, b, r, low4, n4, La.more(u), low_of(u, low5), 0n, n6), done, $Wake, sold, False{}, False{}}
#= PressH = +a: Nat, +h: Nat, +p: U32, +turn: Nat
#= MoreU = b, r, low4, n4, La.more(u), low_of(u, low5), 0n, n6, sold, $Wake, done, mm

# The belt with one more on it.
#= AllW_I = (%Equal.sym(Nat, nap_of(La.more(u), 0n), 0n, nap_more(u)) : U.All([0n, 0n, 60n, 60n, nap_of(r, n4), _, n6, 0n], [@F0, 0n, 0n, f4, f5b, h6, f7], $Wake, @In <> done); U.woke(5n, Nat.is_eq($Nap, 60n), $Naps, $Fs_I, rest, @In <> done, {==}, {==}, all))
#= UpW_I = turn_up(Nat.is_eq($Nap, 60n), rest, @In <> done, 0n, 0n, 60n, 60n, nap_of(r, n4), $Nap, n6, 0n, @F0, 0n, 0n, f4, f5, h6, f7, all)

def hands_I(c: Bool, $Env, $Sup, $Old, $PressH, $Rest, $Counts_I, +ec: {$Taker == c : Bool}, $Gear5, +all: $All_I,
  mine: $Mine_I, $Around_I, room: E.Room(c5, 1n+h, m_O, j, tag, z, wait_I, 0n, 1n, wait_O, f_O, f_O, f5),
  +sum: T.Le(Nat.add(c_I, c_O), Nat.add(len(u), Nat.add(Nat.add(1n+h, m_O), Nat.add(sold, was)))), +spare: Spare(u, M.len(rest), f_O, mm)) -> $Goal_I G.settle(@In, G.dumped(sent_if(c, @PLACE, $Laid_I), oven(), [1n+h, a], p, turn, $Work_I))):
  match c:
    case True{}:
      +f5b = {L.count($Wake, 5n) : Nat}
      +longer = {len_more(u, U32.is_le(M.gap(), low5), ec) : {len(La.more(u)) == 1n+len(u) : Nat}}
      %Equal.sym(Nat, Nat.sub(h, 0n), h, K.sub_zero(h)) : $Goal_I G.settle(@In, G.Moved{crusher(a, _, p, 1n+@PLACE), $Laid_I}))
      done_I($env, $sup, $old, a, h, p, 1n+@PLACE, $MoreU, left_I, wait_I, d_I, c_I, yy, $count_O, e, 12n+c5, z, tag, f_O, f4, f5b, h6, f7, $AllW_I,
        mine, other, ins, La.lane_more($ge, u, c5, free_in(u, U32.is_le(M.gap(), low5), ec), lane), Unit{},
        E.room_up(11n+c5, h, m_O, j, tag, z, wait_I, 0n, 0n, wait_O, f_O, f_O, f5, f5b, $UpW_I, hand_any(c5, h, m_O, j, tag, z, wait_I, 0n, 1n, wait_O, f_O, f_O, f5, room)),
        (%Equal.sym(Nat, len(La.more(u)), 1n+len(u), longer) : T.Le(Nat.add(c_I, c_O), Nat.add(_, Nat.add(Nat.add(h, m_O), Nat.add(sold, was))))
          @lin{c_I + c_O <= (1 + ln) + ((h + m_O) + (sold + was)) | c_I + c_O <= ln + (((1 + h) + m_O) + (sold + was)) : sum}),
        spare_woke(u, n5, rest, f_O, mm, spare))
    case False{}:
      done_I($env, $sup, $old, a, 1n+h, p, turn, $rest_, $counts_I, all, mine, $around_I,
        E.nothing_out(c5, 1n+h, m_O, j, tag, z, wait_I, 0n, 1n, wait_O, f_O, f_O, f5, quiet_shut(c5, 1n+h, j, shut(c5, u, low5, o1, v, $rs, lane, open, ec)), room), sum, spare_end(u, M.len(rest), f_O, mm, spare))

# Every 5 ticks, if it holds some.
def fires_I(c: Bool, m: Nat, $Env, $Sup, $Old, +a: Nat, +p: U32, +turn: Nat, $Rest, $Counts_I, +ec: {c == Nat.is_eq(j, 0n) : Bool}, $Gear5, +all: $All_I,
  mine: $Mine_I, $Around_I, room: E.Room(c5, m, m_O, j, tag, z, wait_I, 0n, 1n, wait_O, f_O, f_O, f5), +sum: $Sum_I, +spare: Spare(u, M.len(rest), f_O, mm)) -> $Goal_I G.settle(@In, G.dump(c, $Parts, tk, @In, @NEAR, G.Moved{crusher($press), $Work_I}))):
  match c m:
    case False{} +m:
      done_I($env, $sup, $old, a, m, p, turn, $rest_, $counts_I, all, mine, $around_I,
        E.nothing_out(c5, m, m_O, j, tag, z, wait_I, 0n, 1n, wait_O, f_O, f_O, f5, quiet_later(c5, m, j, ec), room), sum, spare_end(u, M.len(rest), f_O, mm, spare))
    case True{} 0n:
      done_I($env, $sup, $old, a, 0n, p, turn, $rest_, $counts_I, all, mine, $around_I,
        E.nothing_out(c5, 0n, m_O, j, tag, z, wait_I, 0n, 1n, wait_O, f_O, f_O, f5, quiet_none(c5, j), room), sum, spare_end(u, M.len(rest), f_O, mm, spare))
    case True{} 1n++h:
      %Equal.sym(Maybe<&2, G.Sent>, G.unload($Parts, tk, @In, @NEAR, turn, G.only(0n, None{}), $Work_I), sent_if($Taker, @PLACE, $Laid_I), Q.lays_I($plant, $old, b, $belts, turn, rest, done, sold)) : $Goal_I $HandOut_I)
      hands_I($Taker, $env, $sup, $old, a, h, p, turn, $rest_, $counts_I, {==}, gear, all, mine, $around_I, room, sum, spare)

# ---- A craft in work ----

#= CountsN_I = +left_I: Nat, +wait_I: Nat, +d_I: Nat, +c_I: Nat, $Count_O, $Way_I
#= countsn_I = left_I, wait_I, d_I, c_I, $count_O, $way_I
#= Shape_I = X.Side(k, g, $Scrap, @YI,
#= Facts_I = $Fires, $Gear5, +f5few: T.Le(f5, 1n), +wo39: T.Le(wait_O, 39n), +all: $All_I, $Around_I
#= facts_I = fj, gear, f5few, wo39, all, $around_I
#= RoomNow_I = room: E.Room(c5, m, m_O, j, tag, z, wait_I, 1n, 1n, wait_O, f_O, f_O, f5), +sum: $Sum_I, +few: T.Le(Nat.add(M.len(rest), 1n+f_O), mm)
#= roomnow = room, sum, few
#= Own1n_I = +dn: S.Done(k, base, had_I, d_I), +tal: S.Tally(t, had_I, left_I, c_I), +wound: C.Wound(t, left_I, wait_I, p), +w39: T.Le(wait_I, 39n), +same: {p == ps_I : U32}
#= own1n = dn, tal, wound, w39, same
#= Went = C.cut(C.stepped(t, p))

def works_I($Env, $Sup, $Old, $Press, $Rest, +i: Nat, +wait_I: Nat, +d_I: Nat, +c_I: Nat, $Count_O, $Way_I, $Facts_I, +pace: {$Went == P.turned(t, ps_I) : U32}, did: H.Worked(k, g, X.behind(@YI), X.who($Scrap, @YI), X.half($Scrap, @YI), 1n+a, A.pred(wait_I), d_I, e, f4),
  +dn: S.Done(k, base, had_I, d_I), +tal: S.Tally(t, had_I, 1n+i, c_I), +wound: C.Wound(t, i, A.pred(wait_I), $Went), +w39: T.Le(wait_I, 39n), $RoomNow_I) -> $Goal_I G.settle(@In, $Dump_I G.Moved{crusher(1n+a, m, $Went, turn), $Work_I}))):
  (+y, both) = did
  (less, st) = both
  fires_I(B.fire_of(tk), m, $env, $sup, $old, 1n+a, $Went, turn, $rest_, i, A.pred(wait_I), y, c_I, 1n, $count_O, $way_I, fj, gear, all,
    (st, ((S.done_work(k, base, had_I, d_I, y, less, dn), S.tally_work(t, had_I, i, c_I, tal)), ((wound, pred_39(wait_I, w39)), (pace, K.chill_off(B.warm_of(tk), k, y))))), $around_I,
    E.turns(c5, m, m_O, j, tag, z, wait_I, 1n, wait_O, f_O, f_O, f5, f5few, room), sum, spare(u, M.len(rest), f_O, mm, few))

def warms_I(left_I: Nat, $Env, $Sup, $Old, $Press, $Rest, +wait_I: Nat, +d_I: Nat, +c_I: Nat, $Count_O, $Way_I, $Facts_I, +on: M.Yes(U32.is_lt(C.stepped(t, p), C.full(t))), +st: $Shape_I 1n+a, wait_I, d_I, e, 1n, f4), $Own1n_I, $RoomNow_I) ->
    $Goal_I G.settle(@In, $Dump_I G.Moved{crusher(1n+a, m, $Went, turn), $Work_I}))):
  match left_I:
    case 0n:
      Empty.absurd($Goal_I G.settle(@In, $Dump_I G.Moved{crusher(1n+a, m, $Went, turn), $Work_I}))), M.clash(K.some_left(0n, t, wait_I, p, wound)))
    case 1n++i:
      works_I($env, $sup, $old, $press, $rest_, i, wait_I, d_I, c_I, $count_O, $way_I, $facts_I, K.paced_at(t, ps_I, p, True{}, same, on),
        H.works(k, g, X.behind(@YI), X.who($Scrap, @YI), X.half($Scrap, @YI), a, wait_I, d_I, e, f4, st), dn, tal,
        T.second(T.Le(1n, i), C.Wound(t, i, A.pred(wait_I), $Went), C.wound_on(t, i, wait_I, p, wound, on)), w39, $roomnow)

# ---- The end of a craft ----

#= Fresh = C.cut((C.stepped(t, p) - C.full(t) : U32))
#= After_I = +y: Nat, mine: M.Both($Shape_I a, 39n, y, e, 0n, f4), Own(t, tk, k, base, ps_I, had_I, $Fresh, C.ticks(t), 39n, y, 1n+c_I, 1n, 0n))
#= CountE_I = C.ticks(t), 39n, y, 1n+c_I, 1n
#= Sent_I = $Goal_I G.settle(@In, $Dump_I G.crafted(sent_if(c, @PLACE, $Laid_I), oven(), [m, a], $Fresh, turn, $Work_I))))
#= RoomEnd_I = +room: E.Room(c5, m, m_O, j, tag, z, 0n, 1n, 1n, wait_O, f_O, f_O, f5), +sum: $Sum_I, +few: T.Le(Nat.add(M.len(rest), 1n+f_O), mm)
#= Made_I = &tag2:Nat -> &z2:Nat -> E.Room(12n+c5, m, m_O, j, tag2, z2, 39n, 0n, 1n, wait_O, f_O, f_O, f5)

# The new sand lies on the belt out ...
def laid_I($Env, $Sup, $Old, $Press, $Rest, $CountsN_I, $Facts_I, +ec: {$Taker == True{} : Bool}, $After_I, +sum: $Sum_I, +few: T.Le(Nat.add(M.len(rest), 1n+f_O), mm), made: $Made_I) ->
    $Goal_I G.settle(@In, $Dump_I G.Moved{crusher(a, m, $Fresh, 1n+@PLACE), $Laid_I}))):
  (+tag2, more1) = made
  (+z2, room2) = more1
  +f5b = {L.count($Wake, 5n) : Nat}
  +longer = {len_more(u, U32.is_le(M.gap(), low5), ec) : {len(La.more(u)) == 1n+len(u) : Nat}}
  fires_I(B.fire_of(tk), m, $env, $sup, $old, a, $Fresh, 1n+@PLACE, $MoreU, $CountE_I, $count_O, e, 12n+c5, z2, tag2, f_O, f4, f5b, h6, f7, fj, gear, $AllW_I,
    mine, other, ins, La.lane_more($ge, u, c5, free_in(u, U32.is_le(M.gap(), low5), ec), lane), Unit{},
    E.room_up(11n+c5, m, m_O, j, tag2, z2, 39n, 0n, 1n, wait_O, f_O, f_O, f5, f5b, $UpW_I, room2),
    (%Equal.sym(Nat, len(La.more(u)), 1n+len(u), longer) : T.Le(Nat.add(1n+c_I, c_O), Nat.add(_, Nat.add(Nat.add(m, m_O), Nat.add(sold, was))))
      @lin{(1 + c_I) + c_O <= (1 + ln) + ((m + m_O) + (sold + was)) | c_I + c_O <= ln + ((m + m_O) + (sold + was)) : sum}),
    spare_more(u, M.len($Wake), f_O, mm, spare_woke(u, n5, rest, f_O, mm, spare(u, M.len(rest), f_O, mm, few))))

# ... or the belt has no room, and the pulverizer keeps it.
def kept_I($Env, $Sup, $Old, $Press, $Rest, $CountsN_I, $Facts_I, +ec: {$Taker == False{} : Bool}, $After_I, $RoomEnd_I, not: Shut(c5)) ->
    $Goal_I G.settle(@In, $Dump_I G.Moved{crusher(a, 1n+m, $Fresh, turn), $Work_I}))):
  (+c, its_) = not
  +its = {its_ : {c5 == 1n+c : Nat}}
  fires_I(B.fire_of(tk), 1n+m, $env, $sup, $old, a, $Fresh, turn, $rest_, $CountE_I, $count_O, e, c5, Nat.add(17n, z), 2n, f_O, f4, f5, h6, f7, fj, gear, all,
    mine, $around_I,
    (%Equal.sym(Nat, c5, 1n+c, its) : E.Room(_, 1n+m, m_O, j, 2n, Nat.add(17n, z), 39n, 0n, 1n, wait_O, f_O, f_O, f5)
      E.keeps(c, m, m_O, j, tag, z, 0n, 1n, wait_O, f_O, f_O, f5, f5few, wo39, (%its : E.Room(_, m, m_O, j, tag, z, 0n, 1n, 1n, wait_O, f_O, f_O, f5); room))),
    @lin{(1 + c_I) + c_O <= ln + (((1 + m) + m_O) + (sold + was)) | c_I + c_O <= ln + ((m + m_O) + (sold + was)) : sum},
    spare_kept(u, U32.is_le(M.gap(), low5), ec, M.len(rest), f_O, mm, fewer(M.len(rest), f_O, mm, few)))

def goes_I(c: Bool, $Env, $Sup, $Old, $Press, $Rest, $CountsN_I, $Facts_I, +ec: {$Taker == c : Bool}, $After_I, $RoomEnd_I) -> $Sent_I:
  match c:
    case True{}:
      laid_I($env, $sup, $old, $press, $rest_, $countsn_I, $facts_I, ec, y, mine, sum, few,
        lay_any(c5, m, m_O, j, tag, z, 1n, wait_O, f_O, f_O, f5, f5few, wo39, room))
    case False{}:
      kept_I($env, $sup, $old, $press, $rest_, $countsn_I, $facts_I, ec, y, mine, $roomnow, shut(c5, u, low5, o1, v, $rs, lane, open, ec))

#= Unload_I = G.unload($Parts, tk, @In, @NEAR, turn, G.only(0n, None{}), $Work_I)
#= Crafted_I = $Goal_I G.settle(@In, $Dump_I G.crafted(_, oven(), [m, a], $Fresh, turn, $Work_I))))
def over_I($Env, $Sup, $Old, $Press, $Rest, $CountsN_I, $Facts_I, +pace: {$Fresh == P.turned(t, ps_I) : U32}, did: H.Worked(k, g, X.behind(@YI), X.who($Scrap, @YI), X.half($Scrap, @YI), a, 39n, d_I, e, f4),
  +dn: S.Done(k, base, had_I, d_I), +tal: S.Tally(t, had_I, left_I, c_I), +some: T.Le(1n, left_I), +wound: C.Wound(t, C.ticks(t), 39n, $Fresh), $RoomEnd_I) -> $Goal_I G.settle(@In, $Dump_I G.crafted($Unload_I, oven(), [m, a], $Fresh, turn, $Work_I)))):
  (+y, both) = did
  (less, st) = both
  %Equal.sym(Maybe<&2, G.Sent>, $Unload_I, sent_if($Taker, @PLACE, $Laid_I), Q.lays_I($plant, $old, b, $belts, turn, rest, done, sold)) : $Crafted_I
  goes_I($Taker, $env, $sup, $old, $press, $rest_, $countsn_I, $facts_I, {==}, y,
    (st, ((S.done_work(k, base, had_I, d_I, y, less, dn), S.tally_over(t, had_I, left_I, c_I, some, tal)), ((wound, {==}), (pace, K.chill_off(B.warm_of(tk), k, y))))), $roomnow)

#= Heats_I = $Goal_I G.settle(@In, $Dump_I G.heat(c, oven(), [m, 1n+a], C.stepped(t, p), C.full(t), turn, $Parts, tk, @In, @NEAR, $Work_I))))
def heats_I(c: Bool, $Env, $Sup, $Old, $Press, $Rest, $CountsN_I, $Facts_I, +ec: {U32.is_lt(C.stepped(t, p), C.full(t)) == c : Bool}, +st: $Shape_I 1n+a, wait_I, d_I, e, 1n, f4), $Own1n_I, $RoomNow_I) -> $Heats_I:
  match c:
    case True{}:
      warms_I(left_I, $env, $sup, $old, $press, $rest_, wait_I, d_I, c_I, $count_O, $way_I, $facts_I, ec, st, $own1n, $roomnow)
    case False{}:
      +none = {no_wait(wait_I, t, left_I, p, wound, ec) : {wait_I == 0n : Nat}}
      %Equal.sym(Nat, Nat.sub(m, 0n), m, K.sub_zero(m)) : $Goal_I G.settle(@In, $Dump_I G.crafted($Unload_I, oven(), [_, Nat.sub(a, 0n)], $Fresh, turn, $Work_I))))
      %Equal.sym(Nat, Nat.sub(a, 0n), a, K.sub_zero(a)) : $Goal_I G.settle(@In, $Dump_I G.crafted($Unload_I, oven(), [m, _], $Fresh, turn, $Work_I))))
      over_I($env, $sup, $old, $press, $rest_, $countsn_I, $facts_I, K.paced_at(t, ps_I, p, False{}, same, ec),
        H.ends(k, g, X.behind(@YI), X.who($Scrap, @YI), X.half($Scrap, @YI), a, d_I, e, f4, (%none : $Shape_I 1n+a, _, d_I, e, 1n, f4); st)), dn, tal, K.some_left(left_I, t, wait_I, p, wound), C.wound_over(t, left_I, wait_I, p, wound, ec),
        (%none : E.Room(c5, m, m_O, j, tag, z, _, 1n, 1n, wait_O, f_O, f_O, f5); room), sum, few)

# ---- Its turn ----

#= OwnM_I = +mine: Own(t, tk, k, base, ps_I, had_I, p, left_I, wait_I, d_I, c_I, 0n, 1n)

# It has no scrap, or no power yet.
def lazy_I($Env, $Sup, $Old, $Press, $Rest, $CountsN_I, $Facts_I, +low: @le{d_I <= 80k}, +st: $Shape_I a, wait_I, d_I, e, 1n, f4), $OwnM_I, $RoomNow_I) -> $Goal_I G.settle(@In, $Dump_I G.Moved{crusher($press), $Work_I}))):
  fires_I(B.fire_of(tk), m, $env, $sup, $old, a, p, turn, $rest_, left_I, wait_I, d_I, c_I, 0n, $count_O, $way_I, fj, gear, all,
    (H.waits(k, g, X.behind(@YI), X.who($Scrap, @YI), X.half($Scrap, @YI), a, wait_I, d_I, e, 1n, f4, low, st), own_idle(t, tk, k, base, ps_I, had_I, p, left_I, wait_I, d_I, c_I, mine)), $around_I,
    E.idles(c5, m, m_O, j, tag, z, wait_I, 1n, wait_O, f_O, f_O, f5, room), sum, spare(u, M.len(rest), f_O, mm, few))

def cooks_I(c: Bool, $Env, $Sup, $Old, $Press, $Rest, $CountsN_I, $Facts_I, +cold: P.Chill(c, 1n, k, d_I), +st: $Shape_I 1n+a, wait_I, d_I, e, 1n, f4), $OwnM_I, $RoomNow_I) ->
    $Goal_I G.settle(@In, $Dump_I G.cook(c, oven(), [m, 1n+a], p, turn, C.gain(t), C.full(t), $Parts, tk, @In, @NEAR, $Work_I)))):
  match c:
    case True{}:
      ((dn, tal), ((wound, w39), ((same, nil), chill))) = mine
      heats_I(U32.is_lt(C.stepped(t, p), C.full(t)), $env, $sup, $old, $press, $rest_, $countsn_I, $facts_I, {==}, st, $own1n, $roomnow)
    case False{}:
      lazy_I($env, $sup, $old, 1n+a, m, p, turn, $rest_, $countsn_I, $facts_I, cold, st, mine, $roomnow)

#= VisitB_I = G.visit(Some{crusher(a, m, p, turn)}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), @NEAR}}, $Parts, tk, @In, $Work_I)
def turn_I(a: Nat, $Env, $Sup, $Old, +m: Nat, +p: U32, +turn: Nat, $Rest, $CountsN_I, $Facts_I, +m2: T.Le(m, 2n), +st: $Shape_I a, wait_I, d_I, e, 1n, f4), $OwnM_I, $RoomNow_I) -> $Goal_I $VisitB_I):
  match a:
    case 0n:
      %Equal.sym(Bool, ((B.warm_of(tk) && ((Bool.not(False{}) || False{}) && Nat.is_lt(m, 10n))) && (Nat.is_le(0n, m) && (Nat.is_le(1n, 0n) && True{}))), False{}, lacks(m, B.warm_of(tk), m2)) :
        $Goal_I G.settle(@In, $Dump_I G.cook(_, oven(), [m, 0n], p, turn, C.gain(t), C.full(t), $Parts, tk, @In, @NEAR, $Work_I))))
      lazy_I($env, $sup, $old, 0n, m, p, turn, $rest_, $countsn_I, $facts_I, idle_low(k, g, X.behind(@YI), X.who($Scrap, @YI), X.half($Scrap, @YI), wait_I, d_I, e, f4, st), st, mine, $roomnow)
    case 1n++a:
      %Equal.sym(Bool, ((B.warm_of(tk) && ((Bool.not(False{}) || False{}) && Nat.is_lt(m, 10n))) && (Nat.is_le(0n, m) && (Nat.is_le(1n, 1n+a) && True{}))), B.warm_of(tk), starts(m, a, B.warm_of(tk), m2)) :
        $Goal_I G.settle(@In, $Dump_I G.cook(_, oven(), [m, 1n+a], p, turn, C.gain(t), C.full(t), $Parts, tk, @In, @NEAR, $Work_I))))
      cooks_I(B.warm_of(tk), $env, $sup, $old, a, m, p, turn, $rest_, $countsn_I, $facts_I, chill_of(t, tk, k, base, ps_I, had_I, p, left_I, wait_I, d_I, c_I, 0n, 1n, mine), st, mine, $roomnow)

#= Hyp_I = Good(t, tk, o1, v, vf, $rs, k, j, $sup, St{$old, b, $belts, sold}, Gh{$ghosts}, @In <> rest, done)
def turned_I(+y_I: Nat, +nil: {y_I == 0n : Nat}, $Env, $Sup, $Old, $Rest, $CountsN_I, $Facts_I, +st: $Shape_I a_I, wait_I, d_I, e, 1n, f4), +mine: Own(t, tk, k, base, ps_I, had_I, p_I, left_I, wait_I, d_I, c_I, y_I, 1n),
  +room: E.Room(c5, m_I, m_O, j, tag, z, wait_I, 1n, 1n, wait_O, f_O, f_O, f5), +sum: T.Le(Nat.add(c_I, c_O), Nat.add(len(u), Nat.add(Nat.add(m_I, m_O), Nat.add(sold, was)))), +few: T.Le(Nat.add(M.len(rest), 1n+f_O), mm)) ->
    $Goal_I G.visit(Some{crusher(a_I, m_I, p_I, t_I)}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), @NEAR}}, $Parts, tk, @In, $Work_I)):
  turn_I(a_I, $env, $sup, $old, m_I, p_I, t_I, $rest_, $countsn_I, $facts_I,
    at_most(m_I, m_O, E.holds_few(c5, m_I, m_O, j, tag, z, wait_I, 1n, 1n, wait_O, f_O, f_O, f5, f5few, top_of(t, tk, k, base, ps_I, had_I, p_I, left_I, wait_I, d_I, c_I, y_I, 1n, mine), wo39, room)),
    st, (%nil : Own(t, tk, k, base, ps_I, had_I, p_I, left_I, wait_I, d_I, c_I, _, 1n); mine), room, sum, few)

def takes_I($Env, $Sup, $Old, $Rest, $Ghosts, $Fires, $Gear5, h: $Hyp_I, +few: T.Le(Nat.add(M.len(rest), Nat.add(f0, f1)), mm)) ->
    $Goal_I G.visit(Some{crusher(a_I, m_I, p_I, t_I)}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), @NEAR}}, $Parts, tk, @In, $Work_I)):
  (all_, (@ONESP, (ins, ((lane, open), (room_, sum_))))) = h
  +all0 = {all_ : U.All($Naps, $Fs, @In <> rest, done)}
  +got = {U.had(@In, $Naps, $Fs, rest, done, 0n, {==}, all0) : M.Both({f_I == 1n : Nat}, $All_I)}
  +one = {T.first({f_I == 1n : Nat}, $All_I, got) : {f_I == 1n : Nat}}
  +all = {T.second({f_I == 1n : Nat}, $All_I, got) : $All_I}
  +other = {other_ : $Other_I}
  +mine = {(%one : Own(t, tk, k, base, ps_I, had_I, p_I, $count_I, _); mine_) : Own(t, tk, k, base, ps_I, had_I, p_I, $count_I, 1n)}
  turned_I(y_I, idle_yet(t, tk, k, base, ps_I, had_I, p_I, $count_I, mine), $env, $sup, $old, $rest_, left_I, wait_I, d_I, c_I, $count_O, e, c5, z, @TAG, f_O, f4, f5, h6, f7, fj, gear,
    once5(@In <> rest, done, 0n, 0n, 60n, 60n, nap_of(r, n4), $Nap, n6, 0n, f0, f1, 0n, 0n, f4, f5, h6, f7, all0),
    top_of(t, tk, k, base, ps_O, had_O, p_O, $count_O, f_O, T.second($Side_O, $Own_O, other)), all, other, ins, lane, open,
    (%one : $Shape_I a_I, wait_I, d_I, e, _, f4); st_), mine,
    (%one : E.Room(c5, m_I, m_O, j, @TAG, z, wait_I, _, _, wait_O, f_O, f_O, f5); @ROOMIN),
    @lin{c_I + c_O <= ln + ((m_I + m_O) + (sold + was)) | c0 + c1 <= ln + ((m0 + m1) + (sold + was)) : sum_},
    @lin{lr + (1 + f_O) <= mm | lr + (f0 + f1) <= mm : few | 1 <= f_I : A.le_of_eq(1n, f_I, Equal.sym(Nat, f_I, 1n, one))})
'''

HEAD += '''
def chill_of($OwnP, h: Own($ownp)) -> P.Chill(B.warm_of(tk), f, k, d):
  (a, (b, (pace, chill))) = h
  chill

def idle_yet(+t: M.Timing, +tk: B.Tick, +k: Nat, +base: Nat, +ps: U32, +had: Nat, +p: U32, +left: Nat, +wait: Nat, +d: Nat, +c: Nat, +y: Nat, h: Own(t, tk, k, base, ps, had, p, left, wait, d, c, y, 1n)) -> {y == 0n : Nat}:
  (a, (b, ((same, nil), chill))) = h
  nil

#= Side0 = X.Side(k, g, $Scrap, Bool.not(b), a0, wait0, d0, e, f0, f4)
#= Side1 = X.Side(k, g, $Scrap, b, a1, wait1, d1, e, f1, f4)
'''


# (the two sides differ only in who comes first)
def side(i):
    o = 1 - i
    t = SIDE
    fill = {
        '@SIDE': ['left', 'right'][i], '@YI': ['Bool.not(b)', 'b'][i], '@YO': ['b', 'Bool.not(b)'][i],
        '@NEW': ['$press, $press1', '$press0, $press'][i], '@F01': ['0n, f_O', 'f_O, 0n'][i], '@F0': ['0n, f_O', 'f_O, 0n'][i],
        '@In': f'{i}n', '@NEAR': ['west()', 'east(ob)'][i], '@PLACE': ['0n', 'place(ob)'][i],
        '@GH': ['left_I, wait_I, d_I, c_I, yy, $count_O', '$count_O, left_I, wait_I, d_I, c_I, yy'][i],
        '@ONESP': ['((st_, mine_), other_)', '(other_, (st_, mine_))'][i],
        '@ROOMIN': ['room_', 'E.room_swap(c5, m0, m1, j, tag, z, wait0, f0, f0, wait1, f1, f1, f5, room_)'][i],
        '@FEW': ['few', '@lin{lr + (f_O + 0) <= mm | lr + f_O <= mm : few}'][i],
        '@TAG': ['tag', 'E.swap_tag(tag)'][i], '@ONES': ['(mine, other)', '(other, mine)'][i],
        '@ROOM': ['room', 'E.room_swap(c5, m, m_O, j, tag, z, wait_I, 0n, 0n, wait_O, f_O, f_O, f5, room)'][i],
        '@M0': ['m', 'm_O'][i], '@M1': ['m_O', 'm'][i],
    }
    for a, b in sorted(fill.items(), key=lambda x: -len(x[0])):
        t = t.replace(a, b)
    return re.sub(r'_I\b', str(i), re.sub(r'_O\b', str(o), t))


print(HEAD + side(0) + side(1))
