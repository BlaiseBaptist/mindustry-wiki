import Base
import ../Objective.bend as Obj
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./GenBest.bend as Best
import ./GenLaw.bend as L
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Place.bend as Pl
import ./Ports.bend as P

# The best print of a request from any answer that works, for every recipe. What
# RuleHome.best_of_all finds for silicon by a search is an argument here: the
# smallest print for each number of copies (Row), up to the bound of the answer.
#
# (That a best print can't fail to exist, without this argument: the usual proof
# needs one hypothesis twice, and Bend lets a function be used only once.)

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def plan(+d: G.Design, +n: Nat) -> F.Plan:
  F.Plan{Best.area(d), n}

# The smallest print for n copies, or that there is none.
def Row(+q: L.Request, +n: Nat) -> Type:
  (@+e:G.Design -> L.works(q, e, n) -> Empty) |
    (&d:G.Design -> L.works(q, d, n) & (@+e:G.Design -> L.works(q, e, n) -> Yes(Nat.is_le(Best.area(d), Best.area(e)))))

def Rows(+q: L.Request, k: Nat) -> Type:
  match k:
    case 0n:
      Unit
    case 1n++j:
      Rows(q, j) & Row(q, 1n+j)

def Under(+q: L.Request, +p: F.Plan, +k: Nat) -> Type:
  @+e:G.Design -> @+c:Nat -> Yes(Nat.is_lt(0n, c)) -> Yes(Nat.is_le(c, k)) -> L.works(q, e, c) -> F.Beats(p, plan(e, c))

def None_yet(+q: L.Request, +k: Nat) -> Type:
  @+e:G.Design -> @+c:Nat -> Yes(Nat.is_lt(0n, c)) -> Yes(Nat.is_le(c, k)) -> L.works(q, e, c) -> Empty

# The best in at most k copies.
def First(+q: L.Request, +k: Nat) -> Type:
  None_yet(q, k) | (&d:G.Design -> &n:Nat -> Yes(Nat.is_lt(0n, n)) & (L.works(q, d, n) & Under(q, plan(d, n), k)))

def Least(+q: L.Request, +d: G.Design, +n: Nat) -> Type:
  @+e:G.Design -> L.works(q, e, n) -> Yes(Nat.is_le(Best.area(d), Best.area(e)))

# c is at most 1 + k: at most k, or 1 + k.
def last_or(+c: Nat, +k: Nat, +le: Yes(Nat.is_le(c, 1n+k)), o: Yes(Nat.is_le(c, k)) | Yes(Nat.is_lt(k, c))) -> Yes(Nat.is_le(c, k)) | {1n+k == c : Nat}:
  match o:
    case Inl{x}:
      Inl{x}
    case Inr{gt}:
      Inr{A.le_antisym(1n+k, c, A.succ_le_of_lt(k, c, gt), le)}

def none_go(+q: L.Request, +k: Nat, few: None_yet(q, k), none: @+e:G.Design -> L.works(q, e, 1n+k) -> Empty, +e: G.Design, +c: Nat, pos: Yes(Nat.is_lt(0n, c)),
  w: L.works(q, e, c), o: Yes(Nat.is_le(c, k)) | {1n+k == c : Nat}) -> Empty:
  match o:
    case Inl{le}:
      few(e, c, pos, le, w)
    case Inr{+same}:
      none(e, (%Equal.sym(Nat, 1n+k, c, same) : L.works(q, e, _); w))

# At most k copies by the first half, 1 + k by the second.
def both_go(+q: L.Request, +k: Nat, +p: F.Plan, few: Under(q, p, k), more: @+e:G.Design -> L.works(q, e, 1n+k) -> F.Beats(p, plan(e, 1n+k)), +e: G.Design, +c: Nat,
  pos: Yes(Nat.is_lt(0n, c)), w: L.works(q, e, c), o: Yes(Nat.is_le(c, k)) | {1n+k == c : Nat}) -> F.Beats(p, plan(e, c)):
  match o:
    case Inl{le}:
      few(e, c, pos, le, w)
    case Inr{+same}:
      %same : F.Beats(p, plan(e, _))
      more(e, (%Equal.sym(Nat, 1n+k, c, same) : L.works(q, e, _); w))

