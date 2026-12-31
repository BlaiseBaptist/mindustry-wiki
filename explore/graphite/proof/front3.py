"""Writes front3.src: the turns of press A and press B of PressTrio keep all that PressState3 says.

  python3 explore/graphite/proof/front3.py > explore/graphite/proof/front3.src

_I is this press, _O the other of the two that lay graphite on the belt out.
"""
import re

HEAD = '''#include state3.inc
import ./PressBake.bend as Bk
import ./PressDebt.bend as Db
import ./PressOven.bend as Ov
import ./PressSift.bend as Si
import ./PressState3.bend as St
import ./PressSums3Press.bend as ZP
import ./PressSums3Held.bend as ZH
#use St: Good Few Fine work bit Craft Paid3 Coming Going Ticking
#use Ov: Spare Filled

# The turns of press A and press B of PressTrio keep all that PressState3 says. Both lay graphite on the belt out.
# Written by explore/graphite/proof/front3.py and pre.py.

#= Nap = nap_of(u, n4)
#= Wake = M.wake(Nat.is_eq($Nap, 60n), 4n, rest)
#= Open = Q.lets_in(u, U32.is_lt(M.side_gap(), low4))
#= All0 = $Env, $Sup, $Fields, $Ghosts, $Lot
#= all0 = $env, $sup, $fields, $ghosts, $lot
#= Coal3 = P.len(r), l, w, e, bit(Bool.not(b)), bit(b2), last, un
#= Goal = Fine($env, $sup, mm,
#= Outs = M.Both(Outward(o1, sv, u, eo), T.Le(eo, 15n))
#= Sides = +gear: Slow(s, o1, gp, sv, mid), +cc: Craft(t, left2, wait2, p2), +rin: Coming(o1, gp, fv, r, low7, l, w, e, f7), +rgo: Going(o1, sv, v, low8, w8), +tim: Ticking(t, tm, un)
#= sides = gear, cc, rin, rgo, tim
#= New = +a: Nat, +m: Nat, +p: U32, +tn: Nat, +lc: Nat, +wc: Nat, +d3: Nat, +c3: Nat, +yy3: Nat, +vv3: Nat
#= new = a, m, p, tn, lc, wc, d3, c3, yy3, vv3
#= fieldg = $pressA, $pressB, $pressC, $mid, b2, $lift4, $ends, sold
#= Twelve = +n0: Nat, +n1: Nat, +n2: Nat, +n3: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +n11: Nat, +g0: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +g4: Nat, +g5: Nat, +g6: Nat, +g7: Nat, +g8: Nat, +g9: Nat, +g10: Nat, +g11: Nat
#= Ns = [n0, n1, n2, n3, n4, n5, n6, n7, n8, n9, n10, n11]
#= Gs = [g0, g1, g2, g3, g4, g5, g6, g7, g8, g9, g10, g11]

# The belt out is woken: its turn is to come at least as often as before.
def turn_up(+b: Bool, +todo: +List<Nat>, +done: +List<Nat>, $Twelve, h: U.All($Ns, $Gs, todo, done)) -> T.Le(g4, L.count(M.wake(b, 4n, todo), 4n)):
  ((h0, (h1, (h2, (h3, ((one, its), more))))), low) = h
  %its : T.Le(_, L.count(M.wake(b, 4n, todo), 4n))
  U.count_woke(b, 4n, todo)

def second_(-A: Data, -B: Data, h: M.Both(A, B)) -> B:
  (a, b) = h
  b

def once4($Twelve, h: U.Once($Gs)) -> T.Le(g4, 1n):
  (h0, (h1, (h2, (h3, (h4, more))))) = h
  h4

#= HeldArgs = +m1: Nat, +m2: Nat, +wait1: Nat, +wait2: Nat, +w8: Nat, +un: Nat, +last: Nat, +f1: Nat, +f2: Nat, +f6: Nat, +f8: Nat
#= heldargs = m1, m2, wait1, wait2, w8, un, last, f1, f2, f6, f8
#= SumArgs = +a0: Nat, +a1: Nat, +a2: Nat, +n: Nat, +l: Nat, +w: Nat, +e: Nat, +y: Nat, +z2: Nat, +last: Nat, +un: Nat, +left0: Nat, +left1: Nat, +left2: Nat, +yy: Nat, +vv: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +f7: Nat, +f6: Nat
#: lr = M.len(rest)
#: lw = M.len(M.wake(Nat.is_eq(n4, 60n), 4n, rest))
def spare_woke(u: P.Ride, +n4: Nat, +rest: +List<Nat>, +f: Nat, +mm: Nat, +h: Spare(u, M.len(rest), f, mm)) -> T.Le(Nat.add(M.len($Wake), f), mm):
  match u:
    case P.R0{}:
      @lin{lw + f <= mm | lr + (1 + f) <= mm : h | lw <= 1 + lr : O.len_woke(Nat.is_eq(n4, 60n), 4n, rest)}
    case P.R1{x}:
      h
    case P.R2{x, y}:
      h
    case P.R3{x, y, z}:
      h

#: x0 = left0
#: x1 = left1
#: x2 = left2
#: lu = P.len(u)
#: lv = P.len(v)
'''


