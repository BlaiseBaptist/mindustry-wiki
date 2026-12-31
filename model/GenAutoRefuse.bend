import Base
import ./Arith.bend as A
import ./GenAutoDoor.bend as D
import ./GenAutoSpot.bend as Sp
import ./GenBlocks.bend as G
import ./GenMoves.bend as Mo
import ./Machine.bend as M
import ./Timing.bend as T

# If no door takes the item, the doors a print asks for don't either. And a line's credit under its limit.

def under_low(a: Sp.Caps, +item: Nat, +h: Nat, +g: Nat, +le: T.Le(g, h), +u: Sp.Under(a, item, h)) -> Sp.Under(a, item, g):
  match a:
    case Sp.Free{}:
      Unit{}
    case Sp.Tied{+most}:
      A.le_trans(g, h, G.nth0(most, item), le, u)

def under_none(+a: Sp.Caps, +item: Nat, +h: Nat, +u: Sp.Under(a, item, h)) -> Sp.Under(a, item, 0n):
  under_low(a, item, h, 0n, A.zero_le(h), u)

def every_in(+q: D.Test, es: +List<Mo.Door>, +e: Mo.Door, +h: M.Yes(D.every(q, es)), i: Mo.In(e, es)) -> M.Yes(D.passes(q, e)):
  match es:
    case Nil{}:
      Empty.absurd(M.Yes(D.passes(q, e)), i)
    case Con{+x, +r}:
      match i:
        case Inl{y}:
          %y : M.Yes(D.passes(q, _))
          M.left(D.passes(q, x), D.every(q, r), h)
        case Inr{j}:
          every_in(q, r, e, M.right(D.passes(q, x), D.every(q, r), h), j)

def or_no_l(a: Bool, b: Bool, h: M.No(a || b)) -> M.No(a):
  match a b:
    case True{} y:
      Empty.absurd(M.No(True{}), A.true_false(h))
    case False{} y:
      {==}

def or_no_r(a: Bool, +b: Bool, h: M.No(a || b)) -> M.No(b):
  match a:
    case True{}:
      Empty.absurd(M.No(b), A.true_false(h))
    case False{}:
      h

# If nothing in the list takes the item, an end that passes doesn't.
def Refuses(+q: D.Test, +cells: +List<G.Cell>, +item: Nat) -> Data:
  Sigma<&2, &2, Mo.Door, +e => M.Both(M.Yes(D.passes(q, e)), M.No(Mo.takes(cells, item, e)))>

def some_go(b: Bool, +q: D.Test, +x: Mo.Door, +cells: +List<G.Cell>, +item: Nat, -More: Bool, +is0: {D.passes(q, x) == b : Bool}, +no: M.No(Mo.takes(cells, item, x)), +h: M.Yes(b || More), next: M.Yes(More) -> Refuses(q, cells, item)) -> Refuses(q, cells, item):
  match b:
    case True{}:
      (x, (is0, no))
    case False{}:
      next(h)

law some_shut:
  for es: +List<Mo.Door>
  for +q: D.Test
  for +cells: +List<G.Cell>
  for +item: Nat
  for +h: M.Yes(D.some(q, es))
  for +no: M.No(Mo.any(es, cells, item))
  Refuses(q, cells, item)

def some_shut(es, q, cells, item, h, no):
  match es:
    case Nil{}:
      Empty.absurd(Refuses(q, cells, item), M.clash(h))
    case Con{+x, +r}:
      some_go(D.passes(q, x), q, x, cells, item, D.some(q, r), {==}, or_no_l(Mo.takes(cells, item, x), Mo.any(r, cells, item), no), h,
        m => some_shut(r, q, cells, item, m, or_no_r(Mo.takes(cells, item, x), Mo.any(r, cells, item), no)))