def both(+q: L.Request, +k: Nat, +p: F.Plan, few: Under(q, p, k), more: @+e:G.Design -> L.works(q, e, 1n+k) -> F.Beats(p, plan(e, 1n+k))) -> Under(q, p, 1n+k):
  e => c => pos => +le => w => both_go(q, k, p, few, more, e, c, pos, w, last_or(c, k, le, A.le_or_gt(c, k)))

def pick(+q: L.Request, +k: Nat, +d: G.Design, +n: Nat, pos: Yes(Nat.is_lt(0n, n)), w: L.works(q, d, n), under: Under(q, plan(d, n), k),
  +d2: G.Design, w2: L.works(q, d2, 1n+k), least: Least(q, d2, 1n+k), o: F.Beats(plan(d, n), plan(d2, 1n+k)) | F.Beats(plan(d2, 1n+k), plan(d, n))) -> First(q, 1n+k):
  match o:
    case Inl{x}:
      Inr{(d, (n, (pos, (w, both(q, k, plan(d, n), under,
        e => v => F.beats_trans(plan(d, n), plan(d2, 1n+k), plan(e, 1n+k), x, F.bigger(Best.area(d2), Best.area(e), 1n+k, least(e, v))))))))}
    case Inr{y}:
      Inr{(d2, (1n+k, ({==}, (w2, both(q, k, plan(d2, 1n+k),
        e => c => pc => le => v => F.beats_trans(plan(d2, 1n+k), plan(d, n), plan(e, c), y, under(e, c, pc, le, v)),
        e => v => F.bigger(Best.area(d2), Best.area(e), 1n+k, least(e, v)))))))}

def join(+q: L.Request, +k: Nat, few: First(q, k), row: Row(q, 1n+k)) -> First(q, 1n+k):
  match few row:
    case Inl{none} Inl{no}:
      Inl{e => c => pos => +le => w => none_go(q, k, none, no, e, c, pos, w, last_or(c, k, le, A.le_or_gt(c, k)))}
    case Inl{none} Inr{(+d2, (w2, least))}:
      Inr{(d2, (1n+k, ({==}, (w2, both(q, k, plan(d2, 1n+k),
        e => c => pc => le => v => Empty.absurd(F.Beats(plan(d2, 1n+k), plan(e, c)), none(e, c, pc, le, v)),
        e => v => F.bigger(Best.area(d2), Best.area(e), 1n+k, least(e, v)))))))}
    case Inr{(+d, (+n, (pos, (w, under))))} Inl{no}:
      Inr{(d, (n, (pos, (w, both(q, k, plan(d, n), under, e => v => Empty.absurd(F.Beats(plan(d, n), plan(e, 1n+k)), no(e, v)))))))}
    case Inr{(+d, (+n, (pos, (w, under))))} Inr{(+d2, (w2, least))}:
      pick(q, k, d, n, pos, w, under, d2, w2, least, F.beats_total(plan(d, n), plan(d2, 1n+k)))

def not_zero(+c: Nat, pos: Yes(Nat.is_lt(0n, c)), +le: Yes(Nat.is_le(c, 0n))) -> Empty:
  A.lt_not_le(0n, c, pos, le)

law first:
  for k: Nat
  for +q: L.Request
  for rows: Rows(q, k)
  First(q, k)

def first(k, q, rows):
  match k:
    case 0n:
      Inl{e => c => pos => le => w => not_zero(c, pos, le)}
    case 1n++j:
      (less, row) = rows
      join(q, j, first(j, q, less), row)

# ---- A legal print covers a tile ----

# No maker of the recipe has size 0. For a recipe with numbers it is {==}.
def thick(ks: +List<G.Maker>) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{k, r}:
      Nat.is_lt(0n, G.maker_size(k)) && thick(r)

def Solid(+r: G.Recipe) -> Data:
  Yes(thick(G.makers_of(r)))

