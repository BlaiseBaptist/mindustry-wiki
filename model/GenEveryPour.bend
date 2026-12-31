import Base
import ../Objective.bend as Obj
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./GenBlocks.bend as G
import ./GenEvery.bend as E
import ./GenLaw.bend as L
import ./GenLiquids.bend as W
import ./GenPour.bend as X
import ./Machine.bend as M
import ./Ports.bend as P

# GenEvery.best_of_all for recipes whose goal is a liquid.
# Written by explore/recipe/every.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Solid(+q: W.Order) -> Data:
  E.Solid(L.recipe_of(W.request_of(q)))

def plan(+d: X.Well, +n: Nat) -> F.Plan:
  F.Plan{X.area(d), n}

# The smallest print for n copies, or that there is none.
def Row(+q: W.Order, +n: Nat) -> Type:
  (@+e:X.Well -> X.works(q, e, n) -> Empty) |
    (&d:X.Well -> X.works(q, d, n) & (@+e:X.Well -> X.works(q, e, n) -> Yes(Nat.is_le(X.area(d), X.area(e)))))

def Rows(+q: W.Order, k: Nat) -> Type:
  match k:
    case 0n:
      Unit
    case 1n++j:
      Rows(q, j) & Row(q, 1n+j)

def Under(+q: W.Order, +p: F.Plan, +k: Nat) -> Type:
  @+e:X.Well -> @+c:Nat -> Yes(Nat.is_lt(0n, c)) -> Yes(Nat.is_le(c, k)) -> X.works(q, e, c) -> F.Beats(p, plan(e, c))

def None_yet(+q: W.Order, +k: Nat) -> Type:
  @+e:X.Well -> @+c:Nat -> Yes(Nat.is_lt(0n, c)) -> Yes(Nat.is_le(c, k)) -> X.works(q, e, c) -> Empty

# The best in at most k copies.
def First(+q: W.Order, +k: Nat) -> Type:
  None_yet(q, k) | (&d:X.Well -> &n:Nat -> Yes(Nat.is_lt(0n, n)) & (X.works(q, d, n) & Under(q, plan(d, n), k)))

def Least(+q: W.Order, +d: X.Well, +n: Nat) -> Type:
  @+e:X.Well -> X.works(q, e, n) -> Yes(Nat.is_le(X.area(d), X.area(e)))

# c is at most 1 + k: at most k, or 1 + k.
def last_or(+c: Nat, +k: Nat, +le: Yes(Nat.is_le(c, 1n+k)), o: Yes(Nat.is_le(c, k)) | Yes(Nat.is_lt(k, c))) -> Yes(Nat.is_le(c, k)) | {1n+k == c : Nat}:
  match o:
    case Inl{x}:
      Inl{x}
    case Inr{gt}:
      Inr{A.le_antisym(1n+k, c, A.succ_le_of_lt(k, c, gt), le)}

def none_go(+q: W.Order, +k: Nat, few: None_yet(q, k), none: @+e:X.Well -> X.works(q, e, 1n+k) -> Empty, +e: X.Well, +c: Nat, pos: Yes(Nat.is_lt(0n, c)),
  w: X.works(q, e, c), o: Yes(Nat.is_le(c, k)) | {1n+k == c : Nat}) -> Empty:
  match o:
    case Inl{le}:
      few(e, c, pos, le, w)
    case Inr{+same}:
      none(e, (%Equal.sym(Nat, 1n+k, c, same) : X.works(q, e, _); w))

# At most k copies by the first half, 1 + k by the second.
def both_go(+q: W.Order, +k: Nat, +p: F.Plan, few: Under(q, p, k), more: @+e:X.Well -> X.works(q, e, 1n+k) -> F.Beats(p, plan(e, 1n+k)), +e: X.Well, +c: Nat,
  pos: Yes(Nat.is_lt(0n, c)), w: X.works(q, e, c), o: Yes(Nat.is_le(c, k)) | {1n+k == c : Nat}) -> F.Beats(p, plan(e, c)):
  match o:
    case Inl{le}:
      few(e, c, pos, le, w)
    case Inr{+same}:
      %same : F.Beats(p, plan(e, _))
      more(e, (%Equal.sym(Nat, 1n+k, c, same) : X.works(q, e, _); w))

def both(+q: W.Order, +k: Nat, +p: F.Plan, few: Under(q, p, k), more: @+e:X.Well -> X.works(q, e, 1n+k) -> F.Beats(p, plan(e, 1n+k))) -> Under(q, p, 1n+k):
  e => c => pos => +le => w => both_go(q, k, p, few, more, e, c, pos, w, last_or(c, k, le, A.le_or_gt(c, k)))

