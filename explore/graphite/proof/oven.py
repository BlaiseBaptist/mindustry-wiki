"""Writes oven.src: the turn of a press of PressPair, once for the left and once for the right one.

  python3 explore/graphite/proof/oven.py > explore/graphite/proof/oven.src

In the text below _I is this press, _O the other.
"""
import re

HEAD = '''#include pair2.inc
import ./PressTwin.bend as W
import ./PressShare.bend as H

# The turn of a press of PressPair: idle, at work, at the end of a craft, and what it hands out.
# Written by explore/graphite/proof/oven.py and pre.py.

#use W: St Gh work Inward Outward One Good Few Fine Slow Fast slow_speed fast_speed anywhere from_middle len_more nap_more low_more outward_more
#= Lit = +t: M.Timing, +oa: P.Order2
#= Press = +a: Nat, +m: Nat, +p: U32, +turn: Nat
#= press = a, m, p, turn
#= Old = $Press0, $Press1
#= old = $press0, $press1
#= Rest = +b: Bool, $Belts, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +mm: Nat
#= rest_ = b, $belts, sold, rest, done, mm
#= Coal = Nat.add(P.len(r), l)
#= Nap = nap_of(u, n3)
#= Wake = M.wake(Nat.is_eq($Nap, 60n), 3n, rest)
#= fire = B.fire_of(tk)
#= Fires = +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}
#= Outs = M.Both(Outward(o1, v, u, eo), T.Le(eo, 15n))
#= Ins = M.Both(Inward(o1, vf, r, e), P.Dry(r, f4, l))

# ---- Small sums ----

def sub_zero(b: Nat) -> {Nat.sub(b, 0n) == b : Nat}:
  match b:
    case 0n:
      {==}
    case 1n+c:
      {==}

# Room for the turns still to come: a press with the belt empty may wake it.
def Spare(u: P.Ride, +n: Nat, +f: Nat, +mm: Nat) -> Data:
  match u:
    case P.R0{}:
      @le{n + (1 + f) <= mm}
    case P.R1{x}:
      @le{n + f <= mm}
    case P.R2{x, y}:
      @le{n + f <= mm}
    case P.R3{x, y, z}:
      @le{n + f <= mm}

def fewer(+n: Nat, +f: Nat, +mm: Nat, +h: @le{n + (1 + f) <= mm}) -> @le{n + f <= mm}:
  @lin{n + f <= mm | n + (1 + f) <= mm : h}

def spare(u: P.Ride, +n: Nat, +f: Nat, +mm: Nat, +h: @le{n + (1 + f) <= mm}) -> Spare(u, n, f, mm):
  match u:
    case P.R0{}:
      h
    case P.R1{x}:
      fewer(n, f, mm, h)
    case P.R2{x, y}:
      fewer(n, f, mm, h)
    case P.R3{x, y, z}:
      fewer(n, f, mm, h)

def spare_end(u: P.Ride, +n: Nat, +f: Nat, +mm: Nat, +h: Spare(u, n, f, mm)) -> @le{n + f <= mm}:
  match u:
    case P.R0{}:
      fewer(n, f, mm, h)
    case P.R1{x}:
      h
    case P.R2{x, y}:
      h
    case P.R3{x, y, z}:
      h

#: lw = M.len(M.wake(Nat.is_eq(n3, 60n), 3n, rest))
#: lr = M.len(rest)
def spare_woke(u: P.Ride, +n3: Nat, +rest: +List<Nat>, +f: Nat, +mm: Nat, +h: Spare(u, M.len(rest), f, mm)) -> T.Le(Nat.add(M.len($Wake), f), mm):
  match u:
    case P.R0{}:
      @lin{lw + f <= mm | lr + (1 + f) <= mm : h | lw <= 1 + lr : O.len_woke(Nat.is_eq(n3, 60n), 3n, rest)}
    case P.R1{x}:
      h
    case P.R2{x, y}:
      h
    case P.R3{x, y, z}:
      h

def spare_more(u: P.Ride, +y: U32, +n: Nat, +f: Nat, +mm: Nat, +h: @le{n + f <= mm}) -> Spare(more(u, y), n, f, mm):
  match u:
    case P.R0{}:
      h
    case P.R1{x}:
      h
    case P.R2{x, y2}:
      h
    case P.R3{x, y2, z}:
      h

# Refused: then the belt isn't empty.
def Filled(u: P.Ride) -> Type:
  &c:Nat -> {P.len(u) == 1n+c : Nat}

def refused(u: P.Ride, +c: Bool, +h: {lets_in(u, c) == False{} : Bool}) -> Filled(u):
  match u:
    case P.R0{}:
      Empty.absurd(Filled(P.R0{}), A.true_false(h))
    case P.R1{x}:
      (0n, {==})
    case P.R2{x, y}:
      (1n, {==})
    case P.R3{x, y, z}:
      (2n, {==})

def spare_kept(u: P.Ride, +c: Bool, +ec: {lets_in(u, c) == False{} : Bool}, +n: Nat, +f: Nat, +mm: Nat, +h: @le{n + f <= mm}) -> Spare(u, n, f, mm):
  match u:
    case P.R0{}:
      Empty.absurd(Spare(P.R0{}, n, f, mm), A.true_false(ec))
    case P.R1{x}:
      h
    case P.R2{x, y}:
      h
    case P.R3{x, y, z}:
      h

# ---- What a press can start on ----

# It holds three graphite at most, and there is room for ten.
def starts(m: Nat, b: Nat, +few: T.Le(m, 3n)) -> {((True{} && ((Bool.not(False{}) || False{}) && Nat.is_lt(m, 10n))) && (Nat.is_le(0n, m) && (Nat.is_le(2n, 2n+b) && True{}))) == True{} : Bool}:
  match m b:
    case 0n 0n:
      {==}
    case 0n 1n+x:
      {==}
    case 1n 0n:
      {==}
    case 1n 1n+x:
      {==}
    case 2n 0n:
      {==}
    case 2n 1n+x:
      {==}
    case 3n 0n:
      {==}
    case 3n 1n+x:
      {==}
    case 4n+y b:
      Empty.absurd({((True{} && ((Bool.not(False{}) || False{}) && Nat.is_lt(4n+y, 10n))) && (Nat.is_le(0n, 4n+y) && (Nat.is_le(2n, 2n+b) && True{}))) == True{} : Bool}, M.clash(few))

def lacks(m: Nat, a: Nat, +few: T.Le(m, 3n), +less: T.Le(a, 1n)) -> {((True{} && ((Bool.not(False{}) || False{}) && Nat.is_lt(m, 10n))) && (Nat.is_le(0n, m) && (Nat.is_le(2n, a) && True{}))) == False{} : Bool}:
  match m a:
    case 0n 0n:
      {==}
    case 0n 1n:
      {==}
    case 1n 0n:
      {==}
    case 1n 1n:
      {==}
    case 2n 0n:
      {==}
    case 2n 1n:
      {==}
    case 3n 0n:
      {==}
    case 3n 1n:
      {==}
    case 4n+y a:
      Empty.absurd({((True{} && ((Bool.not(False{}) || False{}) && Nat.is_lt(4n+y, 10n))) && (Nat.is_le(0n, 4n+y) && (Nat.is_le(2n, a) && True{}))) == False{} : Bool}, M.clash(few))
    case m 2n+y:
      Empty.absurd({((True{} && ((Bool.not(False{}) || False{}) && Nat.is_lt(m, 10n))) && (Nat.is_le(0n, m) && (Nat.is_le(2n, 2n+y) && True{}))) == False{} : Bool}, M.clash(less))

# ---- When a craft ends, the last one ended 40 ticks before ----

def no_wait(wait: Nat, +t: M.Timing, +left: Nat, +p: U32, w: C.Wound(t, left, wait, p), +ends: M.No(U32.is_lt(C.stepped(t, p), C.full(t)))) -> {wait == 0n : Nat}:
  match wait:
    case 0n:
      {==}
    case 1n++i:
      Empty.absurd({1n+i == 0n : Nat}, A.true_false(Equal.trans(Bool, True{}, U32.is_lt(C.stepped(t, p), C.full(t)), False{}, Equal.sym(Bool, U32.is_lt(C.stepped(t, p), C.full(t)), True{}, C.calm_on(t, left, i, p, w)), ends)))

def pred_40(wait: Nat, +h: T.Le(wait, 40n)) -> T.Le(A.pred(wait), 40n):
  match wait:
    case 0n:
      {==}
    case 1n++i:
      A.le_trans(i, 1n+i, 40n, A.le_succ(i), h)

# The belt is woken: its turn is to come at least as often as before.
#= Sevens = +n0: Nat, +n1: Nat, +n2: Nat, +n3: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +g0: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +g4: Nat, +g5: Nat, +g6: Nat
def turn_up(+b: Bool, +todo: +List<Nat>, +done: +List<Nat>, $Sevens, h: U.All([n0, n1, n2, n3, n4, n5, n6], [g0, g1, g2, g3, g4, g5, g6], todo, done)) -> T.Le(g3, L.count(M.wake(b, 3n, todo), 3n)):
  ((h0, (h1, (h2, ((one, its), more)))), low) = h
  %its : T.Le(_, L.count(M.wake(b, 3n, todo), 3n))
  U.count_woke(b, 3n, todo)

def once3(+g0: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +g4: Nat, +g5: Nat, +g6: Nat, h: U.Once([g0, g1, g2, g3, g4, g5, g6])) -> T.Le(g3, 1n):
  (h0, (h1, (h2, (h3, more)))) = h
  h3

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

def none_left(+k: Nat, +g: Nat, +n: Nat, +y: Bool, +a: Nat, +d: Nat, +e: Nat, +f: Nat, +f4: Nat, st: X.Side(k, g, n, y, a, 0n, d, e, f, f4)) -> Empty:
  ((x, z), more) = st
  M.clash(z)

def at_most(+m: Nat, +o: Nat, +h: @le{m + o <= 3}) -> T.Le(m, 3n):
  @lin{m <= 3 | m + o <= 3 : h}

def other_wait(+t: M.Timing, +k: Nat, +g: Nat, +base: Nat, +n: Nat, +y: Bool, +a: Nat, +p: U32, +left: Nat, +wait: Nat, +d: Nat, +c: Nat, +e: Nat, +f: Nat, +f4: Nat, h: One(t, k, g, base, n, y, a, p, left, wait, d, c, e, f, f4)) -> T.Le(wait, 40n):
  (x, (y2, (w, z))) = h
  z

def second_(-A: Data, -B: Data, h: M.Both(A, B)) -> B:
  (a, b) = h
  b

def quiet_none(n: Nat, +j: Nat) -> E.Quiet(n, 0n, j):
  match n:
    case 0n:
      Unit{}
    case 1n+c:
      Unit{}
'''

