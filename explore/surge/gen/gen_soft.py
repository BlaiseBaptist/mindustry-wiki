# Writes src_bend/SurgeSoft.bend: a push makes a belt wait at most 12 visits longer (on the list of PyraSlow.bend).
import os
HERE = os.path.dirname(os.path.abspath(__file__)); P = 40
F = 'Li.takes(b, low), Nat.is_le(Ta.wait(rs, z), Nat.add(n, step))'
ROW = 'Ta.Row{b, low, n, x, y, z}'
s = '''import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# Two more facts about belts that bring items to a maker, beside PyraTable.bend and
# PyraIn.bend: an item that comes makes the belt wait at most `step` visits longer
# (12 for a conveyor, SurgeClimb.bend), and what holds when a maker that takes 20 of an item is full.
# Written by explore/surge/gen/gen_soft.py and fill.py.

def soft(r: Ta.Row, +rs: +List<Ta.Page>, +step: Nat) -> Bool:
  match r:
    case Ta.Row{+b, +low, +n, x, y, +z}:
      Ta.imp(Li.takes(b, low), Nat.is_le(Ta.wait(rs, z), Nat.add(n, step)))

def all_soft(xs: +List<Ta.Row>, +rs: +List<Ta.Page>, +step: Nat) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{r, rest}:
      soft(r, rs, step) && all_soft(rest, rs, step)

def page_soft(p: Ta.Page, +rs: +List<Ta.Page>, +step: Nat) -> Bool:
  match p:
    case Ta.Page{rows}:
      all_soft(rows, rs, step)

def pages_soft(ps: +List<Ta.Page>, +rs: +List<Ta.Page>, +step: Nat) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, rest}:
      page_soft(p, rs, step) && pages_soft(rest, rs, step)

def soft_in(r: Maybe<&2, Ta.Row>, +rs: +List<Ta.Page>, +step: Nat) -> Bool:
  match r:
    case None{}:
      True{}
    case Some{x}:
      soft(x, rs, step)

def row_is(r: Maybe<&2, Ta.Row>, +b: Li.Pos, +low: U32, +rs: +List<Ta.Page>, +step: Nat, +f: M.Yes(soft_in(r, rs, step)), +h: M.Yes(Ta.is_row(r, b, low))) ->
    M.Yes(soft(Ta.Row{b, low, Ta.wait_in(r), Ta.go_in(r), Ta.held_in(r), Ta.more_in(r)}, rs, step)):
  match r:
    case None{}:
      Empty.absurd(M.Yes(soft(Ta.Row{b, low, 0n, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}}, rs, step)), M.clash(h))
    case Some{Ta.Row{+pos, +l, +n, +x, +y, +z}}:
      %Ta.same_eq(pos, b, M.right(U32.is_eq(l, low), Ta.same(pos, b), h)) : M.Yes(soft(Ta.Row{_, low, n, x, y, z}, rs, step))
      %M.u32_sound(l, low, M.left(U32.is_eq(l, low), Ta.same(pos, b), h)) : M.Yes(soft(Ta.Row{pos, _, n, x, y, z}, rs, step))
      f

def get_soft(xs: +List<Ta.Row>, i: Nat, +rs: +List<Ta.Page>, +step: Nat, +ok: M.Yes(all_soft(xs, rs, step))) -> M.Yes(soft_in(List.get(&2, Ta.Row, xs, i), rs, step)):
  match xs i:
    case Nil{} i:
      {==}
    case Con{+r, +t} 0n:
      M.left(soft(r, rs, step), all_soft(t, rs, step), ok)
    case Con{+r, +t} 1n+j:
      get_soft(t, j, rs, step, M.right(soft(r, rs, step), all_soft(t, rs, step), ok))

def page_get(p: Ta.Page, +j: Nat, +rs: +List<Ta.Page>, +step: Nat, +ok: M.Yes(page_soft(p, rs, step))) -> M.Yes(soft_in(Ta.row_on(Some{p}, j), rs, step)):
  match p:
    case Ta.Page{+rows}:
      get_soft(rows, j, rs, step, ok)

def book_soft(ps: +List<Ta.Page>, u: Nat, +v: Nat, +rs: +List<Ta.Page>, +step: Nat, +ok: M.Yes(pages_soft(ps, rs, step))) -> M.Yes(soft_in(Ta.row_on(List.get(&2, Ta.Page, ps, u), v), rs, step)):
  match ps u:
    case Nil{} u:
      {==}
    case Con{+p, +t} 0n:
      page_get(p, v, rs, step, M.left(page_soft(p, rs, step), pages_soft(t, rs, step), ok))
    case Con{+p, +t} 1n+w:
      book_soft(t, w, v, rs, step, M.right(page_soft(p, rs, step), pages_soft(t, rs, step), ok))

def look_soft(i: Ta.Ix, +rs: +List<Ta.Page>, +step: Nat, +ok: M.Yes(pages_soft(rs, rs, step))) -> M.Yes(soft_in(Ta.look(rs, i), rs, step)):
  match i:
    case Ta.Ix{+u, +v}:
      book_soft(rs, u, v, rs, step, ok)

# An item comes.
def k_climb(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +step: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +sf: M.Yes(pages_soft(rs, rs, step)), +b: Li.Pos, +low: U32, +w: Nat, k: Ta.K(rs, b, low, w), +h: M.Yes(Li.takes(b, low) && True{}), +t: M.Yes(Li.takes(b, low))) ->
    Ta.K(rs, Li.push(b), low, Nat.add(w, step)):
  (+i, p) = k
  (+a, +e) = p
  +z = {Ta.more_in(Ta.look(rs, i)) : Ta.Ix}
  +u = {Ta.use(Li.takes(b, low) && True{}, Ta.at(rs, z, Li.push(b), low) && Nat.is_le(Ta.wait(rs, z), most), Ta.fact2(rs, speed, most, True{}, b, low, Ta.wait(rs, i), Ta.go_in(Ta.look(rs, i)), Ta.held_in(Ta.look(rs, i)), z, Ta.fine_at(rs, speed, most, True{}, ok, i, b, low, a)), h) : M.Yes(Ta.at(rs, z, Li.push(b), low) && Nat.is_le(Ta.wait(rs, z), most))}
  +v = {Ta.use(Li.takes(b, low), Nat.is_le(Ta.wait(rs, z), Nat.add(Ta.wait(rs, i), step)), row_is(Ta.look(rs, i), b, low, rs, step, look_soft(i, rs, step, sf), a), t) : T.Le(Ta.wait(rs, z), Nat.add(Ta.wait(rs, i), step))}
  (z, (M.left(Ta.at(rs, z, Li.push(b), low), Nat.is_le(Ta.wait(rs, z), most), u), @lin{{ c <= w + step ||| c <= d + step :: v ||| d <= w :: e ||| c := Ta.wait(rs, z) ||| d := Ta.wait(rs, i) }}))

# Two bounds on the wait at once.
def Two(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +w: Nat, +most: Nat) -> Data:
  Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), M.Both(T.Le(v, w), T.Le(v, most)))>

def k_two(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +b: Li.Pos, +low: U32, +w: Nat, k: Ta.K(rs, b, low, w)) -> Two(rs, b, low, w, most):
  (+i, p) = k
  (+a, +e) = p
  (Ta.wait(rs, i), ((i, (a, A.le_refl(Ta.wait(rs, i)))), (e, Ta.fact3(rs, speed, most, True{}, b, low, Ta.wait(rs, i), Ta.go_in(Ta.look(rs, i)), Ta.held_in(Ta.look(rs, i)), Ta.more_in(Ta.look(rs, i)), Ta.fine_at(rs, speed, most, True{}, ok, i, b, low, a)))))

'''
c = '''import Base
import ./Machine.bend as M
import ./PyraSlow.bend as Sl
import ./PyraTable.bend as Ta
import ./SurgeSoft.bend as Sf

# On the conveyor's list of PyraSlow.bend an item that comes makes the belt wait at
# most 12 visits longer, checked row by row.
# Written by explore/surge/gen/gen_soft.py and fill.py.

'''
for k in range(P):
    c += f'def slow_{k}() -> M.Yes(Sf.page_soft(Sl.slow_{k}(), Sl.slow(), 12n)):\n  {{==}}\n\n'
