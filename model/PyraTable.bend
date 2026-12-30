import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PyraLine.bend as Li
import ./Timing.bend as T

# A list of states that a belt in front of a print can be in, and what the
# checked list (`all_fine`) says about a belt in one of them (`K`). The lists
# themselves are in PyraBelt.bend.

# low: the place of the last item at the last visit. wait: see above. Then the
# places in the list of what comes next: after a visit at which the front item
# leaves if it can, after one at which it doesn't, and when an item comes.
# A place is a page and a line on it.
type Ix is Data:
  Ix{page: Nat, line: Nat}

type Row is Data:
  Row{pos: Li.Pos, low: U32, wait: Nat, go: Ix, held: Ix, more: Ix}

type Page is Data:
  Page{rows: +List<Row>}

def row_on(p: Maybe<&2, Page>, j: Nat) -> Maybe<&2, Row>:
  match p:
    case None{}:
      None{}
    case Some{Page{rows}}:
      List.get(&2, Row, rows, j)

def look(rs: +List<Page>, i: Ix) -> Maybe<&2, Row>:
  match i:
    case Ix{u, v}:
      row_on(List.get(&2, Page, rs, u), v)

# ---- The lists ----

def same(a: Li.Pos, b: Li.Pos) -> Bool:
  match a b:
    case Li.P0{} Li.P0{}:
      True{}
    case Li.P1{p} Li.P1{x}:
      U32.is_eq(p, x)
    case Li.P2{p, q} Li.P2{x, y}:
      U32.is_eq(p, x) && U32.is_eq(q, y)
    case Li.P3{p, q, r} Li.P3{x, y, z}:
      U32.is_eq(p, x) && (U32.is_eq(q, y) && U32.is_eq(r, z))
    case _ _:
      False{}

def is_row(r: Maybe<&2, Row>, b: Li.Pos, low: U32) -> Bool:
  match r:
    case None{}:
      False{}
    case Some{Row{pos, l, n, x, y, z}}:
      U32.is_eq(l, low) && same(pos, b)

# The state at place i of the list.
def at(rs: +List<Page>, i: Ix, b: Li.Pos, low: U32) -> Bool:
  is_row(look(rs, i), b, low)

def wait_in(r: Maybe<&2, Row>) -> Nat:
  match r:
    case None{}:
      0n
    case Some{Row{pos, l, n, x, y, z}}:
      n

def wait(rs: +List<Page>, i: Ix) -> Nat:
  wait_in(look(rs, i))

def slid_at(s: Li.Slid, +rs: +List<Page>, +i: Ix, most: Nat) -> Bool:
  match s:
    case Li.Slid{b, low, gone}:
      at(rs, i, b, low) && Nat.is_le(wait(rs, i), most)

# An item may come: always if the belt takes it, or only onto an empty belt.
def comes(b: Li.Pos, jam: Bool) -> Bool:
  jam || Nat.is_eq(Li.count(b), 0n)

def imp(a: Bool, b: Bool) -> Bool:
  Bool.not(a) || b

# What is checked of a row. most: no wait is longer. jam: the front
# item may be refused, and items may come close behind each other.
def fine(r: Row, +rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool) -> Bool:
  match r:
    case Row{+b, +low, +n, +x, +y, +z}:
      ((Li.takes(b, low) && comes(b, jam)) || Nat.is_lt(0n, n)) &&
        (imp(Li.takes(b, low) && comes(b, jam), at(rs, z, Li.push(b), low) && Nat.is_le(wait(rs, z), most)) &&
          (Nat.is_le(n, most) &&
            (Bool.not(U32.is_le(M.one(), Li.second(b, speed))) &&
              (imp(Li.at_end(b, speed), slid_at(Li.pass(b, speed), rs, x, Nat.sub(n, 1n))) &&
                (imp(Bool.not(Li.at_end(b, speed)), slid_at(Li.stay(b, speed), rs, x, Nat.sub(n, 1n))) &&
                  imp(jam, slid_at(Li.stay(b, speed), rs, y, most)))))))

