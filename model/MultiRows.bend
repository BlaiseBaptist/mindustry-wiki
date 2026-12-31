import Base
import ./Machine.bend as M
import ./MultiOne.bend as On
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta

# What is checked of every row of a list of belt states (PyraTable.bend) holds
# for a belt in one of these states. f: the check, any one.

def rows(~f: @r:Ta.Row -> @+rs:+List<Ta.Page> -> Bool, +rs: +List<Ta.Page>, xs: +List<Ta.Row>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{r, rest}:
      f(r, rs) && rows(~f, rs, rest)

def page(~f: @r:Ta.Row -> @+rs:+List<Ta.Page> -> Bool, +rs: +List<Ta.Page>, p: Ta.Page) -> Bool:
  match p:
    case Ta.Page{xs}:
      rows(~f, rs, xs)

def pages(~f: @r:Ta.Row -> @+rs:+List<Ta.Page> -> Bool, +rs: +List<Ta.Page>, ps: +List<Ta.Page>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, rest}:
      page(~f, rs, p) && pages(~f, rs, rest)

def held(~f: @r:Ta.Row -> @+rs:+List<Ta.Page> -> Bool, +rs: +List<Ta.Page>, r: Maybe<&2, Ta.Row>) -> Bool:
  match r:
    case None{}:
      True{}
    case Some{x}:
      f(x, rs)

def get(~f: @r:Ta.Row -> @+rs:+List<Ta.Page> -> Bool, +rs: +List<Ta.Page>, xs: +List<Ta.Row>, i: Nat, +ok: M.Yes(rows(~f, rs, xs))) -> M.Yes(held(~f, rs, List.get(&2, Ta.Row, xs, i))):
  match xs i:
    case Nil{} i:
      {==}
    case Con{+r, +t} 0n:
      M.left(f(r, rs), rows(~f, rs, t), ok)
    case Con{+r, +t} 1n+j:
      get(~f, rs, t, j, M.right(f(r, rs), rows(~f, rs, t), ok))

def page_get(~f: @r:Ta.Row -> @+rs:+List<Ta.Page> -> Bool, +rs: +List<Ta.Page>, p: Ta.Page, +j: Nat, +ok: M.Yes(page(~f, rs, p))) -> M.Yes(held(~f, rs, Ta.row_on(Some{p}, j))):
  match p:
    case Ta.Page{+xs}:
      get(~f, rs, xs, j, ok)

def book(~f: @r:Ta.Row -> @+rs:+List<Ta.Page> -> Bool, +rs: +List<Ta.Page>, ps: +List<Ta.Page>, u: Nat, +v: Nat, +ok: M.Yes(pages(~f, rs, ps))) -> M.Yes(held(~f, rs, Ta.row_on(List.get(&2, Ta.Page, ps, u), v))):
  match ps u:
    case Nil{} u:
      {==}
    case Con{+p, +t} 0n:
      page_get(~f, rs, p, v, M.left(page(~f, rs, p), pages(~f, rs, t), ok))
    case Con{+p, +t} 1n+w:
      book(~f, rs, t, w, v, M.right(page(~f, rs, p), pages(~f, rs, t), ok))

def look(~f: @r:Ta.Row -> @+rs:+List<Ta.Page> -> Bool, +rs: +List<Ta.Page>, i: Ta.Ix, +ok: M.Yes(pages(~f, rs, rs))) -> M.Yes(held(~f, rs, Ta.look(rs, i))):
  match i:
    case Ta.Ix{+u, +v}:
      book(~f, rs, rs, u, v, ok)

def row_is(~f: @r:Ta.Row -> @+rs:+List<Ta.Page> -> Bool, +rs: +List<Ta.Page>, r: Maybe<&2, Ta.Row>, +b: Li.Pos, +low: U32, +h: M.Yes(held(~f, rs, r)), +e: M.Yes(Ta.is_row(r, b, low))) ->
    M.Yes(f(Ta.Row{b, low, Ta.wait_in(r), Ta.go_in(r), Ta.held_in(r), Ta.more_in(r)}, rs)):
  match r:
    case None{}:
      Empty.absurd(M.Yes(f(Ta.Row{b, low, 0n, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}}, rs)), M.clash(e))
    case Some{Ta.Row{+pos, +l, +n, +x, +y, +z}}:
      %Ta.same_eq(pos, b, M.right(U32.is_eq(l, low), Ta.same(pos, b), e)) : M.Yes(f(Ta.Row{_, low, n, x, y, z}, rs))
      %M.u32_sound(l, low, M.left(U32.is_eq(l, low), Ta.same(pos, b), e)) : M.Yes(f(Ta.Row{pos, _, n, x, y, z}, rs))
      h

# THE CHECK HOLDS FOR THE STATE AT PLACE i.
def row(~f: @r:Ta.Row -> @+rs:+List<Ta.Page> -> Bool, +rs: +List<Ta.Page>, +ok: M.Yes(pages(~f, rs, rs)), +i: Ta.Ix, +b: Li.Pos, +low: U32, +h: M.Yes(Ta.at(rs, i, b, low))) ->
    M.Yes(f(Ta.Row{b, low, Ta.wait(rs, i), Ta.go_in(Ta.look(rs, i)), Ta.held_in(Ta.look(rs, i)), Ta.more_in(Ta.look(rs, i))}, rs)):
  row_is(~f, rs, Ta.look(rs, i), b, low, look(~f, rs, i, ok), h)

# ---- The two checks ----

# The conveyor that takes the graphite. Two come at once, and only while it holds
# one at most and that is far enough on.
def free(b: Li.Pos, low: U32) -> Bool:
  Nat.is_lt(Li.count(b), 2n) && U32.is_le(M.gap(), low)

# wait: the visits until it is free; two graphite bring it to 29. held isn't used: nobody refuses the graphite.
def fair(r: Ta.Row, +rs: +List<Ta.Page>) -> Bool:
  match r:
    case Ta.Row{+b, +low, +n, +x, y, +z}:
      (free(b, low) || Nat.is_lt(0n, n)) &&
        (Ta.imp(free(b, low), Ta.at(rs, z, Li.push(Li.push(b)), low) && Nat.is_le(Ta.wait(rs, z), 29n)) &&
          (Bool.not(U32.is_le(M.one(), Li.second(b, On.slow()))) &&
            (Ta.imp(Li.at_end(b, On.slow()), Ta.slid_at(Li.pass(b, On.slow()), rs, x, Nat.sub(n, 1n))) &&
              Ta.imp(Bool.not(Li.at_end(b, On.slow())), Ta.slid_at(Li.stay(b, On.slow()), rs, x, Nat.sub(n, 1n))))))

# The titanium belt that brings the coal: a coal put on it adds at most ten visits
# to its wait.
def ten(r: Ta.Row, +rs: +List<Ta.Page>) -> Bool:
  match r:
    case Ta.Row{b, low, +n, x, y, z}:
      Ta.imp(Li.takes(b, low), Nat.is_le(Ta.wait(rs, z), Nat.add(10n, n)))