CRAFT = r'''
# ---- The craft ----

#= fieldT_I = @TWO, $mid, b2, $lift4, $ends, sold
#= Two_I = $env, $sup, $fieldT_I, $ghosts, $lot
#= cellT_I = @TWO, $mid, b2, $liftp, $ends
#= WT_I = G.Work{cells3($cellT_I), done, rest, sold, False{}, False{}}
#= Put_I = $Goal G.settle(@In, G.dump(B.fire_of(tk), $At_I,
#= Cook_I = G.cook(((True{} && ((Bool.not(False{}) || False{}) && Nat.is_lt(m_I, 10n))) && (Nat.is_le(0n, m_I) && (Nat.is_le(2n, a_I) && True{}))), P.press(), [m_I, a_I], p_I, t_I, C.gain(t), C.full(t), $At_I, $Wx)
#= CookT_I = G.cook(((True{} && ((Bool.not(False{}) || False{}) && Nat.is_lt(m_I, 10n))) && (Nat.is_le(0n, m_I) && (Nat.is_le(2n, 2n+a_I) && True{}))), P.press(), [m_I, 2n+a_I], p_I, t_I, C.gain(t), C.full(t), $At_I, $WT_I)
#= On_I = C.stepped(t, p_I)
#= Cut_I = C.cut($On_I)
#= Fresh_I = C.cut((C.stepped(t, p_I) - C.full(t) : U32))
#= SumArgs_I = $Coal3, left0, left1, left2, yy, vv, f_O, f2, f7, f6
#= Before_I = @ONES
#= sumB_I = +sum: Z.Sums(a0, a1, a2, $Before_I
#= sumT_I = +sum: Z.Sums(@SUMT, $Before_I
#= HeldB_I = @HELDB
#= Base_I = $Sides, $Other_I, +mine: Craft(t, left_I, wait_I, p_I), +debt: Db.Debts(k, g, base, Nat.add(left0, Nat.add(left1, left2)), d, c, yy, vv), +seats: $Seats_I, +held: $HeldB_I, +outs: $Outs, +room: E.Room(P.len(u), m_I, m_O, j, tag, z, eo, wait_I, 1n, 1n, $RoomO_I, +score: T.Le(c, Nat.add(P.len(u), Nat.add(P.len(v), Nat.add(Nat.add(m0, Nat.add(m1, m2)), Nat.add(sold, was))))), +few: T.Le(Nat.add(M.len(rest), 1n+$Rest_I), mm), +f4few: T.Le(f4, 1n), +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +has: {has4(x@X) == True{} : Bool}
#= base_I = $sides, co, mine, debt, seats, held, outs, room, score, few, f4few, fj, has

def few_held_I(+n: Nat, +m_I: Nat, +m_O: Nat, +j: Nat, +tag: Nat, +z: Nat, +eo: Nat, +wait_I: Nat, +wait_O: Nat, +f_O: Nat, +f4: Nat, +f4few: T.Le(f4, 1n), +w40: T.Le(wait_I, 40n), +wo40: T.Le(wait_O, 40n), room: E.Room(n, m_I, m_O, j, tag, z, eo, wait_I, 1n, 1n, $RoomO_I) -> T.Le(m_I, 3n):
  Ov.at_most(m_I, m_O, E.holds_few(n, m_I, m_O, j, tag, z, eo, wait_I, 1n, 1n, wait_O, f_O, f_O, f4, f4few, w40, wo40, room))
#= Few3_I = few_held_I(P.len(u), m_I, m_O, j, tag, z, eo, wait_I, wait_O, f_O, f4, f4few, second_(C.Wound(t, left_I, wait_I, p_I), T.Le(wait_I, 40n), mine), second_(C.Wound(t, left_O, wait_O, p_O), T.Le(wait_O, 40n), co), room)
#= Wo40_I = second_(C.Wound(t, left_O, wait_O, p_O), T.Le(wait_O, 40n), co)
#= Spare0_I = Ov.spare(u, M.len(rest), $Rest_I, mm, few)

def some_left_I($SumArgs, h: Z.Sums(a0, a1, a2, n, l, w, e, y, z2, last, un, left0, left1, left2, yy, vv, @F1n, f2, f7, f6)) -> T.Le(1n, left_I):
  Db.unsure(Nat.is_le(1n, left_I), Si.any_nth(Z.bounds(), @INDEX, [a0, a1, a2, n, l, w, e, y, z2, last, un, left0, left1, left2, yy, vv, @F1n, f2, f7, f6], h))

# It rests.
def rests_I($All0, $sumB_I, $Base_I, +less: T.Le(a_I, 1n)) -> $Put_I $Cook_I))):
  %Equal.sym(G.Moved, $Cook_I, G.Moved{oven(a_I, m_I, p_I, t_I), $Wx}, Bk.rests_I(tk, x@X, $plantx, $cellx, rest, done, sold, $Few3_I, less)) : $Put_I _)))
  fires_I(m_I, B.fire_of(tk), a_I, p_I, t_I, left_I, wait_I, d, c, yy, vv, $all0, $sides, co,
    ZP.@L_idle(a0, a1, a2, $SumArgs_I, sum, less), mine, debt, seats, @HELDREST, outs,
    E.idles(P.len(u), m_I, m_O, j, tag, z, eo, wait_I, 1n, wait_O, f_O, f_O, f4, room), score, $Spare0_I, fj, has)

# It works.
#= All0W_I = $Env, $Sup, $Fields, @LEFTSW, $Owed, $Way, $Turns, $Lot
#= allI_I = $env, $sup, $fieldT_I, @LEFTSI, $owed, $way, $turns, $lot
#= Both_I = T.Le(1n, i), C.Wound(t, i, A.pred(wait_I), $Cut_I)
def works_I(left_I: Nat, $All0W_I, $sumT_I, $Base_I, +on: M.Yes(U32.is_lt($On_I, C.full(t)))) -> $Put_I $CookT_I))):
  match left_I:
    case 0n:
      Empty.absurd($Put_I $CookT_I))), M.clash(some_left_I(@SUMT, @SUM0, sum)))
    case 1n++i:
      (wound, w40) = mine
      +both = {C.wound_on(t, i, wait_I, p_I, wound, on) : M.Both($Both_I)}
      %Equal.sym(G.Moved, $CookT_I, G.Moved{oven(2n+a_I, m_I, $Cut_I, t_I), $WT_I}, Bk.works_I(tk, x@X, $plantx, $cellx, rest, done, sold, few_held_I(P.len(u), m_I, m_O, j, tag, z, eo, wait_I, wait_O, f_O, f4, f4few, w40, $Wo40_I, room), on)) : $Put_I _)))
      fires_I(m_I, B.fire_of(tk), 2n+a_I, $Cut_I, t_I, i, A.pred(wait_I), Nat.sub(d, Nat.mul(1n, k)), c, Nat.sub(yy, 1n), Nat.sub(vv, 1n), $allI_I, $sides, co,
        ZP.@L_works(a0, a1, a2, $Coal3, @LI, yy, vv, f_O, f2, f7, f6, Nat.sub(yy, 1n), Nat.sub(vv, 1n), sum,
          T.first($Both_I, both), Db.most_one(yy), Db.less_one(yy), Db.most_one(vv), Db.less_one(vv)),
        (T.second($Both_I, both), Ov.pred_40(wait_I, w40)),
        Db.works(k, g, base, @SUMLI1, @SUMLI, d, c, yy, vv, 1n, @lin{@SLI + 1 <= @SLI1 | i <= i : A.le_refl(i)}, debt),
        seats, @HELDWORK, outs, E.turns(P.len(u), m_I, m_O, j, tag, z, eo, wait_I, 1n, wait_O, f_O, f_O, f4, f4few, room), score, $Spare0_I, fj, has)

# A craft ends. What it gives is on the belt out, or stays with the press.
#= UnlT_I = G.unload($At_I, t_I, G.only(0n, None{}), $WT_I)
#= Over_I = G.crafted($UnlT_I, P.press(), [m_I, a_I], $Fresh_I, t_I, $WT_I)
#= LaidT_I = G.Work{cells3(@TWO, b, more(u, M.middle()), low_of(u, low4), 0n, b2, $liftp, $ends), done, $Wake, sold, False{}, False{}}
#= Mid2_I = $sides, co, sum, mine, debt, seats
#= After2_I = $Sides, $Other_I, +sum: Z.Sums(@AAE, $Coal3, @LLE, Nat.sub(yy, left_I), Nat.sub(vv, left_I), @F0, @F1, f2, f7, f6), +mine: Craft(t, 90n, 40n, $Fresh_I), +debt: Db.Debts(k, g, base, @SUMLE, Nat.sub(d, Nat.mul(left_I, k)), 1n+c, Nat.sub(yy, left_I), Nat.sub(vv, left_I)), +seats: $Seats_I
#= Room0_I = E.Room(P.len(u), m_I, m_O, j, tag, z, eo, 0n, 1n, 1n, $RoomO_I
#= Tail_I = +outs: $Outs, +room: $Room0_I, +score: T.Le(c, Nat.add(P.len(u), Nat.add(P.len(v), Nat.add(Nat.add(m0, Nat.add(m1, m2)), Nat.add(sold, was))))), +few: T.Le(Nat.add(M.len(rest), 1n+$Rest_I), mm), +f4few: T.Le(f4, 1n), +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +has: {has4(x@X) == True{} : Bool}
#= tail_I = outs, room, score, few, f4few, fj, has
#= Lays_I = &tag2:Nat -> &z2:Nat -> M.Both(T.Le($Start, 15n), E.Room(1n+P.len(u), m_I, m_O, j, tag2, z2, $Start, 40n, 0n, 1n, $RoomO_I)

def gives_I($All0, $After2_I, +held: @HELDG, $Tail_I, +open: {$Open == True{} : Bool}, made: $Lays_I, got: &i:Nat -> {$Over_I == G.Moved{oven(a_I, m_I, $Fresh_I, 1n+i), $LaidT_I} : G.Moved}) -> $Put_I $Over_I))):
  (out, long) = outs
  (+tag2, more1) = made
  (+z2, more2) = more1
  (long2, room2) = more2
  (+i, its) = got
  +longer = {len_more(u, U32.is_lt(M.side_gap(), low4), M.middle(), open) : {P.len(more(u, M.middle())) == 1n+P.len(u) : Nat}}
  %Equal.sym(G.Moved, $Over_I, G.Moved{oven(a_I, m_I, $Fresh_I, 1n+i), $LaidT_I}, its) : $Put_I _)))
  fires_I(m_I, B.fire_of(tk), a_I, $Fresh_I, 1n+i, 90n, 40n, Nat.sub(d, Nat.mul(left_I, k)), 1n+c, Nat.sub(yy, left_I), Nat.sub(vv, left_I),
    $env, $sup, @TWO, b, more(u, M.middle()), low_of(u, low4), 0n, b2, $lift4, $ends, sold, $lefts, $owed, w, e, $Start, z2, tag2, w8, un, f0, f1, f2, L.count($Wake, 4n), f6, f7, f8, h9, h10, h11, $Wake, done, mm,
    $sides, co, sum, mine, debt,
    (%Equal.sym(Nat, nap_of(more(u, M.middle()), 0n), 0n, nap_more(u, M.middle())) : U.All([0n, 0n, 0n, 60n, _, 60n, 0n, nap_of(r, n7), nap_of(v, n8), n9, 0n, 0n], [@F0, @F1, f2, 0n, L.count($Wake, 4n), 0n, f6, f7, f8, h9, h10, h11], $Wake, @In <> done)
      U.woke(4n, Nat.is_eq($Nap, 60n), $Naps_I, $Fs_I, rest, @In <> done, {==}, {==}, seats)),
    held, (outward_more(u, M.middle(), {==}, s, o1, gp, sv, mid, eo, gear, out), long2),
    (%Equal.sym(Nat, P.len(more(u, M.middle())), 1n+P.len(u), longer) : E.Room(_, m_I, m_O, j, tag2, z2, $Start, 40n, 0n, 1n, wait_O, f_O, f_O, L.count($Wake, 4n))
      E.room_up(P.len(u), m_I, m_O, j, tag2, z2, $Start, 40n, 0n, 1n, wait_O, f_O, f_O, f4, L.count($Wake, 4n),
        turn_up(Nat.is_eq($Nap, 60n), rest, @In <> done, 0n, 0n, 0n, 60n, $Nap, 60n, 0n, nap_of(r, n7), nap_of(v, n8), n9, 0n, 0n, @F0, @F1, f2, 0n, f4, 0n, f6, f7, f8, h9, h10, h11, seats), room2)),
    (%Equal.sym(Nat, P.len(more(u, M.middle())), 1n+P.len(u), longer) : T.Le(1n+c, Nat.add(_, Nat.add(P.len(v), Nat.add(Nat.add(m0, Nat.add(m1, m2)), Nat.add(sold, was)))))
      @lin{1 + c <= (1 + lu) + (lv + ((m0 + (m1 + m2)) + (sold + was))) | c <= lu + (lv + ((m0 + (m1 + m2)) + (sold + was))) : score}),
    Ov.spare_more(u, M.middle(), M.len($Wake), $Rest_I, mm, spare_woke(u, n4, rest, $Rest_I, mm, $Spare0_I)), fj, has)

def keeps_I($All0, $After2_I, +held: @HELDK, $Tail_I, +wo40: T.Le(wait_O, 40n), +shut: {$Open == False{} : Bool}, filled: Filled(u)) -> $Put_I $Over_I))):
  (+c4, its_) = filled
  +its = {its_ : {P.len(u) == 1n+c4 : Nat}}
  %Equal.sym(G.Moved, $Over_I, G.Moved{oven(a_I, 1n+m_I, $Fresh_I, t_I), $WT_I}, Bk.keeps_I(tk, x@X, $plantx, $cellx, rest, done, sold, shut)) : $Put_I _)))
  fires_I(1n+m_I, B.fire_of(tk), a_I, $Fresh_I, t_I, 90n, 40n, Nat.sub(d, Nat.mul(left_I, k)), 1n+c, Nat.sub(yy, left_I), Nat.sub(vv, left_I),
    $env, $sup, @TWO, $mid, b2, $lift4, $ends, sold, $lefts, $owed, w, e, eo, Nat.add(20n, z), 2n, w8, un, $turns, $lot, $sides, co, sum, mine, debt, seats, held, outs,
    (%Equal.sym(Nat, P.len(u), 1n+c4, its) : E.Room(_, 1n+m_I, m_O, j, 2n, Nat.add(20n, z), eo, 40n, 0n, 1n, wait_O, f_O, f_O, f4)
      E.keeps(c4, m_I, m_O, j, tag, z, eo, 0n, 1n, wait_O, f_O, f_O, f4, f4few, wo40, (%its : E.Room(_, m_I, m_O, j, tag, z, eo, 0n, 1n, 1n, wait_O, f_O, f_O, f4); room))),
    @lin{1 + c <= lu + (lv + (@SMK + (sold + was))) | c <= lu + (lv + ((m0 + (m1 + m2)) + (sold + was))) : score},
    Ov.spare_kept(u, U32.is_lt(M.side_gap(), low4), shut, M.len(rest), $Rest_I, mm, Ov.fewer(M.len(rest), $Rest_I, mm, few)), fj, has)

def given_I(c4: Bool, $All0, $After2_I, +heldg: @HELDG, +heldk: @HELDK, $Tail_I, +wo40: T.Le(wait_O, 40n), +long: T.Le(eo, 15n), +so: {$Open == c4 : Bool}) -> $Put_I $Over_I))):
  match c4:
    case True{}:
      gives_I($all0, $Mid2_I, heldg, $tail_I, so, E.lays(P.len(u), m_I, m_O, j, tag, z, eo, 0n, 1n, wait_O, f_O, f_O, f4, f4few, wo40, long, room),
        Bk.gives_I(tk, x@X, $plantx, $cellx, rest, done, sold, so, has))
    case False{}:
      keeps_I($all0, $Mid2_I, heldk, $tail_I, wo40, so, Ov.refused(u, U32.is_lt(M.side_gap(), low4), so))

#= Held0_I = @HELD0
def ends_I($All0, $sumT_I, $Base_I, +over: M.No(U32.is_lt($On_I, C.full(t)))) -> $Put_I $CookT_I))):
  (wound, w40) = mine
  +none = {Ov.no_wait(wait_I, t, left_I, p_I, wound, over) : {wait_I == 0n : Nat}}
  +held0 = {@HELD0T : $Held0_I}
  %Equal.sym(G.Moved, $CookT_I, $Over_I, Bk.ends_I(tk, x@X, $plantx, $cellx, rest, done, sold, few_held_I(P.len(u), m_I, m_O, j, tag, z, eo, wait_I, wait_O, f_O, f4, f4few, w40, $Wo40_I, room), over)) : $Put_I _)))
  given_I($Open, $all0, $sides, co,
    ZP.@L_ends(a0, a1, a2, $SumArgs_I, Nat.sub(yy, left_I), Nat.sub(vv, left_I), sum, Db.most(yy, left_I), Db.less(yy, left_I), Db.most(vv, left_I), Db.less(vv, left_I)),
    (C.wound_over(t, left_I, wait_I, p_I, wound, over), {==}),
    Db.ends(k, g, base, Nat.add(left0, Nat.add(left1, left2)), @SUMLE, d, c, yy, vv, left_I,
      @lin{@SLE <= (x0 + (x1 + x2)) + 90 | x_I <= x_I : A.le_refl(left_I)}, @lin{@SLE + x_I <= (x0 + (x1 + x2)) + 90 | x_I <= x_I : A.le_refl(left_I)}, debt),
    seats, @HGIVE, @HKEEP, outs, (%none : E.Room(P.len(u), m_I, m_O, j, tag, z, eo, _, 1n, 1n, wait_O, f_O, f_O, f4); room), score, few, f4few, fj, has,
    $Wo40_I, second_(Outward(o1, sv, u, eo), T.Le(eo, 15n), outs), {==})

# ---- The whole turn ----

def heats_I(b3: Bool, $All0, $sumT_I, $Base_I, +so: {U32.is_lt($On_I, C.full(t)) == b3 : Bool}) -> $Put_I $CookT_I))):
  match b3:
    case True{}:
      works_I(left_I, $env, $sup, $fields, @leftsw, $owed, $way, $turns, $lot, sum, $base_I, so)
    case False{}:
      ends_I($all0, sum, $base_I, so)

#= All0A_I = $Env, $Sup, @PRESSA, $Mid, +b2: Bool, $Lift4, $Ends, +sold: Nat, $Ghosts, $Lot
def acts_I(a_I: Nat, $All0A_I, $sumB_I, $Base_I) -> $Put_I $Cook_I))):
  match a_I:
    case 0n:
      rests_I($env, $sup, @P0, $mid, b2, $lift4, $ends, sold, $ghosts, $lot, sum, $base_I, {==})
    case 1n:
      rests_I($env, $sup, @P1, $mid, b2, $lift4, $ends, sold, $ghosts, $lot, sum, $base_I, {==})
    case 2n++a_I:
      heats_I(U32.is_lt($On_I, C.full(t)), $all0, sum, $base_I, {==})

#= Visit_I = G.visit(Some{oven($press@N)}, Some{G.Oven{True{}, False{}, C.gain(t), C.full(t), ways_I(x@X)}}, $Px, tk, @In, $Wx)
#= Gears = +gear: Slow(s, o1, gp, sv, mid), +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}
def seated_I($All0, $Gears, +has: {has4(x@X) == True{} : Bool}, +f4few: T.Le(f4, 1n), got: M.Both({f_I == 1n : Nat}, $Seats_I), rest_: $Rest3, +few: T.Le(Nat.add(M.len(rest), Nat.add(f0, Nat.add(f1, f6))), mm)) -> $Goal $Visit_I):
  (one_, seats_) = got
  (sum_, (held_, (room_, ((ca_, (cb_, cc_)), (debt_, ((rin_, (outs_, (rgo_, tim_))), score_)))))) = rest_
  +one = {one_ : {f_I == 1n : Nat}}
  acts_I(a_I, $env, $sup, @pressa, $mid, b2, $lift4, $ends, sold, $lefts, $owed, w, e, eo, z, @TAGIN, w8, un, $turns, $lot,
    (%one : Z.Sums(a0, a1, a2, $Coal3, left0, left1, left2, yy, vv, @FHOLE, f2, f7, f6); sum_),
    gear, cc_, rin_, rgo_, tim_, @CO, @MINE, debt_, seats_, @HELDIN, outs_,
    (%one : E.Room(P.len(u), m_I, m_O, j, @TAGIN, z, eo, wait_I, _, _, wait_O, f_O, f_O, f4); @ROOMIN), score_,
    @lin{lr + (1 + @FOl) <= mm | lr + (f0 + (f1 + f6)) <= mm : few | 1 <= f_I : A.le_of_eq(1n, f_I, Equal.sym(Nat, f_I, 1n, one))}, f4few, fj, has)

# PRESS @N HAS ITS TURN, and all that PressState3 says is still true.
def turn_@X($All0, $Gears, +has: {has4(x@X) == True{} : Bool}, good: Good(St.St{$fieldg}, St.Gh{$ghosts}, $known, @In <> rest, done), +few: Few(1n+mm, St.Gh{$ghosts}, @In <> rest)) -> $Goal $Visit_I):
  (seats_, more) = good
  +seats = {seats_ : U.All($Naps, $Fs, @In <> rest, done)}
  seated_I($all0, gear, fj, has, once4(0n, 0n, 0n, 60n, $Nap, 60n, 0n, nap_of(r, n7), nap_of(v, n8), n9, 0n, 0n, f0, f1, f2, 0n, f4, 0n, f6, f7, f8, h9, h10, h11, U.once($Naps, $Fs, @In <> rest, done, Unit{}, seats)),
    U.had(@In, $Naps, $Fs, rest, done, 0n, {==}, seats), more, few)
'''