def all_fine(xs: +List<Row>, +rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{r, rest}:
      fine(r, rs, speed, most, jam) && all_fine(rest, rs, speed, most, jam)

def page_fine(p: Page, +rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool) -> Bool:
  match p:
    case Page{rows}:
      all_fine(rows, rs, speed, most, jam)

def pages_fine(ps: +List<Page>, +rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, rest}:
      page_fine(p, rs, speed, most, jam) && pages_fine(rest, rs, speed, most, jam)

def both(a: Bool, +b: Bool, h: M.Yes(a), i: M.Yes(b)) -> M.Yes(a && b):
  match a:
    case True{}:
      i
    case False{}:
      h

# ---- What the list says ----

# The belt is in one of the states of the list, and w visits are enough until it takes another item.
def K(+rs: +List<Page>, +b: Li.Pos, +low: U32, +w: Nat) -> Data:
  Sigma<&2, &2, Ix, i => M.Both(M.Yes(at(rs, i, b, low)), T.Le(wait(rs, i), w))>

def k_more(+rs: +List<Page>, +b: Li.Pos, +low: U32, +w: Nat, +v: Nat, k: K(rs, b, low, w), +h: T.Le(w, v)) -> K(rs, b, low, v):
  (+i, p) = k
  (a, e) = p
  (i, (a, A.le_trans(wait(rs, i), w, v, e, h)))

def same2(+p: U32, +q: U32, +x: U32, +y: U32, +e: M.Yes(U32.is_eq(p, x) && U32.is_eq(q, y))) -> {Li.P2{p, q} == Li.P2{x, y} : Li.Pos}:
  %M.u32_sound(p, x, M.left(U32.is_eq(p, x), U32.is_eq(q, y), e)) : {Li.P2{p, q} == Li.P2{_, y} : Li.Pos}
  %M.u32_sound(q, y, M.right(U32.is_eq(p, x), U32.is_eq(q, y), e)) : {Li.P2{p, q} == Li.P2{p, _} : Li.Pos}
  {==}

def same3(+p: U32, +q: U32, +r: U32, +x: U32, +y: U32, +z: U32, +e: M.Yes(U32.is_eq(p, x) && (U32.is_eq(q, y) && U32.is_eq(r, z)))) -> {Li.P3{p, q, r} == Li.P3{x, y, z} : Li.Pos}:
  +e2 = {M.right(U32.is_eq(p, x), U32.is_eq(q, y) && U32.is_eq(r, z), e) : M.Yes(U32.is_eq(q, y) && U32.is_eq(r, z))}
  %M.u32_sound(p, x, M.left(U32.is_eq(p, x), U32.is_eq(q, y) && U32.is_eq(r, z), e)) : {Li.P3{p, q, r} == Li.P3{_, y, z} : Li.Pos}
  %M.u32_sound(q, y, M.left(U32.is_eq(q, y), U32.is_eq(r, z), e2)) : {Li.P3{p, q, r} == Li.P3{p, _, z} : Li.Pos}
  %M.u32_sound(r, z, M.right(U32.is_eq(q, y), U32.is_eq(r, z), e2)) : {Li.P3{p, q, r} == Li.P3{p, q, _} : Li.Pos}
  {==}

def same_eq(a: Li.Pos, b: Li.Pos, e: M.Yes(same(a, b))) -> {a == b : Li.Pos}:
  match a b:
    case Li.P0{} Li.P0{}:
      {==}
    case Li.P1{+p} Li.P1{+x}:
      Equal.cong(U32, Li.Pos, z => Li.P1{z}, p, x, M.u32_sound(p, x, e))
    case Li.P2{+p, +q} Li.P2{+x, +y}:
      same2(p, q, x, y, e)
    case Li.P3{+p, +q, +r} Li.P3{+x, +y, +z}:
      same3(p, q, r, x, y, z, e)
    case Li.P0{} Li.P1{+x}:
      Empty.absurd({Li.P0{} == Li.P1{x} : Li.Pos}, M.clash(e))
    case Li.P0{} Li.P2{+x, +y}:
      Empty.absurd({Li.P0{} == Li.P2{x, y} : Li.Pos}, M.clash(e))
    case Li.P0{} Li.P3{+x, +y, +z}:
      Empty.absurd({Li.P0{} == Li.P3{x, y, z} : Li.Pos}, M.clash(e))
    case Li.P1{+p} Li.P0{}:
      Empty.absurd({Li.P1{p} == Li.P0{} : Li.Pos}, M.clash(e))
    case Li.P1{+p} Li.P2{+x, +y}:
      Empty.absurd({Li.P1{p} == Li.P2{x, y} : Li.Pos}, M.clash(e))
    case Li.P1{+p} Li.P3{+x, +y, +z}:
      Empty.absurd({Li.P1{p} == Li.P3{x, y, z} : Li.Pos}, M.clash(e))
    case Li.P2{+p, +q} Li.P0{}:
      Empty.absurd({Li.P2{p, q} == Li.P0{} : Li.Pos}, M.clash(e))
    case Li.P2{+p, +q} Li.P1{+x}:
      Empty.absurd({Li.P2{p, q} == Li.P1{x} : Li.Pos}, M.clash(e))
    case Li.P2{+p, +q} Li.P3{+x, +y, +z}:
      Empty.absurd({Li.P2{p, q} == Li.P3{x, y, z} : Li.Pos}, M.clash(e))
    case Li.P3{+p, +q, +r} Li.P0{}:
      Empty.absurd({Li.P3{p, q, r} == Li.P0{} : Li.Pos}, M.clash(e))
    case Li.P3{+p, +q, +r} Li.P1{+x}:
      Empty.absurd({Li.P3{p, q, r} == Li.P1{x} : Li.Pos}, M.clash(e))
    case Li.P3{+p, +q, +r} Li.P2{+x, +y}:
      Empty.absurd({Li.P3{p, q, r} == Li.P2{x, y} : Li.Pos}, M.clash(e))

# The rest of a row, and what is checked of it.
def go_in(r: Maybe<&2, Row>) -> Ix:
  match r:
    case None{}:
      Ix{0n, 0n}
    case Some{Row{pos, l, n, x, y, z}}:
      x

def held_in(r: Maybe<&2, Row>) -> Ix:
  match r:
    case None{}:
      Ix{0n, 0n}
    case Some{Row{pos, l, n, x, y, z}}:
      y

def more_in(r: Maybe<&2, Row>) -> Ix:
  match r:
    case None{}:
      Ix{0n, 0n}
    case Some{Row{pos, l, n, x, y, z}}:
      z

def fine_in(r: Maybe<&2, Row>, +rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool) -> Bool:
  match r:
    case None{}:
      True{}
    case Some{x}:
      fine(x, rs, speed, most, jam)

def row_is(r: Maybe<&2, Row>, +b: Li.Pos, +low: U32, +rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +f: M.Yes(fine_in(r, rs, speed, most, jam)), +h: M.Yes(is_row(r, b, low))) ->
    M.Yes(fine(Row{b, low, wait_in(r), go_in(r), held_in(r), more_in(r)}, rs, speed, most, jam)):
  match r:
    case None{}:
      Empty.absurd(M.Yes(fine(Row{b, low, 0n, Ix{0n, 0n}, Ix{0n, 0n}, Ix{0n, 0n}}, rs, speed, most, jam)), M.clash(h))
    case Some{Row{+pos, +l, +n, +x, +y, +z}}:
      %same_eq(pos, b, M.right(U32.is_eq(l, low), same(pos, b), h)) : M.Yes(fine(Row{_, low, n, x, y, z}, rs, speed, most, jam))
      %M.u32_sound(l, low, M.left(U32.is_eq(l, low), same(pos, b), h)) : M.Yes(fine(Row{pos, _, n, x, y, z}, rs, speed, most, jam))
      f

def get_fine(xs: +List<Row>, i: Nat, +rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +ok: M.Yes(all_fine(xs, rs, speed, most, jam))) ->
    M.Yes(fine_in(List.get(&2, Row, xs, i), rs, speed, most, jam)):
  match xs i:
    case Nil{} i:
      {==}
    case Con{+r, +t} 0n:
      M.left(fine(r, rs, speed, most, jam), all_fine(t, rs, speed, most, jam), ok)
    case Con{+r, +t} 1n+j:
      get_fine(t, j, rs, speed, most, jam, M.right(fine(r, rs, speed, most, jam), all_fine(t, rs, speed, most, jam), ok))

def page_get(p: Page, +j: Nat, +rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +ok: M.Yes(page_fine(p, rs, speed, most, jam))) ->
    M.Yes(fine_in(row_on(Some{p}, j), rs, speed, most, jam)):
  match p:
    case Page{+rows}:
      get_fine(rows, j, rs, speed, most, jam, ok)

def book_fine(ps: +List<Page>, u: Nat, +v: Nat, +rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +ok: M.Yes(pages_fine(ps, rs, speed, most, jam))) ->
    M.Yes(fine_in(row_on(List.get(&2, Page, ps, u), v), rs, speed, most, jam)):
  match ps u:
    case Nil{} u:
      {==}
    case Con{+p, +t} 0n:
      page_get(p, v, rs, speed, most, jam, M.left(page_fine(p, rs, speed, most, jam), pages_fine(t, rs, speed, most, jam), ok))
    case Con{+p, +t} 1n+w:
      book_fine(t, w, v, rs, speed, most, jam, M.right(page_fine(p, rs, speed, most, jam), pages_fine(t, rs, speed, most, jam), ok))

def look_fine(i: Ix, +rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +ok: M.Yes(pages_fine(rs, rs, speed, most, jam))) -> M.Yes(fine_in(look(rs, i), rs, speed, most, jam)):
  match i:
    case Ix{+u, +v}:
      book_fine(rs, u, v, rs, speed, most, jam, ok)

def fine_at(+rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +ok: M.Yes(pages_fine(rs, rs, speed, most, jam)), +i: Ix, +b: Li.Pos, +low: U32, +h: M.Yes(at(rs, i, b, low))) ->
    M.Yes(fine(Row{b, low, wait(rs, i), go_in(look(rs, i)), held_in(look(rs, i)), more_in(look(rs, i))}, rs, speed, most, jam)):
  row_is(look(rs, i), b, low, rs, speed, most, jam, look_fine(i, rs, speed, most, jam, ok), h)

def use(a: Bool, +b: Bool, h: M.Yes(imp(a, b)), +y: M.Yes(a)) -> M.Yes(b):
  match a:
    case True{}:
      h
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(y))

