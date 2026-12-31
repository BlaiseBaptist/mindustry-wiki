import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# How much longer the entry of a belt stays shut when an item gets on: at most
# 5 visits on titanium, 12 on a plain conveyor. Several items can get on before
# the belt has its turn. Written by explore/pulver/many/proof/pre.py from
# ManyBelt.src, on the lists of belt states of claude/bend2-pyratite.

def rise(r: Ta.Row, +rs: +List<Ta.Page>, +c: Nat) -> Bool:
  match r:
    case Ta.Row{+b, +low, +n, +x, +y, +z}:
      Ta.imp(Li.takes(b, low), Nat.is_le(Ta.wait(rs, z), Nat.add(n, c)))

def rises(xs: +List<Ta.Row>, +rs: +List<Ta.Page>, +c: Nat) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{r, t}:
      rise(r, rs, c) && rises(t, rs, c)

def page_rises(p: Ta.Page, +rs: +List<Ta.Page>, +c: Nat) -> Bool:
  match p:
    case Ta.Page{rows}:
      rises(rows, rs, c)

def all_rise(ps: +List<Ta.Page>, +rs: +List<Ta.Page>, +c: Nat) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, t}:
      page_rises(p, rs, c) && all_rise(t, rs, c)

def rise_in(r: Maybe<&2, Ta.Row>, +rs: +List<Ta.Page>, +c: Nat) -> Bool:
  match r:
    case None{}:
      True{}
    case Some{x}:
      rise(x, rs, c)

def get_rise(xs: +List<Ta.Row>, i: Nat, +rs: +List<Ta.Page>, +c: Nat, +ok: M.Yes(rises(xs, rs, c))) -> M.Yes(rise_in(List.get(&2, Ta.Row, xs, i), rs, c)):
  match xs i:
    case Nil{} i:
      {==}
    case Con{+r, +t} 0n:
      M.left(rise(r, rs, c), rises(t, rs, c), ok)
    case Con{+r, +t} 1n+j:
      get_rise(t, j, rs, c, M.right(rise(r, rs, c), rises(t, rs, c), ok))

def page_rise(p: Ta.Page, +j: Nat, +rs: +List<Ta.Page>, +c: Nat, +ok: M.Yes(page_rises(p, rs, c))) -> M.Yes(rise_in(Ta.row_on(Some{p}, j), rs, c)):
  match p:
    case Ta.Page{+rows}:
      get_rise(rows, j, rs, c, ok)

def book_rise(ps: +List<Ta.Page>, u: Nat, +v: Nat, +rs: +List<Ta.Page>, +c: Nat, +ok: M.Yes(all_rise(ps, rs, c))) -> M.Yes(rise_in(Ta.row_on(List.get(&2, Ta.Page, ps, u), v), rs, c)):
  match ps u:
    case Nil{} u:
      {==}
    case Con{+p, +t} 0n:
      page_rise(p, v, rs, c, M.left(page_rises(p, rs, c), all_rise(t, rs, c), ok))
    case Con{+p, +t} 1n+w:
      book_rise(t, w, v, rs, c, M.right(page_rises(p, rs, c), all_rise(t, rs, c), ok))

def look_rise(i: Ta.Ix, +rs: +List<Ta.Page>, +c: Nat, +ok: M.Yes(all_rise(rs, rs, c))) -> M.Yes(rise_in(Ta.look(rs, i), rs, c)):
  match i:
    case Ta.Ix{+u, +v}:
      book_rise(rs, u, v, rs, c, ok)

def row_rise(r: Maybe<&2, Ta.Row>, +b: Li.Pos, +low: U32, +rs: +List<Ta.Page>, +c: Nat, +f: M.Yes(rise_in(r, rs, c)), +h: M.Yes(Ta.is_row(r, b, low))) ->
    M.Yes(Ta.imp(Li.takes(b, low), Nat.is_le(Ta.wait(rs, Ta.more_in(r)), Nat.add(Ta.wait_in(r), c)))):
  match r:
    case None{}:
      Empty.absurd(M.Yes(Ta.imp(Li.takes(b, low), Nat.is_le(Ta.wait(rs, Ta.Ix{0n, 0n}), Nat.add(0n, c)))), M.clash(h))
    case Some{Ta.Row{+pos, +l, +n, +x, +y, +z}}:
      %Ta.same_eq(pos, b, M.right(U32.is_eq(l, low), Ta.same(pos, b), h)) : M.Yes(Ta.imp(Li.takes(_, low), Nat.is_le(Ta.wait(rs, z), Nat.add(n, c))))
      %M.u32_sound(l, low, M.left(U32.is_eq(l, low), Ta.same(pos, b), h)) : M.Yes(Ta.imp(Li.takes(pos, _), Nat.is_le(Ta.wait(rs, z), Nat.add(n, c))))
      f

def and_true(a: Bool, +h: M.Yes(a)) -> M.Yes(a && True{}):
  match a:
    case True{}:
      {==}
    case False{}:
      h

# An item gets on: the wait grows by c at most.
def k_rise(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +c: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +up: M.Yes(all_rise(rs, rs, c)), +b: Li.Pos, +low: U32, +w: Nat,
  k: Ta.K(rs, b, low, w), +h: M.Yes(Li.takes(b, low))) -> Ta.K(rs, Li.push(b), low, Nat.add(w, c)):
  (+i, p) = k
  (+a, +e) = p
  +z = {Ta.more_in(Ta.look(rs, i)) : Ta.Ix}
  +u = {Ta.use(Li.takes(b, low) && Ta.comes(b, True{}), Ta.at(rs, z, Li.push(b), low) && Nat.is_le(Ta.wait(rs, z), most),
    Ta.fact2(rs, speed, most, True{}, b, low, Ta.wait(rs, i), Ta.go_in(Ta.look(rs, i)), Ta.held_in(Ta.look(rs, i)), z, Ta.fine_at(rs, speed, most, True{}, ok, i, b, low, a)), and_true(Li.takes(b, low), h)) : M.Yes(Ta.at(rs, z, Li.push(b), low) && Nat.is_le(Ta.wait(rs, z), most))}
  +v = {Ta.use(Li.takes(b, low), Nat.is_le(Ta.wait(rs, z), Nat.add(Ta.wait(rs, i), c)), row_rise(Ta.look(rs, i), b, low, rs, c, look_rise(i, rs, c, up), a), h) : T.Le(Ta.wait(rs, z), Nat.add(Ta.wait(rs, i), c))}
  (z, (M.left(Ta.at(rs, z, Li.push(b), low), Nat.is_le(Ta.wait(rs, z), most), u), A.le_trans(Ta.wait(rs, z), Nat.add(Ta.wait(rs, i), c), Nat.add(w, c), v, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{2n}}], [Ta.wait(rs, i), c, w], (e, Unit{}), {==}))))


# What is known of a belt: its speed, the list of its states, the longest wait, and how much an item adds to it.
def Road(+rs: +List<Ta.Page>, +sp: U32, +most: Nat, +c: Nat) -> Data:
  M.Both(M.Yes(Ta.pages_fine(rs, rs, sp, most, True{})), M.Yes(all_rise(rs, rs, c)))
