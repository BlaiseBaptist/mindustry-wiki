import Base
import ./Blocks.bend as B
import ./Last.bend as Last
import ./LastFamily.bend as Family
import ./LastSplit.bend as Split
import ./Law.bend as L
import ./Machine.bend as M
import ./Rate.bend as Rate
import ./SharedSize.bend as S
import ./Yield.bend as Y

# The last case of four needed smelters, part 8: what is left of it. Last.last_from asks for every listed design
# that passes the test. With family_fails, only those without a trail are left.

# OPEN: a legal listed design that passes the test has a trail, or something else shows that it doesn't work.
def Covered() -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> M.Yes(Nat.is_lt(0n, n)) -> Last.All_needed(q, d, n) -> M.Yes(L.legal(d, M.split(q, Nat.sub(n, 1n)))) ->
    M.Yes(S.listed(S.left_22(), S.drawing_of(d))) -> {Last.refuted(d) == False{} : Bool} -> Split.Family(d) | (L.works(q, d, n) -> Empty)

def either_way(+q: Rate.Request, +d: B.Design, +n: Nat, x: Split.Family(d) | (L.works(q, d, n) -> Empty), +four: Last.Needs_four(q, n), w: L.works(q, d, n)) -> Empty:
  match x:
    case Inl{fam}:
      Family.family_fails(q, d, n, fam, four, w)
    case Inr{no}:
      no(w)

def rest_go(c: Covered(), +q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pos: M.Yes(Nat.is_lt(0n, n)), +all: Last.All_needed(q, d, n), w: L.works(q, d, n), +e: M.Yes(S.listed(S.left_22(), S.drawing_of(d))), +h: {Last.refuted(d) == False{} : Bool}) -> Empty:
  (+legal, more) = w
  either_way(q, d, n, c(q, d, n, want, pos, all, legal, e, h), Last.needs_four(q, d, n, Last.same_want(q, want), pos, all, e), (legal, more))

def rest_from(c: Covered()) -> Last.Rest():
  +q => +d => +n => +want => +pos => +all => w => +e => +h => rest_go(c, q, d, n, want, pos, all, w, e, h)

# Last, with Covered as the one open argument.
def last_joined(c: Covered()) -> Last.Last():
  Last.last_from(rest_from(c))