def not_yes(a: Bool, h: M.No(a)) -> M.Yes(Bool.not(a)):
  match a:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(M.Yes(False{}), A.true_false(h))

def yes_not(a: Bool, h: M.Yes(Bool.not(a))) -> M.No(a):
  match a:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(M.No(True{}), M.clash(h))

def Slid_k(s: Li.Slid, +rs: +List<Page>, +w: Nat) -> Data:
  match s:
    case Li.Slid{b, low, gone}:
      K(rs, b, low, w)

def slid_k(s: Li.Slid, +rs: +List<Page>, +i: Ix, +w: Nat, +h: M.Yes(slid_at(s, rs, i, w))) -> Slid_k(s, rs, w):
  match s:
    case Li.Slid{+b, +low, gone}:
      (i, (M.left(at(rs, i, b, low), Nat.is_le(wait(rs, i), w), h), M.right(at(rs, i, b, low), Nat.is_le(wait(rs, i), w), h)))

# The same for a belt after a visit.
def slid_more(s: Li.Slid, +rs: +List<Page>, +w: Nat, +v: Nat, k: Slid_k(s, rs, w), +h: T.Le(w, v)) -> Slid_k(s, rs, v):
  match s:
    case Li.Slid{+b, +low, gone}:
      k_more(rs, b, low, w, v, k, h)