SIDE = '''
# ---- The @SIDE press ----

#= Mine_I = One(t, k, g, base, $Coal, @YI, a, p, left_I, wait_I, d_I, c_I, e, 0n, f4)
#= Other_I = One(t, k, g, base, $Coal, @YO, a_O, p_O, left_O, wait_O, d_O, c_O, e, f_O, f4)
#= Cells_I = cells(@NEW, b, $belts)
#= Work_I = G.Work{cells($old, b, $belts), done, rest, sold, False{}, False{}}
#= Fs_I = [@F0, 0n, f3, f4, h5, f6]
#= Goal_I = Fine($env, $sup, mm,
#= After_I = G.settle(@In, G.Moved{oven($press), $Work_I})
#= Dump_I = G.dump(B.fire_of(tk), $Parts, tk, @In, @NEAR,
#= Counts_I = +left_I: Nat, +wait_I: Nat, +d_I: Nat, +c_I: Nat, +left_O: Nat, +wait_O: Nat, +d_O: Nat, +c_O: Nat, $Way, +f_O: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat
#= counts_I = left_I, wait_I, d_I, c_I, left_O, wait_O, d_O, c_O, $way, f_O, f3, f4, h5, f6
#= Sum_I = T.Le(Nat.add(c_I, c_O), Nat.add(P.len(u), Nat.add(Nat.add(m, m_O), Nat.add(sold, was))))
#= All_I = U.All($Naps, $Fs_I, rest, @In <> done)
#: ln = P.len(u)

# Its turn is over.
def done_I($Env, $Sup, $Old, $Press, $Rest, $Counts_I, all: $All_I, mine: $Mine_I, other: $Other_I, ins: $Ins, +outs: $Outs,
  room: E.Room(P.len(u), m, m_O, j, tag, z, eo, wait_I, 0n, 0n, wait_O, f_O, f_O, f3), +sum: $Sum_I, +few: T.Le(Nat.add(M.len(rest), f_O), mm)) -> $Goal_I $After_I):
  (St{@NEW, b, $belts, sold}, (Gh{@GH, e, eo, z, @TAG, @F01, f3, f4, h5, f6}, (rest, (@In <> done, ({==},
    ((all, (@ONES, (ins, (outs, (@ROOM,
      @lin{c0 + c1 <= ln + ((@M0 + @M1) + (sold + was)) | c_I + c_O <= ln + ((m + m_O) + (sold + was)) : sum}))))),
      @FEW))))))

# It hands one out, or nobody takes it.
#= Taker = lets_in(u, U32.is_lt(M.side_gap(), low3))
#= HandOut_I = G.settle(@In, G.dumped(_, P.press(), [1n+h, a], p, turn, $Work_I))
#= Laid_I = G.Work{cells($old, b, more(u, M.middle()), low_of(u, low3), 0n, r, low4, n4, n5), done, $Wake, sold, False{}, False{}}
#= PressH = +a: Nat, +h: Nat, +p: U32, +turn: Nat

def holds_I($Env, $Sup, $Old, $PressH, $Rest, $Counts_I, +all: $All_I, mine: $Mine_I, other: $Other_I, ins: $Ins, +outs: $Outs,
  room: E.Room(P.len(u), 1n+h, m_O, j, tag, z, eo, wait_I, 0n, 1n, wait_O, f_O, f_O, f3),
  +sum: T.Le(Nat.add(c_I, c_O), Nat.add(P.len(u), Nat.add(Nat.add(1n+h, m_O), Nat.add(sold, was)))), +spare: Spare(u, M.len(rest), f_O, mm), filled: Filled(u)) -> $Goal_I G.settle(@In, G.Moved{oven(a, 1n+h, p, turn), $Work_I})):
  (+c, its) = filled
  done_I($env, $sup, $old, a, 1n+h, p, turn, $rest_, $counts_I, all, mine, other, ins, outs,
    E.nothing_out(P.len(u), 1n+h, m_O, j, tag, z, eo, wait_I, 0n, 1n, wait_O, f_O, f_O, f3, (%Equal.sym(Nat, P.len(u), 1n+c, its) : E.Quiet(_, 1n+h, j); Unit{}), room), sum, spare_end(u, M.len(rest), f_O, mm, spare))

def hands_I(c: Bool, $Env, $Sup, $Old, $PressH, $Rest, $Counts_I, +ec: {$Taker == c : Bool}, +gear: Slow(s, o1, gp, v, mid), +all: $All_I,
  mine: $Mine_I, other: $Other_I, ins: $Ins, +outs: $Outs,
  room: E.Room(P.len(u), 1n+h, m_O, j, tag, z, eo, wait_I, 0n, 1n, wait_O, f_O, f_O, f3),
  +sum: T.Le(Nat.add(c_I, c_O), Nat.add(P.len(u), Nat.add(Nat.add(1n+h, m_O), Nat.add(sold, was)))), +spare: Spare(u, M.len(rest), f_O, mm)) -> $Goal_I G.settle(@In, G.dumped(sent_if(c, @ORDER, $Laid_I), P.press(), [1n+h, a], p, turn, $Work_I))):
  match c:
    case True{}:
      (out, long) = outs
      +f3b = {L.count($Wake, 3n) : Nat}
      +got = {E.hands(P.len(u), h, m_O, j, tag, z, eo, wait_I, 0n, 1n, wait_O, f_O, f_O, f3, 0n, long, room) :
        M.Both(T.Le(E.start(P.len(u), eo), 15n), E.Room(1n+P.len(u), h, m_O, j, tag, z, E.start(P.len(u), eo), wait_I, 0n, 0n, wait_O, f_O, f_O, f3))}
      +longer = {len_more(u, U32.is_lt(M.side_gap(), low3), M.middle(), ec) : {P.len(more(u, M.middle())) == 1n+P.len(u) : Nat}}
      %Equal.sym(Nat, Nat.sub(h, 0n), h, sub_zero(h)) : $Goal_I G.settle(@In, G.Moved{oven(a, _, p, next_turn(@ORDER)), $Laid_I}))
      done_I($env, $sup, $old, a, h, p, next_turn(@ORDER), b, more(u, M.middle()), low_of(u, low3), 0n, r, low4, n4, n5, sold, $Wake, done, mm,
        left_I, wait_I, d_I, c_I, left_O, wait_O, d_O, c_O, e, E.start(P.len(u), eo), z, tag, f_O, f3b, f4, h5, f6,
        (%Equal.sym(Nat, nap_of(more(u, M.middle()), 0n), 0n, nap_more(u, M.middle())) : U.All([0n, 0n, 60n, _, nap_of(r, n4), n5, 0n], [@F0, 0n, f3b, f4, h5, f6], $Wake, @In <> done)
          U.woke(3n, Nat.is_eq($Nap, 60n), $Naps, $Fs_I, rest, @In <> done, {==}, {==}, all)),
        mine, other, ins, (outward_more(u, M.middle(), {==}, s, o1, gp, v, mid, eo, gear, out), T.first(T.Le(E.start(P.len(u), eo), 15n), E.Room(1n+P.len(u), h, m_O, j, tag, z, E.start(P.len(u), eo), wait_I, 0n, 0n, wait_O, f_O, f_O, f3), got)),
        (%Equal.sym(Nat, P.len(more(u, M.middle())), 1n+P.len(u), longer) : E.Room(_, h, m_O, j, tag, z, E.start(P.len(u), eo), wait_I, 0n, 0n, wait_O, f_O, f_O, f3b)
          E.room_up(P.len(u), h, m_O, j, tag, z, E.start(P.len(u), eo), wait_I, 0n, 0n, wait_O, f_O, f_O, f3, f3b, turn_up(Nat.is_eq($Nap, 60n), rest, @In <> done, 0n, 0n, 60n, $Nap, nap_of(r, n4), n5, 0n, @F0, 0n, f3, f4, h5, f6, all),
            T.second(T.Le(E.start(P.len(u), eo), 15n), E.Room(1n+P.len(u), h, m_O, j, tag, z, E.start(P.len(u), eo), wait_I, 0n, 0n, wait_O, f_O, f_O, f3), got))),
        (%Equal.sym(Nat, P.len(more(u, M.middle())), 1n+P.len(u), longer) : T.Le(Nat.add(c_I, c_O), Nat.add(_, Nat.add(Nat.add(h, m_O), Nat.add(sold, was))))
          @lin{c_I + c_O <= (1 + ln) + ((h + m_O) + (sold + was)) | c_I + c_O <= ln + (((1 + h) + m_O) + (sold + was)) : sum}),
        spare_woke(u, n3, rest, f_O, mm, spare))
    case False{}:
      holds_I($env, $sup, $old, a, h, p, turn, $rest_, $counts_I, all, mine, other, ins, outs, room, sum, spare, refused(u, U32.is_lt(M.side_gap(), low3), ec))

# Every 5 ticks, if it holds some.
def fires_I(c: Bool, m: Nat, $Env, $Sup, $Old, +a: Nat, +p: U32, +turn: Nat, $Rest, $Counts_I, +ec: {c == Nat.is_eq(j, 0n) : Bool}, +gear: Slow(s, o1, gp, v, mid), +all: $All_I,
  mine: $Mine_I, other: $Other_I, ins: $Ins, +outs: $Outs,
  room: E.Room(P.len(u), m, m_O, j, tag, z, eo, wait_I, 0n, 1n, wait_O, f_O, f_O, f3), +sum: $Sum_I, +spare: Spare(u, M.len(rest), f_O, mm)) -> $Goal_I G.settle(@In, G.dump(c, $Parts, tk, @In, @NEAR, G.Moved{oven($press), $Work_I}))):
  match c m:
    case False{} +m:
      done_I($env, $sup, $old, a, m, p, turn, $rest_, $counts_I, all, mine, other, ins, outs,
        E.nothing_out(P.len(u), m, m_O, j, tag, z, eo, wait_I, 0n, 1n, wait_O, f_O, f_O, f3, quiet_later(P.len(u), m, j, ec), room), sum, spare_end(u, M.len(rest), f_O, mm, spare))
    case True{} 0n:
      done_I($env, $sup, $old, a, 0n, p, turn, $rest_, $counts_I, all, mine, other, ins, outs,
        E.nothing_out(P.len(u), 0n, m_O, j, tag, z, eo, wait_I, 0n, 1n, wait_O, f_O, f_O, f3, quiet_none(P.len(u), j), room), sum, spare_end(u, M.len(rest), f_O, mm, spare))
    case True{} 1n++h:
      %Equal.sym(Maybe<&2, G.Sent>, G.unload($Parts, tk, @In, @NEAR, turn, G.only(0n, None{}), $Work_I), sent_if($Taker, @ORDER, $Laid_I), Q.lays_I($plant, $old, b, $belts, turn, rest, done, sold)) : $Goal_I $HandOut_I)
      hands_I($Taker, $env, $sup, $old, a, h, p, turn, $rest_, $counts_I, {==}, gear, all, mine, other, ins, outs, room, sum, spare)

# ---- A craft in work ----

#= CountsL_I = +wait_I: Nat, +d_I: Nat, +c_I: Nat, +left_O: Nat, +wait_O: Nat, +d_O: Nat, +c_O: Nat, $Way, +f_O: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat
#= Rows_I = $Env, $Sup, $Old, +turn: Nat, $Rest, $Counts_I
#= Shape_I = X.Side(k, g, $Coal, @YI,
#= Mines_I = +st: $Shape_I 2n+a, left_I, d_I, e, 1n, f4), +paid: S.Paid(k, base, left_I, d_I, c_I), +wound: C.Wound(t, left_I, wait_I, p), +w40: T.Le(wait_I, 40n)
#= GearsP_I = $Gears_I
#= Gears_I = $Fires, +gear: Slow(s, o1, gp, v, mid), +f3few: T.Le(f3, 1n), +wo40: T.Le(wait_O, 40n), +all: $All_I, other: $Other_I, ins: $Ins, +outs: $Outs
#= gears_I = fj, gear, f3few, wo40, all, other, ins, outs
#= RoomNow_I = room: E.Room(P.len(u), m, m_O, j, tag, z, eo, wait_I, 1n, 1n, wait_O, f_O, f_O, f3), +sum: $Sum_I, +few: T.Le(Nat.add(M.len(rest), 1n+f_O), mm)
#= roomnow = room, sum, few

def works_I($Env, $Sup, $Old, $Press, $Rest, $Counts_I, +i: Nat, $Gears_I, did: H.Worked(k, g, X.behind(@YI), X.who($Coal, @YI), X.half($Coal, @YI), 2n+a, i, d_I, e, f4, Nat.mul(1n, k)),
  +paid: S.Paid(k, base, 1n+i, d_I, c_I), +wound: C.Wound(t, i, A.pred(wait_I), C.cut(C.stepped(t, p))), +w40: T.Le(wait_I, 40n), $RoomNow_I) -> $Goal_I G.settle(@In, $Dump_I G.Moved{oven(2n+a, m, C.cut(C.stepped(t, p)), turn), $Work_I}))):
  (+y, both) = did
  (less, st) = both
  fires_I(B.fire_of(tk), m, $env, $sup, $old, 2n+a, C.cut(C.stepped(t, p)), turn, $rest_, i, A.pred(wait_I), y, c_I, left_O, wait_O, d_O, c_O, $way, f_O, f3, f4, h5, f6, fj, gear, all,
    (st, (S.paid_work(k, base, i, d_I, y, c_I, less, paid), (wound, pred_40(wait_I, w40)))), other, ins, outs,
    E.turns(P.len(u), m, m_O, j, tag, z, eo, wait_I, 1n, wait_O, f_O, f_O, f3, f3few, room), sum, spare(u, M.len(rest), f_O, mm, few))

def warms_I(left_I: Nat, $Env, $Sup, $Old, $Press, $Rest, $CountsL_I, $Gears_I, +on: M.Yes(U32.is_lt(C.stepped(t, p), C.full(t))), $Mines_I, $RoomNow_I) ->
    $Goal_I G.settle(@In, $Dump_I G.Moved{oven(2n+a, m, C.cut(C.stepped(t, p)), turn), $Work_I}))):
  match left_I:
    case 0n:
      Empty.absurd($Goal_I G.settle(@In, $Dump_I G.Moved{oven(2n+a, m, C.cut(C.stepped(t, p)), turn), $Work_I}))), none_left(k, g, $Coal, @YI, 2n+a, d_I, e, 1n, f4, st))
    case 1n++i:
      +both = {C.wound_on(t, i, wait_I, p, wound, on) : M.Both(T.Le(1n, i), C.Wound(t, i, A.pred(wait_I), C.cut(C.stepped(t, p))))}
      works_I($env, $sup, $old, $press, $rest_, 1n+i, wait_I, d_I, c_I, left_O, wait_O, d_O, c_O, $way, f_O, f3, f4, h5, f6, i, $gears_I,
        H.works(k, g, X.behind(@YI), X.who($Coal, @YI), X.half($Coal, @YI), a, i, d_I, e, f4, T.first(T.Le(1n, i), C.Wound(t, i, A.pred(wait_I), C.cut(C.stepped(t, p))), both), st),
        paid, T.second(T.Le(1n, i), C.Wound(t, i, A.pred(wait_I), C.cut(C.stepped(t, p))), both), w40, $roomnow)

# ---- The end of a craft ----

#= Fresh = C.cut((C.stepped(t, p) - C.full(t) : U32))
#= Left_I = +y: Nat, st: $Shape_I a, 90n, y, e, 0n, f4), paid: S.Paid(k, base, 90n, y, 1n+c_I), +wound: C.Wound(t, 90n, 40n, $Fresh)
#= Sent_I = $Goal_I G.settle(@In, $Dump_I G.crafted(sent_if(c, @ORDER, $Laid_I), P.press(), [m, a], $Fresh, turn, $Work_I))))
#= RoomEnd_I = +room: E.Room(P.len(u), m, m_O, j, tag, z, eo, 0n, 1n, 1n, wait_O, f_O, f_O, f3), +sum: $Sum_I, +few: T.Le(Nat.add(M.len(rest), 1n+f_O), mm)
#= Eo2 = E.start(P.len(u), eo)
#= Made_I = &tag2:Nat -> &z2:Nat -> M.Both(T.Le($Eo2, 15n), E.Room(1n+P.len(u), m, m_O, j, tag2, z2, $Eo2, 40n, 0n, 1n, wait_O, f_O, f_O, f3))

# The new graphite lies on the belt out ...
def laid_I($Env, $Sup, $Old, $Press, $Rest, $Counts_I, $Gears_I, +ec: {$Taker == True{} : Bool}, $Left_I, +sum: $Sum_I, +few: T.Le(Nat.add(M.len(rest), 1n+f_O), mm), made: $Made_I) ->
    $Goal_I G.settle(@In, $Dump_I G.Moved{oven(a, m, $Fresh, next_turn(@ORDER)), $Laid_I}))):
  (out, long) = outs
  (+tag2, more1) = made
  (+z2, more2) = more1
  (long2, room2) = more2
  +f3b = {L.count($Wake, 3n) : Nat}
  +longer = {len_more(u, U32.is_lt(M.side_gap(), low3), M.middle(), ec) : {P.len(more(u, M.middle())) == 1n+P.len(u) : Nat}}
  fires_I(B.fire_of(tk), m, $env, $sup, $old, a, $Fresh, next_turn(@ORDER), b, more(u, M.middle()), low_of(u, low3), 0n, r, low4, n4, n5, sold, $Wake, done, mm,
    90n, 40n, y, 1n+c_I, left_O, wait_O, d_O, c_O, e, $Eo2, z2, tag2, f_O, f3b, f4, h5, f6, fj, gear,
    (%Equal.sym(Nat, nap_of(more(u, M.middle()), 0n), 0n, nap_more(u, M.middle())) : U.All([0n, 0n, 60n, _, nap_of(r, n4), n5, 0n], [@F0, 0n, f3b, f4, h5, f6], $Wake, @In <> done)
      U.woke(3n, Nat.is_eq($Nap, 60n), $Naps, $Fs_I, rest, @In <> done, {==}, {==}, all)),
    (st, (paid, (wound, {==}))), other, ins, (outward_more(u, M.middle(), {==}, s, o1, gp, v, mid, eo, gear, out), long2),
    (%Equal.sym(Nat, P.len(more(u, M.middle())), 1n+P.len(u), longer) : E.Room(_, m, m_O, j, tag2, z2, $Eo2, 40n, 0n, 1n, wait_O, f_O, f_O, f3b)
      E.room_up(P.len(u), m, m_O, j, tag2, z2, $Eo2, 40n, 0n, 1n, wait_O, f_O, f_O, f3, f3b, turn_up(Nat.is_eq($Nap, 60n), rest, @In <> done, 0n, 0n, 60n, $Nap, nap_of(r, n4), n5, 0n, @F0, 0n, f3, f4, h5, f6, all), room2)),
    (%Equal.sym(Nat, P.len(more(u, M.middle())), 1n+P.len(u), longer) : T.Le(Nat.add(1n+c_I, c_O), Nat.add(_, Nat.add(Nat.add(m, m_O), Nat.add(sold, was))))
      @lin{(1 + c_I) + c_O <= (1 + ln) + ((m + m_O) + (sold + was)) | c_I + c_O <= ln + ((m + m_O) + (sold + was)) : sum}),
    spare_more(u, M.middle(), M.len($Wake), f_O, mm, spare_woke(u, n3, rest, f_O, mm, spare(u, M.len(rest), f_O, mm, few))))

# ... or the belt has no room, and the press keeps it.
def kept_I($Env, $Sup, $Old, $Press, $Rest, $Counts_I, $Gears_I, +ec: {$Taker == False{} : Bool}, $Left_I, $RoomEnd_I, filled: Filled(u)) ->
    $Goal_I G.settle(@In, $Dump_I G.Moved{oven(a, 1n+m, $Fresh, turn), $Work_I}))):
  (+c, its_) = filled
  +its = {its_ : {P.len(u) == 1n+c : Nat}}
  fires_I(B.fire_of(tk), 1n+m, $env, $sup, $old, a, $Fresh, turn, $rest_, 90n, 40n, y, 1n+c_I, left_O, wait_O, d_O, c_O, e, eo, Nat.add(20n, z), 2n, f_O, f3, f4, h5, f6, fj, gear, all,
    (st, (paid, (wound, {==}))), other, ins, outs,
    (%Equal.sym(Nat, P.len(u), 1n+c, its) : E.Room(_, 1n+m, m_O, j, 2n, Nat.add(20n, z), eo, 40n, 0n, 1n, wait_O, f_O, f_O, f3)
      E.keeps(c, m, m_O, j, tag, z, eo, 0n, 1n, wait_O, f_O, f_O, f3, f3few, wo40, (%its : E.Room(_, m, m_O, j, tag, z, eo, 0n, 1n, 1n, wait_O, f_O, f_O, f3); room))),
    @lin{(1 + c_I) + c_O <= ln + (((1 + m) + m_O) + (sold + was)) | c_I + c_O <= ln + ((m + m_O) + (sold + was)) : sum},
    spare_kept(u, U32.is_lt(M.side_gap(), low3), ec, M.len(rest), f_O, mm, fewer(M.len(rest), f_O, mm, few)))

def goes_I(c: Bool, $Env, $Sup, $Old, $Press, $Rest, $Counts_I, $GearsP_I, +ec: {$Taker == c : Bool}, $Left_I, $RoomEnd_I) -> $Sent_I:
  match c:
    case True{}:
      laid_I($env, $sup, $old, $press, $rest_, $counts_I, $gears_I, ec, y, st, paid, wound, sum, few,
        E.lays(P.len(u), m, m_O, j, tag, z, eo, 0n, 1n, wait_O, f_O, f_O, f3, f3few, wo40, second_(Outward(o1, v, u, eo), T.Le(eo, 15n), outs), room))
    case False{}:
      kept_I($env, $sup, $old, $press, $rest_, $counts_I, $gears_I, ec, y, st, paid, wound, room, sum, few, refused(u, U32.is_lt(M.side_gap(), low3), ec))

#= Unload_I = G.unload($Parts, tk, @In, @NEAR, turn, G.only(0n, None{}), $Work_I)
#= Crafted_I = $Goal_I G.settle(@In, $Dump_I G.crafted(_, P.press(), [m, a], $Fresh, turn, $Work_I))))
def over_I($Env, $Sup, $Old, $Press, $Rest, $Counts_I, $GearsP_I, did: H.Worked(k, g, X.behind(@YI), X.who($Coal, @YI), X.half($Coal, @YI), a, 90n, d_I, e, f4, Nat.mul(left_I, k)),
  +paid: S.Paid(k, base, left_I, d_I, c_I), +wound: C.Wound(t, 90n, 40n, $Fresh), $RoomEnd_I) -> $Goal_I G.settle(@In, $Dump_I G.crafted($Unload_I, P.press(), [m, a], $Fresh, turn, $Work_I)))):
  (+y, both) = did
  (less, st) = both
  %Equal.sym(Maybe<&2, G.Sent>, $Unload_I, sent_if($Taker, @ORDER, $Laid_I), Q.lays_I($plant, $old, b, $belts, turn, rest, done, sold)) : $Crafted_I
  goes_I($Taker, $env, $sup, $old, $press, $rest_, $counts_I, $gears_I, {==}, y, st, S.paid_over(k, base, left_I, d_I, y, c_I, less, paid), wound, room, sum, few)

#= Heats_I = $Goal_I G.settle(@In, $Dump_I G.heat(c, P.press(), [m, 2n+a], C.stepped(t, p), C.full(t), turn, $Parts, tk, @In, @NEAR, $Work_I))))
def heats_I(c: Bool, $Env, $Sup, $Old, $Press, $Rest, $Counts_I, $GearsP_I, +ec: {U32.is_lt(C.stepped(t, p), C.full(t)) == c : Bool}, $Mines_I, $RoomNow_I) -> $Heats_I:
  match c:
    case True{}:
      warms_I(left_I, $env, $sup, $old, $press, $rest_, wait_I, d_I, c_I, left_O, wait_O, d_O, c_O, $way, f_O, f3, f4, h5, f6, $gears_I, ec, st, paid, wound, w40, $roomnow)
    case False{}:
      %Equal.sym(Nat, Nat.sub(m, 0n), m, sub_zero(m)) : $Goal_I G.settle(@In, $Dump_I G.crafted($Unload_I, P.press(), [_, Nat.sub(a, 0n)], $Fresh, turn, $Work_I))))
      %Equal.sym(Nat, Nat.sub(a, 0n), a, sub_zero(a)) : $Goal_I G.settle(@In, $Dump_I G.crafted($Unload_I, P.press(), [m, _], $Fresh, turn, $Work_I))))
      over_I($env, $sup, $old, $press, $rest_, $counts_I, $gears_I, H.ends(k, g, X.behind(@YI), X.who($Coal, @YI), X.half($Coal, @YI), a, left_I, d_I, e, f4, st), paid, C.wound_over(t, left_I, wait_I, p, wound, ec),
        (%no_wait(wait_I, t, left_I, p, wound, ec) : E.Room(P.len(u), m, m_O, j, tag, z, eo, _, 1n, 1n, wait_O, f_O, f_O, f3); room), sum, few)

# ---- Its turn ----

#= ReadyC_I = G.cook(_, P.press(), [m, a], p, turn, C.gain(t), C.full(t), $Parts, tk, @In, @NEAR, $Work_I)
#= VisitB_I = G.visit(Some{oven(a, m, p, turn)}, Some{G.Oven{True{}, False{}, C.gain(t), C.full(t), @NEAR}}, $Parts, tk, @In, $Work_I)
#= MinesB_I = +st: $Shape_I a, left_I, d_I, e, 1n, f4), +paid: S.Paid(k, base, left_I, d_I, c_I), +wound: C.Wound(t, left_I, wait_I, p), +w40: T.Le(wait_I, 40n)
#= PressM = +m: Nat, +p: U32, +turn: Nat
#= ReadyB = ((True{} && ((Bool.not(False{}) || False{}) && Nat.is_lt(m, 10n))) && (Nat.is_le(0n, m) && (Nat.is_le(2n, a) && True{})))

def lazy_I($Env, $Sup, $Old, $Press, $Rest, $Counts_I, $GearsP_I, +less: T.Le(a, 1n), +m3: T.Le(m, 3n), $MinesB_I, $RoomNow_I) -> $Goal_I $VisitB_I):
  %Equal.sym(Bool, $ReadyB, False{}, lacks(m, a, m3, less)) : $Goal_I G.settle(@In, $Dump_I $ReadyC_I)))
  fires_I(B.fire_of(tk), m, $env, $sup, $old, a, p, turn, $rest_, $counts_I, fj, gear, all,
    (H.waits(k, g, X.behind(@YI), X.who($Coal, @YI), X.half($Coal, @YI), a, left_I, d_I, e, 1n, f4, less, st), (paid, (wound, w40))), other, ins, outs,
    E.idles(P.len(u), m, m_O, j, tag, z, eo, wait_I, 1n, wait_O, f_O, f_O, f3, room), sum, spare(u, M.len(rest), f_O, mm, few))

def turn_I(a: Nat, $Env, $Sup, $Old, $PressM, $Rest, $Counts_I, $GearsP_I, +m3: T.Le(m, 3n), $MinesB_I, $RoomNow_I) -> $Goal_I $VisitB_I):
  match a:
    case 0n:
      lazy_I($env, $sup, $old, 0n, m, p, turn, $rest_, $counts_I, $gears_I, {==}, m3, st, paid, wound, w40, $roomnow)
    case 1n:
      lazy_I($env, $sup, $old, 1n, m, p, turn, $rest_, $counts_I, $gears_I, {==}, m3, st, paid, wound, w40, $roomnow)
    case 2n++a:
      %Equal.sym(Bool, ((True{} && ((Bool.not(False{}) || False{}) && Nat.is_lt(m, 10n))) && (Nat.is_le(0n, m) && (Nat.is_le(2n, 2n+a) && True{}))), True{}, starts(m, a, m3)) :
        $Goal_I G.settle(@In, $Dump_I G.cook(_, P.press(), [m, 2n+a], p, turn, C.gain(t), C.full(t), $Parts, tk, @In, @NEAR, $Work_I))))
      heats_I(U32.is_lt(C.stepped(t, p), C.full(t)), $env, $sup, $old, a, m, p, turn, $rest_, $counts_I, $gears_I, {==}, st, paid, wound, w40, $roomnow)

#= Fields = $Press0, $Press1, +b: Bool, $Belts, +sold: Nat
#= fields = $press0, $press1, b, $belts, sold
#= More = M.Both(M.Both(One(t, k, g, base, $Coal, Bool.not(b), a0, p0, $count0, e, f0, f4), One(t, k, g, base, $Coal, b, a1, p1, $count1, e, f1, f4)), M.Both($Ins, M.Both($Outs, M.Both(E.Room(P.len(u), m0, m1, j, tag, z, eo, wait0, f0, f0, wait1, f1, f1, f3), T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was))))))))
#= Got_I = M.Both({f_I == 1n : Nat}, $All_I)

def taken_I($Env, $Sup, $Old, $Rest, $Counts_I, +f_I: Nat, $Fires, +gear: Slow(s, o1, gp, v, mid), +f3few: T.Le(f3, 1n), got: $Got_I, more: $More, +few: T.Le(Nat.add(M.len(rest), Nat.add(f0, f1)), mm)) ->
    $Goal_I G.visit(Some{oven(a_I, m_I, p_I, t_I)}, Some{G.Oven{True{}, False{}, C.gain(t), C.full(t), @NEAR}}, $Parts, tk, @In, $Work_I)):
  (+one, all_) = got
  (@ONESP, (ins_, (outs_, (room_, sum_)))) = more
  +w40 = {w40_ : T.Le(wait_I, 40n)}
  +other = {other_ : One(t, k, g, base, $Coal, @YO, a_O, p_O, left_O, wait_O, d_O, c_O, e, f_O, f4)}
  +room = {@ROOMIN : E.Room(P.len(u), m_I, m_O, j, @TAG, z, eo, wait_I, f_I, f_I, wait_O, f_O, f_O, f3)}
  +wo40 = {other_wait(t, k, g, base, $Coal, @YO, a_O, p_O, left_O, wait_O, d_O, c_O, e, f_O, f4, other) : T.Le(wait_O, 40n)}
  turn_I(a_I, $env, $sup, $old, m_I, p_I, t_I, $rest_, left_I, wait_I, d_I, c_I, left_O, wait_O, d_O, c_O, e, eo, z, @TAG, f_O, f3, f4, h5, f6, fj, gear, f3few, wo40, all_, other, ins_, outs_,
    at_most(m_I, m_O, E.holds_few(P.len(u), m_I, m_O, j, @TAG, z, eo, wait_I, f_I, f_I, wait_O, f_O, f_O, f3, f3few, w40, wo40, room)),
    (%one : $Shape_I a_I, left_I, d_I, e, _, f4); st_), paid_, wound_, w40,
    (%one : E.Room(P.len(u), m_I, m_O, j, @TAG, z, eo, wait_I, _, _, wait_O, f_O, f_O, f3); room),
    @lin{c_I + c_O <= ln + ((m_I + m_O) + (sold + was)) | c0 + c1 <= ln + ((m0 + m1) + (sold + was)) : sum_},
    @lin{lr + (1 + f_O) <= mm | lr + (f0 + f1) <= mm : few | 1 <= f_I : A.le_of_eq(1n, f_I, Equal.sym(Nat, f_I, 1n, one))})
'''