ps = [f'p{k}' for k in range(P)]
e = '{==}'
for k in reversed(range(P)):
    e = f"Ta.both(Sf.page_soft(p{k}, rs, step), Sf.pages_soft([{', '.join(ps[k + 1:])}], rs, step), h{k}, {e})"
c += f"def slow_all({', '.join(f'+{p}: Ta.Page' for p in ps)}, +rs: +List<Ta.Page>, +step: Nat, +e: {{[{', '.join(ps)}] == rs : +List<Ta.Page>}}, {', '.join(f'+h{k}: M.Yes(Sf.page_soft(p{k}, rs, step))' for k in range(P))}) -> M.Yes(Sf.pages_soft(rs, rs, step)):\n"
c += f"  %e : M.Yes(Sf.pages_soft(_, rs, step))\n  {e}\n\n"
c += f"def slow_soft() -> M.Yes(Sf.pages_soft(Sl.slow(), Sl.slow(), 12n)):\n  slow_all({', '.join(f'Sl.slow_{k}()' for k in range(P))}, Sl.slow(), 12n, {{==}}, {', '.join(f'slow_{k}()' for k in range(P))})\n\n"
s += '''# ---- A full maker ----

# The front item is refused: the maker holds twenty.
def item_held(+N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +w: Nat, +u: Nat, +i: Su.Item(N, q, C, E, R, a, 1n+n, lag, w, 1n+u),
  +top: Nat, +most: Nat, +full: T.Le(20n, a), +t: T.Le(lag, Nat.add(top, N)), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)),
  +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(26n, q), C))) -> Su.Item(N, q, C, E, R, a, 1n+n, lag, most, u):
  (+i1, r) = i
  +ma = {A.mul_le_mul_r(20n, a, q, full) : T.Le(Nat.mul(20n, q), Nat.mul(a, q))}
  (i1, (@lin{{ lag + mN <= aq + (q + nq + (R + C)) + (5*q + uN) ||| lag <= top + N :: t ||| 20*q <= aq :: ma ||| top + (N + mN) <= 26*q + C :: h4 ||| aq := Nat.mul(a, q) ||| nq := Nat.mul(n, q) ||| uN := Nat.mul(u, N) ||| mN := Nat.mul(most, N) }}, h5))

def in_held(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +nap: Nat,
  i: In.In(rs, N, q, C, E, R, lag, a, 1n+u, b, low, nap), +n: M.Yes(Li.some(b)), +full: T.Le(20n, a), +top: Nat, +t: T.Le(lag, Nat.add(top, N)),
  +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(26n, q), C))) -> In.In_s(Li.stay(b, speed), rs, N, q, C, E, R, lag, a, u):
  (+w, r) = i
  (+k, r2) = r
  (+it, dr) = r2
  In.in_slid(Li.stay(b, speed), rs, N, q, C, E, R, lag, a, u, most, Li.count(b), Ta.k_held(rs, speed, most, True{}, ok, b, low, w, k, {==}), In.stay_left(b, speed), In.clear_stay(b, speed),
    (%Equal.sym(Nat, Li.count(b), 1n+A.pred(Li.count(b)), In.full_count(b, n)) : Su.Item(N, q, C, E, R, a, _, lag, most, u);
      item_held(N, q, C, E, R, a, A.pred(Li.count(b)), lag, w, u, (%In.full_count(b, n) : Su.Item(N, q, C, E, R, a, _, lag, w, 1n+u); it), top, most, full, t, h5, h4)))
'''
open(f'{HERE}/src_bend/SurgeSoft.bend', 'w').write(s)
open(f'{HERE}/src_bend/SurgeClimb.bend', 'w').write(c.rstrip() + '\n')