# ---- A row's facts, one by one ----

def rest1(+rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +b: Li.Pos, +low: U32, +n: Nat, +x: Ix, +y: Ix, +z: Ix, +f: M.Yes(fine(Row{b, low, n, x, y, z}, rs, speed, most, jam))) -> M.Yes(imp(Li.takes(b, low) && comes(b, jam), at(rs, z, Li.push(b), low) && Nat.is_le(wait(rs, z), most)) && (Nat.is_le(n, most) && (Bool.not(U32.is_le(M.one(), Li.second(b, speed))) && (imp(Li.at_end(b, speed), slid_at(Li.pass(b, speed), rs, x, Nat.sub(n, 1n))) && (imp(Bool.not(Li.at_end(b, speed)), slid_at(Li.stay(b, speed), rs, x, Nat.sub(n, 1n))) && imp(jam, slid_at(Li.stay(b, speed), rs, y, most))))))):
  M.right((Li.takes(b, low) && comes(b, jam)) || Nat.is_lt(0n, n), (imp(Li.takes(b, low) && comes(b, jam), at(rs, z, Li.push(b), low) && Nat.is_le(wait(rs, z), most)) && (Nat.is_le(n, most) && (Bool.not(U32.is_le(M.one(), Li.second(b, speed))) && (imp(Li.at_end(b, speed), slid_at(Li.pass(b, speed), rs, x, Nat.sub(n, 1n))) && (imp(Bool.not(Li.at_end(b, speed)), slid_at(Li.stay(b, speed), rs, x, Nat.sub(n, 1n))) && imp(jam, slid_at(Li.stay(b, speed), rs, y, most))))))), f)

def rest2(+rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +b: Li.Pos, +low: U32, +n: Nat, +x: Ix, +y: Ix, +z: Ix, +f: M.Yes(fine(Row{b, low, n, x, y, z}, rs, speed, most, jam))) -> M.Yes(Nat.is_le(n, most) && (Bool.not(U32.is_le(M.one(), Li.second(b, speed))) && (imp(Li.at_end(b, speed), slid_at(Li.pass(b, speed), rs, x, Nat.sub(n, 1n))) && (imp(Bool.not(Li.at_end(b, speed)), slid_at(Li.stay(b, speed), rs, x, Nat.sub(n, 1n))) && imp(jam, slid_at(Li.stay(b, speed), rs, y, most)))))):
  M.right(imp(Li.takes(b, low) && comes(b, jam), at(rs, z, Li.push(b), low) && Nat.is_le(wait(rs, z), most)), (Nat.is_le(n, most) && (Bool.not(U32.is_le(M.one(), Li.second(b, speed))) && (imp(Li.at_end(b, speed), slid_at(Li.pass(b, speed), rs, x, Nat.sub(n, 1n))) && (imp(Bool.not(Li.at_end(b, speed)), slid_at(Li.stay(b, speed), rs, x, Nat.sub(n, 1n))) && imp(jam, slid_at(Li.stay(b, speed), rs, y, most)))))), rest1(rs, speed, most, jam, b, low, n, x, y, z, f))