# (the two sides differ only in who comes first)
def side(i):
    o = 1 - i
    t = SIDE
    mine = '(mine, other)' if i == 0 else '(other, mine)'
    room = 'room' if i == 0 else 'E.room_swap(P.len(u), m, m_O, j, tag, z, eo, wait_I, 0n, 0n, wait_O, f_O, f_O, f3, room)'
    fill = {
        '@SIDE': ['left', 'right'][i], '@YI': ['Bool.not(b)', 'b'][i], '@YO': ['b', 'Bool.not(b)'][i],
        '@NEW': ['$press, $press1', '$press0, $press'][i], '@F01': ['0n, f_O', 'f_O, 0n'][i], '@F0': ['0n, f_O', 'f_O, 0n'][i],
        '@In': f'{i}n', '@NEAR': ['west(oa)', 'east(ob)'][i], '@ORDER': ['oa', 'ob'][i],
        '@GH': ['left_I, wait_I, d_I, c_I, left_O, wait_O, d_O, c_O', 'left_O, wait_O, d_O, c_O, left_I, wait_I, d_I, c_I'][i],
        '@ONESP': ['((st_, (paid_, (wound_, w40_))), other_)', '(other_, (st_, (paid_, (wound_, w40_))))'][i],
        '@ROOMIN': ['room_', 'E.room_swap(P.len(u), m0, m1, j, tag, z, eo, wait0, f0, f0, wait1, f1, f1, f3, room_)'][i],
        '@FEW': ['few', '@lin{lr + (f_O + 0) <= mm | lr + f_O <= mm : few}'][i],
        '@TAG': ['tag', 'E.swap_tag(tag)'][i], '@ONES': mine, '@ROOM': room, '@M0': ['m', 'm_O'][i], '@M1': ['m_O', 'm'][i],
    }
    for a, b in sorted(fill.items(), key=lambda x: -len(x[0])):
        t = t.replace(a, b)
    return re.sub(r'_I\b', str(i), re.sub(r'_O\b', str(o), t))


print(HEAD + side(0) + side(1))