def f(*xs): return ', '.join(xs)


SIDE = '''
# ---- Press @N ----

# f: whose turns can still wake the belt out, or the one behind the second sorter.
#= Rest_I = @FO
#= Naps_I = [0n, 0n, 0n, 60n, $Nap, 60n, 0n, nap_of(r, n7), nap_of(v, n8), n9, 0n, 0n]
#= Fs_I = [@F0, @F1, f2, 0n, f4, 0n, f6, f7, f8, h9, h10, h11]
#= Seats_I = U.All($Naps_I, $Fs_I, rest, @In <> done)
#= Sum_I = Z.Sums(@AAA, $Coal3, @LLL, yy3, vv3, @F0, @F1, f2, f7, f6)
#= Held_I = Z.Held(@HM, m2, @HW, wait2, w8, un, last, @F1, f2, f6, f8)
#= Room_I = E.Room(P.len(u), m, m_O, j, tag, z, eo, wc, 0n,
#= RoomO_I = wait_O, f_O, f_O, f4)
#= Debt_I = Db.Debts(k, g, base, @SUML, d3, c3, yy3, vv3)
#= Score_I = T.Le(c3, Nat.add(P.len(u), Nat.add(P.len(v), Nat.add(@SUMM, Nat.add(sold, was)))))
#= Kept_I = +sum: $Sum_I, +mine: Craft(t, lc, wc, p), +debt: $Debt_I
#= kept_I = sum, mine, debt
#= Other_I = +co: Craft(t, left_O, wait_O, p_O)
#= Old_I = @OLD
#= At_I = $Px, tk, @In, ways_I(x@X)

# Its cell is written, its turn is over.
def sits_I($New, $All0, $Sides, $Other_I, $Kept_I, +seats: $Seats_I, +held: $Held_I, +outs: $Outs, room: $Room_I 0n, $RoomO_I, +score: $Score_I, +few: T.Le(Nat.add(M.len(rest), $Rest_I), mm)) ->
    $Goal G.settle(@In, G.Moved{oven(a, m, p, tn), $Wx})):
  (St.St{@CELL, $pressC, $mid, b2, $lift4, $ends, sold},
    (St.Gh{@LEFTS, left2, wait2, d3, c3, yy3, vv3, w, e, eo, z, @TAG, w8, un, @F0, @F1, f2, f4, f6, f7, f8, h9, h10, h11},
      (rest, (@In <> done, ({==}, ((seats, (sum, (held, (@ROOM, ((@CRAFTS), (debt, ((rin, (outs, (rgo, tim))), score))))))), few))))))

# ---- The hand-out ----

#= Room2_I = E.Room(P.len(u), 1n+h, m_O, j, tag, z, eo, wc, 0n, 1n, $RoomO_I
#= Hand_I = G.dump(True{}, $At_I, G.Moved{oven(a, 1n+h, p, tn), $Wx})
#= LaidX_I = G.Work{cells3($pressA, $pressB, $pressC, b, more(u, M.middle()), low_of(u, low4), 0n, b2, $liftp, $ends), done, $Wake, sold, False{}, False{}}
#= NewH = +a: Nat, +h: Nat, +p: U32, +tn: Nat, +lc: Nat, +wc: Nat, +d3: Nat, +c3: Nat, +yy3: Nat, +vv3: Nat
#= Start = E.start(P.len(u), eo)
#= laid0_I = $env, $sup, $pressA, $pressB, $pressC, b, more(u, M.middle()), low_of(u, low4), 0n, b2, $lift4, $ends, sold, $lefts, $owed, w, e, $Start, z, tag, w8, un, f0, f1, f2, L.count($Wake, 4n), f6, f7, f8, h9, h10, h11, $Wake, done, mm
#= GotH_I = E.Room(1n+P.len(u), h, m_O, j, tag, z, $Start, wc, 0n, 0n, $RoomO_I
def hands_I($NewH, $All0, $Sides, $Other_I, $Kept_I, +seats: $Seats_I, +held: @HELD1H, +outs: $Outs, room: $Room2_I, +score: @SCORE1H, +spare: Spare(u, M.len(rest), $Rest_I, mm),
  +open: {$Open == True{} : Bool}, got: &i:Nat -> {$Hand_I == G.Moved{oven(a, h, p, 1n+i), $LaidX_I} : G.Moved}) -> $Goal G.settle(@In, $Hand_I)):
  (out, long) = outs
  (+i, its) = got
  +two = {E.hands(P.len(u), h, m_O, j, tag, z, eo, wc, 0n, 1n, wait_O, f_O, f_O, f4, 0n, long, room) : M.Both(T.Le($Start, 15n), $GotH_I)}
  +longer = {len_more(u, U32.is_lt(M.side_gap(), low4), M.middle(), open) : {P.len(more(u, M.middle())) == 1n+P.len(u) : Nat}}
  %Equal.sym(G.Moved, $Hand_I, G.Moved{oven(a, h, p, 1n+i), $LaidX_I}, its) : $Goal G.settle(@In, _))
  sits_I(a, h, p, 1n+i, lc, wc, d3, c3, yy3, vv3, $laid0_I, $sides, co, $kept_I,
    (%Equal.sym(Nat, nap_of(more(u, M.middle()), 0n), 0n, nap_more(u, M.middle())) : U.All([0n, 0n, 0n, 60n, _, 60n, 0n, nap_of(r, n7), nap_of(v, n8), n9, 0n, 0n], [@F0, @F1, f2, 0n, L.count($Wake, 4n), 0n, f6, f7, f8, h9, h10, h11], $Wake, @In <> done)
      U.woke(4n, Nat.is_eq($Nap, 60n), $Naps_I, $Fs_I, rest, @In <> done, {==}, {==}, seats)),
    @HANDHELD,
    (outward_more(u, M.middle(), {==}, s, o1, gp, sv, mid, eo, gear, out), T.first(T.Le($Start, 15n), $GotH_I, two)),
    (%Equal.sym(Nat, P.len(more(u, M.middle())), 1n+P.len(u), longer) : E.Room(_, h, m_O, j, tag, z, $Start, wc, 0n, 0n, wait_O, f_O, f_O, L.count($Wake, 4n))
      E.room_up(P.len(u), h, m_O, j, tag, z, $Start, wc, 0n, 0n, wait_O, f_O, f_O, f4, L.count($Wake, 4n),
        turn_up(Nat.is_eq($Nap, 60n), rest, @In <> done, 0n, 0n, 0n, 60n, $Nap, 60n, 0n, nap_of(r, n7), nap_of(v, n8), n9, 0n, 0n, @F0, @F1, f2, 0n, f4, 0n, f6, f7, f8, h9, h10, h11, seats),
        T.second(T.Le($Start, 15n), $GotH_I, two))),
    (%Equal.sym(Nat, P.len(more(u, M.middle())), 1n+P.len(u), longer) : T.Le(c3, Nat.add(_, Nat.add(P.len(v), Nat.add(@SUMH, Nat.add(sold, was)))))
      @lin{c3 <= (1 + lu) + (lv + (@SUMh + (sold + was))) | c3 <= lu + (lv + (@SUM1h + (sold + was))) : score}),
    spare_woke(u, n4, rest, $Rest_I, mm, spare))

#= Dump_I = G.dump(fire, $At_I, G.Moved{oven(a, m, p, tn), $Wx})
#= After_I = $All0, $Sides, $Other_I, $Kept_I, +seats: $Seats_I, +held: $Held_I, +outs: $Outs, room: $Room_I 1n, $RoomO_I, +score: $Score_I, +spare: Spare(u, M.len(rest), $Rest_I, mm)
#= after_I = $all0, $sides, co, $kept_I, seats, held, outs, room, score, spare
def refuses_I($NewH, $All0, $Sides, $Other_I, $Kept_I, +seats: $Seats_I, +held: @HELD1H, +outs: $Outs, room: $Room2_I, +score: @SCORE1H, +spare: Spare(u, M.len(rest), $Rest_I, mm), filled: Filled(u)) ->
    $Goal G.settle(@In, G.Moved{oven(a, 1n+h, p, tn), $Wx})):
  (+c4, its) = filled
  sits_I(a, 1n+h, p, tn, lc, wc, d3, c3, yy3, vv3, $all0, $sides, co, $kept_I, seats, held, outs,
    E.nothing_out(P.len(u), 1n+h, m_O, j, tag, z, eo, wc, 0n, 1n, wait_O, f_O, f_O, f4, (%Equal.sym(Nat, P.len(u), 1n+c4, its) : E.Quiet(_, 1n+h, j); Unit{}), room), score, Ov.spare_end(u, M.len(rest), $Rest_I, mm, spare))

def offers_I(c4: Bool, $NewH, $All0, $Sides, $Other_I, $Kept_I, +seats: $Seats_I, +held: @HELD1H, +outs: $Outs, room: $Room2_I, +score: @SCORE1H, +spare: Spare(u, M.len(rest), $Rest_I, mm),
  +so: {$Open == c4 : Bool}, +has: {has4(x@X) == True{} : Bool}) -> $Goal G.settle(@In, $Hand_I)):
  match c4:
    case True{}:
      hands_I(a, h, p, tn, lc, wc, d3, c3, yy3, vv3, $all0, $sides, co, $kept_I, seats, held, outs, room, score, spare, so,
        Bk.hands_I(tk, x@X, $plantx, $cellx, rest, done, sold, a, h, p, tn, so, has))
    case False{}:
      %Equal.sym(G.Moved, $Hand_I, G.Moved{oven(a, 1n+h, p, tn), $Wx}, Bk.holds_I(tk, x@X, $plantx, $cellx, rest, done, sold, a, h, p, tn, so)) : $Goal G.settle(@In, _))
      refuses_I(a, h, p, tn, lc, wc, d3, c3, yy3, vv3, $all0, $sides, co, $kept_I, seats, held, outs, room, score, spare, Ov.refused(u, U32.is_lt(M.side_gap(), low4), so))

def fires_I(m: Nat, fire: Bool, +a: Nat, +p: U32, +tn: Nat, +lc: Nat, +wc: Nat, +d3: Nat, +c3: Nat, +yy3: Nat, +vv3: Nat, $After_I, +fj: {fire == Nat.is_eq(j, 0n) : Bool}, +has: {has4(x@X) == True{} : Bool}) ->
    $Goal G.settle(@In, $Dump_I)):
  match m fire:
    case 0n True{}:
      sits_I(a, 0n, p, tn, lc, wc, d3, c3, yy3, vv3, $all0, $sides, co, $kept_I, seats, held, outs,
        E.nothing_out(P.len(u), 0n, m_O, j, tag, z, eo, wc, 0n, 1n, wait_O, f_O, f_O, f4, Ov.quiet_none(P.len(u), j), room), score, Ov.spare_end(u, M.len(rest), $Rest_I, mm, spare))
    case +m False{}:
      sits_I(a, m, p, tn, lc, wc, d3, c3, yy3, vv3, $all0, $sides, co, $kept_I, seats, held, outs,
        E.nothing_out(P.len(u), m, m_O, j, tag, z, eo, wc, 0n, 1n, wait_O, f_O, f_O, f4, Ov.quiet_later(P.len(u), m, j, fj), room), score, Ov.spare_end(u, M.len(rest), $Rest_I, mm, spare))
    case 1n++h True{}:
      offers_I($Open, a, h, p, tn, lc, wc, d3, c3, yy3, vv3, $all0, $sides, co, $kept_I, seats, held, outs, room, score, spare, {==}, has)
'''


