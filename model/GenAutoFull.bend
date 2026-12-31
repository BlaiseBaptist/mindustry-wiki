import Base
import ./Arith.bend as A
import ./GenAutoShut.bend as Sh
import ./GenAutoDoor.bend as D
import ./GenAutoCert.bend as C
import ./GenAutoInv.bend as In
import ./GenAutoFire.bend as Fi
import ./GenAutoLand.bend as La
import ./GenAutoPut.bend as Pu
import ./GenAutoSpot.bend as Sp
import ./GenAutoState.bend as S
import ./GenAutoStep.bend as Se
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./Timing.bend as T

# If no door of a line takes the item, every smelter is full of it.

def full_at(x: C.Spot, +mk: G.Maker, +item: Nat) -> Data:
  match x:
    case C.Make{fresh, did, out, g, +held, steps, rest}:
      T.Le(G.cap_of(mk), G.nth0(held, item))
    case o:
      Unit

def Full(xs: +List<C.Spot>, +mk: G.Maker, +item: Nat) -> Data:
  match xs:
    case Nil{}:
      Unit
    case Con{x, r}:
      M.Both(full_at(x, mk, item), Full(r, mk, item))

# cs are the cells from the k-th on.
def Sub(cs: +List<G.Cell>, +all: +List<G.Cell>, +k: Nat) -> Data:
  match cs:
    case Nil{}:
      Unit
    case Con{+c, r}:
      M.Both({List.get(&2, G.Cell, all, k) == Some{c} : Maybe<&2, G.Cell>}, Sub(r, all, 1n+k))

def sub_shift(cs: +List<G.Cell>, +h: G.Cell, +all: +List<G.Cell>, +k: Nat, +s: Sub(cs, all, k)) -> Sub(cs, h <> all, 1n+k):
  match cs:
    case Nil{}:
      Unit{}
    case Con{+c, +r}:
      (a, b) = s
      (a, sub_shift(r, h, all, 1n+k, b))

def sub_self(cs: +List<G.Cell>) -> Sub(cs, cs, 0n):
  match cs:
    case Nil{}:
      Unit{}
    case Con{+c, +r}:
      ({==}, sub_shift(r, c, r, 0n, sub_self(r)))

# A door into the smelter k that takes none.
def shut_oven(part: Maybe<&2, G.Part>, +mk: G.Maker, +dir: Game.Rot, +f: B.From, +item: Nat, +use: M.Yes(G.needed(G.nth0(G.needs_of(mk), item))), +held: +List<Nat>, +p: U32, +turn: Nat, +o: M.Yes(D.is_oven(part)), +no: M.No(Mo.taker(part, Some{G.Craft{mk, held, p, turn}}, dir, f, item))) -> T.Le(G.cap_of(mk), G.nth0(held, item)):
  match part:
    case Some{G.Oven{powered, gainl, gain, full, near}}:
      La.brimful(item, mk, held, p, turn, use, no)
    case None{}:
      Empty.absurd(T.Le(G.cap_of(mk), G.nth0(held, item)), M.clash(o))
    case Some{G.Sink{+goal}}:
      Empty.absurd(T.Le(G.cap_of(mk), G.nth0(held, item)), M.clash(o))
    case Some{G.Track{y0, y1, y2, y3, y4}}:
      Empty.absurd(T.Le(G.cap_of(mk), G.nth0(held, item)), M.clash(o))
    case Some{G.Hub{y0}}:
      Empty.absurd(T.Le(G.cap_of(mk), G.nth0(held, item)), M.clash(o))
    case Some{G.Cross{y0}}:
      Empty.absurd(T.Le(G.cap_of(mk), G.nth0(held, item)), M.clash(o))
    case Some{G.Gate{y0, y1, y2}}:
      Empty.absurd(T.Le(G.cap_of(mk), G.nth0(held, item)), M.clash(o))
    case Some{G.Span{y0, y1, y2, y3, y4}}:
      Empty.absurd(T.Le(G.cap_of(mk), G.nth0(held, item)), M.clash(o))
    case Some{G.Lifter{y0, y1k, y1g, y1, y2}}:
      Empty.absurd(T.Le(G.cap_of(mk), G.nth0(held, item)), M.clash(o))
    case Some{G.Stack{y0, y1, y2}}:
      Empty.absurd(T.Le(G.cap_of(mk), G.nth0(held, item)), M.clash(o))
    case Some{G.Fixed{}}:
      Empty.absurd(T.Le(G.cap_of(mk), G.nth0(held, item)), M.clash(o))

