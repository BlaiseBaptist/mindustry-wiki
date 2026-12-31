import Base
import ./Arith.bend as A
import ./AutoCount.bend as Co
import ./AutoFire.bend as Fi
import ./AutoLand.bend as La
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoSums.bend as Su
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Timing.bend as T

# If no door of a line takes the item, every smelter is full of it.

def full_at(x: Sp.Spot, +item: M.Item) -> Data:
  match x:
    case Sp.Melt{fresh, did, out, g, +coal, +sand, made, steps, rest}:
      T.Le(10n, La.amount(item, coal, sand))
    case o:
      Unit

def Full(xs: +List<Sp.Spot>, +item: M.Item) -> Data:
  match xs:
    case Nil{}:
      Unit
    case Con{x, r}:
      M.Both(full_at(x, item), Full(r, item))

# cs are the cells from the k-th on.
def Sub(cs: +List<B.Cell>, +all: +List<B.Cell>, +k: Nat) -> Data:
  match cs:
    case Nil{}:
      Unit
    case Con{+c, r}:
      M.Both({List.get(&2, B.Cell, all, k) == Some{c} : Maybe<&2, B.Cell>}, Sub(r, all, 1n+k))

def sub_shift(cs: +List<B.Cell>, +h: B.Cell, +all: +List<B.Cell>, +k: Nat, +s: Sub(cs, all, k)) -> Sub(cs, h <> all, 1n+k):
  match cs:
    case Nil{}:
      Unit{}
    case Con{+c, +r}:
      (a, b) = s
      (a, sub_shift(r, h, all, 1n+k, b))

def sub_self(cs: +List<B.Cell>) -> Sub(cs, cs, 0n):
  match cs:
    case Nil{}:
      Unit{}
    case Con{+c, +r}:
      ({==}, sub_shift(r, c, r, 0n, sub_self(r)))

# A door into the smelter k that takes none.
def shut_oven(part: Maybe<&2, B.Part>, +dir: Game.Rot, +f: B.From, +item: M.Item, +coal: Nat, +sand: Nat, +made: Nat, +p: U32, +turn: Nat, +o: M.Yes(Pl.is_oven(part)), +no: M.No(Mo.taker(part, Some{B.Smelt{coal, sand, made, p, turn}}, dir, f, item))) -> T.Le(10n, La.amount(item, coal, sand)):
  match part:
    case Some{B.Oven{powered, gain, full, near}}:
      La.brimful(item, coal, sand, made, p, turn, no)
    case None{}:
      Empty.absurd(T.Le(10n, La.amount(item, coal, sand)), M.clash(o))
    case Some{B.Sink{}}:
      Empty.absurd(T.Le(10n, La.amount(item, coal, sand)), M.clash(o))
    case Some{B.Track{y0, y1, y2, y3, y4}}:
      Empty.absurd(T.Le(10n, La.amount(item, coal, sand)), M.clash(o))
    case Some{B.Hub{y0}}:
      Empty.absurd(T.Le(10n, La.amount(item, coal, sand)), M.clash(o))
    case Some{B.Cross{y0}}:
      Empty.absurd(T.Le(10n, La.amount(item, coal, sand)), M.clash(o))
    case Some{B.Gate{y0, y1, y2}}:
      Empty.absurd(T.Le(10n, La.amount(item, coal, sand)), M.clash(o))
    case Some{B.Span{y0, y1, y2, y3, y4}}:
      Empty.absurd(T.Le(10n, La.amount(item, coal, sand)), M.clash(o))
    case Some{B.Lifter{y0, y1, y2}}:
      Empty.absurd(T.Le(10n, La.amount(item, coal, sand)), M.clash(o))
    case Some{B.Stack{y0, y1, y2}}:
      Empty.absurd(T.Le(10n, La.amount(item, coal, sand)), M.clash(o))
    case Some{B.Fixed{}}:
      Empty.absurd(T.Le(10n, La.amount(item, coal, sand)), M.clash(o))

def full_door(e: Mo.Door, +k: Nat, +cells: +List<B.Cell>, +item: M.Item, +coal: Nat, +sand: Nat, +made: Nat, +p: U32, +turn: Nat, +get: {List.get(&2, B.Cell, cells, k) == Some{B.Smelt{coal, sand, made, p, turn}} : Maybe<&2, B.Cell>}, +pa: M.Yes(Pl.passes(Pl.Mouth{k}, e)), +no: M.No(Mo.takes(cells, item, e))) -> T.Le(10n, La.amount(item, coal, sand)):
  match e:
    case Mo.Door{None{}, +dir, +f, +part}:
      Empty.absurd(T.Le(10n, La.amount(item, coal, sand)), M.clash(pa))
    case Mo.Door{Some{+j}, +dir, +f, +part}:
      shut_oven(part, dir, f, item, coal, sand, made, p, turn, M.right(Nat.is_eq(j, k), Pl.is_oven(part), pa),
        (%get : M.No(Mo.taker(part, _, dir, f, item))
          %A.eq_of_is_eq(j, k, M.left(Nat.is_eq(j, k), Pl.is_oven(part), pa)) : M.No(Mo.taker(part, List.get(&2, B.Cell, cells, _), dir, f, item))
          no))