def side(i):
    o = 1 - i
    A = i == 0
    pick = lambda mine, other: f(mine, other) if A else f(other, mine)
    sm = lambda x: f'Nat.add({x}, Nat.add(m1, m2))' if A else f'Nat.add(m0, Nat.add({x}, m2))'
    sl = lambda x: f'({x} + (m1 + m2))' if A else f'(m0 + ({x} + m2))'
    fill = {
        '@N': 'AB'[i], '@X': 'ab'[i], '@In': f'{i}n', '@FO': 'Nat.add(f1, f6)' if A else 'Nat.add(f0, f6)',
        '@F0': '0n' if A else 'f0', '@F1': 'f1' if A else '0n',
        '@AAA': pick('a', 'a_O') + ', a2', '@LLL': pick('lc', 'left_O') + ', left2',
        '@HM': 'm1' if A else 'm', '@HW': 'wait1' if A else 'wc',
        '@SUML': 'Nat.add(lc, Nat.add(left1, left2))' if A else 'Nat.add(left0, Nat.add(lc, left2))',
        '@SUMM': sm('m'), '@SUMH': sm('h'), '@SUMh': sl('h'), '@SUM1h': sl('(1 + h)'),
        '@SCORE1H': f"T.Le(c3, Nat.add(P.len(u), Nat.add(P.len(v), Nat.add({sm('1n+h')}, Nat.add(sold, was)))))",
        '@HELD1H': 'Z.Held(m1, m2, wait1, wait2, w8, un, last, f1, f2, f6, f8)' if A else 'Z.Held(1n+h, m2, wc, wait2, w8, un, last, 0n, f2, f6, f8)',
        '@HANDHELD': 'held' if A else 'ZH.held_b_hands(h, m2, wc, wait2, w8, un, last, 0n, f2, f6, f8, held)',
        '@CELL': pick('a, m, p, tn', '$press' + 'AB'[o]), '@LEFTS': pick('lc, wc', 'left_O, wait_O'),
        '@TAG': 'tag' if A else 'E.swap_tag(tag)', '@OLD': 'a_I, m_I, p_I, t_I',
        '@ROOM': 'room' if A else 'E.room_swap(P.len(u), m, m_O, j, tag, z, eo, wc, 0n, 0n, wait_O, f_O, f_O, f4, room)',
        '@CRAFTS': 'mine, (co, cc)' if A else 'co, (mine, cc)',
    }
    held = lambda m, w, fb: f'Z.Held({m}, m2, {w}, wait2, w8, un, last, {fb}, f2, f6, f8)'
    own = lambda first: f(first + ', m0, p0, t0', '$pressB, $pressC') if A else f('$pressA', first + ', m1, p1, t1', '$pressC')
    lefts = [f'+left{k}: Nat, +wait{k}: Nat' if k != i else f'+wait{k}: Nat' for k in range(3)]
    s3 = lambda x: f'Nat.add({x}, Nat.add(left1, left2))' if A else f'Nat.add(left0, Nat.add({x}, left2))'
    l3 = lambda x: f'({x} + (x1 + x2))' if A else f'(x0 + ({x} + x2))'
    hargs = 'm2, wait1, wait2, w8, un, last' if A else 'm2, wait2, w8, un, last, f2, f6, f8'
    fill |= {
        '@TWO': own(f'2n+a{i}'), '@P0': own('0n'), '@P1': own('1n'),
        '@PRESSA': '+m0: Nat, +p0: U32, +t0: Nat, $PressB, $PressC' if A else '$PressA, +m1: Nat, +p1: U32, +t1: Nat, $PressC',
        '@pressa': 'm0, p0, t0, $pressB, $pressC' if A else '$pressA, m1, p1, t1, $pressC',
        '@F1n': '1n, f1' if A else 'f0, 1n', '@FHOLE': '_, f1' if A else 'f0, _',
        '@ONES': '$Coal3, left0, left1, left2, yy, vv, ' + ('1n, f1' if A else 'f0, 1n') + ', f2, f7, f6)',
        '@SUMT': '2n+a0, a1, a2' if A else 'a0, 2n+a1, a2', '@INDEX': '10n' if A else '12n',
        '@SUM0': '$Coal3, ' + ('0n, left1' if A else 'left0, 0n') + ', left2, yy, vv, f0, f1, f2, f7, f6',
        '@HELDB': held('m1', 'wait1', 'f1' if A else '1n'), '@L': 'ab'[i],
        '@HELDREST': 'held' if A else 'ZH.held_b_rests(m1, m2, wait1, wait2, w8, un, last, f2, f6, f8, held)',
        '@HELDWORK': 'held' if A else 'ZH.held_b_works(m1, m2, wait1, wait2, w8, un, last, f2, f6, f8, A.pred(wait1), held, Db.pred_most(wait1), Db.pred_less(wait1))',
        '@LEFTSW': f(*lefts), '@leftsw': f(*[f'left{k}, wait{k}' if k != i else f'wait{k}' for k in range(3)]),
        '@LEFTSI': f(*[f'left{k}, wait{k}' if k != i else f'1n+i, wait{k}' for k in range(3)]),
        '@LI': 'i, left1, left2' if A else 'left0, i, left2', '@SUMLI1': s3('1n+i'), '@SUMLI': s3('i'), '@SLI1': l3('(1 + i)'), '@SLI': l3('i'),
        '@AAE': 'a0, a1, a2', '@LLE': '90n, left1, left2' if A else 'left0, 90n, left2', '@SUMLE': s3('90n'), '@SLE': l3('90'),
        '@HELDG': held('m1', 'wait1' if A else '40n', 'f1' if A else '0n'), '@HELDK': held('m1' if A else '1n+m1', 'wait1' if A else '40n', 'f1' if A else '0n'),
        '@HELD0T': 'held' if A else '(%none : Z.Held(m1, m2, _, wait2, w8, un, last, 1n, f2, f6, f8); held)', '@HELD0': held('m1', 'wait1' if A else '0n', 'f1' if A else '1n'),
        '@HGIVE': 'held0' if A else f'ZH.held_b_gives(m1, {hargs}, held0)', '@HKEEP': 'held0' if A else f'ZH.held_b_makes(m1, {hargs}, held0)',
        '@SMK': '((1 + m0) + (m1 + m2))' if A else '(m0 + ((1 + m1) + m2))',
        '@CO': 'cb_' if A else 'ca_', '@MINE': 'ca_' if A else 'cb_', '@TAGIN': 'tag' if A else 'E.swap_tag(tag)',
        '@HELDIN': 'held_' if A else '(%one : Z.Held(m1, m2, wait1, wait2, w8, un, last, _, f2, f6, f8); held_)',
        '@ROOMIN': 'room_' if A else 'E.room_swap(P.len(u), m0, m1, j, tag, z, eo, wait0, f0, f0, wait1, f1, f1, f4, room_)',
        '@FOl': '(f1 + f6)' if A else '(f0 + f6)',
    }
    t = SIDE + CRAFT
    for a, b in sorted(fill.items(), key=lambda x: -len(x[0])): t = t.replace(a, b)
    return re.sub(r'_I\b', str(i), re.sub(r'_O\b', str(o), t))


if __name__ == '__main__': print(HEAD + side(0) + side(1))