def rest3(+rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +b: Li.Pos, +low: U32, +n: Nat, +x: Ix, +y: Ix, +z: Ix, +f: M.Yes(fine(Row{b, low, n, x, y, z}, rs, speed, most, jam))) -> M.Yes(Bool.not(U32.is_le(M.one(), Li.second(b, speed))) && (imp(Li.at_end(b, speed), slid_at(Li.pass(b, speed), rs, x, Nat.sub(n, 1n))) && (imp(Bool.not(Li.at_end(b, speed)), slid_at(Li.stay(b, speed), rs, x, Nat.sub(n, 1n))) && imp(jam, slid_at(Li.stay(b, speed), rs, y, most))))):
  M.right(Nat.is_le(n, most), (Bool.not(U32.is_le(M.one(), Li.second(b, speed))) && (imp(Li.at_end(b, speed), slid_at(Li.pass(b, speed), rs, x, Nat.sub(n, 1n))) && (imp(Bool.not(Li.at_end(b, speed)), slid_at(Li.stay(b, speed), rs, x, Nat.sub(n, 1n))) && imp(jam, slid_at(Li.stay(b, speed), rs, y, most))))), rest2(rs, speed, most, jam, b, low, n, x, y, z, f))

def rest4(+rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +b: Li.Pos, +low: U32, +n: Nat, +x: Ix, +y: Ix, +z: Ix, +f: M.Yes(fine(Row{b, low, n, x, y, z}, rs, speed, most, jam))) -> M.Yes(imp(Li.at_end(b, speed), slid_at(Li.pass(b, speed), rs, x, Nat.sub(n, 1n))) && (imp(Bool.not(Li.at_end(b, speed)), slid_at(Li.stay(b, speed), rs, x, Nat.sub(n, 1n))) && imp(jam, slid_at(Li.stay(b, speed), rs, y, most)))):
  M.right(Bool.not(U32.is_le(M.one(), Li.second(b, speed))), (imp(Li.at_end(b, speed), slid_at(Li.pass(b, speed), rs, x, Nat.sub(n, 1n))) && (imp(Bool.not(Li.at_end(b, speed)), slid_at(Li.stay(b, speed), rs, x, Nat.sub(n, 1n))) && imp(jam, slid_at(Li.stay(b, speed), rs, y, most)))), rest3(rs, speed, most, jam, b, low, n, x, y, z, f))

def rest5(+rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +b: Li.Pos, +low: U32, +n: Nat, +x: Ix, +y: Ix, +z: Ix, +f: M.Yes(fine(Row{b, low, n, x, y, z}, rs, speed, most, jam))) -> M.Yes(imp(Bool.not(Li.at_end(b, speed)), slid_at(Li.stay(b, speed), rs, x, Nat.sub(n, 1n))) && imp(jam, slid_at(Li.stay(b, speed), rs, y, most))):
  M.right(imp(Li.at_end(b, speed), slid_at(Li.pass(b, speed), rs, x, Nat.sub(n, 1n))), (imp(Bool.not(Li.at_end(b, speed)), slid_at(Li.stay(b, speed), rs, x, Nat.sub(n, 1n))) && imp(jam, slid_at(Li.stay(b, speed), rs, y, most))), rest4(rs, speed, most, jam, b, low, n, x, y, z, f))

def rest6(+rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +b: Li.Pos, +low: U32, +n: Nat, +x: Ix, +y: Ix, +z: Ix, +f: M.Yes(fine(Row{b, low, n, x, y, z}, rs, speed, most, jam))) -> M.Yes(imp(jam, slid_at(Li.stay(b, speed), rs, y, most))):
  M.right(imp(Bool.not(Li.at_end(b, speed)), slid_at(Li.stay(b, speed), rs, x, Nat.sub(n, 1n))), imp(jam, slid_at(Li.stay(b, speed), rs, y, most)), rest5(rs, speed, most, jam, b, low, n, x, y, z, f))