def pick(+q: W.Order, +k: Nat, +d: X.Well, +n: Nat, pos: Yes(Nat.is_lt(0n, n)), w: X.works(q, d, n), under: Under(q, plan(d, n), k),
  +d2: X.Well, w2: X.works(q, d2, 1n+k), least: Least(q, d2, 1n+k), o: F.Beats(plan(d, n), plan(d2, 1n+k)) | F.Beats(plan(d2, 1n+k), plan(d, n))) -> First(q, 1n+k):
  match o:
    case Inl{x}:
      Inr{(d, (n, (pos, (w, both(q, k, plan(d, n), under,
        e => v => F.beats_trans(plan(d, n), plan(d2, 1n+k), plan(e, 1n+k), x, F.bigger(X.area(d2), X.area(e), 1n+k, least(e, v))))))))}
    case Inr{y}:
      Inr{(d2, (1n+k, ({==}, (w2, both(q, k, plan(d2, 1n+k),
        e => c => pc => le => v => F.beats_trans(plan(d2, 1n+k), plan(d, n), plan(e, c), y, under(e, c, pc, le, v)),
        e => v => F.bigger(X.area(d2), X.area(e), 1n+k, least(e, v)))))))}

def join(+q: W.Order, +k: Nat, few: First(q, k), row: Row(q, 1n+k)) -> First(q, 1n+k):
  match few row:
    case Inl{none} Inl{no}:
      Inl{e => c => pos => +le => w => none_go(q, k, none, no, e, c, pos, w, last_or(c, k, le, A.le_or_gt(c, k)))}
    case Inl{none} Inr{(+d2, (w2, least))}:
      Inr{(d2, (1n+k, ({==}, (w2, both(q, k, plan(d2, 1n+k),
        e => c => pc => le => v => Empty.absurd(F.Beats(plan(d2, 1n+k), plan(e, c)), none(e, c, pc, le, v)),
        e => v => F.bigger(X.area(d2), X.area(e), 1n+k, least(e, v)))))))}
    case Inr{(+d, (+n, (pos, (w, under))))} Inl{no}:
      Inr{(d, (n, (pos, (w, both(q, k, plan(d, n), under, e => v => Empty.absurd(F.Beats(plan(d, n), plan(e, 1n+k)), no(e, v)))))))}
    case Inr{(+d, (+n, (pos, (w, under))))} Inr{(+d2, (w2, least))}:
      pick(q, k, d, n, pos, w, under, d2, w2, least, F.beats_total(plan(d, n), plan(d2, 1n+k)))

def not_zero(+c: Nat, pos: Yes(Nat.is_lt(0n, c)), +le: Yes(Nat.is_le(c, 0n))) -> Empty:
  A.lt_not_le(0n, c, pos, le)

law first:
  for k: Nat
  for +q: W.Order
  for rows: Rows(q, k)
  First(q, k)

def first(k, q, rows):
  match k:
    case 0n:
      Inl{e => c => pos => le => w => not_zero(c, pos, le)}
    case 1n++j:
      (less, row) = rows
      join(q, j, first(j, q, less), row)

# ---- Such a print covers a tile ----

def foot_pos(k: W.Pipe) -> Yes(Nat.is_lt(0n, G.size(W.foot_block(k)))):
  match k:
    case W.Conduit{}:
      {==}
    case W.Pulse{}:
      {==}
    case W.Plated{}:
      {==}
    case W.Hub{}:
      {==}
    case W.Box{}:
      {==}
    case W.Tank{}:
      {==}
    case W.Cross{}:
      {==}
    case W.Near{}:
      {==}
    case W.Far{}:
      {==}

# Pipes only make the box bigger.
def piped(ps: +List<W.Pipes>, +b: B.Bounds, h: Yes(Nat.is_lt(0n, F.area_of(b)))) -> Yes(Nat.is_lt(0n, F.area_of(W.around_all(ps, b)))):
  match ps:
    case Nil{}:
      h
    case Con{W.Laid{+k, +x, +y, rot, to}, +r}:
      E.widened(W.around_all(r, b), x, y, G.size(W.foot_block(k)), foot_pos(k))

def some_maker(d: G.Design, +q: L.Request, h: Yes(X.ports_ok(d, q))) -> Yes(Nat.is_lt(0n, L.makers(G.tiles_of(d)))):
  match d:
    case G.Design{G.Layout{w, hh, +tiles}, +ins, +outs, +grid}:
      +b = {L.bounds(tiles) : B.Bounds}
      +more = {Bool.not(B.some_outlet(outs)) &&
        (L.inlets_ok(ins, L.recipe_of(q), tiles, b) && (L.outlets_ok(outs, tiles, b) &&
        ((B.some_link(grid) || Bool.not(L.needs_power(tiles))) && (P.distinct(grid) && L.all_nodes(grid, tiles))))) : Bool}
      M.left(Nat.is_lt(0n, L.makers(tiles)), more, M.right(B.box_ok(b), Nat.is_lt(0n, L.makers(tiles)) && more, h))

