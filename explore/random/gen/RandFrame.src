import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./RandRefs.bend as F
import ./RandSide.bend as S

# One part (side) of a print, and all that stands around its blocks while one of them is updated.
# parts:  the blocks of the whole print
# mine:   the role of each place when only this part is there; away: when only the other is
# outs:   for each place what is drawn there (RandBlocks.Live.draws)
# others: the cells of the other part (or none)
# done, todo, sold, wrong, lost: what the work holds besides what this part's update does
type Frame is Data:
  Frame{side: Bool, own: +List<Bool>, parts: +List<G.Part>, mine: +List<S.Role>, away: +List<S.Role>, outs: +List<+List<Nat>>, others: +List<G.Cell>,
    done: +List<Nat>, todo: +List<Nat>, sold: Nat, wrong: Bool, lost: Bool}

def side(c: Frame) -> Bool:
  match c:
    case Frame{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      a0

def own(c: Frame) -> +List<Bool>:
  match c:
    case Frame{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      a1

def parts(c: Frame) -> +List<G.Part>:
  match c:
    case Frame{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      a2

def mine(c: Frame) -> +List<S.Role>:
  match c:
    case Frame{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      a3

def away(c: Frame) -> +List<S.Role>:
  match c:
    case Frame{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      a4

def outs(c: Frame) -> +List<+List<Nat>>:
  match c:
    case Frame{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      a5

def others(c: Frame) -> +List<G.Cell>:
  match c:
    case Frame{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      a6

def done(c: Frame) -> +List<Nat>:
  match c:
    case Frame{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      a7

def todo(c: Frame) -> +List<Nat>:
  match c:
    case Frame{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      a8

def sold(c: Frame) -> Nat:
  match c:
    case Frame{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      a9

def wrong(c: Frame) -> Bool:
  match c:
    case Frame{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      a10

def lost(c: Frame) -> Bool:
  match c:
    case Frame{a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      a11

def todo_of(w: G.Work) -> +List<Nat>:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      todo

def sold_of(w: G.Work) -> Nat:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      sold

def wrong_of(w: G.Work) -> Bool:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      wrong

def lost_of(w: G.Work) -> Bool:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      lost

def in_part(+c: Frame, i: Nat) -> Bool:
  S.on(side(c), own(c), i)

# The whole work in which a block of this part is updated, from the work w of the part alone.
def whole(+c: Frame, +w: G.Work) -> G.Work:
  G.Work{S.glue(side(c), G.cells_of(w), own(c), others(c)), done(c), List.append(&2, Nat, todo(c), todo_of(w)), Nat.add(sold_of(w), sold(c)),
    wrong_of(w) || wrong(c), lost_of(w) || lost(c)}

# ---- What a part may point at ----

# A block of this part, or one that never takes this item.
def ref(+c: Frame, +k: Nat, item: Nat) -> Bool:
  in_part(c, k) || F.refuses(List.get(&2, G.Part, parts(c), k), S.kind_at(away(c), k), item)

def refm(+c: Frame, m: Maybe<&2, Nat>, item: Nat) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{k}:
      ref(c, k, item)

# The same for every item.
def free(+c: Frame, +k: Nat) -> Bool:
  in_part(c, k) || F.deaf(List.get(&2, G.Part, parts(c), k), S.kind_at(away(c), k))

def freem(+c: Frame, m: Maybe<&2, Nat>) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{k}:
      free(c, k)

def free4(+c: Frame, f: B.Four) -> Bool:
  match f:
    case B.Four{e, n, w, s}:
      freem(c, e) && (freem(c, n) && (freem(c, w) && freem(c, s)))

def heard(near: +List<B.Way>, +c: Frame, +item: Nat) -> Bool:
  match near:
    case Nil{}:
      True{}
    case Con{B.Way{to, dir}, r}:
      ref(c, to, item) && heard(r, c, item)

def frees(near: +List<B.Way>, +c: Frame) -> Bool:
  match near:
    case Nil{}:
      True{}
    case Con{B.Way{to, dir}, r}:
      free(c, to) && frees(r, c)

def freew(+c: Frame, w: Maybe<&2, B.Way>) -> Bool:
  match w:
    case None{}:
      True{}
    case Some{B.Way{k, d}}:
      free(c, k)

# Everything that can be drawn, and everything the maker doesn't need: that is what it hands out.
def all_heard(items: +List<Nat>, +near: +List<B.Way>, +c: Frame) -> Bool:
  match items:
    case Nil{}:
      True{}
    case Con{i, r}:
      heard(near, c, i) && all_heard(r, near, c)

def spare_heard(needs: +List<Nat>, +k: Nat, +near: +List<B.Way>, +c: Frame) -> Bool:
  match needs:
    case Nil{}:
      True{}
    case Con{0n, r}:
      heard(near, c, k) && spare_heard(r, 1n+k, near, c)
    case Con{1n+n, r}:
      spare_heard(r, 1n+k, near, c)

def maker_shut(outs: +List<Nat>, +k: G.Maker, +near: +List<B.Way>, +c: Frame) -> Bool:
  match outs:
    case Nil{}:
      heard(near, c, G.makes_of(k))
    case Con{x, r}:
      all_heard(x <> r, near, c) && spare_heard(G.needs_of(k), 0n, near, c)

def oven_shut(r: Maybe<&2, S.Role>, outs: +List<Nat>, near: +List<B.Way>, +c: Frame) -> Bool:
  match r:
    case Some{S.Making{k}}:
      maker_shut(outs, k, near, c)
    case o:
      True{}

def is_tidy(r: Maybe<&2, S.Role>) -> Bool:
  match r:
    case Some{S.Moving{t}}:
      t
    case o:
      True{}

# A block of this part that points at nothing else.
def shut_part(p: G.Part, r: Maybe<&2, S.Role>, outs: +List<Nat>, +c: Frame) -> Bool:
  match p:
    case G.Track{speed, armored, rot, front, aligned}:
      freem(c, front)
    case G.Oven{powered, late, gain, full, near}:
      oven_shut(r, outs, near, c)
    case G.Hub{near}:
      frees(near, c)
    case G.Cross{near}:
      free4(c, near)
    case G.Span{phase, powered, to, open, near}:
      freew(c, to) && frees(near, c)
    case G.Gate{kind, set, near}:
      free4(c, near)
    case G.Lifter{set, kinds, grain, unit, full}:
      is_tidy(r)
    case G.Stack{dock, front, near}:
      freem(c, front) && frees(near, c)
    case G.Sink{goal}:
      True{}
    case G.Fixed{}:
      True{}

def outs_at(xs: +List<+List<Nat>>, i: Nat) -> +List<Nat>:
  match xs i:
    case Nil{} _:
      Nil{}
    case Con{x, r} 0n:
      x
    case Con{x, r} 1n+k:
      outs_at(r, k)

def shut_at(p: G.Part, +c: Frame, +i: Nat) -> Bool:
  Bool.not(in_part(c, i)) || shut_part(p, S.kind_at(mine(c), i), outs_at(outs(c), i), c)

# The same of all its blocks, from place i on.
def shuts(ps: +List<G.Part>, +c: Frame, +i: Nat) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, r}:
      shut_at(p, c, i) && shuts(r, c, 1n+i)

def Shut(+c: Frame) -> Data:
  F.Yes(shuts(parts(c), c, 0n))

# The cells of the other part have the roles that the frame says, or there are none.
def fits(xs: +List<G.Cell>, +c: Frame) -> Data:
  match xs:
    case Nil{}:
      F.Fact()
    case Con{x, r}:
      {S.kinds(x <> r, Bool.not(side(c)), own(c)) == away(c) : +List<S.Role>}

def Fit(+c: Frame) -> Data:
  fits(others(c), c)

# ---- Reading these off ----

def Dec(b: Bool) -> Type:
  F.Yes(b) | F.No(b)

def dec(b: Bool) -> Dec(b):
  match b:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{{==}}

def drop_no(a: Bool, -b: Bool, h: F.Yes(a || b), n: F.No(a)) -> F.Yes(b):
  match a:
    case True{}:
      Empty.absurd(F.Yes(b), A.true_false(n))
    case False{}:
      h

def or_left(a: Bool, -b: Bool, h: F.Yes(a)) -> F.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(F.Yes(b), M.clash(h))

def or_right(a: Bool, -b: Bool, h: F.Yes(b)) -> F.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def no_not(a: Bool, h: F.Yes(a)) -> F.No(Bool.not(a)):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(F.No(True{}), M.clash(h))

def ref_of.go(+c: Frame, +k: Nat, +item: Nat, d: Dec(in_part(c, k)), h: F.Yes(free(c, k))) -> F.Yes(ref(c, k, item)):
  match d:
    case Inl{e}:
      or_left(in_part(c, k), F.refuses(List.get(&2, G.Part, parts(c), k), S.kind_at(away(c), k), item), e)
    case Inr{e}:
      or_right(in_part(c, k), F.refuses(List.get(&2, G.Part, parts(c), k), S.kind_at(away(c), k), item),
        F.deaf_at(List.get(&2, G.Part, parts(c), k), S.kind_at(away(c), k), item,
          drop_no(in_part(c, k), F.deaf(List.get(&2, G.Part, parts(c), k), S.kind_at(away(c), k)), h, e)))

def ref_of(+c: Frame, +k: Nat, +item: Nat, h: F.Yes(free(c, k))) -> F.Yes(ref(c, k, item)):
  ref_of.go(c, k, item, dec(in_part(c, k)), h)

def refm_of(+c: Frame, m: Maybe<&2, Nat>, +item: Nat, h: F.Yes(freem(c, m))) -> F.Yes(refm(c, m, item)):
  match m:
    case None{}:
      {==}
    case Some{+k}:
      ref_of(c, k, item, h)

def frees_heard(near: +List<B.Way>, +c: Frame, +item: Nat, +h: F.Yes(frees(near, c))) -> F.Yes(heard(near, c, item)):
  match near:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +dir}, +r}:
      M.joined(ref(c, to, item), heard(r, c, item), ref_of(c, to, item, M.left(free(c, to), frees(r, c), h)), frees_heard(r, c, item, M.right(free(c, to), frees(r, c), h)))

def pick_free(+c: Frame, f: B.Four, d: Game.Rot, +h: F.Yes(free4(c, f))) -> F.Yes(freem(c, B.pick4(f, d))):
  match f d:
    case B.Four{+e, +n, +w, +s} Game.East{}:
      M.left(freem(c, e), freem(c, n) && (freem(c, w) && freem(c, s)), h)
    case B.Four{+e, +n, +w, +s} Game.North{}:
      M.left(freem(c, n), freem(c, w) && freem(c, s), M.right(freem(c, e), freem(c, n) && (freem(c, w) && freem(c, s)), h))
    case B.Four{+e, +n, +w, +s} Game.West{}:
      M.left(freem(c, w), freem(c, s), M.right(freem(c, n), freem(c, w) && freem(c, s), M.right(freem(c, e), freem(c, n) && (freem(c, w) && freem(c, s)), h)))
    case B.Four{+e, +n, +w, +s} Game.South{}:
      M.right(freem(c, w), freem(c, s), M.right(freem(c, n), freem(c, w) && freem(c, s), M.right(freem(c, e), freem(c, n) && (freem(c, w) && freem(c, s)), h)))

# What Shut says of the block at place k.
def ShutM(+c: Frame, p: Maybe<&2, G.Part>, +i: Nat) -> Data:
  match p:
    case None{}:
      F.Fact()
    case Some{q}:
      F.Yes(shut_part(q, S.kind_at(mine(c), i), outs_at(outs(c), i), c))

def shuts_get(ps: +List<G.Part>, +k: Nat, +c: Frame, +i: Nat, +h: F.Yes(shuts(ps, c, i)), +o: F.Yes(in_part(c, Nat.add(k, i)))) -> ShutM(c, List.get(&2, G.Part, ps, k), Nat.add(k, i)):
  match ps k:
    case Nil{} _:
      {==}
    case Con{+p, +r} 0n:
      drop_no(Bool.not(in_part(c, i)), shut_part(p, S.kind_at(mine(c), i), outs_at(outs(c), i), c), M.left(shut_at(p, c, i), shuts(r, c, 1n+i), h), no_not(in_part(c, i), o))
    case Con{+p, +r} 1n++j:
      %A.add_succ(j, i) : ShutM(c, List.get(&2, G.Part, r, j), _)
      shuts_get(r, j, c, 1n+i, M.right(shut_at(p, c, i), shuts(r, c, 1n+i), h), (%Equal.sym(Nat, Nat.add(j, 1n+i), 1n+Nat.add(j, i), A.add_succ(j, i)) : F.Yes(in_part(c, _)); o))

def shut_of(+c: Frame, +k: Nat, +h: Shut(c), +o: F.Yes(in_part(c, k))) -> ShutM(c, List.get(&2, G.Part, parts(c), k), k):
  %A.add_zero(k) : ShutM(c, List.get(&2, G.Part, parts(c), k), _)
  shuts_get(parts(c), k, c, 0n, h, (%Equal.sym(Nat, Nat.add(k, 0n), k, A.add_zero(k)) : F.Yes(in_part(c, _)); o))

# ---- Blocks of the other part ----

def away_refuses(cs: +List<G.Cell>, k: Nat, +s: Bool, +own: +List<Bool>, +xs: +List<G.Cell>, +p: Maybe<&2, G.Part>, +item: Nat, +t: Bool, +o: +List<Bool>, h: F.Yes(F.refuses(p, S.kind_at(S.kinds(xs, t, o), k), item)),
  off: F.No(S.on(s, own, k))) -> F.Yes(F.refuses(p, S.kindm(S.get(S.glue(s, cs, own, xs), k), t, o), item)):
  match cs k xs:
    case Nil{} +j _:
      F.refuse_none(p, S.kind_at(S.kinds(xs, t, o), j), item, h)
    case Con{+c, +r} 0n Nil{}:
      %Equal.sym(Bool, S.on(s, own, 0n), False{}, off) : F.Yes(F.refuses(p, Some{S.kind(S.pick(_, c, G.Still{}), t, o)}, item))
      F.refuse_quiet(p, item, h)
    case Con{+c, +r} 0n Con{+x, +ys}:
      %Equal.sym(Bool, S.on(s, own, 0n), False{}, off) : F.Yes(F.refuses(p, Some{S.kind(S.pick(_, c, x), t, o)}, item))
      h
    case Con{+c, +r} 1n++j Nil{}:
      away_refuses(r, j, s, S.rest(own), Nil{}, p, item, t, o, h, (%Equal.sym(Bool, S.on(s, S.rest(own), j), S.on(s, own, 1n+j), S.on_next(s, own, j)) : F.No(_); off))
    case Con{+c, +r} 1n++j Con{+x, +ys}:
      away_refuses(r, j, s, S.rest(own), ys, p, item, t, o, h, (%Equal.sym(Bool, S.on(s, S.rest(own), j), S.on(s, own, 1n+j), S.on_next(s, own, j)) : F.No(_); off))