def fact1(+rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +b: Li.Pos, +low: U32, +n: Nat, +x: Ix, +y: Ix, +z: Ix, +f: M.Yes(fine(Row{b, low, n, x, y, z}, rs, speed, most, jam))) -> M.Yes((Li.takes(b, low) && comes(b, jam)) || Nat.is_lt(0n, n)):
  M.left((Li.takes(b, low) && comes(b, jam)) || Nat.is_lt(0n, n), (imp(Li.takes(b, low) && comes(b, jam), at(rs, z, Li.push(b), low) && Nat.is_le(wait(rs, z), most)) && (Nat.is_le(n, most) && (Bool.not(U32.is_le(M.one(), Li.second(b, speed))) && (imp(Li.at_end(b, speed), slid_at(Li.pass(b, speed), rs, x, Nat.sub(n, 1n))) && (imp(Bool.not(Li.at_end(b, speed)), slid_at(Li.stay(b, speed), rs, x, Nat.sub(n, 1n))) && imp(jam, slid_at(Li.stay(b, speed), rs, y, most))))))), f)

def fact2(+rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +b: Li.Pos, +low: U32, +n: Nat, +x: Ix, +y: Ix, +z: Ix, +f: M.Yes(fine(Row{b, low, n, x, y, z}, rs, speed, most, jam))) -> M.Yes(imp(Li.takes(b, low) && comes(b, jam), at(rs, z, Li.push(b), low) && Nat.is_le(wait(rs, z), most))):
  M.left(imp(Li.takes(b, low) && comes(b, jam), at(rs, z, Li.push(b), low) && Nat.is_le(wait(rs, z), most)), (Nat.is_le(n, most) && (Bool.not(U32.is_le(M.one(), Li.second(b, speed))) && (imp(Li.at_end(b, speed), slid_at(Li.pass(b, speed), rs, x, Nat.sub(n, 1n))) && (imp(Bool.not(Li.at_end(b, speed)), slid_at(Li.stay(b, speed), rs, x, Nat.sub(n, 1n))) && imp(jam, slid_at(Li.stay(b, speed), rs, y, most)))))), rest1(rs, speed, most, jam, b, low, n, x, y, z, f))

def fact3(+rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +b: Li.Pos, +low: U32, +n: Nat, +x: Ix, +y: Ix, +z: Ix, +f: M.Yes(fine(Row{b, low, n, x, y, z}, rs, speed, most, jam))) -> M.Yes(Nat.is_le(n, most)):
  M.left(Nat.is_le(n, most), (Bool.not(U32.is_le(M.one(), Li.second(b, speed))) && (imp(Li.at_end(b, speed), slid_at(Li.pass(b, speed), rs, x, Nat.sub(n, 1n))) && (imp(Bool.not(Li.at_end(b, speed)), slid_at(Li.stay(b, speed), rs, x, Nat.sub(n, 1n))) && imp(jam, slid_at(Li.stay(b, speed), rs, y, most))))), rest2(rs, speed, most, jam, b, low, n, x, y, z, f))

def fact4(+rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +b: Li.Pos, +low: U32, +n: Nat, +x: Ix, +y: Ix, +z: Ix, +f: M.Yes(fine(Row{b, low, n, x, y, z}, rs, speed, most, jam))) -> M.Yes(Bool.not(U32.is_le(M.one(), Li.second(b, speed)))):
  M.left(Bool.not(U32.is_le(M.one(), Li.second(b, speed))), (imp(Li.at_end(b, speed), slid_at(Li.pass(b, speed), rs, x, Nat.sub(n, 1n))) && (imp(Bool.not(Li.at_end(b, speed)), slid_at(Li.stay(b, speed), rs, x, Nat.sub(n, 1n))) && imp(jam, slid_at(Li.stay(b, speed), rs, y, most)))), rest3(rs, speed, most, jam, b, low, n, x, y, z, f))

def fact5(+rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +b: Li.Pos, +low: U32, +n: Nat, +x: Ix, +y: Ix, +z: Ix, +f: M.Yes(fine(Row{b, low, n, x, y, z}, rs, speed, most, jam))) -> M.Yes(imp(Li.at_end(b, speed), slid_at(Li.pass(b, speed), rs, x, Nat.sub(n, 1n)))):
  M.left(imp(Li.at_end(b, speed), slid_at(Li.pass(b, speed), rs, x, Nat.sub(n, 1n))), (imp(Bool.not(Li.at_end(b, speed)), slid_at(Li.stay(b, speed), rs, x, Nat.sub(n, 1n))) && imp(jam, slid_at(Li.stay(b, speed), rs, y, most))), rest4(rs, speed, most, jam, b, low, n, x, y, z, f))