def dry_covers(+q: L.Request, +d: G.Design, +k: Nat, +t: E.Solid(L.recipe_of(q)), +ok: Yes(X.legal(d, L.split(q, k)))) -> Yes(Nat.is_lt(0n, F.area_of(L.bounds(G.tiles_of(d))))):
  +s = {L.split(q, k) : L.Request}
  +r = {L.recipe_of(s) : G.Recipe}
  +known = {L.all_known(G.tiles_of(d), r) : Bool}
  +ports = {X.ports_ok(d, s) : Bool}
  +sup = {L.supplied_ok(G.kinds_of(r), 0n, L.inlets(d), s) : Bool}
  E.boxed(G.tiles_of(d), r, (%Equal.sym(G.Recipe, r, L.recipe_of(q), E.split_recipe(q, k)) : E.Solid(_); t),
    M.left(known, G.placed(d), M.left(known && G.placed(d), ports && sup, ok)),
    some_maker(d, s, M.left(ports, sup, M.right(known && G.placed(d), ports && sup, ok))))

def covers(+q: W.Order, w: X.Well, +k: Nat, +t: Solid(q), +ok: Yes(X.legal(X.dry_of(w), L.split(W.request_of(q), k)))) -> Yes(Nat.is_lt(0n, X.area(w))):
  match w:
    case X.Well{W.Wet{+d, +ps, ss}, dr}:
      piped(ps, L.bounds(G.tiles_of(d)), dry_covers(W.request_of(q), d, k, t, ok))

# ---- The best of all ----

def Found(+q: W.Order) -> Type:
  &b:X.Well -> &m:Nat -> X.Best(q, b, m)

# Beyond this many copies nothing beats n copies of d.
def bound(+d: X.Well, +n: Nat) -> Nat:
  Obj.span(X.area(d), n)

def within(+a: Nat, +n: Nat, +pa: Yes(Nat.is_lt(0n, a))) -> Yes(Nat.is_le(n, Obj.span(a, n))):
  A.le_trans(n, Nat.mul(a, n), Obj.span(a, n), A.le_mul_l(a, n, pa), Obj.bound(a, n, 0n, a, n, 0n, Obj.refl(a, n, 0n)))

def floor_go(+q: W.Order, +t: Solid(q), +d: X.Well, +n: Nat, +pn: Yes(Nat.is_lt(0n, n)), w: X.works(q, d, n), +sd: Yes(Nat.is_lt(0n, X.area(d))), +p: F.Plan,
  under: Under(q, p, bound(d, n)), +e: X.Well, +c: Nat, +pc: Yes(Nat.is_lt(0n, c)), v: X.works(q, e, c), o: Yes(Nat.is_le(c, bound(d, n))) | Yes(Nat.is_lt(bound(d, n), c))) -> F.Beats(p, plan(e, c)):
  match v o:
    case (+pl, (+ok, keeps)) Inl{le}:
      under(e, c, pc, le, (pl, (ok, keeps)))
    case (+pl, (+ok, keeps)) Inr{gt}:
      F.beats_trans(p, plan(d, n), plan(e, c), under(d, n, pn, within(X.area(d), n, sd), w),
        Obj.escape(X.area(d), n, 0n, X.area(e), c, 0n, bound(d, n), covers(q, e, Nat.sub(c, 1n), t, ok), pc, A.le_refl(bound(d, n)), Inr{gt}))

def choose(+q: W.Order, +t: Solid(q), +d: X.Well, +n: Nat, +pn: Yes(Nat.is_lt(0n, n)), w: X.works(q, d, n), +sd: Yes(Nat.is_lt(0n, X.area(d))),
  f: First(q, bound(d, n))) -> Found(q):
  match f:
    case Inl{none}:
      Empty.absurd(Found(q), none(d, n, pn, within(X.area(d), n, sd), w))
    case Inr{(+b, (+m, (pm, (wb, under))))}:
      (b, (m, (pm, (wb, e => +c => +pc => v => floor_go(q, t, d, n, pn, w, sd, plan(b, m), under, e, c, pc, v, A.le_or_gt(c, bound(d, n)))))))

# From one answer that works, d in n copies, and the smallest print for each
# number of copies up to its bound: the best print. The score of d is what the
# bound is, rounded down.
law best_of_all:
  for +q: W.Order
  for +t: Solid(q)
  for +d: X.Well
  for +n: Nat
  for +pn: Yes(Nat.is_lt(0n, n))
  for w: X.works(q, d, n)
  for rows: Rows(q, bound(d, n))
  Found(q)

def best_of_all(q, t, d, n, pn, w, rows):
  (+pl, vv) = w
  (+ok, keeps) = vv
  choose(q, t, d, n, pn, (pl, (ok, keeps)), covers(q, d, Nat.sub(n, 1n), t, ok), first(bound(d, n), q, rows))
