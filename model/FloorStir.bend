import Base
import ./Arith.bend as A
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./FloorFine.bend as FF
import ./FloorHeft.bend as H
import ./FloorRoom.bend as R
import ./FloorTouch.bend as T
import ./FloorStill.bend as F
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# WHAT ONE BLOCK'S UPDATE CAN CHANGE ELSEWHERE. Every place of the plant gets a rule
# that says what its cell has to look like. If the parts are such that nobody
# hands a place what its rule forbids (tidy), an update of any block keeps all
# rules (update_ok). FloorStill has this for one rule and one place.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

def Two(A: Data, B: Data) -> Data:
  M.Both(A, B)

def fst(-A: Data, -B: Data, y: Two(A, B)) -> A:
  (a, b) = y
  a

def snd(-A: Data, -B: Data, y: Two(A, B)) -> B:
  (a, b) = y
  b

# ---- Rules ----

# Any: whatever may stand there. Lacks: it never holds the item g of Env, and an
# unloader there has only such blocks around. Picks: an unloader set to another
# item than g. Den: as Any, but no unloader outside touches it. Free: as Any, for an
# unloader that may touch those of Den. Near: an unloader that touches those only.
# Heavy: whatever counts at least so much (FloorHeft.heft). Bin: a block without
# items. Mixer: an unloader with machines around only. Same: the cell is c. Fresh:
# a machine with n of the goal, as far as p, that holds some of x if a, some of y if b.
type Rule is Data:
  Any{}
  Lacks{}
  Picks{}
  Den{}
  Free{}
  Near{}
  Heavy{orb: FF.Orb, least: Nat}
  Bin{}
  Mixer{}
  Same{c: G.Cell}
  Dead{c: G.Cell}
  Wall{d: Maybe<&2, Game.Rot>, c: G.Cell}
  Fresh{p: U32, n: Nat, a: Bool, b: Bool}

# What was sold, and who has been updated, so far.
type Tally is Data:
  Tally{sold: Nat, done: +List<Nat>}

# rs: the rules of the places, in order, one a place. goal: what
# all machines make. m: the kind of machine a Fresh one is. held: if given, nothing
# is sold from here on.
type Env is Data:
  Env{rs: +List<Rule>, goal: Nat, g: Nat, x: Nat, y: Nat, m: G.Maker, held: Maybe<&2, Tally>}

def rules(e: Env) -> +List<Rule>:
  match e:
    case Env{rs, goal, g, x, y, m, held}:
      rs

def goal(e: Env) -> Nat:
  match e:
    case Env{rs, goal, g, x, y, m, held}:
      goal

def bad(e: Env) -> Nat:
  match e:
    case Env{rs, goal, g, x, y, m, held}:
      g

def tally(e: Env) -> Maybe<&2, Tally>:
  match e:
    case Env{rs, goal, g, x, y, m, held}:
      held

def nth(rs: +List<Rule>, j: Nat) -> Rule:
  match rs j:
    case Nil{} j:
      Any{}
    case Con{a, r} 0n:
      a
    case Con{a, r} 1n+p:
      nth(r, p)

def rule_at(+e: Env, me: Maybe<&2, Nat>) -> Rule:
  match me:
    case None{}:
      Any{}
    case Some{j}:
      nth(rules(e), j)

# The block doesn't hold g.
def strict(r: Rule) -> Bool:
  match r:
    case Lacks{}:
      True{}
    case Picks{}:
      True{}
    case o:
      False{}

# What a block with rule r may hand on.
def sends(+e: Env, r: Rule, item: Nat) -> Bool:
  Bool.or(Bool.not(strict(r)), Bool.not(Nat.is_eq(item, bad(e))))

# What a block with rule r may be handed.
def allows(+e: Env, r: Rule, item: Nat) -> Bool:
  match r:
    case Any{}:
      True{}
    case Lacks{}:
      Bool.not(Nat.is_eq(item, bad(e)))
    case Picks{}:
      False{}
    case Den{}:
      True{}
    case Free{}:
      True{}
    case Near{}:
      True{}
    case Heavy{+hk, +hv}:
      True{}
    case Bin{}:
      True{}
    case Mixer{}:
      False{}
    case Same{c}:
      False{}
    case Dead{c}:
      True{}
    case Wall{c, wc}:
      False{}
    case Fresh{p, n, a, b}:
      True{}

# A block with rule r may hand all it has to one with rule q.
def may(r: Rule, q: Rule) -> Bool:
  match q:
    case Any{}:
      True{}
    case Lacks{}:
      strict(r)
    case Picks{}:
      False{}
    case Den{}:
      True{}
    case Free{}:
      True{}
    case Near{}:
      True{}
    case Heavy{+hk, +hv}:
      True{}
    case Bin{}:
      True{}
    case Mixer{}:
      False{}
    case Same{c}:
      False{}
    case Dead{c}:
      True{}
    case Wall{c, wc}:
      False{}
    case Fresh{p, n, a, b}:
      True{}

# Blocks that take nothing.
def shut(p: Maybe<&2, G.Part>) -> Bool:
  match p:
    case Some{G.Lifter{item, kinds, grain, unit, full}}:
      True{}
    case Some{G.Fixed{}}:
      True{}
    case o:
      False{}

def safe(p: Maybe<&2, G.Part>, +e: Env, q: Rule, item: Nat) -> Bool:
  Bool.or(shut(p), allows(e, q, item))

def no_way(to: Maybe<&2, B.Way>) -> Bool:
  match to:
    case None{}:
      True{}
    case Some{w}:
      False{}

# Parts that take nothing which an ordinary block hands on in direction dir: a belt
# that comes head-on, a bridge without a link, and those that take nothing at all.
def refuses(p: Maybe<&2, G.Part>, +dir: Game.Rot) -> Bool:
  match p:
    case Some{G.Track{speed, armored, rot, front, aligned}}:
      P.same_rot(B.back(dir), rot)
    case Some{G.Span{phase, powered, to, open, near}}:
      no_way(to)
    case Some{G.Lifter{item, kinds, grain, unit, full}}:
      True{}
    case Some{G.Fixed{}}:
      True{}
    case o:
      False{}

def maker(e: Env) -> G.Maker:
  match e:
    case Env{rs, goal, g, x, y, m, held}:
      m

def good_maker(+m: G.Maker, +e: Env) -> Bool:
  Bool.and(L.same_maker(m, maker(e)), Bool.and(Nat.is_eq(G.makes_of(m), goal(e)), Bool.not(G.needed(G.nth0(G.needs_of(m), goal(e))))))

# The one item a machine that may not change is still offered: what it makes. It
# doesn't take that.
def at_rest(c: G.Cell, +e: Env, item: Nat) -> Bool:
  match c:
    case G.Craft{+m, held, p, turn}:
      Bool.and(good_maker(m, e), Nat.is_eq(item, goal(e)))
    case o:
      False{}

def rests(p: Maybe<&2, G.Part>, +e: Env, q: Rule, item: Nat) -> Bool:
  match p q:
    case Some{G.Oven{powered, late, gain, full, near}} Same{c}:
      at_rest(c, e, item)
    case _ _:
      False{}

def way_safe(+p: Maybe<&2, G.Part>, +dir: Game.Rot, +e: Env, +q: Rule, +item: Nat) -> Bool:
  Bool.or(refuses(p, dir), Bool.or(rests(p, e, q, item), safe(p, e, q, item)))

def clear(+parts: +List<G.Part>, +e: Env, r: Rule, +me: Maybe<&2, Nat>) -> Bool:
  Bool.or(shut(G.part_at(parts, me)), may(r, rule_at(e, me)))

def clear_ways(ws: +List<B.Way>, +parts: +List<G.Part>, +e: Env, +r: Rule) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{B.Way{to, dir}, q}:
      Bool.and(clear(parts, e, r, Some{to}), clear_ways(q, parts, e, r))

# All blocks around may be handed the item.
def safe_ways(ws: +List<B.Way>, +parts: +List<G.Part>, +e: Env, +item: Nat) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{B.Way{+to, +dir}, q}:
      Bool.and(way_safe(G.part_at(parts, Some{to}), dir, e, rule_at(e, Some{to}), item), safe_ways(q, parts, e, item))

def clear_four(f: B.Four, +parts: +List<G.Part>, +e: Env, +r: Rule) -> Bool:
  match f:
    case B.Four{a, b, c, d}:
      Bool.and(Bool.and(clear(parts, e, r, a), clear(parts, e, r, b)), Bool.and(clear(parts, e, r, c), clear(parts, e, r, d)))

def clear_link(to: Maybe<&2, B.Way>, near: +List<B.Way>, +parts: +List<G.Part>, +e: Env, +r: Rule) -> Bool:
  match to:
    case None{}:
      clear_ways(near, parts, e, r)
    case Some{B.Way{j, dir}}:
      clear(parts, e, r, Some{j})

# An unloader set to an item other than g.
def set_off(item: Maybe<&2, Nat>, +e: Env) -> Bool:
  match item:
    case None{}:
      False{}
    case Some{i}:
      Bool.not(Nat.is_eq(i, bad(e)))

def is_picks(r: Rule) -> Bool:
  match r:
    case Picks{}:
      True{}
    case o:
      False{}

# All that a part with rule r hands on goes where it may.
def minds(p: G.Part, +parts: +List<G.Part>, +e: Env, +r: Rule) -> Bool:
  match p:
    case G.Track{speed, armored, rot, front, aligned}:
      clear(parts, e, r, front)
    case G.Oven{powered, late, gain, full, near}:
      safe_ways(near, parts, e, goal(e))
    case G.Hub{near}:
      clear_ways(near, parts, e, r)
    case G.Cross{near}:
      clear_four(near, parts, e, r)
    case G.Gate{kind, item, near}:
      clear_four(near, parts, e, r)
    case G.Span{phase, powered, to, open, near}:
      clear_link(to, near, parts, e, r)
    case G.Stack{dock, front, near}:
      Bool.and(clear(parts, e, r, front), clear_ways(near, parts, e, r))
    case G.Lifter{item, kinds, grain, unit, full}:
      Bool.or(Bool.not(is_picks(r)), set_off(item, e))
    case o:
      True{}

# Nobody watches what these places do themselves.
def is_wall(r: Rule) -> Bool:
  match r:
    case Wall{d, wd}:
      True{}
    case Dead{c}:
      True{}
    case Fresh{p, n, a, b}:
      True{}
    case o:
      False{}

# A block that takes nothing at all, or a belt turned to rot.
def wall_part(d: Maybe<&2, Game.Rot>, p: G.Part) -> Bool:
  match d p:
    case None{} G.Fixed{}:
      True{}
    case Some{+rot} G.Track{speed, armored, rot2, front, aligned}:
      P.same_rot(rot, rot2)
    case d p:
      False{}

def is_oven(p: G.Part) -> Bool:
  match p:
    case G.Oven{powered, late, gain, full, near}:
      True{}
    case o:
      False{}

def skips(r: Rule, p: G.Part) -> Bool:
  match r:
    case Same{c}:
      True{}
    case Dead{c}:
      is_oven(p)
    case Wall{d, wd}:
      wall_part(d, p)
    case Fresh{q, n, a, b}:
      is_oven(p)
    case o:
      False{}

def is_same(r: Rule) -> Bool:
  match r:
    case Same{c}:
      True{}
    case Dead{c}:
      False{}
    case Wall{c, wc}:
      True{}
    case o:
      False{}

def loose(h: Maybe<&2, Tally>) -> Bool:
  match h:
    case None{}:
      True{}
    case Some{t}:
      False{}

def mind(p: G.Part, +parts: +List<G.Part>, +e: Env, +r: Rule) -> Bool:
  match p:
    case G.Sink{goal}:
      Bool.and(Bool.not(is_wall(r)), Bool.or(loose(tally(e)), is_same(r)))
    case G.Track{+sp, +ar, +ro, +fr, +al}:
      Bool.or(skips(r, G.Track{sp, ar, ro, fr, al}), Bool.and(Bool.not(is_wall(r)), minds(G.Track{sp, ar, ro, fr, al}, parts, e, r)))
    case G.Oven{+pw, +lt, +gn, +fu, +nr}:
      Bool.or(skips(r, G.Oven{pw, lt, gn, fu, nr}), Bool.and(Bool.not(is_wall(r)), minds(G.Oven{pw, lt, gn, fu, nr}, parts, e, r)))
    case G.Hub{+nr}:
      Bool.or(skips(r, G.Hub{nr}), Bool.and(Bool.not(is_wall(r)), minds(G.Hub{nr}, parts, e, r)))
    case G.Cross{+nr}:
      Bool.or(skips(r, G.Cross{nr}), Bool.and(Bool.not(is_wall(r)), minds(G.Cross{nr}, parts, e, r)))
    case G.Span{+ph, +pw, +tt, +op, +nr}:
      Bool.or(skips(r, G.Span{ph, pw, tt, op, nr}), Bool.and(Bool.not(is_wall(r)), minds(G.Span{ph, pw, tt, op, nr}, parts, e, r)))
    case G.Gate{+kd, +it, +nr}:
      Bool.or(skips(r, G.Gate{kd, it, nr}), Bool.and(Bool.not(is_wall(r)), minds(G.Gate{kd, it, nr}, parts, e, r)))
    case G.Lifter{+it, +ks, +gr, +un, +fu}:
      Bool.or(skips(r, G.Lifter{it, ks, gr, un, fu}), Bool.and(Bool.not(is_wall(r)), minds(G.Lifter{it, ks, gr, un, fu}, parts, e, r)))
    case G.Stack{+dk, +fr, +nr}:
      Bool.or(skips(r, G.Stack{dk, fr, nr}), Bool.and(Bool.not(is_wall(r)), minds(G.Stack{dk, fr, nr}, parts, e, r)))
    case G.Fixed{}:
      Bool.or(skips(r, G.Fixed{}), Bool.and(Bool.not(is_wall(r)), minds(G.Fixed{}, parts, e, r)))

def tidy_from(ps: +List<G.Part>, +j: Nat, +parts: +List<G.Part>, +e: Env) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, q}:
      Bool.and(mind(p, parts, e, rule_at(e, Some{j})), tidy_from(q, 1n+j, parts, e))

def tidy(+parts: +List<G.Part>, +e: Env) -> Bool:
  Bool.and(Bool.not(Nat.is_eq(goal(e), bad(e))), tidy_from(parts, 0n, parts, e))

# ---- Cells ----

def pure_load(l: G.Load, +e: Env, +r: Rule) -> Bool:
  match l:
    case G.Empty{}:
      True{}
    case G.One{a, p}:
      sends(e, r, a)
    case G.Two{a, p, b, q}:
      Bool.and(sends(e, r, a), sends(e, r, b))
    case G.Three{a, p, b, q, c, s}:
      Bool.and(sends(e, r, a), Bool.and(sends(e, r, b), sends(e, r, c)))

def pure_queue(q: +List<G.Parcel>, +e: Env, +r: Rule) -> Bool:
  match q:
    case Nil{}:
      True{}
    case Con{G.Parcel{item, age}, s}:
      Bool.and(sends(e, r, item), pure_queue(s, e, r))

def pure_one(m: Maybe<&2, Nat>, +e: Env, +r: Rule) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{i}:
      sends(e, r, i)

# None of g in the store, if r says so.
# The stock list has a place g, and nothing in it.
# Unloaders take nothing out of a cell that isn't a machine's (but for a plastanium conveyor's).
def is_dull(c: G.Cell) -> Bool:
  match c:
    case G.Craft{m, held, p, turn}:
      False{}
    case o:
      True{}

def zero_at(held: +List<Nat>, g: Nat) -> Bool:
  match held g:
    case Nil{} g:
      False{}
    case Con{x, r} 0n:
      Nat.is_eq(x, 0n)
    case Con{x, r} 1n+j:
      zero_at(r, j)

def zero_is(held: +List<Nat>, g: Nat, y: Yes(zero_at(held, g))) -> Yes(Nat.is_eq(G.nth0(held, g), 0n)):
  match held g:
    case Nil{} g:
      {==}
    case Con{x, r} 0n:
      y
    case Con{x, r} 1n+j:
      zero_is(r, j, y)

def none_of(held: +List<Nat>, +e: Env, +r: Rule) -> Bool:
  Bool.or(Bool.not(strict(r)), zero_at(held, bad(e)))

def open_to(r: Rule) -> Bool:
  match r:
    case Any{}:
      True{}
    case Picks{}:
      True{}
    case Den{}:
      True{}
    case Free{}:
      True{}
    case Near{}:
      False{}
    case Heavy{+hk, +hv}:
      True{}
    case o:
      False{}

def is_den(r: Rule) -> Bool:
  match r:
    case Den{}:
      True{}
    case Free{}:
      True{}
    case Near{}:
      True{}
    case Heavy{+hk, +hv}:
      True{}
    case o:
      False{}

def is_mixer(r: Rule) -> Bool:
  match r:
    case Mixer{}:
      True{}
    case o:
      False{}

def is_still(c: G.Cell) -> Bool:
  match c:
    case G.Still{}:
      True{}
    case o:
      False{}

# An unloader with rule r may take from and give to a block with rule q.
def pal(r: Rule, q: Rule) -> Bool:
  match q:
    case Any{}:
      open_to(r)
    case Lacks{}:
      strict(r)
    case Picks{}:
      False{}
    case Den{}:
      is_den(r)
    case Free{}:
      open_to(r)
    case Near{}:
      open_to(r)
    case Heavy{hk, hv}:
      False{}
    case Bin{}:
      Bool.not(is_mixer(r))
    case Mixer{}:
      False{}
    case Same{c}:
      False{}
    case Dead{c}:
      is_mixer(r)
    case Wall{c, wc}:
      False{}
    case Fresh{p, n, a, b}:
      Bool.and(is_mixer(r), Bool.and(Bool.not(a), Bool.not(b)))

# A partner that takes and gives nothing on that side.
def off_side(q: Rule, +dir: Game.Rot) -> Bool:
  match q:
    case Wall{None{}, +w}:
      is_dull(w)
    case Wall{Some{+rot}, +w}:
      Bool.and(is_dull(w), P.same_rot(B.back(dir), rot))
    case o:
      False{}

def pal_to(r: Rule, +q: Rule, +dir: Game.Rot) -> Bool:
  Bool.or(off_side(q, dir), pal(r, q))

def pals(ps: +List<B.Partner>, +e: Env, +r: Rule) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{B.Partner{to, +dir, used}, q}:
      Bool.and(pal_to(r, rule_at(e, Some{to}), dir), pals(q, e, r))

# It makes the goal and needs none, and it is of the one kind there is.
def made_goal(+m: G.Maker, +e: Env, +mk: Yes(good_maker(m, e))) -> Yes(Nat.is_eq(G.makes_of(m), goal(e))):
  +b = {Bool.not(G.needed(G.nth0(G.needs_of(m), goal(e)))) : Bool}
  R.and_l(Nat.is_eq(G.makes_of(m), goal(e)), b, R.and_r(L.same_maker(m, maker(e)), Bool.and(Nat.is_eq(G.makes_of(m), goal(e)), b), mk))

# What a cell holds that its block may hand on.
def pure(c: G.Cell, +e: Env, +r: Rule) -> Bool:
  match c:
    case G.Belt{load, low, nap}:
      pure_load(load, e, r)
    case G.Craft{+m, held, p, turn}:
      Bool.and(good_maker(m, e), none_of(held, e, r))
    case G.Held{item, from, gate, age, turns}:
      pure_one(item, e, r)
    case G.Lanes{seen, a, b, c2, d}:
      Bool.and(Bool.and(pure_queue(a, e, r), pure_queue(b, e, r)), Bool.and(pure_queue(c2, e, r), pure_queue(d, e, r)))
    case G.Stock{held, take, turn, buffer, count, had}:
      Bool.and(none_of(held, e, r), pure_queue(buffer, e, r))
    case G.Tray{last, count, full, cool, warm, turn}:
      pure_one(last, e, r)
    case G.Lift{timer, last, ps}:
      pals(ps, e, r)
    case o:
      True{}

def some_if(a: Bool, n: Nat) -> Bool:
  Bool.or(Bool.not(a), G.needed(n))

def fresh(c: G.Cell, e: Env, +p: U32, +n: Nat, +a: Bool, +b: Bool) -> Bool:
  match c e:
    case G.Craft{+m, +held, q, turn} Env{rs, +gl, g, x, y, +m2, ho}:
      Bool.and(Bool.and(L.same_maker(m, m2), Bool.and(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl))))),
        Bool.and(Bool.and(U32.is_eq(q, p), Nat.is_eq(G.nth0(held, gl), n)), Bool.and(some_if(a, G.nth0(held, x)), some_if(b, G.nth0(held, y)))))
    case o e:
      False{}

def sold_of(w: G.Work) -> Nat:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      sold

def done_of(w: G.Work) -> +List<Nat>:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      done

# What rule q asks of cell c.
def Fits(q: Rule, +c: G.Cell, +e: Env) -> Data:
  match q:
    case Any{}:
      Yes(pure(c, e, Any{}))
    case Lacks{}:
      Yes(pure(c, e, Lacks{}))
    case Picks{}:
      Yes(pure(c, e, Picks{}))
    case Den{}:
      Yes(pure(c, e, Den{}))
    case Free{}:
      Yes(pure(c, e, Free{}))
    case Near{}:
      Yes(pure(c, e, Near{}))
    case Heavy{+hk, +hv}:
      Le(hv, H.heft(hk, c))
    case Bin{}:
      Yes(is_still(c))
    case Mixer{}:
      Yes(pure(c, e, Mixer{}))
    case Same{d}:
      {c == d : G.Cell}
    case Dead{d}:
      Two({c == d : G.Cell}, Yes(is_dull(d)))
    case Wall{d, wd}:
      {c == wd : G.Cell}
    case Fresh{p, n, a, b}:
      Yes(fresh(c, e, p, n, a, b))

def FitsAt(q: Rule, c: Maybe<&2, G.Cell>, +e: Env) -> Data:
  match c:
    case None{}:
      Unit
    case Some{+d}:
      Fits(q, d, e)

def Holds(cs: +List<G.Cell>, qs: +List<Rule>, +e: Env) -> Data:
  match cs qs:
    case Nil{} Nil{}:
      Unit
    case Nil{} Con{q, s}:
      Yes(False{})
    case Con{c, r} Nil{}:
      Yes(False{})
    case Con{+c, r} Con{q, s}:
      Two(Fits(q, c, e), Holds(r, s, e))

def Quiet(h: Maybe<&2, Tally>, +w: G.Work) -> Data:
  match h:
    case None{}:
      Unit
    case Some{Tally{+n, +ds}}:
      Two({sold_of(w) == n : Nat}, {done_of(w) == ds : +List<Nat>})

def Good(+w: G.Work, +e: Env) -> Data:
  Two(Holds(G.cells_of(w), rules(e), e), Quiet(tally(e), w))

def held_all(+w: G.Work, +e: Env, y: Good(w, e)) -> Holds(G.cells_of(w), rules(e), e):
  fst(Holds(G.cells_of(w), rules(e), e), Quiet(tally(e), w), y)

# ---- Small facts ----

def get_ok(cs: +List<G.Cell>, qs: +List<Rule>, j: Nat, +e: Env, y: Holds(cs, qs, e)) -> FitsAt(nth(qs, j), List.get(&2, G.Cell, cs, j), e):
  match cs qs j:
    case Nil{} qs j:
      Unit{}
    case Con{+c, +r} Nil{} +j:
      Empty.absurd(FitsAt(Any{}, List.get(&2, G.Cell, c <> r, j), e), M.clash(y))
    case Con{+c, +r} Con{+q, +s} 0n:
      fst(Fits(q, c, e), Holds(r, s, e), y)
    case Con{+c, +r} Con{+q, +s} 1n+p:
      get_ok(r, s, p, e, snd(Fits(q, c, e), Holds(r, s, e), y))

def set_ok(cs: +List<G.Cell>, qs: +List<Rule>, j: Nat, +c: G.Cell, +e: Env, y: Holds(cs, qs, e), f: Fits(nth(qs, j), c, e)) -> Holds(List.set(&2, G.Cell, cs, j, c), qs, e):
  match cs qs j:
    case Nil{} qs j:
      y
    case Con{+d, +r} Nil{} +j:
      Empty.absurd(Holds(List.set(&2, G.Cell, d <> r, j, c), Nil{}, e), M.clash(y))
    case Con{+d, +r} Con{+q, +s} 0n:
      (f, snd(Fits(q, d, e), Holds(r, s, e), y))
    case Con{+d, +r} Con{+q, +s} 1n++p:
      (+a, +b) = y
      (a, set_ok(r, s, p, c, e, b, f))

def seen(+cs: +List<G.Cell>, me: Maybe<&2, Nat>, +e: Env, y: Holds(cs, rules(e), e)) -> FitsAt(rule_at(e, me), G.cell_at(cs, me), e):
  match me:
    case None{}:
      Unit{}
    case Some{j}:
      get_ok(cs, rules(e), j, e, y)

def seen_w(+w: G.Work, +me: Maybe<&2, Nat>, +e: Env, y: Good(w, e)) -> FitsAt(rule_at(e, me), G.cell_at(G.cells_of(w), me), e):
  seen(G.cells_of(w), me, e, held_all(w, e, y))

def minds_at(p: Maybe<&2, G.Part>, +parts: +List<G.Part>, +e: Env, +r: Rule) -> Bool:
  match p:
    case None{}:
      True{}
    case Some{q}:
      minds(q, parts, e, r)

def mind_at(p: Maybe<&2, G.Part>, +parts: +List<G.Part>, +e: Env, +r: Rule) -> Bool:
  match p:
    case None{}:
      True{}
    case Some{q}:
      mind(q, parts, e, r)

def tidy_go(ps: +List<G.Part>, i: Nat, +j: Nat, +n: Nat, +s: {Nat.add(i, j) == n : Nat}, +parts: +List<G.Part>, +e: Env, +y: Yes(tidy_from(ps, j, parts, e))) -> Yes(mind_at(List.get(&2, G.Part, ps, i), parts, e, rule_at(e, Some{n}))):
  match ps i:
    case Nil{} i:
      {==}
    case Con{+p, +r} 0n:
      %s : Yes(mind(p, parts, e, rule_at(e, Some{_})))
      R.and_l(mind(p, parts, e, rule_at(e, Some{j})), tidy_from(r, 1n+j, parts, e), y)
    case Con{+p, +r} 1n++k:
      tidy_go(r, k, 1n+j, n, Equal.trans(Nat, Nat.add(k, 1n+j), 1n+Nat.add(k, j), n, A.add_succ(k, j), s), parts, e, R.and_r(mind(p, parts, e, rule_at(e, Some{j})), tidy_from(r, 1n+j, parts, e), y))

def tidy_at(+parts: +List<G.Part>, me: Maybe<&2, Nat>, +e: Env, +y: Yes(tidy(parts, e))) -> Yes(mind_at(G.part_at(parts, me), parts, e, rule_at(e, me))):
  match me:
    case None{}:
      {==}
    case Some{+j}:
      tidy_go(parts, j, 0n, j, A.add_zero(j), parts, e, R.and_r(Bool.not(Nat.is_eq(goal(e), bad(e))), tidy_from(parts, 0n, parts, e), y))

# What r hands on, a block it may hand to takes.
def may_allow(+r: Rule, q: Rule, +item: Nat, +e: Env, +y: Yes(may(r, q)), +s: Yes(sends(e, r, item))) -> Yes(allows(e, q, item)):
  match q:
    case Lacks{}:
      +n = {Bool.not(Nat.is_eq(item, bad(e))) : Bool}
      T.either(Bool.not(strict(r)), n, Yes(n), s, z => Empty.absurd(Yes(n), R.not_both(strict(r), y, z)), z => z)
    case Picks{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case Mixer{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case Same{c}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case Dead{c}:
      {==}
    case Wall{c, wc}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case Any{}:
      {==}
    case Den{}:
      {==}
    case Free{}:
      {==}
    case Near{}:
      {==}
    case Heavy{+hk, +hv}:
      {==}
    case Bin{}:
      {==}
    case Fresh{p, n, a, b}:
      {==}

def is_dead(r: Rule) -> Bool:
  match r:
    case Dead{c}:
      True{}
    case o:
      False{}

def clear_safe(+parts: +List<G.Part>, +e: Env, +r: Rule, +me: Maybe<&2, Nat>, +item: Nat, +y: Yes(clear(parts, e, r, me)), +s: Yes(sends(e, r, item))) -> Yes(safe(G.part_at(parts, me), e, rule_at(e, me), item)):
  +a = {shut(G.part_at(parts, me)) : Bool}
  +b = {allows(e, rule_at(e, me), item) : Bool}
  T.either(a, may(r, rule_at(e, me)), Yes(Bool.or(a, b)), y, z => T.or_l(a, b, z), z => T.or_r(a, b, may_allow(r, rule_at(e, me), item, e, z, s)))

# A gate hands on what it was handed.
def allow_sends(q: Rule, +item: Nat, +e: Env, y: Yes(allows(e, q, item))) -> Yes(sends(e, q, item)):
  match q:
    case Lacks{}:
      y
    case Picks{}:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(item, bad(e)))), M.clash(y))
    case Any{}:
      {==}
    case Den{}:
      {==}
    case Free{}:
      {==}
    case Near{}:
      {==}
    case Heavy{+hk, +hv}:
      {==}
    case Bin{}:
      {==}
    case Mixer{}:
      {==}
    case Same{c}:
      {==}
    case Dead{c}:
      {==}
    case Wall{c, wc}:
      {==}
    case Fresh{p, n, a, b}:
      {==}

# ---- One block's cell changes ----

def quiet_lose(h: Maybe<&2, Tally>, w: G.Work, y: Quiet(h, w)) -> Quiet(h, G.lose(w)):
  match h w:
    case None{} w:
      Unit{}
    case Some{Tally{n, ds}} G.Work{cells, done, todo, sold, wrong, lost}:
      y

def cells_lose(w: G.Work, +e: Env, y: Holds(G.cells_of(w), rules(e), e)) -> Holds(G.cells_of(G.lose(w)), rules(e), e):
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      y

def lose_ok(+w: G.Work, +e: Env, y: Good(w, e)) -> Good(G.lose(w), e):
  (+a, +b) = y
  (cells_lose(w, e, a), quiet_lose(tally(e), w, b))

def quiet_put(h: Maybe<&2, Tally>, +i: Nat, +c: G.Cell, +woke: Bool, w: G.Work, y: Quiet(h, w)) -> Quiet(h, G.put(i, c, woke, w)):
  match h w:
    case None{} w:
      Unit{}
    case Some{Tally{n, ds}} G.Work{cells, done, todo, sold, wrong, lost}:
      y

def cells_put(+i: Nat, +c: G.Cell, +woke: Bool, w: G.Work, +e: Env, y: Holds(G.cells_of(w), rules(e), e), f: Fits(nth(rules(e), i), c, e)) -> Holds(G.cells_of(G.put(i, c, woke, w)), rules(e), e):
  match w:
    case G.Work{+cells, done, todo, sold, wrong, lost}:
      set_ok(cells, rules(e), i, c, e, y, f)

def put_ok(+i: Nat, +c: G.Cell, +woke: Bool, +w: G.Work, +e: Env, y: Good(w, e), f: Fits(nth(rules(e), i), c, e)) -> Good(G.put(i, c, woke, w), e):
  (+a, +b) = y
  (cells_put(i, c, woke, w, e, a, f), quiet_put(tally(e), i, c, woke, w, b))

def stored_ok(got: Maybe<&2, G.Cell>, +woke: Bool, me: Maybe<&2, Nat>, +w: G.Work, +e: Env, y: Good(w, e), f: FitsAt(rule_at(e, me), got, e)) -> Good(G.stored(got, woke, me, w), e):
  match got me:
    case None{} me:
      lose_ok(w, e, y)
    case Some{c} None{}:
      lose_ok(w, e, y)
    case Some{+c} Some{+i}:
      put_ok(i, c, woke, w, e, y, f)

def quiet_ship(h: Maybe<&2, Tally>, +goal: Bool, w: G.Work, l: Yes(loose(h))) -> Quiet(h, G.ship(goal, w)):
  match h:
    case None{}:
      Unit{}
    case Some{+t}:
      Empty.absurd(Quiet(Some{t}, G.ship(goal, w)), M.clash(l))

def cells_ship(goal: Bool, w: G.Work, +e: Env, y: Holds(G.cells_of(w), rules(e), e)) -> Holds(G.cells_of(G.ship(goal, w)), rules(e), e):
  match goal w:
    case True{} G.Work{cells, done, todo, sold, wrong, lost}:
      y
    case False{} G.Work{cells, done, todo, sold, wrong, lost}:
      y

def ship_ok(+goal: Bool, +w: G.Work, +e: Env, +l: Yes(loose(tally(e))), y: Good(w, e)) -> Good(G.ship(goal, w), e):
  (cells_ship(goal, w, e, held_all(w, e, y)), quiet_ship(tally(e), goal, w, l))

# ---- Taking an item in ----

def pure_push(l: Maybe<&2, G.Load>, +e: Env, +r: Rule) -> Bool:
  match l:
    case None{}:
      True{}
    case Some{v}:
      pure_load(v, e, r)

def Pure(+c: Maybe<&2, G.Cell>, +e: Env, +r: Rule) -> Data:
  match c:
    case None{}:
      Unit
    case Some{+d}:
      Yes(pure(d, e, r))

def guard_pure(ok: Bool, +c: G.Cell, +e: Env, +r: Rule, f: Yes(ok) -> Yes(pure(c, e, r))) -> Pure(G.guard(ok, c), e, r):
  match ok:
    case True{}:
      f({==})
    case False{}:
      Unit{}

def belt_pure(l: Maybe<&2, G.Load>, +low: U32, +e: Env, +r: Rule, y: Yes(pure_push(l, e, r))) -> Pure(G.belted(l, low), e, r):
  match l:
    case None{}:
      Unit{}
    case Some{v}:
      y

def push_pure(l: G.Load, +item: Nat, +p: U32, +e: Env, +r: Rule, +y: Yes(pure_load(l, e, r)), +s: Yes(sends(e, r, item))) -> Yes(pure_push(G.push(l, item, p), e, r)):
  match l:
    case G.Empty{}:
      s
    case G.One{+a, p}:
      R.and_i(sends(e, r, a), sends(e, r, item), y, s)
    case G.Two{+a, p, +b, q}:
      R.and_i(sends(e, r, a), Bool.and(sends(e, r, b), sends(e, r, item)), R.and_l(sends(e, r, a), sends(e, r, b), y), R.and_i(sends(e, r, b), sends(e, r, item), R.and_r(sends(e, r, a), sends(e, r, b), y), s))
    case G.Three{a, p, b, q, c, s}:
      {==}

def belt_in_pure(free: Bool, +load: G.Load, +item: Nat, +p: U32, +low: U32, +e: Env, +r: Rule, +y: Yes(pure_load(load, e, r)), +s: Yes(sends(e, r, item))) -> Pure(G.belt_in(free, load, item, p, low), e, r):
  match free:
    case False{}:
      Unit{}
    case True{}:
      belt_pure(G.push(load, item, p), low, e, r, push_pure(load, item, p, e, r, y, s))

def belt_take_pure(x: M.Exit, +armored: Bool, +belt: Bool, +load: G.Load, +item: Nat, +low: U32, +e: Env, +r: Rule, +y: Yes(pure_load(load, e, r)), +s: Yes(sends(e, r, item))) -> Pure(G.belt_take(x, armored, belt, load, item, low), e, r):
  match x:
    case M.Into{i, +side}:
      belt_in_pure(Bool.and(M.open(low, side), Bool.or(Bool.not(armored), Bool.or(belt, Bool.not(side)))), load, item, M.entry(side), low, e, r, y, s)
    case M.Wall{}:
      Unit{}
    case M.Sink{}:
      Unit{}

def hub_take_pure(held: Maybe<&2, Nat>, +f: B.From, +item: Nat, +turns: +List<Nat>, +e: Env, +r: Rule, s: Yes(sends(e, r, item))) -> Pure(G.hub_take(held, f, item, turns), e, r):
  match held:
    case None{}:
      s
    case Some{i}:
      Unit{}

def add_pure(q: +List<G.Parcel>, +item: Nat, +age: Nat, +e: Env, +r: Rule, +y: Yes(pure_queue(q, e, r)), +s: Yes(sends(e, r, item))) -> Yes(pure_queue(G.add(q, item, age), e, r)):
  match q:
    case Nil{}:
      R.and_i(sends(e, r, item), True{}, s, {==})
    case Con{G.Parcel{+i, a}, +t}:
      R.and_i(sends(e, r, i), pure_queue(G.add(t, item, age), e, r), R.and_l(sends(e, r, i), pure_queue(t, e, r), y), add_pure(t, item, age, e, r, R.and_r(sends(e, r, i), pure_queue(t, e, r), y), s))

def four_i(+a: Bool, +b: Bool, +c: Bool, +d: Bool, x: Yes(a), y: Yes(b), z: Yes(c), w: Yes(d)) -> Yes(Bool.and(Bool.and(a, b), Bool.and(c, d))):
  R.and_i(Bool.and(a, b), Bool.and(c, d), R.and_i(a, b, x, y), R.and_i(c, d, z, w))

def four_1(+a: Bool, +b: Bool, +c: Bool, +d: Bool, y: Yes(Bool.and(Bool.and(a, b), Bool.and(c, d)))) -> Yes(a):
  R.and_l(a, b, R.and_l(Bool.and(a, b), Bool.and(c, d), y))

def four_2(+a: Bool, +b: Bool, +c: Bool, +d: Bool, y: Yes(Bool.and(Bool.and(a, b), Bool.and(c, d)))) -> Yes(b):
  R.and_r(a, b, R.and_l(Bool.and(a, b), Bool.and(c, d), y))

def four_3(+a: Bool, +b: Bool, +c: Bool, +d: Bool, y: Yes(Bool.and(Bool.and(a, b), Bool.and(c, d)))) -> Yes(c):
  R.and_l(c, d, R.and_r(Bool.and(a, b), Bool.and(c, d), y))

def four_4(+a: Bool, +b: Bool, +c: Bool, +d: Bool, y: Yes(Bool.and(Bool.and(a, b), Bool.and(c, d)))) -> Yes(d):
  R.and_r(c, d, R.and_r(Bool.and(a, b), Bool.and(c, d), y))


def cross_take_pure(+near: B.Four, +seen: Bool, +a: +List<G.Parcel>, +b: +List<G.Parcel>, +c: +List<G.Parcel>, +d: +List<G.Parcel>, dir: Game.Rot, +item: Nat, +tock: Bool, +e: Env, +r: Rule,
    +y: Yes(pure(G.Lanes{seen, a, b, c, d}, e, r)), +s: Yes(sends(e, r, item))) -> Pure(G.cross_take(near, seen, a, b, c, d, dir, item, tock), e, r):
  match dir:
    case Game.East{}:
      guard_pure(G.lane_ok(a, B.pick4(near, Game.East{})), G.Lanes{seen, G.add(a, item, B.fresh_age(seen, tock)), b, c, d}, e, r, z => four_i(pure_queue(G.add(a, item, B.fresh_age(seen, tock)), e, r), pure_queue(b, e, r), pure_queue(c, e, r), pure_queue(d, e, r), add_pure(a, item, B.fresh_age(seen, tock), e, r, four_1(pure_queue(a, e, r), pure_queue(b, e, r), pure_queue(c, e, r), pure_queue(d, e, r), y), s), four_2(pure_queue(a, e, r), pure_queue(b, e, r), pure_queue(c, e, r), pure_queue(d, e, r), y), four_3(pure_queue(a, e, r), pure_queue(b, e, r), pure_queue(c, e, r), pure_queue(d, e, r), y), four_4(pure_queue(a, e, r), pure_queue(b, e, r), pure_queue(c, e, r), pure_queue(d, e, r), y)))
    case Game.North{}:
      guard_pure(G.lane_ok(b, B.pick4(near, Game.North{})), G.Lanes{seen, a, G.add(b, item, B.fresh_age(seen, tock)), c, d}, e, r, z => four_i(pure_queue(a, e, r), pure_queue(G.add(b, item, B.fresh_age(seen, tock)), e, r), pure_queue(c, e, r), pure_queue(d, e, r), four_1(pure_queue(a, e, r), pure_queue(b, e, r), pure_queue(c, e, r), pure_queue(d, e, r), y), add_pure(b, item, B.fresh_age(seen, tock), e, r, four_2(pure_queue(a, e, r), pure_queue(b, e, r), pure_queue(c, e, r), pure_queue(d, e, r), y), s), four_3(pure_queue(a, e, r), pure_queue(b, e, r), pure_queue(c, e, r), pure_queue(d, e, r), y), four_4(pure_queue(a, e, r), pure_queue(b, e, r), pure_queue(c, e, r), pure_queue(d, e, r), y)))
    case Game.West{}:
      guard_pure(G.lane_ok(c, B.pick4(near, Game.West{})), G.Lanes{seen, a, b, G.add(c, item, B.fresh_age(seen, tock)), d}, e, r, z => four_i(pure_queue(a, e, r), pure_queue(b, e, r), pure_queue(G.add(c, item, B.fresh_age(seen, tock)), e, r), pure_queue(d, e, r), four_1(pure_queue(a, e, r), pure_queue(b, e, r), pure_queue(c, e, r), pure_queue(d, e, r), y), four_2(pure_queue(a, e, r), pure_queue(b, e, r), pure_queue(c, e, r), pure_queue(d, e, r), y), add_pure(c, item, B.fresh_age(seen, tock), e, r, four_3(pure_queue(a, e, r), pure_queue(b, e, r), pure_queue(c, e, r), pure_queue(d, e, r), y), s), four_4(pure_queue(a, e, r), pure_queue(b, e, r), pure_queue(c, e, r), pure_queue(d, e, r), y)))
    case Game.South{}:
      guard_pure(G.lane_ok(d, B.pick4(near, Game.South{})), G.Lanes{seen, a, b, c, G.add(d, item, B.fresh_age(seen, tock))}, e, r, z => four_i(pure_queue(a, e, r), pure_queue(b, e, r), pure_queue(c, e, r), pure_queue(G.add(d, item, B.fresh_age(seen, tock)), e, r), four_1(pure_queue(a, e, r), pure_queue(b, e, r), pure_queue(c, e, r), pure_queue(d, e, r), y), four_2(pure_queue(a, e, r), pure_queue(b, e, r), pure_queue(c, e, r), pure_queue(d, e, r), y), four_3(pure_queue(a, e, r), pure_queue(b, e, r), pure_queue(c, e, r), pure_queue(d, e, r), y), add_pure(d, item, B.fresh_age(seen, tock), e, r, four_4(pure_queue(a, e, r), pure_queue(b, e, r), pure_queue(c, e, r), pure_queue(d, e, r), y), s)))

def none_more(held: +List<Nat>, item: Nat, g: Nat, +n: Yes(Bool.not(Nat.is_eq(item, g))), y: Yes(zero_at(held, g))) -> Yes(zero_at(G.more_at(held, item), g)):
  match held item g:
    case Nil{} item g:
      y
    case Con{h, t} 0n 0n:
      Empty.absurd(Yes(False{}), M.clash(n))
    case Con{h, t} 0n 1n+q:
      y
    case Con{h, t} 1n+p 0n:
      y
    case Con{h, t} 1n+p 1n+q:
      none_more(t, p, q, n, y)

def same_more(held: +List<Nat>, item: Nat, g: Nat, +v: Nat, +n: Yes(Bool.not(Nat.is_eq(item, g))), y: Yes(Nat.is_eq(G.nth0(held, g), v))) -> Yes(Nat.is_eq(G.nth0(G.more_at(held, item), g), v)):
  match held item g:
    case Nil{} item g:
      y
    case Con{h, t} 0n 0n:
      Empty.absurd(Yes(Nat.is_eq(1n+h, v)), M.clash(n))
    case Con{h, t} 0n 1n+q:
      y
    case Con{h, t} 1n+p 0n:
      y
    case Con{h, t} 1n+p 1n+q:
      same_more(t, p, q, v, n, y)

def more_none(+held: +List<Nat>, +item: Nat, +e: Env, +r: Rule, y: Yes(none_of(held, e, r)), +s: Yes(sends(e, r, item))) -> Yes(none_of(G.more_at(held, item), e, r)):
  +a = {Bool.not(strict(r)) : Bool}
  +b = {zero_at(held, bad(e)) : Bool}
  +n = {Bool.not(Nat.is_eq(item, bad(e))) : Bool}
  +c = {zero_at(G.more_at(held, item), bad(e)) : Bool}
  T.either(a, b, Yes(Bool.or(a, c)), y, z => T.or_l(a, c, z), +z => T.either(a, n, Yes(Bool.or(a, c)), s, x => T.or_l(a, c, x), x => T.or_r(a, c, none_more(held, item, bad(e), x, z))))

def tray_pure(ok: Bool, +item: Nat, +count: Nat, +cool: Nat, +warm: Nat, +turn: Nat, +e: Env, +r: Rule, s: Yes(sends(e, r, item))) -> Pure(G.tray_in(ok, item, count, cool, warm, turn), e, r):
  match ok:
    case True{}:
      s
    case False{}:
      Unit{}

def take_pure(part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool, +e: Env, +r: Rule, +h: Pure(cell, e, r), +s: Yes(sends(e, r, item))) ->
    Pure(G.take(part, cell, dir, f, item, tock), e, r):
  match part:
    case Some{G.Track{speed, +armored, +rot, front, aligned}}:
      match cell:
        case Some{G.Belt{+load, +low, nap}}:
          belt_take_pure(M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low, e, r, h, s)
        case None{}:
          Unit{}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          Unit{}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          Unit{}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          Unit{}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          Unit{}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          Unit{}
        case Some{G.Lift{+tm, +ls, +pp}}:
          Unit{}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          Unit{}
        case Some{G.Still{}}:
          Unit{}
    case Some{G.Oven{powered, late, gain, full, near}}:
      match cell:
        case Some{G.Craft{+m, +held, +p, +turn}}:
          +a = {good_maker(m, e) : Bool}
          guard_pure(Bool.and(G.needed(G.nth0(G.needs_of(m), item)), Nat.is_lt(G.nth0(held, item), G.cap_of(m))), G.Craft{m, G.more_at(held, item), p, turn}, e, r,
            n => R.and_i(a, none_of(G.more_at(held, item), e, r), R.and_l(a, none_of(held, e, r), h), more_none(held, item, e, r, R.and_r(a, none_of(held, e, r), h), s)))
        case None{}:
          Unit{}
        case Some{G.Belt{+load, +low, +nap}}:
          Unit{}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          Unit{}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          Unit{}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          Unit{}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          Unit{}
        case Some{G.Lift{+tm, +ls, +pp}}:
          Unit{}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          Unit{}
        case Some{G.Still{}}:
          Unit{}
    case Some{G.Hub{near}}:
      match cell:
        case Some{G.Held{+held, from, gate, age, +turns}}:
          hub_take_pure(held, f, item, turns, e, r, s)
        case None{}:
          Unit{}
        case Some{G.Belt{+load, +low, +nap}}:
          Unit{}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          Unit{}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          Unit{}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          Unit{}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          Unit{}
        case Some{G.Lift{+tm, +ls, +pp}}:
          Unit{}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          Unit{}
        case Some{G.Still{}}:
          Unit{}
    case Some{G.Cross{+near}}:
      match cell:
        case Some{G.Lanes{+sn, +a, +b, +c, +d}}:
          cross_take_pure(near, sn, a, b, c, d, dir, item, tock, e, r, h, s)
        case None{}:
          Unit{}
        case Some{G.Belt{+load, +low, +nap}}:
          Unit{}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          Unit{}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          Unit{}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          Unit{}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          Unit{}
        case Some{G.Lift{+tm, +ls, +pp}}:
          Unit{}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          Unit{}
        case Some{G.Still{}}:
          Unit{}
    case Some{G.Span{phase, powered, +to, open, near}}:
      match cell:
        case Some{G.Stock{+held, +tk, +turn, +buffer, +count, +had}}:
          guard_pure(Bool.and(Nat.is_lt(G.sum(held), 10n), Bool.or(B.link_of(f), B.not_ahead(to, dir))), G.Stock{G.more_at(held, item), tk, turn, buffer, count, had}, e, r,
            n => R.and_i(none_of(G.more_at(held, item), e, r), pure_queue(buffer, e, r), more_none(held, item, e, r, R.and_l(none_of(held, e, r), pure_queue(buffer, e, r), h), s), R.and_r(none_of(held, e, r), pure_queue(buffer, e, r), h)))
        case None{}:
          Unit{}
        case Some{G.Belt{+load, +low, +nap}}:
          Unit{}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          Unit{}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          Unit{}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          Unit{}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          Unit{}
        case Some{G.Lift{+tm, +ls, +pp}}:
          Unit{}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          Unit{}
        case Some{G.Still{}}:
          Unit{}
    case Some{G.Stack{+dock, +front, near}}:
      match cell:
        case Some{G.Tray{+last, +count, full, +cool, +warm, +turn}}:
          tray_pure(Bool.and(B.loads(dock), Bool.and(Nat.is_eq(warm, 0n), Bool.and(Bool.or(Nat.is_eq(count, 0n), G.is_item(last, item)), Bool.and(Nat.is_lt(count, 10n), Bool.not(B.is_place(front, B.index_of(f))))))),
            item, count, cool, warm, turn, e, r, s)
        case None{}:
          Unit{}
        case Some{G.Belt{+load, +low, +nap}}:
          Unit{}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          Unit{}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          Unit{}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          Unit{}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          Unit{}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          Unit{}
        case Some{G.Lift{+tm, +ls, +pp}}:
          Unit{}
        case Some{G.Still{}}:
          Unit{}
    case None{}:
      Unit{}
    case Some{G.Gate{+kd, +it, +nr}}:
      Unit{}
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
      Unit{}
    case Some{G.Sink{+gl}}:
      Unit{}
    case Some{G.Fixed{}}:
      Unit{}

# A shut block takes nothing.
def shut_take(part: Maybe<&2, G.Part>, +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool, +q: Rule, +e: Env, y: Yes(shut(part))) -> FitsAt(q, G.take(part, cell, dir, f, item, tock), e):
  match part:
    case None{}:
      Unit{}
    case Some{G.Lifter{a, b, c, d, g}}:
      Unit{}
    case Some{G.Fixed{}}:
      Unit{}
    case None{}:
      Empty.absurd(FitsAt(q, G.take(None{}, cell, dir, f, item, tock), e), M.clash(y))
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
      Empty.absurd(FitsAt(q, G.take(Some{G.Track{sp, ar, ro, fr, al}}, cell, dir, f, item, tock), e), M.clash(y))
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
      Empty.absurd(FitsAt(q, G.take(Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, tock), e), M.clash(y))
    case Some{G.Hub{+nr}}:
      Empty.absurd(FitsAt(q, G.take(Some{G.Hub{nr}}, cell, dir, f, item, tock), e), M.clash(y))
    case Some{G.Cross{+nr}}:
      Empty.absurd(FitsAt(q, G.take(Some{G.Cross{nr}}, cell, dir, f, item, tock), e), M.clash(y))
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      Empty.absurd(FitsAt(q, G.take(Some{G.Span{ph, pw, tt, op, nr}}, cell, dir, f, item, tock), e), M.clash(y))
    case Some{G.Gate{+kd, +it, +nr}}:
      Empty.absurd(FitsAt(q, G.take(Some{G.Gate{kd, it, nr}}, cell, dir, f, item, tock), e), M.clash(y))
    case Some{G.Stack{+dk, +fr, +nr}}:
      Empty.absurd(FitsAt(q, G.take(Some{G.Stack{dk, fr, nr}}, cell, dir, f, item, tock), e), M.clash(y))
    case Some{G.Sink{+gl}}:
      Empty.absurd(FitsAt(q, G.take(Some{G.Sink{gl}}, cell, dir, f, item, tock), e), M.clash(y))

def or_false(a: Bool, y: Yes(Bool.or(a, False{}))) -> Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      y

# ---- A machine that hasn't made anything yet ----

def is_zero(n: Nat, y: Yes(Bool.not(G.needed(n)))) -> Yes(Nat.is_eq(n, 0n)):
  match n:
    case 0n:
      {==}
    case 1n+p:
      Empty.absurd(Yes(False{}), M.clash(y))

def more_some(held: +List<Nat>, item: Nat, x: Nat, y: Yes(G.needed(G.nth0(held, x)))) -> Yes(G.needed(G.nth0(G.more_at(held, item), x))):
  match held item x:
    case Nil{} item x:
      y
    case Con{h, t} 0n 0n:
      {==}
    case Con{h, t} 0n 1n+q:
      y
    case Con{h, t} 1n+p 0n:
      y
    case Con{h, t} 1n+p 1n+q:
      more_some(t, p, q, y)

def some_more(+a: Bool, +held: +List<Nat>, +item: Nat, +x: Nat, y: Yes(some_if(a, G.nth0(held, x)))) -> Yes(some_if(a, G.nth0(G.more_at(held, item), x))):
  +n = {Bool.not(a) : Bool}
  +u = {G.needed(G.nth0(held, x)) : Bool}
  +v = {G.needed(G.nth0(G.more_at(held, item), x)) : Bool}
  T.either(n, u, Yes(Bool.or(n, v)), y, z => T.or_l(n, v, z), z => T.or_r(n, v, more_some(held, item, x, z)))

# An item that is needed isn't the goal.
def needs_other(+m: G.Maker, +item: Nat, +gl: Nat, +c: Bool, +n: Yes(Bool.and(G.needed(G.nth0(G.needs_of(m), item)), c)), +y: Yes(Bool.not(G.needed(G.nth0(G.needs_of(m), gl))))) -> Yes(Bool.not(Nat.is_eq(item, gl))):
  +a = {G.needed(G.nth0(G.needs_of(m), item)) : Bool}
  T.not_i(Nat.is_eq(item, gl), +z => R.not_both(G.needed(G.nth0(G.needs_of(m), gl)), (%A.eq_of_is_eq(item, gl, z) : Yes(G.needed(G.nth0(G.needs_of(m), _))) R.and_l(a, c, n)), y))


def fresh_i(+m: G.Maker, +held: +List<Nat>, +q: U32, +turn: Nat, +rs: +List<Rule>, +gl: Nat, +g: Nat, +x: Nat, +y: Nat, +m2: G.Maker, +ho: Maybe<&2, Tally>, +p: U32, +n: Nat, +a: Bool, +b: Bool,
    fa: Yes(L.same_maker(m, m2)), fb: Yes(Nat.is_eq(G.makes_of(m), gl)), fc: Yes(Bool.not(G.needed(G.nth0(G.needs_of(m), gl)))), fd: Yes(U32.is_eq(q, p)), fe: Yes(Nat.is_eq(G.nth0(held, gl), n)), ff: Yes(some_if(a, G.nth0(held, x))), fg: Yes(some_if(b, G.nth0(held, y)))) -> Yes(fresh(G.Craft{m, held, q, turn}, Env{rs, gl, g, x, y, m2, ho}, p, n, a, b)):
  R.and_i(Bool.and(L.same_maker(m, m2), Bool.and(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl))))), Bool.and(Bool.and(U32.is_eq(q, p), Nat.is_eq(G.nth0(held, gl), n)), Bool.and(some_if(a, G.nth0(held, x)), some_if(b, G.nth0(held, y)))),
    R.and_i(L.same_maker(m, m2), Bool.and(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl)))), fa, R.and_i(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl))), fb, fc)),
    R.and_i(Bool.and(U32.is_eq(q, p), Nat.is_eq(G.nth0(held, gl), n)), Bool.and(some_if(a, G.nth0(held, x)), some_if(b, G.nth0(held, y))), R.and_i(U32.is_eq(q, p), Nat.is_eq(G.nth0(held, gl), n), fd, fe), R.and_i(some_if(a, G.nth0(held, x)), some_if(b, G.nth0(held, y)), ff, fg)))

def fresh_more(+m: G.Maker, +held: +List<Nat>, +q: U32, +turn: Nat, e: Env, +p: U32, +n: Nat, +a: Bool, +b: Bool, +item: Nat, +c: Bool, +h: Yes(fresh(G.Craft{m, held, q, turn}, e, p, n, a, b)), +nn: Yes(Bool.and(G.needed(G.nth0(G.needs_of(m), item)), c))) ->
    Yes(fresh(G.Craft{m, G.more_at(held, item), q, turn}, e, p, n, a, b)):
  match e:
    case Env{+rs, +gl, +g, +x, +y, +m2, +ho}:
      +l = {R.and_l(Bool.and(L.same_maker(m, m2), Bool.and(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl))))), Bool.and(Bool.and(U32.is_eq(q, p), Nat.is_eq(G.nth0(held, gl), n)), Bool.and(some_if(a, G.nth0(held, x)), some_if(b, G.nth0(held, y)))), h) : Yes(Bool.and(L.same_maker(m, m2), Bool.and(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl))))))}
      +w = {R.and_r(Bool.and(L.same_maker(m, m2), Bool.and(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl))))), Bool.and(Bool.and(U32.is_eq(q, p), Nat.is_eq(G.nth0(held, gl), n)), Bool.and(some_if(a, G.nth0(held, x)), some_if(b, G.nth0(held, y)))), h) : Yes(Bool.and(Bool.and(U32.is_eq(q, p), Nat.is_eq(G.nth0(held, gl), n)), Bool.and(some_if(a, G.nth0(held, x)), some_if(b, G.nth0(held, y)))))}
      +l2 = {R.and_r(L.same_maker(m, m2), Bool.and(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl)))), l) : Yes(Bool.and(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl)))))}
      +w1 = {R.and_l(Bool.and(U32.is_eq(q, p), Nat.is_eq(G.nth0(held, gl), n)), Bool.and(some_if(a, G.nth0(held, x)), some_if(b, G.nth0(held, y))), w) : Yes(Bool.and(U32.is_eq(q, p), Nat.is_eq(G.nth0(held, gl), n)))}
      +w2 = {R.and_r(Bool.and(U32.is_eq(q, p), Nat.is_eq(G.nth0(held, gl), n)), Bool.and(some_if(a, G.nth0(held, x)), some_if(b, G.nth0(held, y))), w) : Yes(Bool.and(some_if(a, G.nth0(held, x)), some_if(b, G.nth0(held, y))))}
      fresh_i(m, G.more_at(held, item), q, turn, rs, gl, g, x, y, m2, ho, p, n, a, b, R.and_l(L.same_maker(m, m2), Bool.and(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl)))), l), R.and_l(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl))), l2), R.and_r(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl))), l2), R.and_l(U32.is_eq(q, p), Nat.is_eq(G.nth0(held, gl), n), w1),
        same_more(held, item, gl, n, needs_other(m, item, gl, c, nn, R.and_r(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl))), l2)), R.and_r(U32.is_eq(q, p), Nat.is_eq(G.nth0(held, gl), n), w1)), some_more(a, held, item, x, R.and_l(some_if(a, G.nth0(held, x)), some_if(b, G.nth0(held, y)), w2)), some_more(b, held, item, y, R.and_r(some_if(a, G.nth0(held, x)), some_if(b, G.nth0(held, y)), w2)))

def fresh_guard(ok: Bool, +c: G.Cell, +e: Env, +p: U32, +n: Nat, +a: Bool, +b: Bool, f: Yes(ok) -> Yes(fresh(c, e, p, n, a, b))) -> FitsAt(Fresh{p, n, a, b}, G.guard(ok, c), e):
  match ok:
    case True{}:
      f({==})
    case False{}:
      Unit{}

def take_fresh(cell: Maybe<&2, G.Cell>, part: Maybe<&2, G.Part>, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool, +e: Env, +p: U32, +n: Nat, +a: Bool, +b: Bool, +h: FitsAt(Fresh{p, n, a, b}, cell, e)) -> FitsAt(Fresh{p, n, a, b}, G.take(part, cell, dir, f, item, tock), e):
  match cell:
    case None{}:
      match part:
        case None{}:
          Unit{}
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          Unit{}
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          Unit{}
        case Some{G.Hub{+nr}}:
          Unit{}
        case Some{G.Cross{+nr}}:
          Unit{}
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          Unit{}
        case Some{G.Gate{+kd, +it, +nr}}:
          Unit{}
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          Unit{}
        case Some{G.Stack{+dk, +fr, +nr}}:
          Unit{}
        case Some{G.Sink{+gl}}:
          Unit{}
        case Some{G.Fixed{}}:
          Unit{}
    case Some{G.Craft{+m, +held, +q, +turn}}:
      match part:
        case Some{G.Oven{powered, late, gain, full, near}}:
          fresh_guard(Bool.and(G.needed(G.nth0(G.needs_of(m), item)), Nat.is_lt(G.nth0(held, item), G.cap_of(m))), G.Craft{m, G.more_at(held, item), q, turn}, e, p, n, a, b,
            z => fresh_more(m, held, q, turn, e, p, n, a, b, item, Nat.is_lt(G.nth0(held, item), G.cap_of(m)), h, z))
        case None{}:
          Unit{}
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          Unit{}
        case Some{G.Hub{+nr}}:
          Unit{}
        case Some{G.Cross{+nr}}:
          Unit{}
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          Unit{}
        case Some{G.Gate{+kd, +it, +nr}}:
          Unit{}
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          Unit{}
        case Some{G.Stack{+dk, +fr, +nr}}:
          Unit{}
        case Some{G.Sink{+gl}}:
          Unit{}
        case Some{G.Fixed{}}:
          Unit{}
    case Some{G.Belt{+load, +low, +nap} }:
      Empty.absurd(FitsAt(Fresh{p, n, a, b}, G.take(part, Some{G.Belt{load, low, nap}}, dir, f, item, tock), e), M.clash(h))
    case Some{G.Held{+it, +fr, +gt, +ag, +ts} }:
      Empty.absurd(FitsAt(Fresh{p, n, a, b}, G.take(part, Some{G.Held{it, fr, gt, ag, ts}}, dir, f, item, tock), e), M.clash(h))
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1} }:
      Empty.absurd(FitsAt(Fresh{p, n, a, b}, G.take(part, Some{G.Lanes{sn, e1, n1, w1, s1}}, dir, f, item, tock), e), M.clash(h))
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} }:
      Empty.absurd(FitsAt(Fresh{p, n, a, b}, G.take(part, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, dir, f, item, tock), e), M.clash(h))
    case Some{G.Flips{+e1, +n1, +w1, +s1} }:
      Empty.absurd(FitsAt(Fresh{p, n, a, b}, G.take(part, Some{G.Flips{e1, n1, w1, s1}}, dir, f, item, tock), e), M.clash(h))
    case Some{G.Lift{+tm, +ls, +pp} }:
      Empty.absurd(FitsAt(Fresh{p, n, a, b}, G.take(part, Some{G.Lift{tm, ls, pp}}, dir, f, item, tock), e), M.clash(h))
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} }:
      Empty.absurd(FitsAt(Fresh{p, n, a, b}, G.take(part, Some{G.Tray{ls, ct, fl, cl, wm, tn}}, dir, f, item, tock), e), M.clash(h))
    case Some{G.Still{} }:
      Empty.absurd(FitsAt(Fresh{p, n, a, b}, G.take(part, Some{G.Still{}}, dir, f, item, tock), e), M.clash(h))

# Rules that say what a block may hold.
def calm(r: Rule) -> Bool:
  match r:
    case Heavy{hk, hv}:
      False{}
    case Bin{}:
      False{}
    case Same{c}:
      False{}
    case Dead{c}:
      False{}
    case Wall{c, wc}:
      False{}
    case Fresh{p, n, a, b}:
      False{}
    case o:
      True{}

def to_fits(q: Rule, +c: G.Cell, +e: Env, +k: Yes(calm(q)), y: Yes(pure(c, e, q))) -> Fits(q, c, e):
  match q:
    case Any{}:
      y
    case Lacks{}:
      y
    case Picks{}:
      y
    case Den{}:
      y
    case Free{}:
      y
    case Near{}:
      y
    case Heavy{+hk, +hv}:
      Empty.absurd(Le(hv, H.heft(hk, c)), M.clash(k))
    case Mixer{}:
      y
    case Bin{}:
      Empty.absurd(Yes(is_still(c)), M.clash(k))
    case Same{d}:
      Empty.absurd({c == d : G.Cell}, M.clash(k))
    case Dead{d}:
      Empty.absurd(Two({c == d : G.Cell}, Yes(is_dull(d))), M.clash(k))
    case Wall{d, wd}:
      Empty.absurd({c == wd : G.Cell}, M.clash(k))
    case Fresh{p, n, a, b}:
      Empty.absurd(Yes(fresh(c, e, p, n, a, b)), M.clash(k))

def of_fits(q: Rule, +c: G.Cell, +e: Env, +k: Yes(calm(q)), y: Fits(q, c, e)) -> Yes(pure(c, e, q)):
  match q:
    case Any{}:
      y
    case Lacks{}:
      y
    case Picks{}:
      y
    case Den{}:
      y
    case Free{}:
      y
    case Near{}:
      y
    case Heavy{+hk, +hv}:
      Empty.absurd(Yes(pure(c, e, Heavy{hk, hv})), M.clash(k))
    case Mixer{}:
      y
    case Bin{}:
      Empty.absurd(Yes(pure(c, e, Bin{})), M.clash(k))
    case Same{+d}:
      Empty.absurd(Yes(pure(c, e, Same{d})), M.clash(k))
    case Dead{+d}:
      Empty.absurd(Yes(pure(c, e, Dead{d})), M.clash(k))
    case Wall{+d, +wd}:
      Empty.absurd(Yes(pure(c, e, Wall{d, wd})), M.clash(k))
    case Fresh{+p, +n, +a, +b}:
      Empty.absurd(Yes(pure(c, e, Fresh{p, n, a, b})), M.clash(k))

def pure_at(+q: Rule, c: Maybe<&2, G.Cell>, +e: Env, +k: Yes(calm(q)), y: Pure(c, e, q)) -> FitsAt(q, c, e):
  match c:
    case None{}:
      Unit{}
    case Some{+d}:
      to_fits(q, d, e, k, y)

def at_pure(+q: Rule, c: Maybe<&2, G.Cell>, +e: Env, +k: Yes(calm(q)), y: FitsAt(q, c, e)) -> Pure(c, e, q):
  match c:
    case None{}:
      Unit{}
    case Some{+d}:
      of_fits(q, d, e, k, y)

def still_take(cell: Maybe<&2, G.Cell>, part: Maybe<&2, G.Part>, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool, +e: Env, h: FitsAt(Bin{}, cell, e)) -> FitsAt(Bin{}, G.take(part, cell, dir, f, item, tock), e):
  match cell:
    case None{}:
      match part:
        case None{}:
          Unit{}
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          Unit{}
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          Unit{}
        case Some{G.Hub{+nr}}:
          Unit{}
        case Some{G.Cross{+nr}}:
          Unit{}
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          Unit{}
        case Some{G.Gate{+kd, +it, +nr}}:
          Unit{}
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          Unit{}
        case Some{G.Stack{+dk, +fr, +nr}}:
          Unit{}
        case Some{G.Sink{+gl}}:
          Unit{}
        case Some{G.Fixed{}}:
          Unit{}
    case Some{G.Still{}}:
      match part:
        case None{}:
          Unit{}
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          Unit{}
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          Unit{}
        case Some{G.Hub{+nr}}:
          Unit{}
        case Some{G.Cross{+nr}}:
          Unit{}
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          Unit{}
        case Some{G.Gate{+kd, +it, +nr}}:
          Unit{}
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          Unit{}
        case Some{G.Stack{+dk, +fr, +nr}}:
          Unit{}
        case Some{G.Sink{+gl}}:
          Unit{}
        case Some{G.Fixed{}}:
          Unit{}
    case Some{G.Belt{+load, +low, +nap} }:
      Empty.absurd(FitsAt(Bin{}, G.take(part, Some{G.Belt{load, low, nap}}, dir, f, item, tock), e), M.clash(h))
    case Some{G.Craft{+mk, +hd, +pg, +tn} }:
      Empty.absurd(FitsAt(Bin{}, G.take(part, Some{G.Craft{mk, hd, pg, tn}}, dir, f, item, tock), e), M.clash(h))
    case Some{G.Held{+it, +fr, +gt, +ag, +ts} }:
      Empty.absurd(FitsAt(Bin{}, G.take(part, Some{G.Held{it, fr, gt, ag, ts}}, dir, f, item, tock), e), M.clash(h))
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1} }:
      Empty.absurd(FitsAt(Bin{}, G.take(part, Some{G.Lanes{sn, e1, n1, w1, s1}}, dir, f, item, tock), e), M.clash(h))
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} }:
      Empty.absurd(FitsAt(Bin{}, G.take(part, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, dir, f, item, tock), e), M.clash(h))
    case Some{G.Flips{+e1, +n1, +w1, +s1} }:
      Empty.absurd(FitsAt(Bin{}, G.take(part, Some{G.Flips{e1, n1, w1, s1}}, dir, f, item, tock), e), M.clash(h))
    case Some{G.Lift{+tm, +ls, +pp} }:
      Empty.absurd(FitsAt(Bin{}, G.take(part, Some{G.Lift{tm, ls, pp}}, dir, f, item, tock), e), M.clash(h))
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} }:
      Empty.absurd(FitsAt(Bin{}, G.take(part, Some{G.Tray{ls, ct, fl, cl, wm, tn}}, dir, f, item, tock), e), M.clash(h))

def to_least(c: Maybe<&2, G.Cell>, +e: Env, +hk: FF.Orb, +hv: Nat, h: FitsAt(Heavy{hk, hv}, c, e)) -> H.AtLeast(hk, hv, c):
  match c:
    case None{}:
      Unit{}
    case Some{+d}:
      h

def of_least(c: Maybe<&2, G.Cell>, +e: Env, +hk: FF.Orb, +hv: Nat, h: H.AtLeast(hk, hv, c)) -> FitsAt(Heavy{hk, hv}, c, e):
  match c:
    case None{}:
      Unit{}
    case Some{+d}:
      h

def oven_none(p: G.Part, c: G.Cell, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool, h: Yes(is_dull(c)), z: Yes(is_oven(p))) -> {G.take(Some{p}, Some{c}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}:
  match p:
    case G.Oven{powered, late, gain, full, near}:
      match c:
        case G.Craft{+k, +held, +q, +turn}:
          Empty.absurd({G.oven_take(k, held, q, turn, item) == None{} : Maybe<&2, G.Cell>}, M.clash(h))
        case G.Belt{+load, +low, +nap}:
          {==}
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          {==}
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          {==}
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          {==}
        case G.Flips{+e1, +n1, +w1, +s1}:
          {==}
        case G.Lift{+tm, +ls, +pp}:
          {==}
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          {==}
        case G.Still{}:
          {==}
    case G.Track{+sp, +ar, +ro, +fr, +al}:
      Empty.absurd({G.take(Some{G.Track{sp, ar, ro, fr, al}}, Some{c}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Hub{+nr}:
      Empty.absurd({G.take(Some{G.Hub{nr}}, Some{c}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Cross{+nr}:
      Empty.absurd({G.take(Some{G.Cross{nr}}, Some{c}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Span{+ph, +pw, +tt, +op, +nr}:
      Empty.absurd({G.take(Some{G.Span{ph, pw, tt, op, nr}}, Some{c}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Gate{+kd, +it, +nr}:
      Empty.absurd({G.take(Some{G.Gate{kd, it, nr}}, Some{c}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Lifter{+it, +ks, +gr, +un, +fu}:
      Empty.absurd({G.take(Some{G.Lifter{it, ks, gr, un, fu}}, Some{c}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Stack{+dk, +fr, +nr}:
      Empty.absurd({G.take(Some{G.Stack{dk, fr, nr}}, Some{c}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Sink{+gl}:
      Empty.absurd({G.take(Some{G.Sink{gl}}, Some{c}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Fixed{}:
      Empty.absurd({G.take(Some{G.Fixed{}}, Some{c}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))

def dull_oven(c: G.Cell, d: G.Cell, +o: G.Part, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool, y: Two({c == d : G.Cell}, Yes(is_dull(d))), z: Yes(is_oven(o))) -> {G.take(Some{o}, Some{c}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}:
  (e, h) = y
  oven_none(o, c, dir, f, item, tock, (%Equal.sym(G.Cell, c, d, e) : Yes(is_dull(_)); h), z)

def dead_take(part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool, +d: G.Cell, +parts: +List<G.Part>, +e: Env, h: FitsAt(Dead{d}, cell, e), m: Yes(mind_at(part, parts, e, Dead{d}))) -> FitsAt(Dead{d}, G.take(part, cell, dir, f, item, tock), e):
  match part cell:
    case None{} cell:
      Unit{}
    case Some{G.Sink{g}} cell:
      Empty.absurd(FitsAt(Dead{d}, G.take(Some{G.Sink{g}}, cell, dir, f, item, tock), e), M.clash(m))
    case Some{G.Track{+sp, +ar, +ro, +fr, +al} } None{}:
      Unit{}
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr} } None{}:
      Unit{}
    case Some{G.Hub{+nr} } None{}:
      Unit{}
    case Some{G.Cross{+nr} } None{}:
      Unit{}
    case Some{G.Span{+ph, +pw, +tt, +op, +nr} } None{}:
      Unit{}
    case Some{G.Gate{+kd, +it, +nr} } None{}:
      Unit{}
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu} } None{}:
      Unit{}
    case Some{G.Stack{+dk, +fr, +nr} } None{}:
      Unit{}
    case Some{G.Fixed{} } None{}:
      Unit{}
    case Some{G.Track{+sp, +ar, +ro, +fr, +al} } Some{+c}:
      %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Track{sp, ar, ro, fr, al}}, Some{c}, dir, f, item, tock), None{}, dull_oven(c, d, G.Track{sp, ar, ro, fr, al}, dir, f, item, tock, h, or_false(is_oven(G.Track{sp, ar, ro, fr, al}), m))) : FitsAt(Dead{d}, _, e)
      Unit{}
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr} } Some{+c}:
      %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Oven{pw, lt, gn, fu, nr}}, Some{c}, dir, f, item, tock), None{}, dull_oven(c, d, G.Oven{pw, lt, gn, fu, nr}, dir, f, item, tock, h, or_false(is_oven(G.Oven{pw, lt, gn, fu, nr}), m))) : FitsAt(Dead{d}, _, e)
      Unit{}
    case Some{G.Hub{+nr} } Some{+c}:
      %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Hub{nr}}, Some{c}, dir, f, item, tock), None{}, dull_oven(c, d, G.Hub{nr}, dir, f, item, tock, h, or_false(is_oven(G.Hub{nr}), m))) : FitsAt(Dead{d}, _, e)
      Unit{}
    case Some{G.Cross{+nr} } Some{+c}:
      %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Cross{nr}}, Some{c}, dir, f, item, tock), None{}, dull_oven(c, d, G.Cross{nr}, dir, f, item, tock, h, or_false(is_oven(G.Cross{nr}), m))) : FitsAt(Dead{d}, _, e)
      Unit{}
    case Some{G.Span{+ph, +pw, +tt, +op, +nr} } Some{+c}:
      %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Span{ph, pw, tt, op, nr}}, Some{c}, dir, f, item, tock), None{}, dull_oven(c, d, G.Span{ph, pw, tt, op, nr}, dir, f, item, tock, h, or_false(is_oven(G.Span{ph, pw, tt, op, nr}), m))) : FitsAt(Dead{d}, _, e)
      Unit{}
    case Some{G.Gate{+kd, +it, +nr} } Some{+c}:
      %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Gate{kd, it, nr}}, Some{c}, dir, f, item, tock), None{}, dull_oven(c, d, G.Gate{kd, it, nr}, dir, f, item, tock, h, or_false(is_oven(G.Gate{kd, it, nr}), m))) : FitsAt(Dead{d}, _, e)
      Unit{}
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu} } Some{+c}:
      %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Lifter{it, ks, gr, un, fu}}, Some{c}, dir, f, item, tock), None{}, dull_oven(c, d, G.Lifter{it, ks, gr, un, fu}, dir, f, item, tock, h, or_false(is_oven(G.Lifter{it, ks, gr, un, fu}), m))) : FitsAt(Dead{d}, _, e)
      Unit{}
    case Some{G.Stack{+dk, +fr, +nr} } Some{+c}:
      %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Stack{dk, fr, nr}}, Some{c}, dir, f, item, tock), None{}, dull_oven(c, d, G.Stack{dk, fr, nr}, dir, f, item, tock, h, or_false(is_oven(G.Stack{dk, fr, nr}), m))) : FitsAt(Dead{d}, _, e)
      Unit{}
    case Some{G.Fixed{} } Some{+c}:
      %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Fixed{}}, Some{c}, dir, f, item, tock), None{}, dull_oven(c, d, G.Fixed{}, dir, f, item, tock, h, or_false(is_oven(G.Fixed{}), m))) : FitsAt(Dead{d}, _, e)
      Unit{}

def take_ok(q: Rule, +part: Maybe<&2, G.Part>, +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool, +parts: +List<G.Part>, +e: Env, +h: FitsAt(q, cell, e), +m: Yes(mind_at(part, parts, e, q)), +s: Yes(safe(part, e, q, item))) -> FitsAt(q, G.take(part, cell, dir, f, item, tock), e):
  match q:
    case Any{}:
      pure_at(Any{}, G.take(part, cell, dir, f, item, tock), e, {==}, take_pure(part, cell, dir, f, item, tock, e, Any{}, at_pure(Any{}, cell, e, {==}, h), {==}))
    case Den{}:
      pure_at(Den{}, G.take(part, cell, dir, f, item, tock), e, {==}, take_pure(part, cell, dir, f, item, tock, e, Den{}, at_pure(Den{}, cell, e, {==}, h), {==}))
    case Free{}:
      pure_at(Free{}, G.take(part, cell, dir, f, item, tock), e, {==}, take_pure(part, cell, dir, f, item, tock, e, Free{}, at_pure(Free{}, cell, e, {==}, h), {==}))
    case Near{}:
      pure_at(Near{}, G.take(part, cell, dir, f, item, tock), e, {==}, take_pure(part, cell, dir, f, item, tock, e, Near{}, at_pure(Near{}, cell, e, {==}, h), {==}))
    case Heavy{+hk, +hv}:
      of_least(G.take(part, cell, dir, f, item, tock), e, hk, hv, H.take_more(hk, hv, part, cell, dir, f, item, tock, to_least(cell, e, hk, hv, h)))
    case Lacks{}:
      T.either(shut(part), Bool.not(Nat.is_eq(item, bad(e))), FitsAt(Lacks{}, G.take(part, cell, dir, f, item, tock), e), s, z => shut_take(part, cell, dir, f, item, tock, Lacks{}, e, z),
        z => pure_at(Lacks{}, G.take(part, cell, dir, f, item, tock), e, {==}, take_pure(part, cell, dir, f, item, tock, e, Lacks{}, at_pure(Lacks{}, cell, e, {==}, h), z)))
    case Bin{}:
      still_take(cell, part, dir, f, item, tock, e, h)
    case Picks{}:
      shut_take(part, cell, dir, f, item, tock, Picks{}, e, or_false(shut(part), s))
    case Mixer{}:
      shut_take(part, cell, dir, f, item, tock, Mixer{}, e, or_false(shut(part), s))
    case Same{+c}:
      shut_take(part, cell, dir, f, item, tock, Same{c}, e, or_false(shut(part), s))
    case Dead{+c}:
      dead_take(part, cell, dir, f, item, tock, c, parts, e, h, m)
    case Wall{+c, +wc}:
      shut_take(part, cell, dir, f, item, tock, Wall{c, wc}, e, or_false(shut(part), s))
    case Fresh{+p, +n, +a, +b}:
      take_fresh(cell, part, dir, f, item, tock, e, p, n, a, b, h)


# ---- Handing over ----

def pick_clear(near: B.Four, d: Game.Rot, +parts: +List<G.Part>, +e: Env, +r: Rule, +y: Yes(clear_four(near, parts, e, r))) -> Yes(clear(parts, e, r, B.pick4(near, d))):
  match near d:
    case B.Four{+a, +b, +c, +d} Game.East{}:
      four_1(clear(parts, e, r, a), clear(parts, e, r, b), clear(parts, e, r, c), clear(parts, e, r, d), y)
    case B.Four{+a, +b, +c, +d} Game.North{}:
      four_2(clear(parts, e, r, a), clear(parts, e, r, b), clear(parts, e, r, c), clear(parts, e, r, d), y)
    case B.Four{+a, +b, +c, +d} Game.West{}:
      four_3(clear(parts, e, r, a), clear(parts, e, r, b), clear(parts, e, r, c), clear(parts, e, r, d), y)
    case B.Four{+a, +b, +c, +d} Game.South{}:
      four_4(clear(parts, e, r, a), clear(parts, e, r, b), clear(parts, e, r, c), clear(parts, e, r, d), y)

def none_safe(+parts: +List<G.Part>, +e: Env, +item: Nat) -> Yes(safe(G.part_at(parts, None{}), e, rule_at(e, None{}), item)):
  {==}

def target_safe(+near: B.Four, p: B.Pick, +parts: +List<G.Part>, +e: Env, +r: Rule, +item: Nat, +y: Yes(clear_four(near, parts, e, r)), +s: Yes(sends(e, r, item))) ->
    Yes(safe(G.part_at(parts, B.target(near, p)), e, rule_at(e, B.target(near, p)), item)):
  match p:
    case B.Stay{}:
      {==}
    case B.Go{+turn, flip}:
      clear_safe(parts, e, r, B.pick4(near, turn), item, pick_clear(near, turn, parts, e, r, y), s)

def toggle_fits(q: Rule, f: B.Sides, d: Game.Rot, +a: Bool, +b: Bool, +c: Bool, +g: Bool, +e: Env, +item: Nat, h: Fits(q, G.Flips{a, b, c, g}, e), s: Yes(allows(e, q, item)), l: Yes(Bool.not(is_dead(q)))) -> Fits(q, G.toggle(f, d), e):
  match q f d:
    case Any{} B.Sides{x, y, z, w} Game.East{}:
      {==}
    case Any{} B.Sides{x, y, z, w} Game.North{}:
      {==}
    case Any{} B.Sides{x, y, z, w} Game.West{}:
      {==}
    case Any{} B.Sides{x, y, z, w} Game.South{}:
      {==}
    case Lacks{} B.Sides{x, y, z, w} Game.East{}:
      {==}
    case Lacks{} B.Sides{x, y, z, w} Game.North{}:
      {==}
    case Lacks{} B.Sides{x, y, z, w} Game.West{}:
      {==}
    case Lacks{} B.Sides{x, y, z, w} Game.South{}:
      {==}
    case Den{} B.Sides{x, y, z, w} Game.East{}:
      {==}
    case Free{} B.Sides{x, y, z, w} Game.East{}:
      {==}
    case Near{} B.Sides{x, y, z, w} Game.East{}:
      {==}
    case Heavy{+hk, +hv} B.Sides{x, y, z, w} Game.East{}:
      h
    case Den{} B.Sides{x, y, z, w} Game.North{}:
      {==}
    case Free{} B.Sides{x, y, z, w} Game.North{}:
      {==}
    case Near{} B.Sides{x, y, z, w} Game.North{}:
      {==}
    case Heavy{+hk, +hv} B.Sides{x, y, z, w} Game.North{}:
      h
    case Den{} B.Sides{x, y, z, w} Game.West{}:
      {==}
    case Free{} B.Sides{x, y, z, w} Game.West{}:
      {==}
    case Near{} B.Sides{x, y, z, w} Game.West{}:
      {==}
    case Heavy{+hk, +hv} B.Sides{x, y, z, w} Game.West{}:
      h
    case Den{} B.Sides{x, y, z, w} Game.South{}:
      {==}
    case Free{} B.Sides{x, y, z, w} Game.South{}:
      {==}
    case Near{} B.Sides{x, y, z, w} Game.South{}:
      {==}
    case Heavy{+hk, +hv} B.Sides{x, y, z, w} Game.South{}:
      h
    case Picks{} f d:
      Empty.absurd(Fits(Picks{}, G.toggle(f, d), e), M.clash(s))
    case Bin{} f d:
      Empty.absurd(Fits(Bin{}, G.toggle(f, d), e), M.clash(h))
    case Mixer{} f d:
      Empty.absurd(Fits(Mixer{}, G.toggle(f, d), e), M.clash(s))
    case Same{+k} f d:
      Empty.absurd(Fits(Same{k}, G.toggle(f, d), e), M.clash(s))
    case Dead{+k} f d:
      Empty.absurd(Fits(Dead{k}, G.toggle(f, d), e), M.clash(l))
    case Wall{+k, +wk} f d:
      Empty.absurd(Fits(Wall{k, wk}, G.toggle(f, d), e), M.clash(s))
    case Fresh{+k, +l, +n, +m} f d:
      Empty.absurd(Fits(Fresh{k, l, n, m}, G.toggle(f, d), e), M.clash(h))

def gate_live(q: Rule, +p: G.Part, +m: Bool, +no: Yes(Bool.not(is_oven(p))), y: Yes(Bool.or(skips(q, p), Bool.and(Bool.not(is_wall(q)), m)))) -> Yes(Bool.not(is_dead(q))):
  match q:
    case Dead{+c}:
      Empty.absurd(Yes(False{}), R.not_both(is_oven(p), or_false(is_oven(p), y), no))
    case Any{}:
      {==}
    case Lacks{}:
      {==}
    case Picks{}:
      {==}
    case Den{}:
      {==}
    case Free{}:
      {==}
    case Near{}:
      {==}
    case Heavy{+hk, +hv}:
      {==}
    case Bin{}:
      {==}
    case Mixer{}:
      {==}
    case Same{+c}:
      {==}
    case Wall{+d, +c}:
      {==}
    case Fresh{+p1, +n1, +a1, +b1}:
      {==}

def flip_ok(+me: Maybe<&2, Nat>, p: B.Pick, +a: Bool, +b: Bool, +c: Bool, +g: Bool, +w: G.Work, +e: Env, +item: Nat, +h: Fits(rule_at(e, me), G.Flips{a, b, c, g}, e), +s: Yes(allows(e, rule_at(e, me), item)), +l: Yes(Bool.not(is_dead(rule_at(e, me)))), +y: Good(w, e)) ->
    Good(G.flip(me, p, B.Sides{a, b, c, g}, w), e):
  match p:
    case B.Go{turn, Some{+d}}:
      stored_ok(Some{G.toggle(B.Sides{a, b, c, g}, d)}, False{}, me, w, e, y, toggle_fits(rule_at(e, me), B.Sides{a, b, c, g}, d, a, b, c, g, e, item, h, s, l))
    case B.Go{turn, None{}}:
      y
    case B.Stay{}:
      y

# What is handed on is handed on by the rules.
def not_skipped(q: Rule, +pt: G.Part, +m: Bool, +a: Bool, +b: Bool, +c: Bool, +g: Bool, +item: Nat, +e: Env, h: Fits(q, G.Flips{a, b, c, g}, e), s: Yes(allows(e, q, item)), +no: Yes(Bool.not(is_oven(pt))), y: Yes(Bool.or(skips(q, pt), Bool.and(Bool.not(is_wall(q)), m)))) -> Yes(m):
  match q:
    case Any{}:
      y
    case Lacks{}:
      y
    case Picks{}:
      y
    case Den{}:
      y
    case Free{}:
      y
    case Near{}:
      y
    case Heavy{+hk, +hv}:
      y
    case Bin{}:
      y
    case Mixer{}:
      y
    case Same{k}:
      Empty.absurd(Yes(m), M.clash(s))
    case Dead{k}:
      Empty.absurd(Yes(m), R.not_both(is_oven(pt), or_false(is_oven(pt), y), no))
    case Wall{k, wk}:
      Empty.absurd(Yes(m), M.clash(s))
    case Fresh{k, l, n, o}:
      Empty.absurd(Yes(m), M.clash(h))

def not_same(q: Rule, +l: Bool, +item: Nat, +e: Env, s: Yes(allows(e, q, item)), y: Yes(Bool.or(l, is_same(q)))) -> Yes(l):
  match q:
    case Same{k}:
      Empty.absurd(Yes(l), M.clash(s))
    case Dead{k}:
      or_false(l, y)
    case Wall{k, wk}:
      Empty.absurd(Yes(l), M.clash(s))
    case Any{}:
      or_false(l, y)
    case Lacks{}:
      or_false(l, y)
    case Picks{}:
      or_false(l, y)
    case Den{}:
      or_false(l, y)
    case Free{}:
      or_false(l, y)
    case Near{}:
      or_false(l, y)
    case Heavy{+hk, +hv}:
      or_false(l, y)
    case Bin{}:
      or_false(l, y)
    case Mixer{}:
      or_false(l, y)
    case Fresh{k, n, o, p}:
      or_false(l, y)

def hand_ok(fuel: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, G.Part>, +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +e: Env, +lo: Yes(tidy(parts, e)), +a: Yes(mind_at(part, parts, e, rule_at(e, me))),
    +h: FitsAt(rule_at(e, me), cell, e), +s: Yes(safe(part, e, rule_at(e, me), item)), +y: Good(w, e)) -> Good(G.hand(fuel, parts, t, me, part, cell, dir, f, item, w), e):
  match fuel:
    case 0n:
      lose_ok(w, e, y)
    case 1n++p:
      match part:
        case Some{G.Gate{+kind, +set, +near}}:
          match cell:
            case Some{G.Flips{+a1, +b1, +c1, +d1}}:
              +cs = {G.cells_of(w) : +List<G.Cell>}
              +on = {B.onward(me, kind, f) : B.From}
              +pick = {B.plan(kind, G.straight(kind, set, item), dir,
                G.accepts(p, parts, cs, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(cs, B.pick4(near, dir)), dir, on, item),
                G.accepts(p, parts, cs, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(cs, B.pick4(near, B.right(dir))), B.right(dir), on, item),
                G.accepts(p, parts, cs, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(cs, B.pick4(near, B.left(dir))), B.left(dir), on, item),
                B.Sides{a1, b1, c1, d1}) : B.Pick}
              +v = {G.flip(me, pick, B.Sides{a1, b1, c1, d1}, w) : G.Work}
              +to = {B.target(near, pick) : Maybe<&2, Nat>}
              +z = {flip_ok(me, pick, a1, b1, c1, d1, w, e, item, h, s, gate_live(rule_at(e, me), G.Gate{kind, set, near}, clear_four(near, parts, e, rule_at(e, me)), {==}, a), y) : Good(v, e)}
              hand_ok(p, parts, t, to, G.part_at(parts, to), G.cell_at(G.cells_of(v), to), B.heading(pick, dir), on, item, v, e, lo,
                tidy_at(parts, to, e, lo), seen_w(v, to, e, z), target_safe(near, pick, parts, e, rule_at(e, me), item, not_skipped(rule_at(e, me), G.Gate{kind, set, near}, clear_four(near, parts, e, rule_at(e, me)), a1, b1, c1, d1, item, e, h, s, {==}, a), allow_sends(rule_at(e, me), item, e, s)), z)
            case None{}:
              lose_ok(w, e, y)
            case Some{G.Belt{+load, +low, +nap}}:
              lose_ok(w, e, y)
            case Some{G.Craft{+mk, +hd, +pg, +tn}}:
              lose_ok(w, e, y)
            case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
              lose_ok(w, e, y)
            case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
              lose_ok(w, e, y)
            case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
              lose_ok(w, e, y)
            case Some{G.Lift{+tm, +ls, +pp}}:
              lose_ok(w, e, y)
            case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
              lose_ok(w, e, y)
            case Some{G.Still{}}:
              lose_ok(w, e, y)
        case Some{G.Sink{goal}}:
          ship_ok(Nat.is_eq(item, goal), w, e, not_same(rule_at(e, me), loose(tally(e)), item, e, s, R.and_r(Bool.not(is_wall(rule_at(e, me))), Bool.or(loose(tally(e)), is_same(rule_at(e, me))), a)), y)
        case None{}:
          stored_ok(G.take(None{}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, e, y, take_ok(rule_at(e, me), None{}, cell, dir, f, item, B.tock_of(t), parts, e, h, a, s))
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          stored_ok(G.take(Some{G.Track{sp, ar, ro, fr, al}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, e, y, take_ok(rule_at(e, me), Some{G.Track{sp, ar, ro, fr, al}}, cell, dir, f, item, B.tock_of(t), parts, e, h, a, s))
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          stored_ok(G.take(Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, e, y, take_ok(rule_at(e, me), Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, B.tock_of(t), parts, e, h, a, s))
        case Some{G.Hub{+nr}}:
          stored_ok(G.take(Some{G.Hub{nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, e, y, take_ok(rule_at(e, me), Some{G.Hub{nr}}, cell, dir, f, item, B.tock_of(t), parts, e, h, a, s))
        case Some{G.Cross{+nr}}:
          stored_ok(G.take(Some{G.Cross{nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, e, y, take_ok(rule_at(e, me), Some{G.Cross{nr}}, cell, dir, f, item, B.tock_of(t), parts, e, h, a, s))
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          stored_ok(G.take(Some{G.Span{ph, pw, tt, op, nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, e, y, take_ok(rule_at(e, me), Some{G.Span{ph, pw, tt, op, nr}}, cell, dir, f, item, B.tock_of(t), parts, e, h, a, s))
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          stored_ok(G.take(Some{G.Lifter{it, ks, gr, un, fu}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, e, y, take_ok(rule_at(e, me), Some{G.Lifter{it, ks, gr, un, fu}}, cell, dir, f, item, B.tock_of(t), parts, e, h, a, s))
        case Some{G.Stack{+dk, +fr, +nr}}:
          stored_ok(G.take(Some{G.Stack{dk, fr, nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, e, y, take_ok(rule_at(e, me), Some{G.Stack{dk, fr, nr}}, cell, dir, f, item, B.tock_of(t), parts, e, h, a, s))
        case Some{G.Fixed{}}:
          stored_ok(G.take(Some{G.Fixed{}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, e, y, take_ok(rule_at(e, me), Some{G.Fixed{}}, cell, dir, f, item, B.tock_of(t), parts, e, h, a, s))

# ---- What an update gives back ----

def OkWork(w: Maybe<&2, G.Work>, +e: Env) -> Data:
  match w:
    case None{}:
      Unit
    case Some{+v}:
      Good(v, e)

def OkSent(x: Maybe<&2, G.Sent>, +e: Env) -> Data:
  match x:
    case None{}:
      Unit
    case Some{G.Sent{turn, item, +v}}:
      Good(v, e)

def OkPassed(x: G.Passed, +e: Env, +r: Rule) -> Data:
  match x:
    case G.Passed{+rest, +v}:
      Two(Good(v, e), Yes(pure_queue(rest, e, r)))

def ok_found(x: Maybe<&2, G.Found>, +parts: +List<G.Part>, +e: Env) -> Bool:
  match x:
    case None{}:
      True{}
    case Some{G.Found{n, +to, +dir, item}}:
      way_safe(G.part_at(parts, Some{to}), dir, e, rule_at(e, Some{to}), item)

# x: what the update of a block with rule r gives.
def Ok(x: G.Moved, +e: Env, +r: Rule) -> Data:
  match x:
    case G.Moved{+c, +v}:
      Two(Good(v, e), Yes(pure(c, e, r)))

def sent_ok(yes: Bool, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +e: Env, +lo: Yes(tidy(parts, e)), +s: Yes(safe(G.part_at(parts, to), e, rule_at(e, to), item)), +y: Good(w, e)) -> OkWork(G.sent(yes, parts, t, to, dir, f, item, w), e):
  match yes:
    case True{}:
      hand_ok(3n, parts, t, to, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), dir, f, item, w, e, lo, tidy_at(parts, to, e, lo), seen_w(w, to, e, y), s, y)
    case False{}:
      Unit{}

def give_ok(+parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +e: Env, +lo: Yes(tidy(parts, e)), +s: Yes(safe(G.part_at(parts, to), e, rule_at(e, to), item)), +y: Good(w, e)) -> OkWork(G.give(parts, t, to, dir, f, item, w), e):
  sent_ok(G.accepts(3n, parts, G.cells_of(w), to, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), dir, f, item), parts, t, to, dir, f, item, w, e, lo, s, y)

# ---- Belts ----

def exits_ok(end: Bool, +parts: +List<G.Part>, +t: B.Tick, ln: B.Lane, +item: Nat, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +o: Yes(clear(parts, e, r, F.ahead(ln))), +s: Yes(sends(e, r, item)), +y: Good(w, e)) -> OkWork(G.exits(end, parts, t, ln, item, w), e):
  match end:
    case True{}:
      match ln:
        case B.Lane{+me, +front, +rot}:
          give_ok(parts, t, front, rot, B.From{me, True{}, False{}, False{}, False{}, False{}}, item, w, e, lo, clear_safe(parts, e, r, front, item, o, s), y)
    case False{}:
      Unit{}


def leave_ok(+p: U32, +parts: +List<G.Part>, +t: B.Tick, +item: Nat, +ln: B.Lane, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +o: Yes(clear(parts, e, r, F.ahead(ln))), +y: Good(w, e), +s: Yes(sends(e, r, item))) -> OkWork(G.leave(p, parts, t, ln, item, w), e):
  exits_ok(U32.is_le(M.one(), p), parts, t, ln, item, w, e, r, lo, o, s, y)

def one_ok(gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +w: G.Work, +e: Env, +r: Rule, +sa: Yes(sends(e, r, a)), +y: Good(w, e), z: OkWork(gone, e)) -> Ok(G.one.go(gone, a, p, w), e, r):
  match gone:
    case Some{v}:
      (z, {==})
    case None{}:
      (y, sa)

def move1_ok(+a: Nat, +p: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +o: Yes(clear(parts, e, r, F.ahead(ln))), +y: Good(w, e), +sa: Yes(sends(e, r, a))) -> Ok(G.move1(a, p, parts, t, ln, w), e, r):
  one_ok(G.leave(p, parts, t, ln, a, w), a, p, w, e, r, sa, y, leave_ok(p, parts, t, a, ln, w, e, r, lo, o, y, sa))

def two_ok(gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +b: Nat, +q: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +o: Yes(clear(parts, e, r, F.ahead(ln))), +y: Good(w, e), +sa: Yes(sends(e, r, a)), +sb: Yes(sends(e, r, b)), +z: OkWork(gone, e)) -> Ok(G.two.go(gone, a, p, b, q, speed, lim, parts, t, ln, w), e, r):
  match gone:
    case Some{+v}:
      move1_ok(b, M.lead(q, speed, lim), parts, t, ln, v, e, r, lo, o, z, sb)
    case None{}:
      (y, R.and_i(sends(e, r, a), sends(e, r, b), sa, sb))

def move2_ok(+a: Nat, +p: U32, +b: Nat, +q: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +o: Yes(clear(parts, e, r, F.ahead(ln))), +y: Good(w, e), +sa: Yes(sends(e, r, a)), +sb: Yes(sends(e, r, b))) -> Ok(G.move2(a, p, b, q, speed, lim, parts, t, ln, w), e, r):
  two_ok(G.leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w, e, r, lo, o, y, sa, sb, leave_ok(p, parts, t, a, ln, w, e, r, lo, o, y, sa))

def three_ok(gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +b: Nat, +q: U32, +c: Nat, +u: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +o: Yes(clear(parts, e, r, F.ahead(ln))), +y: Good(w, e), +sa: Yes(sends(e, r, a)), +sb: Yes(sends(e, r, b)), +sc: Yes(sends(e, r, c)), +z: OkWork(gone, e)) -> Ok(G.three.go(gone, a, p, b, q, c, u, speed, lim, parts, t, ln, w), e, r):
  match gone:
    case Some{+v}:
      move2_ok(b, M.lead(q, speed, lim), c, u, speed, lim, parts, t, ln, v, e, r, lo, o, z, sb, sc)
    case None{}:
      (y, R.and_i(sends(e, r, a), Bool.and(sends(e, r, b), sends(e, r, c)), sa, R.and_i(sends(e, r, b), sends(e, r, c), sb, sc)))

def move3_ok(+a: Nat, +p: U32, +b: Nat, +q: U32, +c: Nat, +u: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +o: Yes(clear(parts, e, r, F.ahead(ln))), +y: Good(w, e), +sa: Yes(sends(e, r, a)), +sb: Yes(sends(e, r, b)), +sc: Yes(sends(e, r, c))) -> Ok(G.move3(a, p, b, q, c, u, speed, lim, parts, t, ln, w), e, r):
  three_ok(G.leave(p, parts, t, ln, a, w), a, p, b, q, c, u, speed, lim, parts, t, ln, w, e, r, lo, o, y, sa, sb, sc, leave_ok(p, parts, t, a, ln, w, e, r, lo, o, y, sa))

def roll_ok(load: G.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +o: Yes(clear(parts, e, r, F.ahead(ln))), +y: Good(w, e), +h: Yes(pure_load(load, e, r))) -> Ok(G.roll(load, nap, speed, lim, parts, t, ln, w), e, r):
  match load:
    case G.Empty{}:
      (y, {==})
    case G.One{+a, +p}:
      move1_ok(a, M.lead(p, speed, lim), parts, t, ln, w, e, r, lo, o, y, h)
    case G.Two{+a, +p, +b, +q}:
      move2_ok(a, M.lead(p, speed, lim), b, q, speed, lim, parts, t, ln, w, e, r, lo, o, y, R.and_l(sends(e, r, a), sends(e, r, b), h), R.and_r(sends(e, r, a), sends(e, r, b), h))
    case G.Three{+a, +p, +b, +q, +c, +u}:
      +k = {R.and_r(sends(e, r, a), Bool.and(sends(e, r, b), sends(e, r, c)), h) : Yes(Bool.and(sends(e, r, b), sends(e, r, c)))}
      move3_ok(a, M.lead(p, speed, lim), b, q, c, u, speed, lim, parts, t, ln, w, e, r, lo, o, y, R.and_l(sends(e, r, a), Bool.and(sends(e, r, b), sends(e, r, c)), h), R.and_l(sends(e, r, b), sends(e, r, c), k), R.and_r(sends(e, r, b), sends(e, r, c), k))

# ---- Offering to the neighbours ----

def offers_ok(items: +List<Nat>, +ws: +List<B.Way>, +parts: +List<G.Part>, +e: Env) -> Bool:
  match items:
    case Nil{}:
      True{}
    case Con{+i, q}:
      Bool.and(safe_ways(ws, parts, e, i), offers_ok(q, ws, parts, e))

# One neighbour may be handed any of the items.
def all_to(items: +List<Nat>, +to: Nat, +dir: Game.Rot, +parts: +List<G.Part>, +e: Env) -> Bool:
  match items:
    case Nil{}:
      True{}
    case Con{i, q}:
      Bool.and(way_safe(G.part_at(parts, Some{to}), dir, e, rule_at(e, Some{to}), i), all_to(q, to, dir, parts, e))

def got_safe(m: Maybe<&2, Nat>, +to: Nat, +dir: Game.Rot, +parts: +List<G.Part>, +e: Env) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{i}:
      way_safe(G.part_at(parts, Some{to}), dir, e, rule_at(e, Some{to}), i)

def dir_of(way: B.Way) -> Game.Rot:
  match way:
    case B.Way{to, dir}:
      dir

def to_of(w: B.Way) -> Nat:
  match w:
    case B.Way{to, dir}:
      to

def first_to(yes: Bool, +item: Nat, rest: Unit -> Maybe<&2, Nat>, +to: Nat, +dir: Game.Rot, +parts: +List<G.Part>, +e: Env, a: Yes(got_safe(Some{item}, to, dir, parts, e)), b: Yes(got_safe(rest(Unit{}), to, dir, parts, e))) ->
    Yes(got_safe(G.first_taken(yes, item, rest), to, dir, parts, e)):
  match yes:
    case True{}:
      a
    case False{}:
      b

def wanted_to(items: +List<Nat>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot, +e: Env, +y: Yes(all_to(items, to, dir, parts, e))) -> Yes(got_safe(G.wanted_one(items, parts, cells, f, to, dir), to, dir, parts, e)):
  match items:
    case Nil{}:
      {==}
    case Con{+i, +q}:
      +a = {got_safe(Some{i}, to, dir, parts, e) : Bool}
      first_to(G.accepts(3n, parts, cells, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), dir, f, i), i, u => G.wanted_one(q, parts, cells, f, to, dir), to, dir, parts, e,
        R.and_l(a, all_to(q, to, dir, parts, e), y), wanted_to(q, parts, cells, f, to, dir, e, R.and_r(a, all_to(q, to, dir, parts, e), y)))

def wants_if_to(yes: Bool, +items: +List<Nat>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot, +e: Env, +y: Yes(all_to(items, to, dir, parts, e))) -> Yes(got_safe(G.wants_if(yes, items, parts, cells, f, to, dir), to, dir, parts, e)):
  match yes:
    case True{}:
      wanted_to(items, parts, cells, f, to, dir, e, y)
    case False{}:
      {==}

def wants_to(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, o: G.Offer, way: B.Way, +e: Env, +y: Yes(all_to(F.items_of(o), to_of(way), dir_of(way), parts, e))) -> Yes(got_safe(G.wants(parts, cells, f, o, way), to_of(way), dir_of(way), parts, e)):
  match o way:
    case G.Offer{+items, +open, +skip} B.Way{+to, +dir}:
      wants_if_to(Bool.and(B.bit(open, dir), Bool.not(B.skipped(skip, to))), items, parts, cells, f, to, dir, e, y)

def due_to(now: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +way: B.Way, +e: Env, +y: Yes(all_to(F.items_of(o), to_of(way), dir_of(way), parts, e))) -> Yes(got_safe(G.due(now, parts, cells, f, o, way), to_of(way), dir_of(way), parts, e)):
  match now:
    case True{}:
      wants_to(parts, cells, f, o, way, e, y)
    case False{}:
      {==}

def found_to(item: Maybe<&2, Nat>, way: B.Way, +n: Nat, rest: Unit -> Maybe<&2, G.Found>, +parts: +List<G.Part>, +e: Env, y: Yes(got_safe(item, to_of(way), dir_of(way), parts, e)), z: Yes(ok_found(rest(Unit{}), parts, e))) -> Yes(ok_found(G.found(item, way, n, rest), parts, e)):
  match item way:
    case Some{+i} B.Way{+to, +dir}:
      y
    case None{} way:
      z

def way_first(way: B.Way, +ws: +List<B.Way>, +parts: +List<G.Part>, +e: Env, +item: Nat, +y: Yes(safe_ways(way <> ws, parts, e, item))) -> Yes(way_safe(G.part_at(parts, Some{to_of(way)}), dir_of(way), e, rule_at(e, Some{to_of(way)}), item)):
  match way:
    case B.Way{+to, +dir}:
      R.and_l(way_safe(G.part_at(parts, Some{to}), dir, e, rule_at(e, Some{to}), item), safe_ways(ws, parts, e, item), y)

def way_rest(way: B.Way, +ws: +List<B.Way>, +parts: +List<G.Part>, +e: Env, +item: Nat, +y: Yes(safe_ways(way <> ws, parts, e, item))) -> Yes(safe_ways(ws, parts, e, item)):
  match way:
    case B.Way{+to, +dir}:
      R.and_r(way_safe(G.part_at(parts, Some{to}), dir, e, rule_at(e, Some{to}), item), safe_ways(ws, parts, e, item), y)

def offer_first(items: +List<Nat>, +way: B.Way, +ws: +List<B.Way>, +parts: +List<G.Part>, +e: Env, +y: Yes(offers_ok(items, way <> ws, parts, e))) -> Yes(all_to(items, to_of(way), dir_of(way), parts, e)):
  match items:
    case Nil{}:
      {==}
    case Con{+i, +q}:
      +a = {safe_ways(way <> ws, parts, e, i) : Bool}
      +b = {offers_ok(q, way <> ws, parts, e) : Bool}
      R.and_i(way_safe(G.part_at(parts, Some{to_of(way)}), dir_of(way), e, rule_at(e, Some{to_of(way)}), i), all_to(q, to_of(way), dir_of(way), parts, e), way_first(way, ws, parts, e, i, R.and_l(a, b, y)), offer_first(q, way, ws, parts, e, R.and_r(a, b, y)))

def offer_rest(items: +List<Nat>, +way: B.Way, +ws: +List<B.Way>, +parts: +List<G.Part>, +e: Env, +y: Yes(offers_ok(items, way <> ws, parts, e))) -> Yes(offers_ok(items, ws, parts, e)):
  match items:
    case Nil{}:
      {==}
    case Con{+i, +q}:
      +a = {safe_ways(way <> ws, parts, e, i) : Bool}
      +b = {offers_ok(q, way <> ws, parts, e) : Bool}
      R.and_i(safe_ways(ws, parts, e, i), offers_ok(q, ws, parts, e), way_rest(way, ws, parts, e, i, R.and_l(a, b, y)), offer_rest(q, way, ws, parts, e, R.and_r(a, b, y)))

def seek_ok(ws: +List<B.Way>, +n: Nat, +turn: Nat, +late: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +e: Env, +y: Yes(offers_ok(F.items_of(o), ws, parts, e))) -> Yes(ok_found(G.seek(ws, n, turn, late, parts, cells, f, o), parts, e)):
  match ws:
    case Nil{}:
      {==}
    case Con{+way, +q}:
      +b = {Bool.not(Bool.xor(Nat.is_le(turn, n), late)) : Bool}
      found_to(G.due(b, parts, cells, f, o, way), way, n, u => G.seek(q, 1n+n, turn, late, parts, cells, f, o), parts, e, due_to(b, parts, cells, f, o, way, e, offer_first(F.items_of(o), way, q, parts, e, y)),
        seek_ok(q, 1n+n, turn, late, parts, cells, f, o, e, offer_rest(F.items_of(o), way, q, parts, e, y)))

def early_ok(got: Maybe<&2, G.Found>, +ws: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +e: Env, +y: Yes(offers_ok(F.items_of(o), ws, parts, e)), z: Yes(ok_found(got, parts, e))) ->
    Yes(ok_found(G.or_early(got, ws, turn, parts, cells, f, o), parts, e)):
  match got:
    case Some{x}:
      z
    case None{}:
      seek_ok(ws, 0n, turn, False{}, parts, cells, f, o, e, y)

def scan_ok(+ws: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +e: Env, +y: Yes(offers_ok(F.items_of(o), ws, parts, e))) -> Yes(ok_found(G.scan(ws, turn, parts, cells, f, o), parts, e)):
  early_ok(G.seek(ws, 0n, turn, True{}, parts, cells, f, o), ws, turn, parts, cells, f, o, e, y, seek_ok(ws, 0n, turn, True{}, parts, cells, f, o, e, y))

def head_none(dir: Game.Rot, rot: Game.Rot, +armored: Bool, +belt: Bool, +load: G.Load, +item: Nat, +low: U32, y: Yes(P.same_rot(B.back(dir), rot))) -> {G.belt_take(M.meet(0n, dir, rot), armored, belt, load, item, low) == None{} : Maybe<&2, G.Cell>}:
  match dir rot:
    case Game.East{} Game.East{}:
      Empty.absurd({G.belt_take(M.meet(0n, Game.East{}, Game.East{}), armored, belt, load, item, low) == None{} : Maybe<&2, G.Cell>}, M.clash(y))
    case Game.East{} Game.North{}:
      Empty.absurd({G.belt_take(M.meet(0n, Game.East{}, Game.North{}), armored, belt, load, item, low) == None{} : Maybe<&2, G.Cell>}, M.clash(y))
    case Game.East{} Game.West{}:
      {==}
    case Game.East{} Game.South{}:
      Empty.absurd({G.belt_take(M.meet(0n, Game.East{}, Game.South{}), armored, belt, load, item, low) == None{} : Maybe<&2, G.Cell>}, M.clash(y))
    case Game.North{} Game.East{}:
      Empty.absurd({G.belt_take(M.meet(0n, Game.North{}, Game.East{}), armored, belt, load, item, low) == None{} : Maybe<&2, G.Cell>}, M.clash(y))
    case Game.North{} Game.North{}:
      Empty.absurd({G.belt_take(M.meet(0n, Game.North{}, Game.North{}), armored, belt, load, item, low) == None{} : Maybe<&2, G.Cell>}, M.clash(y))
    case Game.North{} Game.West{}:
      Empty.absurd({G.belt_take(M.meet(0n, Game.North{}, Game.West{}), armored, belt, load, item, low) == None{} : Maybe<&2, G.Cell>}, M.clash(y))
    case Game.North{} Game.South{}:
      {==}
    case Game.West{} Game.East{}:
      {==}
    case Game.West{} Game.North{}:
      Empty.absurd({G.belt_take(M.meet(0n, Game.West{}, Game.North{}), armored, belt, load, item, low) == None{} : Maybe<&2, G.Cell>}, M.clash(y))
    case Game.West{} Game.West{}:
      Empty.absurd({G.belt_take(M.meet(0n, Game.West{}, Game.West{}), armored, belt, load, item, low) == None{} : Maybe<&2, G.Cell>}, M.clash(y))
    case Game.West{} Game.South{}:
      Empty.absurd({G.belt_take(M.meet(0n, Game.West{}, Game.South{}), armored, belt, load, item, low) == None{} : Maybe<&2, G.Cell>}, M.clash(y))
    case Game.South{} Game.East{}:
      Empty.absurd({G.belt_take(M.meet(0n, Game.South{}, Game.East{}), armored, belt, load, item, low) == None{} : Maybe<&2, G.Cell>}, M.clash(y))
    case Game.South{} Game.North{}:
      {==}
    case Game.South{} Game.West{}:
      Empty.absurd({G.belt_take(M.meet(0n, Game.South{}, Game.West{}), armored, belt, load, item, low) == None{} : Maybe<&2, G.Cell>}, M.clash(y))
    case Game.South{} Game.South{}:
      Empty.absurd({G.belt_take(M.meet(0n, Game.South{}, Game.South{}), armored, belt, load, item, low) == None{} : Maybe<&2, G.Cell>}, M.clash(y))

def no_link_none(to: Maybe<&2, B.Way>, a: Bool, link: Bool, +dir: Game.Rot, +c: G.Cell, y: Yes(no_way(to)), n: Yes(Bool.not(link))) -> {G.guard(Bool.and(a, Bool.or(link, B.not_ahead(to, dir))), c) == None{} : Maybe<&2, G.Cell>}:
  match to a link:
    case Some{way} a link:
      Empty.absurd({G.guard(Bool.and(a, Bool.or(link, B.not_ahead(Some{way}, dir))), c) == None{} : Maybe<&2, G.Cell>}, M.clash(y))
    case None{} False{} link:
      {==}
    case None{} True{} True{}:
      Empty.absurd({Some{c} == None{} : Maybe<&2, G.Cell>}, M.clash(n))
    case None{} True{} False{}:
      {==}

def refused_take(part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool, +pf: Yes(Bool.not(B.link_of(f))), +z: Yes(refuses(part, dir))) -> {G.take(part, cell, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}:
  match part:
    case Some{G.Track{speed, +armored, +rot, front, aligned}}:
      match cell:
        case Some{G.Belt{+load, +low, nap}}:
          head_none(dir, rot, armored, B.belt_of(f), load, item, low, z)
        case None{}:
          {==}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          {==}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          {==}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          {==}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Lift{+tm, +ls, +pp}}:
          {==}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          {==}
        case Some{G.Still{}}:
          {==}
    case Some{G.Span{phase, powered, +to, open, near}}:
      match cell:
        case Some{G.Stock{+held, +take, +turn, +buffer, +count, +had}}:
          no_link_none(to, Nat.is_lt(G.sum(held), 10n), B.link_of(f), dir, G.Stock{G.more_at(held, item), take, turn, buffer, count, had}, z, pf)
        case None{}:
          {==}
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          {==}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          {==}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Lift{+tm, +ls, +pp}}:
          {==}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          {==}
        case Some{G.Still{}}:
          {==}
    case Some{G.Lifter{a, b, c, d, g}}:
      {==}
    case Some{G.Fixed{}}:
      {==}
    case None{}:
      Empty.absurd({G.take(None{}, cell, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
      Empty.absurd({G.take(Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case Some{G.Hub{+nr}}:
      Empty.absurd({G.take(Some{G.Hub{nr}}, cell, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case Some{G.Cross{+nr}}:
      Empty.absurd({G.take(Some{G.Cross{nr}}, cell, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case Some{G.Gate{+kd, +it, +nr}}:
      Empty.absurd({G.take(Some{G.Gate{kd, it, nr}}, cell, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case Some{G.Stack{+dk, +fr, +nr}}:
      Empty.absurd({G.take(Some{G.Stack{dk, fr, nr}}, cell, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case Some{G.Sink{+gl}}:
      Empty.absurd({G.take(Some{G.Sink{gl}}, cell, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))

def refused(part: Maybe<&2, G.Part>, +p: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +e: Env, +pf: Yes(Bool.not(B.link_of(f))), +z: Yes(refuses(part, dir)), +y: Good(w, e)) ->
    Good(G.hand(1n+p, parts, t, me, part, cell, dir, f, item, w), e):
  match part:
    case Some{G.Gate{k, a, b}}:
      Empty.absurd(Good(G.hand(1n+p, parts, t, me, Some{G.Gate{k, a, b}}, cell, dir, f, item, w), e), M.clash(z))
    case Some{G.Sink{g}}:
      Empty.absurd(Good(G.hand(1n+p, parts, t, me, Some{G.Sink{g}}, cell, dir, f, item, w), e), M.clash(z))
    case None{}:
      %Equal.sym(Maybe<&2, G.Cell>, G.take(None{}, cell, dir, f, item, B.tock_of(t)), None{}, refused_take(None{}, cell, dir, f, item, B.tock_of(t), pf, z)) : Good(G.stored(_, G.asleep(cell), me, w), e)
      lose_ok(w, e, y)
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
      %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Track{sp, ar, ro, fr, al}}, cell, dir, f, item, B.tock_of(t)), None{}, refused_take(Some{G.Track{sp, ar, ro, fr, al}}, cell, dir, f, item, B.tock_of(t), pf, z)) : Good(G.stored(_, G.asleep(cell), me, w), e)
      lose_ok(w, e, y)
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
      %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, B.tock_of(t)), None{}, refused_take(Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, B.tock_of(t), pf, z)) : Good(G.stored(_, G.asleep(cell), me, w), e)
      lose_ok(w, e, y)
    case Some{G.Hub{+nr}}:
      %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Hub{nr}}, cell, dir, f, item, B.tock_of(t)), None{}, refused_take(Some{G.Hub{nr}}, cell, dir, f, item, B.tock_of(t), pf, z)) : Good(G.stored(_, G.asleep(cell), me, w), e)
      lose_ok(w, e, y)
    case Some{G.Cross{+nr}}:
      %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Cross{nr}}, cell, dir, f, item, B.tock_of(t)), None{}, refused_take(Some{G.Cross{nr}}, cell, dir, f, item, B.tock_of(t), pf, z)) : Good(G.stored(_, G.asleep(cell), me, w), e)
      lose_ok(w, e, y)
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Span{ph, pw, tt, op, nr}}, cell, dir, f, item, B.tock_of(t)), None{}, refused_take(Some{G.Span{ph, pw, tt, op, nr}}, cell, dir, f, item, B.tock_of(t), pf, z)) : Good(G.stored(_, G.asleep(cell), me, w), e)
      lose_ok(w, e, y)
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
      %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Lifter{it, ks, gr, un, fu}}, cell, dir, f, item, B.tock_of(t)), None{}, refused_take(Some{G.Lifter{it, ks, gr, un, fu}}, cell, dir, f, item, B.tock_of(t), pf, z)) : Good(G.stored(_, G.asleep(cell), me, w), e)
      lose_ok(w, e, y)
    case Some{G.Stack{+dk, +fr, +nr}}:
      %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Stack{dk, fr, nr}}, cell, dir, f, item, B.tock_of(t)), None{}, refused_take(Some{G.Stack{dk, fr, nr}}, cell, dir, f, item, B.tock_of(t), pf, z)) : Good(G.stored(_, G.asleep(cell), me, w), e)
      lose_ok(w, e, y)
    case Some{G.Fixed{}}:
      %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Fixed{}}, cell, dir, f, item, B.tock_of(t)), None{}, refused_take(Some{G.Fixed{}}, cell, dir, f, item, B.tock_of(t), pf, z)) : Good(G.stored(_, G.asleep(cell), me, w), e)
      lose_ok(w, e, y)

def guard_none(n: Bool, +b: Bool, +c: G.Cell, y: Yes(Bool.not(n))) -> {G.guard(Bool.and(n, b), c) == None{} : Maybe<&2, G.Cell>}:
  match n:
    case True{}:
      Empty.absurd({G.guard(b, c) == None{} : Maybe<&2, G.Cell>}, M.clash(y))
    case False{}:
      {==}

def bare_oven(o: G.Part, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool, z: Yes(is_oven(o))) -> {G.take(Some{o}, None{}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}:
  match o:
    case G.Oven{powered, late, gain, full, near}:
      {==}
    case G.Track{+sp, +ar, +ro, +fr, +al}:
      Empty.absurd({G.take(Some{G.Track{sp, ar, ro, fr, al}}, None{}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Hub{+nr}:
      Empty.absurd({G.take(Some{G.Hub{nr}}, None{}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Cross{+nr}:
      Empty.absurd({G.take(Some{G.Cross{nr}}, None{}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Span{+ph, +pw, +tt, +op, +nr}:
      Empty.absurd({G.take(Some{G.Span{ph, pw, tt, op, nr}}, None{}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Gate{+kd, +it, +nr}:
      Empty.absurd({G.take(Some{G.Gate{kd, it, nr}}, None{}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Lifter{+it, +ks, +gr, +un, +fu}:
      Empty.absurd({G.take(Some{G.Lifter{it, ks, gr, un, fu}}, None{}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Stack{+dk, +fr, +nr}:
      Empty.absurd({G.take(Some{G.Stack{dk, fr, nr}}, None{}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Sink{+gl}:
      Empty.absurd({G.take(Some{G.Sink{gl}}, None{}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Fixed{}:
      Empty.absurd({G.take(Some{G.Fixed{}}, None{}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))

def craft_oven(o: G.Part, +k: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool, z: Yes(is_oven(o)), y: {G.oven_take(k, held, p, turn, item) == None{} : Maybe<&2, G.Cell>}) -> {G.take(Some{o}, Some{G.Craft{k, held, p, turn}}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}:
  match o:
    case G.Oven{powered, late, gain, full, near}:
      y
    case G.Track{+sp, +ar, +ro, +fr, +al}:
      Empty.absurd({G.take(Some{G.Track{sp, ar, ro, fr, al}}, Some{G.Craft{k, held, p, turn}}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Hub{+nr}:
      Empty.absurd({G.take(Some{G.Hub{nr}}, Some{G.Craft{k, held, p, turn}}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Cross{+nr}:
      Empty.absurd({G.take(Some{G.Cross{nr}}, Some{G.Craft{k, held, p, turn}}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Span{+ph, +pw, +tt, +op, +nr}:
      Empty.absurd({G.take(Some{G.Span{ph, pw, tt, op, nr}}, Some{G.Craft{k, held, p, turn}}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Gate{+kd, +it, +nr}:
      Empty.absurd({G.take(Some{G.Gate{kd, it, nr}}, Some{G.Craft{k, held, p, turn}}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Lifter{+it, +ks, +gr, +un, +fu}:
      Empty.absurd({G.take(Some{G.Lifter{it, ks, gr, un, fu}}, Some{G.Craft{k, held, p, turn}}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Stack{+dk, +fr, +nr}:
      Empty.absurd({G.take(Some{G.Stack{dk, fr, nr}}, Some{G.Craft{k, held, p, turn}}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Sink{+gl}:
      Empty.absurd({G.take(Some{G.Sink{gl}}, Some{G.Craft{k, held, p, turn}}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))
    case G.Fixed{}:
      Empty.absurd({G.take(Some{G.Fixed{}}, Some{G.Craft{k, held, p, turn}}, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}, M.clash(z))

def rest_none(c: G.Cell, +item: Nat, +e: Env, +k: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +q: {G.Craft{k, held, p, turn} == c : G.Cell}, +z: Yes(at_rest(c, e, item))) -> {G.oven_take(k, held, p, turn, item) == None{} : Maybe<&2, G.Cell>}:
  +a = {(%Equal.sym(G.Cell, G.Craft{k, held, p, turn}, c, q) : Yes(at_rest(_, e, item)); z) : Yes(Bool.and(good_maker(k, e), Nat.is_eq(item, goal(e))))}
  +gm = {R.and_l(good_maker(k, e), Nat.is_eq(item, goal(e)), a) : Yes(good_maker(k, e))}
  +nn = {R.and_r(Nat.is_eq(G.makes_of(k), goal(e)), Bool.not(G.needed(G.nth0(G.needs_of(k), goal(e)))), R.and_r(L.same_maker(k, maker(e)), Bool.and(Nat.is_eq(G.makes_of(k), goal(e)), Bool.not(G.needed(G.nth0(G.needs_of(k), goal(e))))), gm)) : Yes(Bool.not(G.needed(G.nth0(G.needs_of(k), goal(e)))))}
  guard_none(G.needed(G.nth0(G.needs_of(k), item)), Nat.is_lt(G.nth0(held, item), G.cap_of(k)), G.Craft{k, G.more_at(held, item), p, turn},
    (%Equal.sym(Nat, item, goal(e), A.eq_of_is_eq(item, goal(e), R.and_r(good_maker(k, e), Nat.is_eq(item, goal(e)), a))) : Yes(Bool.not(G.needed(G.nth0(G.needs_of(k), _)))); nn))

def rest_take(cell: Maybe<&2, G.Cell>, +c: G.Cell, +o: G.Part, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool, +e: Env, h: FitsAt(Same{c}, cell, e), +ov: Yes(is_oven(o)), +z: Yes(at_rest(c, e, item))) -> {G.take(Some{o}, cell, dir, f, item, tock) == None{} : Maybe<&2, G.Cell>}:
  match cell:
    case None{}:
      bare_oven(o, dir, f, item, tock, ov)
    case Some{G.Craft{+k, +held, +p, +turn}}:
      craft_oven(o, k, held, p, turn, dir, f, item, tock, ov, rest_none(c, item, e, k, held, p, turn, h, z))
    case Some{G.Belt{+load, +low, +nap} }:
      oven_none(o, G.Belt{load, low, nap}, dir, f, item, tock, {==}, ov)
    case Some{G.Held{+it, +fr, +gt, +ag, +ts} }:
      oven_none(o, G.Held{it, fr, gt, ag, ts}, dir, f, item, tock, {==}, ov)
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1} }:
      oven_none(o, G.Lanes{sn, e1, n1, w1, s1}, dir, f, item, tock, {==}, ov)
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} }:
      oven_none(o, G.Stock{hd, tk, tn, bf, ct, hh}, dir, f, item, tock, {==}, ov)
    case Some{G.Flips{+e1, +n1, +w1, +s1} }:
      oven_none(o, G.Flips{e1, n1, w1, s1}, dir, f, item, tock, {==}, ov)
    case Some{G.Lift{+tm, +ls, +pp} }:
      oven_none(o, G.Lift{tm, ls, pp}, dir, f, item, tock, {==}, ov)
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} }:
      oven_none(o, G.Tray{ls, ct, fl, cl, wm, tn}, dir, f, item, tock, {==}, ov)
    case Some{G.Still{} }:
      oven_none(o, G.Still{}, dir, f, item, tock, {==}, ov)

# Product offered to a machine at rest is turned down.
def rested(part: Maybe<&2, G.Part>, q: Rule, +parts: +List<G.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +e: Env, +h: FitsAt(q, cell, e), +z: Yes(rests(part, e, q, item)), +y: Good(w, e)) ->
    Good(G.hand(3n, parts, t, me, part, cell, dir, f, item, w), e):
  match part q:
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}} Same{+c}:
      %Equal.sym(Maybe<&2, G.Cell>, G.take(Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, B.tock_of(t)), None{}, rest_take(cell, c, G.Oven{pw, lt, gn, fu, nr}, dir, f, item, B.tock_of(t), e, h, {==}, z)) : Good(G.stored(_, G.asleep(cell), me, w), e)
      lose_ok(w, e, y)
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}} Any{}:
      Empty.absurd(Good(G.hand(3n, parts, t, me, Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, w), e), M.clash(z))
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}} Lacks{}:
      Empty.absurd(Good(G.hand(3n, parts, t, me, Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, w), e), M.clash(z))
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}} Picks{}:
      Empty.absurd(Good(G.hand(3n, parts, t, me, Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, w), e), M.clash(z))
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}} Den{}:
      Empty.absurd(Good(G.hand(3n, parts, t, me, Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, w), e), M.clash(z))
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}} Free{}:
      Empty.absurd(Good(G.hand(3n, parts, t, me, Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, w), e), M.clash(z))
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}} Near{}:
      Empty.absurd(Good(G.hand(3n, parts, t, me, Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, w), e), M.clash(z))
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}} Heavy{+hk, +hv}:
      Empty.absurd(Good(G.hand(3n, parts, t, me, Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, w), e), M.clash(z))
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}} Bin{}:
      Empty.absurd(Good(G.hand(3n, parts, t, me, Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, w), e), M.clash(z))
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}} Mixer{}:
      Empty.absurd(Good(G.hand(3n, parts, t, me, Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, w), e), M.clash(z))
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}} Dead{+c}:
      Empty.absurd(Good(G.hand(3n, parts, t, me, Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, w), e), M.clash(z))
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}} Wall{+d, +c}:
      Empty.absurd(Good(G.hand(3n, parts, t, me, Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, w), e), M.clash(z))
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}} Fresh{+p1, +n1, +a1, +b1}:
      Empty.absurd(Good(G.hand(3n, parts, t, me, Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, w), e), M.clash(z))
    case None{} +q2:
      Empty.absurd(Good(G.hand(3n, parts, t, me, None{}, cell, dir, f, item, w), e), M.clash(z))
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}} +q2:
      Empty.absurd(Good(G.hand(3n, parts, t, me, Some{G.Track{sp, ar, ro, fr, al}}, cell, dir, f, item, w), e), M.clash(z))
    case Some{G.Hub{+nr}} +q2:
      Empty.absurd(Good(G.hand(3n, parts, t, me, Some{G.Hub{nr}}, cell, dir, f, item, w), e), M.clash(z))
    case Some{G.Cross{+nr}} +q2:
      Empty.absurd(Good(G.hand(3n, parts, t, me, Some{G.Cross{nr}}, cell, dir, f, item, w), e), M.clash(z))
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}} +q2:
      Empty.absurd(Good(G.hand(3n, parts, t, me, Some{G.Span{ph, pw, tt, op, nr}}, cell, dir, f, item, w), e), M.clash(z))
    case Some{G.Gate{+kd, +it, +nr}} +q2:
      Empty.absurd(Good(G.hand(3n, parts, t, me, Some{G.Gate{kd, it, nr}}, cell, dir, f, item, w), e), M.clash(z))
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}} +q2:
      Empty.absurd(Good(G.hand(3n, parts, t, me, Some{G.Lifter{it, ks, gr, un, fu}}, cell, dir, f, item, w), e), M.clash(z))
    case Some{G.Stack{+dk, +fr, +nr}} +q2:
      Empty.absurd(Good(G.hand(3n, parts, t, me, Some{G.Stack{dk, fr, nr}}, cell, dir, f, item, w), e), M.clash(z))
    case Some{G.Sink{+gl}} +q2:
      Empty.absurd(Good(G.hand(3n, parts, t, me, Some{G.Sink{gl}}, cell, dir, f, item, w), e), M.clash(z))
    case Some{G.Fixed{}} +q2:
      Empty.absurd(Good(G.hand(3n, parts, t, me, Some{G.Fixed{}}, cell, dir, f, item, w), e), M.clash(z))

def to_found(+parts: +List<G.Part>, +t: B.Tick, +to: Nat, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +e: Env, +lo: Yes(tidy(parts, e)), +pf: Yes(Bool.not(B.link_of(f))), +s: Yes(way_safe(G.part_at(parts, Some{to}), dir, e, rule_at(e, Some{to}), item)), +y: Good(w, e)) ->
    Good(G.hand(3n, parts, t, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, f, item, w), e):
  +p = {List.get(&2, G.Part, parts, to) : Maybe<&2, G.Part>}
  +c = {List.get(&2, G.Cell, G.cells_of(w), to) : Maybe<&2, G.Cell>}
  +q = {rule_at(e, Some{to}) : Rule}
  T.either(refuses(p, dir), Bool.or(rests(p, e, q, item), safe(p, e, q, item)), Good(G.hand(3n, parts, t, Some{to}, p, c, dir, f, item, w), e), s,
    z => refused(p, 2n, parts, t, Some{to}, c, dir, f, item, w, e, pf, z, y),
    +v => T.either(rests(p, e, q, item), safe(p, e, q, item), Good(G.hand(3n, parts, t, Some{to}, p, c, dir, f, item, w), e), v,
      z => rested(p, q, parts, t, Some{to}, c, dir, f, item, w, e, seen_w(w, Some{to}, e, y), z, y),
      z => hand_ok(3n, parts, t, Some{to}, p, c, dir, f, item, w, e, lo, tidy_at(parts, Some{to}, e, lo), seen_w(w, Some{to}, e, y), z, y)))

def emit_ok(got: Maybe<&2, G.Found>, +parts: +List<G.Part>, +t: B.Tick, +f: B.From, +w: G.Work, +e: Env, +lo: Yes(tidy(parts, e)), +pf: Yes(Bool.not(B.link_of(f))), +y: Good(w, e), +z: Yes(ok_found(got, parts, e))) -> OkSent(G.emit(got, parts, t, f, w), e):
  match got:
    case None{}:
      Unit{}
    case Some{G.Found{n, +to, +dir, +item}}:
      to_found(parts, t, to, dir, f, item, w, e, lo, pf, z, y)

def unload_ok(+parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: G.Offer, +w: G.Work, +e: Env, +lo: Yes(tidy(parts, e)), +y: Good(w, e), +z: Yes(offers_ok(F.items_of(o), near, parts, e))) -> OkSent(G.unload(parts, t, me, near, turn, o, w), e):
  emit_ok(G.scan(near, turn, parts, G.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w, e, lo, {==}, y, scan_ok(near, turn, parts, G.cells_of(w), B.plain(me), o, e, z))

# What a block may hand on, it may offer to all around.
def ways_send(ws: +List<B.Way>, +parts: +List<G.Part>, +e: Env, +r: Rule, +item: Nat, +y: Yes(clear_ways(ws, parts, e, r)), +s: Yes(sends(e, r, item))) -> Yes(safe_ways(ws, parts, e, item)):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +dir}, +q}:
      +a = {clear(parts, e, r, Some{to}) : Bool}
      R.and_i(way_safe(G.part_at(parts, Some{to}), dir, e, rule_at(e, Some{to}), item), safe_ways(q, parts, e, item), T.or_r(refuses(G.part_at(parts, Some{to}), dir), Bool.or(rests(G.part_at(parts, Some{to}), e, rule_at(e, Some{to}), item), safe(G.part_at(parts, Some{to}), e, rule_at(e, Some{to}), item)), T.or_r(rests(G.part_at(parts, Some{to}), e, rule_at(e, Some{to}), item), safe(G.part_at(parts, Some{to}), e, rule_at(e, Some{to}), item), clear_safe(parts, e, r, Some{to}, item, R.and_l(a, clear_ways(q, parts, e, r), y), s))),
        ways_send(q, parts, e, r, item, R.and_r(a, clear_ways(q, parts, e, r), y), s))

def all_send(items: +List<Nat>, +e: Env, +r: Rule) -> Bool:
  match items:
    case Nil{}:
      True{}
    case Con{i, q}:
      Bool.and(sends(e, r, i), all_send(q, e, r))

def offers_send(items: +List<Nat>, +ws: +List<B.Way>, +parts: +List<G.Part>, +e: Env, +r: Rule, +y: Yes(clear_ways(ws, parts, e, r)), +s: Yes(all_send(items, e, r))) -> Yes(offers_ok(items, ws, parts, e)):
  match items:
    case Nil{}:
      {==}
    case Con{+i, +q}:
      R.and_i(safe_ways(ws, parts, e, i), offers_ok(q, ws, parts, e), ways_send(ws, parts, e, r, i, y, R.and_l(sends(e, r, i), all_send(q, e, r), s)), offers_send(q, ws, parts, e, r, y, R.and_r(sends(e, r, i), all_send(q, e, r), s)))

def one_offer(+item: Nat, +ws: +List<B.Way>, +parts: +List<G.Part>, +e: Env, y: Yes(safe_ways(ws, parts, e, item))) -> Yes(offers_ok([item], ws, parts, e)):
  R.and_i(safe_ways(ws, parts, e, item), True{}, y, {==})

# ---- Machines ----


def craft_ok(+m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +e: Env, +r: Rule, +mk: Yes(good_maker(m, e)), +no: Yes(none_of(held, e, r))) -> Yes(pure(G.Craft{m, held, p, turn}, e, r)):
  R.and_i(good_maker(m, e), none_of(held, e, r), mk, no)

def goal_offer(+m: G.Maker, +near: +List<B.Way>, +parts: +List<G.Part>, +e: Env, +mk: Yes(good_maker(m, e)), +ne: Yes(safe_ways(near, parts, e, goal(e)))) -> Yes(offers_ok([G.makes_of(m)], near, parts, e)):
  %Equal.sym(Nat, G.makes_of(m), goal(e), A.eq_of_is_eq(G.makes_of(m), goal(e), made_goal(m, e, mk))) : Yes(offers_ok([_], near, parts, e))
  one_offer(goal(e), near, parts, e, ne)

def goal_more(+m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +e: Env, +r: Rule, +mk: Yes(good_maker(m, e)), +no: Yes(none_of(held, e, r)), +ng: Yes(sends(e, r, goal(e)))) -> Yes(none_of(G.more_at(held, G.makes_of(m)), e, r)):
  more_none(held, G.makes_of(m), e, r, no, (%Equal.sym(Nat, G.makes_of(m), goal(e), A.eq_of_is_eq(G.makes_of(m), goal(e), made_goal(m, e, mk))) : Yes(sends(e, r, _)) ng))

def crafted_ok(out: Maybe<&2, G.Sent>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +e: Env, +r: Rule, +mk: Yes(good_maker(m, e)), +no: Yes(none_of(held, e, r)), +ng: Yes(sends(e, r, goal(e))), +y: Good(w, e), z: OkSent(out, e)) -> Ok(G.crafted(out, m, held, p, turn, w), e, r):
  match out:
    case Some{G.Sent{+j, item, v}}:
      (z, craft_ok(m, held, p, j, e, r, mk, no))
    case None{}:
      (y, craft_ok(m, G.more_at(held, G.makes_of(m)), p, turn, e, r, mk, goal_more(m, held, p, turn, e, r, mk, no, ng)))

def offload_one_ok(+parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, x: G.Moved, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +ne: Yes(safe_ways(near, parts, e, goal(e))), +ng: Yes(sends(e, r, goal(e))), +z: Ok(x, e, r)) -> Ok(G.offload_one(parts, t, i, near, x), e, r):
  match x:
    case G.Moved{G.Craft{+m, +held, +p, +turn}, +w}:
      (+y, +h) = z
      +a = {good_maker(m, e) : Bool}
      +mk = {R.and_l(a, none_of(held, e, r), h) : Yes(a)}
      crafted_ok(G.unload(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w), m, held, p, turn, w, e, r, mk, R.and_r(a, none_of(held, e, r), h), ng, y,
        unload_ok(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w, e, lo, y, goal_offer(m, near, parts, e, mk, ne)))
    case G.Moved{G.Belt{+load, +low, +nap} w}:
      z
    case G.Moved{G.Held{+it, +fr, +gt, +ag, +ts} w}:
      z
    case G.Moved{G.Lanes{+sn, +e1, +n1, +w1, +s1} w}:
      z
    case G.Moved{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} w}:
      z
    case G.Moved{G.Flips{+e1, +n1, +w1, +s1} w}:
      z
    case G.Moved{G.Lift{+tm, +ls, +pp} w}:
      z
    case G.Moved{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} w}:
      z
    case G.Moved{G.Still{} w}:
      z

def offload_ok(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +x: G.Moved, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +ne: Yes(safe_ways(near, parts, e, goal(e))), +ng: Yes(sends(e, r, goal(e))), +z: Ok(x, e, r)) -> Ok(G.offload(n, parts, t, i, near, x), e, r):
  match n:
    case 0n:
      z
    case 1n+m:
      offload_ok(m, parts, t, i, near, G.offload_one(parts, t, i, near, x), e, r, lo, ne, ng, offload_one_ok(parts, t, i, near, x, e, r, lo, ne, ng, z))

def less_zero(h: Nat, y: Yes(Nat.is_eq(h, 0n)), n: Nat) -> Yes(Nat.is_eq(Nat.sub(h, n), 0n)):
  match h n:
    case 0n 0n:
      {==}
    case 0n 1n+n:
      {==}
    case 1n+p n:
      Empty.absurd(Yes(Nat.is_eq(Nat.sub(1n+p, n), 0n)), M.clash(y))

def none_paid(held: +List<Nat>, needs: +List<Nat>, g: Nat, y: Yes(zero_at(held, g))) -> Yes(zero_at(G.paid(held, needs), g)):
  match held needs g:
    case Nil{} needs g:
      y
    case Con{h, t} Nil{} g:
      y
    case Con{h, t} Con{n, ns} 0n:
      less_zero(h, y, n)
    case Con{h, t} Con{n, ns} 1n+q:
      none_paid(t, ns, q, y)

def none_less(held: +List<Nat>, i: Nat, g: Nat, y: Yes(zero_at(held, g))) -> Yes(zero_at(G.less_at(held, i), g)):
  match held i g:
    case Nil{} i g:
      y
    case Con{h, t} 0n 0n:
      less_zero(h, y, 1n)
    case Con{h, t} 0n 1n+q:
      y
    case Con{h, t} 1n+p 0n:
      y
    case Con{h, t} 1n+p 1n+q:
      none_less(t, p, q, y)

def paid_none(+held: +List<Nat>, +needs: +List<Nat>, +e: Env, +r: Rule, y: Yes(none_of(held, e, r))) -> Yes(none_of(G.paid(held, needs), e, r)):
  +a = {Bool.not(strict(r)) : Bool}
  +c = {zero_at(G.paid(held, needs), bad(e)) : Bool}
  T.either(a, zero_at(held, bad(e)), Yes(Bool.or(a, c)), y, z => T.or_l(a, c, z), z => T.or_r(a, c, none_paid(held, needs, bad(e), z)))

def less_none(+held: +List<Nat>, +i: Nat, +e: Env, +r: Rule, y: Yes(none_of(held, e, r))) -> Yes(none_of(G.less_at(held, i), e, r)):
  +a = {Bool.not(strict(r)) : Bool}
  +c = {zero_at(G.less_at(held, i), bad(e)) : Bool}
  T.either(a, zero_at(held, bad(e)), Yes(Bool.or(a, c)), y, z => T.or_l(a, c, z), z => T.or_r(a, c, none_less(held, i, bad(e), z)))

def heat_ok(unfinished: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +full: U32, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +ne: Yes(safe_ways(near, parts, e, goal(e))), +ng: Yes(sends(e, r, goal(e))), +mk: Yes(good_maker(m, e)), +no: Yes(none_of(held, e, r)), +y: Good(w, e)) ->
    Ok(G.heat(unfinished, m, held, p, full, turn, parts, t, i, near, w), e, r):
  match unfinished:
    case True{}:
      (y, craft_ok(m, held, M.lower(p, G.whole_of(m)), turn, e, r, mk, no))
    case False{}:
      offload_ok(G.count_of(m), parts, t, i, near, G.Moved{G.Craft{m, G.paid(held, G.needs_of(m)), M.lower((p - full : U32), G.whole_of(m)), turn}, w}, e, r, lo, ne, ng,
        (y, craft_ok(m, G.paid(held, G.needs_of(m)), M.lower((p - full : U32), G.whole_of(m)), turn, e, r, mk, paid_none(held, G.needs_of(m), e, r, no))))

def cook_ok(ready: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +gain: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +ne: Yes(safe_ways(near, parts, e, goal(e))), +ng: Yes(sends(e, r, goal(e))), +mk: Yes(good_maker(m, e)), +no: Yes(none_of(held, e, r)), +y: Good(w, e)) -> Ok(G.cook(ready, m, held, p, turn, gain, full, parts, t, i, near, w), e, r):
  match ready:
    case True{}:
      +q = {M.rounded((p + gain : U32)) : U32}
      heat_ok(U32.is_lt(q, full), m, held, q, full, turn, parts, t, i, near, w, e, r, lo, ne, ng, mk, no, y)
    case False{}:
      (y, craft_ok(m, held, p, turn, e, r, mk, no))

def dumped_ok(out: Maybe<&2, G.Sent>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +e: Env, +r: Rule, +mk: Yes(good_maker(m, e)), +no: Yes(none_of(held, e, r)), +y: Good(w, e), z: OkSent(out, e)) -> Ok(G.dumped(out, m, held, p, turn, w), e, r):
  match out:
    case Some{G.Sent{+j, item, v}}:
      (z, craft_ok(m, G.less_at(held, G.makes_of(m)), p, j, e, r, mk, less_none(held, G.makes_of(m), e, r, no)))
    case None{}:
      (y, craft_ok(m, held, p, turn, e, r, mk, no))

def dump_if_ok(some: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +ne: Yes(safe_ways(near, parts, e, goal(e))), +mk: Yes(good_maker(m, e)), +no: Yes(none_of(held, e, r)), +y: Good(w, e)) -> Ok(G.dump_if(some, m, held, p, turn, parts, t, i, near, w), e, r):
  match some:
    case True{}:
      dumped_ok(G.unload(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w), m, held, p, turn, w, e, r, mk, no, y, unload_ok(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w, e, lo, y, goal_offer(m, near, parts, e, mk, ne)))
    case False{}:
      (y, craft_ok(m, held, p, turn, e, r, mk, no))

def dump_one_ok(+parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, x: G.Moved, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +ne: Yes(safe_ways(near, parts, e, goal(e))), +z: Ok(x, e, r)) -> Ok(G.dump_one(parts, t, i, near, x), e, r):
  match x:
    case G.Moved{G.Craft{+m, +held, +p, +turn}, +w}:
      (+y, +h) = z
      +a = {good_maker(m, e) : Bool}
      dump_if_ok(G.needed(G.nth0(held, G.makes_of(m))), m, held, p, turn, parts, t, i, near, w, e, r, lo, ne, R.and_l(a, none_of(held, e, r), h), R.and_r(a, none_of(held, e, r), h), y)
    case G.Moved{G.Belt{+load, +low, +nap} w}:
      z
    case G.Moved{G.Held{+it, +fr, +gt, +ag, +ts} w}:
      z
    case G.Moved{G.Lanes{+sn, +e1, +n1, +w1, +s1} w}:
      z
    case G.Moved{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} w}:
      z
    case G.Moved{G.Flips{+e1, +n1, +w1, +s1} w}:
      z
    case G.Moved{G.Lift{+tm, +ls, +pp} w}:
      z
    case G.Moved{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} w}:
      z
    case G.Moved{G.Still{} w}:
      z

def dump_all_ok(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +x: G.Moved, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +ne: Yes(safe_ways(near, parts, e, goal(e))), +z: Ok(x, e, r)) -> Ok(G.dump_all(n, parts, t, i, near, x), e, r):
  match n:
    case 0n:
      z
    case 1n+m:
      dump_all_ok(m, parts, t, i, near, G.dump_one(parts, t, i, near, x), e, r, lo, ne, dump_one_ok(parts, t, i, near, x, e, r, lo, ne, z))

def dump_ok(fire: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +x: G.Moved, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +ne: Yes(safe_ways(near, parts, e, goal(e))), +z: Ok(x, e, r)) -> Ok(G.dump(fire, parts, t, i, near, x), e, r):
  match fire:
    case False{}:
      z
    case True{}:
      dump_all_ok(G.moved_count(x), parts, t, i, near, x, e, r, lo, ne, z)

# The goal isn't the item that is missing.
def goal_sends(+e: Env, +r: Rule, +parts: +List<G.Part>, +lo: Yes(tidy(parts, e))) -> Yes(sends(e, r, goal(e))):
  T.or_r(Bool.not(strict(r)), Bool.not(Nat.is_eq(goal(e), bad(e))), R.and_l(Bool.not(Nat.is_eq(goal(e), bad(e))), tidy_from(parts, 0n, parts, e), lo))

# ---- Routers and distributors ----

def hub_send_ok(go: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +item: Nat, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +j: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +z: Yes(way_safe(G.part_at(parts, Some{to}), dir, e, rule_at(e, Some{to}), item)),
    +s: Yes(sends(e, r, item)), +y: Good(w, e)) -> Ok(G.hub_send(go, parts, t, i, item, from, gate, age, turns, j, to, dir, w), e, r):
  match go:
    case True{}:
      (to_found(parts, t, to, dir, B.plain(i), item, w, e, lo, {==}, z, y), {==})
    case False{}:
      (y, s)

# What is found for one item is that item.
def is_it(x: Maybe<&2, G.Found>, +item: Nat) -> Bool:
  match x:
    case None{}:
      True{}
    case Some{G.Found{n, to, dir, i}}:
      Nat.is_eq(i, item)

# Where it goes, the hub's own item is welcome.
def found_at(x: Maybe<&2, G.Found>, +parts: +List<G.Part>, +e: Env, +item: Nat) -> Bool:
  match x:
    case None{}:
      True{}
    case Some{G.Found{n, +to, +dir, i}}:
      way_safe(G.part_at(parts, Some{to}), dir, e, rule_at(e, Some{to}), item)

def at_found(got: Maybe<&2, Nat>, way: B.Way, +n: Nat, rest: Unit -> Maybe<&2, G.Found>, +ws: +List<B.Way>, +parts: +List<G.Part>, +e: Env, +item: Nat, +y: Yes(safe_ways(way <> ws, parts, e, item)), z: Yes(found_at(rest(Unit{}), parts, e, item))) ->
    Yes(found_at(G.found(got, way, n, rest), parts, e, item)):
  match got way:
    case Some{i} B.Way{+to, +dir}:
      R.and_l(way_safe(G.part_at(parts, Some{to}), dir, e, rule_at(e, Some{to}), item), safe_ways(ws, parts, e, item), y)
    case None{} way:
      z

def look_at(ws: +List<B.Way>, +n: Nat, +turn: Nat, +late: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +e: Env, +item: Nat, +y: Yes(safe_ways(ws, parts, e, item))) -> Yes(found_at(G.seek(ws, n, turn, late, parts, cells, f, o), parts, e, item)):
  match ws:
    case Nil{}:
      {==}
    case Con{+way, +q}:
      at_found(G.due(Bool.not(Bool.xor(Nat.is_le(turn, n), late)), parts, cells, f, o, way), way, n, u => G.seek(q, 1n+n, turn, late, parts, cells, f, o), q, parts, e, item, y,
        look_at(q, 1n+n, turn, late, parts, cells, f, o, e, item, way_rest(way, q, parts, e, item, y)))

def early_at(got: Maybe<&2, G.Found>, +ws: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +e: Env, +item: Nat, +y: Yes(safe_ways(ws, parts, e, item)), z: Yes(found_at(got, parts, e, item))) ->
    Yes(found_at(G.or_early(got, ws, turn, parts, cells, f, o), parts, e, item)):
  match got:
    case Some{x}:
      z
    case None{}:
      look_at(ws, 0n, turn, False{}, parts, cells, f, o, e, item, y)

def scan_at(+ws: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +e: Env, +item: Nat, +y: Yes(safe_ways(ws, parts, e, item))) -> Yes(found_at(G.scan(ws, turn, parts, cells, f, o), parts, e, item)):
  early_at(G.seek(ws, 0n, turn, True{}, parts, cells, f, o), ws, turn, parts, cells, f, o, e, item, y, look_at(ws, 0n, turn, True{}, parts, cells, f, o, e, item, y))

def hub_go_ok(got: Maybe<&2, G.Found>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +item: Nat, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +s: Yes(sends(e, r, item)), +y: Good(w, e), +z: Yes(found_at(got, parts, e, item))) ->
    Ok(G.hub_go(got, parts, t, i, item, from, gate, age, turns, w), e, r):
  match got:
    case None{}:
      (y, s)
    case Some{G.Found{+j, +to, +dir, it}}:
      hub_send_ok(Bool.or(Nat.is_le(8n, age), Bool.not(G.slow(List.get(&2, G.Part, parts, to)))), parts, t, i, item, from, gate, age, turns, j, to, dir, w, e, r, lo, z, s, y)

def hub_ok(held: Maybe<&2, Nat>, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +a: Yes(clear_ways(near, parts, e, r)), +h: Yes(pure_one(held, e, r)), +y: Good(w, e)) ->
    Ok(G.hub(held, from, gate, age, turns, parts, t, i, near, w), e, r):
  match held:
    case None{}:
      (y, {==})
    case Some{+it}:
      +of = {G.only(it, B.skip_if(gate, from)) : G.Offer}
      hub_go_ok(G.scan(near, G.nth0(turns, it), parts, G.cells_of(w), B.plain(i), of), parts, t, i, it, from, gate, Nat.min(8n, 1n+age), turns, w, e, r, lo, h, y,
        scan_at(near, G.nth0(turns, it), parts, G.cells_of(w), B.plain(i), of, e, it, ways_send(near, parts, e, r, it, a, h)))

# ---- Junctions ----

def ripe_ok(ripe: Bool, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +e: Env, +lo: Yes(tidy(parts, e)), +s: Yes(safe(G.part_at(parts, to), e, rule_at(e, to), item)), +y: Good(w, e)) -> OkWork(G.ripe_give(ripe, parts, t, to, dir, f, item, w), e):
  match ripe:
    case True{}:
      give_ok(parts, t, to, dir, f, item, w, e, lo, s, y)
    case False{}:
      Unit{}

def lane_go_ok(got: Maybe<&2, G.Work>, +item: Nat, +age: Nat, +rest: +List<G.Parcel>, +w: G.Work, +e: Env, +r: Rule, +h: Yes(pure_queue(G.Parcel{item, age} <> rest, e, r)), y: Good(w, e), z: OkWork(got, e)) -> OkPassed(G.lane_go(got, item, age, rest, w), e, r):
  match got:
    case Some{v}:
      (z, R.and_r(sends(e, r, item), pure_queue(rest, e, r), h))
    case None{}:
      (y, h)

def lane_ok(q: +List<G.Parcel>, +wait: Nat, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +o: Yes(clear(parts, e, r, to)), +h: Yes(pure_queue(q, e, r)), +y: Good(w, e)) -> OkPassed(G.lane(q, wait, parts, t, to, dir, f, w), e, r):
  match q:
    case Nil{}:
      (y, {==})
    case Con{G.Parcel{+item, +age}, +rest}:
      lane_go_ok(G.ripe_give(Nat.is_le(wait, age), parts, t, to, dir, f, item, w), item, age, rest, w, e, r, h, y,
        ripe_ok(Nat.is_le(wait, age), parts, t, to, dir, f, item, w, e, lo, clear_safe(parts, e, r, to, item, o, R.and_l(sends(e, r, item), pure_queue(rest, e, r), h)), y))

def older_pure(q: +List<G.Parcel>, +cap: Nat, +e: Env, +r: Rule, +h: Yes(pure_queue(q, e, r))) -> Yes(pure_queue(G.older(q, cap), e, r)):
  match q:
    case Nil{}:
      {==}
    case Con{G.Parcel{+item, age}, +rest}:
      R.and_i(sends(e, r, item), pure_queue(G.older(rest, cap), e, r), R.and_l(sends(e, r, item), pure_queue(rest, e, r), h), older_pure(rest, cap, e, r, R.and_r(sends(e, r, item), pure_queue(rest, e, r), h)))

def cross_s_ok(x: G.Passed, +a: +List<G.Parcel>, +b: +List<G.Parcel>, +c: +List<G.Parcel>, +t: B.Tick, +e: Env, +r: Rule, +ha: Yes(pure_queue(a, e, r)), +hb: Yes(pure_queue(b, e, r)), +hc: Yes(pure_queue(c, e, r)), y: OkPassed(x, e, r)) ->
    Ok(G.cross_s(x, a, b, c, t), e, r):
  match x:
    case G.Passed{+d, +v}:
      (+g, +hd) = y
      (g, four_i(pure_queue(G.older(a, 26n), e, r), pure_queue(G.older(b, 26n), e, r), pure_queue(G.older(c, 26n), e, r), pure_queue(G.older(d, 26n), e, r), older_pure(a, 26n, e, r, ha), older_pure(b, 26n, e, r, hb), older_pure(c, 26n, e, r, hc), older_pure(d, 26n, e, r, hd)))


def cross_w_ok(x: G.Passed, +a: +List<G.Parcel>, +b: +List<G.Parcel>, +d: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +o: Yes(clear_four(near, parts, e, r)), +ha: Yes(pure_queue(a, e, r)), +hb: Yes(pure_queue(b, e, r)), +hd: Yes(pure_queue(d, e, r)), +y: OkPassed(x, e, r)) ->
    Ok(G.cross_w(x, a, b, d, parts, t, i, near), e, r):
  match x:
    case G.Passed{+c, +v}:
      (+g, +hc) = y
      cross_s_ok(G.lane(d, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(i), v), a, b, c, t, e, r, ha, hb, hc,
        lane_ok(d, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(i), v, e, r, lo, pick_clear(near, Game.South{}, parts, e, r, o), hd, g))

def cross_n_ok(x: G.Passed, +a: +List<G.Parcel>, +c: +List<G.Parcel>, +d: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +o: Yes(clear_four(near, parts, e, r)), +ha: Yes(pure_queue(a, e, r)), +hc: Yes(pure_queue(c, e, r)), +hd: Yes(pure_queue(d, e, r)), +y: OkPassed(x, e, r)) ->
    Ok(G.cross_n(x, a, c, d, parts, t, i, near), e, r):
  match x:
    case G.Passed{+b, +v}:
      (+g, +hb) = y
      cross_w_ok(G.lane(c, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(i), v), a, b, d, parts, t, i, near, e, r, lo, o, ha, hb, hd,
        lane_ok(c, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(i), v, e, r, lo, pick_clear(near, Game.West{}, parts, e, r, o), hc, g))

def cross_e_ok(x: G.Passed, +b: +List<G.Parcel>, +c: +List<G.Parcel>, +d: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +o: Yes(clear_four(near, parts, e, r)), +hb: Yes(pure_queue(b, e, r)), +hc: Yes(pure_queue(c, e, r)), +hd: Yes(pure_queue(d, e, r)), +y: OkPassed(x, e, r)) ->
    Ok(G.cross_e(x, b, c, d, parts, t, i, near), e, r):
  match x:
    case G.Passed{+a, +v}:
      (+g, +ha) = y
      cross_n_ok(G.lane(b, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(i), v), a, c, d, parts, t, i, near, e, r, lo, o, ha, hc, hd,
        lane_ok(b, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(i), v, e, r, lo, pick_clear(near, Game.North{}, parts, e, r, o), hb, g))

def cross_ok(+a: +List<G.Parcel>, +b: +List<G.Parcel>, +c: +List<G.Parcel>, +d: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +o: Yes(clear_four(near, parts, e, r)), +v: G.Work, +h: Yes(pure(G.Lanes{True{}, a, b, c, d}, e, r)), +y: Good(v, e)) -> Ok(G.cross(a, b, c, d, parts, t, i, near, v), e, r):
  cross_e_ok(G.lane(a, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(i), v), b, c, d, parts, t, i, near, e, r, lo, o, four_2(pure_queue(a, e, r), pure_queue(b, e, r), pure_queue(c, e, r), pure_queue(d, e, r), h), four_3(pure_queue(a, e, r), pure_queue(b, e, r), pure_queue(c, e, r), pure_queue(d, e, r), h), four_4(pure_queue(a, e, r), pure_queue(b, e, r), pure_queue(c, e, r), pure_queue(d, e, r), h),
    lane_ok(a, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(i), v, e, r, lo, pick_clear(near, Game.East{}, parts, e, r, o), four_1(pure_queue(a, e, r), pure_queue(b, e, r), pure_queue(c, e, r), pure_queue(d, e, r), h), y))

# ---- What a store gives out ----

def pure_taken(x: G.Taken, +e: Env, +r: Rule) -> Bool:
  match x:
    case G.Taken{item, held, take}:
      Bool.and(pure_one(item, e, r), none_of(held, e, r))

def no_need(n: Nat, z: Yes(Nat.is_eq(n, 0n)), y: Yes(G.needed(n))) -> Empty:
  match n:
    case 0n:
      M.clash(y)
    case 1n+p:
      M.clash(z)

# What is held isn't what is lacking.
def held_sends(+held: +List<Nat>, +i: Nat, +e: Env, +r: Rule, +h: Yes(none_of(held, e, r)), +n: Yes(G.needed(G.nth0(held, i)))) -> Yes(sends(e, r, i)):
  +a = {Bool.not(strict(r)) : Bool}
  +b = {zero_at(held, bad(e)) : Bool}
  +c = {Bool.not(Nat.is_eq(i, bad(e))) : Bool}
  T.either(a, b, Yes(Bool.or(a, c)), h, z => T.or_l(a, c, z), +z => T.or_r(a, c, T.not_i(Nat.is_eq(i, bad(e)), +q => no_need(G.nth0(held, bad(e)), zero_is(held, bad(e), z), (%A.eq_of_is_eq(i, bad(e), q) : Yes(G.needed(G.nth0(held, _))) n)))))

# A place that is held, or none.
def holds_one(m: Maybe<&2, Nat>, +held: +List<Nat>) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{i}:
      G.needed(G.nth0(held, i))

def tail0(xs: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{h, t}:
      t

def skip(k: Nat, all: +List<Nat>) -> +List<Nat>:
  match k all:
    case 0n all:
      all
    case 1n+p Nil{}:
      Nil{}
    case 1n+p Con{h, t}:
      skip(p, t)

def skip_nil(k: Nat) -> {skip(k, Nil{}) == Nil{} : +List<Nat>}:
  match k:
    case 0n:
      {==}
    case 1n+p:
      {==}

def skip_more(k: Nat, all: +List<Nat>) -> {skip(1n+k, all) == tail0(skip(k, all)) : +List<Nat>}:
  match k all:
    case 0n Nil{}:
      {==}
    case 0n Con{h, t}:
      {==}
    case 1n++p Nil{}:
      {==}
    case 1n++p Con{h, t}:
      skip_more(p, t)

def skip_nth(k: Nat, all: +List<Nat>) -> {G.nth0(skip(k, all), 0n) == G.nth0(all, k) : Nat}:
  match k all:
    case 0n all:
      {==}
    case 1n+p Nil{}:
      {==}
    case 1n+p Con{h, t}:
      skip_nth(p, t)

# held is the store from the place k on.
def held_at(+k: Nat, +h: Nat, +t: +List<Nat>, +all: +List<Nat>, +s: {skip(k, all) == h <> t : +List<Nat>}) -> {h == G.nth0(all, k) : Nat}:
  %s : {G.nth0(_, 0n) == G.nth0(all, k) : Nat}
  skip_nth(k, all)

def held_on(+k: Nat, +h: Nat, +t: +List<Nat>, +all: +List<Nat>, +s: {skip(k, all) == h <> t : +List<Nat>}) -> {skip(1n+k, all) == t : +List<Nat>}:
  %s : {skip(1n+k, all) == tail0(_) : +List<Nat>}
  skip_more(k, all)

def one_or(yes: Bool, +k: Nat, rest: Unit -> Maybe<&2, Nat>, +all: +List<Nat>, a: Yes(yes) -> Yes(G.needed(G.nth0(all, k))), z: Yes(holds_one(rest(Unit{}), all))) -> Yes(holds_one(G.held_or(yes, k, rest), all)):
  match yes:
    case True{}:
      a({==})
    case False{}:
      z

def next_one(held: +List<Nat>, +k: Nat, +start: Nat, +late: Bool, +all: +List<Nat>, +s: {skip(k, all) == held : +List<Nat>}) -> Yes(holds_one(G.next_held(held, k, start, late), all)):
  match held:
    case Nil{}:
      {==}
    case Con{+h, +rest}:
      +c = {Bool.not(Bool.xor(Nat.is_le(start, k), late)) : Bool}
      one_or(Bool.and(G.needed(h), c), k, u => G.next_held(rest, 1n+k, start, late), all,
        z => (%held_at(k, h, rest, all, s) : Yes(G.needed(_)) R.and_l(G.needed(h), c, z)), next_one(rest, 1n+k, start, late, all, held_on(k, h, rest, all, s)))

def before_one(got: Maybe<&2, Nat>, +held: +List<Nat>, +start: Nat, y: Yes(holds_one(got, held))) -> Yes(holds_one(G.or_before(got, held, start), held)):
  match got:
    case Some{i}:
      y
    case None{}:
      next_one(held, 0n, start, False{}, held, {==})

def taken_ok(got: Maybe<&2, Nat>, +held: +List<Nat>, +take: Nat, +e: Env, +r: Rule, +h: Yes(none_of(held, e, r)), +n: Yes(holds_one(got, held))) -> Yes(pure_taken(G.taken_at(got, held, take), e, r)):
  match got:
    case None{}:
      h
    case Some{+i}:
      R.and_i(sends(e, r, i), none_of(G.less_at(held, i), e, r), held_sends(held, i, e, r, h, n), less_none(held, i, e, r, h))

def take_next_ok(+take: Nat, +held: +List<Nat>, +e: Env, +r: Rule, +h: Yes(none_of(held, e, r))) -> Yes(pure_taken(G.take_next(take, held), e, r)):
  taken_ok(G.or_before(G.next_held(held, 0n, take, True{}), held, take), held, take, e, r, h, before_one(G.next_held(held, 0n, take, True{}), held, take, next_one(held, 0n, take, True{}, held, {==})))

def room_take_ok(room: Bool, +take: Nat, +held: +List<Nat>, +e: Env, +r: Rule, +h: Yes(none_of(held, e, r))) -> Yes(pure_taken(G.room_take(room, take, held), e, r)):
  match room:
    case True{}:
      take_next_ok(take, held, e, r, h)
    case False{}:
      h

def item_if_ok(yes: Bool, +k: Nat, +rest: +List<Nat>, +e: Env, +r: Rule, a: Yes(yes) -> Yes(sends(e, r, k)), y: Yes(all_send(rest, e, r))) -> Yes(all_send(G.item_if(yes, k, rest), e, r)):
  match yes:
    case True{}:
      R.and_i(sends(e, r, k), all_send(rest, e, r), a({==}), y)
    case False{}:
      y

def has_needed(n: Nat, y: Yes(B.has(n))) -> Yes(G.needed(n)):
  match n:
    case 0n:
      Empty.absurd(Yes(False{}), M.clash(y))
    case 1n+p:
      {==}

def held_items_ok(held: +List<Nat>, +k: Nat, +all: +List<Nat>, +e: Env, +r: Rule, +s: {skip(k, all) == held : +List<Nat>}, +y: Yes(none_of(all, e, r))) -> Yes(all_send(G.held_items(held, k), e, r)):
  match held:
    case Nil{}:
      {==}
    case Con{+h, +rest}:
      item_if_ok(B.has(h), k, G.held_items(rest, 1n+k), e, r, z => held_sends(all, k, e, r, y, (%held_at(k, h, rest, all, s) : Yes(G.needed(_)) has_needed(h, z))), held_items_ok(rest, 1n+k, all, e, r, held_on(k, h, rest, all, s), y))

# ---- Bridges and phase conveyors ----


def bridge_out_ok(beat: Bool, +q: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +o: Yes(clear(parts, e, r, Some{to})), +y: Good(w, e), +h: Yes(pure_queue(q, e, r))) -> OkPassed(G.bridge_out(beat, q, parts, t, i, to, dir, w), e, r):
  match beat:
    case True{}:
      lane_ok(q, 74n, parts, t, Some{to}, dir, B.linked(i), w, e, r, lo, o, h, y)
    case False{}:
      (y, h)

def bridge_done_ok(x: G.Passed, +held: +List<Nat>, +take: Nat, +turn: Nat, +e: Env, +r: Rule, +n: Yes(none_of(held, e, r)), y: OkPassed(x, e, r)) -> Ok(G.bridge_done(x, held, take, turn), e, r):
  match x:
    case G.Passed{+rest, +v}:
      (+g, +h) = y
      (g, R.and_i(none_of(held, e, r), pure_queue(rest, e, r), n, h))

def pushed_ok(item: Maybe<&2, Nat>, +q: +List<G.Parcel>, +e: Env, +r: Rule, +h: Yes(pure_queue(q, e, r)), +s: Yes(pure_one(item, e, r))) -> Yes(pure_queue(G.pushed(item, q), e, r)):
  match item:
    case Some{+i}:
      add_pure(q, i, 0n, e, r, h, s)
    case None{}:
      h

def bridge_ok(tk: G.Taken, +buffer: +List<G.Parcel>, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +o: Yes(clear(parts, e, r, Some{to})), +y: Good(w, e), +h: Yes(pure_queue(buffer, e, r)), +n: Yes(pure_taken(tk, e, r))) -> Ok(G.bridge(tk, buffer, turn, parts, t, i, to, dir, w), e, r):
  match tk:
    case G.Taken{+item, +held, +take}:
      bridge_done_ok(G.bridge_out(B.beat_of(t), G.pushed(item, buffer), parts, t, i, to, dir, w), held, take, turn, e, r, R.and_r(pure_one(item, e, r), none_of(held, e, r), n),
        bridge_out_ok(B.beat_of(t), G.pushed(item, buffer), parts, t, i, to, dir, w, e, r, lo, o, y, pushed_ok(item, buffer, e, r, h, R.and_l(pure_one(item, e, r), none_of(held, e, r), n))))

def stock_ok(+held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +had: Bool, +e: Env, +r: Rule, n: Yes(none_of(held, e, r)), h: Yes(pure_queue(buffer, e, r))) -> Yes(pure(G.Stock{held, take, turn, buffer, count, had}, e, r)):
  R.and_i(none_of(held, e, r), pure_queue(buffer, e, r), n, h)

def phase_back_ok(got: Maybe<&2, G.Work>, +it: Nat, +held: +List<Nat>, +take: Nat, +turn: Nat, +count: Nat, +w: G.Work, +e: Env, +r: Rule, +n: Yes(none_of(held, e, r)), +s: Yes(sends(e, r, it)), +y: Good(w, e), z: OkWork(got, e)) ->
    Ok(G.phase_back(got, it, held, take, turn, count, w), e, r):
  match got:
    case Some{+v}:
      (z, stock_ok(held, take, turn, Nil{}, count, True{}, e, r, n, {==}))
    case None{}:
      (y, stock_ok(G.more_at(held, it), take, turn, Nil{}, count, True{}, e, r, more_none(held, it, e, r, n, s), {==}))

def phase_sent_ok(tk: G.Taken, +count: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +o: Yes(clear(parts, e, r, Some{to})), +y: Good(w, e), +n: Yes(pure_taken(tk, e, r))) -> Ok(G.phase_sent(tk, count, turn, parts, t, i, to, dir, w), e, r):
  match tk:
    case G.Taken{None{}, +held, +take}:
      (y, stock_ok(held, take, turn, Nil{}, count, True{}, e, r, n, {==}))
    case G.Taken{Some{+it}, +held, +take}:
      +s = {R.and_l(sends(e, r, it), none_of(held, e, r), n) : Yes(sends(e, r, it))}
      phase_back_ok(G.give(parts, t, Some{to}, dir, B.linked(i), it, w), it, held, take, turn, count, w, e, r, R.and_r(sends(e, r, it), none_of(held, e, r), n), s, y,
        give_ok(parts, t, Some{to}, dir, B.linked(i), it, w, e, lo, clear_safe(parts, e, r, Some{to}, it, o, s), y))

def phase_go_ok(now: Bool, +count: Nat, +take: Nat, +held: +List<Nat>, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +o: Yes(clear(parts, e, r, Some{to})), +y: Good(w, e), +n: Yes(none_of(held, e, r))) -> Ok(G.phase_go(now, count, take, held, turn, parts, t, i, to, dir, w), e, r):
  match now:
    case False{}:
      (y, stock_ok(held, take, turn, Nil{}, count, True{}, e, r, n, {==}))
    case True{}:
      phase_sent_ok(G.take_next(take, held), Nat.sub(count, 2n), turn, parts, t, i, to, dir, w, e, r, lo, o, y, take_next_ok(take, held, e, r, n))

def out_go_ok(x: Maybe<&2, G.Sent>, +held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +w: G.Work, +e: Env, +r: Rule, +n: Yes(none_of(held, e, r)), +h: Yes(pure_queue(buffer, e, r)), +y: Good(w, e), z: OkSent(x, e)) ->
    Ok(G.out_go(x, held, take, turn, buffer, count, w), e, r):
  match x:
    case None{}:
      (y, stock_ok(held, take, turn, buffer, count, False{}, e, r, n, h))
    case Some{G.Sent{+j, +item, +v}}:
      (z, stock_ok(G.less_at(held, item), take, j, buffer, count, False{}, e, r, less_none(held, item, e, r, n), h))

def hand_out_ok(+held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +open: B.Sides, +near: +List<B.Way>, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +a: Yes(clear_ways(near, parts, e, r)), +n: Yes(none_of(held, e, r)),
    +h: Yes(pure_queue(buffer, e, r)), +y: Good(w, e)) -> Ok(G.hand_out(held, take, turn, buffer, count, parts, t, i, open, near, w), e, r):
  +of = {G.Offer{G.held_items(held, 0n), open, None{}} : G.Offer}
  +got = {G.scan(near, turn, parts, G.cells_of(w), B.plain(i), of) : Maybe<&2, G.Found>}
  out_go_ok(G.emit(got, parts, t, B.plain(i), w), held, take, turn, buffer, count, w, e, r, n, h, y,
    emit_ok(got, parts, t, B.plain(i), w, e, lo, {==}, y, scan_ok(near, turn, parts, G.cells_of(w), B.plain(i), of, e, offers_send(G.held_items(held, 0n), near, parts, e, r, a, held_items_ok(held, 0n, held, e, r, {==}, n)))))

def span_ok(to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +had: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)),
    +a: Yes(clear_link(to, near, parts, e, r)), +n: Yes(none_of(held, e, r)), +h: Yes(pure_queue(buffer, e, r)), +y: Good(w, e)) -> Ok(G.span(to, phase, powered, open, near, held, take, turn, buffer, count, had, parts, t, i, w), e, r):
  match to phase:
    case None{} phase:
      hand_out_ok(held, take, turn, buffer, count, parts, t, i, open, near, w, e, r, lo, a, n, h, y)
    case Some{B.Way{+j, +d}} False{}:
      bridge_ok(G.room_take(Nat.is_lt(G.qlen(buffer), 14n), take, held), G.older(buffer, 74n), turn, parts, t, i, j, d, w, e, r, lo, a, y, older_pure(buffer, 74n, e, r, h), room_take_ok(Nat.is_lt(G.qlen(buffer), 14n), take, held, e, r, n))
    case Some{B.Way{+j, +d}} True{}:
      +c = {Nat.add(count, M.ones(Bool.and(B.warm_of(t), Bool.and(powered, had)))) : Nat}
      phase_go_ok(Nat.is_le(2n, c), c, take, held, turn, parts, t, i, j, d, w, e, r, lo, a, y, n)

# ---- Unloaders ----

def not_bin(r: Rule) -> Bool:
  match r:
    case Bin{}:
      False{}
    case Dead{c}:
      False{}
    case o:
      True{}

# A Mixer moves nothing but what machines take.
def heeds(+e: Env, r: Rule, item: Nat) -> Bool:
  Bool.or(Bool.not(is_mixer(r)), Bool.not(Nat.is_eq(item, goal(e))))

# A block that gives an item has one the unloader may move.
def st_ok(s: B.Stat, +item: Nat, +e: Env, +r: Rule) -> Bool:
  match s:
    case B.Stat{+to, +dir, used, load, gives, takes}:
      Bool.and(pal_to(r, rule_at(e, Some{to}), dir), Bool.and(Bool.or(Bool.not(gives), Bool.and(pal(r, rule_at(e, Some{to})), Bool.and(sends(e, r, item), not_bin(rule_at(e, Some{to}))))), Bool.or(Bool.not(takes), Bool.and(pal(r, rule_at(e, Some{to})), heeds(e, r, item)))))

def sts_ok(ss: +List<B.Stat>, +item: Nat, +e: Env, +r: Rule) -> Bool:
  match ss:
    case Nil{}:
      True{}
    case Con{s, q}:
      Bool.and(st_ok(s, item, e, r), sts_ok(q, item, e, r))

def st_maybe(s: Maybe<&2, B.Stat>, +item: Nat, +e: Env, +r: Rule) -> Bool:
  match s:
    case None{}:
      True{}
    case Some{x}:
      st_ok(x, item, e, r)

def not_zero_need(n: Nat, y: Yes(Bool.not(Nat.is_eq(n, 0n)))) -> Yes(G.needed(n)):
  match n:
    case 0n:
      Empty.absurd(Yes(False{}), M.clash(y))
    case 1n+p:
      {==}

def tray_same(b: Bool, +i: Nat, +count: Nat, +item: Nat, q: {Nat.is_eq(i, item) == b : Bool}, +e: Env, +r: Rule, +h: Yes(sends(e, r, i)), y: Yes(Bool.not(Nat.is_eq(B.count_if(b, count), 0n)))) -> Yes(sends(e, r, item)):
  match b:
    case True{}:
      %A.eq_of_is_eq(i, item, q) : Yes(sends(e, r, _))
      h
    case False{}:
      Empty.absurd(Yes(sends(e, r, item)), M.clash(y))

def tray_sends(last: Maybe<&2, Nat>, +count: Nat, +item: Nat, +e: Env, +r: Rule, +h: Yes(pure_one(last, e, r)), y: Yes(Bool.not(Nat.is_eq(G.tray_count(last, count, item), 0n)))) -> Yes(sends(e, r, item)):
  match last:
    case None{}:
      Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
    case Some{+i}:
      tray_same(Nat.is_eq(i, item), i, count, item, {==}, e, r, h, y)

def gives_sends(cell: Maybe<&2, G.Cell>, part: Maybe<&2, G.Part>, +item: Nat, +e: Env, +r: Rule, +h: Pure(cell, e, r), +y: Yes(G.gives_at(part, cell, item))) -> Yes(sends(e, r, item)):
  match cell:
    case None{}:
      match part:
        case None{}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Hub{+nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Cross{+nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Gate{+kd, +it, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Stack{+dk, +fr, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Sink{+gl}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Fixed{}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
    case Some{G.Craft{+m, +held, +p, +turn}}:
      match part:
        case Some{G.Stack{dock, front, near}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case None{}:
          held_sends(held, item, e, r, R.and_r(good_maker(m, e), none_of(held, e, r), h), not_zero_need(G.nth0(held, item), y))
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          held_sends(held, item, e, r, R.and_r(good_maker(m, e), none_of(held, e, r), h), not_zero_need(G.nth0(held, item), y))
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          held_sends(held, item, e, r, R.and_r(good_maker(m, e), none_of(held, e, r), h), not_zero_need(G.nth0(held, item), y))
        case Some{G.Hub{+nr}}:
          held_sends(held, item, e, r, R.and_r(good_maker(m, e), none_of(held, e, r), h), not_zero_need(G.nth0(held, item), y))
        case Some{G.Cross{+nr}}:
          held_sends(held, item, e, r, R.and_r(good_maker(m, e), none_of(held, e, r), h), not_zero_need(G.nth0(held, item), y))
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          held_sends(held, item, e, r, R.and_r(good_maker(m, e), none_of(held, e, r), h), not_zero_need(G.nth0(held, item), y))
        case Some{G.Gate{+kd, +it, +nr}}:
          held_sends(held, item, e, r, R.and_r(good_maker(m, e), none_of(held, e, r), h), not_zero_need(G.nth0(held, item), y))
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          held_sends(held, item, e, r, R.and_r(good_maker(m, e), none_of(held, e, r), h), not_zero_need(G.nth0(held, item), y))
        case Some{G.Sink{+gl}}:
          held_sends(held, item, e, r, R.and_r(good_maker(m, e), none_of(held, e, r), h), not_zero_need(G.nth0(held, item), y))
        case Some{G.Fixed{}}:
          held_sends(held, item, e, r, R.and_r(good_maker(m, e), none_of(held, e, r), h), not_zero_need(G.nth0(held, item), y))
    case Some{G.Tray{+last, +count, +full, +cool, +warm, +turn}}:
      match part:
        case Some{G.Stack{+dock, front, near}}:
          tray_sends(last, count, item, e, r, h, R.and_r(Bool.not(B.loads(dock)), Bool.not(Nat.is_eq(G.tray_count(last, count, item), 0n)), y))
        case None{}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Hub{+nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Cross{+nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Gate{+kd, +it, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Sink{+gl}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Fixed{}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
    case Some{G.Belt{+load, +low, +nap} }:
      match part:
        case None{}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Hub{+nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Cross{+nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Gate{+kd, +it, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Stack{+dk, +fr, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Sink{+gl}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Fixed{}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
    case Some{G.Held{+it, +fr, +gt, +ag, +ts} }:
      match part:
        case None{}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Hub{+nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Cross{+nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Gate{+kd, +it, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Stack{+dk, +fr, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Sink{+gl}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Fixed{}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1} }:
      match part:
        case None{}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Hub{+nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Cross{+nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Gate{+kd, +it, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Stack{+dk, +fr, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Sink{+gl}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Fixed{}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} }:
      match part:
        case None{}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Hub{+nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Cross{+nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Gate{+kd, +it, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Stack{+dk, +fr, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Sink{+gl}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Fixed{}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
    case Some{G.Flips{+e1, +n1, +w1, +s1} }:
      match part:
        case None{}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Hub{+nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Cross{+nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Gate{+kd, +it, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Stack{+dk, +fr, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Sink{+gl}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Fixed{}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
    case Some{G.Lift{+tm, +ls, +pp} }:
      match part:
        case None{}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Hub{+nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Cross{+nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Gate{+kd, +it, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Stack{+dk, +fr, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Sink{+gl}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Fixed{}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
    case Some{G.Still{} }:
      match part:
        case None{}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Hub{+nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Cross{+nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Gate{+kd, +it, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Stack{+dk, +fr, +nr}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Sink{+gl}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))
        case Some{G.Fixed{}}:
          Empty.absurd(Yes(sends(e, r, item)), M.clash(y))

def picks_ok(r: Rule, +item: Nat, +e: Env) -> Bool:
  Bool.or(Bool.not(is_picks(r)), Bool.not(Nat.is_eq(item, bad(e))))

# What a neighbour gives is what the unloader may move.
def pal_sends(q: Rule, r: Rule, +item: Nat, +e: Env, y: Yes(pal(r, q)), k: Yes(picks_ok(r, item, e)), s: Yes(sends(e, q, item)), n: Yes(not_bin(q))) -> Yes(sends(e, r, item)):
  match q r:
    case Any{} Any{}:
      {==}
    case Any{} Lacks{}:
      Empty.absurd(Yes(sends(e, Lacks{}, item)), M.clash(y))
    case Any{} Picks{}:
      k
    case Any{} Den{}:
      {==}
    case Any{} Free{}:
      {==}
    case Any{} Near{}:
      {==}
    case Any{} Heavy{+hk, +hv}:
      {==}
    case Any{} Mixer{}:
      {==}
    case Any{} Bin{}:
      {==}
    case Any{} Same{+c1}:
      {==}
    case Any{} Dead{+c1}:
      {==}
    case Any{} Wall{+c1, +wc1}:
      {==}
    case Any{} Fresh{+p1, +n1, +a1, +b1}:
      {==}
    case Lacks{} Any{}:
      {==}
    case Lacks{} Lacks{}:
      s
    case Lacks{} Picks{}:
      k
    case Lacks{} Den{}:
      {==}
    case Lacks{} Free{}:
      {==}
    case Lacks{} Near{}:
      {==}
    case Lacks{} Heavy{+hk, +hv}:
      {==}
    case Lacks{} Mixer{}:
      {==}
    case Lacks{} Bin{}:
      {==}
    case Lacks{} Same{+c1}:
      {==}
    case Lacks{} Dead{+c1}:
      {==}
    case Lacks{} Wall{+c1, +wc1}:
      {==}
    case Lacks{} Fresh{+p1, +n1, +a1, +b1}:
      {==}
    case Picks{} Any{}:
      {==}
    case Picks{} Lacks{}:
      s
    case Picks{} Picks{}:
      k
    case Picks{} Den{}:
      {==}
    case Picks{} Free{}:
      {==}
    case Picks{} Near{}:
      {==}
    case Picks{} Heavy{+hk, +hv}:
      {==}
    case Picks{} Mixer{}:
      {==}
    case Picks{} Bin{}:
      {==}
    case Picks{} Same{+c1}:
      {==}
    case Picks{} Dead{+c1}:
      {==}
    case Picks{} Wall{+c1, +wc1}:
      {==}
    case Picks{} Fresh{+p1, +n1, +a1, +b1}:
      {==}
    case Den{} Any{}:
      {==}
    case Free{} Any{}:
      {==}
    case Near{} Any{}:
      {==}
    case Heavy{+hk, +hv} Any{}:
      {==}
    case Den{} Lacks{}:
      Empty.absurd(Yes(sends(e, Lacks{}, item)), M.clash(y))
    case Free{} Lacks{}:
      Empty.absurd(Yes(sends(e, Lacks{}, item)), M.clash(y))
    case Near{} Lacks{}:
      Empty.absurd(Yes(sends(e, Lacks{}, item)), M.clash(y))
    case Heavy{+hk, +hv} Lacks{}:
      Empty.absurd(Yes(sends(e, Lacks{}, item)), M.clash(y))
    case Den{} Picks{}:
      k
    case Free{} Picks{}:
      k
    case Near{} Picks{}:
      k
    case Heavy{+hk, +hv} Picks{}:
      k
    case Den{} Den{}:
      {==}
    case Den{} Free{}:
      {==}
    case Den{} Near{}:
      {==}
    case Den{} Heavy{+hk, +hv}:
      {==}
    case Free{} Den{}:
      {==}
    case Free{} Free{}:
      {==}
    case Free{} Near{}:
      {==}
    case Free{} Heavy{+hk, +hv}:
      {==}
    case Near{} Den{}:
      {==}
    case Near{} Free{}:
      {==}
    case Near{} Near{}:
      {==}
    case Near{} Heavy{+hk, +hv}:
      {==}
    case Heavy{+hk, +hv} Den{}:
      {==}
    case Heavy{+hk, +hv} Free{}:
      {==}
    case Heavy{+hk, +hv} Near{}:
      {==}
    case Heavy{+hk, +hv} Heavy{+hk1, +hv1}:
      {==}
    case Den{} Mixer{}:
      {==}
    case Free{} Mixer{}:
      {==}
    case Near{} Mixer{}:
      {==}
    case Heavy{+hk, +hv} Mixer{}:
      {==}
    case Den{} Bin{}:
      {==}
    case Free{} Bin{}:
      {==}
    case Near{} Bin{}:
      {==}
    case Heavy{+hk, +hv} Bin{}:
      {==}
    case Den{} Same{+c1}:
      {==}
    case Den{} Dead{+c1}:
      {==}
    case Den{} Wall{+c1, +wc1}:
      {==}
    case Free{} Same{+c1}:
      {==}
    case Free{} Dead{+c1}:
      {==}
    case Free{} Wall{+c1, +wc1}:
      {==}
    case Near{} Same{+c1}:
      {==}
    case Near{} Dead{+c1}:
      {==}
    case Near{} Wall{+c1, +wc1}:
      {==}
    case Heavy{+hk, +hv} Same{+c1}:
      {==}
    case Heavy{+hk, +hv} Dead{+c1}:
      {==}
    case Heavy{+hk, +hv} Wall{+c1, +wc1}:
      {==}
    case Den{} Fresh{+p1, +n1, +a1, +b1}:
      {==}
    case Free{} Fresh{+p1, +n1, +a1, +b1}:
      {==}
    case Near{} Fresh{+p1, +n1, +a1, +b1}:
      {==}
    case Heavy{+hk, +hv} Fresh{+p1, +n1, +a1, +b1}:
      {==}
    case Mixer{} Any{}:
      {==}
    case Mixer{} Lacks{}:
      Empty.absurd(Yes(sends(e, Lacks{}, item)), M.clash(y))
    case Mixer{} Picks{}:
      k
    case Mixer{} Den{}:
      {==}
    case Mixer{} Free{}:
      {==}
    case Mixer{} Near{}:
      {==}
    case Mixer{} Heavy{+hk, +hv}:
      {==}
    case Mixer{} Mixer{}:
      {==}
    case Mixer{} Bin{}:
      {==}
    case Mixer{} Same{+c1}:
      {==}
    case Mixer{} Dead{+c1}:
      {==}
    case Mixer{} Wall{+c1, +wc1}:
      {==}
    case Mixer{} Fresh{+p1, +n1, +a1, +b1}:
      {==}
    case Bin{} Any{}:
      {==}
    case Bin{} Lacks{}:
      Empty.absurd(Yes(sends(e, Lacks{}, item)), M.clash(n))
    case Bin{} Picks{}:
      k
    case Bin{} Den{}:
      {==}
    case Bin{} Free{}:
      {==}
    case Bin{} Near{}:
      {==}
    case Bin{} Heavy{+hk, +hv}:
      {==}
    case Bin{} Mixer{}:
      {==}
    case Bin{} Bin{}:
      {==}
    case Bin{} Same{+c1}:
      {==}
    case Bin{} Dead{+c1}:
      {==}
    case Bin{} Wall{+c1, +wc1}:
      {==}
    case Bin{} Fresh{+p1, +n1, +a1, +b1}:
      {==}
    case Same{+c} Any{}:
      {==}
    case Dead{+c} Any{}:
      {==}
    case Wall{+c, +wc} Any{}:
      {==}
    case Same{+c} Lacks{}:
      Empty.absurd(Yes(sends(e, Lacks{}, item)), M.clash(y))
    case Dead{+c} Lacks{}:
      Empty.absurd(Yes(sends(e, Lacks{}, item)), M.clash(y))
    case Wall{+c, +wc} Lacks{}:
      Empty.absurd(Yes(sends(e, Lacks{}, item)), M.clash(y))
    case Same{+c} Picks{}:
      k
    case Dead{+c} Picks{}:
      k
    case Wall{+c, +wc} Picks{}:
      k
    case Same{+c} Den{}:
      {==}
    case Dead{+c} Den{}:
      {==}
    case Wall{+c, +wc} Den{}:
      {==}
    case Same{+c} Free{}:
      {==}
    case Dead{+c} Free{}:
      {==}
    case Wall{+c, +wc} Free{}:
      {==}
    case Same{+c} Near{}:
      {==}
    case Dead{+c} Near{}:
      {==}
    case Wall{+c, +wc} Near{}:
      {==}
    case Same{+c} Heavy{+hk, +hv}:
      {==}
    case Dead{+c} Heavy{+hk, +hv}:
      {==}
    case Wall{+c, +wc} Heavy{+hk, +hv}:
      {==}
    case Same{+c} Mixer{}:
      {==}
    case Dead{+c} Mixer{}:
      {==}
    case Wall{+c, +wc} Mixer{}:
      {==}
    case Same{+c} Bin{}:
      {==}
    case Dead{+c} Bin{}:
      {==}
    case Wall{+c, +wc} Bin{}:
      {==}
    case Same{+c} Same{+c1}:
      {==}
    case Dead{+c} Same{+c1}:
      {==}
    case Same{+c} Dead{+c1}:
      {==}
    case Dead{+c} Dead{+c1}:
      {==}
    case Wall{+c, +wc} Same{+c1}:
      {==}
    case Wall{+c, +wc} Dead{+c1}:
      {==}
    case Same{+c} Wall{+c1, +wc1}:
      {==}
    case Dead{+c} Wall{+c1, +wc1}:
      {==}
    case Wall{+c, +wc} Wall{+c1, +wc1}:
      {==}
    case Same{+c} Fresh{+p1, +n1, +a1, +b1}:
      {==}
    case Dead{+c} Fresh{+p1, +n1, +a1, +b1}:
      {==}
    case Wall{+c, +wc} Fresh{+p1, +n1, +a1, +b1}:
      {==}
    case Fresh{+p, +n, +a, +b} Any{}:
      {==}
    case Fresh{+p, +n, +a, +b} Lacks{}:
      Empty.absurd(Yes(sends(e, Lacks{}, item)), M.clash(y))
    case Fresh{+p, +n, +a, +b} Picks{}:
      k
    case Fresh{+p, +n, +a, +b} Den{}:
      {==}
    case Fresh{+p, +n, +a, +b} Free{}:
      {==}
    case Fresh{+p, +n, +a, +b} Near{}:
      {==}
    case Fresh{+p, +n, +a, +b} Heavy{+hk, +hv}:
      {==}
    case Fresh{+p, +n, +a, +b} Mixer{}:
      {==}
    case Fresh{+p, +n, +a, +b} Bin{}:
      {==}
    case Fresh{+p, +n, +a, +b} Same{+c1}:
      {==}
    case Fresh{+p, +n, +a, +b} Dead{+c1}:
      {==}
    case Fresh{+p, +n, +a, +b} Wall{+c1, +wc1}:
      {==}
    case Fresh{+p, +n, +a, +b} Fresh{+p1, +n1, +a1, +b1}:
      {==}

# What an unloader moves, its neighbours take.
def pal_allows(q: Rule, r: Rule, +item: Nat, +e: Env, y: Yes(pal(r, q)), s: Yes(sends(e, r, item))) -> Yes(allows(e, q, item)):
  match q r:
    case Any{} Any{}:
      {==}
    case Any{} Lacks{}:
      {==}
    case Any{} Picks{}:
      {==}
    case Any{} Den{}:
      {==}
    case Any{} Free{}:
      {==}
    case Any{} Near{}:
      {==}
    case Any{} Heavy{+hk, +hv}:
      {==}
    case Any{} Mixer{}:
      {==}
    case Any{} Bin{}:
      {==}
    case Any{} Same{+c1}:
      {==}
    case Any{} Dead{+c1}:
      {==}
    case Any{} Wall{+c1, +wc1}:
      {==}
    case Any{} Fresh{+p1, +n1, +a1, +b1}:
      {==}
    case Lacks{} Any{}:
      Empty.absurd(Yes(allows(e, Lacks{}, item)), M.clash(y))
    case Lacks{} Lacks{}:
      s
    case Lacks{} Picks{}:
      s
    case Lacks{} Den{}:
      Empty.absurd(Yes(allows(e, Lacks{}, item)), M.clash(y))
    case Lacks{} Free{}:
      Empty.absurd(Yes(allows(e, Lacks{}, item)), M.clash(y))
    case Lacks{} Near{}:
      Empty.absurd(Yes(allows(e, Lacks{}, item)), M.clash(y))
    case Lacks{} Heavy{+hk, +hv}:
      Empty.absurd(Yes(allows(e, Lacks{}, item)), M.clash(y))
    case Lacks{} Mixer{}:
      Empty.absurd(Yes(allows(e, Lacks{}, item)), M.clash(y))
    case Lacks{} Bin{}:
      Empty.absurd(Yes(allows(e, Lacks{}, item)), M.clash(y))
    case Lacks{} Same{+c1}:
      Empty.absurd(Yes(allows(e, Lacks{}, item)), M.clash(y))
    case Lacks{} Dead{+c1}:
      Empty.absurd(Yes(allows(e, Lacks{}, item)), M.clash(y))
    case Lacks{} Wall{+c1, +wc1}:
      Empty.absurd(Yes(allows(e, Lacks{}, item)), M.clash(y))
    case Lacks{} Fresh{+p1, +n1, +a1, +b1}:
      Empty.absurd(Yes(allows(e, Lacks{}, item)), M.clash(y))
    case Picks{} Any{}:
      Empty.absurd(Yes(allows(e, Picks{}, item)), M.clash(y))
    case Picks{} Lacks{}:
      Empty.absurd(Yes(allows(e, Picks{}, item)), M.clash(y))
    case Picks{} Picks{}:
      Empty.absurd(Yes(allows(e, Picks{}, item)), M.clash(y))
    case Picks{} Den{}:
      Empty.absurd(Yes(allows(e, Picks{}, item)), M.clash(y))
    case Picks{} Free{}:
      Empty.absurd(Yes(allows(e, Picks{}, item)), M.clash(y))
    case Picks{} Near{}:
      Empty.absurd(Yes(allows(e, Picks{}, item)), M.clash(y))
    case Picks{} Heavy{+hk, +hv}:
      Empty.absurd(Yes(allows(e, Picks{}, item)), M.clash(y))
    case Picks{} Mixer{}:
      Empty.absurd(Yes(allows(e, Picks{}, item)), M.clash(y))
    case Picks{} Bin{}:
      Empty.absurd(Yes(allows(e, Picks{}, item)), M.clash(y))
    case Picks{} Same{+c1}:
      Empty.absurd(Yes(allows(e, Picks{}, item)), M.clash(y))
    case Picks{} Dead{+c1}:
      Empty.absurd(Yes(allows(e, Picks{}, item)), M.clash(y))
    case Picks{} Wall{+c1, +wc1}:
      Empty.absurd(Yes(allows(e, Picks{}, item)), M.clash(y))
    case Picks{} Fresh{+p1, +n1, +a1, +b1}:
      Empty.absurd(Yes(allows(e, Picks{}, item)), M.clash(y))
    case Den{} Any{}:
      {==}
    case Free{} Any{}:
      {==}
    case Near{} Any{}:
      {==}
    case Heavy{+hk, +hv} Any{}:
      {==}
    case Den{} Lacks{}:
      {==}
    case Free{} Lacks{}:
      {==}
    case Near{} Lacks{}:
      {==}
    case Heavy{+hk, +hv} Lacks{}:
      {==}
    case Den{} Picks{}:
      {==}
    case Free{} Picks{}:
      {==}
    case Near{} Picks{}:
      {==}
    case Heavy{+hk, +hv} Picks{}:
      {==}
    case Den{} Den{}:
      {==}
    case Den{} Free{}:
      {==}
    case Den{} Near{}:
      {==}
    case Den{} Heavy{+hk, +hv}:
      {==}
    case Free{} Den{}:
      {==}
    case Free{} Free{}:
      {==}
    case Free{} Near{}:
      {==}
    case Free{} Heavy{+hk, +hv}:
      {==}
    case Near{} Den{}:
      {==}
    case Near{} Free{}:
      {==}
    case Near{} Near{}:
      {==}
    case Near{} Heavy{+hk, +hv}:
      {==}
    case Heavy{+hk, +hv} Den{}:
      {==}
    case Heavy{+hk, +hv} Free{}:
      {==}
    case Heavy{+hk, +hv} Near{}:
      {==}
    case Heavy{+hk, +hv} Heavy{+hk1, +hv1}:
      {==}
    case Den{} Mixer{}:
      {==}
    case Free{} Mixer{}:
      {==}
    case Near{} Mixer{}:
      {==}
    case Heavy{+hk, +hv} Mixer{}:
      {==}
    case Den{} Bin{}:
      {==}
    case Free{} Bin{}:
      {==}
    case Near{} Bin{}:
      {==}
    case Heavy{+hk, +hv} Bin{}:
      {==}
    case Den{} Same{+c1}:
      {==}
    case Den{} Dead{+c1}:
      {==}
    case Den{} Wall{+c1, +wc1}:
      {==}
    case Free{} Same{+c1}:
      {==}
    case Free{} Dead{+c1}:
      {==}
    case Free{} Wall{+c1, +wc1}:
      {==}
    case Near{} Same{+c1}:
      {==}
    case Near{} Dead{+c1}:
      {==}
    case Near{} Wall{+c1, +wc1}:
      {==}
    case Heavy{+hk, +hv} Same{+c1}:
      {==}
    case Heavy{+hk, +hv} Dead{+c1}:
      {==}
    case Heavy{+hk, +hv} Wall{+c1, +wc1}:
      {==}
    case Den{} Fresh{+p1, +n1, +a1, +b1}:
      {==}
    case Free{} Fresh{+p1, +n1, +a1, +b1}:
      {==}
    case Near{} Fresh{+p1, +n1, +a1, +b1}:
      {==}
    case Heavy{+hk, +hv} Fresh{+p1, +n1, +a1, +b1}:
      {==}
    case Mixer{} Any{}:
      Empty.absurd(Yes(allows(e, Mixer{}, item)), M.clash(y))
    case Mixer{} Lacks{}:
      Empty.absurd(Yes(allows(e, Mixer{}, item)), M.clash(y))
    case Mixer{} Picks{}:
      Empty.absurd(Yes(allows(e, Mixer{}, item)), M.clash(y))
    case Mixer{} Den{}:
      Empty.absurd(Yes(allows(e, Mixer{}, item)), M.clash(y))
    case Mixer{} Free{}:
      Empty.absurd(Yes(allows(e, Mixer{}, item)), M.clash(y))
    case Mixer{} Near{}:
      Empty.absurd(Yes(allows(e, Mixer{}, item)), M.clash(y))
    case Mixer{} Heavy{+hk, +hv}:
      Empty.absurd(Yes(allows(e, Mixer{}, item)), M.clash(y))
    case Mixer{} Mixer{}:
      Empty.absurd(Yes(allows(e, Mixer{}, item)), M.clash(y))
    case Mixer{} Bin{}:
      Empty.absurd(Yes(allows(e, Mixer{}, item)), M.clash(y))
    case Mixer{} Same{+c1}:
      Empty.absurd(Yes(allows(e, Mixer{}, item)), M.clash(y))
    case Mixer{} Dead{+c1}:
      Empty.absurd(Yes(allows(e, Mixer{}, item)), M.clash(y))
    case Mixer{} Wall{+c1, +wc1}:
      Empty.absurd(Yes(allows(e, Mixer{}, item)), M.clash(y))
    case Mixer{} Fresh{+p1, +n1, +a1, +b1}:
      Empty.absurd(Yes(allows(e, Mixer{}, item)), M.clash(y))
    case Bin{} Any{}:
      {==}
    case Bin{} Lacks{}:
      {==}
    case Bin{} Picks{}:
      {==}
    case Bin{} Den{}:
      {==}
    case Bin{} Free{}:
      {==}
    case Bin{} Near{}:
      {==}
    case Bin{} Heavy{+hk, +hv}:
      {==}
    case Bin{} Mixer{}:
      {==}
    case Bin{} Bin{}:
      {==}
    case Bin{} Same{+c1}:
      {==}
    case Bin{} Dead{+c1}:
      {==}
    case Bin{} Wall{+c1, +wc1}:
      {==}
    case Bin{} Fresh{+p1, +n1, +a1, +b1}:
      {==}
    case Same{+c} Any{}:
      Empty.absurd(Yes(allows(e, Same{c}, item)), M.clash(y))
    case Dead{+c} Any{}:
      Empty.absurd(Yes(allows(e, Dead{c}, item)), M.clash(y))
    case Wall{+c, +wc} Any{}:
      Empty.absurd(Yes(allows(e, Wall{c, wc}, item)), M.clash(y))
    case Same{+c} Lacks{}:
      Empty.absurd(Yes(allows(e, Same{c}, item)), M.clash(y))
    case Dead{+c} Lacks{}:
      Empty.absurd(Yes(allows(e, Dead{c}, item)), M.clash(y))
    case Wall{+c, +wc} Lacks{}:
      Empty.absurd(Yes(allows(e, Wall{c, wc}, item)), M.clash(y))
    case Same{+c} Picks{}:
      Empty.absurd(Yes(allows(e, Same{c}, item)), M.clash(y))
    case Dead{+c} Picks{}:
      Empty.absurd(Yes(allows(e, Dead{c}, item)), M.clash(y))
    case Wall{+c, +wc} Picks{}:
      Empty.absurd(Yes(allows(e, Wall{c, wc}, item)), M.clash(y))
    case Same{+c} Den{}:
      Empty.absurd(Yes(allows(e, Same{c}, item)), M.clash(y))
    case Dead{+c} Den{}:
      Empty.absurd(Yes(allows(e, Dead{c}, item)), M.clash(y))
    case Wall{+c, +wc} Den{}:
      Empty.absurd(Yes(allows(e, Wall{c, wc}, item)), M.clash(y))
    case Same{+c} Free{}:
      Empty.absurd(Yes(allows(e, Same{c}, item)), M.clash(y))
    case Dead{+c} Free{}:
      Empty.absurd(Yes(allows(e, Dead{c}, item)), M.clash(y))
    case Wall{+c, +wc} Free{}:
      Empty.absurd(Yes(allows(e, Wall{c, wc}, item)), M.clash(y))
    case Same{+c} Near{}:
      Empty.absurd(Yes(allows(e, Same{c}, item)), M.clash(y))
    case Dead{+c} Near{}:
      Empty.absurd(Yes(allows(e, Dead{c}, item)), M.clash(y))
    case Wall{+c, +wc} Near{}:
      Empty.absurd(Yes(allows(e, Wall{c, wc}, item)), M.clash(y))
    case Same{+c} Heavy{+hk, +hv}:
      Empty.absurd(Yes(allows(e, Same{c}, item)), M.clash(y))
    case Dead{+c} Heavy{+hk, +hv}:
      Empty.absurd(Yes(allows(e, Dead{c}, item)), M.clash(y))
    case Wall{+c, +wc} Heavy{+hk, +hv}:
      Empty.absurd(Yes(allows(e, Wall{c, wc}, item)), M.clash(y))
    case Same{+c} Mixer{}:
      Empty.absurd(Yes(allows(e, Same{c}, item)), M.clash(y))
    case Dead{+c} Mixer{}:
      {==}
    case Wall{+c, +wc} Mixer{}:
      Empty.absurd(Yes(allows(e, Wall{c, wc}, item)), M.clash(y))
    case Same{+c} Bin{}:
      Empty.absurd(Yes(allows(e, Same{c}, item)), M.clash(y))
    case Dead{+c} Bin{}:
      Empty.absurd(Yes(allows(e, Dead{c}, item)), M.clash(y))
    case Wall{+c, +wc} Bin{}:
      Empty.absurd(Yes(allows(e, Wall{c, wc}, item)), M.clash(y))
    case Same{+c} Same{+c1}:
      Empty.absurd(Yes(allows(e, Same{c}, item)), M.clash(y))
    case Dead{+c} Same{+c1}:
      Empty.absurd(Yes(allows(e, Dead{c}, item)), M.clash(y))
    case Same{+c} Dead{+c1}:
      Empty.absurd(Yes(allows(e, Same{c}, item)), M.clash(y))
    case Dead{+c} Dead{+c1}:
      Empty.absurd(Yes(allows(e, Dead{c}, item)), M.clash(y))
    case Wall{+c, +wc} Same{+c1}:
      Empty.absurd(Yes(allows(e, Wall{c, wc}, item)), M.clash(y))
    case Wall{+c, +wc} Dead{+c1}:
      Empty.absurd(Yes(allows(e, Wall{c, wc}, item)), M.clash(y))
    case Same{+c} Wall{+c1, +wc1}:
      Empty.absurd(Yes(allows(e, Same{c}, item)), M.clash(y))
    case Dead{+c} Wall{+c1, +wc1}:
      Empty.absurd(Yes(allows(e, Dead{c}, item)), M.clash(y))
    case Wall{+c, +wc} Wall{+c1, +wc1}:
      Empty.absurd(Yes(allows(e, Wall{c, wc}, item)), M.clash(y))
    case Same{+c} Fresh{+p1, +n1, +a1, +b1}:
      Empty.absurd(Yes(allows(e, Same{c}, item)), M.clash(y))
    case Dead{+c} Fresh{+p1, +n1, +a1, +b1}:
      {==}
    case Wall{+c, +wc} Fresh{+p1, +n1, +a1, +b1}:
      Empty.absurd(Yes(allows(e, Wall{c, wc}, item)), M.clash(y))
    case Fresh{+p, +n, +a, +b} Any{}:
      {==}
    case Fresh{+p, +n, +a, +b} Lacks{}:
      {==}
    case Fresh{+p, +n, +a, +b} Picks{}:
      {==}
    case Fresh{+p, +n, +a, +b} Den{}:
      {==}
    case Fresh{+p, +n, +a, +b} Free{}:
      {==}
    case Fresh{+p, +n, +a, +b} Near{}:
      {==}
    case Fresh{+p, +n, +a, +b} Heavy{+hk, +hv}:
      {==}
    case Fresh{+p, +n, +a, +b} Mixer{}:
      {==}
    case Fresh{+p, +n, +a, +b} Bin{}:
      {==}
    case Fresh{+p, +n, +a, +b} Same{+c1}:
      {==}
    case Fresh{+p, +n, +a, +b} Dead{+c1}:
      {==}
    case Fresh{+p, +n, +a, +b} Wall{+c1, +wc1}:
      {==}
    case Fresh{+p, +n, +a, +b} Fresh{+p1, +n1, +a1, +b1}:
      {==}

def bin_none(cell: Maybe<&2, G.Cell>, part: Maybe<&2, G.Part>, +item: Nat, +e: Env, h: FitsAt(Bin{}, cell, e), y: Yes(G.gives_at(part, cell, item))) -> Empty:
  match cell:
    case None{}:
      match part:
        case None{}:
          M.clash(y)
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          M.clash(y)
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          M.clash(y)
        case Some{G.Hub{+nr}}:
          M.clash(y)
        case Some{G.Cross{+nr}}:
          M.clash(y)
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          M.clash(y)
        case Some{G.Gate{+kd, +it, +nr}}:
          M.clash(y)
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          M.clash(y)
        case Some{G.Stack{+dk, +fr, +nr}}:
          M.clash(y)
        case Some{G.Sink{+gl}}:
          M.clash(y)
        case Some{G.Fixed{}}:
          M.clash(y)
    case Some{G.Still{}}:
      match part:
        case None{}:
          M.clash(y)
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          M.clash(y)
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          M.clash(y)
        case Some{G.Hub{+nr}}:
          M.clash(y)
        case Some{G.Cross{+nr}}:
          M.clash(y)
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          M.clash(y)
        case Some{G.Gate{+kd, +it, +nr}}:
          M.clash(y)
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          M.clash(y)
        case Some{G.Stack{+dk, +fr, +nr}}:
          M.clash(y)
        case Some{G.Sink{+gl}}:
          M.clash(y)
        case Some{G.Fixed{}}:
          M.clash(y)
    case Some{G.Belt{+load, +low, +nap} }:
      M.clash(h)
    case Some{G.Craft{+mk, +hd, +pg, +tn} }:
      M.clash(h)
    case Some{G.Held{+it, +fr, +gt, +ag, +ts} }:
      M.clash(h)
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1} }:
      M.clash(h)
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} }:
      M.clash(h)
    case Some{G.Flips{+e1, +n1, +w1, +s1} }:
      M.clash(h)
    case Some{G.Lift{+tm, +ls, +pp} }:
      M.clash(h)
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} }:
      M.clash(h)

# A machine that gives raw items: not the lacking one, if there is one.
def dull_gives(c: G.Cell, +item: Nat, h: Yes(is_dull(c))) -> {G.gives(Some{c}, item) == False{} : Bool}:
  match c:
    case G.Craft{+a, +held, +b, +turn}:
      Empty.absurd({Bool.not(Nat.is_eq(G.nth0(held, item), 0n)) == False{} : Bool}, M.clash(h))
    case G.Belt{+load, +low, +nap}:
      {==}
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case G.Lift{+tm, +ls, +pp}:
      {==}
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      {==}
    case G.Still{}:
      {==}

def lone_gives(c: G.Cell, +item: Nat, h: Yes(is_dull(c)), y: Yes(G.gives_at(None{}, Some{c}, item))) -> Empty:
  match c:
    case G.Craft{a, held, b, turn}:
      M.clash(h)
    case G.Belt{+load, +low, +nap}:
      M.clash(y)
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      M.clash(y)
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      M.clash(y)
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      M.clash(y)
    case G.Flips{+e1, +n1, +w1, +s1}:
      M.clash(y)
    case G.Lift{+tm, +ls, +pp}:
      M.clash(y)
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      M.clash(y)
    case G.Still{}:
      M.clash(y)

def none_gives(part: Maybe<&2, G.Part>, +item: Nat, y: Yes(G.gives_at(part, None{}, item))) -> Empty:
  match part:
    case None{}:
      M.clash(y)
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
      M.clash(y)
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
      M.clash(y)
    case Some{G.Hub{+nr}}:
      M.clash(y)
    case Some{G.Cross{+nr}}:
      M.clash(y)
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      M.clash(y)
    case Some{G.Gate{+kd, +it, +nr}}:
      M.clash(y)
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
      M.clash(y)
    case Some{G.Stack{+dk, +fr, +nr}}:
      M.clash(y)
    case Some{G.Sink{+gl}}:
      M.clash(y)
    case Some{G.Fixed{}}:
      M.clash(y)

def dead_dull(c: G.Cell, d: G.Cell, y: Two({c == d : G.Cell}, Yes(is_dull(d)))) -> Yes(is_dull(c)):
  (e, h) = y
  %Equal.sym(G.Cell, c, d, e) : Yes(is_dull(_))
  h

def dead_gives(cell: Maybe<&2, G.Cell>, part: Maybe<&2, G.Part>, +item: Nat, +d: G.Cell, +parts: +List<G.Part>, +e: Env, h: FitsAt(Dead{d}, cell, e), m: Yes(mind_at(part, parts, e, Dead{d})), y: Yes(G.gives_at(part, cell, item))) -> Empty:
  match cell part:
    case None{} part:
      none_gives(part, item, y)
    case Some{+c} None{}:
      lone_gives(c, item, dead_dull(c, d, h), y)
    case Some{+c} Some{G.Sink{+g}}:
      M.clash(m)
    case Some{+c} Some{G.Oven{+a1, +a2, +a3, +a4, +a5}}:
      M.clash((%dull_gives(c, item, dead_dull(c, d, h)) : Yes(_); y))
    case Some{+c} Some{G.Track{+sp, +ar, +ro, +fr, +al} }:
      M.clash(m)
    case Some{+c} Some{G.Hub{+nr} }:
      M.clash(m)
    case Some{+c} Some{G.Cross{+nr} }:
      M.clash(m)
    case Some{+c} Some{G.Span{+ph, +pw, +tt, +op, +nr} }:
      M.clash(m)
    case Some{+c} Some{G.Gate{+kd, +it, +nr} }:
      M.clash(m)
    case Some{+c} Some{G.Lifter{+it, +ks, +gr, +un, +fu} }:
      M.clash(m)
    case Some{+c} Some{G.Stack{+dk, +fr, +nr} }:
      M.clash(m)
    case Some{+c} Some{G.Fixed{} }:
      M.clash(m)

def seen_sends(q: Rule, r: Rule, +cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +item: Nat, +parts: +List<G.Part>, +e: Env, +a: Yes(pal(r, q)), +pk: Yes(picks_ok(r, item, e)), +h: FitsAt(q, cell, e), +m: Yes(mind_at(part, parts, e, q)), +y: Yes(G.gives_at(part, cell, item))) ->
    Yes(Bool.and(sends(e, r, item), not_bin(q))):
  match q r:
    case Any{} +r:
      R.and_i(sends(e, r, item), True{}, pal_sends(Any{}, r, item, e, a, pk, gives_sends(cell, part, item, e, Any{}, at_pure(Any{}, cell, e, {==}, h), y), {==}), {==})
    case Lacks{} +r:
      R.and_i(sends(e, r, item), True{}, pal_sends(Lacks{}, r, item, e, a, pk, gives_sends(cell, part, item, e, Lacks{}, at_pure(Lacks{}, cell, e, {==}, h), y), {==}), {==})
    case Picks{} +r:
      R.and_i(sends(e, r, item), True{}, pal_sends(Picks{}, r, item, e, a, pk, gives_sends(cell, part, item, e, Picks{}, at_pure(Picks{}, cell, e, {==}, h), y), {==}), {==})
    case Den{} +r:
      R.and_i(sends(e, r, item), True{}, pal_sends(Den{}, r, item, e, a, pk, gives_sends(cell, part, item, e, Den{}, at_pure(Den{}, cell, e, {==}, h), y), {==}), {==})
    case Free{} +r:
      R.and_i(sends(e, r, item), True{}, pal_sends(Free{}, r, item, e, a, pk, gives_sends(cell, part, item, e, Free{}, at_pure(Free{}, cell, e, {==}, h), y), {==}), {==})
    case Near{} +r:
      R.and_i(sends(e, r, item), True{}, pal_sends(Near{}, r, item, e, a, pk, gives_sends(cell, part, item, e, Near{}, at_pure(Near{}, cell, e, {==}, h), y), {==}), {==})
    case Heavy{+hk, +hv} +r:
      Empty.absurd(Yes(Bool.and(sends(e, r, item), True{})), M.clash(a))
    case Mixer{} +r:
      R.and_i(sends(e, r, item), True{}, pal_sends(Mixer{}, r, item, e, a, pk, gives_sends(cell, part, item, e, Mixer{}, at_pure(Mixer{}, cell, e, {==}, h), y), {==}), {==})
    case Bin{} +r:
      Empty.absurd(Yes(Bool.and(sends(e, r, item), False{})), bin_none(cell, part, item, e, h, y))
    case Same{+c} Any{}:
      Empty.absurd(Yes(Bool.and(sends(e, Any{}, item), True{})), M.clash(a))
    case Dead{+c} Any{}:
      Empty.absurd(Yes(Bool.and(sends(e, Any{}, item), False{})), M.clash(a))
    case Wall{+c, +wc} Any{}:
      Empty.absurd(Yes(Bool.and(sends(e, Any{}, item), True{})), M.clash(a))
    case Same{+c} Lacks{}:
      Empty.absurd(Yes(Bool.and(sends(e, Lacks{}, item), True{})), M.clash(a))
    case Dead{+c} Lacks{}:
      Empty.absurd(Yes(Bool.and(sends(e, Lacks{}, item), False{})), M.clash(a))
    case Wall{+c, +wc} Lacks{}:
      Empty.absurd(Yes(Bool.and(sends(e, Lacks{}, item), True{})), M.clash(a))
    case Same{+c} Picks{}:
      Empty.absurd(Yes(Bool.and(sends(e, Picks{}, item), True{})), M.clash(a))
    case Dead{+c} Picks{}:
      Empty.absurd(Yes(Bool.and(sends(e, Picks{}, item), False{})), M.clash(a))
    case Wall{+c, +wc} Picks{}:
      Empty.absurd(Yes(Bool.and(sends(e, Picks{}, item), True{})), M.clash(a))
    case Same{+c} Den{}:
      Empty.absurd(Yes(Bool.and(sends(e, Den{}, item), True{})), M.clash(a))
    case Dead{+c} Den{}:
      Empty.absurd(Yes(Bool.and(sends(e, Den{}, item), False{})), M.clash(a))
    case Wall{+c, +wc} Den{}:
      Empty.absurd(Yes(Bool.and(sends(e, Den{}, item), True{})), M.clash(a))
    case Same{+c} Free{}:
      Empty.absurd(Yes(Bool.and(sends(e, Free{}, item), True{})), M.clash(a))
    case Dead{+c} Free{}:
      Empty.absurd(Yes(Bool.and(sends(e, Free{}, item), False{})), M.clash(a))
    case Wall{+c, +wc} Free{}:
      Empty.absurd(Yes(Bool.and(sends(e, Free{}, item), True{})), M.clash(a))
    case Same{+c} Near{}:
      Empty.absurd(Yes(Bool.and(sends(e, Near{}, item), True{})), M.clash(a))
    case Dead{+c} Near{}:
      Empty.absurd(Yes(Bool.and(sends(e, Near{}, item), False{})), M.clash(a))
    case Wall{+c, +wc} Near{}:
      Empty.absurd(Yes(Bool.and(sends(e, Near{}, item), True{})), M.clash(a))
    case Same{+c} Heavy{+hk, +hv}:
      Empty.absurd(Yes(Bool.and(sends(e, Heavy{hk, hv}, item), True{})), M.clash(a))
    case Dead{+c} Heavy{+hk, +hv}:
      Empty.absurd(Yes(Bool.and(sends(e, Heavy{hk, hv}, item), False{})), M.clash(a))
    case Wall{+c, +wc} Heavy{+hk, +hv}:
      Empty.absurd(Yes(Bool.and(sends(e, Heavy{hk, hv}, item), True{})), M.clash(a))
    case Same{+c} Mixer{}:
      Empty.absurd(Yes(Bool.and(sends(e, Mixer{}, item), True{})), M.clash(a))
    case Dead{+c} Mixer{}:
      Empty.absurd(Yes(Bool.and(sends(e, Mixer{}, item), False{})), dead_gives(cell, part, item, c, parts, e, h, m, y))
    case Wall{+c, +wc} Mixer{}:
      Empty.absurd(Yes(Bool.and(sends(e, Mixer{}, item), True{})), M.clash(a))
    case Same{+c} Bin{}:
      Empty.absurd(Yes(Bool.and(sends(e, Bin{}, item), True{})), M.clash(a))
    case Dead{+c} Bin{}:
      Empty.absurd(Yes(Bool.and(sends(e, Bin{}, item), False{})), M.clash(a))
    case Wall{+c, +wc} Bin{}:
      Empty.absurd(Yes(Bool.and(sends(e, Bin{}, item), True{})), M.clash(a))
    case Same{+c} Same{+c1}:
      Empty.absurd(Yes(Bool.and(sends(e, Same{c1}, item), True{})), M.clash(a))
    case Dead{+c} Same{+c1}:
      Empty.absurd(Yes(Bool.and(sends(e, Same{c1}, item), False{})), M.clash(a))
    case Same{+c} Dead{+c1}:
      Empty.absurd(Yes(Bool.and(sends(e, Dead{c1}, item), True{})), M.clash(a))
    case Dead{+c} Dead{+c1}:
      Empty.absurd(Yes(Bool.and(sends(e, Dead{c1}, item), False{})), M.clash(a))
    case Wall{+c, +wc} Same{+c1}:
      Empty.absurd(Yes(Bool.and(sends(e, Same{c1}, item), True{})), M.clash(a))
    case Wall{+c, +wc} Dead{+c1}:
      Empty.absurd(Yes(Bool.and(sends(e, Dead{c1}, item), True{})), M.clash(a))
    case Same{+c} Wall{+c1, +wc1}:
      Empty.absurd(Yes(Bool.and(sends(e, Wall{c1, wc1}, item), True{})), M.clash(a))
    case Dead{+c} Wall{+c1, +wc1}:
      Empty.absurd(Yes(Bool.and(sends(e, Wall{c1, wc1}, item), False{})), M.clash(a))
    case Wall{+c, +wc} Wall{+c1, +wc1}:
      Empty.absurd(Yes(Bool.and(sends(e, Wall{c1, wc1}, item), True{})), M.clash(a))
    case Same{+c} Fresh{+p1, +n1, +a1, +b1}:
      Empty.absurd(Yes(Bool.and(sends(e, Fresh{p1, n1, a1, b1}, item), True{})), M.clash(a))
    case Dead{+c} Fresh{+p1, +n1, +a1, +b1}:
      Empty.absurd(Yes(Bool.and(sends(e, Fresh{p1, n1, a1, b1}, item), False{})), dead_gives(cell, part, item, c, parts, e, h, m, y))
    case Wall{+c, +wc} Fresh{+p1, +n1, +a1, +b1}:
      Empty.absurd(Yes(Bool.and(sends(e, Fresh{p1, n1, a1, b1}, item), True{})), M.clash(a))
    case Fresh{+p, +n, +u, +v} Any{}:
      Empty.absurd(Yes(Bool.and(sends(e, Any{}, item), True{})), M.clash(a))
    case Fresh{+p, +n, +u, +v} Lacks{}:
      Empty.absurd(Yes(Bool.and(sends(e, Lacks{}, item), True{})), M.clash(a))
    case Fresh{+p, +n, +u, +v} Picks{}:
      Empty.absurd(Yes(Bool.and(sends(e, Picks{}, item), True{})), M.clash(a))
    case Fresh{+p, +n, +u, +v} Den{}:
      Empty.absurd(Yes(Bool.and(sends(e, Den{}, item), True{})), M.clash(a))
    case Fresh{+p, +n, +u, +v} Free{}:
      Empty.absurd(Yes(Bool.and(sends(e, Free{}, item), True{})), M.clash(a))
    case Fresh{+p, +n, +u, +v} Near{}:
      Empty.absurd(Yes(Bool.and(sends(e, Near{}, item), True{})), M.clash(a))
    case Fresh{+p, +n, +u, +v} Heavy{+hk, +hv}:
      Empty.absurd(Yes(Bool.and(sends(e, Heavy{hk, hv}, item), True{})), M.clash(a))
    case Fresh{+p, +n, +u, +v} Mixer{}:
      {==}
    case Fresh{+p, +n, +u, +v} Bin{}:
      Empty.absurd(Yes(Bool.and(sends(e, Bin{}, item), True{})), M.clash(a))
    case Fresh{+p, +n, +u, +v} Same{+c1}:
      Empty.absurd(Yes(Bool.and(sends(e, Same{c1}, item), True{})), M.clash(a))
    case Fresh{+p, +n, +u, +v} Dead{+c1}:
      Empty.absurd(Yes(Bool.and(sends(e, Dead{c1}, item), True{})), M.clash(a))
    case Fresh{+p, +n, +u, +v} Wall{+c1, +wc1}:
      Empty.absurd(Yes(Bool.and(sends(e, Wall{c1, wc1}, item), True{})), M.clash(a))
    case Fresh{+p, +n, +u, +v} Fresh{+p1, +n1, +a1, +b1}:
      Empty.absurd(Yes(Bool.and(sends(e, Fresh{p1, n1, a1, b1}, item), True{})), M.clash(a))

def or_if(b: Bool, +s: Bool, f: Yes(b) -> Yes(s)) -> Yes(Bool.or(Bool.not(b), s)):
  match b:
    case True{}:
      f({==})
    case False{}:
      {==}


def open_calm(r: Rule, y: Yes(open_to(r))) -> Yes(Bool.not(is_mixer(r))):
  match r:
    case Mixer{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case Any{}:
      {==}
    case Lacks{}:
      {==}
    case Picks{}:
      {==}
    case Den{}:
      {==}
    case Free{}:
      {==}
    case Near{}:
      {==}
    case Heavy{+hk, +hv}:
      {==}
    case Bin{}:
      {==}
    case Same{c}:
      {==}
    case Dead{c}:
      {==}
    case Wall{c, wc}:
      {==}
    case Fresh{p, n, a, b}:
      {==}

def strict_calm(r: Rule, y: Yes(strict(r))) -> Yes(Bool.not(is_mixer(r))):
  match r:
    case Mixer{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case Any{}:
      {==}
    case Lacks{}:
      {==}
    case Picks{}:
      {==}
    case Den{}:
      {==}
    case Free{}:
      {==}
    case Near{}:
      {==}
    case Heavy{+hk, +hv}:
      {==}
    case Bin{}:
      {==}
    case Same{c}:
      {==}
    case Dead{c}:
      {==}
    case Wall{c, wc}:
      {==}
    case Fresh{p, n, a, b}:
      {==}

def den_calm(r: Rule, y: Yes(is_den(r))) -> Yes(Bool.not(is_mixer(r))):
  match r:
    case Mixer{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case Any{}:
      {==}
    case Lacks{}:
      {==}
    case Picks{}:
      {==}
    case Den{}:
      {==}
    case Free{}:
      {==}
    case Near{}:
      {==}
    case Heavy{+hk, +hv}:
      {==}
    case Bin{}:
      {==}
    case Same{c}:
      {==}
    case Dead{c}:
      {==}
    case Wall{c, wc}:
      {==}
    case Fresh{p, n, a, b}:
      {==}

def taken_guard(ok: Bool, +c: G.Cell, y: Yes(G.taken(G.guard(ok, c)))) -> Yes(ok):
  match ok:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), M.clash(y))

def fresh_needs(+m: G.Maker, +held: +List<Nat>, +q: U32, +turn: Nat, e: Env, +p: U32, +n: Nat, +a: Bool, +b: Bool, +h: Yes(fresh(G.Craft{m, held, q, turn}, e, p, n, a, b))) -> Yes(Bool.not(G.needed(G.nth0(G.needs_of(m), goal(e))))):
  match e:
    case Env{+rs, +gl, +g, +x, +y, +m2, +ho}:
      R.and_r(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl))), R.and_r(L.same_maker(m, m2), Bool.and(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl)))), R.and_l(Bool.and(L.same_maker(m, m2), Bool.and(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl))))), Bool.and(Bool.and(U32.is_eq(q, p), Nat.is_eq(G.nth0(held, gl), n)), Bool.and(some_if(a, G.nth0(held, x)), some_if(b, G.nth0(held, y)))), h)))

# A machine doesn't take the goal.
def craft_takes(cell: Maybe<&2, G.Cell>, part: Maybe<&2, G.Part>, +item: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +to: Nat, +dir: Game.Rot, +e: Env, +p: U32, +n: Nat, +a: Bool, +b: Bool, +tl: Yes(Bool.not(loose(tally(e)))),
    +h: FitsAt(Fresh{p, n, a, b}, cell, e), +m: Yes(mind_at(part, parts, e, Fresh{p, n, a, b})), +y: Yes(G.accepts(3n, parts, cells, Some{to}, part, cell, dir, B.plain(me), item))) -> Yes(Bool.not(Nat.is_eq(item, goal(e)))):
  match cell:
    case None{}:
      match part:
        case Some{G.Sink{gl}}:
          Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(m))
        case None{}:
          Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
        case Some{G.Hub{+nr}}:
          Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
        case Some{G.Cross{+nr}}:
          Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
        case Some{G.Gate{+kd, +it, +nr}}:
          Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
        case Some{G.Stack{+dk, +fr, +nr}}:
          Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
        case Some{G.Fixed{}}:
          Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
    case Some{G.Craft{+k, +held, +q, +turn}}:
      match part:
        case Some{G.Sink{gl}}:
          Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(m))
        case Some{G.Oven{powered, late, gain, full, near}}:
          +c = {Nat.is_lt(G.nth0(held, item), G.cap_of(k)) : Bool}
          needs_other(k, item, goal(e), c, taken_guard(Bool.and(G.needed(G.nth0(G.needs_of(k), item)), c), G.Craft{k, G.more_at(held, item), q, turn}, y), fresh_needs(k, held, q, turn, e, p, n, a, b, h))
        case None{}:
          Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
        case Some{G.Hub{+nr}}:
          Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
        case Some{G.Cross{+nr}}:
          Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
        case Some{G.Gate{+kd, +it, +nr}}:
          Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
        case Some{G.Stack{+dk, +fr, +nr}}:
          Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
        case Some{G.Fixed{}}:
          Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
    case Some{G.Belt{+load, +low, +nap} }:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(h))
    case Some{G.Held{+it, +fr, +gt, +ag, +ts} }:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(h))
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1} }:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(h))
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} }:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(h))
    case Some{G.Flips{+e1, +n1, +w1, +s1} }:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(h))
    case Some{G.Lift{+tm, +ls, +pp} }:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(h))
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} }:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(h))
    case Some{G.Still{} }:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(h))

def dead_takes(cell: Maybe<&2, G.Cell>, part: Maybe<&2, G.Part>, +item: Nat, +d: G.Cell, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +to: Nat, +dir: Game.Rot, +e: Env, h: FitsAt(Dead{d}, cell, e), m: Yes(mind_at(part, parts, e, Dead{d})), y: Yes(G.accepts(3n, parts, cells, Some{to}, part, cell, dir, B.plain(me), item))) -> Empty:
  match cell part:
    case None{} None{}:
      M.clash(y)
    case None{} Some{G.Sink{+g}}:
      M.clash(m)
    case None{} Some{G.Track{+sp, +ar, +ro, +fr, +al} }:
      M.clash(y)
    case None{} Some{G.Oven{+pw, +lt, +gn, +fu, +nr} }:
      M.clash(y)
    case None{} Some{G.Hub{+nr} }:
      M.clash(y)
    case None{} Some{G.Cross{+nr} }:
      M.clash(y)
    case None{} Some{G.Span{+ph, +pw, +tt, +op, +nr} }:
      M.clash(y)
    case None{} Some{G.Gate{+kd, +it, +nr} }:
      M.clash(y)
    case None{} Some{G.Lifter{+it, +ks, +gr, +un, +fu} }:
      M.clash(y)
    case None{} Some{G.Stack{+dk, +fr, +nr} }:
      M.clash(y)
    case None{} Some{G.Fixed{} }:
      M.clash(y)
    case Some{+c} None{}:
      M.clash(y)
    case Some{+c} Some{G.Sink{+g}}:
      M.clash(m)
    case Some{+c} Some{G.Oven{+a1, +a2, +a3, +a4, +a5}}:
      M.clash((%dull_oven(c, d, G.Oven{a1, a2, a3, a4, a5}, dir, B.plain(me), item, False{}, h, {==}) : Yes(G.taken(_)); y))
    case Some{+c} Some{G.Track{+sp, +ar, +ro, +fr, +al} }:
      M.clash(m)
    case Some{+c} Some{G.Hub{+nr} }:
      M.clash(m)
    case Some{+c} Some{G.Cross{+nr} }:
      M.clash(m)
    case Some{+c} Some{G.Span{+ph, +pw, +tt, +op, +nr} }:
      M.clash(m)
    case Some{+c} Some{G.Gate{+kd, +it, +nr} }:
      M.clash(m)
    case Some{+c} Some{G.Lifter{+it, +ks, +gr, +un, +fu} }:
      M.clash(m)
    case Some{+c} Some{G.Stack{+dk, +fr, +nr} }:
      M.clash(m)
    case Some{+c} Some{G.Fixed{} }:
      M.clash(m)

def takes_heeds(q: Rule, +r: Rule, +cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +item: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +to: Nat, +dir: Game.Rot, +e: Env, +a: Yes(pal(r, q)), +tl: Yes(Bool.or(Bool.not(is_mixer(r)), Bool.not(loose(tally(e))))), +h: FitsAt(q, cell, e),
    +m: Yes(mind_at(part, parts, e, q)), +y: Yes(G.accepts(3n, parts, cells, Some{to}, part, cell, dir, B.plain(me), item))) -> Yes(heeds(e, r, item)):
  match q:
    case Any{}:
      T.or_l(Bool.not(is_mixer(r)), Bool.not(Nat.is_eq(item, goal(e))), open_calm(r, a))
    case Lacks{}:
      T.or_l(Bool.not(is_mixer(r)), Bool.not(Nat.is_eq(item, goal(e))), strict_calm(r, a))
    case Den{}:
      T.or_l(Bool.not(is_mixer(r)), Bool.not(Nat.is_eq(item, goal(e))), den_calm(r, a))
    case Free{}:
      T.or_l(Bool.not(is_mixer(r)), Bool.not(Nat.is_eq(item, goal(e))), open_calm(r, a))
    case Near{}:
      T.or_l(Bool.not(is_mixer(r)), Bool.not(Nat.is_eq(item, goal(e))), open_calm(r, a))
    case Heavy{hk, hv}:
      Empty.absurd(Yes(heeds(e, r, item)), M.clash(a))
    case Bin{}:
      T.or_l(Bool.not(is_mixer(r)), Bool.not(Nat.is_eq(item, goal(e))), a)
    case Picks{}:
      Empty.absurd(Yes(heeds(e, r, item)), M.clash(a))
    case Mixer{}:
      Empty.absurd(Yes(heeds(e, r, item)), M.clash(a))
    case Same{c}:
      Empty.absurd(Yes(heeds(e, r, item)), M.clash(a))
    case Dead{+c}:
      Empty.absurd(Yes(heeds(e, r, item)), dead_takes(cell, part, item, c, parts, cells, me, to, dir, e, h, m, y))
    case Wall{c, wc}:
      Empty.absurd(Yes(heeds(e, r, item)), M.clash(a))
    case Fresh{+p, +n, +u, +v}:
      T.either(Bool.not(is_mixer(r)), Bool.not(loose(tally(e))), Yes(heeds(e, r, item)), tl, z => T.or_l(Bool.not(is_mixer(r)), Bool.not(Nat.is_eq(item, goal(e))), z),
        z => T.or_r(Bool.not(is_mixer(r)), Bool.not(Nat.is_eq(item, goal(e))), craft_takes(cell, part, item, parts, cells, me, to, dir, e, p, n, u, v, z, h, m, y)))

# A side that is off gives nothing and takes nothing.
def fixed_none(d: Maybe<&2, Game.Rot>, p: G.Part, +c: G.Cell, +item: Nat, g: {G.gives(Some{c}, item) == False{} : Bool}, m: Yes(wall_part(d, p)), y: Yes(G.gives_at(Some{p}, Some{c}, item))) -> Empty:
  match d p:
    case None{} G.Fixed{}:
      M.clash((%g : Yes(_); y))
    case None{} G.Track{+sp, +ar, +ro, +fr, +al}:
      M.clash(m)
    case None{} G.Oven{+pw, +lt, +gn, +fu, +nr}:
      M.clash(m)
    case None{} G.Hub{+nr}:
      M.clash(m)
    case None{} G.Cross{+nr}:
      M.clash(m)
    case None{} G.Span{+ph, +pw, +tt, +op, +nr}:
      M.clash(m)
    case None{} G.Gate{+kd, +it, +nr}:
      M.clash(m)
    case None{} G.Lifter{+it, +ks, +gr, +un, +fu}:
      M.clash(m)
    case None{} G.Stack{+dk, +fr, +nr}:
      M.clash(m)
    case None{} G.Sink{+gl}:
      M.clash(m)
    case Some{rot} G.Track{speed, armored, rot2, front, aligned}:
      M.clash((%g : Yes(_); y))
    case Some{rot} G.Oven{+pw, +lt, +gn, +fu, +nr}:
      M.clash(m)
    case Some{rot} G.Hub{+nr}:
      M.clash(m)
    case Some{rot} G.Cross{+nr}:
      M.clash(m)
    case Some{rot} G.Span{+ph, +pw, +tt, +op, +nr}:
      M.clash(m)
    case Some{rot} G.Gate{+kd, +it, +nr}:
      M.clash(m)
    case Some{rot} G.Lifter{+it, +ks, +gr, +un, +fu}:
      M.clash(m)
    case Some{rot} G.Stack{+dk, +fr, +nr}:
      M.clash(m)
    case Some{rot} G.Sink{+gl}:
      M.clash(m)
    case Some{rot} G.Fixed{}:
      M.clash(m)

def dull_none(+c: G.Cell, d: Maybe<&2, Game.Rot>, p: G.Part, +item: Nat, h: Yes(is_dull(c)), m: Yes(wall_part(d, p)), y: Yes(G.gives_at(Some{p}, Some{c}, item))) -> Empty:
  fixed_none(d, p, c, item, dull_gives(c, item, h), m, y)

def off_dull(d: Maybe<&2, Game.Rot>, +w: G.Cell, +dir: Game.Rot, o: Yes(off_side(Wall{d, w}, dir))) -> Yes(is_dull(w)):
  match d:
    case None{}:
      o
    case Some{+rot}:
      R.and_l(is_dull(w), P.same_rot(B.back(dir), rot), o)

def off_turn(+rot: Game.Rot, +w: G.Cell, +dir: Game.Rot, o: Yes(off_side(Wall{Some{rot}, w}, dir))) -> Yes(P.same_rot(B.back(dir), rot)):
  R.and_r(is_dull(w), P.same_rot(B.back(dir), rot), o)

def dull_at(cell: Maybe<&2, G.Cell>, part: Maybe<&2, G.Part>, +item: Nat, +d: Maybe<&2, Game.Rot>, +w: G.Cell, +dir: Game.Rot, +parts: +List<G.Part>, +e: Env, +o: Yes(off_side(Wall{d, w}, dir)), h: FitsAt(Wall{d, w}, cell, e), m: Yes(mind_at(part, parts, e, Wall{d, w})), y: Yes(G.gives_at(part, cell, item))) -> Empty:
  match cell part:
    case None{} part:
      none_gives(part, item, y)
    case Some{+c} None{}:
      lone_gives(c, item, (%Equal.sym(G.Cell, c, w, h) : Yes(is_dull(_)); off_dull(d, w, dir, o)), y)
    case Some{+c} Some{G.Sink{+g}}:
      M.clash(m)
    case Some{+c} Some{G.Track{+sp, +ar, +ro, +fr, +al} }:
      dull_none(c, d, G.Track{sp, ar, ro, fr, al}, item, (%Equal.sym(G.Cell, c, w, h) : Yes(is_dull(_)); off_dull(d, w, dir, o)), or_false(wall_part(d, G.Track{sp, ar, ro, fr, al}), m), y)
    case Some{+c} Some{G.Oven{+pw, +lt, +gn, +fu, +nr} }:
      dull_none(c, d, G.Oven{pw, lt, gn, fu, nr}, item, (%Equal.sym(G.Cell, c, w, h) : Yes(is_dull(_)); off_dull(d, w, dir, o)), or_false(wall_part(d, G.Oven{pw, lt, gn, fu, nr}), m), y)
    case Some{+c} Some{G.Hub{+nr} }:
      dull_none(c, d, G.Hub{nr}, item, (%Equal.sym(G.Cell, c, w, h) : Yes(is_dull(_)); off_dull(d, w, dir, o)), or_false(wall_part(d, G.Hub{nr}), m), y)
    case Some{+c} Some{G.Cross{+nr} }:
      dull_none(c, d, G.Cross{nr}, item, (%Equal.sym(G.Cell, c, w, h) : Yes(is_dull(_)); off_dull(d, w, dir, o)), or_false(wall_part(d, G.Cross{nr}), m), y)
    case Some{+c} Some{G.Span{+ph, +pw, +tt, +op, +nr} }:
      dull_none(c, d, G.Span{ph, pw, tt, op, nr}, item, (%Equal.sym(G.Cell, c, w, h) : Yes(is_dull(_)); off_dull(d, w, dir, o)), or_false(wall_part(d, G.Span{ph, pw, tt, op, nr}), m), y)
    case Some{+c} Some{G.Gate{+kd, +it, +nr} }:
      dull_none(c, d, G.Gate{kd, it, nr}, item, (%Equal.sym(G.Cell, c, w, h) : Yes(is_dull(_)); off_dull(d, w, dir, o)), or_false(wall_part(d, G.Gate{kd, it, nr}), m), y)
    case Some{+c} Some{G.Lifter{+it, +ks, +gr, +un, +fu} }:
      dull_none(c, d, G.Lifter{it, ks, gr, un, fu}, item, (%Equal.sym(G.Cell, c, w, h) : Yes(is_dull(_)); off_dull(d, w, dir, o)), or_false(wall_part(d, G.Lifter{it, ks, gr, un, fu}), m), y)
    case Some{+c} Some{G.Stack{+dk, +fr, +nr} }:
      dull_none(c, d, G.Stack{dk, fr, nr}, item, (%Equal.sym(G.Cell, c, w, h) : Yes(is_dull(_)); off_dull(d, w, dir, o)), or_false(wall_part(d, G.Stack{dk, fr, nr}), m), y)
    case Some{+c} Some{G.Fixed{} }:
      dull_none(c, d, G.Fixed{}, item, (%Equal.sym(G.Cell, c, w, h) : Yes(is_dull(_)); off_dull(d, w, dir, o)), or_false(wall_part(d, G.Fixed{}), m), y)

def rot_same(a: Game.Rot, b: Game.Rot, y: Yes(P.same_rot(a, b))) -> {a == b : Game.Rot}:
  match a b:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      Empty.absurd({Game.East{} == Game.North{} : Game.Rot}, M.clash(y))
    case Game.East{} Game.West{}:
      Empty.absurd({Game.East{} == Game.West{} : Game.Rot}, M.clash(y))
    case Game.East{} Game.South{}:
      Empty.absurd({Game.East{} == Game.South{} : Game.Rot}, M.clash(y))
    case Game.North{} Game.East{}:
      Empty.absurd({Game.North{} == Game.East{} : Game.Rot}, M.clash(y))
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      Empty.absurd({Game.North{} == Game.West{} : Game.Rot}, M.clash(y))
    case Game.North{} Game.South{}:
      Empty.absurd({Game.North{} == Game.South{} : Game.Rot}, M.clash(y))
    case Game.West{} Game.East{}:
      Empty.absurd({Game.West{} == Game.East{} : Game.Rot}, M.clash(y))
    case Game.West{} Game.North{}:
      Empty.absurd({Game.West{} == Game.North{} : Game.Rot}, M.clash(y))
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      Empty.absurd({Game.West{} == Game.South{} : Game.Rot}, M.clash(y))
    case Game.South{} Game.East{}:
      Empty.absurd({Game.South{} == Game.East{} : Game.Rot}, M.clash(y))
    case Game.South{} Game.North{}:
      Empty.absurd({Game.South{} == Game.North{} : Game.Rot}, M.clash(y))
    case Game.South{} Game.West{}:
      Empty.absurd({Game.South{} == Game.West{} : Game.Rot}, M.clash(y))
    case Game.South{} Game.South{}:
      {==}

def off_gives(q: Rule, +dir: Game.Rot, cell: Maybe<&2, G.Cell>, part: Maybe<&2, G.Part>, +item: Nat, +parts: +List<G.Part>, +e: Env, +o: Yes(off_side(q, dir)), h: FitsAt(q, cell, e), m: Yes(mind_at(part, parts, e, q)), y: Yes(G.gives_at(part, cell, item))) -> Empty:
  match q:
    case Wall{+d, +wd}:
      dull_at(cell, part, item, d, wd, dir, parts, e, o, h, m, y)
    case Any{}:
      M.clash(o)
    case Lacks{}:
      M.clash(o)
    case Picks{}:
      M.clash(o)
    case Den{}:
      M.clash(o)
    case Free{}:
      M.clash(o)
    case Near{}:
      M.clash(o)
    case Heavy{hk, hv}:
      M.clash(o)
    case Bin{}:
      M.clash(o)
    case Mixer{}:
      M.clash(o)
    case Same{c}:
      M.clash(o)
    case Dead{c}:
      M.clash(o)
    case Fresh{p, n, a, b}:
      M.clash(o)

def wall_takes(d: Maybe<&2, Game.Rot>, +p: G.Part, +wd: G.Cell, +dir: Game.Rot, o: Yes(off_side(Wall{d, wd}, dir)), m: Yes(wall_part(d, p))) -> Yes(refuses(Some{p}, dir)):
  match d p:
    case None{} G.Fixed{}:
      {==}
    case None{} G.Track{+sp, +ar, +ro, +fr, +al}:
      Empty.absurd(Yes(refuses(Some{G.Track{sp, ar, ro, fr, al}}, dir)), M.clash(m))
    case None{} G.Oven{+pw, +lt, +gn, +fu, +nr}:
      Empty.absurd(Yes(refuses(Some{G.Oven{pw, lt, gn, fu, nr}}, dir)), M.clash(m))
    case None{} G.Hub{+nr}:
      Empty.absurd(Yes(refuses(Some{G.Hub{nr}}, dir)), M.clash(m))
    case None{} G.Cross{+nr}:
      Empty.absurd(Yes(refuses(Some{G.Cross{nr}}, dir)), M.clash(m))
    case None{} G.Span{+ph, +pw, +tt, +op, +nr}:
      Empty.absurd(Yes(refuses(Some{G.Span{ph, pw, tt, op, nr}}, dir)), M.clash(m))
    case None{} G.Gate{+kd, +it, +nr}:
      Empty.absurd(Yes(refuses(Some{G.Gate{kd, it, nr}}, dir)), M.clash(m))
    case None{} G.Lifter{+it, +ks, +gr, +un, +fu}:
      Empty.absurd(Yes(refuses(Some{G.Lifter{it, ks, gr, un, fu}}, dir)), M.clash(m))
    case None{} G.Stack{+dk, +fr, +nr}:
      Empty.absurd(Yes(refuses(Some{G.Stack{dk, fr, nr}}, dir)), M.clash(m))
    case None{} G.Sink{+gl}:
      Empty.absurd(Yes(refuses(Some{G.Sink{gl}}, dir)), M.clash(m))
    case Some{+rot} G.Track{speed, armored, +rot2, front, aligned}:
      %rot_same(rot, rot2, m) : Yes(P.same_rot(B.back(dir), _))
      off_turn(rot, wd, dir, o)
    case Some{+rot} G.Oven{+pw, +lt, +gn, +fu, +nr}:
      Empty.absurd(Yes(refuses(Some{G.Oven{pw, lt, gn, fu, nr}}, dir)), M.clash(m))
    case Some{+rot} G.Hub{+nr}:
      Empty.absurd(Yes(refuses(Some{G.Hub{nr}}, dir)), M.clash(m))
    case Some{+rot} G.Cross{+nr}:
      Empty.absurd(Yes(refuses(Some{G.Cross{nr}}, dir)), M.clash(m))
    case Some{+rot} G.Span{+ph, +pw, +tt, +op, +nr}:
      Empty.absurd(Yes(refuses(Some{G.Span{ph, pw, tt, op, nr}}, dir)), M.clash(m))
    case Some{+rot} G.Gate{+kd, +it, +nr}:
      Empty.absurd(Yes(refuses(Some{G.Gate{kd, it, nr}}, dir)), M.clash(m))
    case Some{+rot} G.Lifter{+it, +ks, +gr, +un, +fu}:
      Empty.absurd(Yes(refuses(Some{G.Lifter{it, ks, gr, un, fu}}, dir)), M.clash(m))
    case Some{+rot} G.Stack{+dk, +fr, +nr}:
      Empty.absurd(Yes(refuses(Some{G.Stack{dk, fr, nr}}, dir)), M.clash(m))
    case Some{+rot} G.Sink{+gl}:
      Empty.absurd(Yes(refuses(Some{G.Sink{gl}}, dir)), M.clash(m))
    case Some{+rot} G.Fixed{}:
      Empty.absurd(Yes(refuses(Some{G.Fixed{}}, dir)), M.clash(m))

def wall_off(part: Maybe<&2, G.Part>, +d: Maybe<&2, Game.Rot>, +wd: G.Cell, +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +to: Nat, +item: Nat, +e: Env, +o: Yes(off_side(Wall{d, wd}, dir)), +m: Yes(mind_at(part, parts, e, Wall{d, wd})),
    +y: Yes(G.accepts(3n, parts, cells, Some{to}, part, cell, dir, B.plain(me), item))) -> Empty:
  match part:
    case None{}:
      M.clash(y)
    case Some{G.Gate{+k, +a, +b}}:
      M.clash(wall_takes(d, G.Gate{k, a, b}, wd, dir, o, or_false(wall_part(d, G.Gate{k, a, b}), m)))
    case Some{G.Sink{+g}}:
      M.clash(m)
    case Some{G.Track{+sp, +ar, +ro, +fr, +al} }:
      +rf = {wall_takes(d, G.Track{sp, ar, ro, fr, al}, wd, dir, o, or_false(wall_part(d, G.Track{sp, ar, ro, fr, al}), m)) : Yes(refuses(Some{G.Track{sp, ar, ro, fr, al}}, dir))}
      M.clash((%refused_take(Some{G.Track{sp, ar, ro, fr, al}}, cell, dir, B.plain(me), item, False{}, {==}, rf) : Yes(G.taken(_)); y))
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr} }:
      +rf = {wall_takes(d, G.Oven{pw, lt, gn, fu, nr}, wd, dir, o, or_false(wall_part(d, G.Oven{pw, lt, gn, fu, nr}), m)) : Yes(refuses(Some{G.Oven{pw, lt, gn, fu, nr}}, dir))}
      M.clash((%refused_take(Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, B.plain(me), item, False{}, {==}, rf) : Yes(G.taken(_)); y))
    case Some{G.Hub{+nr} }:
      +rf = {wall_takes(d, G.Hub{nr}, wd, dir, o, or_false(wall_part(d, G.Hub{nr}), m)) : Yes(refuses(Some{G.Hub{nr}}, dir))}
      M.clash((%refused_take(Some{G.Hub{nr}}, cell, dir, B.plain(me), item, False{}, {==}, rf) : Yes(G.taken(_)); y))
    case Some{G.Cross{+nr} }:
      +rf = {wall_takes(d, G.Cross{nr}, wd, dir, o, or_false(wall_part(d, G.Cross{nr}), m)) : Yes(refuses(Some{G.Cross{nr}}, dir))}
      M.clash((%refused_take(Some{G.Cross{nr}}, cell, dir, B.plain(me), item, False{}, {==}, rf) : Yes(G.taken(_)); y))
    case Some{G.Span{+ph, +pw, +tt, +op, +nr} }:
      +rf = {wall_takes(d, G.Span{ph, pw, tt, op, nr}, wd, dir, o, or_false(wall_part(d, G.Span{ph, pw, tt, op, nr}), m)) : Yes(refuses(Some{G.Span{ph, pw, tt, op, nr}}, dir))}
      M.clash((%refused_take(Some{G.Span{ph, pw, tt, op, nr}}, cell, dir, B.plain(me), item, False{}, {==}, rf) : Yes(G.taken(_)); y))
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu} }:
      +rf = {wall_takes(d, G.Lifter{it, ks, gr, un, fu}, wd, dir, o, or_false(wall_part(d, G.Lifter{it, ks, gr, un, fu}), m)) : Yes(refuses(Some{G.Lifter{it, ks, gr, un, fu}}, dir))}
      M.clash((%refused_take(Some{G.Lifter{it, ks, gr, un, fu}}, cell, dir, B.plain(me), item, False{}, {==}, rf) : Yes(G.taken(_)); y))
    case Some{G.Stack{+dk, +fr, +nr} }:
      +rf = {wall_takes(d, G.Stack{dk, fr, nr}, wd, dir, o, or_false(wall_part(d, G.Stack{dk, fr, nr}), m)) : Yes(refuses(Some{G.Stack{dk, fr, nr}}, dir))}
      M.clash((%refused_take(Some{G.Stack{dk, fr, nr}}, cell, dir, B.plain(me), item, False{}, {==}, rf) : Yes(G.taken(_)); y))
    case Some{G.Fixed{} }:
      +rf = {wall_takes(d, G.Fixed{}, wd, dir, o, or_false(wall_part(d, G.Fixed{}), m)) : Yes(refuses(Some{G.Fixed{}}, dir))}
      M.clash((%refused_take(Some{G.Fixed{}}, cell, dir, B.plain(me), item, False{}, {==}, rf) : Yes(G.taken(_)); y))

def off_takes(part: Maybe<&2, G.Part>, q: Rule, +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +to: Nat, +item: Nat, +e: Env, +o: Yes(off_side(q, dir)), +m: Yes(mind_at(part, parts, e, q)),
    +y: Yes(G.accepts(3n, parts, cells, Some{to}, part, cell, dir, B.plain(me), item))) -> Empty:
  match q:
    case Wall{+d, +wd}:
      wall_off(part, d, wd, cell, dir, parts, cells, me, to, item, e, o, m, y)
    case Any{}:
      M.clash(o)
    case Lacks{}:
      M.clash(o)
    case Picks{}:
      M.clash(o)
    case Den{}:
      M.clash(o)
    case Free{}:
      M.clash(o)
    case Near{}:
      M.clash(o)
    case Heavy{hk, hv}:
      M.clash(o)
    case Bin{}:
      M.clash(o)
    case Mixer{}:
      M.clash(o)
    case Same{c}:
      M.clash(o)
    case Dead{c}:
      M.clash(o)
    case Fresh{p, n, a, b}:
      M.clash(o)
def seen_gives(+q: Rule, +r: Rule, +cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +item: Nat, +dir: Game.Rot, +parts: +List<G.Part>, +e: Env, +a: Yes(pal_to(r, q, dir)), +pk: Yes(picks_ok(r, item, e)), +h: FitsAt(q, cell, e), +m: Yes(mind_at(part, parts, e, q)), +y: Yes(G.gives_at(part, cell, item))) ->
    Yes(Bool.and(pal(r, q), Bool.and(sends(e, r, item), not_bin(q)))):
  T.either(off_side(q, dir), pal(r, q), Yes(Bool.and(pal(r, q), Bool.and(sends(e, r, item), not_bin(q)))), a, z => Empty.absurd(Yes(Bool.and(pal(r, q), Bool.and(sends(e, r, item), not_bin(q)))), off_gives(q, dir, cell, part, item, parts, e, z, h, m, y)),
    +z => R.and_i(pal(r, q), Bool.and(sends(e, r, item), not_bin(q)), z, seen_sends(q, r, cell, part, item, parts, e, z, pk, h, m, y)))

def seen_takes(+q: Rule, +r: Rule, +cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +item: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +to: Nat, +dir: Game.Rot, +e: Env, +a: Yes(pal_to(r, q, dir)), +tl: Yes(Bool.or(Bool.not(is_mixer(r)), Bool.not(loose(tally(e))))), +h: FitsAt(q, cell, e),
    +m: Yes(mind_at(part, parts, e, q)), +y: Yes(G.accepts(3n, parts, cells, Some{to}, part, cell, dir, B.plain(me), item))) -> Yes(Bool.and(pal(r, q), heeds(e, r, item))):
  T.either(off_side(q, dir), pal(r, q), Yes(Bool.and(pal(r, q), heeds(e, r, item))), a, z => Empty.absurd(Yes(Bool.and(pal(r, q), heeds(e, r, item))), off_takes(part, q, cell, dir, parts, cells, me, to, item, e, z, m, y)),
    +z => R.and_i(pal(r, q), heeds(e, r, item), z, takes_heeds(q, r, cell, part, item, parts, cells, me, to, dir, e, z, tl, h, m, y)))

def stats_ok(ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +item: Nat, +gr: G.Grain, +e: Env, +r: Rule, +pk: Yes(picks_ok(r, item, e)), +y: Yes(pals(ps, e, r)), +g: Holds(cells, rules(e), e), +lo: Yes(tidy(parts, e)), +tl: Yes(Bool.or(Bool.not(is_mixer(r)), Bool.not(loose(tally(e)))))) -> Yes(sts_ok(G.stats(ps, parts, cells, me, item, gr), item, e, r)):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, used}, +q}:
      +qr = {rule_at(e, Some{to}) : Rule}
      +pa = {pal_to(r, qr, dir) : Bool}
      +a = {R.and_l(pa, pals(q, e, r), y) : Yes(pa)}
      +pt = {List.get(&2, G.Part, parts, to) : Maybe<&2, G.Part>}
      +ce = {List.get(&2, G.Cell, cells, to) : Maybe<&2, G.Cell>}
      +gv = {G.gives_at(pt, ce, item) : Bool}
      +tk = {G.accepts(3n, parts, cells, Some{to}, pt, ce, dir, B.plain(me), item) : Bool}
      +se = {Bool.and(pal(r, qr), Bool.and(sends(e, r, item), not_bin(qr))) : Bool}
      +hd = {Bool.and(pal(r, qr), heeds(e, r, item)) : Bool}
      +hs = {seen(cells, Some{to}, e, g) : FitsAt(qr, ce, e)}
      R.and_i(Bool.and(pa, Bool.and(Bool.or(Bool.not(gv), se), Bool.or(Bool.not(tk), hd))), sts_ok(G.stats(q, parts, cells, me, item, gr), item, e, r),
        R.and_i(pa, Bool.and(Bool.or(Bool.not(gv), se), Bool.or(Bool.not(tk), hd)), a, R.and_i(Bool.or(Bool.not(gv), se), Bool.or(Bool.not(tk), hd), or_if(gv, se, z => seen_gives(qr, r, ce, pt, item, dir, parts, e, a, pk, hs, tidy_at(parts, Some{to}, e, lo), z)),
          or_if(tk, hd, z => seen_takes(qr, r, ce, pt, item, parts, cells, me, to, dir, e, a, tl, hs, tidy_at(parts, Some{to}, e, lo), z)))),
        stats_ok(q, parts, cells, me, item, gr, e, r, pk, R.and_r(pa, pals(q, e, r), y), g, lo, tl))

def ok_chosen(c: Maybe<&2, G.Chosen>, +e: Env, +r: Rule) -> Bool:
  match c:
    case None{}:
      True{}
    case Some{G.Chosen{+item, ss}}:
      sts_ok(ss, item, e, r)

def chosen_ok(yes: Bool, +item: Nat, +ss: +List<B.Stat>, +e: Env, +r: Rule, y: Yes(sts_ok(ss, item, e, r))) -> Yes(ok_chosen(G.chosen(yes, item, ss), e, r)):
  match yes:
    case True{}:
      y
    case False{}:
      {==}


def try_ok(+ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +item: Nat, +gr: G.Grain, +e: Env, +r: Rule, +y: Yes(pals(ps, e, r)), +g: Holds(cells, rules(e), e), +lo: Yes(tidy(parts, e)), +tl: Yes(Bool.or(Bool.not(is_mixer(r)), Bool.not(loose(tally(e))))), +pk: Yes(picks_ok(r, item, e))) -> Yes(ok_chosen(G.try(ps, parts, cells, me, item, gr), e, r)):
  +ss = {G.stats(ps, parts, cells, me, item, gr) : +List<B.Stat>}
  chosen_ok(B.distinct(ss, False{}, False{}), item, ss, e, r, stats_ok(ps, parts, cells, me, item, gr, e, r, pk, y, g, lo, tl))

def or_try_ok(a: Maybe<&2, G.Chosen>, b: Unit -> Maybe<&2, G.Chosen>, +e: Env, +r: Rule, x: Yes(ok_chosen(a, e, r)), y: Yes(ok_chosen(b(Unit{}), e, r))) -> Yes(ok_chosen(G.or_try(a, b), e, r)):
  match a:
    case Some{c}:
      x
    case None{}:
      y

def seek_item_ok(n: Nat, +i: Nat, +kinds: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +gr: G.Grain, +e: Env, +r: Rule, +y: Yes(pals(ps, e, r)), +g: Holds(cells, rules(e), e), +lo: Yes(tidy(parts, e)), +tl: Yes(Bool.or(Bool.not(is_mixer(r)), Bool.not(loose(tally(e))))), +np: Yes(Bool.not(is_picks(r)))) -> Yes(ok_chosen(G.seek_item(n, i, kinds, ps, parts, cells, me, gr), e, r)):
  match n:
    case 0n:
      {==}
    case 1n++m:
      or_try_ok(G.try(ps, parts, cells, me, i, gr), u => G.seek_item(m, G.wrapped(i, kinds), kinds, ps, parts, cells, me, gr), e, r, try_ok(ps, parts, cells, me, i, gr, e, r, y, g, lo, tl, T.or_l(Bool.not(is_picks(r)), Bool.not(Nat.is_eq(i, bad(e))), np)),
        seek_item_ok(m, G.wrapped(i, kinds), kinds, ps, parts, cells, me, gr, e, r, y, g, lo, tl, np))

def choose_ok(set: Maybe<&2, Nat>, +last: Nat, +kinds: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +gr: G.Grain, +e: Env, +r: Rule, +y: Yes(pals(ps, e, r)), +g: Holds(cells, rules(e), e), +lo: Yes(tidy(parts, e)), +tl: Yes(Bool.or(Bool.not(is_mixer(r)), Bool.not(loose(tally(e))))), +o: Yes(Bool.or(Bool.not(is_picks(r)), set_off(set, e)))) -> Yes(ok_chosen(G.choose(set, last, kinds, ps, parts, cells, me, gr), e, r)):
  match set:
    case Some{+item}:
      try_ok(ps, parts, cells, me, item, gr, e, r, y, g, lo, tl, o)
    case None{}:
      seek_item_ok(kinds, G.wrapped(last, kinds), kinds, ps, parts, cells, me, gr, e, r, y, g, lo, tl, or_false(Bool.not(is_picks(r)), o))


def bump_ok(ss: +List<B.Stat>, +item: Nat, +e: Env, +r: Rule, +y: Yes(sts_ok(ss, item, e, r))) -> Yes(sts_ok(B.bump(ss), item, e, r)):
  match ss:
    case Nil{}:
      {==}
    case Con{B.Stat{+to, +dir, +used, +load, +gives, +takes}, +q}:
      +a = {st_ok(B.Stat{to, dir, used, load, gives, takes}, item, e, r) : Bool}
      R.and_i(a, sts_ok(B.bump(q), item, e, r), R.and_l(a, sts_ok(q, item, e, r), y), bump_ok(q, item, e, r, R.and_r(a, sts_ok(q, item, e, r), y)))

def ins_ok(yes: Bool, +x: B.Stat, +k: B.Stat, +rest: +List<B.Stat>, more: Unit -> +List<B.Stat>, +item: Nat, +e: Env, +r: Rule, +a: Yes(st_ok(x, item, e, r)), +y: Yes(sts_ok(k <> rest, item, e, r)), z: Yes(sts_ok(more(Unit{}), item, e, r))) ->
    Yes(sts_ok(B.ins(yes, x, k, rest, more), item, e, r)):
  match yes:
    case True{}:
      R.and_i(st_ok(x, item, e, r), sts_ok(k <> rest, item, e, r), a, y)
    case False{}:
      +m = {more(Unit{}) : +List<B.Stat>}
      R.and_i(st_ok(k, item, e, r), sts_ok(m, item, e, r), R.and_l(st_ok(k, item, e, r), sts_ok(rest, item, e, r), y), z)

def insert_ok(+full: Nat, +x: B.Stat, ss: +List<B.Stat>, +item: Nat, +e: Env, +r: Rule, +a: Yes(st_ok(x, item, e, r)), +y: Yes(sts_ok(ss, item, e, r))) -> Yes(sts_ok(G.insert(full, x, ss), item, e, r)):
  match ss:
    case Nil{}:
      R.and_i(st_ok(x, item, e, r), True{}, a, {==})
    case Con{+k, +q}:
      ins_ok(G.before(full, x, k), x, k, q, u => G.insert(full, x, q), item, e, r, a, y, insert_ok(full, x, q, item, e, r, a, R.and_r(st_ok(k, item, e, r), sts_ok(q, item, e, r), y)))

def sort_ok(+full: Nat, ss: +List<B.Stat>, +acc: +List<B.Stat>, +item: Nat, +e: Env, +r: Rule, +y: Yes(sts_ok(ss, item, e, r)), +z: Yes(sts_ok(acc, item, e, r))) -> Yes(sts_ok(G.sort(full, ss, acc), item, e, r)):
  match ss:
    case Nil{}:
      z
    case Con{+s, +q}:
      sort_ok(full, q, G.insert(full, s, acc), item, e, r, R.and_r(st_ok(s, item, e, r), sts_ok(q, item, e, r), y), insert_ok(full, s, acc, item, e, r, R.and_l(st_ok(s, item, e, r), sts_ok(q, item, e, r), y), z))

# The taker takes what may be moved to it.
def tk_ok(s: B.Stat, +item: Nat, +e: Env, +r: Rule) -> Bool:
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      Bool.and(pal(r, rule_at(e, Some{to})), heeds(e, r, item))

def tk_maybe(s: Maybe<&2, B.Stat>, +item: Nat, +e: Env, +r: Rule) -> Bool:
  match s:
    case None{}:
      True{}
    case Some{x}:
      tk_ok(x, item, e, r)

def first_ok(yes: Bool, +s: B.Stat, rest: Unit -> Maybe<&2, B.Stat>, +item: Nat, +e: Env, +r: Rule, x: Yes(yes) -> Yes(tk_ok(s, item, e, r)), y: Yes(tk_maybe(rest(Unit{}), item, e, r))) -> Yes(tk_maybe(B.first_if(yes, s, rest), item, e, r)):
  match yes:
    case True{}:
      x({==})
    case False{}:
      y

def or_have(+a: Bool, +b: Bool, y: Yes(Bool.or(Bool.not(a), b)), +g: Yes(a)) -> Yes(b):
  T.either(Bool.not(a), b, Yes(b), y, z => Empty.absurd(Yes(b), R.not_both(a, g, z)), z => z)

def st_takes(s: B.Stat, +item: Nat, +e: Env, +r: Rule, +y: Yes(st_ok(s, item, e, r)), +g: Yes(B.takes_of(s))) -> Yes(tk_ok(s, item, e, r)):
  match s:
    case B.Stat{+to, +dir, used, load, +gives, +takes}:
      +a = {pal_to(r, rule_at(e, Some{to}), dir) : Bool}
      or_have(takes, Bool.and(pal(r, rule_at(e, Some{to})), heeds(e, r, item)), R.and_r(Bool.or(Bool.not(gives), Bool.and(pal(r, rule_at(e, Some{to})), Bool.and(sends(e, r, item), not_bin(rule_at(e, Some{to}))))), Bool.or(Bool.not(takes), Bool.and(pal(r, rule_at(e, Some{to})), heeds(e, r, item))), R.and_r(a, Bool.and(Bool.or(Bool.not(gives), Bool.and(pal(r, rule_at(e, Some{to})), Bool.and(sends(e, r, item), not_bin(rule_at(e, Some{to}))))), Bool.or(Bool.not(takes), Bool.and(pal(r, rule_at(e, Some{to})), heeds(e, r, item)))), y)), g)

def taker_ok(ss: +List<B.Stat>, +item: Nat, +e: Env, +r: Rule, +y: Yes(sts_ok(ss, item, e, r))) -> Yes(tk_maybe(B.first_taker(ss), item, e, r)):
  match ss:
    case Nil{}:
      {==}
    case Con{+s, +q}:
      first_ok(B.takes_of(s), s, u => B.first_taker(q), item, e, r, z => st_takes(s, item, e, r, R.and_l(st_ok(s, item, e, r), sts_ok(q, item, e, r), y), z), taker_ok(q, item, e, r, R.and_r(st_ok(s, item, e, r), sts_ok(q, item, e, r), y)))

# The giver has the item.
def gv_ok(s: B.Stat, +item: Nat, +e: Env, +r: Rule) -> Bool:
  match s:
    case B.Stat{+to, dir, used, load, gives, takes}:
      Bool.and(pal(r, rule_at(e, Some{to})), Bool.and(sends(e, r, item), not_bin(rule_at(e, Some{to}))))

def gv_maybe(s: Maybe<&2, B.Stat>, +item: Nat, +e: Env, +r: Rule) -> Bool:
  match s:
    case None{}:
      True{}
    case Some{x}:
      gv_ok(x, item, e, r)

def last_ok(later: Maybe<&2, B.Stat>, yes: Bool, +s: B.Stat, +item: Nat, +e: Env, +r: Rule, x: Yes(yes) -> Yes(gv_ok(s, item, e, r)), y: Yes(gv_maybe(later, item, e, r))) -> Yes(gv_maybe(B.last_if(later, yes, s), item, e, r)):
  match later yes:
    case Some{v} yes:
      y
    case None{} True{}:
      x({==})
    case None{} False{}:
      {==}

def st_gives(s: B.Stat, +item: Nat, +e: Env, +r: Rule, +y: Yes(st_ok(s, item, e, r)), +g: Yes(B.gives_of(s))) -> Yes(gv_ok(s, item, e, r)):
  match s:
    case B.Stat{+to, +dir, used, load, +gives, +takes}:
      +a = {pal_to(r, rule_at(e, Some{to}), dir) : Bool}
      +b = {Bool.and(sends(e, r, item), not_bin(rule_at(e, Some{to}))) : Bool}
      or_have(gives, Bool.and(pal(r, rule_at(e, Some{to})), b), R.and_l(Bool.or(Bool.not(gives), Bool.and(pal(r, rule_at(e, Some{to})), Bool.and(sends(e, r, item), not_bin(rule_at(e, Some{to}))))), Bool.or(Bool.not(takes), Bool.and(pal(r, rule_at(e, Some{to})), heeds(e, r, item))), R.and_r(a, Bool.and(Bool.or(Bool.not(gives), Bool.and(pal(r, rule_at(e, Some{to})), Bool.and(sends(e, r, item), not_bin(rule_at(e, Some{to}))))), Bool.or(Bool.not(takes), Bool.and(pal(r, rule_at(e, Some{to})), heeds(e, r, item)))), y)), g)

def giver_ok(ss: +List<B.Stat>, +item: Nat, +e: Env, +r: Rule, +y: Yes(sts_ok(ss, item, e, r))) -> Yes(gv_maybe(B.last_giver(ss), item, e, r)):
  match ss:
    case Nil{}:
      {==}
    case Con{+s, +q}:
      last_ok(B.last_giver(q), B.gives_of(s), s, item, e, r, z => st_gives(s, item, e, r, R.and_l(st_ok(s, item, e, r), sts_ok(q, item, e, r), y), z), giver_ok(q, item, e, r, R.and_r(st_ok(s, item, e, r), sts_ok(q, item, e, r), y)))

def kept_ok(ss: +List<B.Stat>, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +item: Nat, +e: Env, +r: Rule, +y: Yes(sts_ok(ss, item, e, r))) -> Yes(pals(B.kept(ss, a, b), e, r)):
  match ss:
    case Nil{}:
      {==}
    case Con{B.Stat{+to, +dir, used, load, +gives, +takes}, +q}:
      +u = {pal_to(r, rule_at(e, Some{to}), dir) : Bool}
      +v = {Bool.and(Bool.or(Bool.not(gives), Bool.and(pal(r, rule_at(e, Some{to})), Bool.and(sends(e, r, item), not_bin(rule_at(e, Some{to}))))), Bool.or(Bool.not(takes), Bool.and(pal(r, rule_at(e, Some{to})), heeds(e, r, item)))) : Bool}
      R.and_i(u, pals(B.kept(q, a, b), e, r), R.and_l(u, v, R.and_l(Bool.and(u, v), sts_ok(q, item, e, r), y)), kept_ok(q, a, b, item, e, r, R.and_r(Bool.and(u, v), sts_ok(q, item, e, r), y)))

def ranks_go_ok(ps: +List<B.Partner>, +all: +List<B.Partner>, +e: Env, +r: Rule, +y: Yes(pals(ps, e, r))) -> Yes(pals(B.ranks.go(ps, all), e, r)):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, used}, +q}:
      +u = {pal_to(r, rule_at(e, Some{to}), dir) : Bool}
      R.and_i(u, pals(B.ranks.go(q, all), e, r), R.and_l(u, pals(q, e, r), y), ranks_go_ok(q, all, e, r, R.and_r(u, pals(q, e, r), y)))

def left_ok(+ss: +List<B.Stat>, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +item: Nat, +e: Env, +r: Rule, +y: Yes(sts_ok(ss, item, e, r))) -> Yes(pals(B.ranks(B.kept(ss, a, b)), e, r)):
  ranks_go_ok(B.kept(ss, a, b), B.kept(ss, a, b), e, r, kept_ok(ss, a, b, item, e, r, y))

def less_one_pure(c: Maybe<&2, G.Cell>, +item: Nat, +e: Env, +r: Rule, +y: Pure(c, e, r)) -> Pure(G.less_one(c, item), e, r):
  match c:
    case Some{G.Craft{+m, +held, +p, +turn}}:
      +a = {good_maker(m, e) : Bool}
      craft_ok(m, G.less_at(held, item), p, turn, e, r, R.and_l(a, none_of(held, e, r), y), less_none(held, item, e, r, R.and_r(a, none_of(held, e, r), y)))
    case Some{G.Tray{last, count, full, cool, warm, turn}}:
      y
    case None{}:
      Unit{}
    case Some{G.Belt{+load, +low, +nap}}:
      Unit{}
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      Unit{}
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      Unit{}
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      Unit{}
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      Unit{}
    case Some{G.Lift{+tm, +ls, +pp}}:
      Unit{}
    case Some{G.Still{}}:
      Unit{}

def less_same(held: +List<Nat>, item: Nat, g: Nat, +v: Nat, +n: Yes(Bool.not(Nat.is_eq(item, g))), y: Yes(Nat.is_eq(G.nth0(held, g), v))) -> Yes(Nat.is_eq(G.nth0(G.less_at(held, item), g), v)):
  match held item g:
    case Nil{} item g:
      y
    case Con{h, t} 0n 0n:
      Empty.absurd(Yes(Nat.is_eq(Nat.sub(h, 1n), v)), M.clash(n))
    case Con{h, t} 0n 1n+q:
      y
    case Con{h, t} 1n+p 0n:
      y
    case Con{h, t} 1n+p 1n+q:
      less_same(t, p, q, v, n, y)

def none_if(a: Bool, +n: Nat, y: Yes(Bool.not(a))) -> Yes(some_if(a, n)):
  match a:
    case True{}:
      Empty.absurd(Yes(G.needed(n)), M.clash(y))
    case False{}:
      {==}

# A machine gives a raw item away.
def fresh_less(+m: G.Maker, +held: +List<Nat>, +q: U32, +turn: Nat, e: Env, +p: U32, +n: Nat, +a: Bool, +b: Bool, +item: Nat, +na: Yes(Bool.not(a)), +nb: Yes(Bool.not(b)), +ng: Yes(Bool.not(Nat.is_eq(item, goal(e)))),
    +h: Yes(fresh(G.Craft{m, held, q, turn}, e, p, n, a, b))) -> Yes(fresh(G.Craft{m, G.less_at(held, item), q, turn}, e, p, n, a, b)):
  match e:
    case Env{+rs, +gl, +g, +x, +y, +m2, +ho}:
      +l = {R.and_l(Bool.and(L.same_maker(m, m2), Bool.and(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl))))), Bool.and(Bool.and(U32.is_eq(q, p), Nat.is_eq(G.nth0(held, gl), n)), Bool.and(some_if(a, G.nth0(held, x)), some_if(b, G.nth0(held, y)))), h) : Yes(Bool.and(L.same_maker(m, m2), Bool.and(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl))))))}
      +w = {R.and_r(Bool.and(L.same_maker(m, m2), Bool.and(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl))))), Bool.and(Bool.and(U32.is_eq(q, p), Nat.is_eq(G.nth0(held, gl), n)), Bool.and(some_if(a, G.nth0(held, x)), some_if(b, G.nth0(held, y)))), h) : Yes(Bool.and(Bool.and(U32.is_eq(q, p), Nat.is_eq(G.nth0(held, gl), n)), Bool.and(some_if(a, G.nth0(held, x)), some_if(b, G.nth0(held, y)))))}
      +l2 = {R.and_r(L.same_maker(m, m2), Bool.and(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl)))), l) : Yes(Bool.and(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl)))))}
      +w1 = {R.and_l(Bool.and(U32.is_eq(q, p), Nat.is_eq(G.nth0(held, gl), n)), Bool.and(some_if(a, G.nth0(held, x)), some_if(b, G.nth0(held, y))), w) : Yes(Bool.and(U32.is_eq(q, p), Nat.is_eq(G.nth0(held, gl), n)))}
      fresh_i(m, G.less_at(held, item), q, turn, rs, gl, g, x, y, m2, ho, p, n, a, b, R.and_l(L.same_maker(m, m2), Bool.and(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl)))), l), R.and_l(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl))), l2), R.and_r(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl))), l2), R.and_l(U32.is_eq(q, p), Nat.is_eq(G.nth0(held, gl), n), w1),
        less_same(held, item, gl, n, ng, R.and_r(U32.is_eq(q, p), Nat.is_eq(G.nth0(held, gl), n), w1)), none_if(a, G.nth0(G.less_at(held, item), x), na), none_if(b, G.nth0(G.less_at(held, item), y), nb))

def mixer_heeds(r: Rule, +e: Env, +item: Nat, y: Yes(is_mixer(r)), h: Yes(heeds(e, r, item))) -> Yes(Bool.not(Nat.is_eq(item, goal(e)))):
  match r:
    case Mixer{}:
      h
    case Any{}:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
    case Lacks{}:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
    case Picks{}:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
    case Den{}:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
    case Free{}:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
    case Near{}:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
    case Heavy{+hk, +hv}:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
    case Bin{}:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
    case Same{c}:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
    case Dead{c}:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
    case Wall{c, wc}:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))
    case Fresh{p, n, a, b}:
      Empty.absurd(Yes(Bool.not(Nat.is_eq(item, goal(e)))), M.clash(y))

def fresh_gives(c: Maybe<&2, G.Cell>, +item: Nat, +e: Env, +p: U32, +n: Nat, +a: Bool, +b: Bool, +na: Yes(Bool.not(a)), +nb: Yes(Bool.not(b)), +ng: Yes(Bool.not(Nat.is_eq(item, goal(e)))), +h: FitsAt(Fresh{p, n, a, b}, c, e)) -> FitsAt(Fresh{p, n, a, b}, G.less_one(c, item), e):
  match c:
    case None{}:
      Unit{}
    case Some{G.Craft{+m, +held, +q, +turn}}:
      fresh_less(m, held, q, turn, e, p, n, a, b, item, na, nb, ng, h)
    case Some{G.Belt{+load, +low, +nap} }:
      Empty.absurd(FitsAt(Fresh{p, n, a, b}, G.less_one(Some{G.Belt{load, low, nap}}, item), e), M.clash(h))
    case Some{G.Held{+it, +fr, +gt, +ag, +ts} }:
      Empty.absurd(FitsAt(Fresh{p, n, a, b}, G.less_one(Some{G.Held{it, fr, gt, ag, ts}}, item), e), M.clash(h))
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1} }:
      Empty.absurd(FitsAt(Fresh{p, n, a, b}, G.less_one(Some{G.Lanes{sn, e1, n1, w1, s1}}, item), e), M.clash(h))
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} }:
      Empty.absurd(FitsAt(Fresh{p, n, a, b}, G.less_one(Some{G.Stock{hd, tk, tn, bf, ct, hh}}, item), e), M.clash(h))
    case Some{G.Flips{+e1, +n1, +w1, +s1} }:
      Empty.absurd(FitsAt(Fresh{p, n, a, b}, G.less_one(Some{G.Flips{e1, n1, w1, s1}}, item), e), M.clash(h))
    case Some{G.Lift{+tm, +ls, +pp} }:
      Empty.absurd(FitsAt(Fresh{p, n, a, b}, G.less_one(Some{G.Lift{tm, ls, pp}}, item), e), M.clash(h))
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} }:
      Empty.absurd(FitsAt(Fresh{p, n, a, b}, G.less_one(Some{G.Tray{ls, ct, fl, cl, wm, tn}}, item), e), M.clash(h))
    case Some{G.Still{} }:
      Empty.absurd(FitsAt(Fresh{p, n, a, b}, G.less_one(Some{G.Still{}}, item), e), M.clash(h))

# What gave an item keeps its rule.
def gave_ok(q: Rule, +c: Maybe<&2, G.Cell>, +item: Nat, +e: Env, +r: Rule, +a: Yes(pal(r, q)), +nb: Yes(not_bin(q)), +hd: Yes(heeds(e, r, item)), +h: FitsAt(q, c, e)) -> FitsAt(q, G.less_one(c, item), e):
  match q:
    case Any{}:
      pure_at(Any{}, G.less_one(c, item), e, {==}, less_one_pure(c, item, e, Any{}, at_pure(Any{}, c, e, {==}, h)))
    case Lacks{}:
      pure_at(Lacks{}, G.less_one(c, item), e, {==}, less_one_pure(c, item, e, Lacks{}, at_pure(Lacks{}, c, e, {==}, h)))
    case Picks{}:
      pure_at(Picks{}, G.less_one(c, item), e, {==}, less_one_pure(c, item, e, Picks{}, at_pure(Picks{}, c, e, {==}, h)))
    case Den{}:
      pure_at(Den{}, G.less_one(c, item), e, {==}, less_one_pure(c, item, e, Den{}, at_pure(Den{}, c, e, {==}, h)))
    case Free{}:
      pure_at(Free{}, G.less_one(c, item), e, {==}, less_one_pure(c, item, e, Free{}, at_pure(Free{}, c, e, {==}, h)))
    case Near{}:
      pure_at(Near{}, G.less_one(c, item), e, {==}, less_one_pure(c, item, e, Near{}, at_pure(Near{}, c, e, {==}, h)))
    case Heavy{+hk, +hv}:
      Empty.absurd(FitsAt(Heavy{hk, hv}, G.less_one(c, item), e), M.clash(a))
    case Mixer{}:
      pure_at(Mixer{}, G.less_one(c, item), e, {==}, less_one_pure(c, item, e, Mixer{}, at_pure(Mixer{}, c, e, {==}, h)))
    case Bin{}:
      Empty.absurd(FitsAt(Bin{}, G.less_one(c, item), e), M.clash(nb))
    case Same{+d}:
      Empty.absurd(FitsAt(Same{d}, G.less_one(c, item), e), M.clash(a))
    case Dead{+d}:
      Empty.absurd(FitsAt(Dead{d}, G.less_one(c, item), e), M.clash(nb))
    case Wall{+d, +wd}:
      Empty.absurd(FitsAt(Wall{d, wd}, G.less_one(c, item), e), M.clash(a))
    case Fresh{+p, +n, +u, +v}:
      +k = {R.and_r(is_mixer(r), Bool.and(Bool.not(u), Bool.not(v)), a) : Yes(Bool.and(Bool.not(u), Bool.not(v)))}
      fresh_gives(c, item, e, p, n, u, v, R.and_l(Bool.not(u), Bool.not(v), k), R.and_r(Bool.not(u), Bool.not(v), k), mixer_heeds(r, e, item, R.and_l(is_mixer(r), Bool.and(Bool.not(u), Bool.not(v)), a), hd), h)


def lifted_ok(got: Maybe<&2, G.Work>, +from: Nat, +to: Nat, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +w: G.Work, +e: Env, +r: Rule, +a: Yes(pal(r, rule_at(e, Some{from}))), +nb: Yes(not_bin(rule_at(e, Some{from}))), +hd: Yes(heeds(e, r, item)), +b: Yes(sts_ok(ss, item, e, r)), +y: Good(w, e), +z: OkWork(got, e)) -> Ok(G.lifted(got, from, to, item, ss, now, full, w), e, r):
  match got:
    case None{}:
      (lose_ok(w, e, y), left_ok(ss, None{}, None{}, item, e, r, b))
    case Some{+v}:
      +q = {rule_at(e, Some{from}) : Rule}
      +c = {G.cell_at(G.cells_of(v), Some{from}) : Maybe<&2, G.Cell>}
      (stored_ok(G.less_one(c, item), False{}, Some{from}, v, e, z, gave_ok(q, c, item, e, r, a, nb, hd, seen_w(v, Some{from}, e, z))),
        left_ok(ss, Some{from}, Some{to}, item, e, r, b))

def moving_ok(yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +c: Yes(pal(r, rule_at(e, Some{to}))), +a: Yes(pal(r, rule_at(e, Some{from}))), +s: Yes(sends(e, r, item)), +nb: Yes(not_bin(rule_at(e, Some{from}))), +hd: Yes(heeds(e, r, item)), +b: Yes(sts_ok(ss, item, e, r)), +y: Good(w, e)) ->
    Ok(G.moving(yes, to, dir, from, item, ss, now, full, parts, t, i, w), e, r):
  match yes:
    case True{}:
      lifted_ok(G.give(parts, t, Some{to}, dir, B.plain(i), item, w), from, to, item, ss, now, full, w, e, r, a, nb, hd, b, y,
        give_ok(parts, t, Some{to}, dir, B.plain(i), item, w, e, lo, T.or_r(shut(G.part_at(parts, Some{to})), allows(e, rule_at(e, Some{to}), item), pal_allows(rule_at(e, Some{to}), r, item, e, c, s)), y))
    case False{}:
      (y, left_ok(ss, None{}, None{}, item, e, r, b))

def move_ok(to: Maybe<&2, B.Stat>, from: Maybe<&2, B.Stat>, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +c: Yes(tk_maybe(to, item, e, r)), +a: Yes(gv_maybe(from, item, e, r)), +b: Yes(sts_ok(ss, item, e, r)), +y: Good(w, e)) -> Ok(G.move(to, from, item, ss, now, full, parts, t, i, w), e, r):
  match to from:
    case Some{B.Stat{+tk, +td, tu, +tl, +tg, tt}} Some{B.Stat{+fk, fd, fu, +fl, fg, +ft}}:
      +u = {pal(r, rule_at(e, Some{fk})) : Bool}
      +v = {Bool.and(sends(e, r, item), not_bin(rule_at(e, Some{fk}))) : Bool}
      +k = {R.and_r(u, v, a) : Yes(v)}
      moving_ok(Bool.or(Bool.not(Nat.is_eq(fl, tl)), Bool.not(ft)), tk, td, fk, item, ss, now, full, parts, t, i, w, e, r, lo, R.and_l(pal(r, rule_at(e, Some{tk})), heeds(e, r, item), c),
        R.and_l(u, v, a), R.and_l(sends(e, r, item), not_bin(rule_at(e, Some{fk})), k), R.and_r(sends(e, r, item), not_bin(rule_at(e, Some{fk})), k), R.and_r(pal(r, rule_at(e, Some{tk})), heeds(e, r, item), c), b, y)
    case None{} from:
      (y, left_ok(ss, None{}, None{}, item, e, r, b))
    case Some{B.Stat{tk, td, tu, tl, tg, tt}} None{}:
      (y, left_ok(ss, None{}, None{}, item, e, r, b))

def act_ok(c: Maybe<&2, G.Chosen>, +gr: G.Grain, +now: U32, +full: U32, +last: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +a: Yes(pals(ps, e, r)), +b: Yes(ok_chosen(c, e, r)), +y: Good(w, e)) -> Ok(G.act(c, gr, now, full, last, ps, parts, t, i, w), e, r):
  match c:
    case None{}:
      (y, a)
    case Some{G.Chosen{+item, +ss}}:
      +so = {G.sort(G.full_of(gr), B.bump(ss), Nil{}) : +List<B.Stat>}
      +z = {sort_ok(G.full_of(gr), B.bump(ss), Nil{}, item, e, r, bump_ok(ss, item, e, r, b), {==}) : Yes(sts_ok(so, item, e, r))}
      move_ok(B.first_taker(so), B.last_giver(so), item, so, now, full, parts, t, i, w, e, r, lo, taker_ok(so, item, e, r, z), giver_ok(so, item, e, r, z), z, y)

def lifting_ok(few: Bool, wait: Bool, +set: Maybe<&2, Nat>, +kinds: Nat, +gr: G.Grain, +timer: U32, +now: U32, +full: U32, +last: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +tl: Yes(Bool.or(Bool.not(is_mixer(r)), Bool.not(loose(tally(e))))), +a: Yes(pals(ps, e, r)),
    +o: Yes(Bool.or(Bool.not(is_picks(r)), set_off(set, e))), +y: Good(w, e)) -> Ok(G.lifting(few, wait, set, kinds, gr, timer, now, full, last, ps, parts, t, i, w), e, r):
  match few wait:
    case True{} wait:
      (y, a)
    case False{} True{}:
      (y, a)
    case False{} False{}:
      act_ok(G.choose(set, last, kinds, ps, parts, G.cells_of(w), i, gr), gr, now, full, last, ps, parts, t, i, w, e, r, lo, a, choose_ok(set, last, kinds, ps, parts, G.cells_of(w), i, gr, e, r, a, held_all(w, e, y), lo, tl, o), y)

# ---- Plastanium conveyors ----

def tray_done_ok(done: Bool, +j: Nat, +v: G.Work, more: Nat -> G.Work -> G.Moved, +e: Env, +r: Rule, +y: Good(v, e), z: Ok(more(j, v), e, r)) -> Ok(G.tray_done(done, j, v, more), e, r):
  match done:
    case True{}:
      (y, {==})
    case False{}:
      z

def poured_ok(out: Maybe<&2, G.Sent>, +last: Maybe<&2, Nat>, +count: Nat, +turn: Nat, +w: G.Work, more: Nat -> G.Work -> G.Moved, +e: Env, +r: Rule, +h: Yes(pure_one(last, e, r)), +y: Good(w, e), +z: OkSent(out, e),
    f: @+j:Nat -> @+v:G.Work -> Good(v, e) -> Ok(more(j, v), e, r)) -> Ok(G.poured(out, last, count, turn, w, more), e, r):
  match out:
    case None{}:
      (y, h)
    case Some{G.Sent{+j, item, +v}}:
      tray_done_ok(Nat.is_eq(count, 1n), j, v, more, e, r, z, f(j, v, z))

def tray_offers(last: Maybe<&2, Nat>, +near: +List<B.Way>, +parts: +List<G.Part>, +e: Env, +r: Rule, +a: Yes(clear_ways(near, parts, e, r)), +h: Yes(pure_one(last, e, r))) -> Yes(offers_ok(F.items_of(G.tray_offer(last)), near, parts, e)):
  match last:
    case None{}:
      {==}
    case Some{+i}:
      one_offer(i, near, parts, e, ways_send(near, parts, e, r, i, a, h))

def pour_out_ok(fuel: Nat, +last: Maybe<&2, Nat>, +count: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +a: Yes(clear_ways(near, parts, e, r)), +h: Yes(pure_one(last, e, r)), +y: Good(w, e)) ->
    Ok(G.pour_out(fuel, last, count, turn, parts, t, i, near, w), e, r):
  match fuel:
    case 0n:
      (y, h)
    case 1n++p:
      poured_ok(G.unload(parts, t, i, near, turn, G.tray_offer(last), w), last, count, turn, w, j => v => G.pour_out(p, last, Nat.sub(count, 1n), j, parts, t, i, near, v), e, r, h, y,
        unload_ok(parts, t, i, near, turn, G.tray_offer(last), w, e, lo, y, tray_offers(last, near, parts, e, r, a, h)),
        +j => +v => +z => pour_out_ok(p, last, Nat.sub(count, 1n), j, parts, t, i, near, v, e, r, lo, a, h, z))

# The stack goes to a conveyor that may have it.
def tray_put(q: Rule, last: Maybe<&2, Nat>, +l2: Maybe<&2, Nat>, +c2: Nat, +cool: Nat, +warm: Nat, +t2: Nat, +c3: Nat, +e: Env, +r: Rule, +m: Yes(may(r, q)), +h: Yes(pure_one(last, e, r)), +l: Yes(Bool.not(is_dead(q))), g: Fits(q, G.Tray{l2, c2, False{}, cool, warm, t2}, e)) ->
    Fits(q, G.Tray{last, c3, True{}, 16n, 0n, t2}, e):
  match q last:
    case Any{} None{}:
      {==}
    case Any{} Some{i}:
      {==}
    case Den{} None{}:
      {==}
    case Free{} None{}:
      {==}
    case Near{} None{}:
      {==}
    case Heavy{+hk, +hv} None{}:
      A.le_trans(hv, 0n, H.heft(hk, G.Tray{None{}, c3, True{}, 16n, 0n, t2}), g, A.zero_le(H.heft(hk, G.Tray{None{}, c3, True{}, 16n, 0n, t2})))
    case Den{} Some{i}:
      {==}
    case Free{} Some{i}:
      {==}
    case Near{} Some{i}:
      {==}
    case Heavy{+hk, +hv} Some{+i}:
      A.le_trans(hv, 0n, H.heft(hk, G.Tray{Some{i}, c3, True{}, 16n, 0n, t2}), g, A.zero_le(H.heft(hk, G.Tray{Some{i}, c3, True{}, 16n, 0n, t2})))
    case Lacks{} None{}:
      {==}
    case Lacks{} Some{+i}:
      may_allow(r, Lacks{}, i, e, m, h)
    case Picks{} +last:
      Empty.absurd(Yes(pure(G.Tray{last, c3, True{}, 16n, 0n, t2}, e, Picks{})), M.clash(m))
    case Mixer{} +last:
      Empty.absurd(Yes(pure(G.Tray{last, c3, True{}, 16n, 0n, t2}, e, Mixer{})), M.clash(m))
    case Bin{} +last:
      Empty.absurd(Yes(False{}), M.clash(g))
    case Same{+c} +last:
      Empty.absurd({G.Tray{last, c3, True{}, 16n, 0n, t2} == c : G.Cell}, M.clash(m))
    case Dead{+c} +last:
      Empty.absurd(Two({G.Tray{last, c3, True{}, 16n, 0n, t2} == c : G.Cell}, Yes(is_dull(c))), M.clash(l))
    case Wall{+c, +wc} +last:
      Empty.absurd({G.Tray{last, c3, True{}, 16n, 0n, t2} == wc : G.Cell}, M.clash(m))
    case Fresh{+p, +n, +a, +b} +last:
      Empty.absurd(Yes(fresh(G.Tray{last, c3, True{}, 16n, 0n, t2}, e, p, n, a, b)), M.clash(g))

def pass_to_ok(front: Maybe<&2, Nat>, part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, +last: Maybe<&2, Nat>, +count: Nat, +warm: Nat, +turn: Nat, +w: G.Work, +parts: +List<G.Part>, +e: Env, +r: Rule, +a: Yes(Bool.or(shut(part), may(r, rule_at(e, front)))), +h: Yes(pure_one(last, e, r)),
    +mt: Yes(mind_at(part, parts, e, rule_at(e, front))), +g: FitsAt(rule_at(e, front), cell, e), +y: Good(w, e)) -> Ok(G.pass_to(front, part, cell, last, count, warm, turn, w), e, r):
  match front:
    case None{}:
      (y, h)
    case Some{+j}:
      match part:
        case Some{G.Stack{+d2, +f2, +n2}}:
          match cell:
            case Some{G.Tray{l2, +c2, True{}, cool2, warm2, +t2}}:
              (y, h)
            case Some{G.Tray{+l2, +c2, False{}, +cool2, +warm2, +t2}}:
              +c = {G.Tray{last, Nat.add(c2, count), True{}, 16n, 0n, t2} : G.Cell}
              (put_ok(j, c, False{}, w, e, y, tray_put(nth(rules(e), j), last, l2, c2, cool2, warm2, t2, Nat.add(c2, count), e, r, a, h, gate_live(nth(rules(e), j), G.Stack{d2, f2, n2}, minds(G.Stack{d2, f2, n2}, parts, e, nth(rules(e), j)), {==}, mt), g)), h)
            case None{}:
              (y, h)
            case Some{G.Belt{+load, +low, +nap}}:
              (y, h)
            case Some{G.Craft{+mk, +hd, +pg, +tn}}:
              (y, h)
            case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
              (y, h)
            case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
              (y, h)
            case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
              (y, h)
            case Some{G.Flips{+e1, +n1, +w1, +s1}}:
              (y, h)
            case Some{G.Lift{+tm, +ls, +pp}}:
              (y, h)
            case Some{G.Still{}}:
              (y, h)
        case None{}:
          (y, h)
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          (y, h)
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          (y, h)
        case Some{G.Hub{+nr}}:
          (y, h)
        case Some{G.Cross{+nr}}:
          (y, h)
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          (y, h)
        case Some{G.Gate{+kd, +it, +nr}}:
          (y, h)
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          (y, h)
        case Some{G.Sink{+gl}}:
          (y, h)
        case Some{G.Fixed{}}:
          (y, h)

def pass_on_ok(go: Bool, +front: Maybe<&2, Nat>, +last: Maybe<&2, Nat>, +count: Nat, +warm: Nat, +turn: Nat, +parts: +List<G.Part>, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +a: Yes(clear(parts, e, r, front)), +h: Yes(pure_one(last, e, r)), +y: Good(w, e)) ->
    Ok(G.pass_on(go, front, last, count, warm, turn, parts, w), e, r):
  match go:
    case False{}:
      (y, h)
    case True{}:
      pass_to_ok(front, G.part_at(parts, front), G.cell_at(G.cells_of(w), front), last, count, warm, turn, w, parts, e, r, a, h, tidy_at(parts, front, e, lo), seen_w(w, front, e, y), y)

def hauling_ok(go: Bool, dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, Nat>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)),
    +a: Yes(clear(parts, e, r, front)), +b: Yes(clear_ways(near, parts, e, r)), +h: Yes(pure_one(last, e, r)), +y: Good(w, e)) -> Ok(G.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w), e, r):
  match go dock:
    case False{} dock:
      (y, h)
    case True{} B.Unloads{}:
      pour_out_ok(count, last, count, turn, parts, t, i, near, w, e, r, lo, b, h, y)
    case True{} B.Loads{}:
      pass_on_ok(Nat.is_lt(9n, count), front, last, count, warm, turn, parts, w, e, r, lo, a, h, y)
    case True{} B.Hauls{}:
      pass_on_ok(True{}, front, last, count, warm, turn, parts, w, e, r, lo, a, h, y)

# ---- One update of any block ----

def update_ok(part: Maybe<&2, G.Part>, c: G.Cell, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +e: Env, +r: Rule, +lo: Yes(tidy(parts, e)), +a: Yes(minds_at(part, parts, e, r)), +tl: Yes(Bool.or(Bool.not(is_mixer(r)), Bool.not(loose(tally(e))))), +h: Yes(pure(c, e, r)), +y: Good(w, e)) -> Ok(G.update(part, c, parts, t, i, w), e, r):
  match part:
    case None{}:
      (y, h)
    case Some{G.Track{+speed, armored, +rot, +front, +aligned}}:
      match c:
        case G.Belt{+load, +low, +nap}:
          roll_ok(load, nap, speed, G.limit(aligned, front, G.cells_of(w)), parts, t, B.Lane{i, front, rot}, w, e, r, lo, a, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          (y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          (y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          (y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          (y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          (y, h)
        case G.Lift{+tm, +ls, +pp}:
          (y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          (y, h)
        case G.Still{}:
          (y, h)
    case Some{G.Oven{+powered, +late, +gain, +full, +near}}:
      match c:
        case G.Craft{+m, +held, +p, +turn}:
          +b = {Bool.and(powered, Bool.and(Bool.or(Bool.not(late), B.warm_of(t)), G.has_room(m, G.nth0(held, G.makes_of(m))))) : Bool}
          +q = {Bool.and(b, G.affords(held, G.needs_of(m))) : Bool}
          +u = {good_maker(m, e) : Bool}
          dump_ok(B.fire_of(t), parts, t, i, near, G.cook(q, m, held, p, turn, gain, full, parts, t, i, near, w), e, r, lo, a,
            cook_ok(q, m, held, p, turn, gain, full, parts, t, i, near, w, e, r, lo, a, goal_sends(e, r, parts, lo), R.and_l(u, none_of(held, e, r), h), R.and_r(u, none_of(held, e, r), h), y))
        case G.Belt{+load, +low, +nap}:
          (y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          (y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          (y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          (y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          (y, h)
        case G.Lift{+tm, +ls, +pp}:
          (y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          (y, h)
        case G.Still{}:
          (y, h)
    case Some{G.Hub{+near}}:
      match c:
        case G.Held{+held, +from, +gate, +age, +turns}:
          hub_ok(held, from, gate, age, turns, parts, t, i, near, w, e, r, lo, a, h, y)
        case G.Belt{+load, +low, +nap}:
          (y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          (y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          (y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          (y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          (y, h)
        case G.Lift{+tm, +ls, +pp}:
          (y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          (y, h)
        case G.Still{}:
          (y, h)
    case Some{G.Cross{+near}}:
      match c:
        case G.Lanes{+sn, +c1, +c2, +c3, +c4}:
          cross_ok(c1, c2, c3, c4, parts, t, i, near, e, r, lo, a, w, h, y)
        case G.Belt{+load, +low, +nap}:
          (y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          (y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          (y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          (y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          (y, h)
        case G.Lift{+tm, +ls, +pp}:
          (y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          (y, h)
        case G.Still{}:
          (y, h)
    case Some{G.Span{+phase, +powered, +to, +open, +near}}:
      match c:
        case G.Stock{+held, +take, +turn, +buffer, +count, +had}:
          span_ok(to, phase, powered, open, near, held, take, turn, buffer, count, had, parts, t, i, w, e, r, lo, a, R.and_l(none_of(held, e, r), pure_queue(buffer, e, r), h), R.and_r(none_of(held, e, r), pure_queue(buffer, e, r), h), y)
        case G.Belt{+load, +low, +nap}:
          (y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          (y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          (y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          (y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          (y, h)
        case G.Lift{+tm, +ls, +pp}:
          (y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          (y, h)
        case G.Still{}:
          (y, h)
    case Some{G.Lifter{+set, +kinds, +grain, +unit, +full}}:
      match c:
        case G.Lift{+timer, +last, +ps}:
          +now = {(timer + unit : U32) : U32}
          lifting_ok(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt(now, full), set, kinds, grain, timer, now, full, last, ps, parts, t, i, w, e, r, lo, tl, h, a, y)
        case G.Belt{+load, +low, +nap}:
          (y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          (y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          (y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          (y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          (y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          (y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          (y, h)
        case G.Still{}:
          (y, h)
    case Some{G.Stack{+dock, +front, +near}}:
      match c:
        case G.Tray{+last, +count, +full, +cool, +warm, +turn}:
          hauling_ok(Bool.and(full, Nat.is_eq(Nat.sub(cool, 1n), 0n)), dock, front, near, last, count, full, Nat.sub(cool, 1n), Nat.sub(warm, 1n), turn, parts, t, i, w, e, r, lo,
            R.and_l(clear(parts, e, r, front), clear_ways(near, parts, e, r), a), R.and_r(clear(parts, e, r, front), clear_ways(near, parts, e, r), a), h, y)
        case G.Belt{+load, +low, +nap}:
          (y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          (y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          (y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          (y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          (y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          (y, h)
        case G.Lift{+tm, +ls, +pp}:
          (y, h)
        case G.Still{}:
          (y, h)
    case None{}:
      (y, h)
    case Some{G.Gate{+kd, +it, +nr}}:
      (y, h)
    case Some{G.Sink{+gl}}:
      (y, h)
    case Some{G.Fixed{}}:
      (y, h)

# ---- A tick ----


def requeue_ok(gone: Bool, +c: G.Cell, +i: Nat, w: G.Work, +e: Env, +h: Fits(nth(rules(e), i), c, e), +y: Holds(G.cells_of(w), rules(e), e)) -> Holds(G.cells_of(G.requeue(gone, c, i, w)), rules(e), e):
  match gone w:
    case True{} G.Work{+cells, done, todo, sold, wrong, lost}:
      set_ok(cells, rules(e), i, c, e, y, h)
    case False{} G.Work{+cells, done, todo, sold, wrong, lost}:
      set_ok(cells, rules(e), i, c, e, y, h)

def settle_ok(+i: Nat, x: G.Moved, +e: Env, +k: Yes(calm(nth(rules(e), i))), +z: Ok(x, e, nth(rules(e), i))) -> Holds(G.cells_of(G.settle(i, x)), rules(e), e):
  match x:
    case G.Moved{+c, +w}:
      (+y, +h) = z
      requeue_ok(G.cell_asleep(c), c, i, w, e, to_fits(nth(rules(e), i), c, e, k, h), held_all(w, e, y))

def quiet_loose(h: Maybe<&2, Tally>, +w: G.Work, y: Yes(loose(h))) -> Quiet(h, w):
  match h:
    case None{}:
      Unit{}
    case Some{+t}:
      Empty.absurd(Quiet(Some{t}, w), M.clash(y))

def good_of(+w: G.Work, +e: Env, +ln: Yes(loose(tally(e))), y: Holds(G.cells_of(w), rules(e), e)) -> Good(w, e):
  (y, quiet_loose(tally(e), w, ln))

def calm_minds(r: Rule, +p: G.Part, +m: Bool, y: Yes(Bool.or(skips(r, p), Bool.and(Bool.not(is_wall(r)), m))), k: Yes(calm(r))) -> Yes(m):
  match r:
    case Any{}:
      y
    case Lacks{}:
      y
    case Picks{}:
      y
    case Den{}:
      y
    case Free{}:
      y
    case Near{}:
      y
    case Heavy{hk, hv}:
      Empty.absurd(Yes(m), M.clash(k))
    case Mixer{}:
      y
    case Bin{}:
      Empty.absurd(Yes(m), M.clash(k))
    case Same{c}:
      Empty.absurd(Yes(m), M.clash(k))
    case Dead{c}:
      Empty.absurd(Yes(m), M.clash(k))
    case Wall{c, wc}:
      Empty.absurd(Yes(m), M.clash(k))
    case Fresh{p, n, a, b}:
      Empty.absurd(Yes(m), M.clash(k))

def mind_minds(part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +e: Env, +r: Rule, +k: Yes(calm(r)), +y: Yes(mind_at(part, parts, e, r))) -> Yes(minds_at(part, parts, e, r)):
  match part:
    case None{}:
      {==}
    case Some{G.Sink{gl}}:
      {==}
    case Some{G.Track{+sp, +ar, +ro, +fr, +al} }:
      calm_minds(r, G.Track{sp, ar, ro, fr, al}, minds(G.Track{sp, ar, ro, fr, al}, parts, e, r), y, k)
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr} }:
      calm_minds(r, G.Oven{pw, lt, gn, fu, nr}, minds(G.Oven{pw, lt, gn, fu, nr}, parts, e, r), y, k)
    case Some{G.Hub{+nr} }:
      calm_minds(r, G.Hub{nr}, minds(G.Hub{nr}, parts, e, r), y, k)
    case Some{G.Cross{+nr} }:
      calm_minds(r, G.Cross{nr}, minds(G.Cross{nr}, parts, e, r), y, k)
    case Some{G.Span{+ph, +pw, +tt, +op, +nr} }:
      calm_minds(r, G.Span{ph, pw, tt, op, nr}, minds(G.Span{ph, pw, tt, op, nr}, parts, e, r), y, k)
    case Some{G.Gate{+kd, +it, +nr} }:
      calm_minds(r, G.Gate{kd, it, nr}, minds(G.Gate{kd, it, nr}, parts, e, r), y, k)
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu} }:
      calm_minds(r, G.Lifter{it, ks, gr, un, fu}, minds(G.Lifter{it, ks, gr, un, fu}, parts, e, r), y, k)
    case Some{G.Stack{+dk, +fr, +nr} }:
      calm_minds(r, G.Stack{dk, fr, nr}, minds(G.Stack{dk, fr, nr}, parts, e, r), y, k)
    case Some{G.Fixed{} }:
      calm_minds(r, G.Fixed{}, minds(G.Fixed{}, parts, e, r), y, k)

# THE UPDATE OF A BLOCK WHOSE RULE SAYS WHAT IT HOLDS keeps all rules.
def visit_ok(cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, w: G.Work, +e: Env, +lo: Yes(tidy(parts, e)), +tl: Yes(Bool.or(Bool.not(is_mixer(nth(rules(e), i))), Bool.not(loose(tally(e))))), +k: Yes(calm(nth(rules(e), i))),
    +a: Yes(mind_at(part, parts, e, nth(rules(e), i))), +h: FitsAt(nth(rules(e), i), cell, e), +y: Good(w, e)) -> Holds(G.cells_of(G.visit(cell, part, parts, t, i, w)), rules(e), e):
  match cell w:
    case None{} G.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      held_all(G.Work{cells, done, todo, sold, wrong, lost}, e, y)
    case Some{+c} +w:
      settle_ok(i, G.update(part, c, parts, t, i, w), e, k, update_ok(part, c, parts, t, i, w, e, nth(rules(e), i), lo, mind_minds(part, parts, e, nth(rules(e), i), k, a), tl, of_fits(nth(rules(e), i), c, e, k, h), y))

# A sink does nothing.
def is_sink(p: Maybe<&2, G.Part>) -> Bool:
  match p:
    case Some{G.Sink{goal}}:
      True{}
    case o:
      False{}

def is_bin(r: Rule) -> Bool:
  match r:
    case Bin{}:
      True{}
    case o:
      False{}

def sink_moves(cell: Maybe<&2, G.Cell>, part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, w: G.Work, +e: Env, s: Yes(is_sink(part)), +h: FitsAt(nth(rules(e), i), cell, e), +y: Holds(G.cells_of(w), rules(e), e)) -> Holds(G.cells_of(G.visit(cell, part, parts, t, i, w)), rules(e), e):
  match cell:
    case None{}:
      match w:
        case G.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
          y
    case Some{+c}:
      match part:
        case Some{G.Sink{gl}}:
          match w:
            case G.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
              requeue_ok(G.cell_asleep(c), c, i, G.Work{cells, done, todo, sold, wrong, lost}, e, h, y)
        case None{}:
          Empty.absurd(Holds(G.cells_of(G.visit(Some{c}, None{}, parts, t, i, w)), rules(e), e), M.clash(s))
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          Empty.absurd(Holds(G.cells_of(G.visit(Some{c}, Some{G.Track{sp, ar, ro, fr, al}}, parts, t, i, w)), rules(e), e), M.clash(s))
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          Empty.absurd(Holds(G.cells_of(G.visit(Some{c}, Some{G.Oven{pw, lt, gn, fu, nr}}, parts, t, i, w)), rules(e), e), M.clash(s))
        case Some{G.Hub{+nr}}:
          Empty.absurd(Holds(G.cells_of(G.visit(Some{c}, Some{G.Hub{nr}}, parts, t, i, w)), rules(e), e), M.clash(s))
        case Some{G.Cross{+nr}}:
          Empty.absurd(Holds(G.cells_of(G.visit(Some{c}, Some{G.Cross{nr}}, parts, t, i, w)), rules(e), e), M.clash(s))
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          Empty.absurd(Holds(G.cells_of(G.visit(Some{c}, Some{G.Span{ph, pw, tt, op, nr}}, parts, t, i, w)), rules(e), e), M.clash(s))
        case Some{G.Gate{+kd, +it, +nr}}:
          Empty.absurd(Holds(G.cells_of(G.visit(Some{c}, Some{G.Gate{kd, it, nr}}, parts, t, i, w)), rules(e), e), M.clash(s))
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          Empty.absurd(Holds(G.cells_of(G.visit(Some{c}, Some{G.Lifter{it, ks, gr, un, fu}}, parts, t, i, w)), rules(e), e), M.clash(s))
        case Some{G.Stack{+dk, +fr, +nr}}:
          Empty.absurd(Holds(G.cells_of(G.visit(Some{c}, Some{G.Stack{dk, fr, nr}}, parts, t, i, w)), rules(e), e), M.clash(s))
        case Some{G.Fixed{}}:
          Empty.absurd(Holds(G.cells_of(G.visit(Some{c}, Some{G.Fixed{}}, parts, t, i, w)), rules(e), e), M.clash(s))

# Each place's rule says what it holds, and none is a Mixer.
def tame(+r: Rule, +sink: Bool) -> Bool:
  Bool.or(Bool.and(calm(r), Bool.not(is_mixer(r))), Bool.and(is_bin(r), sink))

def tame_from(rs: +List<Rule>, +i: Nat, +parts: +List<G.Part>) -> Bool:
  match rs:
    case Nil{}:
      True{}
    case Con{+r, q}:
      Bool.and(tame(r, is_sink(List.get(&2, G.Part, parts, i))), tame_from(q, 1n+i, parts))

def tame_go(rs: +List<Rule>, i: Nat, +j: Nat, +n: Nat, +parts: +List<G.Part>, +s: {Nat.add(i, j) == n : Nat}, +y: Yes(tame_from(rs, j, parts))) -> Yes(tame(nth(rs, i), is_sink(List.get(&2, G.Part, parts, n)))):
  match rs i:
    case Nil{} i:
      {==}
    case Con{+r, +q} 0n:
      %s : Yes(tame(r, is_sink(List.get(&2, G.Part, parts, _))))
      R.and_l(tame(r, is_sink(List.get(&2, G.Part, parts, j))), tame_from(q, 1n+j, parts), y)
    case Con{+r, +q} 1n++k:
      tame_go(q, k, 1n+j, n, parts, Equal.trans(Nat, Nat.add(k, 1n+j), 1n+Nat.add(k, j), n, A.add_succ(k, j), s), R.and_r(tame(r, is_sink(List.get(&2, G.Part, parts, j))), tame_from(q, 1n+j, parts), y))

def tame_at(+rs: +List<Rule>, +i: Nat, +parts: +List<G.Part>, y: Yes(tame_from(rs, 0n, parts))) -> Yes(tame(nth(rs, i), is_sink(List.get(&2, G.Part, parts, i)))):
  tame_go(rs, i, 0n, i, parts, A.add_zero(i), y)

def any_visit(+cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +e: Env, +lo: Yes(tidy(parts, e)), +ln: Yes(loose(tally(e))), +k: Yes(tame(nth(rules(e), i), is_sink(part))), +a: Yes(mind_at(part, parts, e, nth(rules(e), i))), +h: FitsAt(nth(rules(e), i), cell, e),
    +y: Holds(G.cells_of(w), rules(e), e)) -> Holds(G.cells_of(G.visit(cell, part, parts, t, i, w)), rules(e), e):
  +r = {nth(rules(e), i) : Rule}
  T.either(Bool.and(calm(r), Bool.not(is_mixer(r))), Bool.and(is_bin(r), is_sink(part)), Holds(G.cells_of(G.visit(cell, part, parts, t, i, w)), rules(e), e), k,
    +z => visit_ok(cell, part, parts, t, i, w, e, lo, T.or_l(Bool.not(is_mixer(r)), Bool.not(loose(tally(e))), R.and_r(calm(r), Bool.not(is_mixer(r)), z)), R.and_l(calm(r), Bool.not(is_mixer(r)), z), a, h, good_of(w, e, ln, y)),
    z => sink_moves(cell, part, parts, t, i, w, e, R.and_r(is_bin(r), is_sink(part), z), h, y))


def run_ok(fuel: Nat, +parts: +List<G.Part>, +t: B.Tick, w: G.Work, +e: Env, +lo: Yes(tidy(parts, e)), +ln: Yes(loose(tally(e))), +ac: Yes(tame_from(rules(e), 0n, parts)), +y: Holds(G.cells_of(w), rules(e), e)) -> Holds(G.cells_of(G.run(fuel, parts, t, w)), rules(e), e):
  match fuel w:
    case 0n G.Work{cells, done, Nil{}, sold, wrong, lost}:
      y
    case 0n G.Work{cells, done, Con{i, r}, sold, wrong, lost}:
      y
    case 1n+f G.Work{cells, done, Nil{}, sold, wrong, lost}:
      y
    case 1n+f G.Work{+cells, +done, Con{+i, +r}, +sold, +wrong, +lost}:
      +v = {G.Work{cells, done, r, sold, wrong, lost} : G.Work}
      run_ok(f, parts, t, G.visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, v), e, lo, ln, ac,
        any_visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, v, e, lo, ln, tame_at(rules(e), i, parts, ac), tidy_at(parts, Some{i}, e, lo), seen(cells, Some{i}, e, y), y))

# ---- What comes in ----

def feeds_ok(fs: +List<G.Feed>, +parts: +List<G.Part>, +e: Env) -> Bool:
  match fs:
    case Nil{}:
      True{}
    case Con{G.Feed{+entry, dir, back, item, rate}, q}:
      Bool.and(safe(G.part_at(parts, entry), e, rule_at(e, entry), item), feeds_ok(q, parts, e))

def OkFill(f: G.Fill, +e: Env) -> Data:
  match f:
    case G.Fill{level, count, +w}:
      Good(w, e)

def fed_ok(took: Maybe<&2, G.Work>, +level: Nat, +unit: Nat, +count: Nat, +w: G.Work, +e: Env, y: Good(w, e), z: OkWork(took, e)) -> OkFill(G.fed(took, level, unit, count, w), e):
  match took:
    case Some{v}:
      z
    case None{}:
      y

def fill_go_ok(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: Nat, f: G.Fill, +e: Env, +lo: Yes(tidy(parts, e)), +o: Yes(safe(G.part_at(parts, entry), e, rule_at(e, entry), item)), +y: OkFill(f, e)) ->
    OkFill(G.fill.go(n, parts, t, entry, dir, back, unit, item, f), e):
  match n f:
    case 0n f:
      y
    case 1n+p G.Fill{+level, +count, +w}:
      +got = {G.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w) : Maybe<&2, G.Work>}
      fill_go_ok(p, parts, t, entry, dir, back, unit, item, G.fed(got, level, unit, count, w), e, lo, o,
        fed_ok(got, level, unit, count, w, e, y, ripe_ok(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w, e, lo, o, y)))

def capped_ok(+unit: Nat, f: G.Fill, +e: Env, y: OkFill(f, e)) -> OkFill(G.capped(unit, f), e):
  match f:
    case G.Fill{level, count, w}:
      y

def absorb_ok(f: G.Fill, acc: G.Pour, +e: Env, y: OkFill(f, e)) -> Good(G.work_of(G.absorb(f, acc)), e):
  match f acc:
    case G.Fill{level, count, w} G.Pour{levels, old}:
      y

def pour_ok(fs: +List<G.Feed>, +parts: +List<G.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: G.Pour, +e: Env, +lo: Yes(tidy(parts, e)), +o: Yes(feeds_ok(fs, parts, e)), +y: Good(G.work_of(acc), e)) -> Good(G.work_of(G.pour(fs, parts, t, levels, acc)), e):
  match fs:
    case Nil{}:
      y
    case Con{G.Feed{+entry, +dir, +back, +item, +rate}, +q}:
      +f = {G.Feed{entry, dir, back, item, rate} : G.Feed}
      +a = {safe(G.part_at(parts, entry), e, rule_at(e, entry), item) : Bool}
      +w = {G.work_of(acc) : G.Work}
      +f0 = {G.Fill{Nat.add(Rate.num(rate), P.head0(levels)), 0n, w} : G.Fill}
      pour_ok(q, parts, t, P.tail0(levels), G.absorb(G.fill(f, parts, t, P.head0(levels), w), acc), e, lo, R.and_r(a, feeds_ok(q, parts, e), o),
        absorb_ok(G.fill(f, parts, t, P.head0(levels), w), acc, e, capped_ok(Rate.den(rate), G.fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, f0), e,
          fill_go_ok(6n, parts, t, entry, dir, back, Rate.den(rate), item, f0, e, lo, R.and_l(a, feeds_ok(q, parts, e), o), y))))

def ran_ok(+parts: +List<G.Part>, +t: B.Tick, p: G.Pour, +e: Env, +lo: Yes(tidy(parts, e)), +ln: Yes(loose(tally(e))), +ac: Yes(tame_from(rules(e), 0n, parts)), +y: Good(G.work_of(p), e)) -> Holds(G.cells_of(G.work_of(G.ran(parts, t, p))), rules(e), e):
  match p:
    case G.Pour{levels, +w}:
      run_ok(Nat.mul(4n, List.length(&2, G.Part, parts)), parts, t, w, e, lo, ln, ac, held_all(w, e, y))

def close_ok(p: G.Pour, +clock: Nat, +fault: Bool, +e: Env, y: Holds(G.cells_of(G.work_of(p)), rules(e), e)) -> Holds(F.state_cells(F.after_state(G.close(p, clock, fault))), rules(e), e):
  match p:
    case G.Pour{levels, G.Work{cells, done, todo, sold, wrong, lost}}:
      y

# The parts and the feeds are as the rules want them.
def fair(m: G.Plant, +e: Env) -> Bool:
  match m:
    case G.Plant{+parts, feeds, gauge}:
      Bool.and(tidy(parts, e), feeds_ok(feeds, parts, e))

def tame_plant(m: G.Plant, +e: Env) -> Bool:
  match m:
    case G.Plant{parts, feeds, gauge}:
      tame_from(rules(e), 0n, parts)

def tick_ok(m: G.Plant, s: G.State, +e: Env, +lo: Yes(fair(m, e)), +ln: Yes(loose(tally(e))), +ac: Yes(tame_plant(m, e)), +y: Holds(F.state_cells(s), rules(e), e)) -> Holds(F.state_cells(F.after_state(G.tick(m, s))), rules(e), e):
  match m s:
    case G.Plant{+parts, +feeds, gauge} G.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +t = {B.tick_of(B.later(clock), warm) : B.Tick}
      +l = {R.and_l(tidy(parts, e), feeds_ok(feeds, parts, e), lo) : Yes(tidy(parts, e))}
      +a = {G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}} : G.Pour}
      +p = {G.pour(feeds, parts, t, levels, a) : G.Pour}
      close_ok(G.ran(parts, t, p), B.later(clock), fault, e, ran_ok(parts, t, p, e, l, ln, ac, pour_ok(feeds, parts, t, levels, a, e, l, R.and_r(tidy(parts, e), feeds_ok(feeds, parts, e), lo), good_of(G.work_of(a), e, ln, y))))

def loaded_ok(fs: +List<G.Feed>, +bs: +List<Bool>, +parts: +List<G.Part>, +e: Env, +y: Yes(feeds_ok(fs, parts, e))) -> Yes(feeds_ok(L.loaded(fs, bs), parts, e)):
  match fs:
    case Nil{}:
      {==}
    case Con{G.Feed{+entry, dir, back, +item, rate}, +q}:
      +a = {safe(G.part_at(parts, entry), e, rule_at(e, entry), item) : Bool}
      R.and_i(a, feeds_ok(L.loaded(q, S.tail_bool(bs)), parts, e), R.and_l(a, feeds_ok(q, parts, e), y), loaded_ok(q, S.tail_bool(bs), parts, e, R.and_r(a, feeds_ok(q, parts, e), y)))

def after_ok(+m: G.Plant, x: G.After, +e: Env, y: Holds(F.state_cells(F.after_state(x)), rules(e), e)) -> Holds(F.state_cells(L.live_state(G.after(m, x))), rules(e), e):
  match x:
    case G.After{s, sold}:
      y

# A TICK KEEPS THE RULES, whatever the inlets bring in it (h).
law step_ok:
  for m: G.Plant
  for h: S.Haul
  for +s: G.State
  for +e: Env
  for +lo: Yes(fair(m, e))
  for +ln: Yes(loose(tally(e)))
  for +ac: Yes(tame_plant(m, e))
  for +y: Holds(F.state_cells(s), rules(e), e)
  Holds(F.state_cells(L.after(m, h, s)), rules(e), e)

def step_ok(m, h, s, e, lo, ln, ac, y):
  match m h:
    case G.Plant{+parts, +feeds, +gauge} S.Haul{+bs}:
      +m2 = {G.Plant{parts, L.loaded(feeds, bs), gauge} : G.Plant}
      after_ok(m2, G.tick(m2, s), e, tick_ok(m2, s, e,
        R.and_i(tidy(parts, e), feeds_ok(L.loaded(feeds, bs), parts, e), R.and_l(tidy(parts, e), feeds_ok(feeds, parts, e), lo), loaded_ok(feeds, bs, parts, e, R.and_r(tidy(parts, e), feeds_ok(feeds, parts, e), lo))), ln, ac, y))