def fact6(+rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +b: Li.Pos, +low: U32, +n: Nat, +x: Ix, +y: Ix, +z: Ix, +f: M.Yes(fine(Row{b, low, n, x, y, z}, rs, speed, most, jam))) -> M.Yes(imp(Bool.not(Li.at_end(b, speed)), slid_at(Li.stay(b, speed), rs, x, Nat.sub(n, 1n)))):
  M.left(imp(Bool.not(Li.at_end(b, speed)), slid_at(Li.stay(b, speed), rs, x, Nat.sub(n, 1n))), imp(jam, slid_at(Li.stay(b, speed), rs, y, most)), rest5(rs, speed, most, jam, b, low, n, x, y, z, f))

def fact7(+rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +b: Li.Pos, +low: U32, +n: Nat, +x: Ix, +y: Ix, +z: Ix, +f: M.Yes(fine(Row{b, low, n, x, y, z}, rs, speed, most, jam))) -> M.Yes(imp(jam, slid_at(Li.stay(b, speed), rs, y, most))):
  rest6(rs, speed, most, jam, b, low, n, x, y, z, f)

# ---- What can happen to a belt whose state is in the list ----

def sub_none(+a: Nat) -> {Nat.sub(a, 0n) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      {==}

def pred_le.at(a: Nat, b: Nat, h: T.Le(a, b)) -> T.Le(Nat.sub(a, 1n), Nat.sub(b, 1n)):
  match a b:
    case 0n +b:
      A.zero_le(Nat.sub(b, 1n))
    case 1n++p 0n:
      Empty.absurd(T.Le(Nat.sub(1n+p, 1n), 0n), M.clash(h))
    case 1n++p 1n++q:
      %Equal.sym(Nat, Nat.sub(p, 0n), p, sub_none(p)) : T.Le(_, Nat.sub(q, 0n))
      %Equal.sym(Nat, Nat.sub(q, 0n), q, sub_none(q)) : T.Le(p, _)
      h

def pos_le(n: Nat, h: M.Yes(Nat.is_lt(0n, n))) -> T.Le(1n, n):
  match n:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), M.clash(h))
    case 1n++p:
      A.zero_le(p)

def pred_le(+a: Nat, +b: Nat, +h: T.Le(a, b)) -> T.Le(Nat.sub(a, 1n), Nat.sub(b, 1n)):
  pred_le.at(a, b, h)

def or_else(a: Bool, b: Bool, h: M.No(a), +n: Nat, +e: {Nat.is_lt(0n, n) == b : Bool}, y: M.Yes(a || b)) -> T.Le(1n, n):
  match a:
    case True{}:
      Empty.absurd(T.Le(1n, n), A.true_false(h))
    case False{}:
      pos_le(n, Equal.trans(Bool, Nat.is_lt(0n, n), b, True{}, e, y))

def k_most(+rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +ok: M.Yes(pages_fine(rs, rs, speed, most, jam)), +b: Li.Pos, +low: U32, +w: Nat, k: K(rs, b, low, w)) -> K(rs, b, low, most):
  (+i, p) = k
  (+a, +e) = p
  (i, (a, fact3(rs, speed, most, jam, b, low, wait(rs, i), go_in(look(rs, i)), held_in(look(rs, i)), more_in(look(rs, i)), fine_at(rs, speed, most, jam, ok, i, b, low, a))))

# The second item isn't at the end when the first one is.
def k_two(+rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +ok: M.Yes(pages_fine(rs, rs, speed, most, jam)), +b: Li.Pos, +low: U32, +w: Nat, k: K(rs, b, low, w)) -> M.No(U32.is_le(M.one(), Li.second(b, speed))):
  (+i, p) = k
  (+a, +e) = p
  yes_not(U32.is_le(M.one(), Li.second(b, speed)), fact4(rs, speed, most, jam, b, low, wait(rs, i), go_in(look(rs, i)), held_in(look(rs, i)), more_in(look(rs, i)), fine_at(rs, speed, most, jam, ok, i, b, low, a)))

def k_pass(+rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +ok: M.Yes(pages_fine(rs, rs, speed, most, jam)), +b: Li.Pos, +low: U32, +w: Nat, k: K(rs, b, low, w), +h: M.Yes(Li.at_end(b, speed))) -> Slid_k(Li.pass(b, speed), rs, Nat.sub(w, 1n)):
  (+i, p) = k
  (+a, +e) = p
  slid_more(Li.pass(b, speed), rs, Nat.sub(wait(rs, i), 1n), Nat.sub(w, 1n),
    slid_k(Li.pass(b, speed), rs, go_in(look(rs, i)), Nat.sub(wait(rs, i), 1n), use(Li.at_end(b, speed), slid_at(Li.pass(b, speed), rs, go_in(look(rs, i)), Nat.sub(wait(rs, i), 1n)), fact5(rs, speed, most, jam, b, low, wait(rs, i), go_in(look(rs, i)), held_in(look(rs, i)), more_in(look(rs, i)), fine_at(rs, speed, most, jam, ok, i, b, low, a)), h)),
    pred_le(wait(rs, i), w, e))