def full_door(e: Mo.Door, +mk: G.Maker, +k: Nat, +cells: +List<G.Cell>, +item: Nat, +use: M.Yes(G.needed(G.nth0(G.needs_of(mk), item))), +held: +List<Nat>, +p: U32, +turn: Nat, +get: {List.get(&2, G.Cell, cells, k) == Some{G.Craft{mk, held, p, turn}} : Maybe<&2, G.Cell>}, +pa: M.Yes(D.passes(D.Mouth{k}, e)), +no: M.No(Mo.takes(cells, item, e))) -> T.Le(G.cap_of(mk), G.nth0(held, item)):
  match e:
    case Mo.Door{None{}, +dir, +f, +part}:
      Empty.absurd(T.Le(G.cap_of(mk), G.nth0(held, item)), M.clash(pa))
    case Mo.Door{Some{+j}, +dir, +f, +part}:
      shut_oven(part, mk, dir, f, item, use, held, p, turn, M.right(Nat.is_eq(j, k), D.is_oven(part), pa),
        (%get : M.No(Mo.taker(part, _, dir, f, item))
          %A.eq_of_is_eq(j, k, M.left(Nat.is_eq(j, k), D.is_oven(part), pa)) : M.No(Mo.taker(part, List.get(&2, G.Cell, cells, _), dir, f, item))
          no))

def full_shut(+k: Nat, +mk: G.Maker, +cells: +List<G.Cell>, +item: Nat, +use: M.Yes(G.needed(G.nth0(G.needs_of(mk), item))), +held: +List<Nat>, +p: U32, +turn: Nat, +get: {List.get(&2, G.Cell, cells, k) == Some{G.Craft{mk, held, p, turn}} : Maybe<&2, G.Cell>}, r: Sh.Refuses(D.Mouth{k}, cells, item)) -> T.Le(G.cap_of(mk), G.nth0(held, item)):
  (+e, r1) = r
  (pa, no) = r1
  full_door(e, mk, k, cells, item, use, held, p, turn, get, pa, no)

# The spot x of the block k.
def full_spot(x: C.Spot, +k: Nat, +ru: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +cells: +List<G.Cell>, +item: Nat, +use: M.Yes(G.needed(G.nth0(G.needs_of(Sp.r_mk(ru)), item))), +es: +List<Mo.Door>, +get: {List.get(&2, G.Cell, cells, k) == Some{c} : Maybe<&2, G.Cell>}, +fit: Sp.Fit(ru, p, x, c, c0),
  +so: M.Yes(Bool.not(D.is_make(Some{In.kind(x)})) || D.some(D.Mouth{k}, es)), +no: M.No(Mo.any(es, cells, item))) -> full_at(x, Sp.r_mk(ru), item):
  match x:
    case C.Make{+fresh, +did, +out, +g, +held, +steps, +rest}:
      full_shut(k, Sp.r_mk(ru), cells, item, use, held, Sp.clock_of(c), Sp.turn_of(c),
        Equal.trans(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cells, k), Some{c}, Some{G.Craft{Sp.r_mk(ru), held, Sp.clock_of(c), Sp.turn_of(c)}}, get,
          Equal.cong(G.Cell, Maybe<&2, G.Cell>, z => Some{z}, c, G.Craft{Sp.r_mk(ru), held, Sp.clock_of(c), Sp.turn_of(c)}, Fi.melt_cell(ru, p, c, c0, fresh, did, held, steps, rest, fit))),
        Sh.some_shut(es, D.Mouth{k}, cells, item, so, no))
    case C.Head{fresh, it, quick, due, h}:
      Unit{}
    case C.Drain{fresh, quick, side, due, s}:
      Unit{}
    case C.Idle{fresh}:
      Unit{}
    case C.Link{fresh, lit, lk, odd, had, far}:
      Unit{}
    case C.Tail{fresh, lit, lk, lr, lh, from, froms}:
      Unit{}
    case C.Rest{}:
      Unit{}