def full_shut(+k: Nat, +cells: +List<B.Cell>, +item: M.Item, +coal: Nat, +sand: Nat, +made: Nat, +p: U32, +turn: Nat, +get: {List.get(&2, B.Cell, cells, k) == Some{B.Smelt{coal, sand, made, p, turn}} : Maybe<&2, B.Cell>}, r: Pl.Refuses(Pl.Mouth{k}, cells, item)) -> T.Le(10n, La.amount(item, coal, sand)):
  (+e, r1) = r
  (pa, no) = r1
  full_door(e, k, cells, item, coal, sand, made, p, turn, get, pa, no)

# The spot x of the block k.
def full_spot(x: Sp.Spot, +k: Nat, +ru: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +cells: +List<B.Cell>, +item: M.Item, +es: +List<Mo.Door>, +get: {List.get(&2, B.Cell, cells, k) == Some{c} : Maybe<&2, B.Cell>}, +fit: Sp.Fit(ru, p, x, c, c0),
  +so: M.Yes(Bool.not(Pl.is_melt(Some{Pl.kind(x)})) || Pl.some(Pl.Mouth{k}, es)), +no: M.No(Mo.any(es, cells, item))) -> full_at(x, item):
  match x:
    case Sp.Melt{+fresh, +did, +out, +g, +coal, +sand, +made, +steps, +rest}:
      full_shut(k, cells, item, coal, sand, made, Sp.clock_of(c), Sp.turn_of(c),
        Equal.trans(Maybe<&2, B.Cell>, List.get(&2, B.Cell, cells, k), Some{c}, Some{B.Smelt{coal, sand, made, Sp.clock_of(c), Sp.turn_of(c)}}, get,
          Equal.cong(B.Cell, Maybe<&2, B.Cell>, z => Some{z}, c, B.Smelt{coal, sand, made, Sp.clock_of(c), Sp.turn_of(c)}, Fi.melt_cell(ru, p, c, c0, fresh, did, coal, sand, made, steps, rest, fit))),
        Pl.some_shut(es, Pl.Mouth{k}, cells, item, so, no))
    case Sp.Head{fresh, it, quick, due, h}:
      Unit{}
    case Sp.Drain{fresh, quick, side, due, s}:
      Unit{}
    case Sp.Idle{fresh}:
      Unit{}
    case Sp.Link{fresh, lit, lk, odd, had, far}:
      Unit{}
    case Sp.Tail{fresh, lit, lk, lr, lh, from}:
      Unit{}
    case Sp.Rest{}:
      Unit{}

law full_all:
  for parts: +List<B.Part>
  for xs: +List<Sp.Spot>
  for cs: +List<B.Cell>
  for os: +List<B.Cell>
  for +ru: Sp.Rule
  for +todo: +List<Nat>
  for +done: +List<Nat>
  for +k: Nat
  for +cells: +List<B.Cell>
  for +item: M.Item
  for +es: +List<Mo.Door>
  for +good: Sp.Good(parts, xs, cs, os, ru, todo, done, k)
  for +su: Sub(cs, cells, k)
  for +so: M.Yes(Pl.reaches(Pl.kinds_of(xs), k, es))
  for +no: M.No(Mo.any(es, cells, item))
  Full(xs, item)

def full_all(parts, xs, cs, os, ru, todo, done, k, cells, item, es, good, su, so, no):
  match parts xs cs os:
    case +parts Nil{} +cs +os:
      Unit{}
    case Con{+p, +ps} Con{+x, +r} Con{+c, +cr} Con{+c0, +or}:
      (g1, g2) = good
      (fit, q) = g1
      (get, su2) = su
      (full_spot(x, k, ru, p, c, c0, cells, item, es, get, fit, M.left(Bool.not(Pl.is_melt(Some{Pl.kind(x)})) || Pl.some(Pl.Mouth{k}, es), Pl.reaches(Pl.kinds_of(r), 1n+k, es), so), no),
        full_all(ps, r, cr, or, ru, todo, done, 1n+k, cells, item, es, g2, su2, M.right(Bool.not(Pl.is_melt(Some{Pl.kind(x)})) || Pl.some(Pl.Mouth{k}, es), Pl.reaches(Pl.kinds_of(r), 1n+k, es), so), no))
    case Nil{} Con{+x, +r} +cs +os:
      Empty.absurd(Full(x <> r, item), good)
    case Con{+p, +ps} Con{+x, +r} Nil{} +os:
      Empty.absurd(Full(x <> r, item), good)
    case Con{+p, +ps} Con{+x, +r} Con{+c, +cr} Nil{}:
      Empty.absurd(Full(x <> r, item), good)

law full_is:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<Sp.Spot>
  for +w: B.Work
  for +item: M.Item
  for +es: +List<Mo.Door>
  for +st: Pu.Stand(e, v, xs, w)
  for +so: M.Yes(Pl.reaches(Pl.p_kinds(S.h_p(e)), 0n, es))
  for +no: M.No(Mo.any(es, B.cells_of(w), item))
  Full(xs, item)

def full_is(e, v, xs, w, item, es, st, so, no):
  full_all(S.h_parts(e), xs, B.cells_of(w), S.h_olds(e), S.h_r(e), Pu.before(v, Se.todo_of(w)), Se.done_of(w), 0n, B.cells_of(w), item, es,
    S.b_good(e, xs, B.cells_of(w), Pu.before(v, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, v, xs, w, st)), sub_self(B.cells_of(w)),
    (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(xs), Pl.p_kinds(S.h_p(e)), S.b_kinds(e, xs, B.cells_of(w), Pu.before(v, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, v, xs, w, st))) : M.Yes(Pl.reaches(_, 0n, es))
      so), no)