def k_on(+rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +ok: M.Yes(pages_fine(rs, rs, speed, most, jam)), +b: Li.Pos, +low: U32, +w: Nat, k: K(rs, b, low, w), +h: M.No(Li.at_end(b, speed))) -> Slid_k(Li.stay(b, speed), rs, Nat.sub(w, 1n)):
  (+i, p) = k
  (+a, +e) = p
  slid_more(Li.stay(b, speed), rs, Nat.sub(wait(rs, i), 1n), Nat.sub(w, 1n),
    slid_k(Li.stay(b, speed), rs, go_in(look(rs, i)), Nat.sub(wait(rs, i), 1n), use(Bool.not(Li.at_end(b, speed)), slid_at(Li.stay(b, speed), rs, go_in(look(rs, i)), Nat.sub(wait(rs, i), 1n)), fact6(rs, speed, most, jam, b, low, wait(rs, i), go_in(look(rs, i)), held_in(look(rs, i)), more_in(look(rs, i)), fine_at(rs, speed, most, jam, ok, i, b, low, a)), not_yes(Li.at_end(b, speed), h))),
    pred_le(wait(rs, i), w, e))

# The front item is refused.
def k_held(+rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +ok: M.Yes(pages_fine(rs, rs, speed, most, jam)), +b: Li.Pos, +low: U32, +w: Nat, k: K(rs, b, low, w), +j: M.Yes(jam)) -> Slid_k(Li.stay(b, speed), rs, most):
  (+i, p) = k
  (+a, +e) = p
  slid_k(Li.stay(b, speed), rs, held_in(look(rs, i)), most, use(jam, slid_at(Li.stay(b, speed), rs, held_in(look(rs, i)), most), fact7(rs, speed, most, jam, b, low, wait(rs, i), go_in(look(rs, i)), held_in(look(rs, i)), more_in(look(rs, i)), fine_at(rs, speed, most, jam, ok, i, b, low, a)), j))

def k_push(+rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +ok: M.Yes(pages_fine(rs, rs, speed, most, jam)), +b: Li.Pos, +low: U32, +w: Nat, k: K(rs, b, low, w), +h: M.Yes(Li.takes(b, low) && comes(b, jam))) -> K(rs, Li.push(b), low, most):
  (+i, p) = k
  (+a, +e) = p
  +u = {use(Li.takes(b, low) && comes(b, jam), at(rs, more_in(look(rs, i)), Li.push(b), low) && Nat.is_le(wait(rs, more_in(look(rs, i))), most), fact2(rs, speed, most, jam, b, low, wait(rs, i), go_in(look(rs, i)), held_in(look(rs, i)), more_in(look(rs, i)), fine_at(rs, speed, most, jam, ok, i, b, low, a)), h) : M.Yes(at(rs, more_in(look(rs, i)), Li.push(b), low) && Nat.is_le(wait(rs, more_in(look(rs, i))), most))}
  (more_in(look(rs, i)), (M.left(at(rs, more_in(look(rs, i)), Li.push(b), low), Nat.is_le(wait(rs, more_in(look(rs, i))), most), u), M.right(at(rs, more_in(look(rs, i)), Li.push(b), low), Nat.is_le(wait(rs, more_in(look(rs, i))), most), u)))

def k_shut(+rs: +List<Page>, +speed: U32, +most: Nat, +jam: Bool, +ok: M.Yes(pages_fine(rs, rs, speed, most, jam)), +b: Li.Pos, +low: U32, +w: Nat, k: K(rs, b, low, w), +h: M.No(Li.takes(b, low) && comes(b, jam))) -> T.Le(1n, w):
  (+i, p) = k
  (+a, +e) = p
  A.le_trans(1n, wait(rs, i), w, or_else(Li.takes(b, low) && comes(b, jam), Nat.is_lt(0n, wait(rs, i)), h, wait(rs, i), {==}, fact1(rs, speed, most, jam, b, low, wait(rs, i), go_in(look(rs, i)), held_in(look(rs, i)), more_in(look(rs, i)), fine_at(rs, speed, most, jam, ok, i, b, low, a))), e)