def same_size(k: G.Maker, m: G.Maker, h: Yes(L.same_maker(k, m))) -> {G.maker_size(k) == G.maker_size(m) : Nat}:
  match k m:
    case G.Maker{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7, +a8, +a9, +a10, +a11} G.Maker{+b0, +b1, +b2, +b3, +b4, +b5, +b6, +b7, +b8, +b9, +b10, +b11}:
      +tail = {(Nat.is_eq(a2, b2) && (Bool.not(Bool.xor(a3, b3)) && (Nat.is_eq(a4, b4) &&
        (U32.is_eq(a5, b5) && (U32.is_eq(a6, b6) && (Nat.is_eq(a7, b7) && (Nat.is_eq(a8, b8) && (L.same_nats(a9, b9) &&
          (Nat.is_eq(a10, b10) && Nat.is_eq(a11, b11)))))))))) : Bool}
      A.eq_of_is_eq(a1, b1, M.left(Nat.is_eq(a1, b1), tail, M.right(Nat.is_eq(a0, b0), Nat.is_eq(a1, b1) && tail, h)))

def listed_go(b: Bool, +k: G.Maker, +m: G.Maker, +rest: Bool, +e: {L.same_maker(k, m) == b : Bool}, more: Yes(rest) -> Yes(Nat.is_lt(0n, G.maker_size(k))),
  first: Yes(Nat.is_lt(0n, G.maker_size(m))), h: Yes(b || rest)) -> Yes(Nat.is_lt(0n, G.maker_size(k))):
  match b:
    case True{}:
      %Equal.sym(Nat, G.maker_size(k), G.maker_size(m), same_size(k, m, e)) : Yes(Nat.is_lt(0n, _))
      first
    case False{}:
      more(h)

def listed(ks: +List<G.Maker>, +k: G.Maker, +t: Yes(thick(ks)), h: Yes(L.one_of(ks, k))) -> Yes(Nat.is_lt(0n, G.maker_size(k))):
  match ks:
    case Nil{}:
      Empty.absurd(Yes(Nat.is_lt(0n, G.maker_size(k))), A.false_true(h))
    case Con{+m, +rest}:
      listed_go(L.same_maker(k, m), k, m, L.one_of(rest, k), {==}, x => listed(rest, k, M.right(Nat.is_lt(0n, G.maker_size(m)), thick(rest), t), x),
        M.left(Nat.is_lt(0n, G.maker_size(m)), thick(rest), t), h)