law full_all:
  for parts: +List<G.Part>
  for xs: +List<C.Spot>
  for cs: +List<G.Cell>
  for os: +List<G.Cell>
  for +ru: Sp.Rule
  for +todo: +List<Nat>
  for +done: +List<Nat>
  for +k: Nat
  for +cells: +List<G.Cell>
  for +item: Nat
  for +use: M.Yes(G.needed(G.nth0(G.needs_of(Sp.r_mk(ru)), item)))
  for +es: +List<Mo.Door>
  for +good: Sp.Good(parts, xs, cs, os, ru, use, todo, done, k)
  for +su: Sub(cs, cells, k)
  for +so: M.Yes(D.reaches(In.kinds_of(xs), k, es))
  for +no: M.No(Mo.any(es, cells, item))
  Full(xs, Sp.r_mk(ru), item)

def full_all(parts, xs, cs, os, ru, todo, done, k, cells, item, use, es, good, su, so, no):
  match parts xs cs os:
    case +parts Nil{} +cs +os:
      Unit{}
    case Con{+p, +ps} Con{+x, +r} Con{+c, +cr} Con{+c0, +or}:
      (g1, g2) = good
      (fit, q) = g1
      (get, su2) = su
      (full_spot(x, k, ru, p, c, c0, cells, item, use, es, get, fit, M.left(Bool.not(D.is_make(Some{In.kind(x)})) || D.some(D.Mouth{k}, es), D.reaches(In.kinds_of(r), 1n+k, es), so), no),
        full_all(ps, r, cr, or, ru, todo, done, 1n+k, cells, item, use, es, g2, su2, M.right(Bool.not(D.is_make(Some{In.kind(x)})) || D.some(D.Mouth{k}, es), D.reaches(In.kinds_of(r), 1n+k, es), so), no))
    case Nil{} Con{+x, +r} +cs +os:
      Empty.absurd(Full(x <> r, Sp.r_mk(ru), item), good)
    case Con{+p, +ps} Con{+x, +r} Nil{} +os:
      Empty.absurd(Full(x <> r, Sp.r_mk(ru), item), good)
    case Con{+p, +ps} Con{+x, +r} Con{+c, +cr} Nil{}:
      Empty.absurd(Full(x <> r, Sp.r_mk(ru), item), good)

law full_is:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<C.Spot>
  for +w: G.Work
  for +item: Nat
  for +use: M.Yes(G.needed(G.nth0(G.needs_of(Sp.r_mk(S.h_r(e))), item)))
  for +es: +List<Mo.Door>
  for +st: Pu.Stand(e, v, xs, w)
  for +so: M.Yes(D.reaches(S.p_kinds(S.h_p(e)), 0n, es))
  for +no: M.No(Mo.any(es, G.cells_of(w), item))
  Full(xs, Sp.r_mk(S.h_r(e)), item)

def full_is(e, v, xs, w, item, use, es, st, so, no):
  full_all(S.h_parts(e), xs, G.cells_of(w), S.h_olds(e), S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), 0n, G.cells_of(w), item, use, es,
    S.b_good(e, xs, G.cells_of(w), Pu.before(v, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, v, xs, w, st)), sub_self(G.cells_of(w)),
    (%Equal.sym(+List<C.Spot>, In.kinds_of(xs), S.p_kinds(S.h_p(e)), S.b_kinds(e, xs, G.cells_of(w), Pu.before(v, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, v, xs, w, st))) : M.Yes(D.reaches(_, 0n, es))
      so), no)