def block_pos(+b: G.Block, +r: G.Recipe, +t: Solid(r), h: Yes(L.known(b, r))) -> Yes(Nat.is_lt(0n, G.size(b))):
  match b:
    case G.Factory{+k}:
      listed(G.makers_of(r), k, t, h)
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Conveyor{}:
      {==}
    case G.Titanium{}:
      {==}
    case G.Armored{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Junction{}:
      {==}
    case G.Bridge{}:
      {==}
    case G.Phase{}:
      {==}
    case G.Sorter{}:
      {==}
    case G.Inverted{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Overflow{}:
      {==}
    case G.Underflow{}:
      {==}
    case G.Unloader{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

# A box with a block of size s at x, y is wider than nothing.
def wide(+lo: Nat, +hi: Nat, +x: Nat, +s: Nat, +pos: Yes(Nat.is_lt(0n, s)), +a: Yes(Nat.is_le(lo, x)), +b: Yes(Nat.is_le(Nat.add(x, s), hi))) -> Yes(Nat.is_lt(0n, Nat.sub(hi, lo))):
  +lt = {A.le_lt_trans(lo, x, Nat.add(x, s), a, (%A.add_comm(s, x) : Yes(Nat.is_lt(x, _)); Obj.lt_add_pos(s, x, pos))) : Yes(Nat.is_lt(lo, Nat.add(x, s)))}
  A.lt_of_succ_le(0n, Nat.sub(hi, lo), Pl.sub_pos(hi, lo, A.lt_le_trans(lo, Nat.add(x, s), hi, lt, b)))

def widened(b: B.Bounds, +x: Nat, +y: Nat, +s: Nat, +pos: Yes(Nat.is_lt(0n, s))) -> Yes(Nat.is_lt(0n, F.area_of(B.widen(b, x, y, s)))):
  match b:
    case B.Bounds{+l, +d, +r, +u}:
      +w = {Nat.sub(Nat.max(r, Nat.add(x, s)), Nat.min(l, x)) : Nat}
      +h = {Nat.sub(Nat.max(u, Nat.add(y, s)), Nat.min(d, y)) : Nat}
      A.mul_pos(w, h, wide(Nat.min(l, x), Nat.max(r, Nat.add(x, s)), x, s, pos, Pl.min_le_r(l, x), Pl.max_ge_r(r, Nat.add(x, s))),
        wide(Nat.min(d, y), Nat.max(u, Nat.add(y, s)), y, s, pos, Pl.min_le_r(d, y), Pl.max_ge_r(u, Nat.add(y, s))))

def alone(+x: Nat, +y: Nat, +s: Nat, +pos: Yes(Nat.is_lt(0n, s))) -> Yes(Nat.is_lt(0n, F.area_of(B.Bounds{x, y, Nat.add(x, s), Nat.add(y, s)}))):
  A.mul_pos(Nat.sub(Nat.add(x, s), x), Nat.sub(Nat.add(y, s), y), wide(x, Nat.add(x, s), x, s, pos, A.le_refl(x), A.le_refl(Nat.add(x, s))),
    wide(y, Nat.add(y, s), y, s, pos, A.le_refl(y), A.le_refl(Nat.add(y, s))))

def boxed(ts: +List<G.Tile>, +r: G.Recipe, +t: Solid(r), k: Yes(L.all_known(ts, r)), some: Yes(Nat.is_lt(0n, L.makers(ts)))) -> Yes(Nat.is_lt(0n, F.area_of(L.bounds(ts)))):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(Nat.is_lt(0n, F.area_of(L.bounds(Nil{})))), A.false_true(some))
    case Con{G.Tile{+b, +x, +y, rot, +item, to, links}, Nil{}}:
      alone(x, y, G.size(b), block_pos(b, r, t, M.left(L.known(b, r), L.set_ok(item, r), M.left(L.known(b, r) && L.set_ok(item, r), True{}, k))))
    case Con{G.Tile{+b, +x, +y, rot, +item, to, links}, Con{+u, +rest}}:
      widened(L.bounds(u <> rest), x, y, G.size(b),
        block_pos(b, r, t, M.left(L.known(b, r), L.set_ok(item, r), M.left(L.known(b, r) && L.set_ok(item, r), L.all_known(u <> rest, r), k))))

def some_maker(d: G.Design, +q: L.Request, h: Yes(L.ports_ok(d, q))) -> Yes(Nat.is_lt(0n, L.makers(G.tiles_of(d)))):
  match d:
    case G.Design{G.Layout{w, hh, +tiles}, +ins, +outs, +grid}:
      +b = {L.bounds(tiles) : B.Bounds}
      +more = {B.some_outlet(outs) &&
        (L.inlets_ok(ins, L.recipe_of(q), tiles, b) && (L.outlets_ok(outs, tiles, b) &&
        ((B.some_link(grid) || Bool.not(L.needs_power(tiles))) && (P.distinct(grid) && L.all_nodes(grid, tiles))))) : Bool}
      M.left(Nat.is_lt(0n, L.makers(tiles)), more, M.right(B.box_ok(b), Nat.is_lt(0n, L.makers(tiles)) && more, h))

def split_recipe(q: L.Request, +k: Nat) -> {L.recipe_of(L.split(q, k)) == L.recipe_of(q) : G.Recipe}:
  match q:
    case L.Request{r, w, bs}:
      {==}

law covers:
  for +q: L.Request
  for +d: G.Design
  for +k: Nat
  for +t: Solid(L.recipe_of(q))
  for +ok: Yes(L.legal(d, L.split(q, k)))
  Yes(Nat.is_lt(0n, Best.area(d)))

def covers(q, d, k, t, ok):
  +s = {L.split(q, k) : L.Request}
  +r = {L.recipe_of(s) : G.Recipe}
  +known = {L.all_known(G.tiles_of(d), r) : Bool}
  +ports = {L.ports_ok(d, s) : Bool}
  +sup = {L.supplied_ok(G.kinds_of(r), 0n, L.inlets(d), s) : Bool}
  boxed(G.tiles_of(d), r, (%Equal.sym(G.Recipe, r, L.recipe_of(q), split_recipe(q, k)) : Solid(_); t),
    M.left(known, G.placed(d), M.left(known && G.placed(d), ports && sup, ok)),
    some_maker(d, s, M.left(ports, sup, M.right(known && G.placed(d), ports && sup, ok))))

# ---- The best of all ----

def Found(+q: L.Request) -> Type:
  &b:G.Design -> &m:Nat -> Best.Best(q, b, m)

# Beyond this many copies nothing beats n copies of d.
def bound(+d: G.Design, +n: Nat) -> Nat:
  Obj.span(Best.area(d), n)

def within(+a: Nat, +n: Nat, +pa: Yes(Nat.is_lt(0n, a))) -> Yes(Nat.is_le(n, Obj.span(a, n))):
  A.le_trans(n, Nat.mul(a, n), Obj.span(a, n), A.le_mul_l(a, n, pa), Obj.bound(a, n, 0n, a, n, 0n, Obj.refl(a, n, 0n)))

def floor_go(+q: L.Request, +t: Solid(L.recipe_of(q)), +d: G.Design, +n: Nat, +pn: Yes(Nat.is_lt(0n, n)), w: L.works(q, d, n), +sd: Yes(Nat.is_lt(0n, Best.area(d))), +p: F.Plan,
  under: Under(q, p, bound(d, n)), +e: G.Design, +c: Nat, +pc: Yes(Nat.is_lt(0n, c)), v: L.works(q, e, c), o: Yes(Nat.is_le(c, bound(d, n))) | Yes(Nat.is_lt(bound(d, n), c))) -> F.Beats(p, plan(e, c)):
  match v o:
    case (+ok, keeps) Inl{le}:
      under(e, c, pc, le, (ok, keeps))
    case (+ok, keeps) Inr{gt}:
      F.beats_trans(p, plan(d, n), plan(e, c), under(d, n, pn, within(Best.area(d), n, sd), w),
        Obj.escape(Best.area(d), n, 0n, Best.area(e), c, 0n, bound(d, n), covers(q, e, Nat.sub(c, 1n), t, ok), pc, A.le_refl(bound(d, n)), Inr{gt}))

def choose(+q: L.Request, +t: Solid(L.recipe_of(q)), +d: G.Design, +n: Nat, +pn: Yes(Nat.is_lt(0n, n)), w: L.works(q, d, n), +sd: Yes(Nat.is_lt(0n, Best.area(d))),
  f: First(q, bound(d, n))) -> Found(q):
  match f:
    case Inl{none}:
      Empty.absurd(Found(q), none(d, n, pn, within(Best.area(d), n, sd), w))
    case Inr{(+b, (+m, (pm, (wb, under))))}:
      (b, (m, (pm, (wb, e => +c => +pc => v => floor_go(q, t, d, n, pn, w, sd, plan(b, m), under, e, c, pc, v, A.le_or_gt(c, bound(d, n)))))))

# From one answer that works, d in n copies, and the smallest print for each
# number of copies up to its bound: the best print. The score of d is what the
# bound is, rounded down.
law best_of_all:
  for +q: L.Request
  for +t: Solid(L.recipe_of(q))
  for +d: G.Design
  for +n: Nat
  for +pn: Yes(Nat.is_lt(0n, n))
  for w: L.works(q, d, n)
  for rows: Rows(q, bound(d, n))
  Found(q)

def best_of_all(q, t, d, n, pn, w, rows):
  (+ok, keeps) = w
  choose(q, t, d, n, pn, (ok, keeps), covers(q, d, Nat.sub(n, 1n), t, ok), first(bound(d, n), q, rows))
